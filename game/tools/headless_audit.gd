## Headless audit of PROG / GAMEFLOW / REQU / SPOT semantics against the
## player's own original data (read-only, through SCData + the port parsers).
##
## Run: Godot --headless --path game --script res://tools/headless_audit.gd
##      [-- --dir=C:/path/to/install]
## Writes <repo>/tmp/headless_audit/audit.md and prints AUDIT summary lines.
## This measures the PORT side only; DOS behaviour stays OPEN where marked.
extends SceneTree

const GFScript = "res://scripts/formats/sc_gameflow.gd"
const VMScript = "res://scripts/game/mission_vm.gd"

## PROG ops with an explicit match branch in mission_vm.gd (core semantics).
const PROG_CORE := [0x00, 0x01, 0x02, 0x03, 0x04, 0x08, 0x0f, 0x10, 0x11, 0x12,
	0x13, 0x14, 0x15, 0x20, 0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29,
	0x2a, 0x2b, 0x2c, 0x2d, 0x2e, 0x2f, 0x30, 0x31, 0x40, 0x41, 0x42, 0x43, 0x44,
	0x45, 0x46, 0x47, 0x48, 0x49, 0x4a, 0x4b, 0x4c, 0x4d, 0x4e, 0x4f, 0x50, 0x51,
	0x52, 0x53, 0x54, 0x55, 0x56, 0x80, 0x81, 0x82, 0x90, 0x91, 0x92, 0x93, 0x95,
	0x96, 0x97, 0x98, 0xa0]
## PROG ops routed to vm_global in mission_vm.gd.
const PROG_GLOBAL := [0x94, 0x99, 0xc0, 0xd0, 0xb6, 0xb7, 0xb8, 0xb9, 0xbe]
## Host (flight_scene.vm_action) actually moves aircraft for these;
## b3-b5 are accepted (prepared) but finish at once (see flight_scene.gd:1203).
const PROG_HOST_MOVES := [0xa1, 0xa2, 0xa3, 0xa4, 0xa5, 0xa9, 0xac, 0xbf, 0xa7,
	0xa8, 0xaa, 0xb1, 0xb2]
const PROG_HOST_STUB := [0xb3, 0xb4, 0xb5]

## GAMEFLOW ops handled by campaign.gd run()/_condition() (structural incl.).
const GF_HANDLED := [0x00, 0x01, 0x02, 0x03, 0x06, 0x07, 0x08, 0x09, 0x0a, 0x0c,
	0x0d, 0x0e, 0x0f, 0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19,
	0x1a, 0x1b, 0x1c, 0x1d, 0x1e, 0x1f, 0x20, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27,
	0x28, 0x29, 0x2a, 0x2b, 0x2c, 0x2d]
## Documented no-ops in the original (docs/GAMEFLOW_VM.md): fall through match.
const GF_NOOP := [0x04, 0x0b]
## "All-of" header (OR_GROUP, decimal 33). Byte 0x15 is the MISS_REJECTED
## condition (decimal 21), handled as a normal condition since 2026-12-11.
const GF_ALLOF_CODED := [0x21]

var _lines: Array = []


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	var dir := ""
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if String(a).begins_with("--dir="):
			dir = String(a).substr(6)
	if dir != "" and sc.mount(dir) != "":
		print("AUDIT FAIL mount ", dir)
		quit(1)
		return
	if not sc.is_mounted():
		sc.auto_mount()
	if not sc.is_mounted():
		print("AUDIT FAIL not mounted (pass -- --dir=...)")
		quit(1)
		return
	_lines.append("# Headless audit (port side measured, DOS OPEN where marked)")
	_lines.append("")
	_lines.append("Data: player's own install via SCData at %s" % sc.game_dir)
	_lines.append("")
	_audit_prog(sc)
	_audit_gameflow(sc)
	_audit_spots(sc)
	_audit_success(sc)
	_audit_transitions(sc)
	_audit_conversations(sc)
	_audit_dynm(sc)
	_audit_wngs(sc)
	var out_dir := ProjectSettings.globalize_path("res://..") + "/tmp/headless_audit"
	DirAccess.make_dir_recursive_absolute(out_dir)
	var f := FileAccess.open(out_dir + "/audit.md", FileAccess.WRITE)
	f.store_string("\n".join(_lines))
	f.close()
	print("AUDIT DONE -> ", out_dir + "/audit.md")
	quit(0)


