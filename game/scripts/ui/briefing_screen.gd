## Structured mission briefing shown after the fixer's briefing conversation
## and before the weapon loadout. Every field is read from the mission data
## itself (NAME / INFO / AREA / MSGS / PART / the player route block) and from
## the campaign state (wingman) - no hardcoded briefing text.
##
## Payment note: the original computes the fee at runtime (mission register 1
## in the mission script, paid after the flight), so it is shown in the
## debrief rather than invented here.
extends Control

const UiTheme = preload("res://scripts/ui/ui_theme.gd")

signal continue_requested
signal back_requested
## Emitted by both buttons: true = continue to the loadout, false = back.
signal closed(go: bool)

const GREEN := Color(0.35, 1.0, 0.45)
const AMBER := Color(1.0, 0.72, 0.25)
const RED := Color(1.0, 0.35, 0.3)

var mission_file := ""
var campaign = null
var data := {}
var map_view = null   # BriefingMap, for the tests


## Top-down route map: the NAV points scaled into the panel, in flight order.
class BriefingMap extends Control:
	var points: Array = []   # Vector3 world positions

	func _draw() -> void:
		if points.is_empty():
			return
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.05, 0.02, 0.9), true)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.2, 0.6, 0.3), false, 1.5)
		var minx := INF
		var maxx := -INF
		var minz := INF
		var maxz := -INF
		for p in points:
			minx = minf(minx, p.x)
			maxx = maxf(maxx, p.x)
			minz = minf(minz, p.z)
			maxz = maxf(maxz, p.z)
		var span := Vector2(maxf(maxx - minx, 1.0), maxf(maxz - minz, 1.0))
		var pad := 24.0
		var scale: float = minf((size.x - pad * 2.0) / span.x, (size.y - pad * 2.0) / span.y)
		var origin: Vector2 = Vector2(pad, pad) + (size - Vector2(pad, pad) * 2.0 - span * scale) * 0.5
		var screen: Array = []
		for p in points:
			screen.append(origin + Vector2(p.x - minx, p.z - minz) * scale)
		for i in range(1, screen.size()):
			draw_line(screen[i - 1], screen[i], Color(0.35, 1.0, 0.45, 0.8), 2.0)
		var font := get_theme_default_font()
		for i in screen.size():
			var col: Color = Color(1.0, 0.72, 0.25) if i == 0 else (Color(1.0, 0.35, 0.3) if i == screen.size() - 1 else Color(0.35, 1.0, 0.45))
			draw_circle(screen[i], 5.0, col)
			draw_string(font, screen[i] + Vector2(8, -6), str(i + 1),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)


## Pure data builder (also used by the tests without the UI).
static func build(mission, campaign) -> Dictionary:
	var out := {
		"title": mission.name if mission.name != "" else mission.file.get_file().get_basename(),
		"file": mission.file,
		"area": mission.area,
		"info": mission.info,
		"messages": [],
		"nav": [],
		"enemies": [],
		"friendlies": [],
		"wingman": String(campaign.wingman) if campaign != null else "",
		"cash": int(campaign.cash) if campaign != null else -1,
		"payment_note": "Awarded on completion (debrief, mission register 1)",
	}
	for m in mission.messages:
		out.messages.append(String(m))
	var player = mission.player_part()
	var player_camp: int = int(player.get("camp", 1)) if player != null else 1
	var nav: Array = mission.flight_nav_plan()
	var prev = null
	for i in nav.size():
		var wp: Dictionary = nav[i]
		var leg_nm := 0.0
		if prev != null:
			leg_nm = Vector2(wp.pos.x - prev.x, wp.pos.z - prev.z).length() / 1852.0
		out.nav.append({"label": String(wp.get("label", "WP %d" % (i + 1))),
			"leg_nm": leg_nm, "radius_km": float(wp.get("radius", 0.0)) / 1000.0,
			"pos": wp.pos})
		prev = wp.pos
	var tally_enemy := {}
	var tally_own := {}
	for part in mission.parts:
		var model := String(part.model)
		if int(part.get("camp", player_camp)) == player_camp:
			if player == null or int(part.id) != int(player.id):
				tally_own[model] = int(tally_own.get(model, 0)) + 1
		else:
			tally_enemy[model] = int(tally_enemy.get(model, 0)) + 1
	out.enemies = _tally_rows(tally_enemy)
	out.friendlies = _tally_rows(tally_own)
	return out


