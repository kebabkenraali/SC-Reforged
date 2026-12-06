"""Render a recorded cut-scene timeline into a LOCAL-ONLY frame sheet/video.

    SC_GAME_DIR=C:/AI_Projektit/SC-REFORGED python tools/cutscenes/record_video.py est0

The frames are the player's own game art, decoded with this project's own
readers. Output goes to alkuperainen_purku/videot/ (gitignored) and must never
be committed, packaged or distributed. It is an optional local aid for testing
exact playback; the game itself still reads everything at runtime.

Requires Pillow for the sheet assembly (render_tl.py already uses it).
"""
import argparse, json, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
TIMELINES = os.path.join(ROOT, "game", "data", "cutscenes")
OUT_ROOT = os.path.join(ROOT, "alkuperainen_purku", "videot")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("name", help="timeline name without .json, e.g. mid1 / est0 / trans0")
    ap.add_argument("--fps", type=float, default=10.0)
    ap.add_argument("--max-ms", type=int, default=0, help="0 = full timeline")
    ap.add_argument("--frames", default="", help="explicit comma-separated millisecond timestamps")
    ap.add_argument("--samples", type=int, default=0,
                    help="evenly spaced snapshots including start and end")
    ap.add_argument("--columns", type=int, default=8)
    ap.add_argument("--gif", action="store_true", help="also write an animated GIF")
    ap.add_argument("--out-root", default=OUT_ROOT,
                    help="local output root (defaults to alkuperainen_purku/videot)")
    args = ap.parse_args()

    from PIL import Image

    path = os.path.join(TIMELINES, args.name + ".json")
    if not os.path.exists(path):
        raise SystemExit("no timeline: " + path)
    data = json.load(open(path, encoding="utf-8"))
    end = max(int(op[0]) for op in data["ops"])
    limit = args.max_ms if args.max_ms > 0 else end
    if args.frames:
        times = [int(x) for x in args.frames.split(",")]
    elif args.samples > 0:
        times = [limit] if args.samples == 1 else sorted({
            int(limit * i / (args.samples - 1)) for i in range(args.samples)})
    else:
        step = max(1, int(1000 / args.fps))
        times = list(range(0, limit + 1, step))
    out = os.path.join(os.path.abspath(args.out_root), args.name)
    os.makedirs(out, exist_ok=True)
    prefix = os.path.join(out, "frame")
    cmd = [sys.executable, os.path.join(HERE, "render_tl.py"), path,
           ",".join(str(t) for t in times), prefix]
    print("rendering %d frames -> %s" % (len(times), out), flush=True)
    subprocess.check_call(cmd, cwd=HERE)

    files = [f for f in sorted(os.listdir(out)) if f.startswith("frame_") and f.endswith(".png")]
    images = [Image.open(os.path.join(out, f)).convert("RGB") for f in files]
    if not images:
        raise SystemExit("render_tl.py produced no frames")
    w, h = images[0].size
    cols = max(1, args.columns)
    rows = (len(images) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * w, rows * h), (0, 0, 0))
    for i, im in enumerate(images):
        sheet.paste(im, ((i % cols) * w, (i // cols) * h))
    sheet.save(os.path.join(out, "sheet.png"))
    manifest = {"name": args.name, "fps": args.fps, "frames": len(files),
                "width": w, "height": h, "columns": cols, "times_ms": times,
                "sheet": "sheet.png", "frames_dir": "."}
    with open(os.path.join(out, "manifest.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2)
    if args.gif:
        images[0].save(os.path.join(out, "anim.gif"), save_all=True,
                       append_images=images[1:], duration=int(1000 / args.fps), loop=0)
    print("done: %d frames, sheet %dx%d -> %s" % (len(files), sheet.width, sheet.height, out))


if __name__ == "__main__":
    main()
