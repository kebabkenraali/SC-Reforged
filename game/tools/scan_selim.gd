## Finds the Selim's / fixer conversations in the original CONV.PAK and the
## GAMEFLOW stages that trigger them. Read-only research tool.
## Usage: godot --headless --path game --script res://tools/scan_selim.gd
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
	var entries: Array = Pak.entries(sc.read("GAMEFLOW/CONV.PAK"))
	print("CONV.PAK entries: ", entries.size())
	var hits := {}
	for i in entries.size():
		var steps: Array = Conv.parse(Shape.unpack(entries[i]))
		for s in steps:
			var text: String = String(s.get("text", ""))
			var low := text.to_lower()
			if low.contains("selim") or low.contains("fixer"):
				if not hits.has(i):
					hits[i] = []
				hits[i].append(text)
	for i in hits:
		print("CONV %d:" % i)
		for t in hits[i]:
			print("   ", t.substr(0, 140))
	# Which stages run these conversations?
	var gf = Art.gameflow()
	for si in gf.stages.size():
		var convs := []
		for e in gf.stages[si].get("effects", []):
			if int(e[0]) == 0x00 and hits.has(int(e[1])):
				convs.append(int(e[1]))
		if not convs.is_empty():
			print("STAGE %d (screens %s) runs Selim's convs %s" % [si, gf.stages[si].get("scenes", {}).keys(), convs])
	quit(0)
