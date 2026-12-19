## Live instruments inside the original 3D cockpit. Placement follows
## libRealSpace SCJetVirtualCockpit::f16Layout() (FORM:CKPT quads): eye at the
## origin, instruments ~6 units ahead, MFDs at +/-2.1 lateral, RAWS/ALTI/
## SPEED/COMM below. Built from real 3D quads + Label3D text so they are
## stereoscopic in VR and stay attached to the aircraft when the head turns.
##
## The instrument set is data-driven via cockpit_profile.gd. FORM:INST keys
## (raws/alti/speed/mwarn) and MONI/FORM:MFDS screens (mfd_l/mfd_r/comm) are
## separate lists: the F-22 has only RAWS+MWRN as instruments but the same
## MFD/COMM screens as the F-16 (its CKPT carries MONI and the MFDS pages).
## Aircraft with no profile keep the F-16 set as a fallback.
extends Node3D

const ScCkpt = preload("res://scripts/formats/sc_ckpt.gd")

const GREEN := Color(0.32, 1.0, 0.42)
const AMBER := Color(1.0, 0.72, 0.25)
const RED := Color(1.0, 0.30, 0.25)
const CYAN := Color(0.40, 1.0, 1.0)
const DARK := Color(0.01, 0.07, 0.03)
const DARK_GREEN := Color(0.01, 0.12, 0.05)  # round radar-scope backing

## Base instrument layout (libRealSpace f16Layout positions). These are scaled
## by INSTRUMENT_SCALE to make instruments more readable.
const LAYOUT_BASE := {
	"raws":  Vector3(6.15, -1.915, -1.625),
	"alti":  Vector3(5.90, -3.535, 0.460),
	"speed": Vector3(5.90, -3.535, -0.460),
	"mfd_l": Vector3(6.15, -3.450, 2.075),
	"mfd_r": Vector3(6.15, -3.450, -2.075),
	"comm":  Vector3(6.10, -1.025, 0.0),
	"mwarn": Vector3(6.15, 1.500, 0.0),  # MWRN above the HUD, like original F-22
}
const RADAR_SCOPE_POSITION := Vector3(6.15, -1.915, -1.625)
## F-22 layout from libRealSpace SCJetVirtualCockpit::f22Layout(): the RWR is
## nearly centred (z 0.05) and closer to the eye (x 5.8), unlike the F-16.
const RADAR_SCOPE_POSITION_F22 := Vector3(5.8, -1.3925, 0.05)
## F-22 instrument quad centres derived from the same f22Layout corners.
## (alTi/speed are empty in the original F-22 cockpit: no analog gauges.)
const LAYOUT_F22 := {
	"raws":  Vector3(5.8, -1.3925, 0.05),
	"mfd_l": Vector3(8.15, -3.975, 2.325),
	"mfd_r": Vector3(8.15, -3.975, -2.325),
	"comm":  Vector3(6.1, -1.025, 0.06),
	"mwarn": Vector3(6.15, 1.500, 0.0),
}
## Standby attitude indicator, screen-anchored between the ALT/KTS gauges
## (the screenshot shows the blue/brown ball between them). It must NOT share
## the radar scope position.
const ADI_SCREEN_UV := Vector2(0.494, 0.80)
## Layout approved by the pilot in the in-game editor (Num 5 / Num 7) on
## 7.12.2026. Applied on top of the data-derived defaults so the approved
## picture survives a lost settings.cfg; the editor can still override it.
## The old face_rwr entry is obsolete (its threats are merged into the scope).
const APPROVED_LAYOUT := {
	"face_raws":  {"pos": Vector3(-9.267269, -1.8194141, -20.9431), "scale": Vector3(1.98, 1.98, 1.98)},
	"face_alti":  {"pos": Vector3(1.671478, -8.432825, -20.9431), "scale": Vector3(2.08, 2.08, 2.08)},
	"face_speed": {"pos": Vector3(-1.9122384, -8.382825, -20.9431), "scale": Vector3(2.06, 2.06, 2.06)},
	"face_mfd_l": {"pos": Vector3(-7.561564, -7.920816, -21.8181), "scale": Vector3(1.02, 1.02, 1.02)},
	"face_mfd_r": {"pos": Vector3(7.9134398, -7.8708158, -21.8181), "scale": Vector3(1.08, 1.08, 1.08)},
	"face_mwarn": {"pos": Vector3(7.650949, 0.27918917, -21.8181), "scale": Vector3(1.76, 1.76, 1.76)},
	"face_adi":   {"pos": Vector3(5.8424764, -2.2463713, -20.9431), "scale": Vector3(1.42, 1.42, 1.42)},
}
## Comm/ICP telemetry (radio message, page, waypoint, wingman menu) in the
## upper-left of the view, where the pilot's eye catches it first.
const COMM_SCREEN_UV := Vector2(0.20, 0.14)

## --- Original 2D cockpit screen mapping ------------------------------------
## The original draws the RAWS scope as a 2D overlay on a 320x200 screen at
## the coordinates stored in FORM:INST:RAWS:INFO (x, y) with the NORM shape's
## size. We anchor the live 3D scope to the same normalized screen position on
## the HUD plane (18 x 10.125 units at the HUD glass distance), so it lands in
## the round scope painted on the original pit, exactly where the game drew it.
const ORIGINAL_SCREEN := Vector2(320.0, 200.0)
const HUD_PLANE_DISTANCE := 20.65     # 5.9 * S_FORWARD, the HUD glass plane
const HUD_PLANE_SIZE := Vector2(18.0, 18.0 * 900.0 / 1600.0)
## RAWS rect on the original screen: x/y from RAWS INFO, w/h from the decoded
## NORM shape (F-16 36x32, F-22 43x32).
const RAWS_RECT_F16 := Rect2(84, 112, 36, 32)
const RAWS_RECT_F22 := Rect2(139, 104, 43, 32)
## ALT/KTS standby gauge rects from FORM:INST:ALTI/INFO and AIRS/INFO: the
## frame corners give 32x28 (ALTI) and 35x28 (AIRS). The original puts the
## AIRSPEED at x=125 (left) and the ALTIMETER at x=161 (right); the remake had
## them the other way round.
const ALTI_RECT_F16 := Rect2(161, 166, 33, 29)
const AIRS_RECT_F16 := Rect2(125, 166, 36, 29)
## Scale factor applied to all layout positions to bring instruments closer to
## the pilot eye for better readability.
const INSTRUMENT_SCALE := 1.35
## Per-key size multipliers for readability.
const SIZE_BASE := {
	"raws":  Vector2(3.4, 3.8),
	"alti":  Vector2(3.2, 2.8),
	"speed": Vector2(3.2, 2.8),
	"mfd_l": Vector2(6.6, 6.8),
	"mfd_r": Vector2(6.6, 6.8),
	"comm":  Vector2(13.5, 0.6),
	"mwarn": Vector2(4.0, 1.2),
}
## Scale factor for instrument face sizes (1.0 = original, 1.3 = 30% larger).
const FACE_SCALE := 1.30

const S_FORWARD := 3.5
const S_LATERAL := 3.5
const S_UP := 2.0
const HUD_VERTICAL_OFFSET := 1.5
const CLEAN_VIEW_OFFSET := Vector3(0.0, -0.75, 4.0)