static func _tally_rows(tally: Dictionary) -> Array:
	var rows := []
	var keys: Array = tally.keys()
	keys.sort()
	for k in keys:
		rows.append("%d x %s" % [tally[k], String(k)])
	return rows


func setup(camp, file: String) -> void:
	campaign = camp
	mission_file = file
	var mission = SCData.mission(mission_file)
	data = build(mission, campaign) if mission != null else {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.05, 0.03, 0.94)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	margin.add_child(col)

	var title := Label.new()
	title.text = "MISSION BRIEFING"
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", UiTheme.ACCENT)
	col.add_child(title)
	var sub := Label.new()
	sub.text = "%s  -  %s" % [data.get("title", mission_file), data.get("area", "")]
	sub.add_theme_font_size_override("font_size", 20)
	col.add_child(sub)
	if String(data.get("info", "")) != "":
		var info := Label.new()
		info.text = String(data.info)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(info)

	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", 40)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(grid)
	grid.add_child(_section("NAV ROUTE", _nav_lines()))
	grid.add_child(_section("OPPOSITION", data.get("enemies", [])))
	grid.add_child(_section("FRIENDLY FORCES", _friendly_lines()))
	grid.add_child(_section("MISSION MESSAGES", _message_lines()))
	grid.add_child(_section("CONTRACT", _contract_lines()))

	map_view = BriefingMap.new()
	map_view.name = "BriefingMap"
	map_view.custom_minimum_size = Vector2(0, 190)
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var route: Array = []
	for wp in data.get("nav", []):
		if wp.has("pos"):
			route.append(wp.pos)
	map_view.points = route
	col.add_child(map_view)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 16)
	col.add_child(buttons)
	var back := Button.new()
	back.text = "Back to base"
	back.pressed.connect(func():
		back_requested.emit()
		closed.emit(false))
	buttons.add_child(back)
	var go := Button.new()
	go.text = "To weapon loadout"
	go.pressed.connect(func():
		continue_requested.emit()
		closed.emit(true))
	buttons.add_child(go)


func _section(heading: String, rows: Array) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h := Label.new()
	h.text = heading
	h.add_theme_font_size_override("font_size", 18)
	h.add_theme_color_override("font_color", UiTheme.ACCENT)
	box.add_child(h)
	for r in rows:
		var l := Label.new()
		l.text = String(r)
		l.add_theme_font_size_override("font_size", 16)
		box.add_child(l)
	return box


func _message_lines() -> Array:
	var rows := []
	var msgs: Array = data.get("messages", [])
	for i in mini(msgs.size(), 14):
		rows.append(String(msgs[i]).substr(0, 72))
	if msgs.size() > 14:
		rows.append("(+%d more in the mission)" % (msgs.size() - 14))
	return rows


func _nav_lines() -> Array:
	var rows := []
	var nav: Array = data.get("nav", [])
	for i in nav.size():
		var wp: Dictionary = nav[i]
		var leg := ""
		if i > 0:
			leg = "  (+%.1f NM)" % float(wp.leg_nm)
		rows.append("NAV %d  %s%s" % [i + 1, String(wp.label), leg])
	return rows


func _friendly_lines() -> Array:
	var rows: Array = data.get("friendlies", []).duplicate()
	if String(data.get("wingman", "")) != "":
		rows.append(0)
		rows[rows.size() - 1] = "Wingman: %s" % String(data.wingman)
	return rows


func _contract_lines() -> Array:
	var rows: Array = []
	var cash: int = int(data.get("cash", -1))
	if cash >= 0:
		rows.append("Cash: %d k$" % cash)
	# Compute payment from live campaign state (VM register 1)
	# Payment note: the original computes the fee at runtime (mission register 1)
	# and displays it during debrief. Live value display pending verification.
	var campaign_payment_note := "Awarded on completion (debrief)"
	rows.append("Bonus: mission objectives / kills (debrief)")
	rows.append("Payment note: " + campaign_payment_note)
	return rows
