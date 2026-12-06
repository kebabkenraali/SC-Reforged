## Enemy combat AI respects its bank limit during a fast physics step.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var fixture_root = Node3D.new()
	root.add_child(fixture_root)
	var ai = load("res://scripts/game/aircraft.gd").new()
	fixture_root.add_child(ai)
	ai.set_physics_process(false)
	ai.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 200.0)
	ai.rotation.z = -deg_to_rad(20.0)
	ai.attack_point = Vector3(5000.0, 3000.0, 0.0)
	ai._ai(1.0 / 6.0)
	ai._flight(1.0 / 6.0)
	var ai_bank_after_step: float = -ai.global_transform.basis.get_euler().z
	_check("enemy attack AI respects 45 degree bank limit in fast step", ai_bank_after_step <= 0.7853981634 + 0.05,
		"bank after 10x step %.0f deg" % rad_to_deg(ai_bank_after_step))

	ai.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 200.0)
	ai.rotation.z = -deg_to_rad(40.0)
	ai._behind_dir = 0
	ai.attack_point = null
	ai.evading = true
	var missile = Node3D.new()
	fixture_root.add_child(missile)
	missile.global_position = Vector3(0.0, 3000.0, 1000.0)
	ai.incoming = [missile]
	ai._ai(1.0 / 6.0)
	ai._flight(1.0 / 6.0)
	var evasion_bank: float = -ai.global_transform.basis.get_euler().z
	_check("evasion bank stays within 60 degrees in fast step", evasion_bank <= 1.0471975512 + 0.05,
		"bank after 10x step %.0f deg" % rad_to_deg(evasion_bank))

	var flight = load("res://scripts/game/flight_scene.gd").new()
	flight.player = load("res://scripts/game/aircraft.gd").new()
	fixture_root.add_child(flight.player)
	flight.player.set_physics_process(false)
	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 200.0)
	flight.player.rotation.z = -deg_to_rad(50.0)
	flight.player.missiles = {"AMRAAM": 2}
	flight.autopilot = true
	var enemy = TestEnemy.new()
	fixture_root.add_child(enemy)
	enemy.global_position = Vector3(5000.0, 3000.0, 0.0)
	flight.enemies = [enemy]
	flight._autopilot()
	_check("player combat autopilot keeps turn authority at 50 degrees", flight.player.controls.y > 0.0,
		"bank %.0f deg, command %.2f" % [-rad_to_deg(flight.player.global_transform.basis.get_euler().z), flight.player.controls.y])
	flight.player._flight(1.0 / 6.0)
	var player_bank_after_step: float = -flight.player.global_transform.basis.get_euler().z
	_check("player combat stays within 60 degrees in fast step", player_bank_after_step <= 1.0471975512 + 0.05,
		"bank after 10x step %.0f deg" % rad_to_deg(player_bank_after_step))

	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 200.0)
	flight.player.missiles = {"AMRAAM": 2}
	flight.player.missile_cooldown = 0.0
	flight.player_lock = null
	enemy.global_position = Vector3(0.0, 3000.0, -5000.0)
	flight._autopilot()
	_check("autopilot launches an in-range missile without manual lock", flight.stats.missiles == 1,
		"missiles fired %d" % flight.stats.missiles)

	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 200.0)
	flight.player.missiles = {"SWINDERM": 1}
	flight.player.missile_cooldown = 0.0
	flight.player_lock = null
	enemy.global_position = Vector3(200.0, 3000.0, -1000.0)
	flight._autopilot()
	_check("autopilot uses a close-range heat seeker outside the gun pipper", flight.stats.missiles == 2,
		"missiles fired %d" % flight.stats.missiles)
	flight.free()

	fixture_root.free()
	print("autopilot_combat_test failures=%d" % failures)
	quit(failures)


func _check(name: String, ok: bool, detail := "") -> void:
	print("%s %s%s" % ["PASS" if ok else "FAIL", name, ": " + detail if not detail.is_empty() else ""])
	if not ok:
		failures += 1


class TestEnemy extends Node3D:
	var alive := true
	var display_name := "Test enemy"
	var velocity := Vector3.ZERO
	var health := 100.0
	var standby := false
	var attack_ids: Array = []
	var incoming: Array = []