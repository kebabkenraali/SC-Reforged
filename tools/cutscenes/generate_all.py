"""Generate MP4/OGV versions of every recorded cut-scene from the player's own
Strike Commander installation. Invoked automatically on first app use.

    python tools/cutscenes/generate_all.py --dir <game dir> --out <user data dir>

Outputs are local to the player (user:// in Godot), never in the repository.
Existing videos are skipped, so an interrupted run can be resumed.
"""
import argparse, glob, json, os, subprocess, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
TIMELINES = os.path.join(ROOT, "game", "data", "cutscenes")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dir", required=True, help="original Strike Commander installation")
    ap.add_argument("--out", required=True, help="output directory (player user data)")
    ap.add_argument("--fps", type=float, default=12.0)
    ap.add_argument("--scale", type=float, default=2.0)
    ap.add_argument("--ogv", action="store_true")
    ap.add_argument("--ffmpeg", default="")
    ap.add_argument("--max", type=int, default=0, help="limit for testing (0 = all)")
    args = ap.parse_args()

    os.makedirs(args.out, exist_ok=True)
    names = sorted(os.path.basename(p)[:-5] for p in glob.glob(os.path.join(TIMELINES, "*.json")))
    if args.max > 0:
        names = names[:args.max]
    env = os.environ.copy()
    env["SC_GAME_DIR"] = args.dir
    done, skipped = [], []
    t0 = time.time()
    for name in names:
        folder = os.path.join(args.out, name)
        mp4 = os.path.join(folder, name + ".mp4")
        manifest = os.path.join(folder, "video_manifest.json")
        if os.path.exists(mp4) and os.path.exists(manifest):
            skipped.append(name)
            continue
        cmd = [sys.executable, os.path.join(HERE, "render_mp4.py"), name,
               "--fps", str(args.fps), "--scale", str(args.scale),
               "--outdir", folder]
        if args.ogv:
            cmd.append("--ogv")
        if args.ffmpeg:
            cmd += ["--ffmpeg", args.ffmpeg]
        print("[cutscene] %s (%d/%d)" % (name, len(done) + 1, len(names)), flush=True)
        subprocess.check_call(cmd, cwd=HERE, env=env)
        done.append(name)
    marker = {"generated": done, "skipped": skipped, "fps": args.fps,
              "scale": args.scale, "ogv": args.ogv, "game_dir": args.dir,
              "seconds": int(time.time() - t0)}
    with open(os.path.join(args.out, "ready.json"), "w", encoding="utf-8") as f:
        json.dump(marker, f, indent=2)
    print("[cutscene] ready: %d generated, %d skipped, %ds" %
          (len(done), len(skipped), marker["seconds"]), flush=True)


if __name__ == "__main__":
    main()
