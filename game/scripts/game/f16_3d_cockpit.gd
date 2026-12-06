## Completely rebuilt F-16 virtual cockpit, made of clean 3D geometry.
##
## Unlike the archive pit mesh this shell is authored in one coordinate system:
## the pilot eye is the origin, aircraft forward is -Z, right is +X, up is +Y.
## Every instrument is a textured quad fed by a 2D SubViewport, so the MFD
## symbols, radar blips and gauges are crisp and always aligned with their
## bezels - also in VR, where the quads are real stereoscopic geometry.
##
## Attached to the aircraft by flight_scene.gd when --cockpit=3d is selected.

extends Node3D

const GREEN := Color(0.30, 1.00, 0.42)
const AMBER := Color(1.00, 0.72, 0.20)
const RED := Color(1.00, 0.28, 0.22)
const CYAN := Color(0.35, 0.90, 1.00)
const PANEL := Color(0.11, 0.145, 0.135)
const BEZEL := Color(0.18, 0.21, 0.20)
const CONSOLE := Color(0.09, 0.12, 0.11)
const FRAME := Color(0.110, 0.130, 0.135)
const SCREEN_BG := Color(0.004, 0.035, 0.020)
const CLEAN_VIEW_OFFSET := Vector3(0.0, -0.75, 4.0)
const CLEAN_VIEW_INSTRUMENTS := [
	"ADI", "bezel_ADI", "MFD_L", "bezel_MFD_L", "MFD_R", "bezel_MFD_R",
	"WEAPONS", "bezel_WEAPONS", "comm", "warning",
]

# --- 2D screen widgets -------------------------------------------------------

