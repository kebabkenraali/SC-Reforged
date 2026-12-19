## P0.3 REQU distribution dump (tool/test-style, read-only).
## Run: Godot --headless --path game --script res://tests/requ_dump_test.gd
## Prints REQU_DUMP lines for GAMEFLOW.IFF (base) and GAMEFLO2.IFF (tactical)
## using the production parser sc_gameflow.gd via SCData. Always quit(0)
## unless mounting/parsing fails.
extends SceneTree

func _initialize() -> void:
    await process_frame
    var sc = root.get_node("SCData")
    if not sc.is_mounted():
        sc.auto_mount()
    if not sc.is_mounted():
        print("REQU_DUMP FAIL not mounted")
        quit(1)
        return
    var GF = load("res://scripts/formats/sc_gameflow.gd")
    var sets := {
        "base": ["GAMEFLOW/GAMEFLOW.IFF", "GAMEFLOW/OPTIONS.IFF", "GAMEFLOW/CONVDATA.IFF"],
        "tactical": ["GAMEFLOW/GAMEFLO2.IFF", "GAMEFLOW/OPTIONS2.IFF", "GAMEFLOW/CONVDAT2.IFF"],
    }
    for set_name in ["base", "tactical"]:
        var f: Array = sets[set_name]
        var gf = GF.load_from(sc.read(f[0]), sc.read(f[1]), sc.read(f[2]))
        var val_dist := {}
        var total_pairs := 0
        var total_sprites := 0
        var sprites_with_requ := 0
        var gt1_lines := []
        for si in gf.stages.size():
            var stage: Dictionary = gf.stages[si]
            for scene_id in stage.scenes:
                for sp in stage.scenes[scene_id]:
                    total_sprites += 1
                    if not sp.requires.is_empty():
                        sprites_with_requ += 1
                    for r in sp.requires:
                        total_pairs += 1
                        val_dist[r[0]] = int(val_dist.get(r[0], 0)) + 1
                        if int(r[0]) > 1:
                            gt1_lines.append("REQU_DUMP GT1 set=%s stage_idx=%d stage_id=%d scene=%s sprite=%s pair=[%d,%d]" % [set_name, si, int(stage.id), str(scene_id), str(sp.id), int(r[0]), int(r[1])])
        var dist_str := "{" 
        var keys := val_dist.keys()
        keys.sort()
        for k in keys:
            dist_str += "%d:%d " % [k, val_dist[k]]
        dist_str += "}"
        print("REQU_DUMP SUMMARY set=%s stages=%d sprites=%d sprites_with_requ=%d pairs=%d value_dist=%s gt1=%d" % [set_name, gf.stages.size(), total_sprites, sprites_with_requ, total_pairs, dist_str, gt1_lines.size()])
        for line in gt1_lines:
            print(line)
    print("REQU_DUMP DONE")
    quit(0)
