## Visual proof captures for TWI and CCRP overlays. Windowed Godot only.
##   Godot --path game --script res://tools/capture_gauges.gd
extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var FlightScene = load("res://scripts/game/flight_scene.gd")
	var Aircraft = load("res://scripts/game/aircraft.gd")

	# --- TWI: one live hostile and one SAM-like ground site -------------------
	var f = FlightScene.new()
	f.mission_file = "MISSIONS/MISN-1A.IFF"
	f.camera_mode = 1
	root.add_child(f)
	await process_frame
	await physics_frame
	if f.player != null:
		var e = Aircraft.new()
		e.alive = true
		e.global_position = f.player.global_position + Vector3(1200, 300, -4000)
		root.add_child(e)
		f.enemies.append(e)
		f.targets.append(e)
		f.player_lock = e
		await process_frame
		await process_frame
		_shot("twi_proof.png")
	f.queue_free()
	await process_frame

	# --- CCRP: arcade bomb release with a live tracking window ----------------
	var settings := root.get_node("Settings")
	settings.mode_override = "arcade"
	var b = FlightScene.new()
	b.mission_file = "MISSIONS/MISN-1A.IFF"
	b.camera_mode = 1
	b.cockpit_style = "photo"
	root.add_child(b)
	await process_frame
	await physics_frame
	if b.player != null:
		b.weapon_mode = "bomb"
		b.player.missiles["MK82"] = 4
		b._player_bomb()
		await process_frame
		await process_frame
		print("CCRP check: windows=", b.cockpit_windows != null,
			" visible=", b.cockpit_windows != null and b.cockpit_windows.track_quad.visible,
			" follow=", b.cockpit_windows != null and is_instance_valid(b.cockpit_windows.follow))
		await RenderingServer.frame_post_draw
		var tv: Image = b.cockpit_windows.track_vp.get_texture().get_image()
		if tv != null and not tv.is_empty():
			var tp := ProjectSettings.globalize_path("res://../shots/ccrp_viewport.png")
			print("saved ", tp, " ", tv.save_png(tp))
		_shot("ccrp_proof.png")
	b.queue_free()
	settings.mode_override = ""
	print("captures done")
	quit(0)


func _shot(name: String) -> void:
	var img: Image = root.get_viewport().get_texture().get_image()
	if img != null and not img.is_empty():
		var path := ProjectSettings.globalize_path("res://../shots/" + name)
		print("saved ", path, " ", img.save_png(path))
