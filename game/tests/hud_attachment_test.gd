## Cockpit HUD must be attached to the aircraft, not locked to the screen:
## turning the head moves the camera but not the gauge mesh or its labels.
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
	var inst = f.cockpit_instruments
	if inst == null or inst.quads.is_empty():
		print("FAIL no 3D instruments")
		quit(1)
		return
	for overlay_name in ["hud_g", "hud_heading", "hud_range", "hud_warning", "hud_in_range", "hud_closure", "hud_waypoint"]:
		if inst.get_node_or_null(overlay_name) != null:
			print("FAIL duplicate 3D HUD label: ", overlay_name)
			failures += 1
	var radar_face: MeshInstance3D = inst.get_node("face_raws")
	var radar_material := radar_face.material_override as StandardMaterial3D
	# The pilot-approved layout places the scope at the pilot's left; it is
	# derived from the original RAWS INFO position and then tuned in-game.
	if radar_face.position.distance_to(inst.APPROVED_LAYOUT["face_raws"].pos) > 0.01:
		print("FAIL round-scope radar is not at the approved position")
		failures += 1
	if radar_face.position.x >= 0.0:
		print("FAIL radar scope is not on the pilot's left: ", radar_face.position)
		failures += 1
	if radar_material == null or radar_material.albedo_texture != inst.radar_viewport.get_texture():
		print("FAIL upper-left round scope is not displaying the live radar viewport")
		failures += 1
	if radar_material == null or not radar_material.no_depth_test:
		print("FAIL round-scope radar is occluded by the original cockpit mesh")
		failures += 1
	var left_mfd_material := (inst.get_node("face_mfd_l").material_override as StandardMaterial3D)
	if left_mfd_material != null and left_mfd_material.albedo_texture == inst.radar_viewport.get_texture():
		print("FAIL live radar is still assigned to the lower-left MFD")
		failures += 1
	var stores_face: MeshInstance3D = inst.get_node("face_mfd_l")
	var stores_material := stores_face.material_override as StandardMaterial3D
	if inst.stores_viewport == null or stores_material == null \
		or stores_material.albedo_texture != inst.stores_viewport.get_texture():
		print("FAIL weapon icons are not rendered on the left MFD")
		failures += 1
	var right_mfd_material := (inst.get_node("face_mfd_r").material_override as StandardMaterial3D)
	if right_mfd_material != null and inst.stores_viewport != null \
		and right_mfd_material.albedo_texture == inst.stores_viewport.get_texture():
		print("FAIL weapon display is still assigned to the right MFD")
		failures += 1
	if inst.altitude_gauge == null or inst.speed_gauge == null \
		or inst.altitude_gauge.maximum != 50000.0 or inst.speed_gauge.maximum != 800.0:
		print("FAIL ALT/KTS analog gauges with needles are missing")
		failures += 1
	var altitude_material := (inst.get_node("face_alti").material_override as StandardMaterial3D)
	var speed_material := (inst.get_node("face_speed").material_override as StandardMaterial3D)
	# alti_label/speed_label were removed 2026-12-19: AnalogDial draws the
	# numbers itself over the original ALTI/AIRS face, so only the live
	# viewport textures are checked here.
	if inst.altitude_viewport == null or inst.speed_viewport == null \
		or altitude_material == null or speed_material == null \
		or altitude_material.albedo_texture != inst.altitude_viewport.get_texture() \
		or speed_material.albedo_texture != inst.speed_viewport.get_texture():
		print("FAIL ALT/KTS gauge faces are not rendered")
		failures += 1
	var hud_base: Vector3 = inst._pos(Vector3(5.9, 3.0, 0.065))
	if inst.hud_quad.position.y < hud_base.y + 1.49:
		print("FAIL HUD glass has not been raised above its current position")
		failures += 1
	# HUD is now a framebuffer texture on the cockpit glass (libRealSpace way),
	# so its text must NOT be a screen-space overlay in cockpit view.
	var hud_parent = f.hud.get_parent()
	var in_framebuffer: bool = hud_parent != null and hud_parent.name == "HUDFramebuffer"
	if not in_framebuffer and not f.hud.hide_text:
		print("FAIL screen-space HUD text still drawn in cockpit view")
		failures += 1

	var before_cam: Transform3D = f.rig.camera.global_transform
	var inv: Transform3D = f.player.global_transform.affine_inverse()
	var before_pos: Vector3 = inv * inst.quads[0].global_position
	var before_label: Vector3 = inv * inst.get_node("face_alti").global_position
	f.rig._pit_aim.x = 25.0
	f.rig._pit_aim_sm.x = 25.0   # smoothed value actually used by the camera
	await process_frame
	await process_frame
	var after_cam: Transform3D = f.rig.camera.global_transform
	inv = f.player.global_transform.affine_inverse()
	var after_pos: Vector3 = inv * inst.quads[0].global_position
	var after_label: Vector3 = inv * inst.get_node("face_alti").global_position
	if before_cam.basis.x.distance_to(after_cam.basis.x) < 0.01:
		print("FAIL camera did not turn")
		failures += 1
	if before_pos.distance_to(after_pos) > 0.01:
		print("FAIL gauge moved with the head")
		failures += 1
	if before_label.distance_to(after_label) > 0.01:
		print("FAIL ALT gauge face moved with the head")
		failures += 1

	f.free()
	print("hud_attachment_test failures=", failures)
	quit(failures)
