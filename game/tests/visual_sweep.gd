## Visible sweep: opens every base screen and plays every original conversation
## in a real window, saving screenshots of all dialogue states with people/options.
## Run (NOT --headless) with --demo so lines auto-advance:
##   Godot --path game --script res://tests/visual_sweep.gd -- --demo --dir=...
## Add --tactical to sweep GAMEFLO2.IFF / OPTIONS2.IFF / CONV2.PAK instead.
## Add --choice=N to take option N at every yes/no and wingman choice, so the
## alternative dialogue branches are covered too (0 = the original default).
extends SceneTree

var OUT := "user://visual_sweep"

var failures := 0
var screens_seen := 0
var conversations_seen := 0
var conversations_skipped := 0
var blank_screens := 0
var blank_conversations := 0
var visual_states_captured := 0
var blank_visual_states := 0
var choice_index := 0   # --choice=N: option taken at every choice (0 = default)


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Art = load("res://scripts/core/art.gd")
	var Campaign = load("res://scripts/game/campaign.gd")
	var BaseScreen = load("res://scripts/ui/base_screen.gd")
	var ConversationPlayer = load("res://scripts/ui/conversation_player.gd")
	var Pak = load("res://scripts/formats/pak_archive.gd")
	var args := OS.get_cmdline_user_args()
	var tactical: bool = args.has("--tactical")
	var explicit_out := false
	var conversation_limit := -1
	var conversation_skip := 0
	for arg in args:
		if arg.begins_with("--out="):
			OUT = arg.substr(6)
			explicit_out = true
		elif arg.begins_with("--limit-conversations="):
			conversation_limit = int(arg.substr(22))
		elif arg.begins_with("--skip-conversations="):
			conversation_skip = int(arg.substr(21))
		elif arg.begins_with("--choice="):
			# Option index taken at every yes/no and wingman choice: 0 is the
			# default path, 1+ covers the alternative branches.
			choice_index = int(arg.substr(9))
	if tactical:
		if explicit_out:
			OUT = OUT.path_join("tactical")
		else:
			OUT = "user://tactical_visual_sweep"
		Art.set_active("tactical")
	DirAccess.make_dir_recursive_absolute(_output_dir())
	DirAccess.make_dir_recursive_absolute(_output_dir().path_join("rooms"))
	DirAccess.make_dir_recursive_absolute(_output_dir().path_join("dialogue"))
	var gf = Art.gameflow()

	Campaign.save_path = "user://visual_sweep_campaign.json"
	var camp = Campaign.new()
	camp.tactical = tactical
	var base = BaseScreen.new()
	base.campaign = camp
	root.add_child(base)
	await process_frame

	# --- every room / screen / campaign-stage sprite set ----------------------
	var seen_screens := {}
	for stage_index in gf.stages.size():
		var stage_data: Dictionary = gf.stages[stage_index]
		var ids: Array = stage_data.scenes.keys()
		ids.sort()
		for id in ids:
			camp.flags.clear()
			await _capture_room(base, camp, stage_index, int(id),
				"rooms/stage_%02d_screen_%02d" % [stage_index, int(id)])
			seen_screens[int(id)] = true
			var stage_sprites: Array = stage_data.scenes[id]
			for sprite_index in stage_sprites.size():
				var sprite: Dictionary = stage_sprites[sprite_index]
				if sprite.requires.is_empty():
					continue
				camp.flags.clear()
				for requirement in sprite.requires:
					camp.flags[int(requirement[1])] = int(requirement[0]) != 0
				await _capture_room(base, camp, stage_index, int(id),
					"rooms/stage_%02d_screen_%02d_sprite_%03d" % [stage_index, int(id), sprite_index])
	var unused_ids: Array = gf.screens.keys()
	unused_ids.sort()
	for id in unused_ids:
		if seen_screens.has(int(id)):
			continue
		camp.flags.clear()
		await _capture_room(base, camp, 0, int(id), "rooms/screen_%02d" % int(id))
	print("VISUAL screens=%d blank=%d" % [screens_seen, blank_screens])

	# --- every conversation --------------------------------------------------
	var conv_path: String = "GAMEFLOW/CONV2.PAK" if tactical else "GAMEFLOW/CONV.PAK"
	var conv_buf: PackedByteArray = sc.read(conv_path)
	var entries: Array = Pak.entries(conv_buf)
	var flags: Array = Pak.flags(conv_buf)
	for n in entries.size():
		if flags[n] == 0xFF:
			continue
		if conversations_skipped < conversation_skip:
			conversations_skipped += 1
			continue
		if conversation_limit >= 0 and conversations_seen >= conversation_limit:
			break
		var p = ConversationPlayer.new()
		p.campaign = camp
		p.conv_index = n
		p.auto_choice = choice_index
		p.visual_step_presented.connect(_capture_visual_step)
		root.add_child(p)
		await p.play()
		conversations_seen += 1
		if conversations_seen % 20 == 0:
			print("VISUAL progress conversations=%d" % conversations_seen)
		await process_frame
		var suffix: String = "" if choice_index == 0 else "_c%d" % choice_index
		if not _shot("dialogue/final_conv_%03d%s" % [n, suffix]):
			blank_conversations += 1
		p.queue_free()
	print("VISUAL conversations=%d skipped=%d final_capture_failures=%d state_images=%d state_capture_failures=%d" %
		[conversations_seen, conversations_skipped, blank_conversations, visual_states_captured, blank_visual_states])

	base.queue_free()
	failures = blank_screens + blank_conversations + blank_visual_states
	print("visual_sweep failures=%d" % failures)
	quit(failures)


func _capture_visual_step(conversation_index: int, step_index: int, opcode: int) -> void:
	if opcode not in [0x01, 0x02, 0x03, 0x04, 0x0a, 0x0b, 0x0e, 0x0f, 0x11]:
		return
	# Capture synchronously: a signal handler with awaits does not block the
	# emitter, so the player would advance (free choice buttons, next line)
	# during this wait and the shot would show the wrong state under this
	# step's name. The player now waits two frames before emitting, so the
	# laid-out state is already on screen when this handler runs.
	visual_states_captured += 1
	var name := "dialogue/conv_%03d_step_%04d_op_%02x" % [conversation_index, step_index, opcode]
	if not _shot(name):
		blank_visual_states += 1


func _capture_room(base, camp, stage_index: int, screen_id: int, name: String) -> void:
	camp.stage = stage_index
	camp.screen = screen_id
	base._build_screen(screen_id)
	await process_frame
	await process_frame
	screens_seen += 1
	if not _shot(name):
		blank_screens += 1


func _output_dir() -> String:
	return ProjectSettings.globalize_path(OUT) if OUT.begins_with("user://") or OUT.begins_with("res://") else OUT


func _shot(name: String) -> bool:
	var img: Image = root.get_texture().get_image()
	if img == null or img.is_empty():
		return false
	if img.get_width() > 640:
		img.resize(640, 360, Image.INTERPOLATE_LANCZOS)
	var path := _output_dir().path_join(name + ".jpg")
	return img.save_jpg(path, 0.84) == OK