func _sorted_keys(d: Dictionary) -> Array:
	var ks := d.keys()
	ks.sort()
	return ks


func _audit_prog(sc) -> void:
	var VM = load(VMScript)
	var actions: Array = VM.ACTIONS
	var counts := {}
	var unknown := {}
	var unknown_ctx := []
	var action_ctx := []
	var total := 0
	var files := 0
	# Union of the playable list and every loose MISSIONS/*.IFF file, so
	# arena/test scenarios are covered too (113 files, not just 77).
	var names := {}
	for entry in sc.missions():
		names[entry.file] = true
	for f in sc.list("MISSIONS/", ".IFF"):
		names[f] = true
	for file in names.keys():
		var m = sc.mission(file)
		if m == null:
			continue
		files += 1
		for bi in m.blocks.size():
			var b: Array = m.blocks[bi]
			for ii in b.size():
				var op: int = int(b[ii][0])
				counts[op] = int(counts.get(op, 0)) + 1
				total += 1
				if op in [0xb1, 0xb2, 0xb3, 0xb5, 0xa7]:
					var by_idx_id := -1
					if int(b[ii][1]) >= 0 and int(b[ii][1]) < m.parts.size():
						by_idx_id = int(m.parts[int(b[ii][1])].id)
					action_ctx.append("%s blk=%d op=%02x arg=%d by_index_id=%d by_id_index=%d" % [String(file).get_file(), bi, op, int(b[ii][1]), by_idx_id, m.part_index(int(b[ii][1]))])
				if op == 0xa5 and ii + 1 < b.size() and int(b[ii + 1][0]) == 0x09:
					action_ctx.append("%s blk=%d a5 arg=%d extra09=%d" % [String(file).get_file(), bi, int(b[ii][1]), int(b[ii + 1][1])])
				if op == 0x15 or op == 0x35 or op == 0x38:
					var lo := maxi(ii - 3, 0)
					var hi := mini(ii + 4, b.size())
					var words := []
					for j in range(lo, hi):
						words.append(("*" if j == ii else " ") + "%02x%02x" % [int(b[j][0]), int(b[j][1])])
					unknown_ctx.append("%s blk=%d: %s" % [String(file).get_file(), bi, " ".join(words)])
	_lines.append("## PROG opcode coverage (all missions)")
	_lines.append("")
	_lines.append("Missions parsed: %d, instructions: %d" % [files, total])
	_lines.append("")
	_lines.append("| Op | Count | VM class | Host class |")
	_lines.append("|---|---:|---|---|")
	for op in _sorted_keys(counts):
		var cls := "UNKNOWN"
		var host := "-"
		if op in PROG_CORE:
			cls = "match (core)"
		elif op in PROG_GLOBAL:
			cls = "match (vm_global)"
		elif op in actions:
			cls = "match (action dispatch)"
			if op in PROG_HOST_MOVES:
				host = "vm_action moves/acts"
			elif op in PROG_HOST_STUB:
				host = "prepared, finishes at once (OPEN)"
			elif op == 0xab:
				host = "radio message"
		elif op == 0x09:
			cls = "extra-arg marker (consumed by VM)"
		elif op == 0xa6:
			cls = "route data only (parser uses it; VM no-op)"
		elif op in [0x35, 0x38]:
			cls = "no-op (shared jump-table exit 0xe5d)"
		else:
			unknown[op] = counts[op]
		_lines.append("| 0x%02x | %d | %s | %s |" % [op, counts[op], cls, host])
	_lines.append("")
	for l in unknown_ctx:
		_lines.append("- OP-CTX %s" % l)
	for l in action_ctx:
		_lines.append("- ACT-CTX %s" % l)
	if unknown.is_empty():
		_lines.append("UNKNOWN ops in data: none")
		print("AUDIT PROG files=%d instr=%d unknown=0" % [files, total])
	else:
		_lines.append("UNKNOWN ops in data: %s" % str(unknown))
		print("AUDIT PROG files=%d instr=%d unknown=%s" % [files, total, str(unknown)])
	_lines.append("")


