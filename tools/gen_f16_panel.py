"""Generate a clean F-16 cockpit front-panel background for the photo/virtual
cockpit. Unlike a real cockpit photograph, this panel has EMPTY dark recesses at
exactly the positions where the live gauges (ADI ball, radar, stores, speed,
altitude, comm) are drawn by cockpit_instruments.gd, so nothing is double-drawn
over painted-on instruments.

The recess layout mirrors cockpit_instruments.gd PHOTO constant:
    speed 0.4375,0.905 0.094x0.15   alti 0.55,0.905 0.094x0.15   raws 0.319,0.64 0.1125x0.16
    mfd_l 0.32,0.52 0.18x0.26   mfd_r 0.68,0.52 0.18x0.26   comm 0.50,0.84 0.52x0.06

The speed/altitude positions come from the original FORM:INST INFO values
(AIRS x=125 left, ALTI x=161 right, both y=166 on a 320x200 screen).

The raws recess is at the position the original game draws its radar scope
(FORM:INST:RAWS:INFO x=84 y=112 on a 320x200 screen, NORM shape 36x32).

Output: game/textures/f16_cockpit_panel.png  (1600x900, no original game art)
    python tools/gen_f16_panel.py
"""
import os
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "textures", "f16_cockpit_panel.png")
W, H = 1600, 900

# (key, cx, cy, wfrac, hfrac) — same as cockpit_instruments.gd PHOTO.
RECESSES = [
    ("speed", 0.4375, 0.905, 0.094, 0.15),
    ("alti",  0.55, 0.905, 0.094, 0.15),
    ("raws",  0.319, 0.64, 0.1125, 0.16),
    ("mfd_l", 0.32, 0.52, 0.18, 0.26),
    ("mfd_r", 0.68, 0.52, 0.18, 0.26),
    ("comm",  0.50, 0.84, 0.52, 0.06),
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

    # Recessed bezels at each live-gauge position.
    for key, cx, cy, wf, hf in RECESSES:
        cxp, cyp = cx * W, cy * H
        pw, ph = wf * W, hf * H
        bx0, by0 = cxp - pw / 2 - 8, cyp - ph / 2 - 8
        bx1, by1 = cxp + pw / 2 + 8, cyp + ph / 2 + 8
        # Outer bezel frame.
        rr(d, [bx0, by0, bx1, by1], 12, fill=(24, 28, 30),
           outline=(70, 78, 82), width=3)
        # Recessed well (near-black) — the live gauge draws inside this.
        rr(d, [bx0 + 6, by0 + 6, bx1 - 6, by1 - 6], 8, fill=(6, 8, 9),
           outline=(12, 14, 16), width=2)
        # Top-inner shadow highlight so the well reads as recessed.
        d.line([(bx0 + 10, by0 + 8), (bx1 - 10, by0 + 8)], fill=(78, 86, 90), width=2)
        # Corner screws.
        for sx, sy in [(bx0 + 10, by0 + 10), (bx1 - 10, by0 + 10),
                       (bx0 + 10, by1 - 10), (bx1 - 10, by1 - 10)]:
            d.ellipse([sx - 3, sy - 3, sx + 3, sy + 3], fill=(90, 98, 102))

    # Panel seams and rivets for texture.
    for x in [0.20, 0.40, 0.60, 0.80]:
        xp = int(x * W)
        d.line([(xp, int(0.11 * H)), (xp, int(0.94 * H))], fill=(33, 38, 41), width=1)
    for gy in [0.42, 0.70]:
        gp = int(gy * H)
        d.line([(panel[0] + 10, gp), (panel[2] - 10, gp)], fill=(33, 38, 41), width=1)

    # Soft vignette so edges fall into shadow.
    vign = Image.new("L", (W, H), 0)
    vd = ImageDraw.Draw(vign)
    vd.ellipse([-0.25 * W, -0.35 * H, 1.25 * W, 1.35 * H], fill=255)
    vign = vign.filter(ImageFilter.GaussianBlur(140))
    dark = Image.new("RGB", (W, H), (0, 0, 0))
    img = Image.composite(img, dark, vign)

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    img.save(OUT)
    print("wrote", OUT, "(%dx%d)" % (W, H))


if __name__ == "__main__":
    main()
