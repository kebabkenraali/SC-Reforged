## Check the jump/flyby camera paths for a sudden roll ("spin").
##   Godot --path game --script res://tools/anim_check.gd -- --dir=<SC dir>
extends SceneTree

const SHOT_DIR := "res://../shots/"


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var FlightScene = load("res://scripts/game/flight_scene.gd")
	var f = FlightScene.new()
	f.mission_file = "MISSIONS/MISN-1A.IFF"
	f.camera_mode = 1
	f.god_mode = true
	root.add_child(f)
	await process_frame
	await physics_frame
	for i in 3:
		await process_frame

	await _sample(f, "jump", "start_jump")
	await _sample(f, "flyby", "start_flyby")
	print("ANIM CHECK done")
	quit(0)


func _sample(f, label: String, method: String) -> void:
	f.rig.call(method, 3.0)
	var prev_forward := Vector3.FORWARD
	var prev_up := Vector3.UP
	var first := true
	var t0 := Time.get_ticks_msec()
	var max_turn := 0.0
	var max_roll := 0.0
	var shots := 0
	while Time.get_ticks_msec() - t0 < 3400:
		await process_frame
		if Time.get_ticks_msec() - t0 < shots * 400:
			continue
		var cam: Camera3D = root.get_viewport().get_camera_3d()
		if cam == null:
			continue
		var forward := -cam.global_transform.basis.z
		var up := cam.global_transform.basis.y
		if not first:
			var turn := rad_to_deg(acos(clampf(forward.dot(prev_forward), -1.0, 1.0)))
			var roll := rad_to_deg(acos(clampf(up.dot(prev_up), -1.0, 1.0)))
			max_turn = maxf(max_turn, turn)
			max_roll = maxf(max_roll, roll)
			print("ANIM %s t=%.1fs turn=%.1fdeg roll=%.1fdeg" % [
				label, (Time.get_ticks_msec() - t0) / 1000.0, turn, roll])
		first = false
		prev_forward = forward
		prev_up = up
		var img: Image = root.get_viewport().get_texture().get_image()
		if img != null and not img.is_empty():
			var path := ProjectSettings.globalize_path(SHOT_DIR + "anim_%s_%d.png" % [label, shots])
			img.save_png(path)
		shots += 1
	print("ANIM %s summary max_turn=%.1fdeg max_roll=%.1fdeg" % [label, max_turn, max_roll])
