## Resolution-independent vector HUD: heading tape, speed/altitude boxes,
## pitch ladder (cockpit view), flight path marker, target boxes and status.
extends Control

const GREEN := Color(0.35, 1.0, 0.45, 0.9)
const AMBER := Color(1.0, 0.7, 0.25, 0.95)
const RED := Color(1.0, 0.25, 0.2, 0.95)
const BLACK_OUTLINE := Color(0.0, 0.0, 0.0, 0.96)
const MS_TO_KTS := 1.94384
const WEAPONS := preload("res://scripts/game/weapons.gd")
const M_TO_FT := 3.28084
const HUD_VERTICAL_LIFT := 48.0
const COCKPIT_FONT_SCALE := 1.5
const COCKPIT_OUTLINE_SCALE := 1.35

var scene
## HUD magnification toggled by F1 while in the cockpit (manual p. 51).
var zoom := 1.0
## Airspeed tape readout: false = calibrated (C), true = true airspeed (T).
var airspeed_true := false
var _msg := ""
var _msg_time := 0.0
var _msg_len := 0.0
var _cockpit_framebuffer := false
var hide_text := false   # cockpit uses 3D gauges; screen-fixed text would slide
var _bomb_release_time := 0.0   # seconds since bomb release; 0 = no bomb in flight
var _last_bomb_impact = null   # retained impact point for post-release preview (null = none)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func message(text: String, seconds := 3.0) -> void:
	_msg = text
	_msg_time = seconds
	_msg_len = seconds


## Seconds since the current message appeared (30 when none is showing), for
## the radio pacing. The old "30 - time left" made a fresh message look 26 s
## old, so chatter overwrote mission messages at once.
func last_message_age() -> float:
	return _msg_len - _msg_time if _msg_time > 0.0 else 30.0


func _process(dt: float) -> void:
	# Real time: under fast travel (time_scale 8) messages must stay readable.
	_msg_time -= dt / maxf(Engine.time_scale, 0.001)
	if scene != null and scene.rig != null:
		# Keep screen HUD hidden in external views even if reparenting order
		# leaves us inside HUDFramebuffer for one frame. `_draw()` computes
		# `in_framebuffer` separately for cockpit text rendering.
		visible = scene.rig.mode in [1, 2]
	queue_redraw()


