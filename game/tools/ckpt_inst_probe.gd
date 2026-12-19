## List every instrument the original F-16 cockpit defines: the children of
## FORM:CKPT > FORM:INST (and MONI) with their INFO words. The INFO x/y of each
## instrument is where the original game draws that module on the 320x200
## screen - the source of truth for "which panels open as their own images".
## Usage: godot --headless --path game --script res://tools/ckpt_inst_probe.gd
extends SceneTree

const Iff = preload("res://scripts/formats/iff.gd")


func _initialize() -> void:
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	for path in ["OBJECTS/F16-CKPT.IFF", "OBJECTS/F22-CKPT.IFF"]:
		if not sc.has(path):
			print(path, ": missing")
			continue
		var buf: PackedByteArray = sc.read(path)
		var ckpt = Iff.find(Iff.parse(buf), ["FORM:CKPT"])
		if ckpt == null:
			print(path, ": no FORM:CKPT")
			continue
		print("== ", path, " ==")
		for container_name in ["FORM:INST", "FORM:MONI"]:
			var container = Iff.find(ckpt.children, [container_name])
			if container == null:
				print("  no ", container_name)
				continue
			print("  ", container_name, " children:")
			for child in container.children:
				var line := "    %s" % child.name
				var kids: Array = child.children if child.children != null else []
				var info = Iff.find(kids, ["INFO"])
				if info != null:
					var d: PackedByteArray = Iff.data(buf, info)
					var vals := []
					for i in range(mini(d.size() / 2, 12)):
						vals.append(d.decode_u16(i * 2))
					line += " INFO u16=%s" % str(vals)
				var sub := []
				for c2 in kids:
					sub.append(c2.name)
				line += " [%s]" % ", ".join(sub)
				print(line)
	quit(0)
