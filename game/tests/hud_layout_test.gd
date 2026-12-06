## ALT/KTS digital readouts remain legible and inside the HUD at common sizes.
extends SceneTree

const Hud = preload("res://scripts/game/hud.gd")

var failures := 0


func _initialize() -> void:
	var hud = Hud.new()
	for viewport in [Vector2(1920.0, 1080.0), Vector2(3440.0, 1440.0), Vector2(1280.0, 720.0)]:
		var readouts: Dictionary = hud._readout_rects(viewport)
		var kts: Rect2 = readouts.kts
		var alt: Rect2 = readouts.alt
		_check("KTS readout fits on the left half", kts.position.x >= 0.0 and kts.end.x < viewport.x * 0.5)
		_check("ALT readout fits on the right half", alt.position.x > viewport.x * 0.5 and alt.end.x <= viewport.x)
		_check("digital readouts stay vertically centred", absf(kts.get_center().y - viewport.y * 0.5) < 0.1
			and absf(alt.get_center().y - viewport.y * 0.5) < 0.1)
	_check("HUD values include units and readable digits", hud._readout_values(180.0 * 1.94384, 1000.0 * 3.28084) == {
		"kts": "KTS 350", "alt": "ALT 03281"})
	_check("cockpit HUD uses larger readable text in its 900p framebuffer", hud._font_size(900.0, true) == 25)
	_check("cockpit HUD uses a stronger text outline", Hud.COCKPIT_OUTLINE_SCALE > 1.0)
	_check("screen HUD keeps its established 900p font scale", hud._font_size(900.0, false) == 16)
	_check("HUD text outline is opaque black", Hud.BLACK_OUTLINE.r == 0.0 and Hud.BLACK_OUTLINE.g == 0.0
		and Hud.BLACK_OUTLINE.b == 0.0 and Hud.BLACK_OUTLINE.a >= 0.9)
	_check("cockpit HUD framebuffer leaves radar to the 3D cockpit display", not hud._should_draw_screen_radar(true))
	_check("composition HUD can draw its screen radar", hud._should_draw_screen_radar(false))
	_check("main HUD lift is configured", Hud.HUD_VERTICAL_LIFT > 0.0)
	print("hud_layout_test failures=%d" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", name])
	if not ok:
		failures += 1