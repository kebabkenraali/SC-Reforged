"""Compares every recorded cut-scene timeline against the recorded display list.

usage: compare_all.py [count]

Runs tools/cutscenes/compare.py --trace-reference for each game/data/cutscenes
timeline (midN / estN / transN), writes the side-by-side sheets under
tmp/vertailu/<name>/ and appends the differing-pixel summary to
tmp/vertailu.txt. Needs SC_GAME_DIR pointing at the player's installation.
The summary images still need a human look; this only automates the numbers.
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
COMPARE = os.path.join(ROOT, 'tools', 'cutscenes', 'compare.py')
TIMELINES = os.path.join(ROOT, 'game', 'data', 'cutscenes')
SUMMARY = os.path.join(ROOT, 'tmp', 'vertailu.txt')


def arg_for(name):
    if name.startswith('est'):
        return 'e' + name[3:]
    if name.startswith('trans'):
        return 't' + name[5:]
    if name.startswith('mid'):
        return name[3:]
    return None


def main():
    count = sys.argv[1] if len(sys.argv) > 1 else '6'
    os.makedirs(os.path.join(ROOT, 'tmp'), exist_ok=True)
    names = sorted(f[:-5] for f in os.listdir(TIMELINES) if f.endswith('.json'))
    results = []
    for name in names:
        arg = arg_for(name)
        if arg is None:
            continue
        out = os.path.join(ROOT, 'tmp', 'vertailu', name)
        try:
            p = subprocess.run(
                [sys.executable, COMPARE, name, arg, out, count, '--trace-reference'],
                capture_output=True, text=True, timeout=1800)
            worst = '-'
            for line in p.stdout.splitlines():
                if 'worst' in line:
                    worst = line.strip()
            if p.returncode != 0:
                worst = 'FAILED rc=%d %s' % (p.returncode, p.stderr.strip().splitlines()[-1] if p.stderr.strip() else '')
        except subprocess.TimeoutExpired:
            worst = 'TIMEOUT'
        results.append((name, worst))
        with open(SUMMARY, 'a', encoding='utf-8') as log:
            log.write('%s: %s\n' % (name, worst))
        print('%s: %s' % (name, worst), flush=True)
    print('done %d timelines' % len(results), flush=True)


if __name__ == '__main__':
    main()
