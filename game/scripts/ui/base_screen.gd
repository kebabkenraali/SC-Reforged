## Point-and-click base screens of the campaign (bar, hangar, office, ...),
## drawn from the original art (OPTIONS.IFF / OPTSHPS / OPTPALS). Hotspots and
## their actions come from GAMEFLOW.IFF via the campaign. Mouse, keyboard
## (Tab / Enter) and gamepad (D-pad / A) all work.
extends Control

const Art = preload("res://scripts/core/art.gd")
const ConversationPlayer = preload("res://scripts/ui/conversation_player.gd")
const CutscenePlayer = preload("res://scripts/ui/cutscene_player.gd")
const CutsceneVM = preload("res://scripts/ui/cutscene_vm.gd")
const Midgame = preload("res://scripts/formats/sc_midgame.gd")
const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const LoadoutScreen = preload("res://scripts/ui/loadout_screen.gd")
const BriefingScreen = preload("res://scripts/ui/briefing_screen.gd")
const OfficeScreens = preload("res://scripts/ui/office_screens.gd")
const Weapons = preload("res://scripts/game/weapons.gd")
# SCData and Settings are autoload singletons (see project.godot); do not preload them.

signal fly_requested(mission_file: String)
signal flight_done(report)   # Dictionary from FlightScene.campaign_report()
signal quit_requested
signal _loadout_done(success: bool)

var campaign
var _stage: Control
var _bg: TextureRect
var _sprites: Control
var _highlight: Panel
var _label: Label
var _toast: Label
var _hotspots: Array = []        # [{ gf: gameflow sprite, rect: Rect2i, label, frames, node }]
var _focus := -1
var _anim_t := 0.0
var _auto_activated := false
var _nav_attempts: Dictionary = {}   # "stage:label" -> clicks, caps nav loops in auto runs
var _visited_hotspots: Dictionary = {}  # "stage:screen" -> hotspot labels already tried
var _smooth := false
var _loadout_screen: Control        # weapon loadout screen instance
var _inventory: Dictionary = {}     # campaign weapon inventory {weapon_name: count}
var _pending_mission_file: String = ""  # mission file to fly after loadout
var _selected_loadout: Dictionary = {}  # loadout chosen in the loadout screen


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_smooth = Settings.get_value("video", "smooth_textures")
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(black)
	var arc := AspectRatioContainer.new()
	arc.ratio = 4.0 / 3.0
	arc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(arc)
	_stage = Control.new()
	arc.add_child(_stage)
	_stage.gui_input.connect(_stage_input)
	_stage.mouse_exited.connect(func(): _set_focus(-1))
	_bg = _picture()
	_stage.add_child(_bg)
	_sprites = Control.new()
	_sprites.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sprites.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_sprites)
	_highlight = Panel.new()
	var hs := StyleBoxFlat.new()
	hs.bg_color = Color(1, 1, 1, 0.04)
	hs.border_color = Color(UiTheme.ACCENT, 0.8)
	hs.set_border_width_all(2)
	hs.set_corner_radius_all(4)
	_highlight.add_theme_stylebox_override("panel", hs)
	_highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_highlight.visible = false
	_stage.add_child(_highlight)

	_label = Label.new()
	_label.anchor_left = 0.0
	_label.anchor_right = 1.0
	_label.anchor_top = 1.0
	_label.anchor_bottom = 1.0
	_label.offset_top = -60
	_label.offset_bottom = -20
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 26)
	_label.add_theme_color_override("font_color", UiTheme.ACCENT)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	add_child(_label)
	_toast = Label.new()
	_toast.anchor_right = 1.0
	_toast.offset_top = 20
	_toast.offset_bottom = 60
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_theme_font_size_override("font_size", 20)
	_toast.add_theme_color_override("font_outline_color", Color.BLACK)
	_toast.add_theme_constant_override("outline_size", 6)
	add_child(_toast)

	campaign.host = self
	campaign.screen_changed.connect(_build_screen)
	campaign.message.connect(toast)
	if campaign.screen >= 0:
		_build_screen(campaign.screen)


func _picture() -> TextureRect:
	var t := TextureRect.new()
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if _smooth else CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func toast(text: String) -> void:
	_toast.text = text
	var tw := create_tween()
	_toast.modulate.a = 1.0
	tw.tween_interval(2.5)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.6)


