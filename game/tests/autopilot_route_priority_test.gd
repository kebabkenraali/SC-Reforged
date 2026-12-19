## Ground targets outside weapon range must not preempt the mission route.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var flight = load("res://scripts/game/flight_scene.gd").new()
	var fixture_root = Node3D.new()
	root.add_child(fixture_root)
	flight.player = load("res://scripts/game/aircraft.gd").new()
	fixture_root.add_child(flight.player)
	flight.player.set_physics_process(false)
	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 80.0)
	flight.autopilot = true
	flight.weapon_mode = "agm"
	flight.player.missiles = {"AGM-65D": 1}
	flight.enemies = []
	flight.waypoints = [
		{"pos": Vector3(0.0, 3000.0, -10000.0), "radius": 0.0},
		{"pos": Vector3(0.0, 3000.0, -20000.0), "radius": 0.0}
	]
	flight.nav_index = 0
	var target = TestGroundTarget.new()
	fixture_root.add_child(target)
	target.global_position = Vector3(60000.0, 0.0, 0.0)
	flight.targets = [target]

	flight._autopilot()
	_check("distant ground target does not preempt route", flight._ap_debug.begins_with("route ground target="))
	_check("route waypoint remains current", flight.nav_index == 0)
	_check("low-speed route uses full throttle", flight.player.throttle >= 0.99)
	_check("low-speed route uses afterburner", flight.player.afterburner)

	target.global_position = Vector3(5000.0, 0.0, 0.0)
	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 220.0)
	flight._ap_gtgt = null
	flight._autopilot()
	_check("near ground target still starts an attack", flight._ap_debug.begins_with("agm dist="))

	target.global_position = Vector3(60000.0, 0.0, 0.0)
	flight.nav_index = flight.waypoints.size()
	flight.autopilot = true
	flight.autopilot_land = false
	flight._ap_debug = ""
	# P0.1 (flight_scene.gd _autopilot): route complete with ground targets
	# still alive must NOT hand over to landing - direct MISN-1C flights
	# landed "incomplete" with 0 ground kills that way. The ground attack
	# engages instead, even from 60 km (the approach flight).
	flight._ap_gtgt = null
	flight._autopilot()
	_check("route completion engages ground attack while targets remain (P0.1)",
		flight.autopilot and flight._ap_gtgt == target)
	# With no targets left the handoff to landing still happens.
	flight.targets = []
	flight._ap_gtgt = null
	flight.autopilot = true
	flight._autopilot()
	_check("route completion with no targets hands off to landing", not flight.autopilot)

	flight.free()
	fixture_root.free()
	print("autopilot_route_priority_test failures=%d" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", name])
	if not ok:
		failures += 1


class TestGroundTarget extends Node3D:
	var alive := true
	var display_name := "Test ground target"

	func center() -> Vector3:
		return global_position