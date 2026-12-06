## Cockpit window layout test: radar on the upper-left round scope, stores on the left MFD,
## live tracking window only in Arcade mode, event window in both modes.
extends SceneTree

var failures := 0


class FakeTerrain extends RefCounted:
	func height_at(_x: float, _z: float) -> float:
		return 0.0


class FakeScene extends Node:
	var terrain = FakeTerrain.new()


func _initialize() -> void:
	await process_frame
	var host := FakeScene.new()
	root.add_child(host)
	var aircraft := Node3D.new()
	root.add_child(aircraft)
	var inst = preload("res://scripts/game/cockpit_instruments.gd").new()
	aircraft.add_child(inst)
	inst.setup(null, Vector3.ZERO)
	var windows = preload("res://scripts/game/cockpit_windows.gd").new()
	inst.add_child(windows)
	windows.setup(host, Vector3.ZERO, aircraft, true)

	# Original cockpit layout: radar on the round scope, stores on the left MFD.
	var stores_material: StandardMaterial3D = inst.get_node("face_mfd_l").material_override
	_check(inst.stores_viewport != null
		and stores_material.albedo_texture == inst.stores_viewport.get_texture(),
		"weapon pictograms render on the left MFD")
	var right_material: StandardMaterial3D = inst.get_node("face_mfd_r").material_override
	_check(inst.stores_viewport != null
		and right_material.albedo_texture != inst.stores_viewport.get_texture(),
		"weapon display is not duplicated on the right MFD")
	var radar_face: MeshInstance3D = inst.get_node("face_raws")
	var radar_material: StandardMaterial3D = radar_face.material_override
	_check(inst.radar_scope.get_parent() == inst.radar_viewport
		and radar_material.albedo_texture == inst.radar_viewport.get_texture()
		and inst.radar_viewport.transparent_bg,
		"radar scope renders into the round-scope framebuffer")
	var left_material: StandardMaterial3D = (inst.get_node("face_mfd_l").material_override as StandardMaterial3D)
	_check(left_material.albedo_texture != inst.radar_viewport.get_texture(),
		"radar is not duplicated on the lower-left MFD")

	# Tracking window: Arcade only.
	var dummy := Node3D.new()
	aircraft.add_child(dummy)
	windows.show_missile(dummy, dummy, "AIM-9")
	await process_frame
	_check(windows.track_quad != null and windows.track_quad.visible, "Arcade tracking window visible")
	_check(windows.ccrp_overlay != null and windows.ccrp_overlay.get_parent() == windows.track_vp,
		"CCRP overlay attached to tracking viewport")
	windows.set_arcade(false)
	await process_frame
	_check(not windows.track_quad.visible, "Realistic tracking window hidden")
	windows.set_arcade(true)
	var bomb = preload("res://scripts/game/bomb.gd").new()
	aircraft.add_child(bomb)
	bomb.spec = {"drag": 0.004}
	bomb.global_position = Vector3(0, 100, 0)
	bomb.velocity = Vector3(0, -50, 0)
	windows.show_bomb(bomb, "MK-82")
	await process_frame
	_check(windows.track_quad.visible and windows.track_title.begins_with("BOMB"), "bomb tracking window")
	_check(windows.impact != null and is_instance_valid(windows.impact)
		and windows.impact.global_position.distance_to(Vector3.ZERO) < 1.0,
		"bomb impact marker follows predicted impact")
	windows.hide_all()
	windows.show_event("Test event", 4.0)
	await process_frame
	_check(windows.event_quad.visible and windows.event_label.text == "Test event", "event window in Realistic mode")

	# Mode values from Settings (session override, no disk write).
	var settings := root.get_node("Settings")
	settings.mode_override = "arcade"
	_check(settings.is_arcade() and settings.mode_name() == "arcade", "arcade override")
	settings.mode_override = "realistic"
	_check(not settings.is_arcade(), "realistic override")
	settings.mode_override = ""

	print("cockpit_windows_test failures=%d" % failures)
	quit(failures)


func _check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		print("FAIL: ", what)