func _draw() -> void:
	if scene == null or scene.player == null or size.y < 100.0:
		return
	var in_framebuffer: bool = get_parent() != null and get_parent().name == "HUDFramebuffer"
	_cockpit_framebuffer = in_framebuffer
	if scene.rig == null or scene.rig.mode not in [1, 2]:
		return
	var p = scene.player
	var cam: Camera3D = scene.rig.camera
	var sz := size
	var c := sz * 0.5
	var u := sz.y / 1080.0 * zoom   # scale unit (F1 zooms the HUD)
	var font := get_theme_default_font()
	var fs := _font_size(sz.y, in_framebuffer)
	var b: Basis = p.global_transform.basis
	var in_range := false
	# The cockpit HUD framebuffer is the aircraft-attached HUD: draw its text.
	# A plain screen-space overlay in cockpit view would slide with the head.
	hide_text = scene.rig.mode in [1, 2] and not scene.vr_active and not in_framebuffer

	# Heading tape — along the BOTTOM of the HUD (original manual p. 59).
	var heading := fposmod(rad_to_deg(atan2(-b.z.x, b.z.z)), 360.0)
	var tape_y := sz.y - (72.0 + HUD_VERTICAL_LIFT) * u
	draw_line(Vector2(c.x - 240 * u, tape_y), Vector2(c.x + 240 * u, tape_y), GREEN, 2.0)
	for d in range(-30, 31, 5):
		var hd := fposmod(roundf(heading / 5.0) * 5.0 + d, 360.0)
		var off := (hd - heading)
		if off > 180: off -= 360
		if off < -180: off += 360
		var x := c.x + off * 7.0 * u
		if absf(off) > 32: continue
		var major := int(hd) % 10 == 0
		draw_line(Vector2(x, tape_y), Vector2(x, tape_y - (14 if major else 7) * u), GREEN, 2.0)
		if major:
			_text(font, "%03d" % int(hd), Vector2(x, tape_y - 22 * u), fs * 0.8, GREEN)
	# Stationary caret marks the current heading (the waypoint caret is drawn
	# later, just above the tape).
	draw_colored_polygon(PackedVector2Array([Vector2(c.x, tape_y + 10 * u),
		Vector2(c.x - 8 * u, tape_y - 4 * u), Vector2(c.x + 8 * u, tape_y - 4 * u)]), AMBER)
	# Waypoint direction is drawn as a steering caret later in `_draw()`.

	# Airspeed (left) and altitude (right) vertical tapes, manual p. 57-59.
	var tas: float = p.speed() * MS_TO_KTS
	# T/C (manual p. 58): calibrated airspeed is TAS corrected for density.
	var kts: float = tas if airspeed_true else tas * sqrt(p.air_density() / 1.225)
	var alt_ft: float = p.global_position.y * M_TO_FT
	var agl_ft: float = (p.global_position.y - (scene.terrain.height_at(p.global_position.x, p.global_position.z) if scene.terrain else 0.0)) * M_TO_FT
	var half_tape := 250.0 * u
	var tape_top := c.y - half_tape
	var tape_bot := c.y + half_tape
	var spd_x := c.x - 360.0 * u
	var alt_x := c.x + 360.0 * u
	var kts_per_px := 150.0 / half_tape
	var ft_per_px := 1500.0 / half_tape

	# Airspeed: ticks every 10 kt, labels every 50 kt (tens, e.g. "35" = 350).
	draw_line(Vector2(spd_x, tape_top), Vector2(spd_x, tape_bot), GREEN, 2.0)
	var first_kt := int(floorf((kts - 150.0) / 10.0)) * 10
	for kt in range(first_kt, int(kts + 150.0), 10):
		if kt < 0: continue
		var y := c.y + (kts - float(kt)) / kts_per_px
		if y < tape_top or y > tape_bot: continue
		var major := kt % 50 == 0
		draw_line(Vector2(spd_x - (14 if major else 7) * u, y), Vector2(spd_x, y), GREEN, 2.0)
		if major:
			_right(font, "%02d" % (kt / 10), Vector2(spd_x - 12 * u, y + 6 * u), fs * 0.7, GREEN)
	draw_line(Vector2(spd_x - 30 * u, c.y), Vector2(spd_x + 8 * u, c.y), AMBER, 3.0)
	_text(font, "T" if airspeed_true else "C", Vector2(spd_x - 22 * u, c.y - 18 * u), fs * 0.7, AMBER)
	_text(font, "M%.2f" % (p.speed() / 340.0), Vector2(spd_x, tape_bot + 32 * u), fs * 0.9, GREEN)
	# Throttle position in the original's notation (manual p. 58: MIL 1 ... AFT 5),
	# with AB lit in afterburner.
	_text(font, "THR %d%s" % [1 + int(roundf(p.throttle * 4.0)), " AB" if p.afterburner else ""],
		Vector2(spd_x, tape_bot + 56 * u), fs * 0.7, AMBER if p.afterburner else GREEN)

	# Altitude: ticks every 100 ft, labels every 500 ft ("55" = 5,500 ft).
	draw_line(Vector2(alt_x, tape_top), Vector2(alt_x, tape_bot), GREEN, 2.0)
	var first_ft := int(floorf((alt_ft - 1500.0) / 100.0)) * 100
	for ft in range(first_ft, int(alt_ft + 1500.0), 100):
		var y := c.y + (alt_ft - float(ft)) / ft_per_px
		if y < tape_top or y > tape_bot: continue
		var major := ft % 500 == 0
		draw_line(Vector2(alt_x, y), Vector2(alt_x + (14 if major else 7) * u, y), GREEN, 2.0)
		if major and not hide_text:
			_draw_outlined_string(font, Vector2(alt_x + 16 * u, y + 6 * u), "%02d" % (ft / 100),
				HORIZONTAL_ALIGNMENT_LEFT, int(fs * 0.7), GREEN, 1.4 * u)
	# Long dash = altitude above sea level; caret (>) = altitude above terrain.
	draw_line(Vector2(alt_x - 8 * u, c.y), Vector2(alt_x + 30 * u, c.y), AMBER, 3.0)
	var ground_ft := alt_ft - agl_ft
	var caret_y := clampf(c.y + (alt_ft - ground_ft) / ft_per_px, tape_top, tape_bot)
	draw_colored_polygon(PackedVector2Array([Vector2(alt_x - 8 * u, caret_y),
		Vector2(alt_x - 22 * u, caret_y - 8 * u), Vector2(alt_x - 22 * u, caret_y + 8 * u)]), GREEN)
	# Exact ALT/KTS readouts beside the moving tapes: these remain legible on
	# the HUD glass without replacing the cockpit's mechanical/3D instruments.
	# In the cockpit framebuffer the analog gauges carry the digital value
	# inside the dial instead (screen-space boxes landed outside them).
	if not in_framebuffer:
		var readouts: Dictionary = _readout_rects(sz)
		var digital_values: Dictionary = _readout_values(kts, alt_ft)
		_readout_box(font, readouts.kts, digital_values.kts, fs, u)
		_readout_box(font, readouts.alt, digital_values.alt, fs, u)
	# Distance to waypoint, nautical miles, just below the altitude tape.
	var d_nm := 0.0
	if scene.mission != null and scene.nav_index < scene.waypoints.size():
		var wpos: Vector3 = scene.waypoints[scene.nav_index].pos
		d_nm = Vector2(wpos.x - p.global_position.x, wpos.z - p.global_position.z).length() / 1852.0
	_text(font, "D %.1f" % d_nm, Vector2(alt_x, tape_bot + 32 * u), fs * 0.9, GREEN)

	# Flight path marker and pitch ladder (cockpit only, where it is conformal)
	if scene.rig.mode == 1 or scene.rig.mode == 2:
		_ladder(cam, p, u, font)
	var fpm_world: Vector3 = p.global_position + p.velocity.normalized() * 500.0
	if p.speed() > 10.0 and not cam.is_position_behind(fpm_world):
		var s := cam.unproject_position(fpm_world)
		draw_arc(s, 9 * u, 0, TAU, 20, GREEN, 2.0)
		draw_line(s + Vector2(9, 0) * u, s + Vector2(22, 0) * u, GREEN, 2.0)
		draw_line(s - Vector2(9, 0) * u, s - Vector2(22, 0) * u, GREEN, 2.0)
		draw_line(s - Vector2(0, 9) * u, s - Vector2(0, 18) * u, GREEN, 2.0)
	# Gun cross
	var gun: Vector3 = p.global_position - b.z * 900.0
	if not cam.is_position_behind(gun):
		var g := cam.unproject_position(gun)
		draw_line(g - Vector2(10, 0) * u, g + Vector2(10, 0) * u, AMBER, 2.0)
		draw_line(g - Vector2(0, 10) * u, g + Vector2(0, 10) * u, AMBER, 2.0)

	# Target boxes with range - enemies (FOE, red). Standby ships (briefed
	# raiders that have not been called in yet) are not shown - they have
	# not "appeared" in the scenario yet.
	for e in scene.enemies:
		if not e.alive or e.get("standby"):
			continue
		var wp: Vector3 = e.global_position
		var dist := wp.distance_to(cam.global_position)
		if dist > 60000.0:
			continue
		if cam.is_position_behind(wp):
			continue
		var s := cam.unproject_position(wp)
		if s.x < -20 or s.x > sz.x + 20 or s.y < -20 or s.y > sz.y + 20:
			# Off-screen: an arrow on the bezel so the threat can't be missed.
			var edge := Vector2(clampf(s.x, 40 * u, sz.x - 40 * u), clampf(s.y, 90 * u, sz.y - 150 * u))
			var d := (s - c).normalized()
			draw_circle(edge, 6 * u, RED)
			draw_line(edge, edge + d * 16 * u, RED, 3.0)
			continue
		var r := clampf(e.radius * 600.0 / maxf(dist, 1.0), 10.0, 60.0) * u
		draw_rect(Rect2(s - Vector2(r, r), Vector2(r, r) * 2.0), RED, false, 2.0)
		_text(font, "%s %.1f km" % [e.display_name, dist / 1000.0], s + Vector2(0, r + 18 * u), fs * 0.75, RED)

	# Friendly aircraft boxes (cyan, an X through the box; the player itself
	# is not marked - the camera sits inside them in cockpit view)
	for a in scene.allies:
		if not a.alive or a == p:
			continue
		var wp: Vector3 = a.global_position
		var dist := wp.distance_to(cam.global_position)
		if cam.is_position_behind(wp):
			continue
		var s := cam.unproject_position(wp)
		var r := clampf(a.radius * 600.0 / maxf(dist, 1.0), 10.0, 60.0) * u
		var friendly_color := Color(0.35, 1.0, 1.0, 0.95)  # Cyan for friendlies
		draw_rect(Rect2(s - Vector2(r, r), Vector2(r, r) * 2.0), friendly_color, false, 2.0)
		# Friendly IFF: an X through the box (manual p. 60, "Friendly Target")
		draw_line(s - Vector2(r, r), s + Vector2(r, r), friendly_color, 2.0)
		draw_line(s + Vector2(r, -r), s + Vector2(-r, r), friendly_color, 2.0)
		_text(font, "%s %.1f km" % [a.display_name, dist / 1000.0], s + Vector2(0, r + 18 * u), fs * 0.75, friendly_color)

	# Missile lock
	if scene.player_lock != null and scene.player_lock.alive:
		var lp: Vector3 = scene.player_lock.global_position
		var ldist: float = lp.distance_to(p.global_position)
		if not cam.is_position_behind(lp):
			var s := cam.unproject_position(lp)
			draw_arc(s, 34 * u, 0, TAU, 32, GREEN, 3.0)
			_text(font, "LOCK", s - Vector2(0, 42 * u), fs * 0.8, GREEN)
		# Original HUD readouts (manual p. 64): range and closure on the RIGHT
		# side under the waypoint distance; IN RNG in the LOWER LEFT corner.
		var rng: float = scene.aa_weapon_range(ldist)
		if ldist <= rng or ldist < 1850.0:
			in_range = true
		var closing := 0.0
		if ldist > 1.0:
			var dir: Vector3 = (lp - p.global_position) / ldist
			closing = -(p.velocity - scene.player_lock.velocity).dot(dir) * 1.94384
		_text(font, "R %.1f" % (ldist / 1852.0), Vector2(alt_x, tape_bot + 56 * u), fs * 0.9, GREEN)
		_text(font, "C %.0f" % closing, Vector2(alt_x, tape_bot + 80 * u), fs * 0.9, GREEN)

	# AGM ground lock
	if scene.ground_lock != null and scene.ground_lock.alive:
		var gp: Vector3 = scene.ground_lock.center()
		if not cam.is_position_behind(gp):
			var s := cam.unproject_position(gp)
			var r := 22.0 * u
			draw_rect(Rect2(s - Vector2(r, r), Vector2(r, r) * 2.0), GREEN, false, 2.0)
			draw_line(s - Vector2(r * 1.6, 0), s - Vector2(r * 0.6, 0), GREEN, 2.0)
			draw_line(s + Vector2(r * 0.6, 0), s + Vector2(r * 1.6, 0), GREEN, 2.0)
			_text(font, "AGM LOCK %.1f km" % (gp.distance_to(p.global_position) / 1000.0), s - Vector2(0, r + 8 * u), fs * 0.8, GREEN)

	# CCIP: where a bomb released now would hit, joined to the flight path marker
	var bombs_flying: Array = scene.get("bombs_in_flight") if scene else []
	var tracking_bomb: bool = bombs_flying != null and bombs_flying.size() > 0
	if tracking_bomb and _bomb_release_time <= 0.0:
		_bomb_release_time = Time.get_ticks_msec() / 1000.0
	elif not tracking_bomb and _bomb_release_time > 0.0:
		_bomb_release_time = 0.0
		_last_bomb_impact = null   # bomb landed - retire the retained target picture
	var preview_target = null
	if scene.weapon_mode == "bomb" and p.alive and not p.on_ground:
		var sp: Dictionary = scene.next_bomb_spec()
		if not sp.is_empty():
			var impact = preload("res://scripts/game/bomb.gd").predict_impact(p.global_position, p.velocity, sp.drag, scene.terrain)
			if impact != null and not cam.is_position_behind(impact):
				_last_bomb_impact = impact
				var s := cam.unproject_position(impact)
				draw_arc(s, 14 * u, 0, TAU, 24, AMBER, 2.0)
				draw_circle(s, 2.5 * u, AMBER)
				var fpm3: Vector3 = p.global_position + p.velocity.normalized() * 500.0
				if not cam.is_position_behind(fpm3):
					draw_line(cam.unproject_position(fpm3), s, Color(AMBER, 0.6), 1.5)
				# Nearest live ground target = the aiming target for the preview
				var best: float = 1.0e9
				for o in scene.targets:
					if o == null or not o.alive or not o.has_method("center"):
						continue
					var d: float = o.center().distance_to(impact)
					if d < best:
						best = d
						preview_target = o.center()

	# Bomb preview: live drop solution before release, retained target picture
	# after release until impact. Only in the plain HUD view, not the cockpit.
	if _last_bomb_impact != null and not in_framebuffer and scene.rig.mode == 0:
		_bomb_preview(font, u, fs, _last_bomb_impact, preview_target, tracking_bomb)

	# Incoming missiles: red marker on the missile and a blinking warning
	var threats := 0
	for m in scene.missiles_in_flight:
		if not m.alive or m.target != p:
			continue
		threats += 1
		if not cam.is_position_behind(m.global_position):
			var s := cam.unproject_position(m.global_position)
			draw_rect(Rect2(s - Vector2(8, 8) * u, Vector2(16, 16) * u), RED, false, 2.0)
	if threats > 0 and fmod(Time.get_ticks_msec() / 250.0, 2.0) < 1.3:
		_text(font, "MISSILE WARNING ×%d" % threats, c + Vector2(0, -170 * u), fs * 1.6, RED)

	# Mission ground targets and waypoints
	for o in scene.targets:
		if not o.alive or not o.has_method("center"):
			continue
		var wp: Vector3 = o.center()
		if cam.is_position_behind(wp):
			continue
		var s := cam.unproject_position(wp)
		var dist := wp.distance_to(cam.global_position)
		var r := 12.0 * u
		draw_polyline(PackedVector2Array([s + Vector2(0, -r), s + Vector2(r, 0), s + Vector2(0, r),
			s + Vector2(-r, 0), s + Vector2(0, -r)]), Color(1, 0.35, 0.25), 2.0)
		if dist < 15000.0:
			_text(font, "%s %.1f km" % [o.display_name, dist / 1000.0], s + Vector2(0, r + 16 * u), fs * 0.7, Color(1, 0.35, 0.25))
	# Route: the current waypoint is highlighted, the others are dimmed.
	var nav_col := Color(0.5, 0.85, 1.0)
	for i in scene.waypoints.size():
		var w: Dictionary = scene.waypoints[i]
		var wp: Vector3 = w.pos
		if cam.is_position_behind(wp) or (scene.mission != null and i < scene.nav_index):
			continue
		var current: bool = scene.mission != null and i == scene.nav_index
		var col := nav_col if current or scene.mission == null else Color(nav_col, 0.35)
		var s := cam.unproject_position(wp)
		var r := (13.0 if current else 8.0) * u
		draw_arc(s, r, 0, TAU, 16, col, 2.5 if current else 1.5)
		if current or scene.mission == null:
			_text(font, "%s %.0f km" % [w.name, p.global_position.distance_to(wp) / 1000.0], s - Vector2(0, r + 6 * u), fs * 0.75, col)
	if scene.mission != null and scene.nav_index < scene.waypoints.size():
		# Steering caret on the heading tape
		var to: Vector3 = scene.waypoints[scene.nav_index].pos - p.global_position
		var brg := fposmod(rad_to_deg(atan2(to.x, -to.z)), 360.0)
		var off := brg - heading
		if off > 180: off -= 360
		if off < -180: off += 360
		var cx := c.x + clampf(off, -30.0, 30.0) * 7.0 * u
		draw_colored_polygon(PackedVector2Array([Vector2(cx, tape_y - 4 * u), Vector2(cx - 7 * u, tape_y - 18 * u),
			Vector2(cx + 7 * u, tape_y - 18 * u)]), nav_col)

	# Landing aid: runway outline, glide slope and localizer deviation
	var land: Dictionary = scene.landing_info()
	if not land.is_empty():
		var pts := PackedVector2Array()
		for corner in land.corners:
			if cam.is_position_behind(corner):
				pts.clear()
				break
			pts.append(cam.unproject_position(corner))
		if pts.size() == 4:
			pts.append(pts[0])
			draw_polyline(pts, GREEN, 2.0)
		var gx := c.x + 300 * u
		var lx := c.y + 200 * u
		draw_line(Vector2(gx, c.y - 120 * u), Vector2(gx, c.y + 120 * u), Color(GREEN, 0.5), 2.0)
		draw_line(Vector2(c.x - 120 * u, lx), Vector2(c.x + 120 * u, lx), Color(GREEN, 0.5), 2.0)
		for k in [-2, -1, 1, 2]:
			draw_circle(Vector2(gx, c.y + k * 48 * u), 3 * u, Color(GREEN, 0.5))
			draw_circle(Vector2(c.x + k * 48 * u, lx), 3 * u, Color(GREEN, 0.5))
		# One dot = 30 m vertically / 60 m laterally, like a coarse ILS.
		# ILS convention: the needles show where the glide path is (high -> diamond below).
		var gs := clampf(land.gs_error / 30.0, -2.5, 2.5)
		var lc := clampf(-land.loc_error / 60.0, -2.5, 2.5)
		var dia := func(p0: Vector2): return PackedVector2Array([p0 + Vector2(0, -9) * u, p0 + Vector2(9, 0) * u,
			p0 + Vector2(0, 9) * u, p0 + Vector2(-9, 0) * u, p0 + Vector2(0, -9) * u])
		draw_polyline(dia.call(Vector2(gx, c.y + gs * 48 * u)), AMBER, 2.5)
		draw_polyline(dia.call(Vector2(c.x + lc * 48 * u, lx)), AMBER, 2.5)
		_text(font, "ILS RWY %s   %.1f km   GS %+d m   SPD 150 KT" % [land.runway, land.distance / 1000.0, int(land.gs_error)],
			Vector2(c.x, lx + 34 * u), fs * 0.85, GREEN)

	# Corner readouts. In cockpit view these are drawn as 3D gauges instead:
	# a screen-space label would slide against the pit when the head turns.
	if not hide_text:
		var Weapons = preload("res://scripts/game/weapons.gd")
		# G force: current above maximum, UPPER LEFT (manual p. 59).
		_draw_outlined_string(font, Vector2(40 * u, 54 * u), "G", HORIZONTAL_ALIGNMENT_LEFT, int(fs * 0.7), GREEN, 1.4 * u)
		_draw_outlined_string(font, Vector2(70 * u, 54 * u), "%.1f" % p.g_force, HORIZONTAL_ALIGNMENT_LEFT, fs, GREEN, 1.4 * u)
		_draw_outlined_string(font, Vector2(70 * u, 82 * u), "9.0", HORIZONTAL_ALIGNMENT_LEFT, int(fs * 0.7), Color(GREEN, 0.7), 1.4 * u)
		# GEAR / FLAPS / BRAKE: UPPER RIGHT (manual p. 60).
		var upper_right := []
		if p.get("gear_down") == true: upper_right.append("GEAR")
		if p.get("flaps_down") == true: upper_right.append("FLAPS")
		if p.brakes: upper_right.append("BRAKE")
		for i in upper_right.size():
			_right(font, upper_right[i], Vector2(sz.x - 40 * u, (54 + i * 28) * u), fs * 0.8, AMBER)

		# Weapons remaining + selected weapon + IN RNG: LOWER LEFT (manual p. 64).
		var selected: String = ""
		if scene.get("selected_weapon") != null:
			selected = String(scene.get("selected_weapon"))
		_draw_outlined_string(font, Vector2(40 * u, sz.y - 112 * u),
			arms_text(p.missiles, scene.weapon_mode, selected),
			HORIZONTAL_ALIGNMENT_LEFT, fs, GREEN, 1.5 * u)
		_draw_outlined_string(font, Vector2(40 * u, sz.y - 84 * u), Weapons.MODE_LABELS[scene.weapon_mode],
			HORIZONTAL_ALIGNMENT_LEFT, fs, GREEN, 1.5 * u)
		if in_range:
			_draw_outlined_string(font, Vector2(40 * u, sz.y - 56 * u), "IN RNG", HORIZONTAL_ALIGNMENT_LEFT, fs, AMBER, 1.5 * u)

	# Centre warnings (manual p. 59-60).
	var fuel = p.get("fuel")
	if fuel != null and float(fuel) < 0.15:
		_text(font, "FUEL", c, fs * 1.4, AMBER)
	if rad_to_deg(p.aoa) > 18.0:
		_text(font, "STALL", c + Vector2(0, 50 * u), fs * 1.4, AMBER)
	if p.alive and agl_ft < 500 and p.velocity.y < -15 and not p.on_ground:
		_text(font, "PULL UP", c + Vector2(0, 140 * u), fs * 1.8, Color(1, 0.3, 0.2))
	# Radar MFD (the original air-to-air radar, manual p. 62-64: forward
	# 180° sweep; different icons for friendly and enemy blips).
	if _should_draw_screen_radar(in_framebuffer):
		_radar(font, c, sz, u, fs)
	if _msg_time > 0.0:
		_text(font, _msg, Vector2(c.x, sz.y - 120 * u), fs, AMBER)