class MfdScreen extends Control:
	var kind: String = "stores"          # "stores" | "radar"
	var weapons: Array[Dictionary] = []
	var selected: String = ""
	var blips: Array[Vector2] = []
	var sweep_deg: float = 0.0
	var heading_deg: float = 0.0
	var range_nm: float = 20.0
	var altitude: int = 0
	var airspeed: int = 0
	var waypoint_name: String = ""
	var distance_nm: float = 0.0
	var bearing_deg: float = 0.0

	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_rect(Rect2(0, 0, w, h), SCREEN_BG)
		draw_rect(Rect2(2, 2, w - 4, h - 4), Color(0.03, 0.16, 0.08), false, 2.0)
		if kind == "stores":
			_draw_stores(w, h)
		elif kind == "nav":
			_draw_nav(w, h)
		else:
			_draw_radar(w, h)

	func _txt(p: Vector2, s: String, sz: int, c: Color, align: int = 0) -> void:
		draw_string(ThemeDB.fallback_font, p, s, align, -1, sz, c)

	func _draw_stores(w: float, h: float) -> void:
		_txt(Vector2(14, 30), "STORES", 26, GREEN)
		draw_line(Vector2(10, 42), Vector2(w - 10, 42), GREEN, 1.5)
		var y := 78
		for wp in weapons:
			var nm: String = str(wp.get("name", ""))
			var cnt: int = int(wp.get("count", 0))
			var sel: bool = nm == selected
			var col: Color = AMBER if sel else GREEN
			_txt(Vector2(18, y), ("> " if sel else "  ") + nm, 21, col)
			_txt(Vector2(w - 76, y), "%02d" % cnt, 21, col)
			y += 36
		if weapons.is_empty():
			_txt(Vector2(18, y), "EMPTY", 22, AMBER)
		var info_y: float = maxf(y + 28, 230.0)
		draw_line(Vector2(10, info_y - 12), Vector2(w - 10, info_y - 12), Color(0.03, 0.18, 0.09), 1.5)
		_txt(Vector2(18, info_y + 18), "ALT %5d ft" % altitude, 20, AMBER)
		_txt(Vector2(18, info_y + 48), "SPD %5d kt" % airspeed, 20, AMBER)
		_txt(Vector2(14, h - 12), "F-16 STORES MGMT", 15, Color(0.12, 0.45, 0.22))

	func _draw_radar(w: float, h: float) -> void:
		var c := Vector2(w * 0.5, h * 0.54)
		var r := minf(w, h) * 0.40
		var grid := Color(0.04, 0.26, 0.14)
		draw_arc(c, r, 0.0, TAU, 64, Color(0.06, 0.38, 0.20), 2.0)
		draw_arc(c, r * 0.66, 0.0, TAU, 64, grid, 1.0)
		draw_arc(c, r * 0.33, 0.0, TAU, 64, grid, 1.0)
		draw_line(c + Vector2(-r, 0), c + Vector2(r, 0), grid, 1.0)
		draw_line(c + Vector2(0, -r), c + Vector2(0, r), grid, 1.0)
		# sweep
		var a := deg_to_rad(sweep_deg - 90.0)
		draw_line(c, c + Vector2(cos(a), sin(a)) * r, Color(0.10, 0.60, 0.30), 2.0)
		# contacts
		for b in blips:
			var p := c + Vector2(b.x, b.y) * r
			draw_rect(Rect2(p - Vector2(3, 3), Vector2(6, 6)), RED)
			draw_rect(Rect2(p - Vector2(6, 6), Vector2(12, 12)), RED, false, 1.0)
		_txt(Vector2(12, 28), "%03d" % int(heading_deg), 24, GREEN)
		_txt(Vector2(w - 96, 28), "R %d" % int(range_nm), 20, GREEN)
		_txt(Vector2(w * 0.5 - 34, h - 16), "AIR RADAR", 17, Color(0.12, 0.45, 0.22))

	func _draw_nav(w: float, h: float) -> void:
		_txt(Vector2(14, 30), "NAV / STEER", 25, GREEN)
		draw_line(Vector2(10, 42), Vector2(w - 10, 42), GREEN, 1.5)
		# Heading tape: digits every 30 degrees, current heading in the middle.
		var mid := w * 0.5
		var hd := fposmod(heading_deg, 360.0)
		for d in [-60, -30, 0, 30, 60]:
			var val := int(fposmod(hd + float(d), 360.0))
			var x := mid + float(d) * 3.2
			_txt(Vector2(x - 18, 92), "%03d" % val, 20, GREEN if d != 0 else AMBER)
			draw_line(Vector2(x, 76), Vector2(x, 68), GREEN, 1.5)
		draw_line(Vector2(mid, 60), Vector2(mid, 118), AMBER, 2.0)
		# Bearing ring: arrow points from the nose to the next waypoint.
		var c := Vector2(mid, h * 0.60)
		var r := minf(w, h) * 0.25
		draw_arc(c, r, 0.0, TAU, 48, Color(0.06, 0.36, 0.18), 2.0)
		var a := deg_to_rad(bearing_deg - 90.0)
		draw_line(c, c + Vector2(cos(a), sin(a)) * r, AMBER, 3.0)
		draw_circle(c + Vector2(cos(a), sin(a)) * r, 4.0, AMBER)
		_txt(Vector2(14, h - 150), waypoint_name if waypoint_name != "" else "NO WP", 21, GREEN)
		_txt(Vector2(14, h - 118), "D %.1f nm   BRG %03d" % [distance_nm, int(bearing_deg)], 20, AMBER)
		_txt(Vector2(14, h - 86), "ALT %5d ft" % altitude, 20, AMBER)
		_txt(Vector2(14, h - 54), "SPD %5d kt" % airspeed, 20, AMBER)


