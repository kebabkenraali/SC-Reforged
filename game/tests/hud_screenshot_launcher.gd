## Start the main scene at a requested window size; main.gd handles --shot and
## exits after the requested frame count.
extends SceneTree


func _initialize() -> void:
	var width := 1600
	var height := 900
	for argument in OS.get_cmdline_user_args():
		var parts: PackedStringArray = argument.trim_prefix("--").split("=", true, 1)
		if parts.size() != 2:
			continue
		if parts[0] == "width":
			width = int(parts[1])
		elif parts[0] == "height":
			height = int(parts[1])

	await process_frame
	root.size = Vector2i(width, height)
	root.position = Vector2i.ZERO
	await process_frame
	var main_scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(main_scene)