# Photo cockpit: the same LAYOUT keys projected onto a full-screen quad at
# PHOTO_Z. Fractions are calibrated against the real F-16 cockpit photograph;
# the instrument identities and the original libRealSpace key order are kept.
const PHOTO_Z := -33.0
const PHOTO_W := 100.2
const PHOTO_H := 56.4
const PHOTO_Y := 5.0    # same measured offset as f16_photo_cockpit.gd
## Photo-cockpit module layout: centre and size as fractions of the panel
## plane - the SAME fractions tools/gen_f16_panel.py draws its holes at, so
## every live module sits exactly inside its physical cut-out. Sizes keep each
## module's native framebuffer aspect (gauges/MFDs/radar 1:1, ICP 3.2:1,
## ANN 4:1); the rects never overlap.
const PHOTO := {
	"raws":  {"pos": Vector2(0.319, 0.64), "size": Vector2(0.09, 0.16)},
	"alti":  {"pos": Vector2(0.55, 0.905), "size": Vector2(0.075, 0.1333)},
	"speed": {"pos": Vector2(0.4375, 0.905), "size": Vector2(0.075, 0.1333)},
	"mfd_l": {"pos": Vector2(0.32, 0.42), "size": Vector2(0.15, 0.2665)},
	"mfd_r": {"pos": Vector2(0.68, 0.42), "size": Vector2(0.15, 0.2665)},
	"comm":  {"pos": Vector2(0.50, 0.77), "size": Vector2(0.20, 0.111)},
	"mwarn": {"pos": Vector2(0.50, 0.26), "size": Vector2(0.20, 0.0888)},
}
## Live photo modules sit this far BEHIND the panel plane: the panel texture
## has transparent holes at their rects, so they read as real instruments
## recessed into the panel instead of decals drawn on top.
const PHOTO_RECESS_DEPTH := 0.8


class RadarScope extends Control:
	var contacts: Array[Dictionary] = []
	## Threat overlay (merged RWR): incoming missiles and radar emitters,
	## as bearings around the aircraft.
	var threats: Array[Dictionary] = []
	var sweep_deg := 0.0
	var heading_deg := 0.0
	## libRealSpace AARD (air) / AGRD (ground) and 10/20/40/80 km zoom levels.
	var mode_name := "AIR"
	var range_km := 20

	## Fills the whole framebuffer with the scope backing when embedded in the
	## photo panel (the rectangular cut-out is transparent around the circle).
	var fill_background := false

	func _draw() -> void:
		var center := size * 0.5
		var radius: float = minf(size.x, size.y) * 0.40
		var green := Color(0.08, 0.50, 0.24)
		if fill_background:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.004, 0.035, 0.020))
		draw_circle(center, radius + 12.0, Color(0.004, 0.035, 0.020))
		for fraction in [1.0, 0.66, 0.33]:
			draw_arc(center, radius * fraction, 0.0, TAU, 64, green, 1.5)
		draw_line(center + Vector2(-radius, 0), center + Vector2(radius, 0), green, 1.0)
		draw_line(center + Vector2(0, -radius), center + Vector2(0, radius), green, 1.0)
		var sweep := deg_to_rad(sweep_deg - 90.0)
		draw_line(center, center + Vector2(cos(sweep), sin(sweep)) * radius, Color(0.12, 0.72, 0.34), 2.0)
		# Relative bearing ticks (0 = nose up) so contacts read at a glance.
		for deg45 in range(0, 360, 45):
			var ta := deg_to_rad(float(deg45) - 90.0)
			var tdir := Vector2(cos(ta), sin(ta))
			draw_line(center + tdir * radius * 0.93, center + tdir * radius, green, 2.0)
			if deg45 % 90 == 0:
				var tpos: Vector2 = center + tdir * radius * 0.80
				var ttext := str(deg45)
				var tw: float = get_theme_default_font().get_string_size(ttext, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
				draw_string(get_theme_default_font(), tpos - Vector2(tw * 0.5, -5.0), ttext,
					HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.12, 0.45, 0.22))
		# Own aircraft marker: caret at centre, nose up.
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(0, -10), center + Vector2(-7, 8), center + Vector2(7, 8)]),
			Color(0.32, 1.0, 0.42))
		for contact in contacts:
			var point: Vector2 = center + contact.position * radius
			var kind := String(contact.get("kind", ""))
			var col: Color = contact.color
			if kind == "enemy":
				var s := 9.0
				var dia := PackedVector2Array([point + Vector2(0, -s), point + Vector2(s, 0),
					point + Vector2(0, s), point + Vector2(-s, 0), point + Vector2(0, -s)])
				draw_polyline(dia, col, 2.5)
			elif kind == "ally":
				draw_rect(Rect2(point - Vector2(6, 6), Vector2(12, 12)), col, false, 2.0)
			elif kind == "ground":
				draw_rect(Rect2(point - Vector2(6, 6), Vector2(12, 12)), col, false, 2.0)
				draw_circle(point, 2.5, col)
			else:
				draw_circle(point, 5.0, col)
			if bool(contact.get("locked", false)):
				# Corner brackets + range so the locked target is unmistakable.
				var b := 15.0
				var l := 6.0
				draw_line(point + Vector2(-b, -b), point + Vector2(-b + l, -b), col, 2.5)
				draw_line(point + Vector2(-b, -b), point + Vector2(-b, -b + l), col, 2.5)
				draw_line(point + Vector2(b, -b), point + Vector2(b - l, -b), col, 2.5)
				draw_line(point + Vector2(b, -b), point + Vector2(b, -b + l), col, 2.5)
				draw_line(point + Vector2(-b, b), point + Vector2(-b + l, b), col, 2.5)
				draw_line(point + Vector2(-b, b), point + Vector2(-b, b - l), col, 2.5)
				draw_line(point + Vector2(b, b), point + Vector2(b - l, b), col, 2.5)
				draw_line(point + Vector2(b, b), point + Vector2(b, b - l), col, 2.5)
				var rtext := "%d" % int(roundf(float(contact.get("range_km", 0.0))))
				draw_string(get_theme_default_font(), point + Vector2(12, -10), rtext,
					HORIZONTAL_ALIGNMENT_LEFT, -1, 16, col)
		# Threat overlay (merged RWR): diamonds on the bearing of each
		# incoming missile (red) or radar emitter (amber).
		for t in threats:
			var a := deg_to_rad(float(t.get("angle_deg", 0.0)) - 90.0)
			var d: float = clampf(1.0 - float(t.get("distance", 0.0)) / 20000.0, 0.18, 0.92)
			var pos := center + Vector2(cos(a), sin(a)) * radius * d
			var col: Color = RED if String(t.get("kind", "")) == "ir" else AMBER
			var s := 5.0
			draw_colored_polygon(PackedVector2Array([
				pos + Vector2(0, -s), pos + Vector2(s, 0),
				pos + Vector2(0, s), pos + Vector2(-s, 0)]), col)
		var _ol := 1.4
		var _font := get_theme_default_font()
		var _green := Color(0.32, 1.0, 0.42)
		var _dark_green := Color(0.12, 0.45, 0.22)
		# Heading digits â€” green with black outline
		var _hpos := Vector2(center.x - 78.0, center.y - radius + 26.0)
		for _off in [Vector2(-_ol, 0.0), Vector2(_ol, 0.0), Vector2(0.0, -_ol), Vector2(0.0, _ol)]:
			draw_string(_font, _hpos + _off, "%03d" % int(heading_deg), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.0, 0.0, 0.0, 0.96))
		draw_string(_font, _hpos, "%03d" % int(heading_deg), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, _green)
		# Range label â€” green with black outline
		var range_text := "R %d" % range_km
		var _rpos := Vector2(center.x + 30.0, center.y - radius + 26.0)
		for _off in [Vector2(-_ol, 0.0), Vector2(_ol, 0.0), Vector2(0.0, -_ol), Vector2(0.0, _ol)]:
			draw_string(_font, _rpos + _off, range_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.0, 0.0, 0.0, 0.96))
		draw_string(_font, _rpos, range_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, _green)
		# Mode + scan grid title, matching the original AARD/AGRD pages.
		var mode_text := "%s RADAR" % mode_name
		var _tpos := Vector2(center.x - 52.0, center.y + radius - 10.0)
		for _off in [Vector2(-_ol, 0.0), Vector2(_ol, 0.0), Vector2(0.0, -_ol), Vector2(0.0, _ol)]:
			draw_string(_font, _tpos + _off, mode_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.0, 0.0, 0.0, 0.96))
		draw_string(_font, _tpos, mode_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, _dark_green)


