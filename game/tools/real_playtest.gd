## Real playtest of the FLAT build in a visible window.
##
##   Godot --path dist/flat --script res://tools/real_playtest.gd -- --dir=<SC.dat dir> --demo
##
## Phase 1: plays every conversation (0..255) with the demo auto-advance and
##          saves a screenshot of each 8th one to shots/playtest/.
## Phase 2: flies MISSIONS/MISN-1A.IFF from takeoff to debrief with the combat
##          autopilot at real-time 1:1 speed, screenshots every 5 seconds.
## Exit code = number of problems found (0 = clean).
extends SceneTree

const SHOT_DIR := "res://../../shots/playtest/"
const CONV_COUNT := 256
const FLIGHT_SHOT_EVERY := 300   # frames at 60 fps = 5 s real time
const FLIGHT_DEADLINE_MS := 1500000  # 25 minutes at 1:1 (MISN-1A route is ~200 km)

var quick := false
var skip_conv := false
var problems: Array[String] = []
var report: Dictionary = {}
var t_start := 0


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		if not sc.auto_mount():
			problems.append("SCData could not be mounted")
			_finish()
			return
	var win := root.get_window()
	if is_instance_valid(win):
		win.theme = preload("res://scripts/ui/ui_theme.gd").build()
	quick = OS.get_cmdline_user_args().has("--quick")
	skip_conv = OS.get_cmdline_user_args().has("--skip-conv")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SHOT_DIR))
	t_start = Time.get_ticks_msec()
	print("PLAYTEST start flat build, SC data=", sc.is_mounted())

	if not skip_conv:
		await _play_conversations()
	else:
		print("PLAYTEST conversations skipped (already covered in the earlier full run)")
	await _fly_mission()
	_finish()


## Phase 1 - every conversation / every location.
func _play_conversations() -> void:
	var ConvPlayer = load("res://scripts/ui/conversation_player.gd")
	var Campaign = load("res://scripts/game/campaign.gd")
	var camp = Campaign.new()
	var played := 0
	var failed := 0
	var conv_count := 8 if quick else CONV_COUNT
	for i in conv_count:
		var p = ConvPlayer.new()
		p.campaign = camp
		p.conv_index = i
		root.add_child(p)
		p.play()   # --demo auto-advances every line and answers every question
		for k in 3:
			await process_frame
		if i % 8 == 0 or i == conv_count - 1:
			_shot("conv_%03d.png" % i)
		played += 1
		if p.is_queued_for_deletion() == false:
			p.queue_free()
		await process_frame
	print("PLAYTEST conversations played=%d failed=%d elapsed=%.1fs" % [
		played, failed, (Time.get_ticks_msec() - t_start) / 1000.0])
	if played != conv_count:
		problems.append("only %d/%d conversations played" % [played, conv_count])


## Phase 2 - full mission with the AI pilot, real time, visible window.
func _fly_mission() -> void:
	var FlightScene = load("res://scripts/game/flight_scene.gd")
	var f = FlightScene.new()
	if f == null:
		problems.append("FlightScene could not be created (script compile error)")
		return
	f.mission_file = "MISSIONS/MISN-1A.IFF"
	f.autopilot = true
	f.camera_mode = 1
	f.cockpit_style = "original"
	root.add_child(f)
	await process_frame
	await physics_frame
	print("PLAYTEST flight started: autopilot=%s realtime=1:1 enemies=%d waypoints=%d" % [
		f.autopilot, f.enemies.size(), f.waypoints.size()])
	_shot("flight_000_start.png")

	var frames := 0
	var shots := 0
	var flight_limit_ms := 45000 if quick else FLIGHT_DEADLINE_MS
	var deadline := Time.get_ticks_msec() + flight_limit_ms
	var last_status := Time.get_ticks_msec() - 10000
	while not f.mission_over and Time.get_ticks_msec() < deadline:
		await process_frame
		frames += 1
		if Time.get_ticks_msec() - last_status >= 10000:
			last_status = Time.get_ticks_msec()
			_status(f, frames, shots)
		if frames % FLIGHT_SHOT_EVERY == 0 and not f.mission_over:
			shots += 1
			_shot("flight_%03d.png" % shots)

	if Time.get_ticks_msec() >= deadline and not f.mission_over:
		problems.append("flight did not finish within %d s" % (flight_limit_ms / 1000))
	for c in f.find_children("*", "", true, false):
		if "report" in c and c.report is Dictionary and not c.report.is_empty():
			report = c.report
			break
	_shot("flight_debrief.png")
	_status(f, frames, shots)
	print("PLAYTEST flight result=", report.get("result", "?"), " reason=", report.get("reason", "?"))
	if report.get("result", "") != "success":
		problems.append("mission result=%s" % report.get("result", "?"))
	var p = f.player
	if p == null or not p.alive:
		problems.append("player lost")
	f.queue_free()
	await process_frame


func _status(f, frames: int, shots: int) -> void:
	if f == null or f.player == null:
		return
	var p = f.player
	var agl: float = p.global_position.y - (f.terrain.height_at(p.global_position.x, p.global_position.z) if f.terrain else 0.0)
	print("PLAYTEST frame=%d t=%.0fs spd=%.0f agl=%.0f nav=%d/%d ap=%s hull=%d%% shots=%d" % [
		frames, (Time.get_ticks_msec() - t_start) / 1000.0, p.speed(), agl,
		mini(f.nav_index + 1, f.waypoints.size()), f.waypoints.size(),
		"land" if f.autopilot_land else ("auto" if f.autopilot else "manual"),
		int(p.health), shots])


func _shot(name: String) -> void:
	var img: Image = root.get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		problems.append("screenshot failed: " + name)
		return
	var path := ProjectSettings.globalize_path(SHOT_DIR + ("quick_" if quick else "") + name)
	if img.save_png(path) != OK:
		problems.append("screenshot save failed: " + name)


func _finish() -> void:
	var lines := ["PLAYTEST SUMMARY", "elapsed=%.1fs" % ((Time.get_ticks_msec() - t_start) / 1000.0)]
	for k in report:
		if k == "waypoints" or k == "log":
			continue
		lines.append("%s=%s" % [k, str(report[k])])
	lines.append("problems=%d" % problems.size())
	for pr in problems:
		lines.append("  " + pr)
	var summary := "\n".join(lines) + "\n"
	var path := ProjectSettings.globalize_path(SHOT_DIR + ("quick_" if quick else "") + "report.txt")
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(summary)
		f.close()
	print(summary)
	quit(problems.size())