func _gf_load(sc, set_name: String):
	var sets := {
		"base": ["GAMEFLOW/GAMEFLOW.IFF", "GAMEFLOW/OPTIONS.IFF", "GAMEFLOW/CONVDATA.IFF"],
		"tactical": ["GAMEFLOW/GAMEFLO2.IFF", "GAMEFLOW/OPTIONS2.IFF", "GAMEFLOW/CONVDAT2.IFF"],
	}
	var f: Array = sets[set_name]
	var GF = load(GFScript)
	return GF.load_from(sc.read(f[0]), sc.read(f[1]), sc.read(f[2]))


func _ctx(list: Array, i: int) -> String:
	var parts := []
	for j in range(maxi(i - 5, 0), mini(i + 6, list.size())):
		var mark := "*" if j == i else " "
		parts.append("%s[%02x %d]" % [mark, int(list[j][0]), int(list[j][1])])
	return " ".join(parts)


func _audit_gameflow(sc) -> void:
	_lines.append("## GAMEFLOW effect + REQU audit")
	_lines.append("")
	for set_name in ["base", "tactical"]:
		var gf = _gf_load(sc, set_name)
		var counts := {}
		var args_of := {}
		var unknown := {}
		var ctx_lines := []
		var written_flags := {}
		var total := 0
		var stage_count := 0
		for si in gf.stages.size():
			var stage: Dictionary = gf.stages[si]
			stage_count += 1
			_scan_effects(stage.effects, "%s stage_idx=%d(id=%d) effects" % [set_name, si, int(stage.id)],
				counts, args_of, unknown, ctx_lines, written_flags)
			total += stage.effects.size()
			for scene_id in stage.scenes:
				for sp in stage.scenes[scene_id]:
					_scan_effects(sp.effects, "%s stage=%d(id=%d) scene=%s sprite=%s effects" % [set_name, si, int(stage.id), str(scene_id), str(sp.id)],
						counts, args_of, unknown, ctx_lines, written_flags)
					total += sp.effects.size()
		_lines.append("### Set: %s (stages=%d, effects total=%d)" % [set_name, stage_count, total])
		_lines.append("")
		_lines.append("| Op | Count | Args seen | Class |")
		_lines.append("|---|---:|---|---|")
		for op in _sorted_keys(counts):
			var cls := "UNKNOWN"
			if op in GF_HANDLED:
				cls = "campaign match/condition"
			elif op in GF_NOOP:
				cls = "documented no-op (falls through)"
			elif op in GF_ALLOF_CODED:
				cls = "all-of header as coded (see contexts)"
			elif op == 0x05:
				cls = "select-mission (documented V, NOT in remake)"
			else:
				unknown[op] = counts[op]
			_lines.append("| 0x%02x | %d | %s | %s |" % [op, counts[op], str(args_of.get(op, [])), cls])
		_lines.append("")
		if unknown.is_empty():
			_lines.append("UNKNOWN effects in %s: none" % set_name)
		else:
			_lines.append("UNKNOWN effects in %s: %s" % [set_name, str(unknown)])
		print("AUDIT GF set=%s stages=%d effects=%d unknown=%s" % [set_name, stage_count, total, str(unknown)])
		for l in ctx_lines:
			_lines.append("- %s" % l)
		_lines.append("")
		_audit_requ(gf, set_name, written_flags)
		_audit_raw_counts(sc, set_name)
		_audit_loadouts(gf, set_name, args_of)


func _scan_effects(list: Array, where: String, counts: Dictionary, args_of: Dictionary,
		unknown: Dictionary, ctx_lines: Array, written_flags: Dictionary) -> void:
	for i in list.size():
		var op: int = int(list[i][0])
		var arg: int = int(list[i][1])
		counts[op] = int(counts.get(op, 0)) + 1
		var seen: Array = args_of.get(op, [])
		if not arg in seen:
			seen.append(arg)
			seen.sort()
			args_of[op] = seen
		if op == 0x06:
			written_flags[arg] = true
		if op in [0x15, 0x21, 0x12, 0x26, 0x05, 0x16, 0x04, 0x1a] \
				or (not op in GF_HANDLED and not op in GF_NOOP and not op in GF_ALLOF_CODED):
			ctx_lines.append("%s #%d: %s" % [where, i, _ctx(list, i)])


