## Selim's contract path through the real base-screen UI: the fixer's offer
## conversation (202) plays with the real conversation player, its answer
## drives the campaign's accept/reject branch, and the accepted mission
## persists in the saved campaign state.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Campaign = load("res://scripts/game/campaign.gd")
	var BaseScreen = load("res://scripts/ui/base_screen.gd")
	Campaign.save_path = "user://selims_contract_test.json"
	var campaign = Campaign.new()
	var base = BaseScreen.new()
	base.campaign = campaign
	root.add_child(base)
	await process_frame

	# 1) The fixer's offer plays through the real conversation UI. (The
	# campaign intro is not replayed here: this test starts at Selim's.)
	# Conversations auto-advance headless (conversation_player._is_auto) or
	# with --auto/--demo; windowed manual runs need one of those flags too.
	var auto: bool = DisplayServer.get_name() == "headless" \
		or OS.get_cmdline_user_args().has("--auto") \
		or OS.get_cmdline_user_args().has("--demo")
	var accepted_by_player := true
	if auto:
		var result: Dictionary = await base.play_conversation(202)
		_check("fixer offer conversation 202 completes", result.has("accepted"))
		accepted_by_player = bool(result.get("accepted", false))
	else:
		print("SKIP fixer offer conversation (needs -- --auto)")

	# 2) The answer drives the campaign's accept branch (14 -> 0c).
	campaign.answer = accepted_by_player
	campaign.mission = -1
	await campaign.run([[0x14, 0], [0x0c, 0]])
	var accepted: int = campaign.mission
	_check("accept selects the offered mission", accepted >= 0, str(accepted))
	campaign.save()
	var reloaded = Campaign.new()
	_check("accepted mission persists in the save",
		reloaded.load_saved() and reloaded.mission == accepted, "mission %d" % reloaded.mission)

	# 3) Reject: the same branch with a "No" answer leaves no mission.
	campaign.answer = false
	campaign.mission = -1
	await campaign.run([[0x14, 0], [0x0c, 0]])
	_check("reject leaves the mission unselected", campaign.mission == -1)
	campaign.save()
	var reloaded2 = Campaign.new()
	_check("reject persists in the save", reloaded2.load_saved() and reloaded2.mission == -1)

	base.queue_free()
	print("selims_contract_test failures=", failures)
	quit(failures)


func _check(name: String, ok: bool, detail := "") -> void:
	print("%s %s%s" % ["PASS" if ok else "FAIL", name, ": " + detail if detail != "" else ""])
	if not ok:
		failures += 1
