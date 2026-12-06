## Prints the text of specific conversations and the GAMEFLOW stages that run
## them. Usage: godot --headless --path game --script res://tools/conv_text.gd -- 42 202 232
extends SceneTree

const Pak = preload("res://scripts/formats/pak_archive.gd")
const Shape = preload("res://scripts/formats/sc_shape.gd")
const Conv = preload("res://scripts/formats/sc_conversation.gd")
const Art = preload("res://scripts/core/art.gd")


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var wanted := []
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():
			wanted.append(int(a))
	var entries: Array = Pak.entries(sc.read("GAMEFLOW/CONV.PAK"))
	for i in wanted:
		if i < 0 or i >= entries.size():
			continue
		print("=== CONV %d ===" % i)
		var steps: Array = Conv.parse(Shape.unpack(entries[i]))
		for s in steps:
			if s.has("text"):
				print("  [%02x] %s" % [int(s.op), String(s.text)])
	var gf = Art.gameflow()
	if gf == null or not ("stages" in gf):
		print("no gameflow stages")
		quit(0)
		return
	for si in gf.stages.size():
		var stage = gf.stages[si]
		if not (stage is Dictionary):
			continue
		var refs := []
		for e in stage.get("effects", []):
			if not (e is Array) or e.size() < 2:
				continue
			if int(e[0]) == 0x00 and int(e[1]) in wanted:
				refs.append(int(e[1]))
		if not refs.is_empty():
			var screens = stage.get("scenes", {})
			print("STAGE %d screens=%s convs=%s" % [si,
				screens.keys() if screens is Dictionary else screens, refs])
	quit(0)
