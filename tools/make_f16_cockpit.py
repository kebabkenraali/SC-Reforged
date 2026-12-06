"""Compose a new flat F-16 cockpit background from a public-domain cockpit
photo and the instrument cutouts rendered from the player's original data.

    python tools/make_f16_cockpit.py

Outputs (gitignored shots/):
  f16_cockpit_bg.png  - upscaled photo only
  f16_cockpit_v2.png  - photo + instruments at the original CKPT-style layout
No original game art is stored in the project; the instrument PNGs come from
shots/instruments/ and are regenerated with tools/render_cockpit_parts.gd.
"""
import os
from PIL import Image, ImageOps, ImageEnhance, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHOTS = os.path.join(ROOT, "shots")
BG = os.path.join(SHOTS, "reference", "f16_cockpit_pd.jpg")
PARTS = os.path.join(SHOTS, "instruments")
W, H = 1600, 900

# (file, centre x, centre y, width, height) as fractions of the 1600x900 stage.
LAYOUT = [
    ("hud.png",   0.50, 0.13, 0.52, 0.20),
    ("raws.png",  0.50, 0.28, 0.16, 0.26),
    ("speed.png", 0.31, 0.25, 0.10, 0.20),
    ("alti.png",  0.69, 0.25, 0.10, 0.20),
    ("mfd_l.png", 0.32, 0.52, 0.18, 0.26),
    ("mfd_r.png", 0.68, 0.52, 0.18, 0.26),
    ("comm.png",  0.50, 0.84, 0.52, 0.06),
]


def main():
    base = Image.open(BG).convert("RGB")
    base = ImageOps.fit(base, (W, H), Image.Resampling.LANCZOS, centering=(0.5, 0.45))
    base = ImageEnhance.Contrast(base).enhance(1.12)
    base = ImageEnhance.Sharpness(base).enhance(1.6)
    base.save(os.path.join(SHOTS, "f16_cockpit_bg.png"))
    out = base.copy()
    for name, cx, cy, fw, fh in LAYOUT:
        path = os.path.join(PARTS, name)
        if not os.path.exists(path):
            print("missing", path)
            continue
        part = Image.open(path).convert("RGBA")
        pw, ph = int(W * fw), int(H * fh)
        part = part.resize((pw, ph), Image.Resampling.LANCZOS)
        x = int(W * cx - pw / 2)
        y = int(H * cy - ph / 2)
        out.paste(part, (x, y), part)
    out.save(os.path.join(SHOTS, "f16_cockpit_v2.png"))
    print("wrote f16_cockpit_bg.png and f16_cockpit_v2.png (%dx%d)" % (W, H))


if __name__ == "__main__":
    main()
