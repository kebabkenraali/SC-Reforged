## Print the player's aircraft model for every playable mission.
extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var counts := {}
	for entry in sc.missions():
		var m = sc.mission(entry.file)
		if m == null or m.player_part() == null:
			continue
		var part: Dictionary = m.player_part()
		var model: String = String(part.get("model", ""))
		counts[model] = counts.get(model, 0) + 1
		print("%s  %s" % [entry.file.get_file(), model])
	print("--- totals ---")
	for k in counts:
		print("%s  %d" % [k, counts[k]])
	quit(0)
