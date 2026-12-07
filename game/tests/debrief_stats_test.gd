## Debrief statistics: payment (VM register 1, k$) only in campaign mode,
## fuel left from the fuel state, and the standard flight rows.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var fixture_root := Node3D.new()
	root.add_child(fixture_root)
	var flight = load("res://scripts/game/flight_scene.gd").new()
	flight.mission = load("res://scripts/formats/sc_mission.gd").new()
	flight.mission.player_id = 1
	flight.mission.parts = [{"id": 1, "side": 1}]
	flight.player = load("res://scripts/game/aircraft.gd").new()
	fixture_root.add_child(flight.player)
	flight.player.set_physics_process(false)
	flight.player.fuel = 0.5
	flight._vm_regs = {1: 2500}
	flight.campaign_mode = false
	var rows: Array = flight._debrief_stats(90.0, 2, 3)
	_check("flight time formatted",
		rows.any(func(r): return r[0] == "Flight time" and r[1] == "1:30"))
	_check("targets destroyed row",
		rows.any(func(r): return r[0] == "Targets destroyed" and r[1] == "2 / 2"))
	_check("fuel left shown",
		rows.any(func(r): return r[0] == "Fuel left" and r[1] == "50 %"))
	_check("no payment outside campaign mode",
		not rows.any(func(r): return r[0] == "Payment"))
	flight.campaign_mode = true
	rows = flight._debrief_stats(90.0, 2, 3)
	_check("payment from VM register 1 in campaign mode",
		rows.any(func(r): return r[0] == "Payment" and r[1] == "2500 k$"))
	flight.free()
	fixture_root.free()
	print("debrief_stats_test failures=%d" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", name])
	if not ok:
		failures += 1
