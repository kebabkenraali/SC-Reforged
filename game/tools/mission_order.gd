## Prints the campaign mission order (MLST) with indices.
## Usage: godot --headless --path game --script res://tools/mission_order.gd
extends SceneTree


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Campaign = load("res://scripts/game/campaign.gd")
	var files: Array = Campaign.mission_files()
	for i in files.size():
		print("%2d %s" % [i, files[i]])
	quit(0)
