extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted(): sc.auto_mount()
	var Art = load("res://scripts/core/art.gd")
	for set_name in ["base", "tactical"]:
		Art.set_active(set_name)
		var gf = Art.gameflow()
		print("=== ", set_name, " screens=", gf.screens.size())
		for id in [11]:
			var s = gf.screens.get(id)
			if s == null:
				print(" screen ", id, " missing")
				continue
			print(" screen ", id, " back_pals=", s.back_pals, " fore_pal=", s.fore_pal,
				" back_shapes=", s.back_shapes, " sprites=", s.sprites.size())
			for shp in s.back_shapes:
				var fr = Art.frames("opt", shp)
				print("   back shape ", shp, " frames=", fr.size(),
					" first=", (str(fr[0].size()) if not fr.is_empty() else "-"))
				if not fr.is_empty():
					var counts := {}
					for v in fr[0].values():
						counts[v] = int(counts.get(v, 0)) + 1
					var top := []
					for k in counts:
						top.append([counts[k], k])
					top.sort_custom(func(a, b): return a[0] > b[0])
					print("     top indices=", top.slice(0, 6))
			for gs in gf.stages[0].scenes.get(id, []):
				for cand in s.sprites:
					if cand.id == gs.id:
						var fr = Art.frames("opt", cand.shape) if cand.shape >= 0 else []
						print("   sprite ", gs.id, " label=", cand.label, " shape=", cand.shape,
							" rect=", cand.rect, " seq=", cand.sequence.size(),
							" frames=", fr.size())
	quit(0)
