"""Command line front end for the Origin RLE codecs.

Examples (from the repo root):

  python -m tools.origin_rle.cli --selftest
  python -m tools.origin_rle.cli shape frame.bin out.png --palette palette.raw
  python -m tools.origin_rle.cli screen frame.bin out.png --width 320 --height 200

The palette file is a raw 768-byte VGA palette (256 x RGB). If omitted, a
greyscale ramp is used so the shape is still visible.
"""
import argparse
import os
import struct
import sys
import zlib

from . import rle


def write_png(path, width, height, palette):
    """Minimal 8-bit indexed PNG writer (no third-party dependency)."""
    raw = b"".join(b"\0" + bytes(width) for _ in range(height))
    def chunk(tag, data):
        return (struct.pack(">I", len(data)) + tag + data +
                struct.pack(">I", zlib.crc32(tag + data) & 0xffffffff))
    plte = bytes(palette[:768])
    img = (b"\x89PNG\r\n\x1a\n" +
           chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 3, 0, 0, 0)) +
           chunk(b"PLTE", plte) +
           chunk(b"IDAT", zlib.compress(raw)) +
           chunk(b"IEND", b""))
    with open(path, "wb") as f:
        f.write(img)


def write_rgba_png(path, width, height, px, palette, transparent=0):
    raw = bytearray()
    for y in range(height):
        raw.append(0)
        for x in range(width):
            c = px.get((x, y), transparent)
            raw += bytes(palette[c * 3:c * 3 + 3])
    def chunk(tag, data):
        return (struct.pack(">I", len(data)) + tag + data +
                struct.pack(">I", zlib.crc32(tag + data) & 0xffffffff))
    img = (b"\x89PNG\r\n\x1a\n" +
           chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)) +
           chunk(b"IDAT", zlib.compress(bytes(raw))) +
           chunk(b"IEND", b""))
    with open(path, "wb") as f:
        f.write(img)


def load_palette(path):
    if not path:
        return bytes(v for i in range(256) for v in (i, i, i))
    with open(path, "rb") as f:
        data = f.read()
    if len(data) < 768:
        raise ValueError("palette must be at least 768 bytes")
    return data[:768]


def selftest():
    # SHAPE round trip: two lines, a literal run and a repeated run.
    px = {(x, 0): 5 for x in range(3, 20)}
    px.update({(x, 1): 9 for x in range(0, 6)})
    enc = rle.encode_shape(32, 4, px)
    w, h, dec = rle.decode_shape(enc)
    assert (w, h) == (32, 4) and dec == px, "shape round trip failed"
    # SCREEN round trip with skips.
    src = bytearray(320 * 200)
    for x in range(40, 100):
        src[10 * 320 + x] = 7
    enc = rle.encode_screen(src, transparent=0)
    dec = rle.decode_screen(enc, transparent=0)
    assert dec == dict(enumerate(src)), "screen round trip failed"
    print("RLE selftest: PASS (shape + screen, encode/decode)")


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("mode", choices=["shape", "screen", "selftest"])
    ap.add_argument("input", nargs="?")
    ap.add_argument("output", nargs="?")
    ap.add_argument("--palette", help="raw 768-byte VGA palette")
    ap.add_argument("--width", type=int, default=320)
    ap.add_argument("--height", type=int, default=200)
    ap.add_argument("--frame", type=int, default=0,
                    help="shape frame index (default 0)")
    args = ap.parse_args(argv)

    if args.mode == "selftest":
        selftest()
        return 0
    if not args.input or not args.output:
        ap.error("input and output are required for shape/screen")
    pal = load_palette(args.palette)
    data = open(args.input, "rb").read()
    if args.mode == "shape":
        # SHAPE container: u32 size, u32 frame offsets.
        if len(data) >= 8:
            first = struct.unpack_from("<I", data, 4)[0]
            if 0 < first <= len(data) and first % 4 == 0:
                offs = [struct.unpack_from("<I", data, i)[0]
                        for i in range(4, first, 4)]
                offs.append(len(data))
                if all(0 <= o < len(data) for o in offs):
                    data = data[offs[args.frame]:offs[args.frame + 1]]
        w, h, px = rle.decode_shape(data)
        write_rgba_png(args.output, w, h, px, pal)
        print("shape: %dx%d, %d painted pixels -> %s" %
              (w, h, len(px), args.output))
    else:
        px = rle.decode_screen(data, args.width, args.height)
        write_png(args.output, args.width, args.height,
                  [px.get(i, 0) for i in range(args.width * args.height)])
        print("screen: %dx%d -> %s" % (args.width, args.height, args.output))
    return 0


if __name__ == "__main__":
    sys.exit(main())
