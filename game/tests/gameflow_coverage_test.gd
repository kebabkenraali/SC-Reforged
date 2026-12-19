## GAMEFLOW coverage + semantics regression tests (headless RE audit
## 2026-12-11, docs/HEADLESS_AUDIT_2026-12-11.md):
##  - every effect opcode in base + tactical data is handled by campaign.gd
##  - every REQU value>1 pair's flag is set by some effect 06 in that set
##  - sc_gameflow merges repeated SCEN ids instead of dropping sprites
##    (tactical stage 19 scene 11 must keep sprites 3 and 18)
##  - byte 0x15 is the MISS_REJECTED condition, not the 0x21 all-of header
##  - tactical 0x2c RESTORE_PILOT, 0x2d SHOW_KILL_MARKS_ALT, 0x2a/result7
## Run via Aja_Testit.ps1 or directly:
##   Godot --headless --path game --script res://tests/gameflow_coverage_test.gd
##   [-- --dir=C:/path/to/install]
extends SceneTree

var failures := 0

## campaign.gd run() match + _condition() + structural (1e/1f/21) + the
## tactical 2c/2d branches + documented no-ops 04/0b (fall through match).
const GF_HANDLED := [0x00, 0x01, 0x02, 0x03, 0x04, 0x06, 0x07, 0x08, 0x09, 0x0a,
	0x0b, 0x0c, 0x0d, 0x0e, 0x0f, 0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17,
	0x18, 0x19, 0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f, 0x20, 0x21, 0x22, 0x23, 0x24,
	0x25, 0x26, 0x27, 0x28, 0x29, 0x2a, 0x2b, 0x2c, 0x2d]


class FakeHost:
	var accepted := true
	var office := []

	func play_conversation(_n: int) -> Dictionary:
		return {"accepted": accepted}

	func choose_loadout(_n: int) -> bool:
		return true

	func show_office_screen(kind: String) -> void:
		office.append(kind)


func _check(label: String, ok: bool, info: String) -> void:
	if not ok:
		failures += 1
	print("%s %s %s" % ["PASS" if ok else "FAIL", label, info])


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if String(a).begins_with("--dir="):
			sc.mount(String(a).substr(6))
	if not sc.is_mounted():
		sc.auto_mount()
	_check("data mounted", sc.is_mounted(), "")
	if not sc.is_mounted():
		print("gameflow_coverage_test failures=", failures)
		quit(failures)
		return
	_audit_data(sc)
	await _behavior_tests()
	print("gameflow_coverage_test failures=", failures)
	quit(failures)


