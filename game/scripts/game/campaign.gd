## Campaign state and the interpreter for GAMEFLOW effects.
##
## Effects (pairs op/arg, decoded from GAMEFLOW.IFF and the sprite labels):
##   00 n conversation n        01 n go to base screen n     06 n / 07 n set / clear flag
##   02 n story cut-scene MIDn  08 n establishing shot n (OPTIONS.IFF ESTB)
##   0c n select mission n      16 n fly the selected mission
##   0d n next stage = n        0f    go to the next stage
##   conditions 09 n / 0a n flag n clear / set, 14 / 15 last answer yes / no, 16 fly,
##   20 n mission n succeeded; 21 n: next n conditions all hold; 1e else, 1f endif
##   10 save  11 load  12 n transport (map animation n)  13 kill board  17 catalog  19 ledger
## Sprite requirements (REQU) are pairs (value, flag). The port reads them
## as bool(flag) == bool(value); whether the original compares byte equality
## or >= is OPEN (values 2/3/9 occur; see docs/HEADLESS_AUDIT_2026-12-11.md).
## The `host` (the base screen) plays conversations, cut-scenes and flights.
extends RefCounted

const Demo = preload("res://scripts/core/demo.gd")

const Art = preload("res://scripts/core/art.gd")
static var save_path := "user://demo_campaign.json" if Demo.enabled() else "user://campaign.json"   # tests use their own file

signal screen_changed(screen_id: int)
signal message(text: String)

var tactical := false           # true = Tactical Operations (GAMEFLO2.IFF)
var stage := 0                  # index into gameflow.stages
var screen := -1                # current base screen id
var flags := {}                 # flag id -> bool
var next_stage := -1
var _pending_fly := false
var mission := -1               # mission number selected by 0c
var weapon_loadout_id := 255    # FORM LOAD preset selected by effect 16/2b (255 = none)
var wingman := ""
var results := {}               # mission number -> 1 succeeded / 2 failed (read by 20 n)
var answer := true              # last yes / no answer in a conversation (read by 14 / 15)

# --- squadron economy (decoded from OPTTEST.EXE, see docs/GAMEFLOW_VM.md) ----
# Money in thousands of dollars, as in the original.
const WEAPONS := ["SWINDERJ", "SWINDERM", "AGM-65D", "DURANDAL", "MK20", "MK82", "GBU-15G", "POD", "AMRAAM"]
const PLANE_COST := 500         # replacement of one lost F-16 (k$)
const MAX_PLANES_LOST := 16     # more lost planes than this ends the game (effect 1d)
var cash := 0                   # +0x27b
var overhead := 0               # +0x27f, charged on every flight
var purchases := 0              # +0x283, catalog orders, charged on the next flight
var plane_costs := 0            # +0x287, replacement cost of the last flight's losses
var planes_lost := 0            # +0x3d4, whole campaign
var planes_lost_last := 0       # +0xea, last flight (effect 24)
var mechanic_field := 0         # +0xf8, 2 = mechanic scolds the player
var score := 0                  # +0x3dc
var weapons := [0, 0, 0, 0, 0, 0, 0, 0, 0]   # stock of WEAPONS (+0x261)
var pilots := []                # 8 x [air kills, ground kills, status]; 0 = the player
var stat := [0, 0, 0, 0]        # mission registers 2..5 of the last flight (conditions 25, 27-29)
var player_scored := false      # +0xed: the player got kills (effect 1a)
var result7 := false            # STAT word 7: tactical IF_RESULT_7 (effect 2a),
                                # set by the 20-condition (see _condition)
var loaded_flag := false        # OPTTEST campaign byte +0x3d6: set when a
                                # savegame is loaded; base effect 2a tests it
var tune_modifier := 0          # byte +0x3db: music set selected by effect 26
var game_over := 0              # 0xfe too many planes lost, 0xff out of money
var fresh_campaign := true      # only a new campaign may use the starter loadout fallback
var names := {"N": "Jack", "S": "Reed", "C": "Blade"}
var host                        # base screen: play_conversation / play_cutscene / fly_mission
var busy := false
## Loadout chosen on the weapon-loading screen for the upcoming flight
## (set by base_screen.fly_mission, consumed by flight_scene).
var _pending_loadout = null


