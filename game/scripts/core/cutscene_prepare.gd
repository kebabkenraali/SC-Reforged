## First-run preparation: render the player's original cut-scenes into local
## MP4/OGV files under user:// so they can be played back reliably (and later
## upscaled/enhanced) without running the original EXEs during the game.
## Nothing is written into the project or distributed; the player must have the
## original installation mounted. Safe to call every launch: it skips if done.
extends Node

const OUT := "user://cutscene_videos"
const FPS := 12.0
const SCALE := 2.0

var _pid := -1
var _started := false


func start(game_dir: String) -> void:
	if _started or game_dir == "":
		return
	_started = true
	await process_frame
	var ready_path := OUT + "/ready.json"
	if FileAccess.file_exists(ready_path):
		var f := FileAccess.open(ready_path, FileAccess.READ)
		var data = JSON.parse_string(f.get_as_text()) if f != null else null
		f.close()
		if data is Dictionary and data.get("game_dir", "") == game_dir:
			print("CUTSCENE: local videos already prepared")
			return
	var out_abs: String = ProjectSettings.globalize_path(OUT)
	DirAccess.make_dir_recursive_absolute(out_abs)
	var script: String = ProjectSettings.globalize_path("res://../tools/cutscenes/generate_all.py")
	if not FileAccess.file_exists("res://../tools/cutscenes/generate_all.py"):
		push_warning("CUTSCENE: generator missing, skipping")
		return
	var py := OS.get_environment("PYTHON") if OS.get_environment("PYTHON") != "" else "python"
	var args := PackedStringArray([script, "--dir", game_dir, "--out", out_abs,
		"--fps", str(FPS), "--scale", str(SCALE), "--ogv"])
	_pid = OS.create_process(py, args)
	if _pid <= 0:
		push_warning("CUTSCENE: could not start video generator")
	else:
		print("CUTSCENE: preparing local cut-scene videos from %s (pid %d)" % [game_dir, _pid])
