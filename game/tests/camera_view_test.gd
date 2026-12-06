## C key camera cycle covers the clean seat layout and keeps HUD off external views.
extends SceneTree


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var FlightScene = load("res://scripts/game/flight_scene.gd")
	var f = FlightScene.new()
	f.plane_model = "OBJECTS/F-16DES.IFF"
	f.camera_mode = 1
	root.add_child(f)
	await process_frame
	await physics_frame
	var failures := 0

	var seen: Array[String] = []
	for i in range(4):
		seen.append(f.rig.mode_name())
		f.rig.cycle()
		await process_frame
	var expected := ["Cockpit", "No cockpit", "Free orbit", "Chase"]
	if seen != expected:
		print("FAIL camera cycle: ", seen, " != ", expected)
		failures += 1
	if f.cockpit_model == null or not f.cockpit_model.visible:
		print("FAIL original cockpit missing in cockpit view")
		failures += 1
	var face = f.cockpit_instruments.get_node_or_null("face_raws") if f.cockpit_instruments != null else null
	if face == null or not face.visible:
		print("FAIL cockpit instruments hidden in cockpit view")
		failures += 1
	if f.cockpit_instruments.position != Vector3.ZERO:
		print("FAIL original cockpit instrument position changed")
		failures += 1

	# "No cockpit" = seat camera with floating instruments, but no pit mesh or legs.
	f.rig.mode = 2
	await process_frame
	await physics_frame
	if f.rig.mode_name() != "No cockpit":
		print("FAIL mode 2 name")
		failures += 1
	if f.rig.cockpit_model != null and f.rig.cockpit_model.visible:
		print("FAIL cockpit mesh visible in no-cockpit view")
		failures += 1
	if f.rig.pilot_node != null and f.rig.pilot_node.visible:
		print("FAIL pilot legs visible in no-cockpit view")
		failures += 1
	if face == null or not face.visible:
		print("FAIL radar instrument missing in no-cockpit view")
		failures += 1
	if f.cockpit_instruments.position.distance_to(f.cockpit_instruments.CLEAN_VIEW_OFFSET) > 0.01:
		print("FAIL no-cockpit instruments are not positioned in the lower view")
		failures += 1
	for instrument_name in ["face_alti", "face_speed", "face_mfd_l"]:
		var instrument = f.cockpit_instruments.get_node_or_null(instrument_name)
		if instrument == null or not instrument.visible:
			print("FAIL no-cockpit instrument missing: ", instrument_name)
			failures += 1
	if f.hud == null or not is_instance_valid(f.hud):
		print("FAIL HUD missing")
		failures += 1
	elif f.hud.get_parent() == null or f.hud.get_parent().name != "HUDFramebuffer":
		print("FAIL no-cockpit HUD is not attached to its world-space framebuffer")
		failures += 1
	elif f.cockpit_instruments.hud_quad == null or not f.cockpit_instruments.hud_quad.visible:
		print("FAIL no-cockpit HUD glass is not visible")
		failures += 1
	else:
		var hud_in_camera: Vector3 = f.rig.camera.global_transform.affine_inverse() * f.cockpit_instruments.hud_quad.global_position
		if hud_in_camera.z >= -0.5:
			print("FAIL no-cockpit HUD is not ahead of the pilot view: ", hud_in_camera)
			failures += 1
	for exterior_mode in [0, 3]:
		f.rig.mode = exterior_mode
		await process_frame
		await physics_frame
		if f.hud.visible:
			print("FAIL screen HUD visible in external camera mode ", exterior_mode)
			failures += 1
		if f.cockpit_instruments.hud_quad.visible:
			print("FAIL aircraft-mounted HUD visible in external camera mode ", exterior_mode)
			failures += 1
		if face != null and face.visible:
			print("FAIL cockpit instruments visible in external camera mode ", exterior_mode)
			failures += 1
	f.rig.mode = 2
	await process_frame
	await physics_frame
	f.vr_active = true
	f.rig.vr_active = true
	await process_frame
	await process_frame
	if f.cockpit_instruments.hud_quad.visible:
		print("FAIL duplicate aircraft HUD visible with the regular VR composition HUD")
		failures += 1
	f.sbs_mode = true
	f.rig.sbs_mode = true
	await process_frame
	await process_frame
	if not f.cockpit_instruments.hud_quad.visible:
		print("FAIL SBS flight HUD glass hidden")
		failures += 1
	if f.hud.get_parent() == null or f.hud.get_parent().name != "HUDFramebuffer":
		print("FAIL SBS flight HUD not rendered into the aircraft-mounted framebuffer")
		failures += 1
	f.vr_active = false
	f.rig.vr_active = false
	f.sbs_mode = false
	f.rig.sbs_mode = false

	# Any alternate cockpit shell follows the same camera visibility contract.
	var alternate_shell := Node3D.new()
	f.player.add_child(alternate_shell)
	f.rig.cockpit_model = null
	f.rig.cockpit_shell = alternate_shell
	f.rig.mode = 1
	await process_frame
	await physics_frame
	if not alternate_shell.visible:
		print("FAIL alternate cockpit shell hidden in cockpit view")
		failures += 1
	f.rig.mode = 2
	await process_frame
	await physics_frame
	if alternate_shell.visible:
		print("FAIL alternate cockpit shell visible in no-cockpit view")
		failures += 1
	f.free()
	await process_frame

	print("camera_view_test failures=", failures)
	quit(failures)