func _audit_requ(gf, set_name: String, written_flags: Dictionary) -> void:
	var val_dist := {}
	var gt1 := []
	var sprites := 0
	var sprites_with := 0
	var diff_eq_all0 := 0
	var diff_eq_all1 := 0
	var gt1_flags_never_set := {}
	for si in gf.stages.size():
		var stage: Dictionary = gf.stages[si]
		for scene_id in stage.scenes:
			for sp in stage.scenes[scene_id]:
				sprites += 1
				if not sp.requires.is_empty():
					sprites_with += 1
				# bool semantics (port): flag != (value != 0); equality: byte == value.
				var b0 := true
				var e0 := true
				var b1 := true
				var e1 := true
				for r in sp.requires:
					var v: int = int(r[0])
					var fl: int = int(r[1])
					val_dist[v] = int(val_dist.get(v, 0)) + 1
					if v > 1:
						gt1.append("%s stage_idx=%d(id=%d) scene=%s sprite=%s pair=[%d,%d]" % [set_name, si, int(stage.id), str(scene_id), str(sp.id), v, fl])
						if not written_flags.has(fl):
							gt1_flags_never_set[fl] = true
					if v != 0:
						b0 = false
					if 0 != v:
						e0 = false
					if not (1 == (1 if v != 0 else 0)):
						b1 = false
					if 1 != v:
						e1 = false
				if b0 != e0:
					diff_eq_all0 += 1
				if b1 != e1:
					diff_eq_all1 += 1
	_lines.append("### REQU: %s (sprites=%d, with REQU=%d)" % [set_name, sprites, sprites_with])
	_lines.append("")
	_lines.append("Value distribution: %s" % str(val_dist))
	_lines.append("")
	_lines.append("Sprites whose availability differs bool-vs-equality: all-flags-0=%d, all-flags-1=%d" % [diff_eq_all0, diff_eq_all1])
	_lines.append("")
	_lines.append("value>1 pairs (%d):" % gt1.size())
	for l in gt1:
		_lines.append("- %s" % l)
	_lines.append("")
	_lines.append("value>1 flags never set by any effect 06 in this set: %s" % str(_sorted_keys(gt1_flags_never_set)))
	_lines.append("")
	print("AUDIT REQU set=%s pairs_gt1=%d diff_eq0=%d diff_eq1=%d never_set_flags=%s" % [set_name, gt1.size(), diff_eq_all0, diff_eq_all1, str(_sorted_keys(gt1_flags_never_set))])


## FORM LOAD presets (sc_gameflow.loadouts) vs effect 0x16 arguments.
func _audit_loadouts(gf, set_name: String, args_of: Dictionary) -> void:
	var ids := _sorted_keys(gf.loadouts)
	_lines.append("### FORM LOAD presets: %s (ids=%s)" % [set_name, str(ids)])
	_lines.append("")
	for id in ids:
		var pairs := []
		for p in gf.loadouts[id]:
			pairs.append("%d:%d" % [int(p[0]), int(p[1])])
		_lines.append("- preset %d: %s" % [int(id), ", ".join(pairs)])
	var used: Array = args_of.get(0x16, [])
	var missing := []
	for a in used:
		if not gf.loadouts.has(int(a)):
			missing.append(int(a))
	_lines.append("")
	_lines.append("Effect 0x16 args used: %s; args without a FORM LOAD preset: %s" % [str(used), str(missing)])
	_lines.append("")
	print("AUDIT LOAD set=%s presets=%d missing_args=%s" % [set_name, ids.size(), str(missing)])


