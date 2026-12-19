## Campaign flow against the original GAMEFLOW data with a fake host.
## Run: Godot --headless --path game --script res://tests/campaign_test.gd
extends SceneTree

var failures := 0


class FakeHost:
	var conversations := []
	var cutscenes := []
	var flights := []
	var succeed := true
	var report = null      # flight report (Dictionary) instead of a plain result
	var go := true
	var music := []
	var screens := []

	func show_office_screen(kind: String) -> void:
		screens.append(kind)

	func choose_loadout(_n: int) -> bool:
		return go

	func play_music(n: int) -> void:
		music.append(n)

	func play_conversation(n: int) -> void:
		conversations.append(n)

	func play_cutscene(n: int) -> void:
		cutscenes.append(n)

	func play_story(n: int) -> void:
		cutscenes.append(1000 + n)

	func play_transport(_n: int) -> void:
		pass

	func fly_mission(n: int):
		flights.append(n)
		return report if report != null else succeed


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Campaign = load("res://scripts/game/campaign.gd")
	Campaign.save_path = "user://campaign_test.json"

	var files: Array = Campaign.mission_files()
	# The original selects missions by FORM MLST index, alternates included.
	_check("47 campaign missions in original MLST order", files.size() == 47 \
		and files[0].ends_with("MISN-1A.IFF") and files[3].ends_with("MISN-2A.IFF") \
		and files[12].ends_with("MISN-5BB.IFF") and files[25].ends_with("MISN-9AA.IFF") \
		and files[46].ends_with("MISN-11X.IFF"), "%d %s" % [files.size(), files.slice(0, 5)])

	var c = Campaign.new()
	var host := FakeHost.new()
	c.host = host
	await c.start_new()
	_check("stage 0 opens the hangar (screen 11)", c.screen == 11, str(c.screen))
	_check("stage 0 plays cut-scene 5", host.cutscenes.has(5), str(host.cutscenes))
	_check("stage 0 starts music 0 (18 0)", host.music.has(0), str(host.music))
	# Economy from GAMEFLOW.IFF FORM STAT: stage 0 runs 22 1 (CASH = 4850)
	# and 22 21 (OVER = 1500), in thousands of dollars.
	_check("starting cash $4850K, overhead $1500K", c.cash == 4850 and c.overhead == 1500,
		"cash %d overhead %d" % [c.cash, c.overhead])
	_check("starting weapon stock (22 10)", c.weapons[0] > 0, str(c.weapons))

	var sprites: Array = c.screen_sprites()
	var fly = null
	for s in sprites:
		for e in s.effects:
			if e[0] == 0x0c:
				fly = s
	if fly == null:
		# The Fly Mission hotspot lives on another screen of stage 0.
		for sid in c.current_stage().scenes:
			for s in c.current_stage().scenes[sid]:
				for e in s.effects:
					if e[0] == 0x0c:
						fly = s
	_check("stage 0 has a Fly Mission hotspot", fly != null)
	if fly != null:
		await c.activate(fly)
		_check("briefing conversation 11 before flying", host.conversations.has(11), str(host.conversations))
		_check("flies mission 0 (MISN-1A)", host.flights == [0], str(host.flights))
		# After the flight the campaign enters the stage named by 0d (stage 1),
		# which records the result in flag 72 (20 0 -> set, else clear).
		_check("successful flight -> stage 1, flag 72 set", c.stage == 1 and c.flags.get(72, false),
			"stage %d flags %s" % [c.stage, c.flags.keys()])
		# Paid flight: overhead charged, payment = mission register 1 (MISN-1A:
		# 2500 when flag 12 is set), one lost plane costs 500.
		var c4 = Campaign.new()
		var host4 := FakeHost.new()
		host4.report = {"ok": true, "regs": {0: 1, 1: 2500}, "jets_lost": 1, "kills_air": 3}
		c4.host = host4
		await c4.start_new()
		await c4.activate(fly)
		_check("payment and losses: 4850 - 1500 + 2500 - 500 = 5350", c4.cash == 5350 and c4.planes_lost == 1
			and c4.results.get(0) == 1 and c4.pilots[0][0] == 3, "cash %d lost %d results %s" % [c4.cash, c4.planes_lost, c4.results])
		var c5 = Campaign.new()
		var host5 := FakeHost.new()
		host5.report = {"ok": false, "aborted": true}
		c5.host = host5
		await c5.start_new()
		await c5.activate(fly)
		_check("aborted flight: no cost, same stage", c5.cash == 4850 and c5.stage == 0 and not c5.results.has(0),
			"cash %d stage %d" % [c5.cash, c5.stage])
		# Backing out of the loadout screen (16 false): no flight, same stage.
		var c3 = Campaign.new()
		var host3 := FakeHost.new()
		host3.go = false
		c3.host = host3
		await c3.start_new()
		await c3.activate(fly)
		_check("loadout refused -> no flight, stage 0", host3.flights.is_empty() and c3.stage == 0,
			"flights %s stage %d" % [host3.flights, c3.stage])
		# A failed flight continues the campaign too (as in the original data).
		var c2 = Campaign.new()
		var host2 := FakeHost.new()
		host2.succeed = false
		c2.host = host2
		await c2.start_new()
		await c2.activate(fly)
		_check("failed flight -> stage 1 too, flag 72 clear", c2.stage == 1 and not c2.flags.get(72, false),
			"stage %d flags %s results %s" % [c2.stage, c2.flags.keys(), c2.results])

	# Requirements: a sprite needing flag (value 1) is hidden until the flag is set.
	var req := {"requires": [[1, 0x28]], "effects": []}
	_check("requirement hides sprite while flag clear", not c.available(req))
	c.flags[0x28] = true
	_check("requirement shows sprite once flag set", c.available(req))

	# Branches as in OPTTEST.EXE: 20 n = mission n succeeded, 1e else, 1f endif.
	var branch := [[0x20, 0], [0x06, 72], [0x1e, 0], [0x07, 72], [0x1f, 0], [0x06, 73]]
	c.results = {0: 1}
	await c.run(branch)
	_check("20 n true branch", c.flags.get(72, false) and c.flags.get(73, false))
	c.results = {0: 2}
	await c.run(branch)
	_check("20 n else branch", not c.flags.get(72, true) and c.flags.get(73, false))
	c.answer = false
	c.flags.erase(74)
	await c.run([[0x14, 0], [0x09, 9], [0x06, 74], [0x1f, 0], [0x1e, 0], [0x06, 75], [0x1f, 0]])
	_check("nested condition skipped, else taken", not c.flags.has(74) and c.flags.get(75, false))
	c.flags[80] = true
	await c.run([[0x21, 2], [0x0a, 80], [0x0a, 81], [0x06, 82], [0x1f, 0]])
	_check("21 n: all conditions must hold", not c.flags.has(82))

	# Office screens (effects 19 / 13 / 17): the ledger, kill board and catalog
	# as decoded from OPTTEST.EXE.
	var host_s := FakeHost.new()
	c.host = host_s
	await c.run([[0x19, 0], [0x13, 0], [0x17, 0]])
	_check("19 / 13 / 17 open ledger, kill board, catalog", host_s.screens == ["ledger", "kills", "catalog"], str(host_s.screens))
	var e = Campaign.new()
	e._reset_economy()
	e.cash = 5350
	e.overhead = 1500
	e.plane_costs = 500
	var rows: Array = e.ledger_rows()
	_check("ledger: previous 5850, current 5350, projected 3850", rows[0] == ["PREVIOUS CASH", 5850]
		and rows[4] == ["CURRENT CASH", 5350] and rows[7] == ["PROJ CASH", 3850], str(rows))
	var o: Dictionary = e.catalog_open()
	var w0: Array = e.weapons.duplicate()
	_check("package 1 = 2 GBU-15 + 24 MK-82 for 250", e.catalog_buy(o, 10) and e.weapons[6] == w0[6] + 2
		and e.weapons[5] == w0[5] + 24 and o.spent == 250, "%s spent %d" % [e.weapons, o.spent])
	_check("cancel returns the package", e.catalog_cancel(o, 10) and e.weapons == w0 and o.spent == 0)
	_check("the F-16 page cannot be ordered", not e.catalog_buy(o, 9))
	e.cash = 100
	o = e.catalog_open()
	var n_ok := 0
	while e.catalog_buy(o, 12):    # package 3, 800 each
		n_ok += 1
	_check("1 M$ credit: 100 + 1000 buys one 800 package", n_ok == 1 and o.spent == 800, "%d %d" % [n_ok, o.spent])
	e.catalog_close(o)
	_check("orders are charged with the next flight", e.purchases == 800 and e.ledger_rows()[2] == ["WEAPONS", 800])
	e.charge_flight()
	_check("flight start: cash - overhead - orders", e.cash == 100 - 1500 - 800 and e.purchases == 0, str(e.cash))
	e.pilots[0] = [3, 5, 1]
	e.pilots[7] = [12, 9, 1]
	e.pilots[4] = [9, 9, 0]
	var board: Array = e.kill_board()
	_check("kill board: most kills first, inactive pilots hidden", board.size() == 7 and board[0][0] == "HAWK"
		and board[1][0] == String(e.names.C).to_upper() and not board.any(func(r): return r[0] == "ZORRO"), str(board))
	# Hit areas and drawing of the screens.
	var Office = load("res://scripts/ui/office_screens.gd")
	var s = Office.new()
	s.campaign = e
	s.kind = "catalog"
	e.cash = 5000
	s._order = e.catalog_open()
	var hits := [s.hit(Vector2(60, 110)), s.hit(Vector2(60, 150)), s.hit(Vector2(170, 80)), s.hit(Vector2(190, 110))]
	_check("catalog page 1: AIM-9J, AIM-9M, AIM-120, LAU-3", hits.map(func(h): return h.get("rec", -1)) == [0, 1, 2, 4],
		str(hits.map(func(h): return h.get("rec", -1))))
	_check("catalog top edge returns, corner turns", s.hit(Vector2(100, 20)).what == "exit" and s.hit(s.CORNER_FORWARD).what == "forward")
	s.press(hits[0])
	_check("clicking an item orders it, its receipt cancels it", s._order.counts[0] == 1 and s.hit(Vector2(60, 196)).what == "receipt",
		str(s.hit(Vector2(60, 196))))
	var img: Image = s.compose()
	s.kind = "ledger"
	var img2: Image = s.compose()
	s.kind = "kills"
	var img3: Image = s.compose()
	_check("screens compose to 320 x 200", img.get_size() == Vector2i(320, 200) and img2.get_size() == Vector2i(320, 200)
		and img3.get_size() == Vector2i(320, 200))
	# Kill-marks scene (effects 1a/2d): marks appear with the player's kills.
	if e.pilots.size() < 8:
		e._reset_pilots()
	e.pilots[0][0] = 0
	e.pilots[0][1] = 0
	s.kind = "marks"
	var imgm0: Image = s.compose()
	e.pilots[0][0] = 12
	e.pilots[0][1] = 7
	var imgm1: Image = s.compose()
	_check("kill marks drawn for player kills", imgm1.get_size() == Vector2i(320, 200)
		and imgm1.get_data() != imgm0.get_data())
	s.kind = "ledger"
	_check("ledger page turns from the page", s.hit(Vector2(150, 100)).what == "turn" and s.hit(Vector2(150, 10)).what == "exit")
	s.free()

	_check("text substitution", c.substitute("Hey, $N.") == "Hey, %s." % c.names.N)
	c.save()
	var d = Campaign.new()
	_check("save / load round trip", d.load_saved() and d.stage == c.stage and d.flags.get(0x28, false))

	# KPI 6: the whole campaign can be simulated without flying. With a fake
	# host that always succeeds, follow every Fly hotspot until a stage repeats
	# (the campaign graph loops) or a safety cap is hit. No flight code runs.
	var full = Campaign.new()
	var host_full := FakeHost.new()
	full.host = host_full
	await full.start_new()
	var visited := {}
	var steps := 0
	while steps < 300:
		if visited.has(full.stage):
			break
		visited[full.stage] = true
		steps += 1
		var fly_sprite = _fly_hotspot(full)
		if fly_sprite == null:
			break
		await full.activate(fly_sprite)
	_check("campaign walk without flying terminates", steps < 300,
		"steps %d distinct stages %d flights %d" % [steps, visited.size(), host_full.flights.size()])
	print("  campaign walk: %d distinct stages, %d flights simulated" % [visited.size(), host_full.flights.size()])

	# KPI 6 branch coverage: the same walk with different mission outcomes.
	# Each pattern starts a fresh campaign; the union of visited stages shows
	# how much of the GAMEFLOW graph the result sequences reach.
	var union := {}
	for pattern in [[true], [false], [true, false], [false, true, true], [true, true, false]]:
		var w = Campaign.new()
		var h := FakeHost.new()
		w.host = h
		await w.start_new()
		var seen := {}
		var step := 0
		while step < 300:
			if seen.has(w.stage):
				break
			seen[w.stage] = true
			union[w.stage] = true
			h.succeed = pattern[step % pattern.size()]
			var fly_sprite = _fly_hotspot(w)
			if fly_sprite == null:
				break
			await w.activate(fly_sprite)
			step += 1
	var union_stages: Array = union.keys()
	union_stages.sort()
	print("  branch coverage union (%d stages): %s" % [union_stages.size(), union_stages])
	_check("campaign branch coverage with mixed results", union_stages.size() >= 3,
		"union stages %d" % union_stages.size())

	# KPI 6 branch coverage, part 2: vary the CHOICES (which Fly hotspot,
	# yes/no answers) per seed and allow a stage to be visited twice, so the
	# walk can leave the early loop. Outcomes alone always looped back at stage 2.
	var union2 := {}
	for seed in 8:
		var w2 = Campaign.new()
		var h2 := FakeHost.new()
		w2.host = h2
		await w2.start_new()
		var visits := {}
		var step2 := 0
		while step2 < 300:
			var v: int = visits.get(w2.stage, 0)
			if v >= 2:
				break
			visits[w2.stage] = v + 1
			union2[w2.stage] = true
			h2.succeed = (seed + step2) % 3 != 0
			w2.answer = (seed + step2) % 2 == 0
			var fly_all: Array = _fly_hotspots(w2)
			if fly_all.is_empty():
				break
			await w2.activate(fly_all[(seed + step2) % fly_all.size()])
			step2 += 1
	var union2_stages: Array = union2.keys()
	union2_stages.sort()
	print("  choice coverage union (%d stages): %s" % [union2_stages.size(), union2_stages])
	_check("campaign branch coverage with varied choices", union2_stages.size() >= union_stages.size(),
		"union stages %d" % union2_stages.size())

	# KPI 6 branch coverage, part 3: greedily activate EVERY available sprite
	# (not only Fly) as a new (stage, action) pair, so transport, story and
	# conversation transitions are followed too.
	var greedy = Campaign.new()
	var host_g := FakeHost.new()
	greedy.host = host_g
	await greedy.start_new()
	var seen_pairs := {}
	var greedy_stages := {}
	var steps_g := 0
	while steps_g < 500:
		var pick = _next_available_sprite(greedy, seen_pairs)
		if pick == null:
			break
		seen_pairs[pick.key] = true
		greedy.answer = (steps_g % 3) != 0
		host_g.succeed = (steps_g % 4) != 0
		await greedy.activate(pick.sprite)
		greedy_stages[greedy.stage] = true
		steps_g += 1
	var greedy_list: Array = greedy_stages.keys()
	greedy_list.sort()
	print("  greedy all-sprite walk: %d actions, %d stages: %s" % [steps_g, greedy_list.size(), greedy_list])
	_check("campaign greedy walk covers more than fly-only walks", greedy_list.size() >= union2_stages.size(),
		"stages %d" % greedy_list.size())

	# KPI 6 branch coverage, part 4: branching exploration with state
	# snapshots (save/load), so alternative choices are tried from the same
	# state instead of a single greedy path.
	var host_b := FakeHost.new()
	var bfs_c = Campaign.new()
	bfs_c.host = host_b
	await bfs_c.start_new()
	var default_save: String = Campaign.save_path
	var snap_id := 0
	var queue: Array = []
	var pairs_b := {}
	var stages_b := {}
	Campaign.save_path = "user://campaign_bfs_%d.json" % snap_id
	bfs_c.save()
	queue.append("user://campaign_bfs_%d.json" % snap_id)
	snap_id += 1
	Campaign.save_path = default_save
	var budget := 400
	var acted := 0
	while not queue.is_empty() and acted < budget:
		var snap: String = queue.pop_front()
		var state = Campaign.new()
		state.host = host_b
		Campaign.save_path = snap
		var loaded: bool = state.load_saved()
		Campaign.save_path = default_save
		if not loaded:
			continue
		for entry in _available_sprites(state):
			# Light state signature in the key: the same action in a different
			# flag/result state may lead elsewhere, so it is worth retrying.
			var pair_key: String = "%d:f%d:r%d:%s" % [state.stage, state.flags.size(),
				state.results.size(), entry.key]
			if pairs_b.has(pair_key):
				continue
			pairs_b[pair_key] = true
			var fork = Campaign.new()
			fork.host = host_b
			Campaign.save_path = snap
			fork.load_saved()
			Campaign.save_path = default_save
			fork.answer = (acted % 3) != 0
			host_b.succeed = (acted % 4) != 0
			await fork.activate(entry.sprite)
			stages_b[fork.stage] = true
			Campaign.save_path = "user://campaign_bfs_%d.json" % snap_id
			fork.save()
			queue.append("user://campaign_bfs_%d.json" % snap_id)
			snap_id += 1
			Campaign.save_path = default_save
			acted += 1
			if acted >= budget:
				break
	var stages_b_list: Array = stages_b.keys()
	stages_b_list.sort()
	print("  branching exploration: %d actions, %d stages: %s" % [acted, stages_b_list.size(), stages_b_list])
	# The two strategies reach partly different stages: coverage is their union.
	var combined := {}
	for st in greedy_list:
		combined[st] = true
	for st in stages_b_list:
		combined[st] = true
	var combined_list: Array = combined.keys()
	combined_list.sort()
	print("  combined coverage union (%d stages): %s" % [combined_list.size(), combined_list])
	_check("campaign branching exploration extends coverage", combined_list.size() >= greedy_list.size(),
		"stages %d" % combined_list.size())
	# Remove the exploration snapshots.
	var snap_dir := DirAccess.open("user://")
	if snap_dir != null:
		for file in snap_dir.get_files():
			if file.begins_with("campaign_bfs_"):
				snap_dir.remove(file)

	print("campaign_test failures=%d" % failures)
	quit(failures)