# --- screens ----------------------------------------------------------------------

func _build_screen(id: int) -> void:
	var gf = Art.gameflow()
	var s = gf.screens.get(id)
	for c in _sprites.get_children():
		c.queue_free()
	_hotspots.clear()
	_set_focus(-1)
	_auto_activated = false  # Reset for new screen
	if s == null:
		_bg.texture = null
		return
	var pal = Art.palette("opt", s.back_pals + [s.fore_pal])
	var canvas = Art.new_canvas()
	for shp in s.back_shapes:
		var fr: Array = Art.frames("opt", shp)
		if not fr.is_empty():
			Art.blit(canvas, fr[0], Vector2i.ZERO)
	_bg.texture = ImageTexture.create_from_image(Art.canvas_image(canvas, pal))
	# Hotspots: the sprites the current stage defines for this screen.
	var debug_sprites: bool = OS.get_cmdline_args().has("--debug_hotspots") \
		or OS.get_cmdline_user_args().has("--debug_hotspots")
	for gs in campaign.screen_sprites():
		var os = null
		for cand in s.sprites:
			if cand.id == gs.id:
				os = cand
				break
		if debug_sprites:
			print("  SPRITE id=%s label='%s' available=%s requires=%s effects=%s" % [
				str(gs.get("id", -1)), os.label if os != null else "?", str(campaign.available(gs)),
				str(gs.get("requires", [])), str(gs.get("effects", []))])
		if not campaign.available(gs):
			continue
		if os == null:
			continue
		var h := {"gf": gs, "rect": os.rect, "label": os.label, "frames": [], "node": null, "overlay": null}
		var fr: Array = Art.frames("opt", os.shape) if os.shape >= 0 else []
		# Foreground shapes are full 320x200 layers with the sprite already at
		# its position; draw them at the top-left (as the original engine does).
		var place := Vector2i.ZERO
		if not fr.is_empty():
			# Frame 0 is the picture; the SEQU frames animate on top of it.
			var t := _picture()
			t.texture = ImageTexture.create_from_image(Art.layer_image(fr[0], place, pal))
			_sprites.add_child(t)
			h.node = t
			var cache := {}
			for k in os.sequence:
				var idx := clampi(k, 0, fr.size() - 1)
				if idx == 0:
					h.frames.append(null)
					continue
				if not cache.has(idx):
					cache[idx] = ImageTexture.create_from_image(Art.layer_image(fr[idx], place, pal))
				h.frames.append(cache[idx])
			if not h.frames.is_empty():
				var o := _picture()
				_sprites.add_child(o)
				h.overlay = o
		_hotspots.append(h)
	if OS.is_debug_build():
		print("BASE screen=%d stage=%d hotspots=%s" % [id, campaign.stage, _hotspots.map(func(x): return "%s%s@%d,%d,%dx%d" % [x.label, "*" if x.node else "", x.rect.position.x, x.rect.position.y, x.rect.size.x, x.rect.size.y])])


