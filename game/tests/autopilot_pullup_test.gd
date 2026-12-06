## Ground-attack autopilot pulls out of an unsafe dive before starting another run.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var fixture_root = Node3D.new()
	root.add_child(fixture_root)
	var flight = load("res://scripts/game/flight_scene.gd").new()
	flight.terrain = TestTerrain.new()
	var player = load("res://scripts/game/aircraft.gd").new()
	fixture_root.add_child(player)
	player.set_physics_process(false)
	player.respawn(Vector3(0.0, 1000.0, 0.0), 0.0, 500.0)
	player.velocity = Vector3(0.0, -250.0, -433.0)
	player.missiles = {"AGM-65D": 1}
	player.terrain = flight.terrain
	flight.player = player
	flight.weapon_mode = "agm"
	var target = TestGroundTarget.new()
	fixture_root.add_child(target)
	target.global_position = Vector3(0.0, 0.0, -5000.0)
	flight.targets = [target]

	_check("terrain safety identifies an unrecoverable bomb-run dive", flight._terrain_pullup_needed())
	flight._autopilot_ground()
	_check("ground attack pulls up before another attack run", flight._ap_debug.begins_with("terrain pull-up"))
	_check("pull-up commands positive lift", player.controls.x > 0.0)
	_check("pull-up overrides pitch rate to bring the nose up", player.pitch_rate_override > 0.0)
	_check("pull-up defers weapon attack", not flight._ap_debug.begins_with("agm dist="))

	flight.free()
	fixture_root.free()
	print("autopilot_pullup_test failures=%d" % failures)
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


class TestTerrain extends RefCounted:
	func height_at(_x: float, _z: float) -> float:
		return 0.0