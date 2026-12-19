#!/usr/bin/env python3
"""SCB1.22-tallennusten aluepohjainen vertailu Save Matrix -keräykseen.

Vertaa kahta tallennusta, tunnistaa yhtenäiset muutosalueet, tulkitsee ne
u16/u32-arvoina, tulostaa raportin ja kirjoittaa CSV:n.

Käyttö:
    python save_diff.py GENSAVE.TMP TMPSAV.TMP
    python save_diff.py success.sav failure.sav --csv success_vs_failure.csv
"""
from __future__ import annotations

import argparse
import csv
from pathlib import Path


def load_file(path: Path) -> bytes:
    return path.read_bytes()


def find_changed_ranges(a: bytes, b: bytes) -> list[tuple[int, int]]:
    ranges: list[tuple[int, int]] = []
    start = None
    for i in range(min(len(a), len(b))):
        changed = a[i] != b[i]
        if changed and start is None:
            start = i
        if not changed and start is not None:
            ranges.append((start, i))
            start = None
    if start is not None:
        ranges.append((start, len(a)))
    return ranges


def safe_u16(data: bytes, offset: int):
    if offset + 2 > len(data):
        return None
    return int.from_bytes(data[offset:offset + 2], "little")


def safe_u32(data: bytes, offset: int):
    if offset + 4 > len(data):
        return None
    return int.from_bytes(data[offset:offset + 4], "little")


def hex_slice(data: bytes, start: int, end: int) -> str:
    return data[start:end].hex(" ").upper()


def write_csv(csv_path: Path, old_data: bytes, new_data: bytes, ranges) -> None:
    with open(csv_path, "w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(["offset_start", "offset_end", "size", "old_hex", "new_hex",
                         "old_u16", "new_u16", "old_u32", "new_u32"])
        for start, end in ranges:
            writer.writerow([
                hex(start), hex(end - 1), end - start,
                hex_slice(old_data, start, end), hex_slice(new_data, start, end),
                safe_u16(old_data, start), safe_u16(new_data, start),
                safe_u32(old_data, start), safe_u32(new_data, start),
            ])


def print_report(old_data: bytes, new_data: bytes, ranges) -> None:
    print("\nChanged regions\n" + "=" * 60)
    for start, end in ranges:
        print(f"\n0x{start:04X}-0x{end - 1:04X} ({end - start} B)")
        print(f"OLD: {hex_slice(old_data, start, end)}")
        print(f"NEW: {hex_slice(new_data, start, end)}")
        u16_old, u16_new = safe_u16(old_data, start), safe_u16(new_data, start)
        u32_old, u32_new = safe_u32(old_data, start), safe_u32(new_data, start)
        if u16_old is not None:
            print(f"u16: {u16_old} -> {u16_new}")
        if u32_old is not None:
            print(f"u32: {u32_old} -> {u32_new}")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("old_save", type=Path)
    ap.add_argument("new_save", type=Path)
    ap.add_argument("--csv", type=Path, default=Path("save_diff.csv"))
    args = ap.parse_args()
    old_data = load_file(args.old_save)
    new_data = load_file(args.new_save)
    if len(old_data) != len(new_data):
        print(f"WARNING: file sizes differ: {len(old_data)} {len(new_data)}")
    ranges = find_changed_ranges(old_data, new_data)
    print(f"Changed regions: {len(ranges)}")
    print_report(old_data, new_data, ranges)
    write_csv(args.csv, old_data, new_data, ranges)
    print(f"\nCSV written to {args.csv}")


if __name__ == "__main__":
    main()