## Raw FORM traversal count vs port parser output: sc_gameflow stores scenes
## in a dict keyed by scene id, so a repeated scene id within one stage
## would silently drop the earlier SCEN's sprites. Count both ways.
func _audit_raw_counts(sc, set_name: String) -> void:
	var sets := {
		"base": "GAMEFLOW/GAMEFLOW.IFF",
		"tactical": "GAMEFLOW/GAMEFLO2.IFF",
	}
	var buf: PackedByteArray = sc.read(sets[set_name])
	var Iff = load("res://scripts/formats/iff.gd")
	var gf = _gf_load(sc, set_name)
	var root = Iff.find(Iff.parse(buf), ["FORM:GAME"])
	var raw_scen := 0
	var raw_sprt := 0
	var raw_requ_pairs := 0
	var dup_keys := []
	var port_sprites := 0
	for si in gf.stages.size():
		for scene_id in gf.stages[si].scenes:
			port_sprites += gf.stages[si].scenes[scene_id].size()
	if root != null:
		for mi in Iff.find_all(root.children, "FORM:MISS").size():
			var m = Iff.find_all(root.children, "FORM:MISS")[mi]
			var seen := {}
			for scn in Iff.find_all(m.children, "FORM:SCEN"):
				raw_scen += 1
				var sinfo = Iff.find(scn.children, ["INFO"])
				var sid: int = buf[sinfo.off] if sinfo else -1
				var sprt_ids := []
				for sp0 in Iff.find_all(scn.children, "FORM:SPRT"):
					var spi0 = Iff.find(sp0.children, ["INFO"])
					var spid0: int = buf[spi0.off] if spi0 else -1
					if mi == 19 and sid == 11:
						var ef0 := []
						var efn = Iff.find(sp0.children, ["EFCT"])
						if efn != null:
							for k in range(0, efn.size - 1, 2):
								ef0.append([buf[efn.off + k], buf[efn.off + k + 1]])
						sprt_ids.append("%d:%s" % [spid0, str(ef0)])
					else:
						sprt_ids.append(spid0)
				if seen.has(sid):
					dup_keys.append("stage_idx=%d scene=%d sprites=%s (first: %s)" % [mi, sid, str(sprt_ids), str(seen[sid])])
				seen[sid] = sprt_ids
				for sp in Iff.find_all(scn.children, "FORM:SPRT"):
					raw_sprt += 1
					var req = Iff.find(sp.children, ["REQU"])
					if req != null:
						raw_requ_pairs += int(req.size) / 2
	_lines.append("### Raw traversal vs port parser: %s" % set_name)
	_lines.append("")
	_lines.append("- Raw FORM SCEN=%d, SPRT=%d, REQU pairs=%d" % [raw_scen, raw_sprt, raw_requ_pairs])
	_lines.append("- Port parser sprites=%d (stages=%d)" % [port_sprites, gf.stages.size()])
	_lines.append("- Duplicate (stage, scene) keys: %s" % str(dup_keys))
	_lines.append("")
	print("AUDIT RAW set=%s scen=%d sprt=%d requ_pairs=%d port_sprites=%d dups=%s" % [set_name, raw_scen, raw_sprt, raw_requ_pairs, port_sprites, str(dup_keys)])


## Mirror of flight_scene._find_success_flag("mission accomplished") plus
## 0x0f-exit presence, per playable mission. Port-side classification only:
## found = success flag identified from PROG data (radio text used once to
## locate WHICH flag; runtime uses the flag value). fallback = -1, so the
## port runtime falls back to the English radio text at message time.
## none = no success flag and no 0f exit found by this scan.
func _audit_success(sc) -> void:
	_lines.append("## Success-path audit (mirror of flight_scene._find_success_flag)")
	_lines.append("")
	var found := []
	var fallback := []
	var none_found := []
	var with_0f := []
	for entry in sc.missions():
		var m = sc.mission(entry.file)
		if m == null:
			continue
		var tag: String = entry.file.get_file()
		var has_0f := false
		for b in m.blocks:
			for ins in b:
				if int(ins[0]) == 0x0f:
					has_0f = true
		if has_0f:
			with_0f.append(tag)
		var flag := _find_success_flag_mirror(sc, m, "mission accomplished")
		if flag >= 0:
			found.append("%s(flag=%d%s)" % [tag, flag, ",0f" if has_0f else ""])
		else:
			# Does any radio text contain the phrase at all?
			var text_exists := false
			for c in m.cast:
				var r: Dictionary = sc.radio(c)
				for key in r.get("msgs", {}):
					if "mission accomplished" in String(r.msgs[key]).to_lower():
						text_exists = true
			if text_exists:
				fallback.append(tag)
			else:
				none_found.append(tag)
	_lines.append("- success flag found: %d" % found.size())
	for f in found:
		_lines.append("  - %s" % f)
	_lines.append("- flag NOT found but success radio text exists (text fallback at runtime): %d" % fallback.size())
	for f in fallback:
		_lines.append("  - %s" % f)
	_lines.append("- neither flag nor success text: %d" % none_found.size())
	for f in none_found:
		_lines.append("  - %s" % f)
	_lines.append("- missions with a PROG 0x0f exit: %s" % str(with_0f))
	_lines.append("")
	var XM = load("res://scripts/formats/xmidi.gd")
	var adl_buf: PackedByteArray = sc.read("SOUND/GAMEFLOW.ADL")
	var seqs: Array = XM.sequences(adl_buf)
	_lines.append("- GAMEFLOW.ADL: %d bytes, XMIDI sequences: %d (effect 18 args 0/6/8 and effect 26 args 1-5 both fit as sequence indexes in the port's play_music routing)" % [adl_buf.size(), seqs.size()])
	_lines.append("")
	print("AUDIT SUCCESS found=%d fallback=%d none=%d with0f=%d adl_seqs=%d" % [found.size(), fallback.size(), none_found.size(), with_0f.size(), seqs.size()])


