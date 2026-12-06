## Dump the original RAWS (radar scope) INFO fields from the F-16 / F-22 cockpit
## IFF files, so the live radar can be placed exactly where the original does.
## Usage: godot --headless --path game --script res://tools/dump_ckpt_raws.gd
extends SceneTree

const Iff = preload("res://scripts/formats/iff.gd")
const Pak = preload("res://scripts/formats/pak_archive.gd")
const Lzw = preload("res://scripts/formats/lzw.gd")
const Shape = preload("res://scripts/formats/sc_shape.gd")


func _initialize() -> void:
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	for path in ["OBJECTS/F16-CKPT.IFF", "OBJECTS/F22-CKPT.IFF", "OBJECTS/F22BCKPT.IFF"]:
		if not sc.has(path):
			print(path, ": missing")
			continue
		var buf: PackedByteArray = sc.read(path)
		var root_node = Iff.find(Iff.parse(buf), ["FORM:CKPT"])
		if root_node == null:
			print(path, ": no FORM:CKPT")
			continue
		var info = Iff.find(root_node.children, ["FORM:INST", "FORM:RAWS", "INFO"])
		if info == null:
			print(path, ": no MONI:INST:RAWS:INFO")
			continue
		var d: PackedByteArray = Iff.data(buf, info)
		var names := ["width", "height", "zoom_x", "zoom_y", "s4", "s5", "s6", "s7", "s8", "s9", "x", "y"]
		var out := {}
		for i in names.size():
			if i >= 10:
				out[names[i]] = d.decode_s16(i * 2)
			else:
				out[names[i]] = d.decode_u16(i * 2)
		print(path, " RAWS INFO (", d.size(), " bytes): ", out)
		# The other instruments store their screen x/y as the first two u16s.
		for inst_name in ["ALTI", "AIRS", "MWRN"]:
			var other = Iff.find(root_node.children, ["FORM:INST", "FORM:" + inst_name, "INFO"])
			if other == null:
				continue
			var od: PackedByteArray = Iff.data(buf, other)
			var vals := []
			for i in range(od.size() / 2):
				vals.append(od.decode_u16(i * 2))
			print("  ", inst_name, " INFO u16: ", vals)
		var norm = Iff.find(root_node.children, ["FORM:INST", "FORM:RAWS", "FORM:SHAP", "NORM"])
		if norm != null:
			var nd: PackedByteArray = Iff.data(buf, norm)
			var offset := 0
			if nd.size() > 2 and nd[0] == 76 and nd[1] == 90:  # "LZ"
				nd = Lzw.decode(nd, 6)
				offset = 8
			print("  NORM: ", nd.size(), " bytes")
			for probe in [0, 8, 20]:
				var frames: Array = Shape.frames(nd.slice(probe))
				if frames.is_empty():
					continue
				var decoded: Dictionary = Shape.decode(frames[0])
				if not decoded.is_empty():
					print("    NORM at offset ", probe, ": ", decoded.get("w", 0), "x", decoded.get("h", 0))
	quit(0)
