## C key camera cycle covers the clean seat layout and keeps HUD off external views.
extends SceneTree


class FakeTarget extends Node3D:
	var alive := true


class FakeMissile extends Node3D:
	var alive := true
	var target: Node3D = null

	func step(_dt: float, _terrain) -> bool:
		return true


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
	var expected := ["Cockpit", "No cockpit", "Free orbit", "Target view"]
	if seen != expected:
		print("FAIL camera cycle: ", seen, " != ", expected)
		failures += 1
	f.rig.mode = 1   # back to the cockpit for the seat checks below
	await process_frame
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
	# Original camera keys F7/F9/F10 (manual p. 51).
	var CamRig = load("res://scripts/game/camera_rig.gd")
	f.rig.go(CamRig.Mode.COCKPIT)
	var foe := FakeTarget.new()
	f.add_child(foe)
	foe.global_position = f.player.global_position + Vector3(0, 0, -200)
	f.player_lock = foe
	f._target_camera()
	await process_frame
	if f.rig.mode != CamRig.Mode.TARGET or f.rig.target_view_flip:
		print("FAIL F7 target view")
		failures += 1
	f._target_camera()
	await process_frame
	if not f.rig.target_view_flip:
		print("FAIL F7 second press reverses the view")
		failures += 1
	f.player_lock = foe
	f._victim_camera()
	if f.rig.mode != CamRig.Mode.VICTIM:
		print("FAIL F9 victim view")
		failures += 1
	f._victim_camera()
	if f.rig.mode != CamRig.Mode.COCKPIT:
		print("FAIL F9 toggles victim view off")
		failures += 1
	f._weapon_camera()
	if f.rig.mode != CamRig.Mode.COCKPIT:
		print("FAIL F10 without a weapon stays in cockpit")
		failures += 1
	var shot := FakeMissile.new()
	f.add_child(shot)
	f.missiles_in_flight.append(shot)
	f._weapon_camera()
	await process_frame
	if f.rig.mode != CamRig.Mode.WEAPON:
		print("FAIL F10 weapon view")
		failures += 1
	f._weapon_camera()
	if f.rig.mode != CamRig.Mode.COCKPIT:
		print("FAIL F10 toggles weapon view off")
		failures += 1
	f.player_lock = null
	foe.queue_free()
	f.missiles_in_flight.erase(shot)
	shot.queue_free()
	f.rig.go(CamRig.Mode.COCKPIT)

	# Autoland cinematic: after the follow phase the runway-side camera pans
	# to TRACK the jet (no long empty-runway stare) and punches in telephoto
	# as it closes; stopping restores the base FOV.
	var jet := FakeTarget.new()
	root.add_child(jet)
	var thr := Vector3.ZERO
	var land_dir := Vector3(0, 0, 1)
	jet.global_position = thr - land_dir * 3000.0 + Vector3(0, 250, 0)
	var old_target = f.rig.target
	f.rig.target = jet
	var base_fov: float = f.rig.fov
	f.rig.start_landing_anim(thr, land_dir, 0.0)
	for i in range(14):
		f.rig._landing_anim(0.5)
		await process_frame
	var to_jet: Vector3 = (jet.global_position - f.rig.camera.global_position).normalized()
	if -f.rig.camera.global_transform.basis.z.dot(to_jet) < 0.85:
		print("FAIL landing camera does not track the distant jet")
		failures += 1
	jet.global_position = thr - land_dir * 250.0 + Vector3(0, 40, 0)
	for i in range(4):
		f.rig._landing_anim(0.5)
		await process_frame
	if f.rig.camera.fov >= base_fov - 5.0:
		print("FAIL landing telephoto punch-in: fov=", f.rig.camera.fov)
		failures += 1
	f.rig.stop_landing_anim()
	if absf(f.rig.camera.fov - base_fov) > 0.01:
		print("FAIL landing fov not restored: ", f.rig.camera.fov)
		failures += 1
	f.rig.target = old_target
	jet.queue_free()

	f.free()
	await process_frame

	print("camera_view_test failures=", failures)
	quit(failures)
