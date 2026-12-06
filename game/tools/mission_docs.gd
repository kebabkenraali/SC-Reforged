## Generate structural mission specifications from the player's own game data.
## No original dialogue is copied: only tags, model names, coordinates, flags
## and opcode numbers are written. Run:
##   Godot --headless --path game --script res://tools/mission_docs.gd
extends SceneTree

const OUT := "res://../docs/tehtavat"
# Opcodes whose meaning is still open/partly open in docs/PROG_VM.md and
# SUUNNITELMA.md. 0x97 is tracked separately because the docs disagree.
# 0x09 is the action's extra-argument marker and 0x21 is "all of the next n
# conditions", both decoded - they must not be listed as open opcodes.
const OPEN_OPS := [0x24, 0x25, 0x2f, 0xa9, 0xb1, 0xb2, 0xb3,
	0xb4, 0xb5, 0xb6, 0xb8, 0xb9, 0xbf]
const FLOWN := {
	"MISN-1A": "5/5 17.11. + 1/1 24.11.",
	"MISN-1B": "3/3 24.11.",
}
const TRANSPORTS := ["C130", "747", "L1011", "LEAR", "E3", "AWACS", "KC135", "CARGO"]
const JETS := ["MIG", "MIRAGE", "SU27", "F16", "F15", "F18", "F22", "A10", "TORN",
	"F-4", "F4", "F-104", "F104", "F-5", "F5", "MIG21", "SU-27"]

var sc
var campaign_files: Array = []
var campaign_rows := PackedStringArray()
var tactical_rows := PackedStringArray()
var arena_rows := PackedStringArray()
var made := 0


func _initialize() -> void:
	await process_frame
	sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	campaign_files = load("res://scripts/game/campaign.gd").mission_files()
	var dir := ProjectSettings.globalize_path(OUT)
	DirAccess.make_dir_recursive_absolute(dir)
	var header := [
		"# Tehtävämääritykset",
		"",
		"Generoitu 24.11.2026 rakenteellisesta pelidatasta (`sc_mission.gd`, `prog_analyze.gd`,",
		"`all_missions_test`). Tiedostot eivät sisällä alkuperäistä vuoropuhelua eivätkä muuta",
		"tekijänoikeuden alaista sisältöä. Täysi tapahtumaketju alkuperäisine repliikkeineen",
		"syntyy paikallisesti `tools/mission_chain.gd`:llä `tmp/`-kansioon.",
		"",
		"| Tunniste | Tyyppi | Maasto | Reitti | Osat | Latautuu | Lennetty | Avoimet opkoodit |",
		"|---|---|---|---:|---:|---|---|---|",
	]
	for entry in sc.missions():
		var m = sc.mission(entry.file)
		if m == null:
			continue
		var tag: String = entry.file.get_file().get_basename().to_upper()
		var kind := _mission_type(tag, entry.area)
		var ops := _opcodes(m)
		var open_ops: Array = []
		for op in OPEN_OPS:
			if ops.has(op):
				open_ops.append("0x%02X" % op)
		if ops.has(0x97):
			open_ops.append("0x97 (dokumenttiristiriita)")
		var row := "| [%s](%s.md) | %s | %s | %d | %d | kyllä | %s | %s |" % [
			tag, tag, kind, entry.area,
			m.flight_nav_plan().size(), m.parts.size(),
			FLOWN.get(tag, "ei"), ", ".join(open_ops) if not open_ops.is_empty() else "–"]
		if kind == "areena":
			arena_rows.append(row)
		elif kind == "lisäosa":
			tactical_rows.append(row)
		else:
			campaign_rows.append(row)
		_write_mission(dir, tag, m, kind, ops, open_ops)
		made += 1
	header.append_array(campaign_rows)
	header.append("")
	header.append("## Tactical Operations (lisäosa)")
	header.append("")
	header.append("| Tunniste | Tyyppi | Maasto | Reitti | Osat | Latautuu | Lennetty | Avoimet opkoodit |")
	header.append("|---|---|---|---:|---:|---|---|---|")
	header.append_array(tactical_rows)
	header.append("")
	header.append("## Harjoitus- ja areenaskenaariot")
	header.append("")
	header.append("| Tunniste | Tyyppi | Maasto | Reitti | Osat | Latautuu | Lennetty | Avoimet opkoodit |")
	header.append("|---|---|---|---:|---:|---|---|---|")
	header.append_array(arena_rows)
	header += ["", "Yhteensä %d tehtävää." % made, ""]
	var f := FileAccess.open(dir + "/README.md", FileAccess.WRITE)
	f.store_string("\n".join(header))
	f.close()
	print("mission docs: %d files -> %s" % [made, dir])
	quit(0)


func _mission_type(tag: String, area: String) -> String:
	if area.to_upper() == "ARENA":
		return "areena"
	var code: String = tag.substr(5, 1)
	if code.length() > 0 and (code.unicode_at(0) < 48 or code.unicode_at(0) > 57):
		return "lisäosa"
	return "kampanja"


func _opcodes(m) -> Dictionary:
	var ops := {}
	for b in m.blocks:
		for ins in b:
			ops[ins[0]] = true
	return ops