func _ladder(cam: Camera3D, p, u: float, font: Font) -> void:
	var origin: Vector3 = cam.global_position
	var b: Basis = p.global_transform.basis
	var fwd_flat := Vector3(-b.z.x, 0, -b.z.z).normalized()
	if fwd_flat.length_squared() < 0.01:
		return
	var right_flat := fwd_flat.cross(Vector3.UP)
	for deg in range(-60, 61, 10):
		var a := deg_to_rad(deg)
		var dir := fwd_flat * cos(a) + Vector3.UP * sin(a)
		var center := origin + dir * 1000.0
		if cam.is_position_behind(center):
			continue
		var l := cam.unproject_position(center - right_flat * 60.0)
		var r := cam.unproject_position(center + right_flat * 60.0)
		var col := GREEN if deg >= 0 else Color(GREEN, 0.6)
		if deg == 0:
			l = cam.unproject_position(center - right_flat * 200.0)
			r = cam.unproject_position(center + right_flat * 200.0)
		var m := (l + r) * 0.5
		draw_line(l, m - (r - l).normalized() * 30 * u, col, 2.0)
		draw_line(m + (r - l).normalized() * 30 * u, r, col, 2.0)
		if deg != 0:
			_text(font, str(deg), r + (r - l).normalized() * 18 * u, int(15 * u), col)


