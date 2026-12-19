## In-game cockpit instrument layout editor.
##
## NUM 5 opens. Adjust one instrument at a time:
##   arrows: X/Y, PageUp/PageDown: depth (Z), Tab/Shift+Tab: select
##   Shift: fine step, Ctrl: coarse step
## NUM 7 accepts and saves. Esc cancels unsaved changes.
##
## Saved positions are remake-only data in user://settings.cfg; original
## Strike Commander data is never modified.
##
## Layout keys are scoped per aircraft layout family ("f16/...", "f22/..."),
## so moving an instrument in one aircraft does not move it in the other.
extends CanvasLayer

const SETTINGS_SECTION := "cockpit"
const SETTINGS_KEY := "instrument_layout"
const STEP := 0.05
const STEP_FINE := 0.01
const STEP_COARSE := 0.25
const SCALE_STEP := 0.02
const SCALE_STEP_FINE := 0.005
const SCALE_STEP_COARSE := 0.1

var active := false
var target_root: Node3D = null
var instruments: Array[Node3D] = []
var selected_index := 0
var _menu: Label = null
var _highlight: MeshInstance3D = null
var _original_positions: Dictionary = {}
var _saved_layout: Dictionary = {}
## Aircraft layout family ("f16"/"f22") that scopes saved keys; empty = old shared keys.
var _scope := ""

const EXCLUDED_NAMES := [
	"CockpitWindows", "CockpitInstrumentEditor", "CockpitInstrumentHighlight", "main_panel", "lower_mask",
	"glareshield", "glare_lip", "lower_rail", "floor", "canopy_bow",
	"canopy_rail_-1", "canopy_rail_1", "stick", "throttle", "hud_viewport",
	"hud_quad", "HUDGlass", "HUDFramebuffer", "console_-1", "console_1",
	"console_top_-1", "console_top_1", "knee_-1", "knee_1",
]

# Every individual Node3D unit is adjustable; excluded shells/framebuffers/
# CockpitWindows/highlight are filtered in _collect/EXCLUDED_NAMES.
const INSTRUMENT_NAMES := [
	"raws", "alti", "speed", "mfd_l", "mfd_r", "comm", "warning",
	"ADI", "MFD_L", "MFD_R", "WEAPONS", "rwr", "adi", "mwarn",
]


## Adjustable units: the face_<key> display of every instrument, plus the
## standalone 3D cockpit screens. Bezel plates follow their face (see _move).
func _is_instrument(node: Node) -> bool:
	if not (node is Node3D):
		return false
	var n := String(node.name)
	if n.begins_with("bezel_"):
		return false
	if n.begins_with("face_"):
		n = n.substr(5)
	return n in INSTRUMENT_NAMES


func _ready() -> void:
	layer = 127
	process_mode = Node.PROCESS_MODE_ALWAYS
	_menu = Label.new()
	_menu.name = "CockpitInstrumentEditorMenu"
	_menu.visible = false
	_menu.position = Vector2(24.0, 24.0)
	_menu.size = Vector2(560.0, 240.0)
	_menu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_menu.modulate = Color.WHITE
	add_child(_menu)


func setup(root: Node3D, scope := "") -> void:
	target_root = root
	_scope = scope
	_saved_layout = _read_saved_layout()
	_rebuild_targets()
	# In headless (test) mode, skip saved layout so the approved layout wins.
	if DisplayServer.get_name() != "headless":
		apply_saved_positions()
	if active:
		_original_positions = _current_positions()
		_show_menu()


func apply_saved_positions() -> void:
	_saved_layout = _read_saved_layout()
	_rebuild_targets()
	for node in instruments:
		# Nodes with a fixed design position (e.g. the upper-left comm panel)
		# ignore the saved layout.
		if node.has_meta("layout_locked"):
			continue
		var key := _key_for(node)
		var p = _saved_entry(key)
		if p != null:
			if p is Dictionary:
				if p.has("pos") and p["pos"] is Array and p["pos"].size() >= 3:
					var pos: Vector3 = Vector3(float(p["pos"][0]), float(p["pos"][1]), float(p["pos"][2]))
					node.position = pos
				if p.has("scale") and p["scale"] is Array and p["scale"].size() >= 3:
					var sc: Vector3 = Vector3(float(p["scale"][0]), float(p["scale"][1]), float(p["scale"][2]))
					node.scale = sc
			elif p is Array and p.size() >= 3:
				# Backward-compatible: legacy layout stored only [x, y, z].
				node.position = Vector3(float(p[0]), float(p[1]), float(p[2]))


