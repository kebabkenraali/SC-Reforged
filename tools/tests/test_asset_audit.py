import struct
import tempfile
import unittest
from pathlib import Path

from tools.asset_audit import (AuditError, IsoImage, _tre_name, decode_lzw, detect_kind, is_install_asset,
                               parse_pak, parse_tre, role_for)


def _record(lba, size, flags, name):
    name = bytes(name)
    length = 33 + len(name) + (1 if len(name) % 2 == 0 else 0)
    record = bytearray(length)
    record[0] = length
    struct.pack_into("<I", record, 2, lba)
    struct.pack_into(">I", record, 6, lba)
    struct.pack_into("<I", record, 10, size)
    struct.pack_into(">I", record, 14, size)
    record[25] = flags
    struct.pack_into("<H", record, 28, 1)
    struct.pack_into(">H", record, 30, 1)
    record[32] = len(name)
    record[33:33 + len(name)] = name
    return record


def _iso_image(raw=False):
    sector_size = 2352 if raw else 2048
    data_offset = 16 if raw else 0
    image = bytearray(22 * sector_size)
    if raw:
        image[:12] = b"\x00" + b"\xff" * 10 + b"\x00"
        image[15] = 1

    pvd = bytearray(2048)
    pvd[0] = 1
    pvd[1:6] = b"CD001"
    pvd[6] = 1
    pvd[156:190] = _record(20, 2048, 2, b"\x00")
    image[16 * sector_size + data_offset:17 * sector_size + data_offset] = pvd

    directory = bytearray(2048)
    root = _record(20, 2048, 2, b"\x00")
    parent = _record(20, 2048, 2, b"\x01")
    file_record = _record(21, 3, 0, b"HELLO.TXT;1")
    directory[:len(root)] = root
    directory[len(root):len(root) + len(parent)] = parent
    offset = len(root) + len(parent)
    directory[offset:offset + len(file_record)] = file_record
    image[20 * sector_size + data_offset:21 * sector_size + data_offset] = directory
    image[21 * sector_size + data_offset:21 * sector_size + data_offset + 3] = b"hey"
    return image


class AssetAuditTests(unittest.TestCase):
    def test_reads_plain_iso_files(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            path = Path(temp_dir) / "test.iso"
            path.write_bytes(_iso_image())
            image = IsoImage(path)
            try:
                self.assertEqual(image.files["HELLO.TXT"], (21 * 2048, 3))
                self.assertEqual(image.file_bytes("HELLO.TXT"), b"hey")
            finally:
                image.close()

    def test_reads_raw_2352_byte_iso_sectors(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            path = Path(temp_dir) / "raw.dat"
            path.write_bytes(_iso_image(raw=True))
            image = IsoImage(path)
            try:
                self.assertEqual(image.sector_size, 2352)
                self.assertEqual(image.file_bytes("HELLO.TXT"), b"hey")
            finally:
                image.close()

    def test_tre_member_name_and_payload(self):
        name = b"..\\..\\DATA\\OBJECTS\\TEST.IFF"
        record = bytearray(74)
        record[1:1 + len(name)] = name
        struct.pack_into("<II", record, 66, 82, 3)
        archive = struct.pack("<II", 1, 82) + record + b"IFF"
        entries = parse_tre(archive)
        self.assertEqual([(i, name.as_posix(), data) for i, name, data in entries],
                         [(0, "OBJECTS/TEST.IFF", b"IFF")])

    def test_rejects_tre_member_outside_archive(self):
        name = b"DATA\\BAD.BIN"
        record = bytearray(74)
        record[1:1 + len(name)] = name
        struct.pack_into("<II", record, 66, 82, 9)
        with self.assertRaises(AuditError):
            parse_tre(struct.pack("<II", 1, 82) + record + b"x")

    def test_parses_pak_offsets_and_flags(self):
        archive = struct.pack("<III", 15, 0xE000000C, 0x2000000E) + b"abc"
        self.assertEqual(parse_pak(archive), [(0xE0, b"ab"), (0x20, b"c")])

    def test_rejects_pak_with_out_of_range_offsets(self):
        archive = struct.pack("<III", 12, 0xE000000C, 0xE000FFFF)
        self.assertIsNone(parse_pak(archive))

    def test_decodes_lsb_first_lzw_codes(self):
        bits = 0
        bit_count = 0
        encoded = bytearray()
        for code in (256, ord("A"), 257):
            bits |= code << bit_count
            bit_count += 9
            while bit_count >= 8:
                encoded.append(bits & 0xFF)
                bits >>= 8
                bit_count -= 8
        if bit_count:
            encoded.append(bits & 0xFF)
        self.assertEqual(decode_lzw(encoded), b"A")

    def test_tre_path_strips_archive_prefix_without_traversal(self):
        self.assertEqual(_tre_name(b"..\\..\\DATA\\MISSIONS\\MISN-1A.IFF").as_posix(),
                         "MISSIONS/MISN-1A.IFF")
        self.assertEqual(_tre_name(b"F:2TW016.VOC").as_posix(), "F_2TW016.VOC")
        with self.assertRaises(AuditError):
            _tre_name(b"..\\..\\DATA\\..\\..\\secret.bin")

    def test_role_classification_uses_archive_member_path(self):
        self.assertIn("Tehtävä", role_for("CD:BIGTRE.TRE!MISSIONS/MISN-1A.IFF"))
        self.assertIn("objekti", role_for("CD:BIGTRE.TRE!OBJECTS/F-16DES.IFF").lower())
        self.assertIn("PAK", role_for("CD:ARENA.PAK!entry[0] flag=0xe0"))
        self.assertEqual(detect_kind("entry.bin", b"FORM\x00\x00\x00\x08REAL"), "IFF FORM:REAL")

    def test_excludes_gog_uninstaller_data_from_game_assets(self):
        self.assertFalse(is_install_asset(Path("unins000.dat")))
        self.assertTrue(is_install_asset(Path("F1.DAT")))


if __name__ == "__main__":
    unittest.main()