func _box(font: Font, pos: Vector2, value: String, label: String, u: float) -> void:
	var rect := Rect2(pos - Vector2(70, 22) * u, Vector2(140, 44) * u)
	draw_rect(rect, GREEN, false, 2.0)
	_text(font, value, pos + Vector2(0, 9 * u), int(26 * u), GREEN)
	_text(font, label, pos + Vector2(0, 46 * u), int(16 * u), GREEN)


func _text(font: Font, s: String, at: Vector2, fs: float, col: Color) -> void:
	if hide_text:
		return
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(fs)).x
	_draw_outlined_string(font, at - Vector2(w * 0.5, 0), s, HORIZONTAL_ALIGNMENT_LEFT, int(fs), col, fs * 0.1)


## Right-aligned label (upper-right corner indicators, left tape tick numbers).
func _right(font: Font, s: String, at: Vector2, fs: float, col: Color) -> void:
	if hide_text:
		return
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(fs)).x
	_draw_outlined_string(font, at - Vector2(w, 0), s, HORIZONTAL_ALIGNMENT_LEFT, int(fs), col, fs * 0.1)


## All HUD text goes through here: 4-way black outline keeps green legible on
## bright terrain and against the photo cockpit shell.
func _draw_outlined_string(font: Font, at: Vector2, text: String, align: int, fs: int, color: Color, outline_width: float) -> void:
	var width_scale: float = COCKPIT_OUTLINE_SCALE if _cockpit_framebuffer else 1.0
	var outline: float = maxf(1.0, outline_width * width_scale)
	for offset in [Vector2(-outline, 0.0), Vector2(outline, 0.0), Vector2(0.0, -outline), Vector2(0.0, outline)]:
		draw_string(font, at + offset, text, align, -1, fs, BLACK_OUTLINE)
	draw_string(font, at, text, align, -1, fs, color)