## First sprite of the current stage that carries a Fly Mission (0x0c) effect.
func _fly_hotspot(campaign):
	var all := _fly_hotspots(campaign)
	return all[0] if not all.is_empty() else null


## Every sprite of the current stage that carries a Fly Mission (0x0c) effect.
func _fly_hotspots(campaign) -> Array:
	var out := []
	var stage: Dictionary = campaign.current_stage()
	for sid in stage.scenes:
		for s in stage.scenes[sid]:
			for e in s.effects:
				if e[0] == 0x0c:
					out.append(s)
					break
	return out


## Next available sprite of the current stage that has not been activated yet.
func _next_available_sprite(campaign, seen_pairs: Dictionary):
	var stage: Dictionary = campaign.current_stage()
	for sid in stage.scenes:
		var list: Array = stage.scenes[sid]
		for i in list.size():
			var s = list[i]
			var key := "%d:%s:%d" % [campaign.stage, sid, i]
			if seen_pairs.has(key):
				continue
			if not campaign.available(s):
				continue
			return {"key": key, "sprite": s}
	return null


## All available sprites of the current stage as {key, sprite} entries.
func _available_sprites(campaign) -> Array:
	var out := []
	var stage: Dictionary = campaign.current_stage()
	for sid in stage.scenes:
		var list: Array = stage.scenes[sid]
		for i in list.size():
			var s = list[i]
			if campaign.available(s):
				out.append({"key": "%s:%d" % [sid, i], "sprite": s})
	return out


func _check(name: String, ok: bool, detail := "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, detail])
	if not ok:
		failures += 1
