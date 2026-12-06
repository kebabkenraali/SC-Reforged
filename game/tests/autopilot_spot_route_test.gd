## A5 remains a reachable route target even when it starts behind the aircraft.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var fixture_root = Node3D.new()
	root.add_child(fixture_root)
	var flight = load("res://scripts/game/flight_scene.gd").new()
	var terrain = TestTerrain.new()
	flight.terrain = terrain
	flight.mission = load("res://scripts/formats/sc_mission.gd").new()
	flight.mission.player_id = 21
	flight.mission.parts = [{"id": 21}]
	flight.mission.spots = [Vector3.ZERO, Vector3(0.0, 0.0, 10000.0)]
	flight.player = load("res://scripts/game/aircraft.gd").new()
	fixture_root.add_child(flight.player)
	flight.player.set_physics_process(false)
	flight.player.terrain = terrain
	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 220.0)
	flight._part_nodes[0] = flight.player
	flight._player_key = 21
	flight.waypoints = [{"pos": Vector3(0.0, 1000.0, 10000.0)}]
	flight.nav_index = flight.waypoints.size()
	flight.vm_action(21, 0xa5, 1)
	flight._script_autopilot_enabled = true
	flight.autopilot = true
	var closest := 10000.0
	var max_altitude: float = flight.player.global_position.y

	for _i in 1800:
		flight._autopilot()
		flight.player._flight(1.0 / 6.0)
		var distance: float = Vector2(flight.player.global_position.x,
			flight.player.global_position.z - flight.mission.spots[1].z).length()
		closest = minf(closest, distance)
		max_altitude = maxf(max_altitude, flight.player.global_position.y)
		if flight.vm_action_done(21):
			break

	var final_local: Vector3 = flight.player.global_transform.basis.transposed() * (
		flight.mission.spots[1] - flight.player.global_position).normalized()
	var final_bearing: float = rad_to_deg(atan2(final_local.x, -final_local.z))
	_check("rear A5 SPOT closes within action range", closest < 1500.0, "closest %.0f m" % closest)
	_check("route turn stays below 6 km", max_altitude < 6000.0, "max altitude %.0f m" % max_altitude)
	print("A5_ROUTE pos=%s target_bearing=%.0f bank=%.0f turn=%d speed=%.0f controls=%s" % [
		flight.player.global_position, final_bearing,
		-rad_to_deg(flight.player.global_transform.basis.get_euler().z), flight.player._towards_behind_dir,
		flight.player.speed(), flight.player.controls])
	flight.mission.spots[1] = Vector3(10000.0, 0.0, 0.0)
	flight.player.respawn(Vector3(0.0, 1000.0, 0.0), 0.0, 220.0)
	flight.player._towards_behind_dir = 0
	closest = 10000.0
	for _i in 1800:
		flight._autopilot()
		flight.player._flight(1.0 / 6.0)
		var distance: float = Vector2(flight.player.global_position.x - flight.mission.spots[1].x,
			flight.player.global_position.z - flight.mission.spots[1].z).length()
		closest = minf(closest, distance)
	_check("A5 route closes a 90-degree side target", closest < 1500.0, "closest %.0f m" % closest)
	flight.mission.spots[1] = Vector3(-10000.0, 0.0, 0.0)
	flight.player.respawn(Vector3(0.0, 1000.0, 0.0), 0.0, 220.0)
	flight.player._towards_behind_dir = 0
	closest = 10000.0
	for _i in 1800:
		flight._autopilot()
		flight.player._flight(1.0 / 6.0)
		var distance: float = Vector2(flight.player.global_position.x - flight.mission.spots[1].x,
			flight.player.global_position.z - flight.mission.spots[1].z).length()
		closest = minf(closest, distance)
	_check("A5 route closes a 90-degree left target", closest < 1500.0, "closest %.0f m" % closest)
	flight.mission.spots[1] = Vector3(11500.0, 1832.0, 0.0)
	flight.player.respawn(Vector3(0.0, 8500.0, 0.0), 0.0, 281.0)
	flight.player._towards_behind_dir = 0
	closest = 11500.0
	for _i in 1800:
		flight._autopilot()
		flight.player._flight(1.0 / 6.0)
		var distance: float = Vector2(flight.player.global_position.x - flight.mission.spots[1].x,
			flight.player.global_position.z - flight.mission.spots[1].z).length()
		closest = minf(closest, distance)
	_check("high-altitude A5 SPOT remains reachable", closest < 1500.0, "closest %.0f m" % closest)
	terrain.ridge_height = 5000.0
	flight.mission.spots[1] = Vector3(0.0, 0.0, -10000.0)
	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 220.0)
	flight.nav_index = flight.waypoints.size()
	flight._ap_debug = ""
	flight._autopilot()
	var route_target_y: float = float(flight._ap_debug.get_slice("target_y=", 1).get_slice(" ", 0))
	_check("A5 route steering point clears a terrain ridge", route_target_y >= 6000.0,
		flight._ap_debug)
	flight.player.respawn(Vector3(0.0, 1000.0, 0.0), 0.0, 500.0)
	flight.player.velocity = Vector3(0.0, -250.0, -433.0)
	flight._ap_debug = ""
	flight._autopilot()
	_check("A5 route checks terrain before a direct ground-SPOT approach", flight._ap_debug.begins_with("terrain pull-up"))
	_check("A5 terrain recovery commands nose-up pitch", flight.player.pitch_rate_override > 0.0)
	flight.free()
	fixture_root.free()
	print("autopilot_spot_route_test failures=%d" % failures)
	quit(failures)


func _check(name: String, ok: bool, detail := "") -> void:
	print("%s %s%s" % ["PASS" if ok else "FAIL", name, ": " + detail if not detail.is_empty() else ""])
	if not ok:
		failures += 1


class TestTerrain extends RefCounted:
	var ridge_height := 0.0

	func height_at(_x: float, z: float) -> float:
		if ridge_height > 0.0 and z > -6000.0 and z < -4000.0:
			return ridge_height
		return 0.0