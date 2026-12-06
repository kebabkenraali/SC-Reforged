extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted(): sc.auto_mount()
	var Shape = load("res://scripts/formats/sc_shape.gd")
	var Pak = load("res://scripts/formats/pak_archive.gd")
	for path in ["GAMEFLOW/OPTSHPS.PAK", "GAMEFLOW/OPTSHPS2.PAK",
			"GAMEFLOW/OPTPALS.PAK", "GAMEFLOW/OPTPALS2.PAK"]:
		if not sc.has(path):
			print(path, " MISSING")
			continue
		var buf = sc.read(path)
		var e = Pak.entries(buf)
		var f = Pak.flags(buf)
		var nonempty := 0
		var overrides := []
		for i in e.size():
			var ent: PackedByteArray = e[i]
			if ent.is_empty() or f[i] == 0xFF:
				continue
			nonempty += 1
			if overrides.size() < 30:
				overrides.append(i)
		print(path, " entries=", e.size(), " nonempty=", nonempty, " first=", overrides)
		# Inspect index 21 (shape) / 6 (palette) in this raw archive only.
		for idx in [6, 21]:
			if idx >= e.size(): continue
			var ent: PackedByteArray = e[idx]
			if ent.is_empty() or f[idx] == 0xFF: continue
			var flag: int = f[idx]
			var raw = Shape.unpack(ent, flag)
			var fr = Shape.frames(raw)
			if not fr.is_empty():
				var d = Shape.decode(fr[0])
				print("   idx=", idx, " shape frames=", fr.size(), " ", d.w, "x", d.h)
			else:
				var first: int = raw.decode_u16(0)
				var cnt: int = raw.decode_u16(2)
				print("   idx=", idx, " raw first=", first, " count=", cnt, " size=", raw.size())
	quit(0)
