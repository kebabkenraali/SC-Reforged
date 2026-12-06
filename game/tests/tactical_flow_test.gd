## Tactical Operations campaign control: gameflow stages, mission order,
## art-set switching, add-on midgame fallback and save/load of the mode flag.
extends SceneTree


var failures := 0


class RecordingHost:
	var loadout_missions: Array[int] = []
	var flights: Array[int] = []
	var events: Array[String] = []

	func choose_loadout(mission: int) -> bool:
		loadout_missions.append(mission)
		events.append("loadout")
		return true

	func fly_mission(mission: int):
		flights.append(mission)
		events.append("flight")
		return null


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Campaign = load("res://scripts/game/campaign.gd")
	var Art = load("res://scripts/core/art.gd")
	var Midgame = load("res://scripts/formats/sc_midgame.gd")
	var Shape = load("res://scripts/formats/sc_shape.gd")
	var Pak = load("res://scripts/formats/pak_archive.gd")
	Campaign.save_path = "user://tactical_flow_test.json"
	var c = Campaign.new()

	# --- base campaign is the default -----------------------------------------
	Art.set_active("base")
	_check("base default", Art.active_set == "base", Art.active_set)
	_check("base MLST parsed", c.gameflow().mission_list.size() == 47, str(c.gameflow().mission_list.size()))
	_check("base first MLST entry", c.gameflow().mission_list[0] == "MISN-1A", str(c.gameflow().mission_list[0]))
	var base_files: Array = c.mission_files()
	_check("base mission order", base_files.size() == 47 and String(base_files[0]).ends_with("MISN-1A.IFF")
		and String(base_files[1]).ends_with("MISN-1B.IFF")
		and String(base_files[12]).ends_with("MISN-5BB.IFF"), "%d %s" % [base_files.size(), str(base_files.slice(0, 2))])

	# Base MID1 filters small/partial pictures before rendering. The remaining
	# shots must still use the palette belonging to each source-picture index.
	var mid1_art: PackedByteArray = sc.read("MIDGAMES/MID1.PAK")
	var mid1_entries: Array = Pak.entries(mid1_art)
	var mid1_flags: PackedByteArray = Pak.flags(mid1_art)
	var mid1_local_palettes := []
	var accepted_palette_indices := []
	var source_picture_index := 0
	for k in mid1_entries.size():
		var entry: PackedByteArray = mid1_entries[k]
		if entry.size() < 8:
			continue
		if Midgame._is_palette(entry):
			mid1_local_palettes.append(entry)
			continue
		var flag: int = mid1_flags[k] if k < mid1_flags.size() else -1
		var raw: PackedByteArray = Shape.unpack(entry, flag)
		if Midgame._is_palette(raw):
			mid1_local_palettes.append(raw)
			continue
		var frames: Array = Shape.frames(raw)
		if frames.is_empty():
			continue
		var decoded := []
		for frame in frames:
			var image: Dictionary = Shape.decode(frame)
			if not image.is_empty():
				decoded.append(image)
		if decoded.is_empty():
			continue
		var palette_index := source_picture_index
		source_picture_index += 1
		if decoded[0].w >= 300 and Midgame._coverage(decoded) >= 0.15:
			accepted_palette_indices.append(palette_index)
	var base_midgame = Midgame.load_number(1)
	_check("MID1 still count preserves accepted source pictures",
		base_midgame.shots.size() == accepted_palette_indices.size(),
		"shots=%d accepted=%d" % [base_midgame.shots.size(), accepted_palette_indices.size()])
	var skipped_source_picture := false
	for i in mini(base_midgame.shots.size(), accepted_palette_indices.size()):
		var palette_index: int = accepted_palette_indices[i]
		skipped_source_picture = skipped_source_picture or palette_index != i
		var mapped_palette_index := mini(palette_index, mid1_local_palettes.size() - 1)
		var expected_palette: PackedColorArray = Shape.apply_palette(sc.palette(),
			mid1_local_palettes[mapped_palette_index])
		_check("MID1 shot %d keeps source palette %d" % [i, palette_index],
			base_midgame.shots[i].palette == expected_palette,
			"source index=%d palette index=%d" % [palette_index, mapped_palette_index])
	_check("filtered MID1 pictures do not compact palette indexes", skipped_source_picture,
		str(accepted_palette_indices))

	# --- tactical campaign -----------------------------------------------------
	c.tactical = true
	Art.set_active("tactical")
	_check("tactical active", Art.active_set == "tactical", Art.active_set)
	_check("tactical gameflow is GAMEFLO2", c.gameflow().stages.size() == 28, str(c.gameflow().stages.size()))
	_check("tactical MLST parsed", c.gameflow().mission_list.size() == 37, str(c.gameflow().mission_list.size()))
	_check("tactical MLST first/last", c.gameflow().mission_list[0] == "MISN-A1" \
		and c.gameflow().mission_list[36] == "MISN-H1", "%s / %s" % [c.gameflow().mission_list[0], c.gameflow().mission_list[36]])
	_check("tactical screens from OPTIONS2", c.gameflow().screens.size() == 15, str(c.gameflow().screens.size()))
	var tac_files: Array = c.mission_files()
	_check("tactical mission order", tac_files.size() == 37 and String(tac_files[0]).ends_with("MISN-A1.IFF")
		and String(tac_files[1]).ends_with("MISN-A2.IFF")
		and String(tac_files[36]).ends_with("MISN-H1.IFF"), "%d %s" % [tac_files.size(), str(tac_files.slice(0, 2))])
	_check("tactical empty slots keep their index", tac_files[2] == "" and tac_files[20] == "" and tac_files[34] == "", "")
	_check("tactical list has no base missions", not tac_files.any(func(f): return String(f).match("*MISN-1A.IFF")), "")
	_check("tactical art archive", String(Art.archives().opt[0]).ends_with("OPTSHPS2.PAK"), str(Art.archives()))
	_check("tactical conv archive", String(Art.archives().conv[0]).ends_with("CONVSHP2.PAK"), str(Art.archives()))
	_check("tactical add-on cutscene exists", Midgame.exists(5) and Midgame.exists(2) and Midgame.exists(3), "")

	# Add-on midgame fallback: real art, voice and captions from the install.
	var m = Midgame.load_number(5)
	_check("add-on midgame art loaded", m.shots.size() > 0, "shots=%d" % m.shots.size())
	_check("add-on midgame voice loaded", m.voices.size() > 0, "voices=%d" % m.voices.size())
	_check("add-on midgame text loaded", m.texts.size() > 0 or m.titles.size() > 0,
		"texts=%d titles=%d" % [m.texts.size(), m.titles.size()])
	# The old smoothness heuristic always picked a near-black palette for the
	# add-on shots. The archive ships one palette per staged shot in order;
	# shot 0 must use the warm sunset palette that follows its shape in the PAK.
	var pal: PackedColorArray = m.shots[0].palette
	var sum := 0.0
	for col in pal:
		sum += col.r + col.g + col.b
	var bright := sum / maxf(1.0, float(pal.size()) * 3.0)
	_check("add-on midgame shot 0 uses the archive palette, not a dark pick",
		bright > 0.25, "avg=%.3f" % bright)

	# --- stage control is driven by the active gameflow ------------------------
	c.stage = 0
	var st: Dictionary = c.current_stage()
	_check("stage 0 is add-on opening", st.effects.any(func(e): return e[0] == 0x02 and e[1] == 5), str(st.effects))
	# The flight hotspot uses TO's own opcodes: 0C = mission select, 2B =
	# WEAPON_LOADOUT_ALT (TOGameflow::opWeaponLoadoutAlt).
	var fly_effects: Array = []
	for gs in st.scenes.get(20, []):
		if gs.id == 129:
			fly_effects = gs.effects
	_check("TO Fly Mission uses mission-select + loadout-alt",
		fly_effects.any(func(e): return e[0] == 0x0c)
		and fly_effects.any(func(e): return e[0] == 0x2b), str(fly_effects))
	var selected_mission := -1
	var alternate_loadout := -1
	for effect in fly_effects:
		if int(effect[0]) == 0x0c:
			selected_mission = int(effect[1])
		elif int(effect[0]) == 0x2b:
			alternate_loadout = int(effect[1])
	var host := RecordingHost.new()
	c.host = host
	await c.run([[0x0c, selected_mission], [0x2b, alternate_loadout]])
	_check("TO alternate loadout screen receives selected mission",
		host.loadout_missions == [selected_mission], str(host.loadout_missions))
	_check("TO alternate loadout then launches that mission",
		host.events == ["loadout", "flight"] and host.flights == [selected_mission],
		"events=%s flights=%s" % [str(host.events), str(host.flights)])
	c.next_stage = 1
	_check("stage_index resolves add-on ids", c.gameflow().stage_index(st.id) == 0, str(st.id))

	# --- save / load the mode --------------------------------------------------
	c.screen = 11
	c.save()
	var c2 = Campaign.new()
	_check("tactical save loads", c2.load_saved(), "")
	_check("tactical flag survives", c2.tactical and Art.active_set == "tactical", "%s %s" % [c2.tactical, Art.active_set])
	_check("loaded gameflow is add-on", c2.gameflow().stages.size() == 28, str(c2.gameflow().stages.size()))
	_check("loaded mission list is add-on", String(c2.mission_files()[0]).ends_with("MISN-A1.IFF"), str(c2.mission_files()[0]))

	# --- switching back restores the base data set -----------------------------
	Art.set_active("base")
	_check("base restored", Art.active_set == "base" and c.gameflow().stages.size() > 28, str(c.gameflow().stages.size()))
	_check("base art restored", String(Art.archives().opt[0]).ends_with("OPTSHPS.PAK"), str(Art.archives()))

	# The initial menu must preserve the --tactical startup selection, but a
	# campaign return must clear it before an ordinary New Campaign is chosen.
	var Main = load("res://scripts/main.gd")
	var main = Main.new()
	main._tactical_start = true
	main.show_menu()
	_check("initial menu preserves tactical startup flag", main._tactical_start, "")
	main._base = Node.new()
	main.add_child(main._base)
	main.show_menu()
	_check("campaign return clears tactical startup flag", not main._tactical_start, "")
	main.free()

	print("tactical_flow_test failures=", failures)
	quit(failures)


func _check(label: String, ok: bool, info: String) -> void:
	if not ok:
		failures += 1
	print("%s %s %s" % ["PASS" if ok else "FAIL", label, info])

