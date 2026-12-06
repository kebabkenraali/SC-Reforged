## Bake the original F-16 3D cockpit (from the player's installation) into a
## PNG from the pilot's eye position. Local reference only; nothing is copied
## into the project. Run windowed (not --headless):
##   Godot --path game --script res://tools/render_f16_pit.gd
extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var m = sc.model("OBJECTS/F16PITXP.IFF")
	if m == null:
		printerr("F16PITXP.IFF not found")
		quit(1)
		return
	var pal: PackedColorArray = sc.palette("PALETTE/PALETTE.IFF")
	if sc.has_method("world_palette"):
		var wp: String = sc.world_palette("MAURITAN")
		if wp != "":
			pal = sc.palette(wp)
	var vp := SubViewport.new()
	vp.size = Vector2i(1600, 900)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var holder := Node3D.new()
	vp.add_child(holder)
	var pit := MeshInstance3D.new()
	pit.mesh = m.build_mesh(pal, 0, true)
	holder.add_child(pit)
	# libRealSpace: the pilot's eye is 3 model units above the aircraft origin.
	var seat := Vector3(0, 3, 0)
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.01
	cam.far = 500.0
	vp.add_child(cam)
	cam.position = seat
	cam.look_at(seat + Vector3(0, 0, -100), Vector3.UP)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	var path := ProjectSettings.globalize_path("res://../shots/f16_pit_baked.png")
	var ok := img.save_png(path) == OK
	print("baked pit: %s (%dx%d) ok=%s" % [path, img.get_width(), img.get_height(), str(ok)])
	quit(0 if ok else 1)