func gameflow():
	return Art.gameflow()


## Campaign mission files in the order the original game numbers them.
## FORM MLST is the authoritative table: GAMEFLOW's effect `0c n` / `03 n`
## indexes it DIRECTLY, including the alternate missions (5BB, 9AA, 6X, ...)
## and the empty slots of the add-on list. Removing or skipping any entry
## shifts every later mission number, so the list is returned verbatim.
static func mission_files() -> Array:
	var out := []
	var mlst: Array = Art.gameflow().mission_list
	for name in mlst:
		# Keep missing files as empty placeholders: an index must stay bound to
		# its MLST name even when the mission is not shipped in this install.
		var f: String = "MISSIONS/" + String(name) + ".IFF"
		out.append(f if SCData.has(f) else "")
	if not out.is_empty():
		return out
	# Fallback for installs whose GAMEFLOW.IFF has no MLST: discover mission
	# files by tag. Base tags start with a digit, tactical ones with a letter.
	var want_tactical: bool = Art.active_set == "tactical"
	for f in SCData.list("MISSIONS/MISN-", ".IFF"):
		var tag: String = f.get_file().get_basename().substr(5)
		if tag.is_empty():
			continue
		var letter: bool = tag[0] < "0" or tag[0] > "9"
		if letter != want_tactical:
			continue
		out.append(f)
	out.sort_custom(func(a, b): return _key(a) < _key(b))
	return out


static func _key(f: String) -> String:
	var tag: String = f.get_file().get_basename().substr(5)
	var digits := ""
	for ch in tag:
		if ch >= "0" and ch <= "9":
			digits += ch
	return "%03d%s" % [int(digits), tag.substr(digits.length())]


func current_stage() -> Dictionary:
	var st: Array = gameflow().stages
	return st[clampi(stage, 0, st.size() - 1)]


func flag(n: int) -> bool:
	return flags.get(n, false)


## True when a sprite's requirements hold.
func available(sprite: Dictionary) -> bool:
	for r in sprite.requires:
		if flag(r[1]) != (r[0] != 0):
			return false
	return true


## Sprites of the current screen as defined by the current stage.
func screen_sprites() -> Array:
	return current_stage().scenes.get(screen, [])


func substitute(text: String) -> String:
	return text.replace("$N", names.N).replace("$S", names.S).replace("$C", names.C) \
		.replace("$W", wingman if wingman != "" else "your wingman")


# --- stages ----------------------------------------------------------------

func start_new(is_tactical := false) -> void:
	print("CAMPAIGN: start_new() tactical=", is_tactical)
	tactical = is_tactical
	Art.set_active("tactical" if is_tactical else "base")
	stage = 0
	flags.clear()
	screen = -1
	results.clear()
	fresh_campaign = true
	_reset_economy()
	if not is_tactical:
		print("CAMPAIGN: playing MID1")
		await host.play_story(1)      # MID1: the base campaign's opening cut-scene
		print("CAMPAIGN: MID1 done, entering stage 0")
	else:
		# Tactical Operations does not open with the base game's MID1: stage 0
		# runs its own effect 02 (story cut-scene) and 08 (establishing shot).
		print("CAMPAIGN: tactical stage 0 (no base MID1)")
	await enter_stage(0)


func _reset_economy() -> void:
	cash = 0
	overhead = 0
	purchases = 0
	plane_costs = 0
	planes_lost = 0
	planes_lost_last = 0
	score = 0
	weapons = [0, 0, 0, 0, 0, 0, 0, 0, 0]
	_reset_pilots()
	stat = [0, 0, 0, 0]
	player_scored = false
	result7 = false
	loaded_flag = false
	tune_modifier = 0
	weapon_loadout_id = 255
	game_over = 0


func _reset_pilots() -> void:
	pilots = []
	for i in 8:
		pilots.append([0, 0, 1])


