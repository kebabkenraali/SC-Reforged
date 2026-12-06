## VR support: OpenXR interface is detected and --vr is harmless without a
## runtime. In a headless machine initialize() returns false; the game must
## stay playable and the cockpit camera must still work.
extends SceneTree


class InputRecorder:
	extends Control
	var button_events: Array[InputEventMouseButton] = []

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			button_events.append(event)


func _initialize() -> void:
	await process_frame
	var failures := 0
	var xr_iface = XRServer.find_interface("OpenXR")
	if xr_iface == null:
		print("FAIL OpenXR interface not registered")
		failures += 1
	else:
		# Do not call initialize() in a headless test: without a runtime it
		# leaks OpenXR interaction/profile RIDs at exit.
		print("OpenXR interface registered (headset runtime needed to activate)")
	var FlightScene = load("res://scripts/game/flight_scene.gd")
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var f = FlightScene.new()
	f.plane_model = "OBJECTS/F-16DES.IFF"
	f.camera_mode = 1
	f.vr_active = false
	root.add_child(f)
	await process_frame
	await physics_frame
	if f.cockpit_model == null or f.rig == null:
		print("FAIL cockpit not usable without VR runtime")
		failures += 1
	else:
		var cam: Transform3D = f.rig.camera.global_transform
		if not is_finite(cam.origin.x) or not is_finite(cam.origin.y) or not is_finite(cam.origin.z):
			print("FAIL camera transform non-finite")
			failures += 1
	f.free()

	# With vr_active the rig must build an XROrigin3D + XRCamera3D pair and
	# keep the origin in sync with the view transform.
	var v = FlightScene.new()
	v.plane_model = "OBJECTS/F-16DES.IFF"
	v.camera_mode = 1
	v.vr_active = true
	root.add_child(v)
	await process_frame
	await physics_frame
	if v.rig == null or v.rig.xr_origin == null or v.rig.xr_camera == null:
		print("FAIL XR origin/camera nodes not created")
		failures += 1
	elif not v.rig.xr_camera.current:
		print("FAIL XRCamera3D not current")
		failures += 1
	else:
		var cam_t: Transform3D = v.rig.camera.global_transform
		var org_t: Transform3D = v.rig.xr_origin.global_transform
		if cam_t.origin.distance_to(org_t.origin) > 0.01:
			print("FAIL XR origin not synced to camera")
			failures += 1
	v.free()

	# SBS controller input must use the visible world-space quad, not the hidden
	# composition layer, and that quad remains the HUD's render path in flight.
	var Main = load("res://scripts/main.gd")
	var main = Main.new()
	main.vr_available = true
	main.sbs_mode = true
	main.vr_layer = OpenXRCompositionLayerQuad.new()
	main.add_child(main.vr_layer)
	var panel_root := Node3D.new()
	root.add_child(panel_root)
	main.sbs_panel = MeshInstance3D.new()
	main.sbs_panel.visible = false
	panel_root.add_child(main.sbs_panel)
	main.sbs_panel.position = Vector3(0, 1.6, -2)
	var panel_mesh := QuadMesh.new()
	panel_mesh.size = Vector2(4.5, 2.4)
	main.sbs_panel.mesh = panel_mesh
	main.ui_viewport = SubViewport.new()
	main.ui_viewport.size = root.size
	main.ui_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(main.ui_viewport)
	var input_recorder := InputRecorder.new()
	input_recorder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	input_recorder.mouse_filter = Control.MOUSE_FILTER_STOP
	main.ui_viewport.add_child(input_recorder)
	main.vr_pointer = XRController3D.new()
	panel_root.add_child(main.vr_pointer)
	main.vr_pointer.global_transform = Transform3D(Basis.IDENTITY, Vector3(0, 1.6, 1))
	await process_frame
	main._set_vr(true)
	main.vr_active = true
	if not main.sbs_panel.visible or main.vr_layer.visible:
		print("FAIL SBS flight keeps its visible HUD panel")
		failures += 1
	var center_uv: Vector2 = main._sbs_panel_intersects_ray(Vector3(0, 1.6, 1), Vector3(0, 0, -1))
	var offset_uv: Vector2 = main._sbs_panel_intersects_ray(Vector3(1.125, 2.2, 1), Vector3(0, 0, -1))
	if center_uv.distance_to(Vector2(0.5, 0.5)) > 0.001:
		print("FAIL SBS center ray maps to the viewport center: ", center_uv)
		failures += 1
	if offset_uv.distance_to(Vector2(0.75, 0.25)) > 0.001:
		print("FAIL SBS panel hit maps local coordinates to viewport UV: ", offset_uv)
		failures += 1
	var missed_uv: Vector2 = main._sbs_panel_intersects_ray(Vector3(3, 1.6, 1), Vector3(0, 0, -1))
	if missed_uv.x >= 0.0 or missed_uv.y >= 0.0:
		print("FAIL SBS ray outside the quad is rejected: ", missed_uv)
		failures += 1
	main._vr_ui_pointer(true)
	await process_frame
	var press_state: bool = main._vr_pressed
	main.vr_pointer.global_position = Vector3(3, 1.6, 1)
	main._vr_ui_pointer(true)
	await process_frame
	var press_seen := false
	var release_seen := false
	var press_position := Vector2(-1, -1)
	var release_position := Vector2(-1, -1)
	for event in input_recorder.button_events:
		if event.pressed:
			press_seen = true
			press_position = event.position
		else:
			release_seen = true
			release_position = event.position
	if not press_state:
		print("FAIL SBS controller trigger marks the pointer pressed")
		failures += 1
	if not press_seen:
		print("FAIL SBS controller trigger press reaches the viewport control")
		failures += 1
	elif press_position.distance_to(Vector2(main.ui_viewport.size) * 0.5) > 0.01:
		print("FAIL SBS controller trigger press reaches the control at the cursor: ", press_position)
		failures += 1
	if not release_seen:
		print("FAIL SBS off-panel ray releases the held controller click")
		failures += 1
	elif release_position.distance_to(Vector2(main.ui_viewport.size) * 0.5) > 0.01:
		print("FAIL SBS off-panel release uses last cursor position: ", release_position)
		failures += 1
	if main._vr_pressed:
		print("FAIL SBS off-panel ray clears the held pointer state")
		failures += 1
	main.ui_viewport.free()
	main.free()
	panel_root.free()

	print("vr_test failures=", failures)
	quit(failures)