## Saved entry for a scoped key, falling back to the pre-scoping shared key
## so layouts saved before the split keep working (and are re-saved scoped).
func _saved_entry(key: String):
	if _saved_layout.has(key):
		return _saved_layout[key]
	if _scope != "":
		var prefix := _scope + "/"
		if key.begins_with(prefix):
			var legacy := key.substr(prefix.length())
			if _saved_layout.has(legacy):
				return _saved_layout[legacy]
	return null


func _read_saved_layout() -> Dictionary:
	var settings_node: Node = _settings()
	if settings_node == null:
		return {}
	var saved = settings_node.call("get_value", SETTINGS_SECTION, SETTINGS_KEY, {})
	return saved.duplicate() if saved is Dictionary else {}


func _settings() -> Node:
	if not is_inside_tree():
		return null
	var tree: SceneTree = get_tree()
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("Settings")


func _input(event: InputEvent) -> void:
	if handle_input(event):
		get_viewport().set_input_as_handled()


func handle_input(event: InputEvent) -> bool:
	if not event is InputEventKey or not event.pressed or event.echo:
		return false
	var key: Key = event.physical_keycode
	var key_name: Key = event.keycode

	if key == KEY_5 or key == KEY_KP_5 or key_name == KEY_5 or key_name == KEY_KP_5:
		if active:
			_cancel()
		else:
			_open()
		return true

	if not active:
		return false

	if key == KEY_7 or key == KEY_KP_7 or key_name == KEY_7 or key_name == KEY_KP_7:
		_accept()
		return true
	if key == KEY_ESCAPE:
		_cancel()
		return true
	if key == KEY_TAB:
		_select(event.shift_pressed, -1 if event.shift_pressed else 1)
		return true
	if instruments.is_empty():
		_show_menu()
		return true

	var step: float = STEP
	if event.shift_pressed:
		step = STEP_FINE
	if event.ctrl_pressed:
		step = STEP_COARSE
	var scale_step: float = SCALE_STEP
	if event.shift_pressed:
		scale_step = SCALE_STEP_FINE
	if event.ctrl_pressed:
		scale_step = SCALE_STEP_COARSE

	match key:
		KEY_LEFT:
			_move(Vector3.LEFT * step)
			return true
		KEY_RIGHT:
			_move(Vector3.RIGHT * step)
			return true
		KEY_UP:
			_move(Vector3.UP * step)
			return true
		KEY_DOWN:
			_move(Vector3.DOWN * step)
			return true
		KEY_PAGEUP:
			_move(Vector3.BACK * step)   # +Z; aircraft forward is -Z
			return true
		KEY_PAGEDOWN:
			_move(Vector3.FORWARD * step)  # -Z; toward the pilot eye/panel
			return true
		KEY_PLUS, KEY_KP_ADD, KEY_EQUAL:
			_scale(Vector3.ONE * scale_step)
			return true
		KEY_MINUS, KEY_KP_SUBTRACT:
			_scale(Vector3.ONE * -scale_step)
			return true
		KEY_HOME:
			_restore_selected_original()
			return true
		_:
			return false
	return false


func _open() -> void:
	_rebuild_targets()
	selected_index = 0
	_original_positions = _current_positions()
	active = true
	_show_menu()


func _accept() -> void:
	_save_layout()
	active = false
	if _menu != null:
		_menu.visible = false
	_update_highlight()


func _cancel() -> void:
	_restore_original_positions()
	active = false
	if _menu != null:
		_menu.visible = false
	_update_highlight()


func _move(delta: Vector3) -> void:
	if instruments.is_empty():
		return
	selected_index = clampi(selected_index, 0, instruments.size() - 1)
	var node: Node3D = instruments[selected_index]
	node.position += delta
	# The backing plate and the value/title labels belong to the same unit.
	for twin in _group_twins(node):
		twin.position += delta
	_show_menu()


## Nodes that must move with `node`: its bezel plate and the <key>_* labels.
func _group_twins(node: Node3D) -> Array:
	var out: Array = []
	var n := String(node.name)
	if not n.begins_with("face_"):
		return out
	var key := n.substr(5)
	var parent := node.get_parent()
	if parent == null:
		return out
	for child in parent.get_children():
		if child == node or not (child is Node3D):
			continue
		var cn := String(child.name)
		if cn == "bezel_" + key or cn.begins_with(key + "_"):
			out.append(child)
	return out


func _scale(delta: Vector3) -> void:
	if instruments.is_empty():
		return
	selected_index = clampi(selected_index, 0, instruments.size() - 1)
	var node: Node3D = instruments[selected_index]
	var s := node.scale + delta
	s.x = maxf(s.x, 0.05)
	s.y = maxf(s.y, 0.05)
	s.z = maxf(s.z, 0.05)
	node.scale = s
	_show_menu()


func _select(_shift: bool, delta: int) -> void:
	if instruments.is_empty():
		return
	selected_index = wrapi(selected_index + delta, 0, instruments.size())
	_show_menu()


