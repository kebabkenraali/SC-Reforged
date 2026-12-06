extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted(): sc.auto_mount()
	var Shape = load("res://scripts/formats/sc_shape.gd")
	var Pak = load("res://scripts/formats/pak_archive.gd")
	var base_pal = load("res://scripts/formats/sc_palette.gd")
	for path in ["GAMEFLOW/OPTPALS2.PAK", "GAMEFLOW/OPTPALS.PAK"]:
		var buf = sc.read(path)
		var e = Pak.entries(buf)
		for i in [0, 1, 49]:
			if i >= e.size(): continue
			var ent: PackedByteArray = e[i]
			if ent.is_empty(): continue
			var raw = Shape.unpack(ent, Pak.flags(buf)[i])
			var first: int = raw.decode_u16(0)
			var cnt: int = raw.decode_u16(2)
			var ispal: bool = cnt > 0 and first + cnt <= 256 and raw.size() == 4 + cnt * 3
			var txt := ""
			for k in mini(24, raw.size()):
				var b: int = raw[k]
				txt += char(b) if b >= 32 and b < 127 else "."
			print(path, " idx=", i, " size=", raw.size(), " first=", first,
				" count=", cnt, " is_palette=", ispal, " text='", txt, "'")
	quit(0)
