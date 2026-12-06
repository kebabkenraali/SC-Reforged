"""Render a recorded cut-scene into LOCAL-ONLY MP4 (and optionally OGV).

    SC_GAME_DIR=C:/AI_Projektit/SC-REFORGED python tools/cutscenes/render_mp4.py est0

Frames are decoded from the player's own installation with this project's
readers; ffmpeg only encodes them. Output goes under alkuperainen_purku/videot/
(gitignored). The MP4 is a local reference/backup format; Godot 4's built-in
VideoStreamTheora plays OGV, so --ogv writes the in-game playable version too.

The generated files are derived from the original game. Never commit, package
or distribute them. The player generates them locally from their own media.
"""
import argparse, glob, json, os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
TIMELINES = os.path.join(ROOT, "game", "data", "cutscenes")
OUT_ROOT = os.path.join(ROOT, "alkuperainen_purku", "videot")


def find_ffmpeg(explicit):
    if explicit and os.path.exists(explicit):
        return explicit
    for p in ("C:/Program Files/Hybrid/64bit/ffmpeg.exe",
              "C:/Program Files/Hybrid/32bit/ffmpeg.exe"):
        if os.path.exists(p):
            return p
    return shutil.which("ffmpeg")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("name", help="timeline name, e.g. mid1 / est0 / trans0")
    ap.add_argument("--fps", type=float, default=12.0)
    ap.add_argument("--scale", type=float, default=2.0)
    ap.add_argument("--sharp", type=float, default=0.7)
    ap.add_argument("--ogv", action="store_true", help="also write .ogv for Godot")
    ap.add_argument("--ffmpeg", default="")
    ap.add_argument("--outdir", default="")
    ap.add_argument("--frames", default="", help="explicit comma-separated ms times (test)")
    args = ap.parse_args()

    ffmpeg = find_ffmpeg(args.ffmpeg)
    if not ffmpeg:
        raise SystemExit("ffmpeg not found; pass --ffmpeg <path>")
    src = os.path.join(TIMELINES, args.name + ".json")
    if not os.path.exists(src):
        raise SystemExit("no timeline: " + src)
    data = json.load(open(src, encoding="utf-8"))
    end = max(int(op[0]) for op in data["ops"])
    if args.frames:
        times = [int(x) for x in args.frames.split(",")]
    else:
        step = max(1, int(1000 / args.fps))
        times = list(range(0, end + 1, step))
    out = args.outdir or os.path.join(OUT_ROOT, args.name)
    os.makedirs(out, exist_ok=True)

    tmp = tempfile.mkdtemp(prefix="sc_frames_")
    try:
        prefix = os.path.join(tmp, "f")
        cmd = [sys.executable, os.path.join(HERE, "render_tl.py"), src,
               ",".join(str(t) for t in times), prefix]
        print("rendering %d frames from %s" % (len(times), args.name), flush=True)
        subprocess.check_call(cmd, cwd=HERE)
        raw = sorted(glob.glob(prefix + "_*.png"))
        if not raw:
            raise SystemExit("render_tl.py produced no frames")
        seq = os.path.join(tmp, "seq")
        os.makedirs(seq, exist_ok=True)
        for i, f in enumerate(raw):
            shutil.copyfile(f, os.path.join(seq, "frame_%05d.png" % i))
        w, h = 320, 200
        sw, sh = int(w * args.scale) & ~1, int(h * args.scale) & ~1
        vf = "scale=%d:%d:flags=lanczos" % (sw, sh)
        if args.sharp > 0:
            vf += ",unsharp=5:5:%.2f:5:5:0.0" % args.sharp
        vf += ",format=yuv420p"
        base = [ffmpeg, "-y", "-hide_banner", "-loglevel", "error",
                "-framerate", str(args.fps), "-i", os.path.join(seq, "frame_%05d.png")]
        mp4 = os.path.join(out, args.name + ".mp4")
        print("encoding", mp4, flush=True)
        subprocess.check_call(base + ["-vf", vf, "-c:v", "libx264",
                                      "-preset", "medium", "-crf", "18",
                                      "-movflags", "+faststart", mp4])
        if args.ogv:
            ogv = os.path.join(out, args.name + ".ogv")
            print("encoding", ogv, flush=True)
            subprocess.check_call(base + ["-vf", vf, "-c:v", "libtheora",
                                          "-qscale:v", "7", ogv])
        manifest = {"name": args.name, "fps": args.fps, "frames": len(raw),
                    "scale": args.scale, "width": sw, "height": sh,
                    "mp4": os.path.basename(mp4),
                    "ogv": args.name + ".ogv" if args.ogv else None}
        with open(os.path.join(out, "video_manifest.json"), "w", encoding="utf-8") as f:
            json.dump(manifest, f, indent=2)
        print("done: %s (%dx%d, %d frames)" % (mp4, sw, sh, len(raw)))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    main()