## Effect 22 n: ledger transaction n of GAMEFLOW.IFF (FORM STAT / CHNG):
## CASH / OVER change the money, WEAP the weapon stock, PILT the pilots.
func apply_change(n: int) -> void:
	var c = gameflow().changes.get(n)
	if c == null:
		return
	if pilots.size() < 8:
		_reset_pilots()
	if c.has("cash"):
		cash = _apply(cash, c.cash[0], c.cash[1])
	if c.has("over"):
		overhead = _apply(overhead, c.over[0], c.over[1])
	for w in c.weap:
		if w[1] < weapons.size():
			weapons[w[1]] = maxi(0, _apply(weapons[w[1]], w[0], w[2]))
	for p in c.pilt:
		if p[1] < pilots.size() and p[2] < 3:
			pilots[p[1]][p[2]] = _apply(pilots[p[1]][p[2]], p[0], p[3])


static func _apply(v: int, op: int, amount: int) -> int:
	match op:
		0:
			return v + amount
		1:
			return v - amount
		2:
			return amount
	return v


## The FORM LOAD preset selected by effect 16/2b, clamped to the weapon
## stock and rounded down to pairs (the original's applyDefaultLoadout).
## Returns null when no preset is selected or the id has no preset; the
## loadout screen additionally clamps to free hardpoint slots.
func preset_loadout():
	if weapon_loadout_id == 255:
		return null
	var preset = gameflow().loadouts.get(weapon_loadout_id)
	if preset == null:
		return null
	var out := {}
	for pair in preset:
		var wi: int = int(pair[0])
		var cnt: int = int(pair[1])
		if wi < 0 or wi >= WEAPONS.size():
			continue
		cnt = mini(cnt, int(weapons[wi]) if wi < weapons.size() else 0)
		cnt -= cnt % 2
		if cnt > 0:
			out[WEAPONS[wi]] = int(out.get(WEAPONS[wi], 0)) + cnt
	return out


## Charged when a flight starts (the original's hand-over to STRIKE.EXE).
func charge_flight() -> void:
	cash -= overhead + purchases
	purchases = 0


## misn2op: the flight's results. Returns 1 succeeded / 2 failed, or 0 when
## the flight was aborted (the original's exit code 5: nothing changes).
func apply_report(r) -> int:
	if not r is Dictionary:
		r = {"ok": bool(r), "regs": {0: 1 if r else 0}}
	if r.get("aborted", false):
		return 0
	fresh_campaign = false
	var regs: Dictionary = r.get("regs", {})
	planes_lost_last = int(r.get("jets_lost", 0))
	# misn2op +0xF8: 2 selects the scolding conversation, 1 the praise one.
	mechanic_field = int(r.get("mechanic_field", 0))
	planes_lost += planes_lost_last
	plane_costs = planes_lost_last * PLANE_COST
	stat = [int(regs.get(2, 0)), int(regs.get(3, 0)), int(regs.get(4, 0)), int(regs.get(5, 0))]
	result7 = false
	cash += int(regs.get(1, 0)) & 0xffff
	if pilots.size() < 8:
		_reset_pilots()
	var ka: int = int(r.get("kills_air", 0))
	var kg: int = int(r.get("kills_ground", 0))
	pilots[0][0] += ka
	pilots[0][1] += kg
	player_scored = ka > 0 or kg > 0
	# misn2op WPNS: the remaining stores replace the campaign stock 1:1.
	if r.has("weapons") and r.weapons is Dictionary:
		for i in WEAPONS.size():
			if weapons.size() <= i:
				weapons.append(0)
			weapons[i] = int(r.weapons.get(WEAPONS[i], weapons[i]))
	# DIED contains pilot-ledger indices, not a count: mark only those pilots.
	var died = r.get("wingmen_lost", [])
	if died is Array:
		var recorded := {}
		for pilot_index in died:
			if typeof(pilot_index) != TYPE_INT or pilot_index <= 0 or pilot_index >= pilots.size() \
					or recorded.has(pilot_index):
				continue
			pilots[pilot_index][2] = 2
			recorded[pilot_index] = true
	score += int(r.get("score", 0))
	# Success is the mission script's register 0 (MISN-1A: flag 12,
	# "Mission accomplished"); without registers the flight's own verdict.
	var ok: bool = int(regs.get(0, 0)) != 0 if regs.has(0) else bool(r.get("ok", false))
	cash -= plane_costs
	return 1 if ok else 2


func ledger_text() -> String:
	return "Ledger: cash $%dK, overhead $%dK per mission, plane losses $%dK, orders $%dK." % [
		cash, overhead, plane_costs, purchases]