## Static campaign stage graph (port-side): per stage the 0d next-stage
## targets, 0f advance, flight triggers (03/0e/16/2b) and 20 n conditions.
## Reachability here is data-flow only - DOS transition order stays OPEN.
func _audit_transitions(sc) -> void:
	_lines.append("## Campaign stage transitions (static GAMEFLOW graph, port-side)")
	_lines.append("")
	for set_name in ["base", "tactical"]:
		var gf = _gf_load(sc, set_name)
		_lines.append("### Set: %s" % set_name)
		_lines.append("")
		_lines.append("| Stage idx | id | 0d targets | 0f | Flights (03/0e/16/2b) | 20 n conditions |")
		_lines.append("|---:|---:|---|---:|---|---|")
		for si in gf.stages.size():
			var stage: Dictionary = gf.stages[si]
			var targets := []
			var has_0f := false
			var flights := 0
			var conds := []
			var lists: Array = [stage.effects]
			for scene_id in stage.scenes:
				for sp in stage.scenes[scene_id]:
					lists.append(sp.effects)
			for lst in lists:
				for e in lst:
					var op: int = int(e[0])
					var arg: int = int(e[1])
					if op == 0x0d and not arg in targets:
						targets.append(arg)
					elif op == 0x0f:
						has_0f = true
					elif op in [0x03, 0x0e, 0x16, 0x2b]:
						flights += 1
					elif op == 0x20 and not arg in conds:
						conds.append(arg)
			targets.sort()
			conds.sort()
			_lines.append("| %d | %d | %s | %s | %d | %s |" % [si, int(stage.id), str(targets), "yes" if has_0f else "-", flights, str(conds)])
		_lines.append("")
	print("AUDIT TRANSITIONS done")


## Conversation opcode census over CONV.PAK/CONV2.PAK through the port
## parser (sc_conversation.gd). Unknown ops resync by +1 byte in the parser;
## contexts show whether they are real opcodes or misparse artifacts.
func _audit_conversations(sc) -> void:
	var Pak = load("res://scripts/formats/pak_archive.gd")
	var Shape = load("res://scripts/formats/sc_shape.gd")
	var Conv = load("res://scripts/formats/sc_conversation.gd")
	var handled := {0x00: true, 0x01: true, 0x02: true, 0x03: true, 0x04: true,
		0x0a: true, 0x0b: true, 0x0c: true, 0x0e: true, 0x0f: true, 0x10: true,
		0x11: true, 0x12: true}
	_lines.append("## Conversation opcode census")
	_lines.append("")
	for pair in [["base", "GAMEFLOW/CONV.PAK"], ["tactical", "GAMEFLOW/CONV2.PAK"]]:
		var entries: Array = Pak.entries(sc.read(pair[1]))
		var hist := {}
		var unknown_ctx := []
		var rare_ctx := []
		var total_steps := 0
		for ci in entries.size():
			var raw: PackedByteArray = Shape.unpack(entries[ci])
			var steps: Array = Conv.parse(raw)
			for si2 in steps.size():
				var st: Dictionary = steps[si2]
				total_steps += 1
				var op: int = int(st.op)
				hist[op] = int(hist.get(op, 0)) + 1
				if op == 0x10 or op == 0x11:
					var prev_txt := ""
					if si2 > 0:
						prev_txt = String(steps[si2 - 1].get("text", steps[si2 - 1].get("name", "")).substr(0, 40))
					rare_ctx.append("%s conv=%d pos=%d bytes=%s prev=%s" % [pair[0], ci, int(st.pos), raw.slice(int(st.pos), int(st.pos) + 8).hex_encode(), prev_txt])
				if not handled.has(op):
					var pos: int = int(st.pos)
					unknown_ctx.append("%s conv=%d pos=%d bytes=%s" % [pair[0], ci, pos, raw.slice(pos, pos + 8).hex_encode()])
		_lines.append("### %s (%s): %d entries, %d steps" % [pair[0], pair[1], entries.size(), total_steps])
		_lines.append("")
		_lines.append("Opcode histogram: %s" % str(_sorted_keys(hist).map(func(o): return "0x%02x:%d" % [int(o), hist[o]])))
		_lines.append("")
		_lines.append("Unknown-op occurrences: %d" % unknown_ctx.size())
		for l in unknown_ctx.slice(0, 25):
			_lines.append("- %s" % l)
		for l in rare_ctx:
			_lines.append("- RARE %s" % l)
		_lines.append("")
		print("AUDIT CONV set=%s entries=%d steps=%d unknown=%d" % [pair[0], entries.size(), total_steps, unknown_ctx.size()])


