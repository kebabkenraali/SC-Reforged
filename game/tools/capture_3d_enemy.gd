## Proof capture: rebuilt 3D cockpit with a live radar contact.
extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var FlightScene = load("res://scripts/game/flight_scene.gd")
	var Aircraft = load("res://scripts/game/aircraft.gd")
	var f = FlightScene.new()
	f.mission_file = "MISSIONS/MISN-1A.IFF"
	f.camera_mode = 1
	f.cockpit_style = "3d"
	root.add_child(f)
	await process_frame
	await physics_frame
	if f.player != null:
		var e = Aircraft.new()
		e.alive = true
		e.global_position = f.player.global_position + Vector3(2500, 400, -6000)
		root.add_child(e)
		f.enemies.append(e)
		f.targets.append(e)
		f.player_lock = e
		for i in 5:
			await process_frame
		var img: Image = root.get_viewport().get_texture().get_image()
		if img != null and not img.is_empty():
			var p := ProjectSettings.globalize_path("res://../shots/f16_3d_radar.png")
			print("saved ", p, " ", img.save_png(p))
	quit(0)