func _audit_data(sc) -> void:
	var GF = load("res://scripts/formats/sc_gameflow.gd")
	var sets := {
		"base": ["GAMEFLOW/GAMEFLOW.IFF", "GAMEFLOW/OPTIONS.IFF", "GAMEFLOW/CONVDATA.IFF"],
		"tactical": ["GAMEFLOW/GAMEFLO2.IFF", "GAMEFLOW/OPTIONS2.IFF", "GAMEFLOW/CONVDAT2.IFF"],
	}
	var handled := {}
	for op in GF_HANDLED:
		handled[int(op)] = true
	for set_name in ["base", "tactical"]:
		var f: Array = sets[set_name]
		var gf = GF.load_from(sc.read(f[0]), sc.read(f[1]), sc.read(f[2]))
		var unknown := {}
		var written := {}
		var gt1_never_set := {}
		var total_sprites := 0
		for stage in gf.stages:
			_scan(stage.effects, handled, unknown, written)
			for scene_id in stage.scenes:
				for sp in stage.scenes[scene_id]:
					total_sprites += 1
					_scan(sp.effects, handled, unknown, written)
					for r in sp.requires:
						if int(r[0]) > 1 and not written.has(int(r[1])):
							# written is filled as we scan; recheck below.
							gt1_never_set[int(r[1])] = true
		# Second pass for REQU flags (06 may appear after the sprite).
		var bad := []
		for stage in gf.stages:
			for scene_id in stage.scenes:
				for sp in stage.scenes[scene_id]:
					for r in sp.requires:
						if int(r[0]) > 1 and not written.has(int(r[1])):
							bad.append(int(r[1]))
		_check("%s: every effect opcode handled" % set_name, unknown.is_empty(), str(unknown))
		_check("%s: every REQU value>1 flag is set by some 06" % set_name, bad.is_empty(), str(bad))
		# FORM LOAD presets: measured 2026-12-11 base ids 0..16, tactical 0..5;
		# every 16/2b argument used in the data must have a preset.
		var load_args := {}
		for stage in gf.stages:
			for e in stage.effects:
				if int(e[0]) in [0x16, 0x2b]:
					load_args[int(e[1])] = true
			for scene_id in stage.scenes:
				for sp in stage.scenes[scene_id]:
					for e in sp.effects:
						if int(e[0]) in [0x16, 0x2b]:
							load_args[int(e[1])] = true
		var no_preset := []
		for a in load_args.keys():
			if not gf.loadouts.has(int(a)):
				no_preset.append(int(a))
		_check("%s: every 16/2b argument has a FORM LOAD preset" % set_name,
			no_preset.is_empty(), "presets=%d args=%s missing=%s" % [gf.loadouts.size(), str(load_args.keys()), str(no_preset)])
		print("  %s stages=%d sprites=%d" % [set_name, gf.stages.size(), total_sprites])
		if set_name == "tactical":
			# Raw file has 589 SPRT forms; 16 are repeat occurrences of the
			# same (scene, sprite id) in stage 19's repeated SCEN forms.
			# Merged unique count measured 2026-12-11: 573.
			_check("tactical: duplicate SCEN sprites merged, none dropped",
				total_sprites == 573, "sprites=%d" % total_sprites)
			var s11: Array = gf.stages[19].scenes.get(11, [])
			var ids := []
			for sp in s11:
				ids.append(int(sp.id))
			_check("tactical stage19 scene11 keeps sprites 3 and 18",
				3 in ids and 18 in ids, str(ids))


func _scan(list: Array, handled: Dictionary, unknown: Dictionary, written: Dictionary) -> void:
	for e in list:
		var op: int = int(e[0])
		if not handled.has(op):
			unknown[op] = true
		if op == 0x06:
			written[int(e[1])] = true


