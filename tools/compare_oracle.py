#!/usr/bin/env python3
"""Oracle-artefaktien vertailu baselineen (Oracle PASS -ketjun runko).

Käyttö:
    python compare_oracle.py --baseline oracle_baselines/MISN_1A --candidate tmp/oracle/MISN_1A

Vertaa hakemiston JSON-artefaktit samannimisinä:
- spawns.json:  määrä täsmälleen, aika ±1 s, sijainti ±10 m  (protokolla v1.0)
- campaign.json: tarkat arvot (stage, results, missions_flown), cash 0-toleranssi
- muut JSON:t: rakenne-ero tulostetaan avainkohtaisesti

Exit 0 = kaikki rajojen sisällä tai baseline puuttuu; 1 = eroja.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

SPAWN_TIME_TOL = 1.0
SPAWN_POS_TOL = 10.0


def load(path: Path):
    return json.loads(path.read_text(encoding="utf-8"))


def compare_spawns(base: dict, cand: dict) -> list[str]:
    errs: list[str] = []
    a, b = base.get("spawns", []), cand.get("spawns", [])
    if len(a) != len(b):
        errs.append(f"spawn-määrä {len(b)} != baseline {len(a)}")
    for i, (x, y) in enumerate(zip(a, b)):
        if x.get("unit") != y.get("unit"):
            errs.append(f"spawn[{i}] yksikkö {y.get('unit')} != {x.get('unit')}")
            continue
        dt = abs(float(x.get("time", 0)) - float(y.get("time", 0)))
        if dt > SPAWN_TIME_TOL:
            errs.append(f"spawn[{i}] {x.get('unit')} aikaero {dt:.1f} s > {SPAWN_TIME_TOL} s")
        pa, pb = x.get("position", [0, 0, 0]), y.get("position", [0, 0, 0])
        dp = sum((float(pa[k]) - float(pb[k])) ** 2 for k in range(3)) ** 0.5
        if dp > SPAWN_POS_TOL:
            errs.append(f"spawn[{i}] {x.get('unit')} paikkaero {dp:.0f} m > {SPAWN_POS_TOL} m")
    return errs


def compare_campaign(base: dict, cand: dict) -> list[str]:
    errs: list[str] = []
    for key in ("stage", "cash", "overhead", "missions_flown"):
        if base.get(key) != cand.get(key):
            errs.append(f"campaign {key}: {cand.get(key)} != baseline {base.get(key)}")
    for mission, res in base.get("results", {}).items():
        if cand.get("results", {}).get(mission) != res:
            errs.append(f"campaign result[{mission}]: {cand.get('results', {}).get(mission)} != {res}")
    return errs


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--baseline", type=Path, required=True)
    ap.add_argument("--candidate", type=Path, required=True)
    args = ap.parse_args()
    if not args.baseline.exists():
        print(f"baseline puuttuu: {args.baseline} - tallenna kandidaatti baselineksi.")
        sys.exit(0)
    errors: list[str] = []
    for base_file in sorted(args.baseline.glob("*.json")):
        cand_file = args.candidate / base_file.name
        if not cand_file.exists():
            errors.append(f"{base_file.name}: kandidaatti puuttuu")
            continue
        base, cand = load(base_file), load(cand_file)
        if base_file.name == "spawns.json":
            errors += compare_spawns(base, cand)
        elif base_file.name == "campaign.json":
            errors += compare_campaign(base, cand)
        elif base != cand:
            errors.append(f"{base_file.name}: sisältö eroaa baselineista")
    if errors:
        print("FAIL")
        for e in errors:
            print("  ", e)
        sys.exit(1)
    print("PASS - kaikki artefaktit toleranssien sisällä")


if __name__ == "__main__":
    main()