func _process(dt: float) -> void:
	_anim_t += dt
	var step := int(_anim_t * 8.0)
	for h in _hotspots:
		if h.overlay != null:
			h.overlay.texture = h.frames[step % h.frames.size()]

	# Auto-activate hotspots only for unattended testing: headless runs or an
	# explicit --autoplay flag. An interactive campaign start (--auto=campaign
	# with a window) must wait for the player to click the hotspots.
	var is_auto := DisplayServer.get_name() == "headless" or _auto_flag()
	if not is_auto:
		return
	# Don't pick while a conversation/cutscene/flight is running. When the
	# action completes, _auto_activated stays false so we can pick the next
	# hotspot on the same screen (e.g. talk to everyone, then transport).
	if campaign.busy:
		_auto_activated = false
		return
	# Tactical Operations plays its story/establishing cutscene BEFORE the
	# first screen is selected, so the first auto tick can see zero hotspots.
	# Do not mark the screen as handled until there is something to activate.
	if _auto_activated or _hotspots.is_empty():
		return
	_auto_activated = true
	# Navigation before decoration: an office/barracks detour must lead
	# back to the flight screen instead of cycling through posters.
	# Tactical Operations reaches the flight screen through the tent:
	# "Go outside" (screen 29 -> 20) and "Mission Pool" must outrank
	# decoration hotspots, otherwise the run loops on posters/ledgers.
	# For campaign_auto we also want to walk through conversations/rooms
	# before leaving/transporting: Talk/Enter before Transport/Go outside.
	var priority_order := ["Fly", "Mission Pool", "Talk", "Enter", "Transport",
		"Go to", "Go outside", "Return", "Go back", "Save", "Look"]
	var best_hotspot := {}
	var best_priority := priority_order.size()

	# Visits are per stage and shared by every screen of that stage: a
	# conversation must never be replayed just because the player walked
	# out of the room and back in (e.g. a yes/no talk that stays listed).
	var visit_key := "%d" % campaign.stage
	var visited: Array = _visited_hotspots.get(visit_key, [])

	for h in _hotspots:
		if not h.gf or not campaign.available(h.gf):
			continue
		# Skip already-tried hotspots on this screen
		if h.label in visited:
			continue
		var label: String = h.label
		var priority := priority_order.size()
		for i in range(priority_order.size()):
			if label.contains(priority_order[i]):
				priority = i
				break
		if priority < best_priority:
			best_priority = priority
			best_hotspot = h

	if best_hotspot:
		# Mark as visited
		if not _visited_hotspots.has(visit_key):
			_visited_hotspots[visit_key] = []
		_visited_hotspots[visit_key].append(best_hotspot.label)
		_activate(_hotspots.find(best_hotspot))
	elif _hotspots.size() > 0:
		# Everything in this stage has been visited already: do not replay
		# conversations or posters. Only use navigation hotspots that move
		# the story on (fly, transport, enter, leave), never Talk/Look.
		var nav_last := priority_order.find("Go back")
		var nav_hotspot := {}
		var nav_priority := -1
		for h in _hotspots:
			if not h.gf or not campaign.available(h.gf):
				continue
			var label: String = h.label
			var p := -1
			for i in range(priority_order.size()):
				if label.contains(priority_order[i]):
					p = i
					break
			# A navigation hotspot that leads back to the same screen must not
			# be clicked forever: give each one a couple of tries per stage.
			# Talks get more tries: their variants chain (accept, decline,
			# re-offer) and each variant sets flags the next one needs.
			var key := "%s:%s" % [visit_key, label]
			var max_tries := 12 if label.contains("Talk") else 2
			if int(_nav_attempts.get(key, 0)) >= max_tries:
				continue
			if p >= 0 and p <= nav_last and (nav_priority < 0 or p < nav_priority):
				nav_priority = p
				nav_hotspot = h
		if not nav_hotspot.is_empty():
			var k2 := "%s:%s" % [visit_key, nav_hotspot.label]
			_nav_attempts[k2] = int(_nav_attempts.get(k2, 0)) + 1
			_activate(_hotspots.find(nav_hotspot))

## True for unattended runs. Flags may come before or after "--", so check both
## Godot's own argument list and the user arguments.
func _auto_flag() -> bool:
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if a == "--autoplay" or a == "--campaign_auto" or a == "--autopilot" or a.begins_with("--auto"):
			return true
	return false


# --- input -------------------------------------------------------------------------

func _to_screen(p: Vector2) -> Vector2i:
	var sz := _stage.size
	return Vector2i(int(p.x / sz.x * 320.0), int(p.y / sz.y * 200.0))


func _stage_input(event: InputEvent) -> void:
	if campaign.busy:
		return
	if event is InputEventMouseMotion:
		var p := _to_screen(event.position)
		var hit := -1
		for k in range(_hotspots.size()):
			if _hotspots[k].rect.has_point(p):
				hit = k
		_set_focus(hit)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _focus >= 0:
			_activate(_focus)


func _unhandled_input(event: InputEvent) -> void:
	if campaign.busy:
		return
	if event.is_action_pressed("ui_focus_next") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down"):
		_set_focus((_focus + 1) % maxi(1, _hotspots.size()))
	elif event.is_action_pressed("ui_focus_prev") or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up"):
		_set_focus((_focus - 1 + _hotspots.size()) % maxi(1, _hotspots.size()))
	elif event.is_action_pressed("ui_accept") and _focus >= 0:
		_activate(_focus)
	elif event.is_action_pressed("pause"):
		campaign.save()
		quit_requested.emit()
	else:
		return
	get_viewport().set_input_as_handled()