class AnalogDial extends Control:
	## First 16 VGA colours; higher indices approximated from the 6-bit RGB
	## layout the original cockpits use for their SHAP banks.
	const VGA := [Color(0, 0, 0), Color(0, 0, 0.667), Color(0, 0.667, 0), Color(0, 0.667, 0.667),
		Color(0.667, 0, 0), Color(0.667, 0, 0.667), Color(0.667, 0.333, 0), Color(0.667, 0.667, 0.667),
		Color(0.333, 0.333, 0.333), Color(0.333, 0.333, 1), Color(0.333, 1, 0.333), Color(0.333, 1, 1),
		Color(1, 0.333, 0.333), Color(1, 0.333, 1), Color(1, 1, 0.333), Color(1, 1, 1)]
	var caption := ""
	var maximum := 1.0
	var value := 0.0
	var needle_angle := deg_to_rad(135.0)
	## Original ALTI/AIRS SHAP face (sc_shape.decode): drawn to fill the circle.
	var face: Dictionary = {}

	func set_reading(reading: float) -> void:
		value = clampf(reading, 0.0, maximum)
		needle_angle = deg_to_rad(135.0 + value / maximum * 270.0)
		queue_redraw()

	func _pal(i: int) -> Color:
		if i < VGA.size():
			return VGA[i]
		return Color(((i >> 5) & 7) / 7.0, ((i >> 2) & 7) / 7.0, (i & 3) / 3.0)

	func _draw() -> void:
		var center := size * 0.5
		var radius: float = minf(size.x, size.y) * 0.44
		if not face.is_empty():
			# Alkuperäinen mittarikuori täyttää ympyrän (käyttäjä 2026-12-19):
			# kehys sovitetaan halkaisijaan ja piirretään keskelle.
			var fw: int = int(face.w)
			var fh: int = int(face.h)
			var span: float = radius * 2.0
			var sx: float = span / float(fw)
			var sy: float = span / float(fh)
			var ox: float = center.x - span * 0.5
			var oy: float = center.y - span * 0.5
			var px: PackedByteArray = face.pixels
			var mk: PackedByteArray = face.mask
			for y in fh:
				for x in fw:
					if mk[y * fw + x] != 0:
						draw_rect(Rect2(ox + x * sx, oy + y * sy, sx + 0.4, sy + 0.4),
							_pal(px[y * fw + x]), true)
		else:
			draw_circle(center, radius + 5.0, Color(0.015, 0.025, 0.022, 0.96))
			draw_arc(center, radius, 0.0, TAU, 96, Color(0.42, 0.55, 0.48), 3.0)
			for i in range(21):
				var major: bool = i % 4 == 0
				var angle := deg_to_rad(135.0 + float(i) / 20.0 * 270.0)
				var direction := Vector2(cos(angle), sin(angle))
				var inner_radius: float = radius - (27.0 if major else 13.0)
				draw_line(center + direction * inner_radius, center + direction * radius,
					Color(0.82, 0.88, 0.82), 3.0 if major else 1.8)
				if major:
					var scale_value := maximum * float(i) / 20.0
					var label_text := "%d" % int(scale_value / 1000.0) if caption == "ALT" else "%d" % int(scale_value)
					var label_pos := center + direction * (radius - 56.0)
					var font_size := 21
					var text_width := ThemeDB.fallback_font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
					draw_string(ThemeDB.fallback_font, label_pos - Vector2(text_width * 0.5, -font_size * 0.35),
						label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.82, 0.88, 0.82))
		var needle_end := center + Vector2(cos(needle_angle), sin(needle_angle)) * radius * 0.68
		draw_line(center, needle_end, Color(1.0, 0.30, 0.20), 5.0)
		draw_circle(center, 10.0, Color(0.88, 0.88, 0.78))
		# Drum-counter window: exact digital value inside the dial's lower half.
		var dtext := "%d" % int(roundf(value))
		var dfont := ThemeDB.fallback_font
		var dw: float = dfont.get_string_size(dtext, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		var dpos: Vector2 = center + Vector2(-dw * 0.5, radius * 0.55)
		draw_rect(Rect2(center + Vector2(-dw * 0.5 - 8, radius * 0.55 - 34), Vector2(dw + 16, 40)),
			Color(0.0, 0.0, 0.0, 0.65), true)
		draw_string(dfont, dpos, dtext, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.32, 1.0, 0.42))


class StoresDisplay extends Control:
	const Weapons := preload("res://scripts/game/weapons.gd")

	var weapons: Array[Dictionary] = []
	var selected := ""

	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.004, 0.035, 0.020, 0.98))
		draw_rect(Rect2(Vector2(5, 5), size - Vector2(10, 10)), Color(0.03, 0.16, 0.08), false, 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(22, 40), "STORES / ARMAMENT",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 30, GREEN)
		draw_line(Vector2(16, 52), Vector2(w - 16, 52), GREEN, 2.0)
		if weapons.is_empty():
			draw_string(ThemeDB.fallback_font, Vector2(26, 105), "EMPTY", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, AMBER)
			return
		var row_height: float = minf(94.0, (h - 76.0) / float(weapons.size()))
		# When an exact store is selected, only IT is highlighted; the mode
		# highlight is the fallback when nothing specific is selected.
		var exact := false
		for weapon in weapons:
			if String(weapon.get("name", "")) == selected:
				exact = true
		for i in range(weapons.size()):
			var weapon: Dictionary = weapons[i]
			var name := String(weapon.get("name", ""))
			var count := int(weapon.get("count", 0))
			var y := 62.0 + float(i) * row_height
			var is_selected: bool = name == selected if exact else Weapons.mode_of(name) == selected
			var color: Color = AMBER if is_selected else GREEN
			if is_selected:
				draw_rect(Rect2(Vector2(12, y), Vector2(w - 24, row_height - 4)), Color(0.20, 0.14, 0.02, 0.45), true)
			_draw_weapon_icon(Vector2(52, y + row_height * 0.5), name, color if count > 0 else Color(0.26, 0.34, 0.29))
			draw_string(ThemeDB.fallback_font, Vector2(88, y + row_height * 0.5 + 9), name,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 27, color)
			var count_text := "%02d" % count
			var count_w: float = ThemeDB.fallback_font.get_string_size(count_text,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
			draw_string(ThemeDB.fallback_font, Vector2(w - 18 - count_w, y + row_height * 0.5 + 7), count_text,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 27, color)

	func _draw_weapon_icon(center: Vector2, name: String, color: Color) -> void:
		var kind := name.to_upper()
		if kind.contains("MK82") or kind.contains("BOMB"):
			draw_colored_polygon(PackedVector2Array([
				center + Vector2(-19, -6), center + Vector2(9, -6), center + Vector2(17, 0),
				center + Vector2(9, 6), center + Vector2(-19, 6)]), color)
			draw_line(center + Vector2(-18, -6), center + Vector2(-25, -13), color, 3.0)
			draw_line(center + Vector2(-18, 6), center + Vector2(-25, 13), color, 3.0)
			return
		var half_height := 6.0 if kind.contains("AGM") or kind.contains("MAV") else 3.5
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(-25, -half_height), center + Vector2(17, -half_height),
			center + Vector2(25, 0), center + Vector2(17, half_height),
			center + Vector2(-25, half_height)]), color)
		draw_line(center + Vector2(-21, -half_height), center + Vector2(-28, -12), color, 3.0)
		draw_line(center + Vector2(-21, half_height), center + Vector2(-28, 12), color, 3.0)
		if kind.contains("AMRAAM"):
			draw_line(center + Vector2(-2, -half_height), center + Vector2(-7, -11), color, 2.5)
			draw_line(center + Vector2(-2, half_height), center + Vector2(-7, 11), color, 2.5)


