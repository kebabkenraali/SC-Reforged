## Temporary probe: render a close-up face exactly like conversation_player
## does and save the visible 320x128 window for inspection.
extends SceneTree


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Art = load("res://scripts/core/art.gd")
	var Shape = load("res://scripts/formats/sc_shape.gd")
	var gf = Art.gameflow()
	var palettes: Array = Art._entries(Art.archives().conv[1])
	for n in ["far", "air", "janet"]:
		var shape: int = gf.faces.get(n, -1)
		var fr: Array = Art.frames("conv", shape)
		if fr.is_empty():
			continue
		var at := Vector2i(160, 128)
		var canvas: Dictionary = Art.new_canvas()
		for k in [0, 1, 2]:
			if k < fr.size():
				Art.blit(canvas, fr[k], at)
		var pal: PackedColorArray = Art.palette("conv", [])
		if gf.face_palette >= 0:
			pal = Shape.apply_palette(pal, palettes[gf.face_palette])
		var img: Image = Art.canvas_image(canvas, pal)
		var window: Image = img.get_region(Rect2i(0, 0, 320, 128))
		window.save_png("C:/AI_Projektit/strike commander/tmp/testit/face_%s.png" % n)
		print("saved face_%s.png at=%s origin=%s" % [n, str(at), str(fr[0].origin)])
	quit()