func _behavior_tests() -> void:
	var Campaign = load("res://scripts/game/campaign.gd")
	# 0x15 = MISS_REJECTED condition (real data pattern from base stage 9):
	# [00 conv] [15 0] [07 2] [0d 9] [06 20] [1f] [01 1]
	var pattern := [[0x00, 63], [0x15, 0], [0x07, 2], [0x0d, 9], [0x06, 20], [0x1f, 0], [0x01, 1]]
	var c = Campaign.new()
	var host = FakeHost.new()
	c.host = host
	c.flags = {2: true}
	host.accepted = true
	await c.run(pattern)
	_check("0x15 yes-branch: flag 2 kept, flag 20 not set, screen 1",
		bool(c.flags.get(2, false)) and not c.flags.has(20) and c.screen == 1,
		"flags=%s screen=%d" % [str(c.flags), c.screen])
	c.flags = {2: true}
	host.accepted = false
	await c.run(pattern)
	_check("0x15 no-branch: flag 2 cleared, flag 20 set",
		not bool(c.flags.get(2, true)) and bool(c.flags.get(20, false)),
		str(c.flags))
	# 0x21 all-of header still works: both conditions must hold.
	var grp := [[0x21, 2], [0x09, 5], [0x0a, 6], [0x06, 7], [0x1f, 0]]
	c.flags = {5: false, 6: true}
	await c.run(grp)
	_check("0x21 group: both hold -> flag 7 set", bool(c.flags.get(7, false)), str(c.flags))
	c.flags = {5: false, 6: false}
	await c.run(grp)
	_check("0x21 group: one fails -> flag 7 not set", not bool(c.flags.get(7, false)), str(c.flags))
	# 0x2c RESTORE_PILOT.
	c._reset_pilots()
	c.pilots[6][2] = 0
	await c.run([[0x2c, 6]])
	_check("0x2c restores pilot 6 to roster", int(c.pilots[6][2]) == 1, str(c.pilots[6]))
	# 0x2d SHOW_KILL_MARKS_ALT gated on player_scored like 0x1a.
	c.host = host
	host.office.clear()
	c.player_scored = true
	await c.run([[0x2d, 0]])
	_check("0x2d shows kill-marks scene when player scored", host.office.has("marks"), str(host.office))
	host.office.clear()
	c.player_scored = false
	await c.run([[0x2d, 0]])
	_check("0x2d silent when player did not score", host.office.is_empty(), str(host.office))
	# Tactical result7: 20-condition sets it (success + flag 88), 2a tests it.
	var t = Campaign.new()
	t.tactical = true
	t.results = {8: 1}
	t.flags = {88: true}
	var ok20: bool = await t._condition(0x20, 8)
	_check("tactical 0x20 success sets result7 with flag 88", ok20 and t.result7, "")
	_check("tactical 0x2a tests result7 true", bool(await t._condition(0x2a, 0)), "")
	t.flags = {88: false}
	await t._condition(0x20, 8)
	# The original only ever SETS the byte in the 20-handler (TOPTTST1
	# 0xbd23); it persists until the next flight report is applied.
	_check("tactical result7 persists until next report", t.result7, "")
	t.apply_report({"ok": true, "regs": {}})
	_check("tactical 0x2a false after report resets result7",
		not bool(await t._condition(0x2a, 0)), "")
	var b = Campaign.new()
	b.tactical = false
	b.results = {8: 1}
	b.flags = {88: true}
	await b._condition(0x20, 8)
	# Base 0x2a tests the loaded-savegame byte (OPTTEST 0xbd22): false on a
	# fresh campaign, true once a savegame has been loaded.
	_check("base 0x2a false before any load", not bool(await b._condition(0x2a, 0)), "")
	b.loaded_flag = true
	_check("base 0x2a true after load (loaded byte set)", bool(await b._condition(0x2a, 0)), "")
	b.loaded_flag = false
	# Effect 16 argument selects the FORM LOAD preset.
	var lc = Campaign.new()
	lc.host = host
	lc.mission = 0
	await lc._condition(0x16, 4)
	_check("0x16 sets weapon_loadout_id from its argument", lc.weapon_loadout_id == 4, str(lc.weapon_loadout_id))
	# preset_loadout: base preset 4 = SWINDERJ:2, MK20:12, MK82:12, clamped
	# to stock pairs (MK82 stock 5 -> 4).
	lc.weapons = [44, 0, 0, 0, 4, 5, 0, 0, 0]
	var preset = lc.preset_loadout()
	_check("preset_loadout clamps to stock pairs",
		preset is Dictionary and int(preset.get("SWINDERJ", 0)) == 2
		and int(preset.get("MK20", 0)) == 4 and int(preset.get("MK82", 0)) == 4,
		str(preset))
	lc.weapon_loadout_id = 255
	_check("preset_loadout null when no preset selected", lc.preset_loadout() == null, "")
	lc.weapon_loadout_id = 99
	_check("preset_loadout null for unknown preset id", lc.preset_loadout() == null, "")
	# Effect 26 stores the tune-modifier byte (OPTTEST handler 0xbcdc).
	var tc = Campaign.new()
	tc.host = host
	await tc.run([[0x26, 3]])
	_check("0x26 stores tune_modifier", tc.tune_modifier == 3, str(tc.tune_modifier))