func _set_focus(k: int) -> void:
	_focus = k if k < _hotspots.size() else -1
	if _focus < 0:
		_highlight.visible = false
		_label.text = ""
		return
	var r: Rect2i = _hotspots[_focus].rect
	var sc := _stage.size / Vector2(320, 200)
	_highlight.position = Vector2(r.position) * sc
	_highlight.size = Vector2(r.size) * sc
	_highlight.visible = true
	_label.text = _hotspots[_focus].label


func _activate(k: int) -> void:
	var gs = _hotspots[k].gf
	_set_focus(-1)
	await campaign.activate(gs)
	if is_inside_tree() and campaign.screen >= 0:
		_build_screen(campaign.screen)


# --- host interface for the campaign --------------------------------------------------

## Returns { accepted } (the yes / no answer, read by effects 14 / 15).
func play_conversation(n: int) -> Dictionary:
	var p = ConversationPlayer.new()
	p.campaign = campaign
	p.conv_index = n
	add_child(p)
	var r: Dictionary = await p.play()
	p.queue_free()
	return r


## Establishing shot n (gameflow effect 08): a short animated scene from
## OPTIONS.IFF (FORM ESTB / SHOT), played from its recorded timeline.
func play_cutscene(n: int) -> void:
	if not CutsceneVM.has_timeline("est%d" % n):
		await get_tree().process_frame
		return
	var v = CutsceneVM.new()
	v.file = "est%d" % n
	add_child(v)
	await v.play()
	v.queue_free()


## Story cut-scene MIDn with its recorded speech.
func play_story(n: int) -> void:
	# GAMEFLO2.IFF reuses base story numbers (2, 3, 5). Those are the ones the
	# add-on supplies its own art for (TO1MID1-3.PAK / TOMIDVOC.PAK /
	# MIDGAMS2.IFF). Every other number falls through to the original recorded
	# timeline or the base game's Midgame player.
	var addon_story: bool = campaign.tactical and n in [2, 3, 5] and Midgame.exists(n)
	if not addon_story and CutsceneVM.exists(n):
		var v = CutsceneVM.new()
		v.number = n
		add_child(v)
		await v.play()
		v.queue_free()
		return
	if not Midgame.exists(n) and not addon_story:
		push_warning("BASE: story %d is not available in this data set." % n)
		return
	var p = CutscenePlayer.new()
	p.number = n
	add_child(p)
	await p.play()
	p.queue_free()


## Transport between bases (effect 12 n): the original route animation on the
## world map, played from its recorded timeline.
func play_transport(n: int) -> void:
	if not CutsceneVM.has_timeline("trans%d" % n):
		toast("Transport %d is not recorded." % n)
		return
	var v = CutsceneVM.new()
	v.file = "trans%d" % n
	add_child(v)
	await v.play()
	v.queue_free()


## Gameflow effect 16: the weapon-loading screen. True when the player
## chooses to fly (the original's cockpit hotspot), false when they go back
## to the base. The flight itself starts after the effect list (fly_mission).
func choose_loadout(n: int) -> bool:
	var files: Array = campaign.mission_files()
	if n < 0 or n >= files.size() or files[n] == "":
		toast("Mission %d is not available." % n)
		return false
	# Automated runs (headless testing or --autopilot) skip the interactive
	# loadout screen and fly with the FORM LOAD preset effect 16/2b selected
	# (null = no preset, the aircraft default stands).
	var automated := DisplayServer.get_name() == "headless" or _auto_flag()
	if automated:
		campaign._pending_loadout = campaign.preset_loadout()
		return true
	# Structured briefing first (mission data), then the weapon loadout.
	var go_on: bool = await _show_briefing_screen(files[n])
	if not go_on:
		campaign._pending_loadout = null
		return false
	_show_loadout_screen(files[n])
	var went: bool = await _loadout_done
	if went:
		campaign._pending_loadout = _selected_loadout
	return went


## Flies mission n (after choose_loadout). Returns the flight report
## (FlightScene.campaign_report) or null = no such mission.
func fly_mission(n: int) -> Variant:
	var files: Array = campaign.mission_files()
	if n < 0 or n >= files.size() or files[n] == "":
		toast("Mission %d is not available." % n)
		return null
	_pending_mission_file = files[n]
	fly_requested.emit(_pending_mission_file)
	_pending_mission_file = ""
	var report = await flight_done
	return report


