## Wingman radio orders (the comm panel): each order drives the friendly AI
## through its own fields, and the open menu fills the ICP display lines.
extends SceneTree

var failures := 0


class TestRunway extends Node3D:
	var mesh_instance: MeshInstance3D

	func _init() -> void:
		mesh_instance = MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(4000.0, 1.0, 80.0)
		mesh_instance.mesh = box
		add_child(mesh_instance)


func _initialize() -> void:
	await process_frame
	var fixture_root := Node3D.new()
	root.add_child(fixture_root)
	var flight = load("res://scripts/game/flight_scene.gd").new()
	flight.mission = load("res://scripts/formats/sc_mission.gd").new()
	flight.mission.player_id = 1
	flight.mission.parts = [{"id": 1, "side": 1}]
	flight.mission.spots = [Vector3.ZERO]
	var Aircraft = load("res://scripts/game/aircraft.gd")
	flight.player = Aircraft.new()
	flight.player.is_player = true
	fixture_root.add_child(flight.player)
	flight.player.set_physics_process(false)
	var wing = Aircraft.new()
	fixture_root.add_child(wing)
	wing.set_physics_process(false)
	flight.allies = [wing]
	var enemy = Aircraft.new()
	fixture_root.add_child(enemy)
	enemy.set_physics_process(false)
	enemy.global_position = Vector3(1000.0, 0.0, 0.0)
	flight.enemies = [enemy]

	var lines: Array = flight.radio_menu_lines()
	_check("closed menu has no comm lines", lines.is_empty())
	flight.radio_menu_open = true
	flight.radio_menu_index = 1
	lines = flight.radio_menu_lines()
	_check("comm panel lists the orders with the selection",
		lines.size() == flight.WINGMAN_COMMANDS.size() and String(lines[1]).begins_with(">")
		and not String(lines[0]).begins_with(">"))

	flight._order_wingmen("COVER ME")
	_check("cover me puts the wingman in formation", wing.formation_leader == flight.player)
	flight._order_wingmen("ENGAGE")
	_check("engage drops the formation and targets the nearest enemy",
		wing.formation_leader == null and wing.attack_point == enemy.global_position)
	enemy.set_meta("part_id", 42)
	flight.player_lock = enemy
	flight._order_wingmen("ATTACK MY TARGET")
	_check("attack my target passes the locked PART id", wing.attack_ids == [42])
	flight.player_lock = null
	flight._order_wingmen("ATTACK MY TARGET")
	_check("attack my target without a lock keeps the previous order", wing.attack_ids == [42])

	var runway := TestRunway.new()
	fixture_root.add_child(runway)
	flight.home_runway = runway
	flight._order_wingmen("RETURN TO BASE")
	_check("return to base routes the wingman home",
		wing.route.size() == 1 and wing.land_at is Vector3)

	flight.allies = []
	flight._order_wingmen("ENGAGE")
	_check("no wingman is reported, not crashed", flight.allies.is_empty())
	_check("an unsent order does not replace the last sent one",
		flight.wingman_command == "RETURN TO BASE")

	flight.free()
	fixture_root.free()
	print("wingman_radio_test failures=%d" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", name])
	if not ok:
		failures += 1