# --- office screens: ledger, kill board, catalog (rules from OPTTEST.EXE) -----------

## Kill board callsigns of pilots 1..7 (pilot 0 is the player).
const CALLSIGNS := ["", "PRIMETIME", "PHOENIX", "BASELINE", "ZORRO", "TEX", "VIXEN", "HAWK"]
## Ledger page 2: names of the WEAPONS stock entries, in stock order.
const WEAPON_NAMES := ["AIM-9J", "AIM-9M", "AGM-65D", "DURANDAL", "MK-20", "MK-82", "GBU-15", "LAU-3", "AIM-120"]
## Catalog records: name, price (k$), stock added per order {stock index: n}.
## Record 9 is the F-16 page, which cannot be ordered.
const CATALOG := [
	["AIM-9J", 30, {0: 1}], ["AIM-9M", 60, {1: 1}], ["AIM-120", 200, {8: 1}],
	["AGM-65D", 100, {2: 1}], ["LAU-3", 10, {7: 1}], ["MK-20", 20, {4: 1}],
	["MK-82", 10, {5: 1}], ["DURANDAL", 30, {3: 1}], ["GBU-15", 100, {6: 1}],
	["F-16", 0, {}],
	["PACKAGE 1", 250, {6: 2, 5: 24}], ["PACKAGE 2", 450, {0: 6, 1: 6}],
	["PACKAGE 3", 800, {2: 10}], ["PACKAGE 4", 300, {0: 12}]]
const CREDIT := 1000            # catalog orders may overdraw the account by 1 M$
const MAX_ORDER := 99           # receipts show two digits


## Ledger page 1 rows [label, value]; an empty label is a blank row.
func ledger_rows() -> Array:
	return [["PREVIOUS CASH", cash + plane_costs], ["F-16 REPLACEMENT", plane_costs],
		["WEAPONS", purchases], ["", 0], ["CURRENT CASH", cash - purchases], ["", 0],
		["PROJ OVERHEAD", overhead], ["PROJ CASH", cash - overhead - purchases]]


## Kill board rows [callsign, air kills, ground kills] of the active pilots,
## most kills first (the original bubble-sorts on air + ground).
func kill_board() -> Array:
	if pilots.size() < 8:
		_reset_pilots()
	var rows := []
	for i in 8:
		if pilots[i][2] == 0:
			continue
		var n: String = String(names.get("C", "PLAYER")) if i == 0 else CALLSIGNS[i]
		rows.append([n.to_upper(), pilots[i][0], pilots[i][1]])
	for a in rows.size():
		for b in rows.size() - 1 - a:
			if rows[b][1] + rows[b][2] < rows[b + 1][1] + rows[b + 1][2]:
				var t = rows[b]
				rows[b] = rows[b + 1]
				rows[b + 1] = t
	return rows


## One visit to the catalog: money available (cash less the orders not yet
## charged), the amount spent on this visit and the count of each record.
func catalog_open() -> Dictionary:
	var counts := []
	counts.resize(CATALOG.size())
	counts.fill(0)
	return {"avail": cash - purchases, "spent": 0, "counts": counts}


## Orders one more of record `rec`; the weapons go into the stock at once.
func catalog_buy(o: Dictionary, rec: int) -> bool:
	if rec < 0 or rec >= CATALOG.size() or CATALOG[rec][2].is_empty() or o.counts[rec] >= MAX_ORDER:
		return false
	var price: int = CATALOG[rec][1]
	if o.avail - o.spent + CREDIT < price:
		return false
	o.counts[rec] += 1
	o.spent += price
	for k in CATALOG[rec][2]:
		weapons[k] += CATALOG[rec][2][k]
	return true


func catalog_cancel(o: Dictionary, rec: int) -> bool:
	if rec < 0 or rec >= CATALOG.size() or o.counts[rec] <= 0:
		return false
	o.counts[rec] -= 1
	o.spent -= CATALOG[rec][1]
	for k in CATALOG[rec][2]:
		weapons[k] -= CATALOG[rec][2][k]
	return true


## Leaving the catalog: the orders are charged with the next flight.
func catalog_close(o: Dictionary) -> void:
	purchases += o.spent
	o.spent = 0