## Gameflow effects 19 / 13 / 1a / 17: the ledger ("ledger"), the kill board
## ("kills") or the weapons catalog ("catalog") over the base screen.
## Unattended runs see each for a moment only.
func show_office_screen(kind: String) -> void:
	var s = OfficeScreens.new()
	s.campaign = campaign
	s.kind = kind
	s.auto_close = DisplayServer.get_name() == "headless" or _auto_flag()
	add_child(s)
	await s.closed
	s.queue_free()


## Gameflow effect 18 n: base-screen music (sequence n of GAMEFLOW.ADL).
func play_music(n: int) -> void:
	Music.play("SOUND/GAMEFLOW.ADL", -1, n, true)


## Structured briefing (mission name, area, NAV route, opposition, wingman)
## shown after the fixer's briefing conversation. Returns true to continue
## to the loadout, false when the player goes back to the base.
func _show_briefing_screen(mission_file: String) -> bool:
	var b = BriefingScreen.new()
	b.setup(campaign, mission_file)
	add_child(b)
	var go: bool = await b.closed
	b.queue_free()
	return go


func _show_loadout_screen(mission_file: String) -> void:
	# Get mission data to determine aircraft
	var mission = SCData.mission(mission_file)
	var plane_model: String = "OBJECTS/F-16DES.IFF"
	if mission != null:
		var pp = mission.player_part()
		if pp != null:
			plane_model = "OBJECTS/%s.IFF" % pp.model
	
	# Build inventory from campaign (simplified - in full game this would come from ledger)
	var inventory: Dictionary = _build_inventory()
	
	_loadout_screen = LoadoutScreen.new()
	_loadout_screen.setup_for_mission(campaign, plane_model, inventory)
	_loadout_screen.fly_requested.connect(_on_loadout_fly_requested)
	_loadout_screen.back_requested.connect(_on_loadout_back_requested)
	add_child(_loadout_screen)
	
	# Hide base screen while loadout is shown
	_stage.visible = false
	_label.visible = false
	_highlight.visible = false


func _on_loadout_fly_requested(loadout: Dictionary) -> void:
	# Store the chosen loadout; campaign.apply_report() commits the remaining
	# inventory only after a non-aborted flight report.
	_selected_loadout = loadout
	_loadout_screen.queue_free()
	_loadout_screen = null
	_stage.visible = true
	_label.visible = true
	_loadout_done.emit(true)


func _on_loadout_back_requested() -> void:
	_loadout_screen.queue_free()
	_loadout_screen = null
	_stage.visible = true
	_label.visible = true
	_selected_loadout = {}
	# Signal that we're back (mission not flown)
	_loadout_done.emit(false)


func _build_inventory() -> Dictionary:
	# The stock is the campaign's own WEAPONS array (+0x261); only a fresh
	# campaign may fall back to twice the aircraft's original loadout.
	var inv := {}
	if campaign == null:
		return inv
	var model_data = SCData.model("OBJECTS/F-16DES.IFF")
	var defaults: Dictionary = Weapons.loadout(model_data) if model_data != null else {}
	for i in campaign.WEAPONS.size():
		var wname: String = campaign.WEAPONS[i]
		if not (Weapons.is_missile(wname) or Weapons.is_bomb(wname)):
			continue
		var stock: int = int(campaign.weapons[i]) if i < campaign.weapons.size() else 0
		if campaign.fresh_campaign and stock == 0:
			stock = int(defaults.get(wname, 0)) * 2
		inv[wname] = stock
	return inv


## Demo build: shown after the first mission has been flown successfully.
func end_demo() -> void:
	campaign.save()
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(560, 0)
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	box.add_child(UiTheme.title_label("END OF DEMO", 36))
	var text := Label.new()
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.text = "Mission accomplished, %s. That concludes the demo of Strike Commander Reforged.\n\nThe full game continues the Wildcats' campaign from here." % campaign.names.get("N", "Commander")
	box.add_child(text)
	var back := Button.new()
	back.text = "Main menu"
	back.pressed.connect(func(): quit_requested.emit())
	box.add_child(back)
	back.grab_focus()
