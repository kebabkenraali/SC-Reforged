#!/usr/bin/env python3
"""Ehdokaskenttien etsintä tallennusmatriisista (Save Matrix).

Käyttö:
    python save_candidate_finder.py SAVE_00 SAVE_01 SAVE_02 ... [--out candidates.csv]

Jokainen tallennus on yksi skenaario (fresh, mission start, success, ...).
Tulostaa offsetit, jotka muuttuvat useammassa kuin yhdessä siirtymässä
(ensimmäisestä tallennuksesta), arvot järjestyksessä ja montako kertaa
offset on muuttunut. Tällaiset offsetit ovat vahvoja kenttäehdokkaita.
"""
from __future__ import annotations

import argparse
import csv
from collections import defaultdict
from pathlib import Path


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("saves", nargs="+", type=Path)
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    blobs = [p.read_bytes() for p in args.saves]
    base = blobs[0]
    if any(len(b) != len(base) for b in blobs):
        raise SystemExit("tallennusten koot eroavat - ei vertailukelpoisia")
    changes: dict[int, list[tuple[int, int]]] = defaultdict(list)  # offset -> [(save_idx, value)]
    for idx, blob in enumerate(blobs[1:], start=1):
        for off, (x, y) in enumerate(zip(base, blob)):
            if x != y:
                changes[off].append((idx, y))
    rows = []
    for off in sorted(changes):
        entries = changes[off]
        values = [base[off]] + [v for _, v in entries]
        rows.append({
            "offset": f"{off:04X}",
            "count": len(entries),
            "values": ",".join(f"{v:02X}" for v in values),
        })
    rows.sort(key=lambda r: (-r["count"], r["offset"]))
    header = f"{'offset':>6} {'count':>5}  values"
    print(header)
    for r in rows:
        print(f"{r['offset']:>6} {r['count']:>5}  {r['values']}")
    if args.out:
        with args.out.open("w", newline="", encoding="utf-8") as fh:
            writer = csv.DictWriter(fh, fieldnames=["offset", "count", "values"])
            writer.writeheader()
            writer.writerows(rows)
        print(f"--- kirjoitettu {args.out} ({len(rows)} ehdokasta)")


if __name__ == "__main__":
    main()
