## Content-parity checks for the 1:1 port: SCNE slots, add-on voices and
## conversations, exit code 0F and both mechanic-talk branches.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Mission = load("res://scripts/formats/sc_mission.gd")

	# Every scene has all three PROG slots; @5 must not be run as a global block.
	var scenes_with_slots := 0
	var five_used := 0
	for name in ["MISSIONS/MISN-1A.IFF", "MISSIONS/MISN-10D.IFF", "MISSIONS/MISN-11C.IFF"]:
		if not sc.has(name):
			continue
		var m = Mission.load_from(sc.read(name))
		if m == null:
			continue
		for s in m.scenes:
			scenes_with_slots += 1
			if s.has("on_enter") and s.has("on_update") and s.has("on_leave"):
				five_used += 1
	_check("SCNE @3/@5/@7 parsed for all scenes", scenes_with_slots > 0 \
		and five_used == scenes_with_slots, "%d/%d" % [five_used, scenes_with_slots])

	# Tactical Operations voice archive must be mounted (658 add-on-only VOCs).
	_check("TOVOCLST.TRE voice mounted", sc.has("F:1AI020.VOC") and sc.has("F:1AI201.VOC"))
	_check("add-on conversation archive mounted", sc.has("GAMEFLOW/CONV2.PAK"))

	# Both mechanic branches are selectable from the campaign source.
	var src := FileAccess.get_file_as_string("res://scripts/game/campaign.gd")
	_check("mechanic praise/scold branches 252/253 via +0xF8",
		src.contains("0xfd if mechanic_field == 2 else 0xfc"))
	var vm_src := FileAccess.get_file_as_string("res://scripts/game/mission_vm.gd")
	var fs_src := FileAccess.get_file_as_string("res://scripts/game/flight_scene.gd")
	_check("PROG 0F implemented as exit code",
		fs_src.contains("_exit_code = arg") and vm_src.contains("0x0f:"))

	# misn2op result fields: WPNS / DIED / SCOR.
	_check("flight report carries WPNS and identified DIED pilots",
		fs_src.contains('"weapons": wpns') and fs_src.contains('"wingmen_lost": fallen_pilots')
		and fs_src.contains('"campaign_pilot_index"')
		and fs_src.contains('"score": score_delta'))
	var camp_src := FileAccess.get_file_as_string("res://scripts/game/campaign.gd")
	_check("campaign applies WPNS/DIED/SCOR",
		camp_src.contains("r.weapons.get(WEAPONS[i]") and camp_src.contains("score += int(r.get")
		and camp_src.contains("wingmen_lost"))
	_check("GAMEFLOW 11 restores the save", camp_src.contains("if load_saved():"))
	_check("GAMEFLOW 26 drives music", camp_src.contains("0x26:") and camp_src.contains("play_music(arg)"))
	# Success must come from the script flag / register / 0F, with text only
	# as a fallback for conversations without a recognisable success flag.
	_check("success from script flag when available",
		fs_src.contains("if _success_flag >= 0 and vm_var(_success_flag) == 1")
		and fs_src.contains("_success_flag = _find_success_flag"))
	_check("PROG 94/99 destroy part", vm_src.contains("host.vm_destroy(arg)") and fs_src.contains("func vm_destroy"))
	_check("A9/BF fly to SPOT and B1/B2 formation",
		vm_src.contains("SPOT_ACTIONS") and vm_src.contains("FORMATION_ACTIONS")
		and fs_src.contains("0xa8:") and fs_src.contains("0xaa:")
		and fs_src.contains("0xb1:") and fs_src.contains("0xb2:"))
	_check("B3-B5 prepare and C0/D0/BE engine calls",
		vm_src.contains("host.vm_prepare_action") and fs_src.contains("func vm_prepare_action")
		and fs_src.contains("op == 0xc0") and fs_src.contains("op == 0xbe"))
	_check("misn2op +0xF8 in report and campaign",
		fs_src.contains('"mechanic_field": mechanic_field')
		and src.contains("mechanic_field = int(r.get"))

	# Conversation parser: 16-bit jumps, select-wing and NOP opcodes.
	var conv_src := FileAccess.get_file_as_string("res://scripts/formats/sc_conversation.gd")
	_check("conversation 16-bit jumps and 0E-12 ops",
		conv_src.contains("r.decode_u16(pos + 1)") and conv_src.contains("0x0f, 0x10, 0x11, 0x12"))

	print("content_parity_test failures=", failures)
	quit(failures)


func _check(label: String, ok: bool, info: String = "") -> void:
	if not ok:
		failures += 1
	print("%s %s %s" % ["PASS" if ok else "FAIL", label, info])