func _office_screen(kind: String, fallback: String) -> void:
	if host != null and host.has_method("show_office_screen"):
		await host.show_office_screen(kind)
	elif fallback != "":
		message.emit(fallback)


func enter_stage(index: int) -> void:
	stage = index
	next_stage = -1
	save()
	var st = current_stage()
	print("CAMPAIGN: enter_stage %d, effects count: %d" % [index, st.effects.size()])
	for i in st.effects:
		print("CAMPAIGN:   effect %s" % str(i))
	await run(st.effects)


## Condition effects: when one fails, the following effects are skipped up to
## the matching 1e (else) or 1f (endif). Decoded from the original interpreter
## (OPTTEST.EXE 0xb916, see docs/GAMEFLOW_VM.md): the condition ops are
## 09 0a 14 15 16 1c 20 23 25 (and 27-2a, unused). 16 is the weapon-loading
## screen: true when the player clicks the cockpit to fly.
const CONDITIONS := [0x09, 0x0a, 0x14, 0x15, 0x16, 0x1c, 0x20, 0x23, 0x25, 0x27, 0x28, 0x29, 0x2a]


## Runs an effect list; awaits conversations, cut-scenes and flights.
func run(effects: Array) -> void:
	busy = true
	var skip := false        # inside a branch whose condition failed
	var depth := 0           # conditions nested inside the skipped branch
	var all_of := 0          # 21 n: the next n effects are conditions that must all hold
	# Pending "fly" command (the original's +0xe8 = 1, set by 16 / 03 / 0e):
	# the flight starts only after the whole effect list has run, so effects
	# after 16 (stage 2's "06 40") happen before the flight, whatever its result.
	_pending_fly = false
	var i := 0
	while i < effects.size():
		var op: int = effects[i][0]
		var arg: int = effects[i][1]
		i += 1
		var chained := all_of > 0
		if chained:
			all_of -= 1
		if op == 0x1e:                # else
			if depth == 0:
				skip = not skip
			continue
		if op == 0x1f:                # endif
			if depth == 0:
				skip = false
			else:
				depth -= 1
			continue
		# OR_GROUP (decimal 33 = byte 0x21): the next n effects are conditions
		# that must all hold. Byte 0x15 is decimal 21 = MISS_REJECTED, an
		# ordinary condition ("last answer was no") - it must NOT be treated
		# as the group header. Data proof: 0x15 occurs 6 times in the base
		# game, always right after a conversation with arg 0 and a matching
		# 1f; 0x21 never occurs. (HEADLESS_AUDIT 2026-12-11.)
		if op == 0x21:
			all_of = arg
			continue
		if skip and not chained:
			if op in CONDITIONS:
				depth += 1
			continue
		if op in CONDITIONS:
			if not await _condition(op, arg):
				skip = true
			continue
		match op:
			0x00:
				var r = await host.play_conversation(arg)
				if r is Dictionary:
					answer = r.get("accepted", true)
			0x01:
				screen = arg
				screen_changed.emit(arg)
			0x06:
				flags[arg] = true
			0x07:
				flags[arg] = false
			0x02:
				await host.play_story(arg)
			0x08:
				await host.play_cutscene(arg)
			0x0c:
				mission = arg
			0x0d:
				next_stage = arg
			0x0f:
				var target: int = gameflow().stage_index(next_stage) if next_stage >= 0 else stage + 1
				if target >= 0 and target < gameflow().stages.size():
					busy = false
					await enter_stage(target)
					return
			0x10:
				save()
				message.emit("Progress is saved automatically.")
			0x11:
				# Original op 11 restores the save (it was wrongly treated as
				# another save in the early remake).
				if load_saved():
					if host.has_method("show_office_screen"):
						host.show_office_screen("hangar")
					message.emit("Progress restored.")
			0x03:
				mission = arg
				_pending_fly = true
			0x0e:
				_pending_fly = true
			0x18:
				if host.has_method("play_music"):
					host.play_music(arg)
			0x2b:
				# WEAPON_LOADOUT_ALT (TOGameflow::opWeaponLoadoutAlt): the F-22
				# loadout screen also gates the flight, like effect 16 in the
				# base campaign. The argument selects the FORM LOAD preset.
				weapon_loadout_id = arg
				if host.has_method("choose_loadout"):
					if await host.choose_loadout(mission):
						_pending_fly = true
			0x26:
				# TUNE_MODIFIER (OPTTEST handler 0xbcdc): stores the byte at
				# campaign+0x3db and selects the music set for the location.
				# The port routes it through the same host music call as
				# effect 18 (GAMEFLOW.ADL module numbering is a documented
				# approximation, see HEADLESS_AUDIT §12).
				tune_modifier = arg
				if host.has_method("play_music"):
					host.play_music(arg)
			0x12:
				# Tactical Operations reuses 12 n to select the mission; in the
				# base campaign it is the transport animation (TOGameflow.cpp).
				if tactical and arg >= 0:
					mission = arg
				else:
					await host.play_transport(arg)
			0x13:
				await _office_screen("kills", "Kill board: you have %d air / %d ground kills." % [pilots[0][0], pilots[0][1]])
			0x17:
				await _office_screen("catalog", "")
			0x19:
				await _office_screen("ledger", ledger_text())
			0x1a:
				# After a flight in which the player scored: kill-marks scene
				# (EndMissionScene: nose art with the player's kill marks).
				if player_scored:
					await _office_screen("marks", "Kill marks: %d air / %d ground kills." % [pilots[0][0], pilots[0][1]])
			0x1b:
				if arg < pilots.size():
					pilots[arg][2] = 0
			0x2c:
				# RESTORE_PILOT (tactical, decimal 44): inverse of 1b - pilot
				# arg returns to the kill-board roster (status 1). Data: 2 uses,
				# both arg 6. (libRealSpace TOGameflow; DOS run OPEN.)
				if arg < pilots.size():
					pilots[arg][2] = 1
			0x2d:
				# SHOW_KILL_MARKS_ALT (tactical, decimal 45): alternate kill-marks
				# scene (TOKillMarks: backdrop shape 13, palette 1) when the
				# player scored on the last flight, like 1a.
				if player_scored:
					await _office_screen("marks", "Kill marks: %d air / %d ground kills." % [pilots[0][0], pilots[0][1]])
			0x1d:
				# Game over: too many planes lost or out of money.
				if planes_lost > MAX_PLANES_LOST:
					game_over = 0xfe
				elif cash < 0:
					game_over = 0xff
				if game_over != 0:
					message.emit("The Wildcats are finished: %s." % ("too many planes lost" if game_over == 0xfe else "out of money"))
					if host.has_method("end_campaign"):
						host.end_campaign(game_over)
					busy = false
					return
			0x22:
				apply_change(arg)
			0x24:
				# A plane was lost on the last flight: music 8 and the mechanic's
				# talk. Original: conversation 252 (one lost) or 253 (two or more,
				# misn2op +0xf8 == 2). 1:1 needs both branches, not just 252.
				if planes_lost_last != 0:
					if host.has_method("play_music"):
						host.play_music(8)
					var loss_talk: int = 0xfd if mechanic_field == 2 else 0xfc
					var r2 = await host.play_conversation(loss_talk)
					if r2 is Dictionary:
						answer = r2.get("accepted", true)
	busy = false
	if _pending_fly and mission >= 0:
		_pending_fly = false
		# The original writes op2misn.iff, hands over to STRIKE.EXE and comes
		# back with misn2op.iff: then the stage named by 0d starts, whatever
		# the result (stage 1 reads it with "20 0" -> flag 72).
		charge_flight()
		fresh_campaign = false
		var r = await host.fly_mission(mission)
		if r == null:
			cash += overhead
			return
		var res := apply_report(r)
		if res == 0:
			cash += overhead     # aborted: as if the mission had not been flown
			return
		results[mission] = res
		if res == 1 and Demo.enabled() and mission >= Demo.LAST_MISSION:
			host.end_demo()
			return
		var target: int = gameflow().stage_index(next_stage) if next_stage >= 0 else stage + 1
		if target >= 0 and target < gameflow().stages.size():
			await enter_stage(target)
			save()   # progress after every flight (the original saved in the barracks)


