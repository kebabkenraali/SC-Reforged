extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted(): sc.auto_mount()
	var Shape = load("res://scripts/formats/sc_shape.gd")
	var Pak = load("res://scripts/formats/pak_archive.gd")
	var M = load("res://scripts/formats/sc_midgame.gd")
	var buf = sc.read("MIDGAMES/TO1MID1.PAK")
	var entries = Pak.entries(buf)
	var flags = Pak.flags(buf)
	print("entries=", entries.size())
	for k in entries.size():
		var e: PackedByteArray = entries[k]
		var flag: int = flags[k] if k < flags.size() else -1
		var raw = Shape.unpack(e, flag)
		var ispal: bool = M._is_palette(e) or M._is_palette(raw)
		var fr: Array = [] if ispal else Shape.frames(raw)
		var w := -1
		var h := -1
		if not fr.is_empty():
			var d = Shape.decode(fr[0])
			w = int(d.w)
			h = int(d.h)
		print("entry ", k, " flag=", flag, " size=", e.size(),
			" ", ("PALETTE first=" + str(raw.decode_u16(0)) if ispal else "shape frames=" + str(fr.size()) + " " + str(w) + "x" + str(h)))
	quit(0)
