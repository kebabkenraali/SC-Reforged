extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted(): sc.auto_mount()
	var Art = load("res://scripts/core/art.gd")
	Art.set_active("tactical")
	var gf = Art.gameflow()
	for si in [0, 1, 2]:
		if si >= gf.stages.size(): continue
		var st = gf.stages[si]
		print("=== stage ", si, " effects=", st.effects)
		for id in st.scenes:
			var s = gf.screens.get(id)
			print(" screen ", id, " sprites:")
			for gs in st.scenes[id]:
				var label := "?"
				var shape := -1
				for cand in s.sprites:
					if cand.id == gs.id:
						label = cand.label
						shape = cand.shape
				print("   id=", gs.id, " label=", label, " shape=", shape,
					" effects=", gs.effects, " requires=", gs.requires)
	quit(0)
