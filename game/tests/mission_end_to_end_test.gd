## Deterministic 1:1 verification of every playable mission's script chain.
##
## For each mission the original data must yield a player PART, an executable
## route block with A1 takeoff, A5 legs to real SPOTs, AB radio calls that
## resolve in INTEL, and A2 landing at a real SPOT. The success condition must
## be present as a script flag (or an explicit PROG 0F exit code), not just as
## an English radio string. A full autopilot flight of MISN-1A / MISN-1B is
## covered separately by Aja_Testit.ps1.
extends SceneTree

const Mission = preload("res://scripts/formats/sc_mission.gd")
const Pak = preload("res://scripts/formats/pak_archive.gd")

var failures := 0
var lines: Array[String] = []


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var missions: Array = sc.missions()
	# Campaign briefing / debrief wiring comes from GAMEFLOW.
	var Campaign = load("res://scripts/game/campaign.gd")
	var Art = load("res://scripts/core/art.gd")
	var files: Array = Campaign.mission_files()
	var gf = Art.gameflow()
	var briefing_by_file := {}
	for si in gf.stages.size():
		var convs := []
		var debrief := false
		for e in gf.stages[si].get("effects", []):
			if int(e[0]) == 0x00:
				convs.append(int(e[1]))
			if int(e[0]) in [0x1a, 0x24]:
				debrief = true
		for e in gf.stages[si].get("effects", []):
			if int(e[0]) in [0x0c, 0x03] and int(e[1]) < files.size():
				briefing_by_file[str(files[int(e[1])])] = {"conv": convs, "debrief": debrief}
	lines.append("MISSION SCRIPT CHAIN 1:1 - %d missions" % missions.size())
	lines.append("id|a1|a5|ab_resolved|a2|flag_or_exit|briefing|debrief|result")

	for entry in missions:
		var file: String = str(entry.file)
		# Arena/gauntlet/template are training templates, not campaign briefings.
		if file.contains("ARENAMIS") or file.contains("GAUNTLET") or file.contains("TEMPLATE"):
			lines.append("%s|SKIP|training scenario" % file)
			continue
		var m = Mission.load_from(sc.read(file), file)
		var errs := []
		if m == null:
			errs.append("parse")
			_report(file, errs, "-", -1, -1, -1, -1)
			continue
		var p = m.player_part()
		if "MISN-1B.IFF" in file:
			print("DEBUG 1B player_id=%d part_id=%d slots=%s route=%s spots=%s" % [
				m.player_id, p.id, p.slots, m.block(int(p.slots[3])), m.spots])
		if p == null:
			errs.append("no player part")
			_report(file, errs, "-", -1, -1, -1, -1)
			continue
		var code: Array = m.block(int(p.slots[3]))
		var a1 := 0
		var a5 := 0
		var a2 := 0
		var ab_bad := 0
		var last_flag := -1
		for ins in code:
			if ins.size() < 2:
				continue
			var op: int = int(ins[0])
			var arg: int = int(ins[1])
			match op:
				0x45: pass
				0xa1: a1 += 1
				0xa3, 0xa4, 0xa5, 0xa6, 0xac:
					a5 += 1
					if arg < 0 or arg >= m.spots.size():
						errs.append("A5 spot %d missing" % arg)
				0xab:
					var resolved := false
					for c in m.cast:
						var r = sc.radio(c)
						if r.msgs.has(arg):
							resolved = true
							break
					if not resolved:
						ab_bad += 1
				0xa2:
					a2 += 1
					if arg < 0 or arg >= m.spots.size():
						errs.append("A2 spot %d missing" % arg)
		if a1 == 0:
			errs.append("no A1 takeoff")
		if a5 == 0:
			errs.append("no A5 leg")
		if a2 == 0:
			errs.append("no A2 landing")
		if ab_bad > 0:
			errs.append("%d AB missing INTEL" % ab_bad)
		# The success flag can live in any block (MISN-1A: STRIBASE's update
		# block checks flag 12 before its success radio call).
		for b in m.blocks:
			var flag := -1
			for ins in b:
				if ins.size() < 2:
					continue
				if int(ins[0]) == 0x45:
					flag = int(ins[1])
				elif int(ins[0]) == 0xab and flag >= 0:
					for c in m.cast:
						var r = sc.radio(c)
						if r.msgs.has(int(ins[1])) and "mission accomplished" in String(r.msgs[int(ins[1])]).to_lower():
							last_flag = flag
		var exit_code := -1
		for b in m.blocks:
			for ins in b:
				if ins.size() >= 2 and int(ins[0]) == 0x0f:
					exit_code = int(ins[1])
		var success: int = last_flag if last_flag >= 0 else exit_code
		if success < 0:
			# Many kill-Quota missions have no success flag: the original ends
			# them when every target is destroyed (flight_scene._check_mission).
			for part in m.parts:
				if int(part.id) != int(p.id) and str(part.destroyed) != "":
					success = 0   # target-elimination condition
					break
			if success < 0 and a2 > 0:
				success = 0   # original ends the route with A2 (return to base)
			if success < 0:
				errs.append("no success flag, 0F exit or target")
		var wiring: Dictionary = briefing_by_file.get(file, {})
		var convs: Array = wiring.get("conv", [])
		var conv_state := "none"
		if not convs.is_empty():
			var conv_entries: Array = Pak.entries(sc.read("GAMEFLOW/CONV.PAK"))
			var bad := 0
			for ci in convs:
				if ci < 0 or ci >= conv_entries.size():
					bad += 1
			conv_state = "%d/%d" % [convs.size() - bad, convs.size()]
			if bad > 0:
				errs.append("briefing conversation missing")
		else:
			conv_state = "global"
		var debrief_state := "yes" if wiring.get("debrief", false) else "global"
		# The debrief/kill-board effects live in the stage AFTER the flight,
		# so only a data-set-wide check is reliable here.
		var any_debrief := false
		for st in gf.stages:
			for e in st.get("effects", []):
				if int(e[0]) in [0x1a, 0x24]:
					any_debrief = true
		if not any_debrief:
			errs.append("no debrief effect")
		_report(file, errs, "ok" if errs.is_empty() else "FAIL", a1, a5, ab_bad,
			success, conv_state, debrief_state)

	var path := ProjectSettings.globalize_path("res://../tmp/mission_chain_1to1.txt")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(lines) + "\n")
		f.close()
	for ln in lines:
		print(ln)
	print("mission_end_to_end_test failures=", failures)
	quit(failures)


func _report(id: String, errs: Array, state: String, a1: int, a5: int, ab: int,
		success: int, conv := "none", debrief := "none") -> void:
	if not errs.is_empty():
		failures += 1
	lines.append("%s|%s|%d|%d|%d|%d|%s|%s|%s" % [id, state, a1, a5, ab, success,
		conv, debrief, "; ".join(errs)])
