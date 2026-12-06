"""Origin Systems RLE codecs used by Wing Commander / Strike Commander.

Two related schemes appear in the original data:

1. SHAPE RLE ("line records") - sprites, cockpit art, face close-ups.
   A frame starts with four i16 values (x2, x1, y1, y2), followed by line
   records: u16 key (count<<1, bit0 = compressed), i16 dx, i16 dy, then
   either raw palette indices or (run-length, value) pairs. Background
   pixels are simply absent - the shape is transparent there.
   This is the decoder already proven by tools/cutscenes/shp.py.

2. SCREEN RLE ("code based") - full-frame 320x200 images and animation
   frame deltas. Each control byte has the high bit set for a skip
   (transparent) run and clear for a literal run; the low 7 bits are the
   count. Runs never cross a scanline.

Everything here is pure Python and needs no original game bytes to run;
tests feed it frames read from the player's installation at runtime.
"""
import struct

__all__ = [
    "decode_shape", "encode_shape", "decode_screen", "encode_screen",
    "ShapeError", "ScreenError",
]


class ShapeError(ValueError):
    pass


class ScreenError(ValueError):
    pass


def decode_shape(frame):
    """Decode one SHAPE frame. Returns (width, height, {(x, y): palette})."""
    if len(frame) < 8:
        raise ShapeError("frame shorter than the 8-byte header")
    x2, x1, y1, y2 = struct.unpack_from("<hhhh", frame, 0)
    width = x1 + x2 + 1
    height = y1 + y2 + 1
    if width <= 0 or height <= 0 or width > 4096 or height > 4096:
        raise ShapeError("implausible shape dimensions %dx%d" % (width, height))
    px = {}
    i = 8
    while i + 2 <= len(frame):
        key = struct.unpack_from("<H", frame, i)[0]
        i += 2
        if key == 0:
            break
        if i + 4 > len(frame):
            raise ShapeError("truncated line record")
        dx, dy = struct.unpack_from("<hh", frame, i)
        i += 4
        count = key >> 1
        x, y = dx + x1, dy + y1
        if key & 1:
            end = x + count
            while x < end:
                if i >= len(frame):
                    raise ShapeError("truncated RLE run")
                b = frame[i]
                i += 1
                n = b >> 1
                if b & 1:
                    if i >= len(frame):
                        raise ShapeError("truncated RLE value")
                    c = frame[i]
                    i += 1
                    for k in range(n):
                        px[(x + k, y)] = c
                else:
                    if i + n > len(frame):
                        raise ShapeError("truncated RLE literals")
                    for k in range(n):
                        px[(x + k, y)] = frame[i + k]
                    i += n
                x += n
        else:
            if i + count > len(frame):
                raise ShapeError("truncated literal run")
            for k in range(count):
                px[(x + k, y)] = frame[i + k]
            i += count
    return width, height, px


def encode_shape(width, height, px, transparent=0):
    """Encode {(x, y): palette} into a single SHAPE frame.

    A record covers one contiguous visible span on one line. Its u16 key is
    (count << 1) | 1; the data is one or more literal sub-runs of at most 127
    bytes (a sub-run byte of (n << 1) means "n literal bytes follow").
    """
    out = bytearray(struct.pack("<hhhh", width - 1, 0, 0, height - 1))
    for y in range(height):
        x = 0
        while x < width:
            if px.get((x, y), transparent) == transparent:
                x += 1
                continue
            start = x
            run = bytearray()
            while x < width and px.get((x, y), transparent) != transparent:
                run.append(px[(x, y)])
                x += 1
            sub = bytearray()
            off = 0
            while off < len(run):
                n = min(127, len(run) - off)
                sub += bytes((n << 1,)) + run[off:off + n]
                off += n
            out += struct.pack("<Hhh", (len(run) << 1) | 1, start, y)
            out += sub
    out += struct.pack("<H", 0)
    return bytes(out)


def decode_screen(data, width=320, height=200, transparent=None):
    """Decode code-based RLE. Returns {index: palette_byte}; `index` is row-major.

    control & 0x80 -> skip (no pixels written, optionally `transparent`)
    control & 0x7f -> count of literal palette bytes
    A run never crosses a scanline; a code at the end of a row consumes the
    remaining pixels of that row only.
    """
    out = {}
    i = 0
    pos = 0
    total = width * height
    while pos < total and i < len(data):
        code = data[i]
        i += 1
        count = code & 0x7F
        row_end = ((pos // width) + 1) * width
        count = min(count, row_end - pos)
        if code & 0x80:
            if transparent is not None:
                for k in range(count):
                    out[pos + k] = transparent
        else:
            if i + count > len(data):
                raise ScreenError("truncated literal run")
            for k in range(count):
                out[pos + k] = data[i + k]
            i += count
        pos += count
    return out


def encode_screen(pixels, width=320, height=200, transparent=None):
    """Encode a flat palette-index sequence with code-based RLE."""
    if len(pixels) != width * height:
        raise ScreenError("pixel count does not match dimensions")
    out = bytearray()
    for row in range(height):
        pos = row * width
        while pos < (row + 1) * width:
            if transparent is not None and pixels[pos] == transparent:
                run = 0
                while (pos + run < (row + 1) * width and
                       pixels[pos + run] == transparent):
                    run += 1
                while run > 0:
                    n = min(run, 127)
                    out.append(0x80 | n)
                    run -= n
                    pos += n
                continue
            run = 0
            while (pos + run < (row + 1) * width and
                   (transparent is None or pixels[pos + run] != transparent)):
                run += 1
            while run > 0:
                n = min(run, 127)
                out.append(n)
                out += bytes(pixels[pos:pos + n])
                run -= n
                pos += n
    return bytes(out)
