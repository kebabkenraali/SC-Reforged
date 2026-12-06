## Recorded autopilot flights for EVERY playable mission.
## Godot --headless --path game --script res://tools/all_flights_capture.gd
## Writes $ROOT/tmp/all_flights.txt with one line per mission:
##   id|result|reason|time|targets|success_flag|exit|waypoints|debrief|alive
extends SceneTree

const LIMIT_MS := 30000   # real time at time_scale 100 => 3000 sim seconds

var failures := 0
var lines: Array[String] = []


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var FlightScene = load("res://scripts/game/flight_scene.gd")
	var missions: Array = sc.missions()
	Engine.time_scale = 100.0
	Engine.max_physics_steps_per_frame = 1200
	lines.append("ALL FLIGHTS - %d missions, limit %d s each, time_scale 100" % [missions.size(), LIMIT_MS / 1000])
	lines.append("id|result|reason|time|targets|success_flag|exit|waypoints|debrief|alive")

	for entry in missions:
		var file: String = str(entry.file)
		var f = FlightScene.new()
		f.mission_file = file
		f.autopilot = true
		f.god_mode = true
		f.camera_mode = 0
		root.add_child(f)
		await process_frame
		await physics_frame
		var t0 := Time.get_ticks_msec()
		while not f.mission_over and Time.get_ticks_msec() - t0 < LIMIT_MS:
			await process_frame
		var result := "NO_RESULT"
		var reason := ""
		var fltime := ""
		var targets := ""
		var report: Dictionary = {}
		for c in f.find_children("*", "", true, false):
			if "report" in c and c.report is Dictionary and not c.report.is_empty():
				report = c.report
				result = str(report.get("result", "?"))
				reason = str(report.get("reason", ""))
				for stat in report.get("stats", []):
					if stat is Array and stat.size() >= 2:
						if str(stat[0]) == "Flight time": fltime = str(stat[1])
						if str(stat[0]) == "Targets destroyed": targets = str(stat[1])
				break
		var alive: bool = f.player != null and f.player.alive
		lines.append("%s|%s|%s|%s|%s|%d|%d|%d/%d|%s|%s" % [file, result, reason,
			fltime, targets, f._success_flag, f._exit_code, f.nav_index,
			f.waypoints.size(), "yes" if not report.is_empty() else "no",
			"yes" if alive else "no"])
		if result == "NO_RESULT":
			failures += 1
		f.queue_free()
		await process_frame

	var path := ProjectSettings.globalize_path("res://../tmp/all_flights.txt")
	var out := FileAccess.open(path, FileAccess.WRITE)
	if out != null:
		out.store_string("\n".join(lines) + "\n")
		out.close()
	for ln in lines:
		print(ln)
	print("all_flights_capture failures=", failures)
	quit(failures)
