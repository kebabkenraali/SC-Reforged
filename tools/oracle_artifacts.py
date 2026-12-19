#!/usr/bin/env python3
"""Oracle-artefaktien generointi Strike Commander -portin ajoista.

Käyttö:
    python oracle_artifacts.py spawns LOKI.out --out spawns.json
    python oracle_artifacts.py campaign TALLENNUS.json --out campaign.json

spawns: lukee flight_scenen `SPWN`-rivit (--log) ja kirjoittaa rakenteisen
taulukon (aika, puoli, tyyppi, sijainti) DOS-oraclea varten.
campaign: tiivistää kampanjatallennuksen oracle-vertailua varten.
"""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

SPWN = re.compile(
    r"^SPWN t=([\d.]+) team=(\d+) side=(\d+) area=(-?\d+) model=(\S+) pos=\((-?[\d.]+),(-?[\d.]+),(-?[\d.]+)\)")


def spawns(log_path: Path) -> dict:
    events = []
    for line in log_path.read_text(encoding="utf-8", errors="replace").splitlines():
        m = SPWN.match(line.strip())
        if not m:
            continue
        events.append({
            "time": float(m.group(1)),
            "team": int(m.group(2)),
            "side": int(m.group(3)),
            "area": int(m.group(4)),
            "unit": m.group(5),
            "position": [round(float(m.group(6)), 1), round(float(m.group(7)), 1), round(float(m.group(8)), 1)],
        })
    return {"source": log_path.name, "count": len(events), "spawns": events}


def campaign(save_path: Path) -> dict:
    raw = json.loads(save_path.read_text(encoding="utf-8"))
    results = raw.get("results", {})
    econ = raw.get("economy", {})
    if not isinstance(econ, dict):
        econ = {}
    return {
        "source": save_path.name,
        "stage": raw.get("stage"),
        "cash": econ.get("cash", raw.get("cash")),
        "overhead": econ.get("overhead", raw.get("overhead")),
        "economy_keys": sorted(econ.keys()),
        "flags": len(raw.get("flags", {})),
        "results": {str(k): v for k, v in results.items()},
        "missions_flown": len(results),
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("kind", choices=["spawns", "campaign"])
    ap.add_argument("input", type=Path)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    data = spawns(args.input) if args.kind == "spawns" else campaign(args.input)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"{args.out}: {data['count'] if args.kind == 'spawns' else data['missions_flown']} merkintää")


if __name__ == "__main__":
    main()
