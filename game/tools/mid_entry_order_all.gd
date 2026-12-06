extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted(): sc.auto_mount()
	var Shape = load("res://scripts/formats/sc_shape.gd")
	var Pak = load("res://scripts/formats/pak_archive.gd")
	var M = load("res://scripts/formats/sc_midgame.gd")
	for path in ["MIDGAMES/MID1.PAK", "MIDGAMES/MID2.PAK",
			"MIDGAMES/TO1MID1.PAK", "MIDGAMES/TO1MID2.PAK", "MIDGAMES/TO1MID3.PAK"]:
		if not sc.has(path):
			print(path, " MISSING")
			continue
		var buf = sc.read(path)
		var entries = Pak.entries(buf)
		var flags = Pak.flags(buf)
		var desc := []
		for k in entries.size():
			var e: PackedByteArray = entries[k]
			var flag: int = flags[k] if k < flags.size() else -1
			var raw = Shape.unpack(e, flag)
			if M._is_palette(e) or M._is_palette(raw):
				desc.append("P")
			else:
				var fr = Shape.frames(raw)
				if fr.is_empty():
					desc.append("-")
				else:
					var d = Shape.decode(fr[0])
					desc.append("S%d" % fr.size())
		var line := ""
		for x in desc: line += str(x) + " "
		print(path, " [", line, "]")
	quit(0)