func _restore_selected_original() -> void:
	if instruments.is_empty():
		return
	var node: Node3D = instruments[selected_index]
	var key := _key_for(node)
	if _original_positions.has(key):
		var orig = _original_positions[key]
		node.position = orig["pos"] if orig is Dictionary and orig.has("pos") else orig
		if orig is Dictionary and orig.has("scale"):
			node.scale = orig["scale"]
	_show_menu()


func _restore_original_positions() -> void:
	for key in _original_positions:
		var node: Node3D = _find_by_key(key)
		if node != null:
			var orig = _original_positions[key]
			if orig is Dictionary and orig.has("pos"):
				node.position = orig["pos"]
			else:
				node.position = orig
			if orig is Dictionary and orig.has("scale"):
				node.scale = orig["scale"]


func _save_layout() -> void:
	var layout := _read_saved_layout()
	for node in instruments:
		var key := _key_for(node)
		layout[key] = {"pos": [node.position.x, node.position.y, node.position.z], "scale": [node.scale.x, node.scale.y, node.scale.z]}
	_saved_layout = layout
	var settings_node: Node = _settings()
	if settings_node != null:
		settings_node.call("set_value", SETTINGS_SECTION, SETTINGS_KEY, layout)


func _current_positions() -> Dictionary:
	var out := {}
	for node in instruments:
		out[_key_for(node)] = {"pos": node.position, "scale": node.scale}
	return out


func _find_by_key(key: String) -> Node3D:
	for node in instruments:
		if _key_for(node) == key:
			return node
	return null


func _key_for(node: Node3D) -> String:
	var root_name: String = target_root.name if target_root != null else ""
	var base := "%s/%s" % [root_name, node.name]
	return _scope + "/" + base if _scope != "" else base


func _rebuild_targets() -> void:
	instruments.clear()
	if target_root == null or not is_instance_valid(target_root):
		return
	for child in target_root.get_children():
		_collect(child)
	instruments.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.name < b.name)
	if selected_index >= instruments.size():
		selected_index = 0


func _collect(node: Node) -> void:
	if node.name in EXCLUDED_NAMES or node.name == "CockpitInstrumentEditorMenu":
		return
	if node.name == "CockpitWindows":
		return
	if node.has_meta("layout_locked"):
		return   # fixed design position, not user-adjustable
	if _is_instrument(node):
		instruments.append(node)
	for child in node.get_children():
		_collect(child)




func _update_highlight() -> void:
	var highlight := _ensure_highlight()
	if highlight == null:
		return
	highlight.visible = active and not instruments.is_empty() and target_root != null
	if not highlight.visible:
		return
	var node: Node3D = instruments[clampi(selected_index, 0, instruments.size() - 1)]
	highlight.position = node.position
	highlight.rotation = node.rotation
	highlight.scale = Vector3(1.25, 1.25, 0.08)


func _ensure_highlight() -> MeshInstance3D:
	if target_root == null or not is_instance_valid(target_root):
		return null
	if _highlight == null or not is_instance_valid(_highlight):
		_highlight = MeshInstance3D.new()
		_highlight.name = "CockpitInstrumentHighlight"
		_highlight.visible = false
		_highlight.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mesh := TorusMesh.new()
		mesh.inner_radius = 0.86
		mesh.outer_radius = 1.0
		mesh.ring_segments = 48
		mesh.rings = 8
		_highlight.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(1.0, 0.0, 0.0, 0.95)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.no_depth_test = true
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		mat.render_priority = 126
		_highlight.material_override = mat
		target_root.add_child(_highlight)
	elif _highlight.get_parent() != target_root:
		_highlight.reparent(target_root)
	return _highlight


func _show_menu() -> void:
	_update_highlight()
	if _menu == null:
		return
	_menu.visible = active
	if not active or instruments.is_empty():
		_menu.text = "COCKPIT INSTRUMENTS\nNo adjustable instruments found.\n5 close; 7 accept"
		return
	selected_index = clampi(selected_index, 0, instruments.size() - 1)
	var node: Node3D = instruments[selected_index]
	var p: Vector3 = node.position
	_menu.text = (
		"COCKPIT INSTRUMENTS  [%d/%d]\n" +
		"%s  pos=(%.3f, %.3f, %.3f)\n\n" +
		"Arrows: X/Y   PgUp/PgDn: Z   Tab/Shift+Tab: next/prev\n" +
		"Shift: fine 0.01   Ctrl: coarse 0.25   Home: reset selected\n" +
		"Scale: +/-   5 close (cancel open)   7 accept + save   Esc cancel"
	) % [selected_index + 1, instruments.size(), node.name, p.x, p.y, p.z]