## --- Screenshot-derived SC front panel modules -----------------------------
## The original SC cockpit is NOT a real F-16 panel: the captured layout has
## RWR at upper-left, an ICP/UFC keypad in the middle, ANN warnings at upper
## right, two CRTs (tactical radar / weapon-sensor status), standby gauges
## and side panels (lighting/comm/engine/ECM). Each display is its own Control
## class so it can be rendered into a separate SubViewport on its own quad.
class StatusDisplay extends Control:
	## Original right CRT: weapon/sensor status, numeric data, target list,
	## fuel, damage and system status (the captured screenshot's right side).
	var fuel := 1.0
	var hull := 1.0
	var countermeasures := 0
	var weapon_mode := ""
	var target_name := ""
	var jammer := false
	var chaff := 0
	var flare := 0

	func _draw() -> void:
		var font := get_theme_default_font()
		var x := 16.0
		var y := 34.0
		var step := 42.0
		draw_rect(Rect2(Vector2(4, 4), size - Vector2(8, 8)), Color(0.004, 0.035, 0.020, 0.98), true)
		draw_string(font, Vector2(x, y), "WEAPON / SENSOR STATUS", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, GREEN)
		y += step
		draw_string(font, Vector2(x, y), "MODE %s" % weapon_mode.to_upper(),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 23, GREEN)
		y += step
		draw_string(font, Vector2(x, y), "TGT %s" % (target_name if target_name != "" else "NONE"),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 23, AMBER if target_name != "" else GREEN)
		y += step
		var fuel_color: Color = GREEN if fuel > 0.25 else AMBER if fuel > 0.10 else RED
		draw_string(font, Vector2(x, y), "FUEL %3d%%" % int(roundf(fuel * 100.0)),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 23, fuel_color)
		y += step
		draw_rect(Rect2(Vector2(x, y - 16), Vector2(size.x - 32, 12)), Color(0.03, 0.10, 0.05))
		draw_rect(Rect2(Vector2(x, y - 16), Vector2((size.x - 32) * clampf(fuel, 0.0, 1.0), 12)), fuel_color, true)
		y += step
		var hull_color: Color = GREEN if hull > 0.5 else AMBER if hull > 0.25 else RED
		draw_string(font, Vector2(x, y), "SYSTEM %3d%%" % int(roundf(hull * 100.0)),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 23, hull_color)
		y += step
		draw_string(font, Vector2(x, y), "ECM %s  CH %02d  FL %02d" % [
			"JAM" if jammer else "STBY", chaff, flare], HORIZONTAL_ALIGNMENT_LEFT, -1, 23, GREEN)
		y += step
		draw_string(font, Vector2(x, y), "CM %02d" % countermeasures, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, GREEN)


