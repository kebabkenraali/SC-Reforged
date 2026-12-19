## One-off probe: render EXTR shapes of tactical loadout screen 32 to PNGs.
## Run: Godot --headless --path game --script res://tools/shape_probe.gd [-- --dir=...]
extends SceneTree


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if String(a).begins_with("--dir="):
			sc.mount(String(a).substr(6))
	if not sc.is_mounted():
		sc.auto_mount()
	var Art = load("res://scripts/core/art.gd")
	for sid in [141, 142, 143]:
		var bf: Array = Art.frames("opt", sid)
		print("BASE SHAPE %d frames=%d" % [sid, bf.size()])
		if not bf.is_empty():
			print("  frame0 w=%d h=%d origin=%s" % [int(bf[0].w), int(bf[0].h), str(bf[0].origin)])
	Art.set_active("tactical")
	var gf = Art.gameflow()
	var s: Dictionary = gf.screens.get(32, {})
	var pal: PackedColorArray = Art.palette("opt", s.get("back_pals", []) + [int(s.get("fore_pal", 0))])
	var out_dir := ProjectSettings.globalize_path("res://..") + "/tmp/shapes"
	DirAccess.make_dir_recursive_absolute(out_dir)
	for shape_id in [0, 1, 2, 3, 5, 7]:
		var fr: Array = Art.frames("opt", shape_id)
		if fr.is_empty():
			print("SHAPE %d: no frames" % shape_id)
			continue
		var f: Dictionary = fr[0]
		print("SHAPE %d frames=%d w=%d h=%d origin=%s" % [shape_id, fr.size(), int(f.w), int(f.h), str(f.origin)])
		var img: Image = Art.layer_image(f, Vector2i.ZERO, pal)
		img.resize(img.get_width() * 3, img.get_height() * 3, 0)
		img.save_png(out_dir + "/tactical_shape_%d.png" % shape_id)
	quit(0)
