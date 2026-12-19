## Loads every playable mission headless and checks the player and targets.
extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	# Loaded at runtime: the scene script refers to autoloads that a preload
	# in a --script test would compile before they exist.
	var FlightScene = load("res://scripts/game/flight_scene.gd")
	var failures := 0
	for m in sc.missions():
		var f = FlightScene.new()
		f.mission_file = m.file
		root.add_child(f)
		await process_frame
		await physics_frame
		var ok: bool = f.player != null and f.player.alive and f.mission != null
		print("%s %-24s %-9s targets=%2d enemies=%d objects=%3d" % ["OK  " if ok else "FAIL",
			m.file.get_file(), m.area, f.targets.size(), f.enemies.size(), f.ground_objects.size()])
		if not ok:
			failures += 1
		# The mission's aircraft are the original PART data: every spawned
		# enemy must be an aircraft whose original model comes from the
		# mission and whose allegiance differs from the player's. Allegiance
		# is the camp byte (+0x2D), not the side byte - the side byte is not a
		# friend/foe flag (MISSION_PLAYABLE_PIPELINE_ANALYSIS §28).
		var player_camp: int = int(f.mission.player_part().get("camp", 1))
		for e in f.enemies:
			var k: String = e.model_name.get_file().get_basename()
			var orig: String = e.get_meta("part_model", "")
			var camp: int = int(e.get_meta("part_camp", -1))
			var ok_m: bool = e.has_meta("part_model") and orig != "" \
					and camp != player_camp and k == orig
			if not ok_m:
				print("FAIL %s: enemy '%s' camp=%s (player %s) original_part='%s'" % [m.file.get_file(), k, camp, player_camp, orig])
				failures += 1
		for a in f.allies:
			if a == f.player:
				continue
			if a.has_meta("part_model") and int(a.get_meta("part_camp", -1)) != player_camp \
					and not f._escort_ids.has(a.get_meta("part_id", -1)):
				print("FAIL %s: ally '%s' with enemy-camp data" % [m.file.get_file(), a.model_name])
				failures += 1
		f.queue_free()
		await process_frame
	print("all_missions_test failures=%d" % failures)
	quit(failures)