class IcpDisplay extends Control:
	## Screenshot's middle panel: COM / NAV / WPN / SYS function keys, numeric
	## keypad and a display-control line. Radio text stays on the comm label.
	var page := "COM"
	var message := ""
	var waypoint := ""
	var distance_nm := 0.0
	var bearing_deg := 0.0
	var radio_lines: Array = []   # open wingman radio menu

	func _draw() -> void:
		var font := get_theme_default_font()
		var pages := ["COM", "NAV", "WPN", "SYS"]
		var pw: float = size.x / 4.0
		for i in pages.size():
			var rect := Rect2(Vector2(i * pw, 0), Vector2(pw, 30))
			draw_rect(rect, Color(0.20, 0.14, 0.02, 0.75) if pages[i] == page else Color(0.02, 0.09, 0.04), true)
			draw_string(font, Vector2(i * pw + 8, 21), pages[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
				AMBER if pages[i] == page else GREEN)
		draw_line(Vector2(0, 32), Vector2(size.x, 32), GREEN, 1.5)
		if page == "NAV" and waypoint != "":
			draw_string(font, Vector2(10, 55), "%s  %4.1f NM  %03d" % [
				waypoint, distance_nm, int(bearing_deg)], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GREEN)
		elif message != "":
			draw_string(font, Vector2(10, 55), message.substr(0, 40), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GREEN)
		# Wingman radio menu (Y): the orders with the current selection.
		var radio_y := 76.0
		for line in radio_lines:
			draw_string(font, Vector2(10, radio_y), String(line), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, AMBER)
			radio_y += 19.0
		# Numeric keypad / display controls (visual affordance of the ICP).
		var kx := size.x - 118.0
		for row in 3:
			for col in 3:
				var n: int = (2 - row) * 3 + col + 1
				draw_rect(Rect2(Vector2(kx + col * 36, 44 + row * 30), Vector2(30, 24)),
					Color(0.03, 0.12, 0.06), false, 1.0)
				draw_string(font, Vector2(kx + col * 36 + 9, 62 + row * 30), str(n),
					HORIZONTAL_ALIGNMENT_LEFT, -1, 14, GREEN)


class AnnunciatorPanel extends Control:
	var master := false
	var fire := false
	var engine := false
	var hydraulics := false
	var missile := false
	var blink_on := true

	func _draw() -> void:
		var font := get_theme_default_font()
		var labels := ["MASTER CAUTION", "FIRE", "ENGINE", "HYDRAULICS", "MISSILE"]
		var active := [master, fire, engine, hydraulics, missile]
		var w := size.x / 5.0
		for i in labels.size():
			var rect := Rect2(Vector2(i * w + 2, 4), Vector2(w - 4, size.y - 8))
			var lit: bool = active[i] and (blink_on or i == 0 or i == 1)
			var col: Color = RED if i == 1 or i == 4 else AMBER
			draw_rect(rect, col if lit else Color(0.03, 0.07, 0.04), lit)
			draw_rect(rect, col, false, 1.5)
			draw_string(font, Vector2(i * w + 7, size.y * 0.5 + 5), labels[i],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.BLACK if lit else col)


## Round standby attitude indicator drawn into its own framebuffer. A real ADI
## is a circular instrument; the old quad version was two rectangles.
class AdiScope extends Control:
	const SKY := Color(0.12, 0.38, 0.66)
	const GROUND := Color(0.42, 0.26, 0.13)
	const BEZEL := Color(0.05, 0.06, 0.05)
	var pitch_deg := 0.0
	var roll_deg := 0.0

	func _draw() -> void:
		var c := size * 0.5
		var r: float = minf(size.x, size.y) * 0.46
		draw_circle(c, r + 4.0, BEZEL)
		# Horizon ball: the disc is filled row by row inside the circle, rotated
		# opposite to the bank (same sign as f16_3d_cockpit.gd AdiScreen).
		draw_set_transform(c, deg_to_rad(-roll_deg), Vector2.ONE)
		var off: float = clampf(pitch_deg * 3.0, -r, r)
		var ri := int(r)
		for y in range(-ri, ri + 1):
			var hw: float = sqrt(maxf(0.0, r * r - float(y * y)))
			if hw <= 0.0:
				continue
			draw_line(Vector2(-hw, y), Vector2(hw, y), SKY if float(y) < off else GROUND, 1.0)
		if absf(off) <= r:
			var hw2: float = sqrt(maxf(0.0, r * r - off * off))
			draw_line(Vector2(-hw2, off), Vector2(hw2, off), Color.WHITE, 2.0)
		# Pitch ladder: a 10-degree mark sits on the horizon when that pitch is held.
		for deg in range(-60, 61, 10):
			if deg == 0:
				continue
			var ly: float = off - deg * 3.0
			if absf(ly) >= r:
				continue
			var hw3: float = sqrt(maxf(0.0, r * r - ly * ly))
			var w: float = minf(hw3 * 0.45, 22.0)
			draw_line(Vector2(-w, ly), Vector2(-w * 0.35, ly), Color.WHITE, 1.2)
			draw_line(Vector2(w * 0.35, ly), Vector2(w, ly), Color.WHITE, 1.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_arc(c, r + 2.0, 0.0, TAU, 96, Color(0.45, 0.52, 0.46), 3.0)
		# Fixed aircraft symbol.
		draw_line(c + Vector2(-r * 0.55, 0), c + Vector2(-r * 0.2, 0), AMBER, 4.0)
		draw_line(c + Vector2(r * 0.2, 0), c + Vector2(r * 0.55, 0), AMBER, 4.0)
		draw_circle(c, 3.5, AMBER)


var photo_style := false
var scene
var body: Node3D = null
var eye_local: Vector3
var alti_label: Label3D
var speed_label: Label3D
var comm_label: Label3D
var altitude_viewport: SubViewport
var speed_viewport: SubViewport
var stores_viewport: SubViewport
var altitude_gauge: AnalogDial
var speed_gauge: AnalogDial
var stores_display: StoresDisplay
var adi_scope: AdiScope
var adi_viewport: SubViewport
var radar_viewport: SubViewport
var radar_scope: RadarScope
## Screenshot-derived SC modules, each in its own framebuffer/quad.
var status_viewport: SubViewport
var status_display: StatusDisplay
var icp_viewport: SubViewport
var icp_display: IcpDisplay
var ann_viewport: SubViewport
var ann_display: AnnunciatorPanel
## libRealSpace radar ranges (km) and modes; V-style toggle handled by the
## flight scene (our V is weapon_select, so G cycles mode and T zoom).
const RADAR_RANGES_KM := [10, 20, 40, 80]
var radar_mode := "AIR"      # "AIR" (AARD) or "GROUND" (AGRD)
var radar_zoom := 1          # index into RADAR_RANGES_KM (default 20 km)
var quads: Array[MeshInstance3D] = []
var hud_viewport: SubViewport = null
var hud_quad: MeshInstance3D = null
var hud_node: Control = null
var hud_home: Node = null
var _cockpit_view_visible := true
var _clean_view_visible := false
## FORM:CKPT source of this aircraft (for runtime INFO reads); "" = unknown.
var _ckpt_path := ""


func setup(host_scene, seat: Vector3, use_photo := false, instrument_profile: Array = [], layout_name := "f16", screen_profile: Array = [], ckpt_path := "") -> void:
	scene = host_scene
	body = get_parent()
	eye_local = seat
	photo_style = use_photo
	_ckpt_path = ckpt_path
	var layout: Dictionary = LAYOUT_F22 if layout_name == "f22" else LAYOUT_BASE
	# Bevelled backing plates give the flat instrument faces real depth.
	for key in layout:
		if not (instrument_profile.is_empty() or key in instrument_profile or key in screen_profile):
			continue
		var sz: Vector2 = SIZE_BASE[key]
		var p := _pos(layout[key])
		var key_rect: Rect2 = _instrument_rect(key, layout_name)
		if not photo_style and key_rect.size != Vector2.ZERO:
			# The original draws each instrument at its INFO x/y: anchor the
			# live one there (round scope, ALT right, KTS left).
			p = _rect_position(key_rect)
		var face := sz * 0.72
		if key_rect.size != Vector2.ZERO:
			face = _screen_size_of(key_rect)
		# Käyttäjä 2026-12-19: standby-mittarit liian pieniä luettaviksi -
		# kasvatetaan näkyvää kokoa (viewport on jo 512x512, joten tarkkuus riittää).
		if key == "alti" or key == "speed":
			face *= 1.6
		if key == "comm" and not photo_style:
			# Comm/ICP telemetry lives in the upper-left of the view.
			p = _screen_point(COMM_SCREEN_UV.x, COMM_SCREEN_UV.y)
			face = Vector2(7.0, 2.2)

		if photo_style:
			# Photo mode: the photo background IS the instrument panel.
			# Face quads are transparent so the photo shows through; only live
			# gauges (ADI ball, radar sweep, text labels) draw on top.
			var face_mesh := _quad("face_" + key, p, face, Color(0, 0, 0, 0))
			if key == "raws":
				_setup_radar_scope(face_mesh)
		else:
			# 3D cockpit: the bezel is BEHIND the face plate (further from the
			# pilot, -Z), otherwise the nearer backing plate covers the screen.
			_quad("bezel_" + key, p + Vector3(0, 0, -0.15), face * 1.10,
				Color(0.10, 0.14, 0.12), true, 120)
			var face_mesh := _quad("face_" + key, p, face, DARK_GREEN if key == "raws" else DARK)
			if key == "raws":
				_setup_radar_scope(face_mesh)

	if instrument_profile.is_empty() or "alti" in instrument_profile:
		altitude_gauge = _setup_analog_gauge("alti", "ALT", 50000.0)
		altitude_viewport = altitude_gauge.get_parent() as SubViewport
	if instrument_profile.is_empty() or "speed" in instrument_profile:
		speed_gauge = _setup_analog_gauge("speed", "KTS", 800.0)
		speed_viewport = speed_gauge.get_parent() as SubViewport
	if instrument_profile.is_empty() or "mfd_l" in instrument_profile or "stores" in instrument_profile:
		_setup_stores_display()

	# Standby attitude indicator: a ROUND instrument (AdiScope in its own
	# framebuffer) at its own centre-panel position, never the radar scope.
	# Not created in photo mode: the photo panel has no ADI cut-out.
	if not photo_style and (instrument_profile.is_empty() or "adi" in instrument_profile):
		adi_viewport = SubViewport.new()
		adi_viewport.name = "AdiViewport"
		adi_viewport.size = Vector2i(384, 384)
		adi_viewport.transparent_bg = true
		adi_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(adi_viewport)
		adi_scope = AdiScope.new()
		adi_scope.name = "AdiScope"
		adi_scope.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		adi_viewport.add_child(adi_scope)
		var adi_face := _quad("face_adi", _screen_point(ADI_SCREEN_UV.x, ADI_SCREEN_UV.y),
			Vector2(2.0, 2.0), Color(0, 0, 0, 0))
		_apply_display_texture(adi_face, adi_viewport)

	# Labels only for instruments this aircraft actually has (the F-22 has no
	# ALT/KTS/COMM instruments; floating "0" labels would be wrong).
	var want_alti: bool = layout.has("alti") and (instrument_profile.is_empty() or "alti" in instrument_profile)
	var want_speed: bool = layout.has("speed") and (instrument_profile.is_empty() or "speed" in instrument_profile)
	var want_comm: bool = layout.has("comm") and (instrument_profile.is_empty() or "comm" in instrument_profile)
	var alti_anchor: Vector3 = _pos(layout["alti"]) if photo_style else _rect_position(ALTI_RECT_F16)
	var speed_anchor: Vector3 = _pos(layout["speed"]) if photo_style else _rect_position(AIRS_RECT_F16)
	if want_alti and not photo_style:
		# Käyttäjä 2026-12-19: kelluvat keltaiset arvot poistettu - mittarin oma
		# digi-ikkuna näyttää luvun. Otsikko säilyy.
		_label("alti_title", alti_anchor + Vector3(0, -1.2, 0.3), "ALT", 18, GREEN)
	if want_speed and not photo_style:
		_label("speed_title", speed_anchor + Vector3(0, -1.2, 0.3), "KTS", 18, GREEN)
	if want_comm:
		var comm_anchor: Vector3 = _pos(layout["comm"]) if photo_style else _screen_point(
			COMM_SCREEN_UV.x, COMM_SCREEN_UV.y)
		if not photo_style:
			# Photo panel: the ICP module inside its recess shows the same
			# message - a floating copy would be text drawn "on top" again.
			comm_label = _label("comm", comm_anchor + Vector3(0, -0.5, 0.3), "", 22, GREEN)
			# Fixed by the new upper-left design: the saved layout must not pull
			# the comm telemetry back to the old centre position.
			comm_label.set_meta("layout_locked", true)
		var comm_face := get_node_or_null("face_comm")
		if comm_face != null:
			comm_face.set_meta("layout_locked", true)
	# Screenshot-derived modules: RWR / ICP / ANN / right-CRT status. The
	# framebuffer faces map onto the original quad positions.
	_setup_screenshot_panels(instrument_profile, layout_name, screen_profile)
	if radar_scope != null:
		radar_scope.mode_name = radar_mode
		radar_scope.range_km = RADAR_RANGES_KM[radar_zoom]
	if not photo_style and layout_name == "f16":
		_apply_approved_layout()


## The pilot-approved F-16 layout (see APPROVED_LAYOUT): it wins over the
## data-derived defaults, the editor's saved layout still wins over it.
func _apply_approved_layout() -> void:
	for node_name in APPROVED_LAYOUT:
		var node := get_node_or_null(node_name) as Node3D
		if node == null:
			continue
		var e: Dictionary = APPROVED_LAYOUT[node_name]
		node.position = e.pos
		node.scale = e.scale


## libRealSpace way: render the HUD into a framebuffer and map that texture
## onto a quad in cockpit space (f16Layout: x 5.8..6.0, y +2.0..-0.8,
## z -1.22..+1.35). The HUD then stays attached to the aircraft instead of
## sliding across the screen when the pilot turns their head.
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
	# Photo panel: the HUD sits far behind the recessed instruments, so the
	# same framebuffer must span a wider quad to stay readable at that depth.
	q.size = Vector2(22.0, 22.0 * 900.0 / 1600.0) if photo_style else Vector2(18.0, 18.0 * 900.0 / 1600.0)
	hud_quad = MeshInstance3D.new()
	hud_quad.name = "HUDGlass"
	hud_quad.mesh = q
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = hud_viewport.get_texture()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.no_depth_test = true
	# Above the photo panel (100) so the HUD glass is never hidden by it;
	# other cockpit shells stay behind the HUD. Max render_priority is 127.
	mat.render_priority = 110 if photo_style else 0
	hud_quad.material_override = mat
	# HUD quad centre from the original layout, scaled to our pit mesh.
	hud_quad.position = _pos(Vector3(5.9, 3.0, 0.065)) + Vector3.UP * HUD_VERTICAL_OFFSET
	body.add_child(hud_quad)


func _setup_analog_gauge(key: String, title: String, max_value: float) -> AnalogDial:
	var viewport := SubViewport.new()
	viewport.name = "%sGaugeViewport" % title
	viewport.size = Vector2i(512, 512)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	var gauge := AnalogDial.new()
	gauge.name = "%sGauge" % title
	gauge.caption = title
	gauge.maximum = max_value
	# Original ALTI/AIRS gauge face from the aircraft's own CKPT bank: it is
	# drawn to fill the dial circle (user request 2026-12-19).
	var sc = get_node_or_null("/root/SCData")
	if sc != null and _ckpt_path != "" and sc.has(_ckpt_path):
		var inst_name: String = "ALTI" if key == "alti" else "AIRS"
		var frames: Array = ScCkpt.instrument_frames(sc.read(_ckpt_path), inst_name)
		if not frames.is_empty():
			gauge.face = frames[0]
	gauge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport.add_child(gauge)
	_apply_display_texture(get_node("face_" + key) as MeshInstance3D, viewport)
	return gauge


func _setup_stores_display() -> void:
	stores_viewport = SubViewport.new()
	stores_viewport.name = "StoresDisplayViewport"
	stores_viewport.size = Vector2i(512, 512)
	stores_viewport.transparent_bg = false
	stores_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(stores_viewport)
	stores_display = StoresDisplay.new()
	stores_display.name = "StoresDisplay"
	stores_display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stores_viewport.add_child(stores_display)
	_apply_display_texture(get_node("face_mfd_l") as MeshInstance3D, stores_viewport)


func _setup_panel(name: String, face_key: String, control: Control, width: int, height: int) -> SubViewport:
	var viewport := SubViewport.new()
	viewport.name = name
	viewport.size = Vector2i(width, height)
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport)
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport.add_child(control)
	var face := get_node_or_null("face_" + face_key) as MeshInstance3D
	if face != null:
		_apply_display_texture(face, viewport)
	return viewport


func _setup_screenshot_panels(instrument_profile: Array, layout_name := "f16", screen_profile: Array = []) -> void:
	# MONI/MFDS screens are their own data list; callers that predate the split
	# pass only instrument_profile, so fall back to it.
	var screens: Array = screen_profile if not screen_profile.is_empty() else instrument_profile
	# Right CRT: weapon/sensor status + fuel/damage/target/system (screenshot).
	if screens.is_empty() or "mfd_r" in screens or "stores" in screens:
		status_display = StatusDisplay.new()
		status_display.name = "StatusDisplay"
		status_viewport = _setup_panel("StatusDisplayViewport", "mfd_r", status_display, 512, 512)
	# ICP/UFC: COM NAV WPN SYS + keypad, rendered on the comm strip.
	if screens.is_empty() or "comm" in screens:
		icp_display = IcpDisplay.new()
		icp_display.name = "IcpDisplay"
		icp_viewport = _setup_panel("IcpDisplayViewport", "comm", icp_display, 512, 160)
	# ANN warning panel above the HUD: master caution / fire / engine / hydraulics.
	# MWRN is a FORM:INST instrument, not a screen. The original draws it from the
	# aircraft's own MWRN SHAP sprite bank; the port renders a procedural panel
	# instead because the bank's frame semantics are still OPEN (see
	# .opencode/reports/COCKPIT_TOIMINNOT_TUTKINTA_2026-12-08.md).
	if instrument_profile.is_empty() or "mwarn" in instrument_profile:
		ann_display = AnnunciatorPanel.new()
		ann_display.name = "AnnunciatorPanel"
		ann_viewport = _setup_panel("AnnunciatorViewport", "mwarn", ann_display, 640, 160)
	# The old separate RWR display is merged into the radar scope: its threat
	# bearings are drawn there as diamonds (see RadarScope.threats).


func cycle_radar_mode() -> void:
	radar_mode = "GROUND" if radar_mode == "AIR" else "AIR"
	if radar_scope != null:
		radar_scope.mode_name = radar_mode
		radar_scope.queue_redraw()


func cycle_radar_zoom() -> void:
	radar_zoom = (radar_zoom + 1) % RADAR_RANGES_KM.size()
	if radar_scope != null:
		radar_scope.range_km = RADAR_RANGES_KM[radar_zoom]
		radar_scope.queue_redraw()


func _apply_display_texture(face: MeshInstance3D, viewport: SubViewport) -> void:
	var material := face.material_override as StandardMaterial3D
	material.albedo_texture = viewport.get_texture()
	material.albedo_color = Color.WHITE
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	material.no_depth_test = true
	material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED


func set_camera_view(cockpit_view: bool, clean_view: bool) -> void:
	if _cockpit_view_visible == cockpit_view and _clean_view_visible == clean_view:
		return
	_cockpit_view_visible = cockpit_view
	_clean_view_visible = clean_view
	position = CLEAN_VIEW_OFFSET if clean_view else Vector3.ZERO
	var instruments_visible: bool = cockpit_view or clean_view
	for child in get_children():
		if child == hud_viewport:
			continue
		if child is Node3D or child is CanvasItem:
			child.visible = cockpit_view if child.name == "CockpitWindows" else instruments_visible


## Original libRealSpace key for a coordinate triple (used by the photo plane).
func _photo_key(lrs: Vector3) -> String:
	for k in LAYOUT_BASE:
		if lrs.distance_squared_to(LAYOUT_BASE[k]) < 0.0001:
			return k
	return ""


## Key encoded in a node name: "face_mfd_l", "alti_value", "stores", ...
func _key_from_name(n: String) -> String:
	var tail: String = n.substr(n.find("_") + 1) if n.contains("_") else n
	for k in PHOTO:
		if n == k or tail == k or n.begins_with(k + "_"):
			return k
	return ""


## Normalized original-screen position (0..1, top-left origin) on the HUD
## plane. The original 320x200 view fills the player's screen, so the mapping
## uses the camera's real FOV (not the HUD glass size - that made every
## instrument sit too high). Godot cockpit convention: +X = pilot's right,
## +Y = up, -Z = forward.
func _screen_point(u: float, v: float) -> Vector3:
	# Same FOV source as the camera rig (flight_scene sets rig.fov from
	# Settings), read directly so the result does not depend on when the
	# camera happens to be configured. Looked up as a node (not the autoload
	# identifier) so the script also compiles when loaded before autoloads.
	var fov := 70.0
	var loop: MainLoop = Engine.get_main_loop()
	if loop is SceneTree and loop.root != null:
		var settings_node: Node = loop.root.get_node_or_null("Settings")
		if settings_node != null:
			fov = float(settings_node.call("get_value", "video", "fov", 70.0))
	var aspect := 1600.0 / 900.0   # project viewport
	var half_h: float = tan(deg_to_rad(fov * 0.5)) * HUD_PLANE_DISTANCE
	var half_w: float = half_h * aspect
	return eye_local + Vector3((u - 0.5) * 2.0 * half_w,
		(0.5 - v) * 2.0 * half_h, -HUD_PLANE_DISTANCE)


## Original RAWS scope rectangle on the 320x200 screen for this aircraft.
## x/y come from the aircraft's own FORM:INST:RAWS:INFO at runtime when the
## CKPT is available; w/h keep the decoded NORM sizes as the fallback.
func _raws_rect(layout_name: String) -> Rect2:
	var rect: Rect2 = RAWS_RECT_F22 if layout_name == "f22" else RAWS_RECT_F16
	var sc = get_node_or_null("/root/SCData")
	if sc != null and _ckpt_path != "" and sc.has(_ckpt_path):
		var xy := ScCkpt.info_xy(sc.read(_ckpt_path), "RAWS")
		if xy.x >= 0 and xy.y >= 0:
			rect.position = Vector2(xy.x, xy.y)
	return rect


## Where the original game draws the radar scope (the round scope at the
## pilot's left on the F-16, nearly centred on the F-22).
func _raws_position(layout_name: String) -> Vector3:
	var r: Rect2 = _raws_rect(layout_name)
	return _screen_point((r.position.x + r.size.x * 0.5) / ORIGINAL_SCREEN.x,
		(r.position.y + r.size.y * 0.5) / ORIGINAL_SCREEN.y)


## Radar scope size in HUD-plane units, from the original screen pixels.
func _raws_size(layout_name: String) -> Vector2:
	return _screen_size_of(_raws_rect(layout_name))


## Original screen rect of an instrument (zero for layout-only ones).
func _instrument_rect(key: String, layout_name: String) -> Rect2:
	match key:
		"raws":
			return _raws_rect(layout_name)
		"alti":
			return _info_rect("ALTI", ALTI_RECT_F16)
		"speed":
			return _info_rect("AIRS", AIRS_RECT_F16)
	return Rect2()


## INFO-derived rect with the decoded-size constant as the fallback.
func _info_rect(instrument: String, fallback: Rect2) -> Rect2:
	var sc = get_node_or_null("/root/SCData")
	if sc != null and _ckpt_path != "" and sc.has(_ckpt_path):
		var r: Rect2i = ScCkpt.info_rect(sc.read(_ckpt_path), instrument)
		if r.size.x > 0 and r.size.y > 0:
			return Rect2(Vector2(r.position), Vector2(r.size))
	return fallback


## Centre of an original screen rect on the HUD plane.
func _rect_position(r: Rect2) -> Vector3:
	return _screen_point((r.position.x + r.size.x * 0.5) / ORIGINAL_SCREEN.x,
		(r.position.y + r.size.y * 0.5) / ORIGINAL_SCREEN.y)


func _screen_size_of(r: Rect2) -> Vector2:
	return Vector2(r.size.x / ORIGINAL_SCREEN.x * HUD_PLANE_SIZE.x,
		r.size.y / ORIGINAL_SCREEN.y * HUD_PLANE_SIZE.y)


func _pos(lrs: Vector3) -> Vector3:
	if photo_style:
		var k := _photo_key(lrs)
		if k != "" and PHOTO.has(k):
			var e: Dictionary = PHOTO[k]
			var fx: float = e.pos.x
			var fy: float = e.pos.y
			return eye_local + Vector3((fx - 0.5) * PHOTO_W,
				(0.5 - fy) * PHOTO_H + PHOTO_Y, PHOTO_Z)
	# Aircraft forward is -Z, screen right is -X, up is +Y.
	return eye_local + Vector3(-lrs.z * S_LATERAL, lrs.y * S_UP - 1.0, -lrs.x * S_FORWARD)


func _mat(color: Color, priority := 124) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# Instrument quads sit inside the original pit mesh; always draw them
	# above the shell, and never depth-test against it.
	m.no_depth_test = true
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	# Draw after the cockpit mesh and photo shell, but before tracking overlays.
	# Lower numbers are drawn first: bezel (120) < face (124) < labels (126).
	m.render_priority = priority
	return m


func _quad(name: String, p: Vector3, sz: Vector2, color: Color, vis := true, priority := 124) -> MeshInstance3D:
	var mesh := QuadMesh.new()
	mesh.size = sz
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.position = p
	if photo_style:
		var k := _key_from_name(name)
		if k != "":
			var fs: Vector2 = PHOTO[k].size
			# Recessed instrument: scale the whole panel-plane offset by the
			# recess ratio. That both pushes the quad 0.8 units behind the panel
			# (z) and keeps it exactly under its cut-out as seen from the eye -
			# a plane farther away projects toward the screen centre, so a
			# size-only compensation would leave a gap on the inner edge.
			var depth_gain: float = (absf(PHOTO_Z) + PHOTO_RECESS_DEPTH) / absf(PHOTO_Z)
			mi.position = eye_local + (p - eye_local) * depth_gain
			mi.scale = Vector3(fs.x * PHOTO_W / maxf(sz.x, 0.001) * depth_gain,
				fs.y * PHOTO_H / maxf(sz.y, 0.001) * depth_gain, 1.0)
			priority = 60
	mi.material_override = _mat(color, priority)
	mi.visible = vis
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	quads.append(mi)
	return mi


func _setup_radar_scope(face: MeshInstance3D) -> void:
	radar_viewport = SubViewport.new()
	radar_viewport.name = "RadarScopeViewport"
	radar_viewport.size = Vector2i(512, 512)
	radar_viewport.transparent_bg = true
	radar_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(radar_viewport)
	radar_scope = RadarScope.new()
	radar_scope.fill_background = photo_style
	radar_scope.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	radar_viewport.add_child(radar_scope)
	var material: StandardMaterial3D = face.material_override
	material.albedo_texture = radar_viewport.get_texture()
	material.albedo_color = Color.WHITE
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	# The original round scope has a solid screen surface at this position;
	# the live radar must render over it rather than be hidden behind it.
	material.no_depth_test = true
	material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED


func _quad_child(parent: Node3D, name: String, p: Vector2, sz: Vector2, color: Color) -> MeshInstance3D:
	var mesh := QuadMesh.new()
	mesh.size = sz
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.position = Vector3(p.x, p.y, 0.10)
	mi.material_override = _mat(color)
	parent.add_child(mi)
	return mi


func _label(name: String, p: Vector3, text: String, size: int, color: Color) -> Label3D:
	var l := Label3D.new()
	l.name = name
	l.text = text
	l.font_size = size
	l.pixel_size = 0.02
	l.modulate = color
	l.no_depth_test = true
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.render_priority = 126
	l.position = p
	if photo_style:
		# Comm messages stay a readable overlay; instrument value labels live
		# inside their recess, behind the panel like the instrument itself.
		if name == "comm":
			l.scale = Vector3(1.3, 1.3, 1.3)
		else:
			l.render_priority = 65
			l.position.z -= PHOTO_RECESS_DEPTH
			l.scale = Vector3(1.0, 1.0, 1.0)
	add_child(l)
	return l


func _process(_dt: float) -> void:
	# HUD glass is a sibling of this node (child of the aircraft body), so it
	# must be hidden even when the cockpit itself is hidden in a chase view.
	# Do this BEFORE the early return below.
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
	if adi_scope != null:
		adi_scope.pitch_deg = pitch
		adi_scope.roll_deg = roll
		adi_scope.queue_redraw()

	if alti_label != null:
		alti_label.text = "%d" % int(p.global_position.y * 3.28084)
	if speed_label != null:
		speed_label.text = "%d" % int(p.speed() * 1.94384)
	if altitude_gauge != null:
		altitude_gauge.set_reading(p.global_position.y * 3.28084)
	if speed_gauge != null:
		speed_gauge.set_reading(p.speed() * 1.94384)
	if stores_display != null:
		var stores: Array[Dictionary] = []
		for key in p.missiles:
			var count: int = int(p.missiles[key])
			if count > 0:
				stores.append({"name": String(key), "count": count})
		stores_display.weapons = stores
		var store_selection := ""
		if scene.get("selected_weapon") != null:
			store_selection = String(scene.get("selected_weapon"))
		stores_display.selected = store_selection if store_selection != "" else String(scene.get("weapon_mode"))
		stores_display.queue_redraw()
	if scene.hud != null and scene.hud._msg_time > 0.0:
		if comm_label != null:
			comm_label.text = scene.hud._msg
	else:
		if comm_label != null:
			comm_label.text = ""

	# Radar scope: libRealSpace AARD/AGRD mode with 10/20/40/80 km zoom.
	var heading := fposmod(rad_to_deg(atan2(-b.z.x, b.z.z)), 360.0)
	var fwd := Vector3(-b.z.x, 0, -b.z.z).normalized()
	var right := fwd.cross(Vector3.UP)
	if radar_scope != null:
		var range_m := float(RADAR_RANGES_KM[radar_zoom]) * 1000.0
		radar_scope.heading_deg = heading
		radar_scope.mode_name = radar_mode
		radar_scope.range_km = RADAR_RANGES_KM[radar_zoom]
		radar_scope.sweep_deg = fposmod(scene._sim_time * 6.0, 360.0)
		radar_scope.contacts.clear()
		if radar_mode == "AIR":
			# Full 360° heading-up contacts (the original sweep is forward-only;
			# for dogfight awareness the port shows contacts all around).
			for group in [scene.enemies, scene.allies]:
				for e in group:
					if e == null or not e.alive or e == p:
						continue
					if e.has_meta("nav_visible") and not e.get_meta("nav_visible"):
						continue
					var rel: Vector3 = e.global_position - p.global_position
					if rel.length() > range_m:
						continue
					var position := Vector2(rel.dot(right), -rel.dot(fwd)) / range_m
					radar_scope.contacts.append({"position": position,
						"kind": "enemy" if group == scene.enemies else "ally",
						"locked": e == scene.get("player_lock"),
						"range_km": rel.length() / 1000.0,
						"color": RED if group == scene.enemies else CYAN})
		else:
			# AGRD: mission ground targets (screenshot's scan-grid blips).
			for t in scene.targets:
				if t == null or not t.alive or not t.has_method("center"):
					continue
				var rel: Vector3 = t.center() - p.global_position
				if rel.length() > range_m:
					continue
				var position := Vector2(rel.dot(right), -rel.dot(fwd)) / range_m
				radar_scope.contacts.append({"position": position, "kind": "ground",
					"locked": t == scene.get("ground_lock"),
					"range_km": rel.length() / 1000.0, "color": RED})
		# Merged RWR overlay: incoming missiles (IR) and enemy radar emitters
		# as diamonds on their bearing, regardless of the radar mode.
		radar_scope.threats.clear()
		for m in scene.missiles_in_flight:
			if not m.alive or m.target != p:
				continue
			var mrel: Vector3 = m.global_position - p.global_position
			var mangle := fposmod(rad_to_deg(atan2(mrel.dot(right), mrel.dot(fwd))), 360.0)
			radar_scope.threats.append({"angle_deg": mangle, "kind": "ir", "distance": mrel.length()})
		for e in scene.enemies:
			if e == null or not e.alive or e == p:
				continue
			var erel: Vector3 = e.global_position - p.global_position
			if erel.length() > 18000.0:
				continue
			var eangle := fposmod(rad_to_deg(atan2(erel.dot(right), erel.dot(fwd))), 360.0)
			radar_scope.threats.append({"angle_deg": eangle, "kind": "radar", "distance": erel.length()})
		radar_scope.queue_redraw()

	_update_screenshot_modules(p, heading, fwd, right)


func _nearest_target_for_status():
	var locked = scene.get("ground_lock") if scene != null else null
	if locked != null and is_instance_valid(locked):
		return locked
	var best = null
	var best_dist := 1.0e9
	for e in scene.enemies:
		if e == null or not e.alive:
			continue
		var d: float = e.global_position.distance_to(scene.player.global_position)
		if d < best_dist:
			best_dist = d
			best = e
	return best


func _update_screenshot_modules(p, heading: float, fwd: Vector3, right: Vector3) -> void:
	var threats := 0
	var nearest: float = 1.0e9
	for m in scene.missiles_in_flight:
		if not m.alive or m.target != p:
			continue
		threats += 1
		var d: float = m.global_position.distance_to(p.global_position)
		nearest = minf(nearest, d)
	# ANN: master caution + fire/engine/hydraulics/missile warnings. Blinking
	# gets faster as an incoming missile closes in (original RWR behaviour).
	if ann_display != null:
		var hp: float = float(p.health) / maxf(float(p.max_health), 1.0)
		var fuel: float = float(p.get("fuel")) if p.get("fuel") != null else 1.0
		var fast_blink: bool = fmod(Time.get_ticks_msec() /
			(220.0 if nearest < 3000.0 else 420.0), 2.0) < 1.0
		ann_display.master = hp < 0.7 or fuel < 0.2 or threats > 0
		ann_display.fire = hp < 0.3
		ann_display.engine = hp < 0.5
		ann_display.hydraulics = hp < 0.65
		ann_display.missile = threats > 0
		ann_display.blink_on = fast_blink
		ann_display.queue_redraw()
	# Right CRT: weapon/sensor status, fuel, damage and ECM.
	if status_display != null:
		var hp: float = float(p.health) / maxf(float(p.max_health), 1.0)
		var fuel: float = float(p.get("fuel")) if p.get("fuel") != null else 1.0
		status_display.fuel = clampf(fuel, 0.0, 1.0)
		status_display.hull = clampf(hp, 0.0, 1.0)
		status_display.countermeasures = int(p.countermeasures)
		status_display.weapon_mode = String(scene.get("weapon_mode"))
		status_display.jammer = false
		status_display.chaff = int(p.countermeasures)
		status_display.flare = int(p.countermeasures)
		var target = _nearest_target_for_status()
		status_display.target_name = target.display_name if target != null else ""
		status_display.queue_redraw()
	# ICP/UFC: COM / NAV / WPN / SYS pages and the current radio message.
	if icp_display != null:
		icp_display.message = scene.hud._msg if scene.hud != null and scene.hud._msg_time > 0.0 else ""
		if scene.mission != null and scene.nav_index < scene.waypoints.size():
			var wp = scene.waypoints[scene.nav_index]
			var to_wp: Vector3 = wp.pos - p.global_position
			icp_display.waypoint = String(wp.name)
			icp_display.distance_nm = Vector2(to_wp.x, to_wp.z).length() / 1852.0
			icp_display.bearing_deg = fposmod(rad_to_deg(atan2(-to_wp.x, -to_wp.z)) - heading, 360.0)
		else:
			icp_display.waypoint = ""
		var radio: Array = []
		if scene.has_method("radio_menu_lines"):
			radio = scene.radio_menu_lines()
		icp_display.radio_lines = radio
		icp_display.queue_redraw()
