## Headless regression for the air-chase stall seen in the MID1 demo campaign.
## A bandit that stays outside every launch envelope with no decreasing range
## used to keep the autopilot circling at the combat bank limit forever.
## This test advances _sim_time in small steps through the real _autopilot()
## (no pre-set timer) and checks both the break-off and its genuine-intercept
## counter-case.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var fixture_root = Node3D.new()
	root.add_child(fixture_root)
	var flight = load("res://scripts/game/flight_scene.gd").new()
	flight.player = load("res://scripts/game/aircraft.gd").new()
	fixture_root.add_child(flight.player)
	flight.player.set_physics_process(false)
	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 220.0)
	flight.player.missiles = {"AMRAAM": 2}
	flight.player.missile_cooldown = 600.0
	var enemy = TestEnemy.new()
	fixture_root.add_child(enemy)
	flight.enemies = [enemy]
	flight.waypoints = []
	flight.targets = []
	flight.ground_objects = []
	flight.autopilot = true
	flight.autopilot_land = false

	# Case 1: 6 km away the whole time, two missiles still aboard.
	flight._sim_time = 0.0
	flight._ap_fight_t0 = -1.0
	flight._ap_fight_start_dist = 0.0
	var broke_at := -1.0
	for i in 1500:
		flight._sim_time += 0.1
		enemy.global_position = Vector3(0.0, 3000.0, -6000.0)
		flight._autopilot()
		if not flight.autopilot:
			broke_at = flight._sim_time
			break
	_check("stalled fight breaks off with missiles still aboard",
		broke_at >= 120.0 and broke_at < 121.0,
		"broke_at=%.1f s, land=%s" % [broke_at, str(flight.autopilot_land)])

	# Case 2: the same bandit closes 14 km during the two minutes. That is a
	# genuine intercept and must not be abandoned.
	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 220.0)
	flight.player.missile_cooldown = 600.0
	flight.autopilot = true
	flight.autopilot_land = false
	flight._sim_time = 0.0
	flight._ap_fight_t0 = -1.0
	flight._ap_fight_start_dist = 0.0
	for i in 1500:
		flight._sim_time += 0.1
		var t: float = clampf(flight._sim_time / 120.0, 0.0, 1.0)
		enemy.global_position = Vector3(0.0, 3000.0, lerpf(-20000.0, -6000.0, t))
		flight._autopilot()
	_check("closing intercept is not broken off",
		flight.autopilot and not flight.autopilot_land,
		"autopilot=%s land=%s debug=%s" % [str(flight.autopilot), str(flight.autopilot_land), flight._ap_debug])

	flight.free()
	fixture_root.free()
	print("autopilot_stall_breakoff_test failures=%d" % failures)
	quit(failures)


func _check(name: String, ok: bool, detail := "") -> void:
	print("%s %s%s" % ["PASS" if ok else "FAIL", name, ": " + detail if not detail.is_empty() else ""])
	if not ok:
		failures += 1


class TestEnemy extends Node3D:
	var alive := true
	var display_name := "Stalling bandit"
	var velocity := Vector3.ZERO
	var health := 100.0
	var standby := false
	var attack_ids: Array = []
	var incoming: Array = []