## DYNM measurements (24.8 fixed-point LE): aircraft mass/thrust bytes and
## missile MISS fields, for comparison with the port's tuned constants.
## Values are printed, not applied - see HEADLESS_AUDIT §14.
func _audit_dynm(sc) -> void:
	_lines.append("## DYNM measurements (24.8 fixed point, port constants for reference)")
	_lines.append("")
	var files := ["OBJECTS/F-16DES.IFF", "OBJECTS/SWINDERM.IFF", "OBJECTS/SWINDERJ.IFF",
		"OBJECTS/AMRAAM.IFF", "OBJECTS/AGM-65D.IFF", "OBJECTS/MK82.IFF", "OBJECTS/MK20.IFF"]
	for f in files:
		var m = sc.model(f)
		if m == null:
			continue
		var dynm := _find_dynm_form(m.object_chunks)
		if dynm == null:
			continue
		var mass := -1
		var dnode = dynm.get("DYNM")
		if dnode != null and dnode.size >= 4:
			mass = int(floor(float(m.buffer.decode_u32(dnode.off)) / 256.0))
		var line := "- %s mass=%d kg" % [f.get_file(), mass]
		if dynm.has("THRS"):
			var t = dynm["THRS"]
			if t.size >= 7:
				var ab := float(m.buffer.decode_u32(t.off)) / 256.0
				line += " THRS.u32/256=%.0f bytes=[%d,%d,%d]" % [ab, m.buffer[t.off + 4], m.buffer[t.off + 5], m.buffer[t.off + 6]]
		if dynm.has("JDYN"):
			var j = dynm["JDYN"]
			if j.size >= 8:
				line += " JDYN.f1(fuel kg)=%.0f f2=%.3f" % [float(m.buffer.decode_u32(j.off)) / 256.0, float(m.buffer.decode_u32(j.off + 4)) / 256.0]
		if dynm.has("MISS"):
			var mm = dynm["MISS"]
			var fields := []
			for k in mini(mm.size / 4, 5):
				fields.append("%.1f" % (float(m.buffer.decode_u32(mm.off + k * 4)) / 256.0))
			line += " MISS.u32/256=%s" % str(fields)
		_lines.append(line)
		print("AUDIT DYNM %s" % line)
	_lines.append("")
	_lines.append("Port tuned references: aircraft thrust_mil=76000 thrust_ab=127000; "
		+ "missile speed/turn SWINDERM 650/0.55, SWINDERJ 600/0.45, AMRAAM 900/0.40, AGM-65D 340/0.60 (weapons.gd).")
	_lines.append("")


func _find_dynm_form(nodes: Array) -> Dictionary:
	for c in nodes:
		if c.id == "FORM:DYNM":
			var out := {}
			for k in c.children:
				out[k.id] = k
			return out
		var r: Dictionary = _find_dynm_form(c.children)
		if not r.is_empty():
			return r
	return {}


