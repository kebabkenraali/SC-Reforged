extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted(): sc.auto_mount()
	var FlightScene = load("res://scripts/game/flight_scene.gd")
	var f = FlightScene.new()
	f.mission_file = "MISSIONS/MISN-1A.IFF"
	f.autopilot = true
	f.god_mode = true
	f.debug_log = true
	root.add_child(f)
	await process_frame
	await physics_frame
	Engine.time_scale = 30.0
	Engine.max_physics_steps_per_frame = 400
	var t0 := Time.get_ticks_msec()
	var last_op := -1
	while not f.mission_over and Time.get_ticks_msec() - t0 < 8000:
		await process_frame
		if f._player_key >= 0:
			var act: Dictionary = f._actions.get(f._player_key, {})
			var op: int = int(act.get("op", -1))
			if op != last_op:
				last_op = op
				print("ROUTE t=%.1f op=%02x arg=%d extra=%d ground=%s nav=%d pos=%s" % [
					(Time.get_ticks_msec()-t0)/1000.0, op, int(act.get("arg", -1)),
					int(act.get("extra", -1)), str(f.player.on_ground), f.nav_index,
					str(f.player.global_position)])
	print("ROUTE END over=", f.mission_over, " nav=", f.nav_index, "/", f.waypoints.size())
	quit(0)
