## A landed aircraft remains grounded despite lift while still allowing takeoff.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var fixture_root = Node3D.new()
	root.add_child(fixture_root)
	var aircraft = load("res://scripts/game/aircraft.gd").new()
	fixture_root.add_child(aircraft)
	aircraft.set_physics_process(false)
	aircraft.terrain = TestTerrain.new()
	aircraft.on_ground = true
	aircraft.taxi_to = Vector3(100.0, 0.0, 0.0)
	aircraft.afterburner = true
	aircraft._ai(1.0 / 60.0)
	_check("taxiing clears afterburner", not aircraft.afterburner)
	aircraft.taxi_to = aircraft.global_position
	aircraft.afterburner = true
	aircraft._ai(1.0 / 60.0)
	_check("parked taxi clears afterburner", not aircraft.afterburner and aircraft.throttle == 0.0)

	aircraft.global_position = Vector3(0.0, 5.0, 0.0)
	aircraft.velocity = Vector3(0.0, 20.0, -80.0)
	aircraft.on_ground = true
	aircraft.controls = Vector3.ZERO
	aircraft.throttle = 0.0
	aircraft.brakes = true
	aircraft._flight(1.0 / 6.0)
	_check("neutral rollout pins the aircraft to the runway", aircraft.on_ground and absf(aircraft.global_position.y - 2.2) < 0.1,
		"ground=%s y=%.1f vy=%.1f" % [aircraft.on_ground, aircraft.global_position.y, aircraft.velocity.y])

	aircraft.global_position = Vector3(0.0, 2.2, 0.0)
	aircraft.velocity = Vector3(0.0, 0.0, -80.0)
	aircraft.on_ground = true
	aircraft.controls = Vector3(1.0, 0.0, 0.0)
	aircraft.throttle = 1.0
	aircraft.afterburner = true
	for _i in 60:
		aircraft._flight(1.0 / 60.0)
		if not aircraft.on_ground:
			break
	_check("positive takeoff stick can release the ground pin", not aircraft.on_ground or aircraft.global_position.y > 2.2)

	fixture_root.free()
	print("aircraft_ground_test failures=%d" % failures)
	quit(failures)


func _check(name: String, ok: bool, detail := "") -> void:
	print("%s %s%s" % ["PASS" if ok else "FAIL", name, ": " + detail if not detail.is_empty() else ""])
	if not ok:
		failures += 1


class TestTerrain extends RefCounted:
	func height_at(_x: float, _z: float) -> float:
		return 0.0