## Weapons on the lower-left console: each store gets its own drawn icon.
class WeaponScreen extends Control:
	const Weapons := preload("res://scripts/game/weapons.gd")

	var weapons: Array[Dictionary] = []
	var selected: String = ""

	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_rect(Rect2(0, 0, w, h), SCREEN_BG)
		draw_rect(Rect2(2, 2, w - 4, h - 4), Color(0.03, 0.16, 0.08), false, 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(14, 28), "STORES / ARMAMENT",
			0, -1, 22, GREEN)
		draw_line(Vector2(10, 38), Vector2(w - 10, 38), GREEN, 1.5)
		var y := 46
		var exact := false
		for wp in weapons:
			if str(wp.get("name", "")) == selected:
				exact = true
		for wp in weapons:
			var nm: String = str(wp.get("name", ""))
			var cnt: int = int(wp.get("count", 0))
			var is_selected: bool = nm == selected if exact else Weapons.mode_of(nm) == selected
			var col: Color = AMBER if is_selected else GREEN
			_icon(Vector2(34, y + 12), nm, col, cnt > 0)
			draw_string(ThemeDB.fallback_font, Vector2(66, y + 18), nm,
				0, -1, 19, col)
			draw_string(ThemeDB.fallback_font, Vector2(w - 60, y + 18), "%02d" % cnt,
				0, -1, 21, col)
			y += 44

	func _icon(c: Vector2, name: String, col: Color, available: bool) -> void:
		var c2: Color = col if available else Color(0.25, 0.30, 0.26)
		var n := name.to_upper()
		if n.contains("MK82") or n.contains("BOMB"):
			# Bomb: rounded body + tail fins.
			draw_rect(Rect2(c.x - 9, c.y - 4, 16, 9), c2)
			draw_arc(c + Vector2(7, 0), 5, -PI * 0.5, PI * 0.5, 12, c2, 2.0)
			draw_line(c + Vector2(-9, -4), c + Vector2(-14, -8), c2, 2.0)
			draw_line(c + Vector2(-9, 4), c + Vector2(-14, 8), c2, 2.0)
			return
		# Missiles: slender body, seeker nose and tail fins. Maverick is fatter.
		var fat: bool = n.contains("AGM") or n.contains("MAV")
		var half_h := 4.0 if fat else 2.5
		draw_rect(Rect2(c.x - 14, c.y - half_h, 26, half_h * 2.0), c2)
		draw_circle(c + Vector2(12, 0), half_h, c2)
		draw_line(c + Vector2(-14, -half_h), c + Vector2(-18, -half_h - 4), c2, 2.0)
		draw_line(c + Vector2(-14, half_h), c + Vector2(-18, half_h + 4), c2, 2.0)
		if n.contains("AMRAAM"):
			draw_line(c + Vector2(0, -half_h), c + Vector2(-3, -half_h - 4), c2, 2.0)
			draw_line(c + Vector2(0, half_h), c + Vector2(-3, half_h + 4), c2, 2.0)


class AdiScreen extends Control:
	var pitch_deg: float = 0.0
	var roll_deg: float = 0.0

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.45
		draw_rect(Rect2(0, 0, size.x, size.y), Color(0.01, 0.02, 0.02))
		# Rotating attitude ball around the centre.
		draw_set_transform(c, deg_to_rad(-roll_deg), Vector2.ONE)
		var off := clampf(-pitch_deg * 3.2, -r * 1.4, r * 1.4)
		draw_rect(Rect2(-r * 2, -r * 2, r * 4, r * 2 + off), Color(0.10, 0.34, 0.60))
		draw_rect(Rect2(-r * 2, off, r * 4, r * 2 - off), Color(0.40, 0.24, 0.12))
		draw_line(Vector2(-r, off), Vector2(r, off), Color.WHITE, 2.0)
		for i in [-2, -1, 1, 2]:
			var y := off + float(i) * r * 0.42
			var w := r * 0.34 if absf(i) == 1 else r * 0.22
			draw_line(Vector2(-w, y), Vector2(-w * 0.25, y), Color.WHITE, 1.5)
			draw_line(Vector2(w * 0.25, y), Vector2(w, y), Color.WHITE, 1.5)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Fixed aircraft symbol.
		draw_line(c + Vector2(-r * 0.48, 0), c + Vector2(-r * 0.12, 0), AMBER, 4.0)
		draw_line(c + Vector2(r * 0.12, 0), c + Vector2(r * 0.48, 0), AMBER, 4.0)
		draw_circle(c, 3.0, AMBER)
		# Bezel.
		draw_arc(c, r, 0.0, TAU, 64, Color(0.55, 0.60, 0.58), 3.0)


# --- cockpit state -----------------------------------------------------------

var scene = null
var eye: Vector3 = Vector3.ZERO
var body: Node3D = null
var t := 0.0

var mfd_l_vp: SubViewport = null
var mfd_r_vp: SubViewport = null
var mfd_l_ui: MfdScreen = null
var mfd_r_ui: MfdScreen = null
var adi_vp: SubViewport = null
var adi_ui: AdiScreen = null
var wpn_vp: SubViewport = null
var wpn_ui: WeaponScreen = null
var comm_label: Label3D = null
var warn_label: Label3D = null

var hud_viewport: SubViewport = null
var hud_quad: MeshInstance3D = null
var hud_node: Control = null
var hud_home: Node = null
var _cockpit_view_visible := true
var _clean_view_visible := false
var _instrument_positions: Dictionary = {}


