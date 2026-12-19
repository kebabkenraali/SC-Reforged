#!/usr/bin/env python3
"""P0.3 REQU distribution dump.

Replicates exactly (independent reimplementation):
  game/scripts/formats/iff.gd:13-30        Iff.parse (BE chunk sizes, containers)
  game/scripts/formats/sc_gameflow.gd:42-48  _pairs (u8 pairs, odd tail byte dropped)
  game/scripts/formats/sc_gameflow.gd:51-70  FORM:GAME/FORM:MISS/FORM:SCEN/FORM:SPRT traversal

Usage: python tools/requ_dump.py <GAMEFLOW.IFF> [GAMEFLO2.IFF ...]
Read-only: prints distribution, every value>1 pair with stage/scene/sprite/flag,
and a whole-file REQU-chunk scan to catch chunks outside the traversed tree.
"""
import hashlib, sys
from collections import Counter

CONTAINERS = {"FORM", "CAT ", "LIST"}

def be32(b, o):
    return (b[o] << 24) | (b[o+1] << 16) | (b[o+2] << 8) | b[o+3]

class Node:
    __slots__ = ("id", "off", "size", "children")
    def __init__(self, id_, off, size, children):
        self.id, self.off, self.size, self.children = id_, off, size, children

def parse(buf, start=0, end=None):
    if end is None: end = len(buf)
    out, i = [], start
    while i + 8 <= end:
        tag = buf[i:i+4].decode("ascii", "replace")
        size = be32(buf, i+4)
        if i + 8 + size > len(buf):
            size = len(buf) - i - 8
        if tag in CONTAINERS and size >= 4:
            form = buf[i+8:i+12].decode("ascii", "replace")
            out.append(Node(tag + ":" + form, i+12, size-4, parse(buf, i+12, i+8+size)))
        else:
            out.append(Node(tag, i+8, size, []))
        i += 8 + size + (size & 1)
    return out

def find(nodes, id_):
    for n in nodes:
        if n.id == id_: return n
    return None

def find_all(nodes, id_):
    return [n for n in nodes if n.id == id_]

def pairs(buf, node):
    if node is None: return []
    return [[buf[node.off+k], buf[node.off+k+1]] for k in range(0, node.size-1, 2)]

def walk(nodes):
    for n in nodes:
        yield n
        yield from walk(n.children)

def dump(path):
    buf = open(path, "rb").read()
    print(f"FILE {path}")
    print(f"  size={len(buf)} sha256={hashlib.sha256(buf).hexdigest()}")
    print(f"  magic={buf[:4]!r} form={buf[8:12]!r}")
    nodes = parse(buf)
    print(f"  top-level: {[n.id for n in nodes]}")
    # Whole-file REQU scan (anywhere in tree)
    all_requ = [n for n in walk(nodes) if n.id == "REQU"]
    raw_pairs = [p for n in all_requ for p in pairs(buf, n)]
    print(f"  RAW-SCAN all-tree REQU chunks={len(all_requ)} pairs={len(raw_pairs)} "
          f"value_dist={dict(sorted(Counter(p[0] for p in raw_pairs).items()))} "
          f"chunk_sizes={dict(sorted(Counter(n.size for n in all_requ).items()))}")
    root = find(nodes, "FORM:GAME")
    print(f"  FORM:GAME found={root is not None}")
    stats = Counter(); by_value = Counter(); by_flag = Counter(); by_value_flag = Counter()
    per_sprite_paircount = Counter(); chunk_sizes = Counter(); odd_chunks = []
    gt1 = []; sprite_rows = []
    stages = find_all(root.children, "FORM:MISS") if root else []
    n_scenes = n_sprites = n_sprites_with_requ = 0
    for si, m in enumerate(stages):
        info = find(m.children, "INFO")
        stage_id = buf[info.off] if info else si
        for sc in find_all(m.children, "FORM:SCEN"):
            n_scenes += 1
            sinfo = find(sc.children, "INFO")
            scene_id = buf[sinfo.off] if sinfo else -1
            for sp in find_all(sc.children, "FORM:SPRT"):
                n_sprites += 1
                spi = find(sp.children, "INFO")
                sprite_id = buf[spi.off] if spi else -1
                req_node = find(sp.children, "REQU")
                req = pairs(buf, req_node)
                if req_node is not None:
                    n_sprites_with_requ += 1
                    chunk_sizes[req_node.size] += 1
                    if req_node.size % 2 == 1:
                        odd_chunks.append((si, stage_id, scene_id, sprite_id, req_node.size, buf[req_node.off:req_node.off+req_node.size].hex()))
                per_sprite_paircount[len(req)] += 1
                for (v, f) in req:
                    by_value[v] += 1; by_flag[f] += 1; by_value_flag[(v, f)] += 1
                    if v > 1:
                        gt1.append((si, stage_id, scene_id, sprite_id, v, f))
                sprite_rows.append((si, stage_id, scene_id, sprite_id, req))
    total_pairs = sum(by_value.values())
    print(f"  stages(MISS)={len(stages)} scenes={n_scenes} sprites={n_sprites} sprites_with_REQU={n_sprites_with_requ} sprites_without_REQU={n_sprites-n_sprites_with_requ}")
    print(f"  REQU pairs (traversed)={total_pairs}")
    print(f"  value_dist={dict(sorted(by_value.items()))}")
    print(f"  distinct flags={len(by_flag)} flag_range={min(by_flag) if by_flag else None}..{max(by_flag) if by_flag else None}")
    print(f"  pairs_per_sprite={dict(sorted(per_sprite_paircount.items()))}")
    print(f"  REQU chunk sizes={dict(sorted(chunk_sizes.items()))} odd_size_chunks={odd_chunks}")
    print(f"  value>1 pairs={len(gt1)} grouped(value,flag)={dict(sorted(by_value_flag.items()))}")
    print(f"  flags seen only with value>1: {sorted({f for (v,f) in by_value_flag if v>1})} ; flags never in any <=1 pair but in >1: {sorted({f for (v,f) in by_value_flag if v>1} - {f for (v,f) in by_value_flag if v<=1})}")
    for (si, sid, scid, spid, v, f) in gt1:
        print(f"    GT1 stage_idx={si} stage_id={sid} scene={scid} sprite={spid} REQU=[{v},{f}] (0x{v:02x},{f})")
    # cross-check traversed vs raw scan must match
    same = Counter((p[0], p[1]) for p in raw_pairs) == by_value_flag
    print(f"  CROSSCHECK raw-scan == traversed tree pairs: {same}")
    assert same, "MISMATCH raw vs traversed"
    assert len(all_requ) == n_sprites_with_requ, "REQU chunks outside SPRT tree exist"
    return by_value, gt1

def main():
    if len(sys.argv) < 2:
        print(__doc__); return 2
    tot = Counter(); tot_gt1 = 0
    for p in sys.argv[1:]:
        v, gt1 = dump(p); tot.update(v); tot_gt1 += len(gt1)
    print(f"TOTAL files={len(sys.argv)-1} pairs={sum(tot.values())} value_dist={dict(sorted(tot.items()))} gt1_pairs={tot_gt1}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
