extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted(): sc.auto_mount()
	var Art = load("res://scripts/core/art.gd")
	Art.set_active("tactical")
	var Shape = load("res://scripts/formats/sc_shape.gd")
	var Pak = load("res://scripts/formats/pak_archive.gd")
	var M = load("res://scripts/formats/sc_midgame.gd")
	var m = M.load_number(5)
	print("MID5 shots=", m.shots.size(), " voices=", m.voices.size())
	var art_buf = sc.read("MIDGAMES/TO1MID1.PAK")
	var entries = Pak.entries(art_buf)
	var flags = Pak.flags(art_buf)
	var base: PackedColorArray = sc.palette()
	var pals := []
	for k in entries.size():
		var e: PackedByteArray = entries[k]
		if e.size() < 8: continue
		var flag: int = flags[k] if k < flags.size() else -1
		var raw = Shape.unpack(e, flag)
		if M._is_palette(e): pals.append({"i": k, "p": e})
		elif M._is_palette(raw): pals.append({"i": k, "p": raw})
	print("palette entries=", pals.size())
	for p in pals:
		var first: int = p.p.decode_u16(0)
		var cnt: int = p.p.decode_u16(2)
		var full: PackedColorArray = Shape.apply_palette(base, p.p)
		var avg := Vector3.ZERO
		for c in full: avg += Vector3(c.r, c.g, c.b)
		avg /= maxf(1.0, full.size())
		print("  pal idx=", p.i, " first=", first, " count=", cnt, " avg=", avg)
	# Render shot 0 with chosen palette and with each raw palette.
	for shot_idx in mini(3, m.shots.size()):
		var d = m.shots[shot_idx].frames[0]
		var img = Image.create(d.w, d.h, false, Image.FORMAT_RGB8)
		for y in range(d.h):
			for x in range(d.w):
				var i: int = y * d.w + x
				if d.mask[i] != 0:
					img.set_pixel(x, y, m.shots[shot_idx].palette[d.pixels[i]])
		img.save_png(ProjectSettings.globalize_path("res://../shots/mid5_chosen_%d.png" % shot_idx))
		for p in pals:
			var pal = Shape.apply_palette(base, p.p)
			var im := Image.create(d.w, d.h, false, Image.FORMAT_RGB8)
			for y in range(d.h):
				for x in range(d.w):
					var i: int = y * d.w + x
					if d.mask[i] != 0:
						im.set_pixel(x, y, pal[d.pixels[i]])
			im.save_png(ProjectSettings.globalize_path("res://../shots/mid5_pal_%d_%d.png" % [shot_idx, p.i]))
	quit(0)