func setup(host_scene, seat: Vector3) -> void:
	scene = host_scene
	eye = seat
	body = get_parent()
	_build_shell()
	_build_instruments()
	for child in get_children():
		if child is Node3D and child.name in CLEAN_VIEW_INSTRUMENTS:
			_instrument_positions[child] = child.position


func _p(x: float, y: float, z: float) -> Vector3:
	return eye + Vector3(x, y, z)


func _solid(color: Color, alpha := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if alpha:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.render_priority = 10
	return m


func _box(name: String, pos: Vector3, sz: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = sz
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = _solid(color)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _screen(name: String, pos: Vector3, sz: Vector2, tex: Texture2D, prio := 50) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = sz
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = q
	mi.position = pos
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = tex
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = true
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.render_priority = prio
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _solid_quad(name: String, pos: Vector3, sz: Vector2, color: Color) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = sz
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = q
	mi.position = pos
	mi.material_override = _solid(color, true)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _backdrop(name: String, pos: Vector3, sz: Vector2, color: Color) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = sz
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = q
	mi.position = pos
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = true
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.render_priority = 5
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _make_vp(name: String, sz: Vector2i) -> SubViewport:
	var vp := SubViewport.new()
	vp.name = name
	vp.size = sz
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	return vp


func _build_shell() -> void:
	# Main front panel, glareshield and lower knee board.
	_box("main_panel", _p(0, -7.0, -9.0), Vector3(13.0, 14.0, 0.35), PANEL)
	# Backdrop that ignores depth so it always hides the outside world in the
	# lower half of the view. Priority 5 keeps it BEHIND every live instrument.
	_backdrop("lower_mask", _p(0, -9.75, -9.5), Vector2(40.0, 20.5), CONSOLE)
	_box("glareshield", _p(0, 1.2, -9.4), Vector3(13.2, 0.55, 2.2), PANEL)
	_box("glare_lip", _p(0, 0.88, -10.45), Vector3(13.2, 0.22, 0.35), BEZEL)
	_box("lower_rail", _p(0, -7.8, -8.6), Vector3(13.0, 0.5, 1.4), CONSOLE)
	# Cockpit floor: blocks the outside world below the panel in cockpit view.
	_box("floor", _p(0, -3.4, -7.2), Vector3(18.0, 0.3, 4.0), CONSOLE)

	# Angled side consoles give real parallax when the pilot moves their head.
	for s in [-1, 1]:
		var x: float = 6.9 * float(s)
		_box("console_%s" % s, _p(x, -6.0, -6.6), Vector3(2.4, 12.0, 4.6), CONSOLE)
		_box("console_top_%s" % s, _p(x - 0.45 * s, -1.2, -6.4), Vector3(1.7, 0.25, 4.2), BEZEL)
		# knee board
		_box("knee_%s" % s, _p(2.6 * s, -7.0, -6.2), Vector3(2.6, 0.18, 2.2), FRAME)

	# Canopy bow and side rails, seen against the sky.
	_box("canopy_bow", _p(0, 4.6, -11.0), Vector3(13.6, 0.30, 0.30), FRAME)
	for s in [-1, 1]:
		_box("canopy_rail_%s" % s, _p(6.8 * s, 2.1, -8.5), Vector3(0.28, 5.2, 0.30), FRAME)

	# Control stick and throttle grips (static, but give scale/depth cues).
	_box("stick", _p(-3.9, -6.4, -5.4), Vector3(0.35, 1.8, 0.35), FRAME)
	_box("throttle", _p(4.1, -5.6, -5.2), Vector3(0.40, 1.1, 1.6), FRAME)


func _build_instruments() -> void:
	# --- ADI (attitude indicator) ---------------------------------------------
	adi_vp = _make_vp("ADI_FB", Vector2i(384, 384))
	adi_ui = AdiScreen.new()
	adi_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	adi_vp.add_child(adi_ui)
	_screen("ADI", _p(0, -2.6, -8.76), Vector2(3.5, 3.5), adi_vp.get_texture())
	_bezel("bezel_ADI", _p(0, -2.6, -8.80), Vector2(3.9, 3.9))

	# --- MFDs ----------------------------------------------------------------
	mfd_l_vp = _make_vp("MFD_L_FB", Vector2i(512, 512))
	mfd_l_ui = MfdScreen.new()
	mfd_l_ui.kind = "radar"
	mfd_l_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mfd_l_vp.add_child(mfd_l_ui)
	_screen("MFD_L", _p(-4.2, -2.6, -8.76), Vector2(4.3, 4.3), mfd_l_vp.get_texture())
	_bezel("bezel_MFD_L", _p(-4.2, -2.6, -8.80), Vector2(4.4, 4.4))

	mfd_r_vp = _make_vp("MFD_R_FB", Vector2i(512, 512))
	mfd_r_ui = MfdScreen.new()
	mfd_r_ui.kind = "nav"
	mfd_r_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mfd_r_vp.add_child(mfd_r_ui)
	_screen("MFD_R", _p(4.2, -2.6, -8.76), Vector2(4.3, 4.3), mfd_r_vp.get_texture())
	_bezel("bezel_MFD_R", _p(4.2, -2.6, -8.80), Vector2(4.4, 4.4))

	# --- armament panel on the lower-left console ---------------------------
	wpn_vp = _make_vp("WEAPONS_FB", Vector2i(512, 256))
	wpn_ui = WeaponScreen.new()
	wpn_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wpn_vp.add_child(wpn_ui)
	_screen("WEAPONS", _p(-6.4, -5.45, -8.70), Vector2(4.0, 2.0), wpn_vp.get_texture(), 60)
	_bezel("bezel_WEAPONS", _p(-6.4, -5.45, -8.74), Vector2(4.3, 2.3))

	# --- text readouts -------------------------------------------------------
	comm_label = _label("comm", _p(0, -6.7, -8.70), "", 22, GREEN)
	warn_label = _label("warning", _p(0, 0.1, -8.70), "", 28, AMBER)


func _bezel(name: String, pos: Vector3, sz: Vector2) -> void:
	_solid_quad(name, pos, sz, BEZEL)


func _label(name: String, pos: Vector3, text: String, size: int, color: Color) -> Label3D:
	var l := Label3D.new()
	l.name = name
	l.text = text
	l.font_size = size
	l.pixel_size = 0.012
	l.modulate = color
	l.no_depth_test = true
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = pos
	add_child(l)
	return l


## Mirror of cockpit_instruments.gd: render the game HUD into a framebuffer and
## map it to a quad that lives in the aircraft's cockpit space.
func attach_hud(hud: Control, home: Node) -> void:
	if hud == null:
		return
	hud_node = hud
	hud_home = home
	hud_viewport = SubViewport.new()
	hud_viewport.name = "HUDFramebuffer"
	hud_viewport.size = Vector2i(1600, 900)
	hud_viewport.transparent_bg = true
	hud_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(hud_viewport)
	var q := QuadMesh.new()
	q.size = Vector2(10.5, 10.5 * 900.0 / 1600.0)
	hud_quad = MeshInstance3D.new()
	hud_quad.name = "HUDGlass"
	hud_quad.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = hud_viewport.get_texture()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.no_depth_test = true
	m.render_priority = 80
	hud_quad.material_override = m
	hud_quad.position = _p(0, 2.1, -10.1)
	body.add_child(hud_quad)


func set_camera_view(cockpit_view: bool, clean_view: bool) -> void:
	if _cockpit_view_visible == cockpit_view and _clean_view_visible == clean_view:
		return
	_cockpit_view_visible = cockpit_view
	_clean_view_visible = clean_view
	for child in get_children():
		if child == hud_viewport:
			continue
		if child is Node3D or child is CanvasItem:
			if child.name == "CockpitWindows":
				child.visible = cockpit_view
			elif child.name in CLEAN_VIEW_INSTRUMENTS:
				child.visible = cockpit_view or clean_view
				if child is Node3D and _instrument_positions.has(child):
					child.position = _instrument_positions[child] + (CLEAN_VIEW_OFFSET if clean_view else Vector3.ZERO)
			else:
				child.visible = cockpit_view


func set_cockpit_view(enabled: bool) -> void:
	set_camera_view(enabled, false)


func _process(dt: float) -> void:
	t += dt
	# The HUD glass hangs off the aircraft body, not this node: in a chase view
	# the cockpit is hidden but the quad would otherwise float ahead of the jet.
	if hud_node != null and hud_viewport != null and scene != null:
		var seat_view: bool = scene.rig.mode in [1, 2]
		var composition_hud: bool = scene.vr_active and not scene.sbs_mode
		var want: Node = hud_viewport if seat_view and not composition_hud else hud_home
		if want != null and hud_node.get_parent() != want:
			hud_node.reparent(want)
		if hud_quad != null:
			hud_quad.visible = seat_view and not composition_hud
	if scene == null or scene.player == null or not visible:
		return
	var p = scene.player
	var b: Basis = p.global_transform.basis
	var forward := -b.z
	var pitch := rad_to_deg(asin(clampf(forward.y, -1.0, 1.0)))
	var roll := rad_to_deg(atan2(b.x.y, b.y.y))

	# ADI: roll the ball, slide the horizon with the flight path.
	adi_ui.pitch_deg = pitch
	adi_ui.roll_deg = roll
	adi_ui.queue_redraw()

	var alt_ft := int(p.global_position.y * 3.28084)
	var spd_kt := int(p.speed() * 1.94384)

	# Right MFD: navigation page; the left MFD is the radar circle.
	var heading := fposmod(rad_to_deg(atan2(-b.z.x, b.z.z)), 360.0)
	mfd_r_ui.heading_deg = heading
	mfd_r_ui.altitude = alt_ft
	mfd_r_ui.airspeed = spd_kt
	if scene.mission != null and scene.nav_index < scene.waypoints.size():
		var wp = scene.waypoints[scene.nav_index]
		var to_wp: Vector3 = wp.pos - p.global_position
		mfd_r_ui.waypoint_name = String(wp.name)
		mfd_r_ui.distance_nm = Vector2(to_wp.x, to_wp.z).length() / 1852.0
		var hw := fposmod(rad_to_deg(atan2(-to_wp.x, -to_wp.z)), 360.0)
		mfd_r_ui.bearing_deg = fposmod(hw - heading, 360.0)
	else:
		mfd_r_ui.waypoint_name = ""
		mfd_r_ui.distance_nm = 0.0
		mfd_r_ui.bearing_deg = 0.0
	mfd_r_ui.queue_redraw()

	# Armament panel on the lower-left console, with per-store icons.
	var stores: Array[Dictionary] = []
	for key in p.missiles:
		var count: int = int(p.missiles[key])
		if count > 0:
			stores.append({"name": String(key), "count": count})
	wpn_ui.weapons = stores
	var store_selection := ""
	if scene.get("selected_weapon") != null:
		store_selection = String(scene.get("selected_weapon"))
	wpn_ui.selected = store_selection if store_selection != "" else String(scene.get("weapon_mode"))
	wpn_ui.queue_redraw()

	# Radar MFD: contacts relative to the aircraft heading.
	var fwd := Vector3(-b.z.x, 0, -b.z.z).normalized()
	var right := fwd.cross(Vector3.UP)
	var contacts: Array[Vector2] = []
	for group in [scene.enemies, scene.allies]:
		for e in group:
			if e == null or not e.alive or e == p:
				continue
			if e.has_meta("nav_visible") and not e.get_meta("nav_visible"):
				continue
			var rel: Vector3 = e.global_position - p.global_position
			if rel.dot(fwd) <= 0.0 or rel.length() > 20000.0:
				continue
			contacts.append(Vector2(rel.dot(right) / 20000.0,
				-rel.dot(fwd) / 20000.0))
	mfd_l_ui.blips = contacts
	mfd_l_ui.heading_deg = fposmod(rad_to_deg(atan2(-b.z.x, b.z.z)), 360.0)
	mfd_l_ui.sweep_deg = fposmod(t * 90.0, 360.0)
	mfd_l_ui.queue_redraw()

	# Message / warning strip on the glareshield.
	if scene.hud != null and scene.hud._msg_time > 0.0:
		comm_label.text = scene.hud._msg
	else:
		comm_label.text = ""
	warn_label.text = ""
	if scene.missiles_in_flight.any(func(m): return m != null and m.alive and m.target == p):
		warn_label.text = "MISSILE"
	elif not p.on_ground and p.global_position.y < 500.0:
		warn_label.text = "PULL UP"
