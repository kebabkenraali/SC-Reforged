#!/usr/bin/env python3
"""Builds an animated GIF from a sequence of PNG frames (presentation video).

Usage:
    python make_gif.py <input_dir_or_glob> <out.gif> [--fps 4] [--scale 1.0] [--max N]

Frames are sorted by name. Output is a looping GIF usable in PowerPoint,
browsers and chat - no ffmpeg required.
"""
from __future__ import annotations

import argparse
import glob
import os

from PIL import Image


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("inputs", nargs="+", help="directories, globs or explicit files")
    ap.add_argument("--out", required=True, help="output .gif path")
    ap.add_argument("--fps", type=float, default=4.0)
    ap.add_argument("--scale", type=float, default=1.0)
    ap.add_argument("--max", type=int, default=0, help="max frames (0 = all)")
    ap.add_argument("--start", type=int, default=0, help="skip the first N frames")
    args = ap.parse_args()

    files: list[str] = []
    for spec in args.inputs:
        if os.path.isdir(spec):
            files.extend(sorted(glob.glob(os.path.join(spec, "*.png"))))
            files.extend(sorted(glob.glob(os.path.join(spec, "*.jpg"))))
        elif os.path.isfile(spec):
            files.append(spec)
        else:
            files.extend(sorted(glob.glob(spec)))
    files = files[args.start:]
    if args.max > 0:
        files = files[: args.max]
    if not files:
        raise SystemExit("no frames found")

    frames: list[Image.Image] = []
    for f in files:
        im = Image.open(f).convert("P", palette=Image.ADAPTIVE, colors=256)
        if args.scale != 1.0:
            im = im.resize(
                (int(im.width * args.scale), int(im.height * args.scale)),
                Image.LANCZOS,
            )
        frames.append(im)

    duration = max(1, int(round(1000.0 / args.fps)))
    frames[0].save(
        args.out,
        save_all=True,
        append_images=frames[1:],
        duration=duration,
        loop=0,
        optimize=True,
    )
    size_kb = os.path.getsize(args.out) // 1024
    print(f"{args.out}: {len(frames)} frames, {duration} ms/frame, {size_kb} KB")


if __name__ == "__main__":
    main()
