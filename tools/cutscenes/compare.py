"""Compares the Godot player with the original, frame by frame.

usage: compare.py name N|eN outdir [count] [--trace-reference]
Picks `count` moments spread over the timeline, renders them with the Godot
player (tests/vm_render.gd) and with the emulator (reference.py) or recorded
display-list renderer (render_tl.py), then prints the differing-pixel share.
A side-by-side sheet goes to outdir/sheet.png.
"""
import argparse, json, os, subprocess, sys
from PIL import Image, ImageChops

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
GODOT = os.path.join(ROOT, 'tools', 'godot', 'Godot_v4.7.2-stable_win64.exe')

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('name', help='timeline name, e.g. mid5 / est0 / trans0')
parser.add_argument('arg', help='original reference selector, e.g. 5 / e0 / t0')
parser.add_argument('outdir')
parser.add_argument('count', nargs='?', type=int, default=8)
parser.add_argument('--trace-reference', action='store_true',
                    help='use the recorded display list instead of running Unicorn')
args = parser.parse_args()
name, arg, out, count = args.name, args.arg, os.path.abspath(args.outdir), args.count
os.makedirs(out, exist_ok=True)
timeline = os.path.join(ROOT, 'game', 'data', 'cutscenes', name + '.json')
ops = json.load(open(timeline, encoding='utf-8'))['ops']
# the original returns right after its last frame (subtitle clears may come later)
end = max(o[0] for o in ops if o[1] != 'subtitle') - 200
copies = [o[0] for o in ops if o[1] == 'copy']
times = []
for k in range(1, count + 1):
    target = end * k / (count + 1)
    # sample just before a display update so both sides show a finished frame
    after = [c for c in copies if c >= target]
    times.append(int(after[0]) - 1 if after else int(target))
ts = ','.join(str(t) for t in times)
if args.trace_reference:
    renderer = os.path.join(os.path.dirname(__file__), 'render_tl.py')
    subprocess.run([sys.executable, renderer, timeline, ts, os.path.join(out, 'ref')], check=True)
else:
    reference = os.path.join(os.path.dirname(__file__), 'reference.py')
    subprocess.run([sys.executable, reference, arg, ts, out], check=True)
subprocess.run([GODOT, '--headless', '--path', os.path.join(ROOT, 'game'), '--script', 'res://tests/vm_render.gd', '--', name, ts, out],
               check=True, capture_output=True)
sheet = Image.new('RGB', (640, 200 * len(times)))
worst = 0.0
for i, t in enumerate(times):
    a = Image.open(os.path.join(out, 'ref_%06d.png' % t)).convert('RGB')
    b = Image.open(os.path.join(out, 'vm_%06d.png' % t)).convert('RGB')
    diff = ImageChops.difference(a, b).convert('L').point(lambda v: 255 if v > 24 else 0)
    share = sum(diff.histogram()[255:]) / (320 * 200)
    worst = max(worst, share)
    sheet.paste(a, (0, 200 * i)); sheet.paste(b, (320, 200 * i))
    print('%s t=%6d ms  differing pixels %5.1f %%' % (name, t, share * 100))
sheet.save(os.path.join(out, 'sheet.png'))
print('%s worst %.1f %%' % (name, worst * 100))