## Stores line under the HUD: only the weapon selected in the armament screen
## (with its remaining rounds), or - when nothing specific is selected - the
## carried weapons of the current mode. Empty stores are never listed.
static func arms_text(missiles: Dictionary, mode: String, selected: String) -> String:
	var out: Array = []
	if selected != "" and int(missiles.get(selected, 0)) > 0:
		out.append("%s %d" % [WEAPONS.label(selected), int(missiles[selected])])
	else:
		for name in missiles:
			if int(missiles[name]) > 0 and WEAPONS.mode_of(name) == mode:
				out.append("%s %d" % [WEAPONS.label(name), int(missiles[name])])
	return " ".join(out) if out.size() > 0 else "EMPTY"


func _readout_rects(screen_size: Vector2) -> Dictionary:
	var scale := screen_size.y / 1080.0
	var center := screen_size * 0.5
	var width := 160.0 * scale
	var height := 48.0 * scale
	var speed_x := center.x - 360.0 * scale
	var altitude_x := center.x + 360.0 * scale
	return {
		"kts": Rect2(Vector2(speed_x - width - 18.0 * scale, center.y - height * 0.5), Vector2(width, height)),
		"alt": Rect2(Vector2(altitude_x + 18.0 * scale, center.y - height * 0.5), Vector2(width, height))
	}


