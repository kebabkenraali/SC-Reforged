import importlib.util
spec = importlib.util.spec_from_file_location("rd", "tools/requ_dump.py")
rd = importlib.util.module_from_spec(spec); spec.loader.exec_module(rd)
from collections import Counter, defaultdict

GT_FLAGS = {34,42,43,47,48,153,200,201,202,203,2,3,7,8,76}
for path in [r"assetit\extracted\tre\CD\BIGTRE.TRE\entry-00033\GAMEFLOW\GAMEFLOW.IFF", r"assetit\extracted\tre\CD\TOBIGTRE.TRE\entry-00035\GAMEFLOW\GAMEFLO2.IFF"]:
    buf = open(path, "rb").read(); nodes = rd.parse(buf); root = rd.find(nodes, "FORM:GAME")
    print("FILE", path.split("\\")[-1])
    writers = defaultdict(list)  # flag -> list of (where, op)
    conds = defaultdict(list)
    for si, m in enumerate(rd.find_all(root.children, "FORM:MISS")):
        info = rd.find(m.children, "INFO"); stage_id = buf[info.off] if info else si
        def scan(effects, where):
            for op, arg in effects:
                if op in (6,7) and arg in GT_FLAGS: writers[arg].append((where, op))
                if op in (9,10) and arg in GT_FLAGS: conds[arg].append((where, op))
        scan(rd.pairs(buf, rd.find(m.children, "EFCT")), f"stage{si}/id{stage_id}")
        for sc in rd.find_all(m.children, "FORM:SCEN"):
            sinfo = rd.find(sc.children, "INFO"); scene_id = buf[sinfo.off]
            for sp in rd.find_all(sc.children, "FORM:SPRT"):
                spi = rd.find(sp.children, "INFO"); sprite_id = buf[spi.off] if spi else -1
                scan(rd.pairs(buf, rd.find(sp.children, "EFCT")), f"s{si}/sc{scene_id}/sp{sprite_id}")
    for f in sorted(GT_FLAGS):
        w = writers.get(f, []); c = conds.get(f, [])
        print(f" flag {f}: writers06/07={len(w)} {w[:14]}{'...' if len(w)>14 else ''} cond09/0a={len(c)} {c[:8]}")
