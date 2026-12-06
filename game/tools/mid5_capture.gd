extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted(): sc.auto_mount()
	var Art = load("res://scripts/core/art.gd")
	Art.set_active("tactical")
	var CutscenePlayer = load("res://scripts/ui/cutscene_player.gd")
	var p = CutscenePlayer.new()
	p.number = 5
	root.get_viewport().add_child(p)
	p.play()
	for i in 12:
		await process_frame
	var img: Image = root.get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("res://../shots/mid5_capture.png")
	img.save_png(path)
	print("saved ", path)
	quit(0)
