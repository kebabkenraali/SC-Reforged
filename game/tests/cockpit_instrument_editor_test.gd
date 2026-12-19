extends SceneTree

const CockpitInstrumentEditor := preload("res://scripts/ui/cockpit_instrument_editor.gd")

var failures := 0


func _check(name: String, ok: bool, detail := "") -> void:
	if ok:
		print("PASS ", name)
	else:
		failures += 1
		print("FAIL ", name, " ", detail)


func _key(k: Key, shift := false) -> InputEventKey:
	var e := InputEventKey.new()
	e.pressed = true
	e.echo = false
	e.physical_keycode = k
	e.keycode = k
	e.shift_pressed = shift
	return e


func _initialize() -> void:
	var root := Node3D.new()
	root.name = "CockpitInstrumentEditorTestRoot"
	self.root.add_child(root)
	var speed := MeshInstance3D.new()
	speed.name = "speed"
	speed.position = Vector3(1.0, 2.0, 3.0)
	root.add_child(speed)
	var comm := Label3D.new()
	comm.name = "comm"
	comm.position = Vector3(4.0, 5.0, 6.0)
	root.add_child(comm)

	var editor = CockpitInstrumentEditor.new()
	self.root.add_child(editor)
	# SceneTree._initialize can run before automatic child-ready ordering;
	# make the standalone test deterministic. In-game _ready is automatic.
	editor._ready()
	editor.setup(root, "f16")
	_check("layout keys are aircraft-scoped", editor._key_for(speed).begins_with("f16/"), editor._key_for(speed))
	# Legacy shared layout (saved before the per-aircraft split) still resolves.
	editor._saved_layout = {"CockpitInstrumentEditorTestRoot/speed": {"pos": [9.0, 9.0, 9.0], "scale": [1.0, 1.0, 1.0]}}
	var legacy = editor._saved_entry("f16/CockpitInstrumentEditorTestRoot/speed")
	_check("legacy shared layout still resolves", legacy is Dictionary and legacy["pos"] == [9.0, 9.0, 9.0], str(legacy))
	editor._saved_layout = {}

	_check("num5 opens", editor.handle_input(_key(KEY_5)) and editor.active)
	_check("instruments collected", editor.instruments.size() == 2, str(editor.instruments.size()))
	_check("menu visible", editor._menu != null and editor._menu.visible)
	var first_name: String = editor.instruments[editor.selected_index].name
	_check("first selected instrument", first_name != "", first_name)

	var before: Vector3 = editor.instruments[editor.selected_index].position
	_check("arrow left consumed", editor.handle_input(_key(KEY_LEFT)))
	var after: Vector3 = editor.instruments[editor.selected_index].position
	_check("arrow left adjusts X one at a time", after == before + Vector3.LEFT * CockpitInstrumentEditor.STEP, str(after - before))

	var old_index: int = editor.selected_index
	_check("tab consumed", editor.handle_input(_key(KEY_TAB)))
	_check("tab selects next instrument", editor.instruments.size() < 2 or editor.selected_index != old_index)
	check_shift_tab(editor)

	_check("num7 accepts", editor.handle_input(_key(KEY_7)) and not editor.active)
	var saved = editor._saved_layout
	_check("num7 saves layout", saved is Dictionary and not saved.is_empty(), str(saved))
	_check("menu hidden after accept", editor._menu != null and not editor._menu.visible)

	root.queue_free()
	editor.queue_free()
	print("cockpit_instrument_editor_test failures=%d" % failures)
	quit(failures)


func check_shift_tab(editor) -> void:
	var before_index: int = editor.selected_index
	if editor.handle_input(_key(KEY_TAB, true)):
		_check("shift-tab returns selection", editor.instruments.size() < 2 or editor.selected_index != before_index or editor.instruments.size() == 1)
	else:
		_check("shift-tab consumed", false)