func _condition(op: int, arg: int) -> bool:
	match op:
		0x16:
			# Weapon-loading screen; the argument selects the FORM LOAD
			# preset the screen pre-fills (255 = none in the original).
			weapon_loadout_id = arg
			if mission < 0:
				return false
			var go: bool = await host.choose_loadout(mission) if host.has_method("choose_loadout") else true
			if go:
				_pending_fly = true
			return go
		0x09:
			return not flags.get(arg, false)
		0x0a:
			return flags.get(arg, false)
		0x14:
			return answer
		0x15:
			return not answer
		0x20:
			var ok20: bool = int(results.get(arg, 0)) == 1
			if tactical and ok20 and flag(88):
				# TOPTTST1 handler 0xbd15: exit byte +0xf9==2 and flag 88 set
				# the result byte (+0x3d7); it is only ever set here, and
				# reset when a flight report is applied.
				result7 = true
			return ok20
		0x2a:
			# Base: loaded-savegame byte (+0x3d6, OPTTEST handler 0xbd22).
			# Tactical: result7 byte (+0x3d7, TOPTTST1 handler 0xbddb).
			return result7 if tactical else loaded_flag
		0x25, 0x27, 0x28, 0x29:
			# Mission registers 2..5 of the last flight (STAT words 2..5).
			return stat[[0x25, 0x27, 0x28, 0x29].find(op)] != 0
		0x1c:
			return true
	return false                      # 23: always false in the original; 2a: field not decoded


