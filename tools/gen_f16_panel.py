"""Generate a clean F-16 cockpit front-panel background for the photo/virtual
cockpit. Unlike a real cockpit photograph, this panel has REAL TRANSPARENT
CUT-OUTS at exactly the positions where the live modules (ADI ball, radar,
stores, speed, altitude, ICP, ANN) are drawn by cockpit_instruments.gd, so the
instruments sit physically recessed inside the panel instead of being decals
painted on top of it.

The cut-out layout is the single source of truth mirrored from
cockpit_instruments.gd PHOTO constant (centre and size as fractions of the
panel plane):
    speed 0.4375,0.905 0.075x0.1333    alti 0.55,0.905 0.075x0.1333
    raws  0.319,0.64   0.09x0.16       mfd_l 0.32,0.42 0.15x0.2665
    mfd_r 0.68,0.42    0.15x0.2665     comm  0.50,0.77 0.20x0.111
    mwarn 0.50,0.22    0.20x0.0888
Each hole keeps the module's native framebuffer aspect so the live screen is
never stretched.

Output: game/textures/f16_cockpit_panel.png  (1600x900 RGBA, no original art)
    python tools/gen_f16_panel.py
"""
import os
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "textures", "f16_cockpit_panel.png")
W, H = 1600, 900

# (key, cx, cy, wfrac, hfrac) — exactly cockpit_instruments.gd PHOTO.
RECESSES = [
    ("speed", 0.4375, 0.905, 0.075, 0.1333),
    ("alti",  0.55,   0.905, 0.075, 0.1333),
    ("raws",  0.319,  0.64,  0.09,  0.16),
    ("mfd_l", 0.32,   0.42,  0.15,  0.2665),
    ("mfd_r", 0.68,   0.42,  0.15,  0.2665),
    ("comm",  0.50,   0.77,  0.20,  0.111),
    ("mwarn", 0.50,   0.26,  0.20,  0.0888),
]


def rr(draw, box, r, fill=None, outline=None, width=1):
    draw.rounded_rectangle(box, radius=r, fill=fill, outline=outline, width=width)


def main():
    img = Image.new("RGB", (W, H), (20, 24, 26))
    d = ImageDraw.Draw(img)

    # Vertical gradient base (dark instrument-panel grey).
    for y in range(H):
        t = y / H
        c = (int(34 - 12 * t), int(40 - 14 * t), int(44 - 15 * t))
        d.line([(0, y), (W, y)], fill=c)

    # Glareshield across the top.
    d.rectangle([0, 0, W, int(0.075 * H)], fill=(10, 12, 13))
    d.line([(0, int(0.075 * H)), (W, int(0.075 * H))], fill=(58, 64, 66), width=3)

    # Canopy corner bows (subtle).
    d.arc([-260, -260, 360, 300], 20, 90, fill=(46, 52, 54), width=14)
    d.arc([W - 360, -260, W + 260, 300], 90, 160, fill=(46, 52, 54), width=14)

    # Side consoles: darker angled panels at the far edges.
    d.polygon([(0, int(0.09 * H)), (int(0.135 * W), int(0.16 * H)),
               (int(0.135 * W), int(0.94 * H)), (0, H)], fill=(16, 19, 21))
    d.polygon([(W, int(0.09 * H)), (W - int(0.135 * W), int(0.16 * H)),
               (W - int(0.135 * W), int(0.94 * H)), (W, H)], fill=(16, 19, 21))

    # Main instrument panel plate.
    panel = [int(0.155 * W), int(0.10 * H), int(0.845 * W), int(0.945 * H)]
    rr(d, panel, 26, fill=(40, 46, 50), outline=(64, 72, 76), width=3)
    # Subtle inner bevel.
    rr(d, [panel[0] + 6, panel[1] + 6, panel[2] - 6, panel[3] - 6], 20,
       outline=(28, 32, 35), width=2)

    # The UP-FRONT control / central column between the top cluster and the MFDs.
    upf = [int(0.40 * W), int(0.085 * H), int(0.60 * W), int(0.185 * H)]
    rr(d, upf, 10, fill=(30, 35, 38), outline=(54, 60, 63), width=2)

    # Opaque bezel frames around each live-module cut-out. The hole itself is
    # punched into the alpha mask below, so the frame reads as the raised rim
    # of a recessed instrument.
    holes = []
    for key, cx, cy, wf, hf in RECESSES:
        cxp, cyp = cx * W, cy * H
        pw, ph = wf * W, hf * H
        x0, y0 = cxp - pw / 2, cyp - ph / 2
        x1, y1 = cxp + pw / 2, cyp + ph / 2
        holes.append((x0, y0, x1, y1))
        # Outer bezel frame (opaque plate around the hole).
        rr(d, [x0 - 14, y0 - 14, x1 + 14, y1 + 14], 14, fill=(26, 30, 33),
           outline=(70, 78, 82), width=3)
        # Inner lip just around the cut, so the hole edge reads as a bevel.
        rr(d, [x0 - 6, y0 - 6, x1 + 6, y1 + 6], 8, fill=None,
           outline=(88, 96, 100), width=2)
        rr(d, [x0 - 3, y0 - 3, x1 + 3, y1 + 3], 5, fill=None,
           outline=(14, 16, 18), width=1)
        # Corner screws on the bezel.
        for sx, sy in [(x0 - 8, y0 - 8), (x1 + 8, y0 - 8),
                       (x0 - 8, y1 + 8), (x1 + 8, y1 + 8)]:
            d.ellipse([sx - 3, sy - 3, sx + 3, sy + 3], fill=(90, 98, 102))

    # Panel seams and rivets for texture.
    for x in [0.20, 0.40, 0.60, 0.80]:
        xp = int(x * W)
        d.line([(xp, int(0.11 * H)), (xp, int(0.94 * H))], fill=(33, 38, 41), width=1)
    for gy in [0.33, 0.60]:
        gp = int(gy * H)
        d.line([(panel[0] + 10, gp), (panel[2] - 10, gp)], fill=(33, 38, 41), width=1)

    # Soft vignette so edges fall into shadow.
    vign = Image.new("L", (W, H), 0)
    vd = ImageDraw.Draw(vign)
    vd.ellipse([-0.25 * W, -0.35 * H, 1.25 * W, 1.35 * H], fill=255)
    vign = vign.filter(ImageFilter.GaussianBlur(140))
    dark = Image.new("RGB", (W, H), (0, 0, 0))
    img = Image.composite(img, dark, vign)

    # Alpha mask: fully opaque panel with exact rectangular cut-outs at the
    # live-module rects (the instrument quads fill them edge to edge).
    mask = Image.new("L", (W, H), 255)
    md = ImageDraw.Draw(mask)
    for x0, y0, x1, y1 in holes:
        md.rectangle([round(x0), round(y0), round(x1) - 1, round(y1) - 1], fill=0)
    img = img.convert("RGBA")
    img.putalpha(mask)

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    img.save(OUT)
    print("wrote", OUT, "(%dx%d, %d cut-outs)" % (W, H, len(holes)))


if __name__ == "__main__":
    main()