func _readout_values(kts: float, altitude_ft: float) -> Dictionary:
	return {
		"kts": "KTS %03d" % int(roundf(kts)),
		"alt": "ALT %05d" % int(roundf(altitude_ft))
	}


func _font_size(view_height: float, cockpit_framebuffer: bool) -> int:
	var scale := view_height / 1080.0
	if cockpit_framebuffer:
		scale *= COCKPIT_FONT_SCALE
	return int(20.0 * scale)


func _should_draw_screen_radar(in_framebuffer: bool) -> bool:
	return not in_framebuffer


func _readout_box(font: Font, rect: Rect2, text: String, fs: float, scale: float) -> void:
	draw_rect(rect, Color(0.0, 0.0, 0.0, 0.88), true)
	draw_rect(rect, BLACK_OUTLINE, false, 4.0 * scale)
	draw_rect(rect.grow(-3.0 * scale), GREEN, false, 1.5 * scale)
	var baseline: Vector2 = rect.position + Vector2(rect.size.x * 0.5, rect.size.y * 0.68)
	_draw_outlined_string(font, baseline, text, HORIZONTAL_ALIGNMENT_CENTER, int(fs), AMBER, 2.0 * scale)


## Bomb-aiming telemetry box in the upper-left corner. During a run it shows
## the live CCIP impact point; after release it keeps the last target picture
## (drop solution) visible until the bomb lands, then fades. Upper-left keeps
## the centre of the HUD clear (manual layout requirement).
func _bomb_preview(font: Font, u: float, fs: float, impact_pos: Vector3, target_pos, tracking: bool) -> void:
	var box_pos := Vector2(40.0 * u, 40.0 * u)
	var box_size := Vector2(190.0 * u, 168.0 * u)
	# Panel
	draw_rect(Rect2(box_pos, box_size), Color(0.03, 0.08, 0.03, 0.82), true)
	draw_rect(Rect2(box_pos, box_size), Color(AMBER, 0.9), false, 2.0 * u)
	_draw_outlined_string(font, box_pos + Vector2(8 * u, 14 * u), "BOMB CCIP",
		HORIZONTAL_ALIGNMENT_LEFT, int(fs * 0.6), GREEN, 1.0 * u)
	# Crosshair fixed at panel centre = impact/aiming point
	var centre := box_pos + Vector2(box_size.x * 0.5, box_size.y * 0.55)
	var sz := 8.0 * u
	draw_arc(centre, 12.0 * u, 0.0, TAU, 16, AMBER, 1.5 * u)
	draw_line(centre - Vector2(sz, 0), centre + Vector2(sz, 0), AMBER, 1.5 * u)
	draw_line(centre - Vector2(0, sz), centre + Vector2(0, sz), AMBER, 1.5 * u)
	draw_circle(centre, 2.0 * u, AMBER)
	# Target relative to the impact point: offset in metres mapped into the box.
	if target_pos != null:
		var rel := Vector2(target_pos.x - impact_pos.x, target_pos.z - impact_pos.z)
		var tpos: Vector2 = centre + rel / 20.0   # 20 m per pixel
		tpos.x = clampf(tpos.x, box_pos.x + 8 * u, box_pos.x + box_size.x - 8 * u)
		tpos.y = clampf(tpos.y, box_pos.y + 24 * u, box_pos.y + box_size.y - 8 * u)
		draw_rect(Rect2(tpos - Vector2(5 * u, 5 * u), Vector2(10 * u, 10 * u)), RED, false, 1.5 * u)
		draw_line(tpos - Vector2(3 * u, 3 * u), tpos + Vector2(3 * u, 3 * u), RED, 1.0 * u)
	# Status line
	var status := "DROP SOLUTION"
	if tracking:
		var elapsed := Time.get_ticks_msec() / 1000.0 - _bomb_release_time
		status = "TRACKING %.1f s" % elapsed
	_draw_outlined_string(font, box_pos + Vector2(8 * u, box_size.y - 12 * u), status,
		HORIZONTAL_ALIGNMENT_LEFT, int(fs * 0.55), GREEN, 1.0 * u)