func activate(sprite: Dictionary) -> void:
	if busy or not available(sprite):
		return
	var _dbg: bool = OS.get_cmdline_args().has("--debug_hotspots") or OS.get_cmdline_user_args().has("--debug_hotspots")
	if _dbg:
		print("HOTSPOT '%s' effects=%s" % [sprite.get("label", ""), str(sprite.effects)])
	await run(sprite.effects)
	if _dbg:
		print("  AFTER: flags=%s answer=%s stage=%d screen=%d next_stage=%d mission=%d" % [
			str(flags), str(answer), stage, screen, next_stage, mission])


# --- persistence --------------------------------------------------------------

func save() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		return
	var fl := {}
	for k in flags:
		fl[str(k)] = flags[k]
	var res := {}
	for k in results:
		res[str(k)] = results[k]
	f.store_string(JSON.stringify({"tactical": tactical, "fresh_campaign": fresh_campaign,
		"stage": stage, "screen": screen, "flags": fl,
		"mission": mission, "wingman": wingman, "names": names, "results": res,
		"economy": {"cash": cash, "overhead": overhead, "purchases": purchases,
			"plane_costs": plane_costs, "planes_lost": planes_lost, "planes_lost_last": planes_lost_last,
			"score": score, "weapons": weapons, "pilots": pilots, "stat": stat, "result7": result7,
			"weapon_loadout_id": weapon_loadout_id, "tune_modifier": tune_modifier}}))


static func has_save() -> bool:
	return FileAccess.file_exists(save_path)


func load_saved() -> bool:
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return false
	var d = JSON.parse_string(f.get_as_text())
	if not d is Dictionary:
		return false
	tactical = bool(d.get("tactical", false))
	fresh_campaign = bool(d.get("fresh_campaign", false))
	Art.set_active("tactical" if tactical else "base")
	stage = int(d.get("stage", 0))
	screen = int(d.get("screen", -1))
	mission = int(d.get("mission", -1))
	wingman = d.get("wingman", "")
	names.merge(d.get("names", {}), true)
	flags.clear()
	for k in d.get("flags", {}):
		flags[int(k)] = d.flags[k]
	results.clear()
	for k in d.get("results", {}):
		results[int(k)] = int(d.results[k])
	_reset_economy()
	var e: Dictionary = d.get("economy", {})
	for key in ["cash", "overhead", "purchases", "plane_costs", "planes_lost", "planes_lost_last", "score"]:
		set(key, int(e.get(key, get(key))))
	if e.has("weapons"):
		weapons = e.weapons.map(func(v): return int(v))
	if e.has("pilots"):
		pilots = e.pilots.map(func(p): return p.map(func(v): return int(v)))
	if e.has("stat"):
		stat = e.stat.map(func(v): return int(v))
	result7 = bool(e.get("result7", false))
	weapon_loadout_id = int(e.get("weapon_loadout_id", 255))
	loaded_flag = true
	tune_modifier = int(e.get("tune_modifier", 0))
	return true
