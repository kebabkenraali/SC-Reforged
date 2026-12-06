"""Dump original game graphics into the LOCAL-ONLY alkuperainen_purku/ folder.

    SC_GAME_DIR=C:/AI_Projektit/SC-REFORGED python tools/cutscenes/dump_grafiikat.py

Nothing written here is committed or distributed. The generated PNGs are for
reading how the original presentation works; the remake implements its own
versions and reads everything at runtime from the player's installation.

Uses only stdlib + the project's own sclib/shp decoders (no Pillow needed).
"""
import os, struct, sys, zlib

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import sclib
from shp import frames, decode_frame

ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "alkuperainen_purku", "grafiikat")
RAW = os.path.join(OUT, "raaka")
PAKS = [
    ("GAMEFLOW/OPTSHPS.PAK", False), ("GAMEFLOW/CONVSHPS.PAK", False),
    ("GAMEFLOW/OPTSHPS2.PAK", True), ("GAMEFLOW/CONVSHP2.PAK", True),
]
B2 = {}  # Tactical Operations TRE, loaded in main()
OBJECT_HINTS = ["F16PITXP", "F22PIT", "F16DES", "MIG21", "MIG29",
                "MIRAGE", "C130", "STRIBASE", "AMRAAM", "MK82"]


def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xffffffff)


def write_png(path, w, h, rgba):
    raw = b"".join(b"\0" + bytes(rgba[y * w * 4:(y + 1) * w * 4]) for y in range(h))
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n")
        f.write(chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)))
        f.write(chunk(b"IDAT", zlib.compress(raw, 9)))
        f.write(chunk(b"IEND", b""))


def vga_palette():
    data = sclib.get("PALETTE/PALETTE.IFF")
    i = data.find(b"PALT")
    if i < 0:
        raise RuntimeError("PALT chunk not found")
    base = i + 12  # tag + size + 4-byte PALT header
    return [tuple(min(255, data[base + 3 * k + c] * 4) for c in range(3)) for k in range(256)]


def get_blob(name, tactical=False):
    key = "..\\..\\DATA\\" + name.replace("/", "\\")
    return B2[key] if tactical and key in B2 else sclib.get(name)


def dump_shapes(name, palette, tactical=False):
    blob = get_blob(name, tactical)
    os.makedirs(os.path.join(RAW, name.strip("/").replace("/", "_")), exist_ok=True)
    with open(os.path.join(RAW, name.strip("/").replace("/", "_"), "pak.bin"), "wb") as f:
        f.write(blob)
    folder = os.path.join(OUT, name.strip("/").replace("/", "_").replace(".", "_"))
    os.makedirs(folder, exist_ok=True)
    made = 0
    for idx, (entry, flag) in enumerate(sclib.pak(blob)):
        try:
            raw = sclib.lzw(entry[4:]) if flag == 0x20 else entry
            frames_list = frames(raw)
        except Exception:
            continue
        for fi, frame in enumerate(frames_list):
            try:
                w, h, img = decode_frame(frame)
            except Exception:
                continue
            if w <= 0 or h <= 0 or w * h > 2_000_000:
                continue
            rgba = bytearray(w * h * 4)
            for (x, y), c in img.items():
                if 0 <= x < w and 0 <= y < h and c < 256:
                    o = (y * w + x) * 4
                    rgba[o:o + 4] = bytes(palette[c]) + b"\xff"
            write_png(os.path.join(folder, "%03d_%02d.png" % (idx, fi)), w, h, rgba)
            made += 1
    print("%s: %d PNG frames" % (name, made))
    return made


def main():
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(RAW, exist_ok=True)
    pal = vga_palette()
    strip = bytearray(256 * 16 * 4)
    for k, rgb in enumerate(pal):
        for x in range(16):
            o = ((x) + k * 16 * 16) * 4
            strip[o:o + 4] = bytes(rgb) + b"\xff"
    write_png(os.path.join(OUT, "paletti.png"), 16, 256, strip)
    total = 0
    global B2
    B2 = sclib.tre(sclib.isofile("/TOBIGTRE.TRE"))
    for name, tactical in PAKS:
        try:
            total += dump_shapes(name, pal, tactical)
        except Exception as exc:
            print("SKIP %s: %s" % (name, exc))
    # A readable inventory of original 3D object files and a small curated set
    # of raw IFFs; the remake's own readers parse the rest at runtime.
    lines = []
    for path in sorted(sclib.files):
        if path.upper().startswith("/OBJECTS/"):
            lines.append("%s  %d bytes" % (path, sclib.files[path][2]))
    for path in sorted(B2):
        up = path.upper()
        if up.startswith("/OBJECTS/") or "\\OBJECTS\\" in up:
            lines.append("TO " + path + "  %d bytes" % len(B2[path]))
    with open(os.path.join(OUT, "objektit.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    for path in sorted(sclib.files):
        up = path.upper()
        if not up.startswith("/OBJECTS/"):
            continue
        if any(h in up for h in OBJECT_HINTS):
            with open(os.path.join(RAW, os.path.basename(path)), "wb") as f:
                f.write(sclib.isofile(path))
    with open(os.path.join(OUT, "LUEMINUT.txt"), "w", encoding="utf-8") as f:
        f.write("PAIKALLINEN, EI JAETA. Tämä kansio on .gitignore:ssa.\n")
        f.write("Alkuperäisestä asennuksesta puretut grafiikat (VGA-paletti, SHP-muotiset kuvat).\n")
        f.write("Käytä vain lukemiseen miten alkuperäinen esitys toimii; oma toteutus on game/:ssa.\n")
        f.write("paletti.png = 256 väriä, <PAK>/NNN_FF.png = kuva N, frame F.\n")
        f.write("raaka/ = raakoja PAK- ja IFF-tiedostoja, objektit.txt = OBJECTS-luettelo.\n")
        f.write("Uudelleen: SC_GAME_DIR=<asennus> python tools/cutscenes/dump_grafiikat.py\n")
    print("graphics: %d frames -> %s" % (total, OUT))


if __name__ == "__main__":
    main()