func _write_mission(dir: String, tag: String, m, mtype: String, ops: Dictionary, open_ops: Array) -> void:
	var out := PackedStringArray()
	out.append("# %s – tehtävämääritys" % tag)
	out.append("")
	out.append("Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman")
	out.append("asennuksen `MISSIONS/%s.IFF`. Ei alkuperäistä vuoropuhelua." % tag)
	out.append("")
	out.append("## Perustiedot")
	out.append("")
	var type_text := "peruskampanja"
	if mtype == "lisäosa":
		type_text = "Tactical Operations -lisäosa"
	elif mtype == "areena":
		type_text = "harjoitus-/areenaskenaario"
	out.append("- Tyyppi: %s" % type_text)
	out.append("- Maastoalue: `%s`" % m.area)
	out.append("- GAMEFLOW-tehtävänumero: %d" % campaign_files.find("MISSIONS/%s.IFF" % tag))
	out.append("- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)")
	out.append("- Lennetty alusta loppuun autopilotilla: %s" % FLOWN.get(tag, "ei"))
	out.append("")
	out.append("## Tavoite ja osat (rakenteellinen)")
	out.append("")
	var player = m.player_part()
	var side: int = player.side if player != null else -1
	var enemies := 0
	var allies := 0
	var transports := 0
	var ground := 0
	for p in m.parts:
		if p.id == m.player_id:
			continue
		var model: String = String(p.model).get_file().get_basename().to_upper()
		var kind := _kind(model)
		if kind == "kuljetus":
			transports += 1
		elif kind == "maakohde":
			ground += 1
		elif p.side != side:
			enemies += 1
		else:
			allies += 1
	out.append("- Reittipisteitä: %d" % m.flight_nav_plan().size())
	out.append("- Viholliskoneita: %d, liittolaiskoneita: %d, kuljetuksia: %d, maakohteita/rakenteita: %d" % [enemies, allies, transports, ground])
	out.append("- PROG-lohkoja: %d, kohtauksia: %d" % [m.blocks.size(), m.scenes.size()])
	out.append("")
	out.append("## Reitti ja alueet")
	out.append("")
	out.append("| # | SPOT | Sijainti (km, itä / pohjoinen) |")
	out.append("|---:|---:|---|")
	for i in m.flight_nav_plan().size():
		var wp: Dictionary = m.flight_nav_plan()[i]
		var pos: Vector3 = wp.pos
		var spot := -1
		for s in m.spots.size():
			if m.spots[s].distance_to(pos) < 1.0:
				spot = s
				break
		out.append("| %d | %s | %.1f / %.1f |" % [i + 1, str(spot), pos.x / 1000.0, -pos.z / 1000.0])
	out.append("")
	if not m.areas.is_empty():
		out.append("| Alue | Sijainti (km) | Säde (km) |")
		out.append("|---|---|---|")
		for a in m.areas:
			out.append("| %s | %.1f / %.1f | %.1f |" % [String(a.name), a.pos.x / 1000.0, -a.pos.z / 1000.0, float(a.radius) / 1000.0])
		out.append("")
	out.append("## Osat ja roolit")
	out.append("")
	out.append("| id | Malli | Puoli | Rooli |")
	out.append("|---:|---|---:|---|")
	var dormant = m.dormant_part_indices()
	for i in m.parts.size():
		var p = m.parts[i]
		var model: String = String(p.model).get_file().get_basename().to_upper()
		var kind := _kind(model)
		var role := "vihollinen" if p.side != side else "liittolainen"
		if p.id == m.player_id:
			role = "pelaaja"
		elif kind == "kuljetus":
			role = "kuljetuskone / saatettava"
		elif kind == "maakohde":
			role = "maakohde / rakenne"
		if i in dormant:
			role += " (herää myöhemmin)"
		out.append("| %d | %s | %d | %s |" % [p.id, String(p.model).get_file().get_basename(), p.side, role])
	out.append("")
	out.append("## Tapahtumaketju, onnistuminen ja riskit")
	out.append("")
	var exits := []
	for b in m.blocks:
		for ins in b:
			if ins[0] == 0x0f and not ins[1] in exits:
				exits.append(ins[1])
	out.append("- Lopetuskoodit PROGissa: %s" % (", ".join(exits.map(func(x): return str(x))) if not exits.is_empty() else "ei näy suoraan"))
	out.append("- Avoimet/osittain avoimet opkoodit: %s" % (", ".join(open_ops) if not open_ops.is_empty() else "ei tiedossa"))
	out.append("- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.")
	out.append("")
	var f := FileAccess.open(dir + "/" + tag + ".md", FileAccess.WRITE)
	f.store_string("\n".join(out))
	f.close()


## Rough structural classification by original model name. Used only for the
## summary tables; the game itself uses the original IFF side/part data.
func _kind(model: String) -> String:
	var n := model.replace("-", "").replace("_", "").to_upper()
	for t in TRANSPORTS:
		if n.begins_with(t) or ("CARGO" in n):
			return "kuljetus"
	for j in JETS:
		if j in n:
			return "hävittäjä"
	return "maakohde"
