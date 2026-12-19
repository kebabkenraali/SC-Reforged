## Cockpit-profiilit alkuperäisen pelidatan perusteella.

## Jokainen lennettävä kone saa profiilin, joka kertoo:
## - mille CKPT-tiedostolle ohjaamo kuuluu (F16-CKPT / F22-CKPT / F22BCKPT)
## - mitkä instrumentit alkuperäinen data sisältää (FORM:INST -lohkot)
## - mitkä näyttösivut CKPT sisältää (MONI / FORM:MFDS)
## - onko alkuperäisellä 3D-pitillä (FORM:REAL → OBJS)

## F-16-CKPT.IFF (FORM:INST): RAWS (tutka), ALTI (korkeus), AIRS (nopeus), MWRN (ohjusvaroitus)
## F-22-CKPT.IFF (FORM:INST):  RAWS (tutka), MWRN (ohjusvaroitus) — EI ALTI, EI AIRS
## MONI/FORM:MFDS-sivut (COMM, AARD, AGRD, GCAM, WEAP, DAMG) ovat molemmilla koneilla;
## ne eivät ole FORM:INST:n osia ja siksi oma "screens"-kenttä.

extends RefCounted

const COCKPIT_DATA := [
	# F-16: täysi sarja alkuperäisiä instrumenteita (RAWS/ALTI/SPEED/MWRN/MFDs/ADI)
	# + COMM: the ICP/UFC keypad area under the HUD (libRealSpace renders the
	# radio messages there; the screenshot shows it as the middle panel).
	["F-16DES", "OBJECTS/F16-CKPT.IFF", "OBJECTS/F16PITXP.IFF",
		["raws", "alti", "speed", "mwarn", "adi", "mfd_l", "mfd_r", "stores", "comm"],
		["mfd_l", "mfd_r", "comm"]],
	["F-16GRAY", "OBJECTS/F16-CKPT.IFF", "OBJECTS/F16PITXP.IFF",
		["raws", "alti", "speed", "mwarn", "adi", "mfd_l", "mfd_r", "stores", "comm"],
		["mfd_l", "mfd_r", "comm"]],
	["F-16", "OBJECTS/F16-CKPT.IFF", "OBJECTS/F16PITXP.IFF",
		["raws", "alti", "speed", "mwarn", "adi", "mfd_l", "mfd_r", "stores", "comm"],
		["mfd_l", "mfd_r", "comm"]],
	["F16", "OBJECTS/F16-CKPT.IFF", "OBJECTS/F16PITXP.IFF",
		["raws", "alti", "speed", "mwarn", "adi", "mfd_l", "mfd_r", "stores", "comm"],
		["mfd_l", "mfd_r", "comm"]],
	# F-22: FORM:INST:ssä vain RAWS ja MWRN, mutta MONI/MFDS-sivut ovat samat
	# kuin F-16:lla (MONI SHAP on tavu-identtinen) -> näytöt mukana.
	["F-22", "OBJECTS/F22-CKPT.IFF", "OBJECTS/F22PIT.IFF", ["raws", "mwarn"],
		["mfd_l", "mfd_r", "comm"]],
	["F22", "OBJECTS/F22-CKPT.IFF", "OBJECTS/F22PIT.IFF", ["raws", "mwarn"],
		["mfd_l", "mfd_r", "comm"]],
	["F-22B", "OBJECTS/F22BCKPT.IFF", "OBJECTS/F22PIT.IFF", ["raws", "mwarn"],
		["mfd_l", "mfd_r", "comm"]],
	["F22B", "OBJECTS/F22BCKPT.IFF", "OBJECTS/F22PIT.IFF", ["raws", "mwarn"],
		["mfd_l", "mfd_r", "comm"]],
]

func _init() -> void:
	pass

## Instrument layout family: the original F-22 cockpit (f22Layout in
## libRealSpace) places its RWR nearly centred and closer to the eye, while
## the F-16 uses f16Layout. Derived from the profile name.
static func _layout_for(aircraft: String) -> String:
	var n := aircraft.to_upper()
	return "f22" if n.begins_with("F22") or n.begins_with("F-22") else "f16"


static func get_profile_static(aircraft_name: String) -> Dictionary:
	var key := aircraft_name.to_upper()
	for entry in COCKPIT_DATA:
		if entry[0].to_upper() == key:
			return {"ckpt": entry[1], "pit": entry[2], "instruments": entry[3],
				"screens": entry[4] if entry.size() > 4 else entry[3],
				"layout": _layout_for(entry[0])}
	# Normalisoitu haku: poista des/gray/gra/def/early -liitteet
	var norm := key.replace("-", "").replace("_", "")
	for suffix in ["DES", "GRAY", "GRA", "DEF", "EARLY"]:
		if norm.ends_with(suffix):
			norm = norm.substr(0, norm.length() - suffix.length())
			break
	for entry in COCKPIT_DATA:
		var nk: String = entry[0].to_upper().replace("-", "").replace("_", "")
		if nk == norm:
			return {"ckpt": entry[1], "pit": entry[2], "instruments": entry[3],
				"screens": entry[4] if entry.size() > 4 else entry[3],
				"layout": _layout_for(entry[0])}
	return {}