## FORM WNGS dump: wingman roster entries (INFO id/unknown + PILT bytes).
## The port does not parse WNGS; this records the data shape for later use.
func _audit_wngs(sc) -> void:
	var Iff = load("res://scripts/formats/iff.gd")
	_lines.append("## FORM WNGS (wingman roster data, port-parsed: no)")
	_lines.append("")
	for pair in [["base", "GAMEFLOW/GAMEFLOW.IFF"], ["tactical", "GAMEFLOW/GAMEFLO2.IFF"]]:
		var buf: PackedByteArray = sc.read(pair[1])
		var root = Iff.find(Iff.parse(buf), ["FORM:WNGS"])
		if root == null:
			_lines.append("- %s: no FORM:WNGS" % pair[0])
			continue
		var wings = Iff.find_all(root.children, "FORM:WING")
		_lines.append("### %s: %d WING entries" % [pair[0], wings.size()])
		for w in wings:
			var info = Iff.find(w.children, ["INFO"])
			var pilt = Iff.find(w.children, ["PILT"])
			var idv: int = buf[info.off] if info != null and info.size >= 1 else -1
			var unkv: int = buf[info.off + 1] if info != null and info.size >= 2 else -1
			var pilt_hex := ""
			if pilt != null:
				pilt_hex = buf.slice(pilt.off, pilt.off + mini(pilt.size, 32)).hex_encode()
			_lines.append("- id=%d unk=%d pilt_size=%d pilt=%s" % [idv, unkv, pilt.size if pilt != null else 0, pilt_hex])
	_lines.append("")
	print("AUDIT WNGS done")


func _find_success_flag_mirror(sc, mission, phrase: String) -> int:
	for b in mission.blocks:
		var flag := -1
		for ins in b:
			if ins.size() < 2:
				continue
			if int(ins[0]) == 0x45:
				flag = int(ins[1])
			elif int(ins[0]) == 0xab and flag >= 0:
				for c in mission.cast:
					var r: Dictionary = sc.radio(c)
					if r.get("msgs", {}).has(int(ins[1])) and phrase in String(r.msgs[int(ins[1])]).to_lower():
						return flag
	return -1


func _audit_spots(sc) -> void:
	_lines.append("## SPOT/AREA arrival-radius audit (port formulas measured)")
	_lines.append("")
	_lines.append("Port: _update_nav reach = max(6000, waypoint.radius), min(...,1500) under active A5;")
	_lines.append("scene entry reach = max(area.radius, 6000) (flight_scene.gd _update_scenes).")
	_lines.append("DOS side (AREA entry) is OPEN; below is the port-side difference from wp.radius.")
	_lines.append("")
	var radii := []
	var wp_total := 0
	var wp_diff := 0
	var wp_diff1500 := 0
	var worst := []
	for entry in sc.missions():
		var m = sc.mission(entry.file)
		if m == null:
			continue
		for a in m.areas:
			radii.append(float(a.radius))
		var diff_sum := 0.0
		for wp in m.flight_nav_plan():
			wp_total += 1
			var r: float = float(wp.get("radius", 0.0))
			var reach: float = maxf(6000.0, r)
			if absf(reach - r) > 1.0:
				wp_diff += 1
				diff_sum += absf(reach - r)
			if absf(minf(reach, 1500.0) - r) > 1.0:
				wp_diff1500 += 1
		if diff_sum > 0.0:
			worst.append([entry.file.get_file(), diff_sum])
	radii.sort()
	var med := 0.0
	if not radii.is_empty():
		med = radii[radii.size() / 2]
	var under6 := 0
	for r in radii:
		if r < 6000.0:
			under6 += 1
	_lines.append("- AREA radii: n=%d min=%.0f median=%.0f max=%.0f, radii<6000m: %d" % [radii.size(), radii[0] if not radii.is_empty() else 0.0, med, radii[-1] if not radii.is_empty() else 0.0, under6])
	_lines.append("- Waypoints: %d, port reach != wp.radius: %d, A5-capped reach != wp.radius: %d" % [wp_total, wp_diff, wp_diff1500])
	worst.sort_custom(func(a, b): return float(a[1]) > float(b[1]))
	_lines.append("")
	_lines.append("| Mission | Sum |reach-radius| (m) |")
	_lines.append("|---|---:|")
	for i in mini(worst.size(), 15):
		_lines.append("| %s | %.0f |" % [worst[i][0], float(worst[i][1])])
	_lines.append("")
	print("AUDIT SPOT areas=%d wp=%d wp_diff=%d wp_diff_a5=%d median_radius=%.0f" % [radii.size(), wp_total, wp_diff, wp_diff1500, med])
