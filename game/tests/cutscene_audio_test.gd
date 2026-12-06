## Cutscene audio: recorded story timelines carry a "music" op; establishing
## shots and the fallback player must start the midgame score as well, so no
## cutscene is silent after the opening intro.
extends SceneTree


func _initialize() -> void:
	await process_frame
	var failures := 0
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Music = root.get_node("Music")
	var VM = load("res://scripts/ui/cutscene_vm.gd")
	# Every recorded story cut-scene has its own music op.
	var cutscene_dir := DirAccess.open("res://data/cutscenes")
	var story_ids: Array[int] = []
	if cutscene_dir == null:
		print("FAIL cannot enumerate recorded cut-scene timelines")
		failures += 1
	else:
		for filename in cutscene_dir.get_files():
			var basename := filename.get_basename()
			if basename.begins_with("mid") and basename.substr(3).is_valid_int():
				story_ids.append(int(basename.substr(3)))
	story_ids.sort()
	if story_ids.is_empty():
		print("FAIL no recorded story timelines found")
		failures += 1
	for n in story_ids:
		var f := FileAccess.open("res://data/cutscenes/mid%d.json" % n, FileAccess.READ)
		if f == null:
			print("FAIL cannot open mid", n)
			failures += 1
			continue
		var data = JSON.parse_string(f.get_as_text())
		f.close()
		if not (data is Dictionary):
			print("FAIL mid", n, " is not valid JSON object")
			failures += 1
			continue
		var has_music := false
		for op in data.get("ops", []):
			if op is Array and op.size() > 1 and op[1] == "music":
				has_music = true
				break
		if not has_music:
			print("FAIL mid", n, " has no music op")
			failures += 1

	# Establishing shot has no recorded music op, but VM.play() must start the
	# score anyway.
	Music.stop()
	var v = VM.new()
	v.file = "est0"
	root.add_child(v)
	v.play()
	for i in range(4):
		await process_frame
	if Music.current.is_empty():
		print("FAIL est0 cutscene left music silent")
		failures += 1
	elif not Music.current.begins_with("MIDGAMES/AMUSIC.PAK"):
		print("FAIL est0 started wrong music: ", Music.current)
		failures += 1
	v.free()
	Music.stop()

	print("cutscene_audio_test failures=", failures)
	quit(failures)