## Air-to-air / RAW radar MFD, right-bottom in the screen HUD:
## forward-looking 180° sector, 20 km ring, blips up to the range.
## Icons (manual): enemy = square, friendly = triangle, ground radar emitter =
## small circle. Also blinking: missiles aimed at the player.
func _radar(font: Font, c: Vector2, sz: Vector2, u: float, fs: float) -> void:
	var p = scene.player
	if p == null or not p.alive:
		return
	var size := 170.0 * u
	var half := size * 0.5
	var origin := Vector2(sz.x - size - 40 * u, sz.y - size - 120 * u)
	draw_rect(Rect2(origin, Vector2(size, size)), Color(0.02, 0.10, 0.02, 0.55), true)
	draw_rect(Rect2(origin, Vector2(size, size)), GREEN, false, 2.0)
	# Full-circle range rings (10 / 20 km): contacts plot all around the
	# centred player symbol, heading-up, like the cockpit scope.
	draw_arc(origin + Vector2(half, size * 0.5), size * 0.25, 0, TAU, 32, Color(GREEN, 0.5), 1.0)
	draw_arc(origin + Vector2(half, size * 0.5), size * 0.44, 0, TAU, 32, Color(GREEN, 0.5), 1.0)
	# player symbol at the centre, nose up
	draw_colored_polygon(PackedVector2Array([Vector2(origin.x + half, origin.y + half - 7 * u), Vector2(origin.x + half - 6 * u, origin.y + half + 5 * u),
		Vector2(origin.x + half + 6 * u, origin.y + half + 5 * u)]), GREEN)
	var b: Basis = p.global_transform.basis
	var fwd := Vector3(-b.z.x, 0.0, -b.z.z).normalized()
	var right := fwd.cross(Vector3.UP)
	var rng := 20000.0
	for e in scene.enemies:
		if e == null or not e.alive:
			continue
		_blip(e.global_position - p.global_position, fwd, right, origin, size, rng,
			func(pos: Vector2):
				draw_rect(Rect2(pos - Vector2(5, 5) * u, Vector2(10, 10) * u),
					AMBER if e.health > e.max_health * 0.35 else RED, false, 2.0))
	for a in scene.allies:
		if a == null or a == p or not a.alive:
			continue
		_blip(a.global_position - p.global_position, fwd, right, origin, size, rng,
			func(pos: Vector2):
				var tri := PackedVector2Array([pos + Vector2(0, -6 * u), pos + Vector2(-5.5, 5) * u,
					pos + Vector2(5.5, 5) * u])
				draw_colored_polygon(tri, Color(0.35, 1.0, 1.0)))
	for o in scene.ground_objects:
		if o == null or not o.alive or not o.hostile or o.weapon.is_empty():
			continue
		_blip(o.global_position - p.global_position, fwd, right, origin, size, rng,
			func(pos: Vector2): draw_circle(pos, 3.5 * u, Color(1.0, 0.8, 0.3)))
	for m in scene.missiles_in_flight:
		if m != null and m.alive and m.target == p:
			_blip(m.global_position - p.global_position, fwd, right, origin, size, rng,
				func(pos: Vector2): draw_circle(pos, 4 * u, RED))
	_text(font, "AIR RADAR 20 KM", origin + Vector2(0, -10 * u), fs * 0.8, GREEN)


static func _blip(rel: Vector3, fwd: Vector3, right: Vector3, origin: Vector2, size: float, rng: float, draw) -> void:
	var along := rel.dot(fwd)
	if rel.length() > rng:
		return
	var lateral := rel.dot(right)
	var pos: Vector2 = origin + Vector2(size * 0.5, size * 0.5) + Vector2(lateral / rng * size * 0.44, -along / rng * size * 0.44)
	draw.call(pos)
