"""Extract and inventory Strike Commander data for local-only research.

The original installation is read-only. The CD image itself is not copied;
its ISO files, TRE members, and structurally recognized PAK entries are written
under the selected output directory. Generated output must not be distributed.
"""

import argparse
import csv
import hashlib
import json
import struct
import sys
from collections import Counter, deque
from pathlib import Path, PurePosixPath


LOGICAL_SECTOR = 2048
RAW_SECTOR = 2352
ISO_SYNC = b"\x00" + b"\xff" * 10 + b"\x00"
TRE_ENTRY_SIZE = 74
MAX_TRE_ENTRIES = 100_000
MAX_PAK_ENTRIES = 100_000
MAX_LZW_OUTPUT = 128 * 1024 * 1024
MAX_ARCHIVE_DEPTH = 12


class AuditError(Exception):
    pass


class IsoImage:
    """Minimal ISO-9660 reader for plain and raw Mode 1/2 CD images."""

    def __init__(self, path):
        self.path = Path(path)
        self._file = self.path.open("rb")
        head = self._file.read(16)
        self.sector_size = LOGICAL_SECTOR
        self.data_offset = 0
        if head[:12] == ISO_SYNC:
            self.sector_size = RAW_SECTOR
            self.data_offset = 24 if head[15] == 2 else 16
        self.files = {}
        pvd = self.read(16 * LOGICAL_SECTOR, LOGICAL_SECTOR)
        if len(pvd) != LOGICAL_SECTOR or pvd[1:6] != b"CD001":
            self.close()
            raise AuditError(f"Not a supported ISO-9660 image: {self.path}")
        root = pvd[156:190]
        if len(root) < 34:
            self.close()
            raise AuditError("Truncated ISO-9660 root directory record")
        self._walk(_u32le(root, 2), _u32le(root, 10), "", set())

    def close(self):
        if not self._file.closed:
            self._file.close()

    def read(self, logical_offset, length):
        if length <= 0:
            return b""
        first = logical_offset // LOGICAL_SECTOR
        last = (logical_offset + length - 1) // LOGICAL_SECTOR
        self._file.seek(first * self.sector_size)
        raw = self._file.read((last - first + 1) * self.sector_size)
        sectors = []
        for index in range(last - first + 1):
            base = index * self.sector_size + self.data_offset
            sectors.append(raw[base:base + LOGICAL_SECTOR])
        joined = b"".join(sectors)
        skip = logical_offset - first * LOGICAL_SECTOR
        return joined[skip:skip + length]

    def _walk(self, lba, size, prefix, visited):
        key = (lba, size)
        if key in visited:
            raise AuditError("Cycle in ISO-9660 directory tree")
        visited.add(key)
        directory = self.read(lba * LOGICAL_SECTOR, size)
        index = 0
        while index < len(directory):
            record_length = directory[index]
            if record_length == 0:
                index = (index // LOGICAL_SECTOR + 1) * LOGICAL_SECTOR
                continue
            end = index + record_length
            if record_length < 34 or end > len(directory):
                raise AuditError(f"Invalid ISO directory record at {prefix}:{index}")
            record = directory[index:end]
            name_length = record[32]
            if 33 + name_length > len(record):
                raise AuditError(f"Truncated ISO filename in {prefix}")
            name_bytes = record[33:33 + name_length]
            if name_bytes not in (b"\x00", b"\x01"):
                name = name_bytes.decode("ascii", errors="replace").split(";")[0]
                name = name.rstrip(".").upper()
                rel = f"{prefix}/{name}" if prefix else name
                extent = _u32le(record, 2)
                file_size = _u32le(record, 10)
                is_dir = bool(record[25] & 2)
                if is_dir:
                    safe_rel = _safe_relative(rel).as_posix()
                    self._walk(extent, file_size, safe_rel, visited)
                else:
                    safe_rel = _safe_relative(rel).as_posix()
                    self.files[safe_rel] = (extent * LOGICAL_SECTOR, file_size)
            index = end
        visited.remove(key)

    def file_bytes(self, name):
        offset, size = self.files[name]
        data = self.read(offset, size)
        if len(data) != size:
            raise AuditError(f"Truncated ISO file {name}: expected {size}, got {len(data)}")
        return data


def _u32le(data, offset):
    return struct.unpack_from("<I", data, offset)[0]


def _safe_relative(name):
    path = PurePosixPath(str(name).replace("\\", "/"))
    if path.is_absolute() or not path.parts or any(p in ("", ".", "..") for p in path.parts):
        raise AuditError(f"Unsafe archive path: {name!r}")
    invalid_chars = '<>:"|?*'
    parts = []
    for part in path.parts:
        safe_part = "".join("_" if ord(char) < 32 or char in invalid_chars else char for char in part)
        safe_part = safe_part.rstrip(" .")
        if not safe_part:
            raise AuditError(f"Unsafe archive path: {name!r}")
        if safe_part.split(".", 1)[0].upper() in {"CON", "PRN", "AUX", "NUL", *(f"COM{i}" for i in range(1, 10)), *(f"LPT{i}" for i in range(1, 10))}:
            safe_part = "_" + safe_part
        parts.append(safe_part)
    return PurePosixPath(*parts)


def _tre_name(raw):
    name = raw.decode("cp1252", errors="replace").split("\x00", 1)[0].replace("\\", "/")
    while name.startswith("../"):
        name = name[3:]
    if name.upper().startswith("DATA/"):
        name = name[5:]
    name = name.lstrip("/")
    return _safe_relative(name)


def parse_tre(data):
    if len(data) < 8:
        raise AuditError("TRE is shorter than its header")
    count = _u32le(data, 0)
    data_start = _u32le(data, 4)
    table_end = 8 + count * TRE_ENTRY_SIZE
    if count == 0 or count > MAX_TRE_ENTRIES or table_end > len(data):
        raise AuditError(f"Invalid TRE entry count/table bounds: {count}")
    if data_start < table_end or data_start > len(data):
        raise AuditError(f"Invalid TRE data start: {data_start}")
    result = []
    for index in range(count):
        pos = 8 + index * TRE_ENTRY_SIZE
        entry = data[pos:pos + TRE_ENTRY_SIZE]
        name = _tre_name(entry[1:66])
        offset = _u32le(entry, 66)
        size = _u32le(entry, 70)
        if offset < data_start or offset > len(data) or size > len(data) - offset:
            raise AuditError(f"TRE entry {index} is outside the archive")
        result.append((index, name, data[offset:offset + size]))
    return result


def parse_pak(data):
    """Return (flag, payload) entries, or None when data is not a valid PAK."""
    if len(data) < 8:
        return None
    table_end = _u32le(data, 4) & 0xFFFFFF
    if table_end < 8 or table_end > len(data) or (table_end - 4) % 4:
        return None
    count = (table_end - 4) // 4
    if count == 0 or count > MAX_PAK_ENTRIES:
        return None
    offsets = []
    flags = []
    for pos in range(4, table_end, 4):
        value = _u32le(data, pos)
        offsets.append(value & 0xFFFFFF)
        flags.append(value >> 24)
    if offsets[0] != table_end or any(o < table_end or o > len(data) for o in offsets):
        return None
    if any(offsets[i] > offsets[i + 1] for i in range(len(offsets) - 1)):
        return None
    offsets.append(len(data))
    return [(flags[i], data[offsets[i]:offsets[i + 1]]) for i in range(count)]


def decode_lzw(data, max_output=MAX_LZW_OUTPUT):
    """Decode the game's LSB-first 9-12 bit LZW stream with clear/end codes."""
    bitpos = 0
    width = 9
    dictionary = [bytes((i,)) for i in range(256)] + [b"", b""]
    previous = None
    output = bytearray()
    total_bits = len(data) * 8
    while bitpos + width <= total_bits:
        byte_pos = bitpos >> 3
        word = int.from_bytes(data[byte_pos:byte_pos + 3], "little")
        code = (word >> (bitpos & 7)) & ((1 << width) - 1)
        bitpos += width
        if code == 256:
            dictionary = [bytes((i,)) for i in range(256)] + [b"", b""]
            width = 9
            previous = None
            continue
        if code == 257:
            break
        if code < len(dictionary):
            entry = dictionary[code]
        elif code == len(dictionary) and previous is not None:
            entry = previous + previous[:1]
        else:
            raise AuditError(f"Invalid LZW code {code}")
        if len(output) + len(entry) > max_output:
            raise AuditError("LZW output exceeds configured safety limit")
        output.extend(entry)
        if previous is not None and len(dictionary) < 4096:
            dictionary.append(previous + entry[:1])
        previous = entry
        if len(dictionary) >= (1 << width) and width < 12:
            width += 1
    return bytes(output)


def detect_kind(name, data):
    suffix = PurePosixPath(name).suffix.upper()
    if data.startswith((b"FORM", b"CAT ", b"LIST")) and len(data) >= 12:
        container = data[:4].decode("ascii", errors="replace").strip()
        form_type = data[8:12].decode("ascii", errors="replace").strip()
        return f"IFF {container}:{form_type}"
    if data.startswith(b"MZ"):
        return "DOS executable"
    if data.startswith(b"Creative Voice File"):
        return "Creative Voice audio"
    if data.startswith(b"LZ"):
        return "LZW-compressed data"
    known_suffixes = {
            ".IFF": "IFF",
            ".PAK": "PAK",
            ".TRE": "TRE",
            ".EXE": "DOS executable",
            ".VOC": "Creative Voice audio",
            ".MID": "MIDI music",
            ".PDF": "PDF manual",
            ".DAT": "data file",
    }
    if suffix in known_suffixes:
        return known_suffixes[suffix]
    if suffix:
        return f"{suffix[1:]} file"
    return "unidentified binary"


def role_for(name):
    upper = str(name).replace("\\", "/").replace("!", "/").replace(":", "/").upper()
    if "/MISSIONS/" in upper or upper.startswith("MISSIONS/"):
        return "Tehtävä-, maailma-, tapahtuma- ja reittidata"
    if "/OBJECTS/" in upper or upper.startswith("OBJECTS/"):
        return "Lentokone-, ase-, ohjaamo- ja muu objektidata"
    if "/PALETTE/" in upper or upper.startswith("PALETTE/"):
        return "VGA- ja maailmapaletit"
    if "/GAMEFLOW/" in upper or upper.startswith("GAMEFLOW/"):
        return "Kampanjan kulku, kuvat ja leikkauskohtausdata"
    if "/MIDGAMES/" in upper or upper.startswith("MIDGAMES/"):
        return "Välianimaatioiden / mid-game-kohtausten data"
    if "/INTEL/" in upper or upper.startswith("INTEL/"):
        return "Hahmot, radioprofiilit, puhe ja kampanjatekstit"
    if "/FONTS/" in upper or upper.startswith("FONTS/"):
        return "Pelin fontti- ja tekstigrafiikka"
    if ".PAK/" in upper or upper.endswith(".PAK"):
        return "Nimetön hakemistopakkaus; sisältö on indeksoitu PAK-alkioittain"
    if upper.endswith(".TRE"):
        return "Nimillä indeksoitu tiedostoarkisto"
    return "Katso polku, tiedostomuoto ja INVENTORY.tsv; rooli ei selviä nimestä yksin"


def is_install_asset(path):
    return path.suffix.upper() in (".TRE", ".PAK", ".IFF", ".DAT") and not path.name.casefold().startswith("unins")


class Extractor:
    def __init__(self, source, output):
        self.source = Path(source).resolve()
        self.output = Path(output).resolve()
        if not self.source.is_dir():
            raise AuditError(f"Source directory not found: {self.source}")
        if self.output == self.source or self.source in self.output.parents:
            raise AuditError("Output must be outside the original installation")
        self.rows = []
        self.pending = deque()
        self.seen_archives = set()
        self.summary = {
            "source_files": 0,
            "cd_iso_files": 0,
            "installed_data_files": 0,
            "tre_archives": 0,
            "tre_entries": 0,
            "tre_entries_by_source": {},
            "pak_archives": 0,
            "pak_entries": 0,
            "lzw_decoded_entries": 0,
            "lzw_not_decoded_entries": 0,
        }

    def _write(self, relative, data, origin, role=None):
        rel = _safe_relative(relative)
        destination = self.output.joinpath(*rel.parts)
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_bytes(data)
        digest = hashlib.sha256(data).hexdigest()
        self.rows.append({
            "path": rel.as_posix(),
            "size": len(data),
            "sha256": digest,
            "kind": detect_kind(rel.name, data),
            "role": role or role_for(origin),
            "source": origin,
        })

    def _queue(self, kind, source_ref, data, depth=0):
        if depth <= MAX_ARCHIVE_DEPTH:
            self.pending.append((kind, source_ref, data, depth))

    def run(self):
        image_path = self.source / "SC.dat"
        if not image_path.is_file():
            raise AuditError(f"SC.dat not found in source installation: {self.source}")
        image = IsoImage(image_path)
        try:
            self.summary["cd_iso_files"] = len(image.files)
            for name in sorted(image.files):
                data = image.file_bytes(name)
                source_ref = f"CD:{name}"
                self._write(f"extracted/cd/{name}", data, source_ref)
                self.summary["source_files"] += 1
                self._queue_if_archive(source_ref, name, data)
        finally:
            image.close()

        install_files = []
        for path in self.source.iterdir():
            if path.is_file() and is_install_asset(path) and path.name.upper() != "SC.DAT":
                install_files.append(path)
        cloud_archive = self.source / "cloud_saves" / "MAURITAN.PAK"
        if cloud_archive.is_file():
            install_files.append(cloud_archive)
        for path in sorted(set(install_files)):
            rel = path.relative_to(self.source).as_posix().upper()
            data = path.read_bytes()
            source_ref = f"INSTALL:{rel}"
            self._write(f"extracted/installed/{rel}", data, source_ref)
            self.summary["source_files"] += 1
            self.summary["installed_data_files"] += 1
            self._queue_if_archive(source_ref, rel, data)

        while self.pending:
            kind, source_ref, data, depth = self.pending.popleft()
            digest = hashlib.sha256(data).digest()
            key = (kind, digest)
            if key in self.seen_archives:
                continue
            self.seen_archives.add(key)
            if kind == "TRE":
                self._expand_tre(source_ref, data, depth)
            else:
                self._expand_pak(source_ref, data, depth)

        self._write_manifest()
        total_bytes = sum(row["size"] for row in self.rows)
        self.summary["generated_files"] = len(self.rows)
        self.summary["generated_bytes"] = total_bytes
        self.summary["source_image_bytes"] = image_path.stat().st_size
        self.summary["kind_counts"] = dict(sorted(Counter(row["kind"] for row in self.rows).items()))
        self.summary["role_counts"] = dict(sorted(Counter(row["role"] for row in self.rows).items()))
        summary_path = self.output / "SCAN_SUMMARY.json"
        summary_path.write_text(json.dumps(self.summary, indent=2) + "\n", encoding="utf-8")
        return self.summary

    def _queue_if_archive(self, source_ref, name, data, depth=0):
        suffix = PurePosixPath(name).suffix.upper()
        if suffix == ".TRE":
            self._queue("TRE", source_ref, data, depth)
        elif suffix == ".PAK":
            self._queue("PAK", source_ref, data, depth)

    def _expand_tre(self, source_ref, data, depth):
        try:
            entries = parse_tre(data)
        except (AuditError, struct.error) as error:
            raise AuditError(f"Cannot parse {source_ref} as TRE: {error}") from error
        self.summary["tre_archives"] += 1
        self.summary["tre_entries"] += len(entries)
        self.summary["tre_entries_by_source"][source_ref] = len(entries)
        used_names = set()
        archive_folder = PurePosixPath("extracted/tre") / _safe_relative(source_ref.replace(":", "/"))
        for index, name, payload in entries:
            relative_name = name
            if relative_name.as_posix().casefold() in used_names:
                relative_name = PurePosixPath(f"duplicate-entry-{index:05d}") / name
            used_names.add(name.as_posix().casefold())
            output_path = archive_folder / f"entry-{index:05d}" / relative_name
            origin = f"{source_ref}!{name.as_posix()}"
            self._write(output_path, payload, origin)
            self._queue_if_archive(origin, name.name, payload, depth + 1)
            candidate = parse_pak(payload)
            if candidate is not None:
                self._queue("PAK", origin, payload, depth + 1)

    def _expand_pak(self, source_ref, data, depth):
        entries = parse_pak(data)
        if entries is None:
            raise AuditError(f"Cannot parse {source_ref} as PAK")
        self.summary["pak_archives"] += 1
        self.summary["pak_entries"] += len(entries)
        archive_folder = PurePosixPath("extracted/pak") / _safe_relative(source_ref.replace(":", "/"))
        for index, (flag, payload) in enumerate(entries):
            label = f"entry-{index:05d}-flag-{flag:02x}.bin"
            origin = f"{source_ref}!entry[{index}] flag=0x{flag:02x}"
            self._write(archive_folder / label, payload, origin)
            self._queue_if_archive(origin, label, payload, depth + 1)
            nested_pak = parse_pak(payload)
            if nested_pak is not None:
                self._queue("PAK", origin, payload, depth + 1)
            if flag == 0x20 and len(payload) > 4:
                expected = _u32le(payload, 0)
                if 0 < expected <= MAX_LZW_OUTPUT:
                    try:
                        decoded = decode_lzw(payload[4:])
                    except AuditError:
                        decoded = b""
                    if len(decoded) == expected:
                        self._write(archive_folder / f"entry-{index:05d}-decoded.bin", decoded, origin,
                                    "PAK-alkion LZW-purku; tarkka rooli riippuu arkistosta")
                        self.summary["lzw_decoded_entries"] += 1
                        if parse_pak(decoded) is not None:
                            self._queue("PAK", origin + " (decoded)", decoded, depth + 1)
                    else:
                        self.summary["lzw_not_decoded_entries"] += 1

    def _write_manifest(self):
        path = self.output / "INVENTORY.tsv"
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open("w", encoding="utf-8", newline="") as manifest:
            writer = csv.DictWriter(manifest, fieldnames=("path", "size", "sha256", "kind", "role", "source"),
                                    delimiter="\t", lineterminator="\n")
            writer.writeheader()
            writer.writerows(sorted(self.rows, key=lambda row: row["path"].casefold()))


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    subparsers = parser.add_subparsers(dest="command", required=True)
    extract = subparsers.add_parser("extract", help="extract and inventory local game assets")
    extract.add_argument("--source", default=r"C:\Gog games\Strike Commander")
    extract.add_argument("--output", default="assetit")
    args = parser.parse_args(argv)
    try:
        summary = Extractor(args.source, args.output).run()
    except (AuditError, OSError, struct.error) as error:
        print(f"asset audit failed: {error}", file=sys.stderr)
        return 1
    print(json.dumps(summary, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())