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
	# Weapon-release checks below exercise the autopilot's firing path, which
	# is off by default (--ap_fire): enable it explicitly for this fixture.
	flight.ap_fire = true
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

	# Break-off: no air stores and a bandit out of gun reach after two minutes
	# used to keep the AI circling at the bank limit until the timeout.
	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 200.0)
	flight.player.missiles = {}
	flight.player.missile_cooldown = 0.0
	flight.player_lock = null
	flight.waypoints = []
	flight.targets = []
	flight.ground_objects = []
	enemy.global_position = Vector3(0.0, 3000.0, -6000.0)
	flight.autopilot = true
	flight.autopilot_land = false
	flight._sim_time = 200.0
	flight._ap_fight_t0 = 70.0   # 130 s of chasing already
	flight._autopilot()
	_check("autopilot breaks off an unwinnable turning fight",
		flight.autopilot == false and flight.autopilot_land == true,
		"autopilot=%s land=%s" % [flight.autopilot, flight.autopilot_land])

	# MID1 stage 4 (demo smoke, 13.12.): the same stall happened with two
	# AMRAAMs still aboard. Two minutes without 3 km of closure must break
	# off too; a real intercept closing 14 km in that time must not.
	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 200.0)
	flight.player.missiles = {"AMRAAM": 2}
	flight.player.missile_cooldown = 20.0
	flight.player_lock = null
	flight.enemies = [enemy]
	flight.waypoints = []
	flight.targets = []
	flight.ground_objects = []
	enemy.global_position = Vector3(0.0, 3000.0, -6000.0)
	flight.autopilot = true
	flight.autopilot_land = false
	flight._sim_time = 200.0
	flight._ap_fight_t0 = 70.0
	flight._ap_fight_start_dist = 6000.0
	flight._autopilot()
	_check("autopilot breaks off a stalled fight with missiles left",
		not flight.autopilot and flight.autopilot_land,
		"autopilot=%s land=%s" % [flight.autopilot, flight.autopilot_land])

	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 200.0)
	flight.player.missiles = {"AMRAAM": 2}
	flight.player.missile_cooldown = 20.0
	flight.enemies = [enemy]
	enemy.global_position = Vector3(0.0, 3000.0, -6000.0)
	flight.autopilot = true
	flight.autopilot_land = false
	flight._sim_time = 200.0
	flight._ap_fight_t0 = 70.0
	flight._ap_fight_start_dist = 20000.0
	flight._autopilot()
	_check("genuine intercept with closure is not broken off",
		flight.autopilot and not flight.autopilot_land,
		"autopilot=%s land=%s" % [flight.autopilot, flight.autopilot_land])

	# P0.1: AGM ground lock must reach parked enemy aircraft in `targets`
	# (Aircraft has no center()/hittable/is_target and is not in
	# ground_objects). Measured blocker: p01_instrumented.out inGO=false
	# on every lockdbg sample; MISN-1C has no parked jets in the ground
	# phase, so the lock path is pinned here instead.
	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 200.0)
	flight.player.missiles = {"AGM-65D": 4}
	flight.weapon_mode = "agm"
	flight.enemies = []
	flight.ground_objects = []
	var parked = load("res://scripts/game/aircraft.gd").new()
	fixture_root.add_child(parked)
	parked.set_physics_process(false)
	parked.respawn(Vector3(0.0, 2900.0, -5000.0), 0.0, 0.0)
	parked.on_ground = true
	parked.team = 2
	parked.model_name = "MIG21"
	parked.display_name = "MIG21"
	flight.targets = [parked]
	flight._update_lock()
	_check("AGM lock reaches parked enemy aircraft in targets", flight.ground_lock == parked,
		"ground_lock=%s" % [flight.ground_lock.display_name if flight.ground_lock else "-"])
	parked.team = 1
	flight._update_lock()
	_check("AGM lock ignores friendly parked aircraft", flight.ground_lock == null,
		"ground_lock=%s" % [flight.ground_lock.display_name if flight.ground_lock else "-"])
	parked.team = 2
	parked.on_ground = false
	flight._update_lock()
	_check("AGM lock ignores flying aircraft in targets", flight.ground_lock == null,
		"ground_lock=%s" % [flight.ground_lock.display_name if flight.ground_lock else "-"])
	parked.free()

	# P0.2: bomb release gate must trigger on the computed approach.
	# lapimeno25.log: along < -1000 on 98.9% of bomb-mode ticks (gate hit
	# 1/6156, bombs dropped 0) because the release solve clamped altitude
	# AFTER iterating X/Z at the old altitude - every flown release was
	# higher than the solved one, so every predicted impact overshot.
	# Fix: solve at a fixed terrain-safe release altitude. No mission in
	# the verified set has a bombable ground target on the autopilot path
	# (MISN-1C's only candidate is the friendly C-130), so pin it here:
	# fly the ground profile at a ground target on flat (null) terrain.
	flight.player.respawn(Vector3(0.0, 900.0, 0.0), 0.0, 220.0)
	flight.player.missiles = {"MK82": 4}
	flight.weapon_mode = "bomb"
	flight.enemies = []
	flight.ground_objects = []
	var gtarget = TestGroundTarget.new()
	fixture_root.add_child(gtarget)
	gtarget.global_position = Vector3(0.0, 0.0, -8000.0)
	flight.targets = [gtarget]
	flight.ground_objects = [gtarget]
	flight._ap_gtgt = gtarget
	flight._ap_run_out = false
	flight.stats.bombs = 0
	var bomb_steps := 0
	for i in 3600:
		flight._autopilot_ground()
		flight.player._flight(1.0 / 60.0)
		bomb_steps = i
		if flight.stats.bombs > 0:
			break
	_check("bomb gate releases on the computed approach (P0.2)", flight.stats.bombs > 0,
		"bombs=%d steps=%d last_along=%.0f" % [flight.stats.bombs, bomb_steps, flight._ap_along])
	# P0.1 follow-up: own-side objects are not objectives. Counting them kept
	# MISN-1C permanently "13/14 incomplete" (friendly ground structures).
	gtarget.alive = true
	flight.targets = [gtarget]
	gtarget.team = 1
	_check("friendly target does not count as an objective", flight.targets_left() == 0,
		"left=%d" % flight.targets_left())
	gtarget.team = 2
	_check("enemy target counts as an objective", flight.targets_left() == 1,
		"left=%d" % flight.targets_left())
	# Cannon strafe: with no AGMs and no bombs the gun is the only ground
	# weapon. The autopilot must line up on the target and fire.
	gtarget.free()
	flight.player.respawn(Vector3(0.0, 900.0, 0.0), 0.0, 220.0)
	flight.player.missiles = {}
	flight.weapon_mode = "air"
	flight.enemies = []
	flight.waypoints = []
	var starget = TestGroundTarget.new()
	fixture_root.add_child(starget)
	starget.global_position = Vector3(0.0, 0.0, -1400.0)
	flight.targets = [starget]
	flight.ground_objects = [starget]
	flight._ap_gtgt = starget
	flight.stats.shots = 0
	var strafe_steps := 0
	for i in 900:
		flight._autopilot_ground()
		flight.player._flight(1.0 / 60.0)
		strafe_steps = i
		if flight.stats.shots > 0:
			break
	_check("autopilot strafes a ground target when out of missiles and bombs",
		flight.stats.shots > 0, "shots=%d steps=%d" % [flight.stats.shots, strafe_steps])
	starget.free()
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


class TestGroundTarget extends Node3D:
	var alive := true
	var display_name := "Test ground target"
	var velocity := Vector3.ZERO
	var team := 2

	func center() -> Vector3:
		return global_position