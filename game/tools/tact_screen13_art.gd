extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted(): sc.auto_mount()
	var Art = load("res://scripts/core/art.gd")
	Art.set_active("tactical")
	var gf = Art.gameflow()
	var s = gf.screens.get(13)
	if s == null:
		print("screen 13 missing")
		quit(1)
		return
	var pal = Art.palette("opt", s.back_pals + [s.fore_pal])
	var canvas = Art.new_canvas()
	for shp in s.back_shapes:
		var fr: Array = Art.frames("opt", shp)
		if not fr.is_empty():
			Art.blit(canvas, fr[0], Vector2i.ZERO)
	var img: Image = Art.canvas_image(canvas, pal)
	var path := ProjectSettings.globalize_path("res://../shots/tactical_screen13_art.png")
	img.save_png(path)
	print("saved ", path, " back_shapes=", s.back_shapes.size())
	quit(0)
