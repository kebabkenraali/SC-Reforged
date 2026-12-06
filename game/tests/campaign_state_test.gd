## Plan items 3, 4, 5, 8: real campaign state (not FakeHost), weapon economy,
## debrief report fields, and save/load round trip.
extends SceneTree


var failures := 0


class TestMission:
	var parts: Array = []
	var lead: Dictionary = {}

	func player_part() -> Dictionary:
		return lead


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Campaign = load("res://scripts/game/campaign.gd")
	var BaseScreen = load("res://scripts/ui/base_screen.gd")
	Campaign.save_path = "res://tmp/campaign_state_test.json"
	var c = Campaign.new()
	var base = BaseScreen.new()
	base.campaign = c
	root.add_child(base)
	await process_frame

	# 3. real campaign state: the base-game list is GAMEFLOW.IFF's full MLST
	# (47 entries, alternates included). TOBIGTRE.TRE adds another set only
	# when the tactical data set is active.
	_check("47 base MLST entries, add-on excluded", c.mission_files().size() == 47, str(c.mission_files().size()))
	_check("first mission is MISN-1A", String(c.mission_files()[0]).ends_with("MISN-1A.IFF"), str(c.mission_files()[0]))

	# 4. economy: buying adds stock, flying consumes it
	c.cash = 20000
	var o: Dictionary = c.catalog_open()
	var before_weapons: int = int(c.weapons[0])
	_check("catalog buy succeeds", c.catalog_buy(o, 0), str(o))
	_check("catalog buy adds stock", int(c.weapons[0]) > before_weapons, "%d -> %d" % [before_weapons, c.weapons[0]])
	c.weapons[0] = 10
	base._loadout_screen = Control.new()
	base.add_child(base._loadout_screen)
	base._on_loadout_fly_requested({c.WEAPONS[0]: 4})
	_check("loadout selection waits to debit campaign stock", int(c.weapons[0]) == 10, str(c.weapons[0]))
	var aborted: int = c.apply_report({"aborted": true, "weapons": {c.WEAPONS[0]: 0}})
	_check("aborted report preserves campaign stock", aborted == 0 and int(c.weapons[0]) == 10,
		"result=%d stock=%d" % [aborted, c.weapons[0]])
	var committed: int = c.apply_report({"ok": true, "regs": {0: 1}, "weapons": {c.WEAPONS[0]: 3}})
	_check("completed report commits remaining stores", committed == 1 and int(c.weapons[0]) == 3,
		"result=%d stock=%d" % [committed, c.weapons[0]])
	c._reset_pilots()
	c.apply_report({"ok": false, "wingmen_lost": [4]})
	_check("report marks only the identified fallen pilot", c.pilots[4][2] == 2
		and c.pilots[1][2] == 1 and c.pilots[2][2] == 1 and c.pilots[3][2] == 1,
		str(c.pilots))
	c._reset_pilots()

	# 5. debrief report fields from a real flight scene
	var FlightScene = load("res://scripts/game/flight_scene.gd")
	var f = FlightScene.new()
	f.mission_file = "MISSIONS/MISN-1A.IFF"
	f.campaign = c
	root.add_child(f)
	await process_frame
	await physics_frame
	var original_mission = f.mission
	var test_mission = TestMission.new()
	test_mission.lead = {"id": 0, "side": 1}
	test_mission.parts = [
		{"id": 0, "side": 1, "model": "F-16DES"},
		{"id": 2, "side": 1, "model": "F-16DES"},
		{"id": 1, "side": 1, "model": "F-16DES"},
	]
	f.mission = test_mission
	_check("mission PART ids map to stable roster positions", f._campaign_pilot_index_for_part(1) == 2,
		str(f._campaign_pilot_index_for_part(1)))
	f.mission = original_mission
	var Aircraft = load("res://scripts/game/aircraft.gd")
	var surviving_wingman = Aircraft.new()
	surviving_wingman.alive = true
	surviving_wingman.set_meta("campaign_pilot_index", 1)
	var fallen_wingman = Aircraft.new()
	fallen_wingman.alive = false
	fallen_wingman.set_meta("campaign_pilot_index", 4)
	f.allies.append(surviving_wingman)
	f.allies.append(fallen_wingman)
	var r: Dictionary = f.campaign_report(true)
	for key in ["ok", "aborted", "regs", "jets_lost", "kills_air", "kills_ground"]:
		_check("debrief has " + key, r.has(key), str(r.keys()))
	_check("debrief lists only the actually fallen pilot", r.get("wingmen_lost", null) == [4],
		str(r.get("wingmen_lost", null)))
	f.allies.erase(surviving_wingman)
	f.allies.erase(fallen_wingman)
	surviving_wingman.free()
	fallen_wingman.free()
	f.queue_free()

	# 8. save / load round trip with changed state
	c.cash = 12345
	c.score = 678
	c.weapons[0] = 42
	c.wingman = "SAVED"
	c.fresh_campaign = false
	c.save()
	var c2 = Campaign.new()
	_check("save file exists", Campaign.has_save(), "")
	_check("load succeeds", c2.load_saved(), "")
	_check("cash survives", c2.cash == 12345, str(c2.cash))
	_check("score survives", c2.score == 678, str(c2.score))
	_check("weapons survive", int(c2.weapons[0]) == 42, str(c2.weapons[0]))
	_check("existing-campaign state survives", not c2.fresh_campaign, str(c2.fresh_campaign))

	base.queue_free()
	print("campaign_state_test failures=", failures)
	quit(failures)


func _check(label: String, ok: bool, info: String) -> void:
	if not ok:
		failures += 1
	print("%s %s %s" % ["PASS" if ok else "FAIL", label, info])
