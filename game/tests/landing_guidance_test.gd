## Landing guidance stays available when PROG requests a landing before the
## player's navigation route has reached its final waypoint.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var fixture_root = Node3D.new()
	root.add_child(fixture_root)
	var flight = load("res://scripts/game/flight_scene.gd").new()
	flight.mission = load("res://scripts/formats/sc_mission.gd").new()
	flight.mission.player_id = 21
	flight.mission.parts = [{"id": 21, "side": 1}]
	flight.mission.spots = [Vector3(20000.0, 0.0, 0.0), Vector3.ZERO]
	flight.player = load("res://scripts/game/aircraft.gd").new()
	fixture_root.add_child(flight.player)
	flight.player.set_physics_process(false)
	flight.player.global_position = Vector3(1000.0, 1000.0, 0.0)
	flight._part_nodes[0] = flight.player
	flight._player_key = 21
	flight.waypoints = [
		{"name": "A5 target", "pos": Vector3(20000.0, 0.0, 0.0)},
		{"name": "return", "pos": Vector3.ZERO}
	]
	flight.nav_index = 0
	flight.home_runway = TestRunway.new()
	fixture_root.add_child(flight.home_runway)

	_check("route alone does not request landing guidance", flight.landing_info().is_empty())
	flight.autopilot_land = true
	_check("landing autopilot gets guidance before final waypoint", not flight.landing_info().is_empty())
	flight.autopilot_land = false
	flight.nav_index = flight.waypoints.size() - 1
	_check("final waypoint still enables landing guidance", not flight.landing_info().is_empty())

	flight.nav_index = 0
	flight.vm_action(21, 0xa5, 0)
	flight.player.respawn(Vector3(15000.0, 1000.0, 0.0), 0.0, 220.0)
	_check("A5 remains pending five kilometres from its waypoint", not flight.vm_action_done(21))
	flight._update_nav()
	_check("route advancement waits for the active A5 SPOT", flight.nav_index == 0)
	flight.player.respawn(Vector3(19000.0, 1000.0, 0.0), 0.0, 220.0)
	flight._update_nav()
	_check("A5 permits route advancement inside its own radius", flight.nav_index == 1 and flight.vm_action_done(21))

	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 220.0)
	var rear_target := Vector3(5000.0, 3000.0, 10000.0)
	var initial_local: Vector3 = flight.player.global_transform.basis.transposed() * (
		rear_target - flight.player.global_position).normalized()
	var initial_bearing: float = absf(atan2(initial_local.x, -initial_local.z))
	for _i in 600:
		flight.player.steer_heading(rear_target, 0.8)
		flight.player._flight(1.0 / 60.0)
	var final_local: Vector3 = flight.player.global_transform.basis.transposed() * (
		rear_target - flight.player.global_position).normalized()
	var final_bearing: float = absf(atan2(final_local.x, -final_local.z))
	_check("heading autopilot converges on a rear-right target", final_bearing < initial_bearing - 0.14,
		"bearing %.0f -> %.0f degrees, bank %.0f, speed %.0f" % [
			rad_to_deg(initial_bearing), rad_to_deg(final_bearing),
			-rad_to_deg(flight.player.global_transform.basis.get_euler().z), flight.player.speed()])
	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 180.0)
	var right_target := Vector3(8000.0, 3000.0, -700.0)
	var right_local: Vector3 = flight.player.global_transform.basis.transposed() * (
		right_target - flight.player.global_position).normalized()
	var right_initial_bearing: float = absf(atan2(right_local.x, -right_local.z))
	for _i in 600:
		flight.player.steer_heading(right_target, 1.0471975512)
		flight.player._flight(1.0 / 60.0)
	var right_final_local: Vector3 = flight.player.global_transform.basis.transposed() * (
		right_target - flight.player.global_position).normalized()
	var right_final_bearing: float = absf(atan2(right_final_local.x, -right_final_local.z))
	_check("heading autopilot closes an 85-degree right-side target", right_final_bearing < right_initial_bearing - 0.3,
		"bearing %.0f -> %.0f degrees" % [rad_to_deg(right_initial_bearing), rad_to_deg(right_final_bearing)])

	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 220.0)
	flight.player.steer_towards(Vector3(-1000.0, 3000.0, 10000.0), 0.55, 300.0)
	var route_turn: float = signf(flight.player.controls.y)
	flight.player.steer_heading(Vector3(1000.0, 3000.0, 10000.0), 0.5)
	var landing_turn: float = signf(flight.player.controls.y)
	_check("landing turn direction is independent from route turn", route_turn < 0.0 and landing_turn > 0.0,
		"route %.0f -> landing %.0f" % [route_turn, landing_turn])

	flight.terrain = TestTerrain.new()
	var runway_info: Dictionary = flight.landing_info()
	var threshold: Vector3 = runway_info.threshold
	var runway_center: Vector3 = (runway_info.corners[0] + runway_info.corners[2]) * 0.5
	var runway_dir: Vector3 = (runway_center - threshold).normalized()
	var runway_side: Vector3 = runway_dir.cross(Vector3.UP).normalized()
	var outward: Vector3 = -runway_dir
	var heading: float = atan2(-outward.x, -outward.z)
	var inbound_heading: float = atan2(-runway_dir.x, -runway_dir.z)
	var far_approach_pos: Vector3 = threshold - runway_dir * 4000.0 + Vector3.UP * 224.0
	flight.player.respawn(far_approach_pos, heading, 180.0)
	flight.player.velocity = outward * 180.0
	flight.autopilot_land = true
	flight._ap_goaround = false
	flight._autopilot_land()
	_check("four-kilometre re-entry turn does not retrigger go-around", not flight._ap_goaround)
	var phase2_agl: float = 15.0 + tan(deg_to_rad(3.0)) * 4500.0 + 40.0
	var phase2_pos: Vector3 = threshold - runway_dir * 4500.0 + runway_side * 600.0 + Vector3.UP * phase2_agl
	flight.player.respawn(phase2_pos, inbound_heading, 180.0)
	flight.player.velocity = runway_dir * 180.0
	flight._ap_goaround = false
	flight._autopilot_land()
	_check("phase-2 intercept permits a 46-degree bank correction",
		is_equal_approx(flight.player._steering_bank_limit, 0.8),
		"bank limit %.2f" % flight.player._steering_bank_limit)
	var high_far_approach_pos: Vector3 = threshold - runway_dir * 9000.0 + Vector3.UP * 1200.0
	flight.player.respawn(high_far_approach_pos, inbound_heading, 180.0)
	flight.player.velocity = runway_dir * 180.0 + Vector3.UP * 27.0
	flight.player.pitch_rate_override = NAN
	flight._ap_goaround = false
	flight._autopilot_land()
	_check("far approach counters a climb with direct pitch-rate control",
		not is_nan(flight.player.pitch_rate_override) and flight.player.pitch_rate_override < 0.0,
		"pitch rate %.3f" % flight.player.pitch_rate_override)

	var off_cone_pos: Vector3 = threshold - runway_dir * 2000.0 - runway_side * 4000.0 + Vector3.UP * 500.0
	flight.player.respawn(off_cone_pos, inbound_heading, 180.0)
	flight.player.velocity = runway_dir * 180.0
	flight._ap_goaround = false
	flight._ap_debug = ""
	flight._autopilot_land()
	_check("off-cone re-entry is not treated as a missed approach", not flight._ap_goaround)
	_check("off-cone phase-1 rejoin can bank to 60 degrees",
		is_equal_approx(flight.player._steering_bank_limit, 1.0471975512),
		"bank limit %.2f" % flight.player._steering_bank_limit)
	var has_bearing: bool = flight._ap_debug.contains("bearing=")
	var off_cone_bearing: float = float(flight._ap_debug.get_slice("bearing=", 1).get_slice(" ", 0))
	_check("off-cone target stays ahead before the runway", has_bearing and absf(off_cone_bearing) < 90.0,
		flight._ap_debug)
	var near_off_cone_pos: Vector3 = threshold - runway_dir * 500.0 - runway_side * 400.0 + Vector3.UP * 400.0
	flight.player.respawn(near_off_cone_pos, heading, 180.0)
	flight.player.velocity = outward * 180.0
	flight._ap_goaround = false
	flight._ap_debug = ""
	flight._autopilot_land()
	var approach_alt_cmd: float = float(flight._ap_debug.get_slice("altcmd=", 1).get_slice(" ", 0))
	_check("near-final off-cone intercept does not hold a 300 m terrain floor",
		approach_alt_cmd - threshold.y < 150.0, flight._ap_debug)
	var off_cone_overrun_pos: Vector3 = threshold + runway_dir * 3000.0 + runway_side * 4000.0 + Vector3.UP * 500.0
	flight.player.respawn(off_cone_overrun_pos, inbound_heading, 180.0)
	flight.player.velocity = runway_dir * 180.0
	flight._ap_goaround = false
	flight._ap_goaround_reason = ""
	flight._autopilot_land()
	_check("off-cone runway overrun still triggers a go-around",
		flight._ap_goaround and flight._ap_goaround_reason.contains("overflown"),
		flight._ap_goaround_reason)

	var long_target_agl: float = 15.0 + tan(deg_to_rad(3.0)) * 3900.0
	var recoverable_high_pos: Vector3 = threshold - runway_dir * 3900.0 + Vector3.UP * (long_target_agl + 450.0)
	flight.player.respawn(recoverable_high_pos, inbound_heading, 180.0)
	flight.player.velocity = runway_dir * 180.0
	flight._ap_goaround = false
	flight._autopilot_land()
	_check("450 m high glide intercept at 3.9 km remains recoverable", not flight._ap_goaround)

	var short_target_agl: float = 15.0 + tan(deg_to_rad(3.0)) * 1500.0
	var unsafe_high_pos: Vector3 = threshold - runway_dir * 1500.0 + Vector3.UP * (short_target_agl + 600.0)
	flight.player.respawn(unsafe_high_pos, inbound_heading, 180.0)
	flight.player.velocity = runway_dir * 180.0
	flight._ap_goaround = false
	flight._autopilot_land()
	_check("unsafe high short final still requests a go-around", flight._ap_goaround)
	var low_short_target: float = 15.0 + tan(deg_to_rad(3.0)) * 1500.0
	var recoverable_low_pos: Vector3 = threshold - runway_dir * 1500.0 + Vector3.UP * (low_short_target - 70.0)
	flight.player.respawn(recoverable_low_pos, inbound_heading, 180.0)
	flight.player.velocity = runway_dir * 180.0
	flight._ap_goaround = false
	flight._autopilot_land()
	_check("70 m below slope at 1.5 km remains recoverable", not flight._ap_goaround)
	var unsafe_low_target: float = 15.0 + tan(deg_to_rad(3.0)) * 3500.0
	var unsafe_low_pos: Vector3 = threshold - runway_dir * 3500.0 + Vector3.UP * (unsafe_low_target - 600.0)
	flight.player.respawn(unsafe_low_pos, inbound_heading, 180.0)
	flight.player.velocity = runway_dir * 180.0
	flight._ap_goaround = false
	flight._autopilot_land()
	_check("600 m below slope at 3.5 km still requests a go-around", flight._ap_goaround)
	var high_terminal_pos: Vector3 = threshold - runway_dir * 1200.0 + Vector3.UP * 300.0
	flight.player.respawn(high_terminal_pos, inbound_heading, 150.0)
	flight.player.velocity = runway_dir * 150.0
	flight._ap_goaround = false
	flight._ap_debug = ""
	flight._autopilot_land()
	var high_terminal_sink: float = float(flight._ap_debug.get_slice("flare_sink=", 1).get_slice(" ", 0))
	_check("high terminal intercept retains sink to catch the glide slope",
		flight._ap_debug.contains("flare_sink=") and high_terminal_sink > 9.0,
		flight._ap_debug)
	var early_flare_pos: Vector3 = threshold - runway_dir * 1200.0 + Vector3.UP * 100.0
	flight.player.respawn(early_flare_pos, inbound_heading, 150.0)
	flight.player.velocity = runway_dir * 150.0 + Vector3.UP * -9.0
	flight._ap_goaround = false
	flight._ap_debug = ""
	flight._autopilot_land()
	_check("terminal flare begins 1.2 km out and arrests a 9 m/s sink",
		flight._ap_debug.contains("flare_sink=") and flight.player.pitch_rate_override > 0.0,
		flight._ap_debug)
	var flare_pos: Vector3 = threshold + runway_dir * 300.0 + Vector3.UP * 100.0
	flight.player.respawn(flare_pos, inbound_heading, 150.0)
	flight.player.velocity = runway_dir * 150.0
	flight.player.land_at = flight.mission.spots[1]  # A2 SPOT at runway center
	flight._ap_goaround = false
	flight._ap_debug = ""
	flight._autopilot_land()
	var flare_sink: float = float(flight._ap_debug.get_slice("flare_sink=", 1).get_slice(" ", 0))
	_check("terminal flare commands touchdown-safe sink", flight._ap_debug.contains("flare_sink=") and flare_sink < 7.0,
		flight._ap_debug)
	var threshold_past_target: float = float(flight._ap_debug.get_slice("tgt=", 1).get_slice(" ", 0))
	_check("glide target does not rise after crossing the threshold", threshold_past_target < 20.0,
		flight._ap_debug)
	var flare_target_offset: float = float(flight._ap_debug.get_slice("target_offset=", 1).get_slice(" ", 0))
	_check("terminal flare target remains inside runway bounds",
		flight._ap_debug.contains("target_offset=") and flare_target_offset < 5000.0, flight._ap_debug)
	var script_spot_offset: float = float(flight._ap_debug.get_slice("spot_target=", 1).get_slice(" ", 0))
	# The autopilot clamps the flare target to 300 m past the threshold (touchdown zone)
	# for safety, not the exact A2 SPOT. The SPOT determines which runway and where
	# the A2 action completes; the flare always aims for the touchdown zone.
	# With the test runway (10 km long), threshold is at -5000 from center,
	# so 300 m past threshold = -4700 from center. A2 SPOT is at center (0).
	# Expected offset = 4700 m.
	_check("terminal flare targets the touchdown zone (clamped)",
		flight._ap_debug.contains("spot_target=") and absf(script_spot_offset - 4700.0) < 10.0, flight._ap_debug)
	flight.player.respawn(flare_pos, inbound_heading, 150.0)
	flight.player.velocity = runway_dir * 150.0 + Vector3.UP * -10.0
	for _i in 24:
		flight._autopilot_land()
		flight.player._flight(1.0 / 6.0)
	_check("10x flare reduces actual sink below touchdown limit", flight.player.velocity.y > -7.0,
		"vertical speed %.1f m/s" % flight.player.velocity.y)

	var off_cone_goaround_pos: Vector3 = threshold - runway_dir * 9000.0 - runway_side * 5000.0 + Vector3.UP * 1000.0
	flight.player.respawn(off_cone_goaround_pos, heading, 180.0)
	flight.autopilot_land = true
	flight._ap_goaround = true
	flight._autopilot_land()
	_check("go-around stays active outside the lateral release gate", flight._ap_goaround)

	var goaround_pos: Vector3 = threshold - runway_dir * 9000.0 - runway_side * 1000.0 + Vector3.UP * 1000.0
	flight.player.respawn(goaround_pos, heading, 180.0)
	flight.autopilot_land = true
	flight._ap_goaround = true
	flight.player._behind_dir = 1
	flight._autopilot_land()
	_check("go-around re-entry chooses a fresh turn direction", flight.player.controls.y < 0.0,
		"re-entry bank command %.2f" % flight.player.controls.y)

	flight.player.respawn(flight.home_runway.global_position + Vector3.UP * 200.0, 0.0, 70.0)
	flight._script_autopilot_enabled = true
	flight.vm_action(21, 0xa2, 1)
	flight._autopilot_land()
	_check("low-speed A2 at the runway starts a safe departure", flight.player.throttle >= 0.99 and flight.player.afterburner)
	var departure_target: Vector3 = flight._ap_departure_target
	flight.vm_action(21, 0xa2, 1)
	_check("repeated A2 ticks preserve the active departure", flight._ap_departure_active and flight._ap_departure_target == departure_target)
	var departure_distance: float = Vector2(departure_target.x - flight.home_runway.global_position.x,
		departure_target.z - flight.home_runway.global_position.z).length()
	_check("initial A2 departure clears the landing-geometry capture zone", departure_distance > 20000.0,
		"departure distance %.0f m" % departure_distance)
	flight.player.respawn(departure_target + Vector3.UP * 1000.0, 0.0, 180.0)
	flight._autopilot_land()
	_check("safe departure releases to the landing approach", not flight._ap_departure_active)

	flight.home_runway = null
	flight.player.respawn(Vector3(5000.0, 3000.0, 0.0), 0.0, 220.0)
	flight.nav_index = flight.waypoints.size()
	flight._script_autopilot_enabled = true
	flight.vm_action(21, 0xa5, 1)
	flight.autopilot_land = false
	flight._ap_debug = ""
	_check("A5 remains pending five kilometres from its SPOT", not flight.vm_action_done(21))
	flight._autopilot()
	_check("pending A5 defers automatic landing handoff", flight.autopilot and not flight.autopilot_land)
	_check("pending A5 continues steering to its SPOT", flight._ap_debug.begins_with("script route op="))

	flight._script_autopilot_enabled = true
	flight.vm_action(21, 0xa2, 1)
	flight.autopilot = false
	flight.autopilot_land = true
	flight.vm_action(21, 0xa5, 1)
	_check("A5 resumes opted-in autopilot after an A2 state change", flight.autopilot and not flight.autopilot_land)

	var origin_runway = TestRunway.new()
	fixture_root.add_child(origin_runway)
	flight.home_runway = origin_runway
	var destination_runway = TestRunway.new()
	fixture_root.add_child(destination_runway)
	destination_runway.global_position = Vector3(10000.0, 0.0, 0.0)
	flight.ground_objects = [origin_runway, destination_runway]
	flight.mission.spots[1] = destination_runway.global_position
	flight.vm_action(21, 0xa2, 1)
	_check("A2 selects the runway nearest its scripted SPOT", flight.home_runway == destination_runway)
	_check("A2 retains its exact mission landing SPOT", flight.player.land_at.distance_to(flight.mission.spots[1]) < 0.1)
	var real_runway_info: Dictionary = flight.landing_info()
	var real_runway_center: Vector3 = (real_runway_info.corners[0] + real_runway_info.corners[2]) * 0.5
	var real_runway_dir: Vector3 = (real_runway_center - real_runway_info.threshold).normalized()
	var real_runway_side: Vector3 = real_runway_dir.cross(Vector3.UP).normalized()
	var near_a2_spot: Vector3 = real_runway_center + real_runway_side * 890.0
	flight.player.land_at = near_a2_spot
	var near_a2_target: Vector3 = flight._landing_target(real_runway_center, real_runway_dir,
		real_runway_side, real_runway_info.runway_half, real_runway_info.runway_width)
	_check("terminal target stays within the A2 action radius", near_a2_target.distance_to(near_a2_spot) < 1500.0)
	flight.player.global_position = flight.mission.spots[1] + Vector3.UP * 2.2
	flight.player.on_ground = true
	flight.player.taxi_to = null
	flight.vm_action(21, 0xa2, 1)
	_check("player A2 completes at the scripted runway SPOT", flight.vm_action_done(21))
	_check("player A2 does not use NPC transport taxi", flight.player.taxi_to == null)
	flight.home_runway = origin_runway
	flight.mission.spots[1] = Vector3(20000.0, 0.0, 0.0)
	flight.player.land_at = flight.mission.spots[1]
	flight._a2_landing_direction = Vector3.RIGHT
	flight.player.respawn(Vector3(12000.0, 1000.0, 0.0), 0.0, 180.0)
	flight.autopilot_land = true
	var a2_info: Dictionary = flight.landing_info()
	var a2_center: Vector3 = (a2_info.corners[0] + a2_info.corners[2]) * 0.5
	_check("distant A2 SPOT gets its own synthetic runway geometry", a2_info.runway == "A2" and a2_center.distance_to(flight.mission.spots[1]) < 0.1,
		"runway=%s center=%s spot=%s" % [a2_info.get("runway", "none"), a2_center, flight.mission.spots[1]])
	_check("synthetic A2 threshold is 2.5 km before the SPOT",
		absf(a2_info.threshold.distance_to(flight.mission.spots[1]) - 2500.0) < 0.1,
		"threshold=%s" % a2_info.get("threshold", Vector3.INF))
	flight.player.velocity = Vector3(0.0, 0.0, -180.0)
	var a2_info_after_turn: Dictionary = flight.landing_info()
	_check("synthetic A2 threshold stays fixed when velocity changes",
		a2_info_after_turn.threshold.distance_to(a2_info.threshold) < 0.1)
	var a2_dir: Vector3 = (a2_center - a2_info.threshold).normalized()
	var a2_side: Vector3 = a2_dir.cross(Vector3.UP).normalized()
	var a2_target: Vector3 = flight._landing_target(a2_center, a2_dir, a2_side, a2_info.runway_half, a2_info.runway_width)
	_check("synthetic terminal target stays on the A2 SPOT", a2_target.distance_to(flight.mission.spots[1]) < 0.1)

	flight.mission.spots[1] = Vector3(0.0, 0.0, -5000.0)
	flight.vm_action(21, 0xa5, 1)
	flight.nav_index = flight.waypoints.size()
	flight.player.respawn(Vector3(0.0, 3000.0, 0.0), 0.0, 220.0)
	flight._autopilot()
	_check("A5 route steering limits bank to 45 degrees",
		is_equal_approx(flight.player._steering_bank_limit, 0.7853981634),
		"bank limit %.2f" % flight.player._steering_bank_limit)
	var closest_route_distance := INF
	for _i in 1800:
		flight._autopilot()
		flight.player._flight(1.0 / 60.0)
		var route_distance: float = Vector2(
			flight.player.global_position.x - flight.mission.spots[1].x,
			flight.player.global_position.z - flight.mission.spots[1].z).length()
		closest_route_distance = minf(closest_route_distance, route_distance)
	_check("A5 autopilot closes distance to its final SPOT", closest_route_distance < 1500.0,
		"closest %.0f m" % closest_route_distance)

	var offset_runway = TestRunway.new()
	fixture_root.add_child(offset_runway)
	offset_runway.global_position = Vector3(30000.0, 0.0, 0.0)
	offset_runway.mesh_instance.position.x = 5000.0
	flight.home_runway = offset_runway
	var runway_mesh_center: Vector3 = flight._home_runway_center()
	_check("home-runway helper resolves the mesh centre", runway_mesh_center.distance_to(offset_runway.global_position) > 4000.0)
	_check("landing at the runway mesh centre counts as home", flight._is_home_runway_position(runway_mesh_center))
	_check("runway node origin at its end counts as home", flight._is_home_runway_position(offset_runway.global_position))
	var outside_runway: Vector3 = offset_runway.mesh_instance.global_transform * Vector3(0.0, 0.0, 5000.0)
	_check("landing more than 4 km outside the runway is not home", not flight._is_home_runway_position(outside_runway))

	# A go-around must not deadlock when the plane re-enters far off the
	# centreline: after the grace period it is released on the approach side
	# even with a large lateral error (phase 1 re-joins from anywhere), while
	# a fresh go-around stays latched.
	flight.player.land_at = null
	flight.player.respawn(offset_runway.global_position + Vector3.UP * 600.0, 0.0, 175.0)
	var cur_info: Dictionary = flight.landing_info()
	var cur_thr: Vector3 = cur_info.threshold
	var cur_center: Vector3 = (cur_info.corners[0] + cur_info.corners[2]) * 0.5
	var cur_dir: Vector3 = (cur_center - cur_thr).normalized()
	var cur_side: Vector3 = cur_dir.cross(Vector3.UP).normalized()
	flight.autopilot_land = true
	flight._ap_goaround = true
	flight._ap_goaround_started = flight._sim_time - 100.0
	flight.player.respawn(cur_thr - cur_dir * 9000.0 - cur_side * 2800.0 + Vector3.UP * 600.0,
		atan2(cur_dir.x, cur_dir.z) + PI, 175.0)
	flight.player.velocity = -cur_dir * 175.0
	flight._autopilot_land()
	_check("stale go-around with a large lateral error is released", not flight._ap_goaround)
	flight._ap_goaround = true
	flight._ap_goaround_started = flight._sim_time
	flight._autopilot_land()
	_check("fresh go-around stays latched inside its grace period", flight._ap_goaround)

	# A go-around that cannot converge is abandoned for a clean final after
	# two minutes, without touching the mission route index.
	flight._ap_goaround = true
	flight._ap_goaround_started = flight._sim_time - 130.0
	flight.player.respawn(cur_thr - cur_dir * 200.0 - cur_side * 2800.0 + Vector3.UP * 600.0, 0.0, 175.0)
	flight.nav_index = 3
	flight._autopilot_land()
	var approach_gap: float = Vector2(flight.player.global_position.x - cur_thr.x,
		flight.player.global_position.z - cur_thr.z).length()
	_check("unconverging go-around resets onto the final",
		not flight._ap_goaround and approach_gap > 6000.0, "gap %.0f" % approach_gap)
	_check("approach reset keeps the route index", flight.nav_index == 3, str(flight.nav_index))

	flight.free()
	fixture_root.free()
	print("landing_guidance_test failures=%d" % failures)
	quit(failures)


func _check(name: String, ok: bool, detail := "") -> void:
	print("%s %s%s" % ["PASS" if ok else "FAIL", name, ": " + detail if not detail.is_empty() else ""])
	if not ok:
		failures += 1


class TestRunway extends Node3D:
	var blast_only := true
	var display_name := "Test runway"
	var mesh_instance: MeshInstance3D

	func _init() -> void:
		mesh_instance = MeshInstance3D.new()
		var runway_mesh := BoxMesh.new()
		runway_mesh.size = Vector3(10000.0, 1.0, 100.0)
		mesh_instance.mesh = runway_mesh
		add_child(mesh_instance)


class TestTerrain extends RefCounted:
	func height_at(_x: float, _z: float) -> float:
		return 0.0