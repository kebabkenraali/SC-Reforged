## The rebuilt F-16 3D cockpit: attached only with --cockpit=3d, with a live
## stores/radar MFD, attitude indicator, HUD framebuffer and a lower mask.
extends SceneTree

var failures := 0


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Main = load("res://scripts/main.gd")
	_check("main and its preloaded runtime dependency graph load", Main != null)
	var FlightScene = load("res://scripts/game/flight_scene.gd")
	_check("flight scene and cockpit resources load", FlightScene != null)

	# Rebuilt cockpit on an F-16.
	var f = FlightScene.new()
	f.plane_model = "OBJECTS/F-16DES.IFF"
	f.camera_mode = 1
	f.cockpit_style = "3d"
	root.add_child(f)
	await process_frame
	await physics_frame
	var ins = f.cockpit_instruments
	_check("3D cockpit attached", ins != null and ins.get_script() != null)
	if ins != null:
		_check("original pit mesh hidden", f.rig.cockpit_model == null)
		_check("rebuilt cockpit handed to camera rig", f.rig.cockpit_instruments == ins)
		var floor: MeshInstance3D = ins.get_node("floor")
		var floor_screen: Vector2 = f.rig.camera.unproject_position(floor.global_position)
		var floor_camera: Vector3 = f.rig.camera.global_transform.affine_inverse() * floor.global_position
		var viewport_size: Vector2 = f.rig.camera.get_viewport().get_visible_rect().size
		_check("cockpit floor projects into the lower screen", floor_screen.y >= viewport_size.y * 0.65
			and floor_screen.y <= viewport_size.y * 1.05, str(floor_screen) + " / " + str(floor_camera))
		var names := []
		for c in ins.get_children():
			names.append(c.name)
		for need in ["MFD_L", "MFD_R", "ADI", "ALT", "KTS", "ICP", "ANN", "WEAPONS", "lower_mask", "glareshield", "floor", "canopy_bow"]:
			_check("has " + need, names.has(need))
		_check("left MFD contains the radar circle", ins.mfd_l_ui.kind == "radar")
		_check("right MFD retains navigation data", ins.mfd_r_ui.kind == "nav")
		# DOS-parity modules: analog standby gauges, ICP/UFC and the ANN panel,
		# each with its own live framebuffer.
		_check("ALT analog gauge is live", ins.alt_ui != null and ins.alt_vp != null
			and ins.alt_ui.maximum == 50000.0)
		_check("KTS analog gauge is live", ins.spd_ui != null and ins.spd_vp != null
			and ins.spd_ui.maximum == 800.0)
		_check("ICP/UFC screen is live", ins.icp_ui != null and ins.icp_vp != null)
		_check("ANN warning panel is live", ins.ann_ui != null and ins.ann_vp != null)
		var adi_bezel: MeshInstance3D = ins.get_node("bezel_ADI")
		var left_bezel: MeshInstance3D = ins.get_node("bezel_MFD_L")
		var right_bezel: MeshInstance3D = ins.get_node("bezel_MFD_R")
		var adi_half: float = (adi_bezel.mesh as QuadMesh).size.x * 0.5
		_check("ADI bezel clears left MFD bezel",
			left_bezel.position.x + (left_bezel.mesh as QuadMesh).size.x * 0.5 <= adi_bezel.position.x - adi_half)
		_check("ADI bezel clears right MFD bezel",
			right_bezel.position.x - (right_bezel.mesh as QuadMesh).size.x * 0.5 >= adi_bezel.position.x + adi_half)
		var weapon_panel: Node3D = ins.get_node("WEAPONS")
		_check("weapon list sits lower on the side console",
			weapon_panel.position.distance_to(ins._p(-6.4, -5.45, -8.70)) < 0.01)
		var vps := 0
		for c in ins.get_children():
			if c is SubViewport:
				vps += 1
		_check("live framebuffers (MFD x2, ADI, ALT, KTS, ICP, ANN, weapons, HUD)", vps >= 9, str(vps))
		f.rig.mode = 2
		await process_frame
		await physics_frame
		_check("clean seat retains floating MFD instruments", ins.get_node("MFD_L").visible
			and ins.get_node("MFD_R").visible and ins.get_node("WEAPONS").visible)
		_check("clean seat hides cockpit shell", not ins.get_node("main_panel").visible
			and not ins.get_node("lower_mask").visible and not ins.get_node("canopy_bow").visible)
		_check("clean seat moves instruments lower and closer",
			ins.get_node("MFD_L").position.distance_to(ins._p(-4.2, -2.6, -8.76) + ins.CLEAN_VIEW_OFFSET) < 0.01)
		_check("clean seat retains aircraft HUD glass", ins.hud_quad != null and ins.hud_quad.visible)
		_check("clean seat retains rendered HUD framebuffer", f.hud.get_parent() == ins.hud_viewport)
		for exterior_mode in [0, 3]:
			f.rig.mode = exterior_mode
			await process_frame
			await physics_frame
			# HUD visibility is updated in its own _process: run it once so the
			# check below does not depend on node processing order.
			f.hud._process(0.0)
			_check("external camera hides 3D cockpit shell", not ins.get_node("main_panel").visible)
			_check("external camera hides 3D cockpit instruments", not ins.get_node("MFD_L").visible)
			_check("external camera hides aircraft HUD glass", not ins.hud_quad.visible)
			if exterior_mode == 0:
				_check("chase camera hides the seat-only screen HUD", not f.hud.visible)
			else:
				_check("flyby camera hides screen HUD", not f.hud.visible)
		f.rig.mode = 1
		f.rig._pit_aim = Vector2.ZERO
		f.rig._pit_aim_sm = Vector2.ZERO
		f.rig._process(1.0 / 60.0)
		_check("pilot legs stay hidden in the default forward view", not f.rig.pilot_node.visible)
		f.rig._apply_cockpit_mouse_delta(Vector2(0.0, 1000.0))
		_check("dragging the mouse down aims the view down", f.rig._pit_aim.y < 0.0)
		f.rig._pit_dragged = true
		f.rig._pit_mouse_press_active = true
		f.rig._pit_aim_sm.y = f.rig._pit_aim.y
		_check("mouse look down is detected", f.rig._is_looking_down())
		f.rig._cockpit_mouse_look(0.0)
		var released_aim: float = f.rig._pit_aim.y
		f.rig._cockpit_mouse_look(0.0)
		_check("mouse look remains aimed down after drag release",
			f.rig._pit_aim.y == released_aim and f.rig._is_looking_down())
		f.rig._process(1.0 / 60.0)
		_check("pilot legs appear when the pilot looks down", f.rig.pilot_node.visible)
		f.rig._pit_aim = Vector2(0.0, -20.0)
		f.rig._pit_mouse_press_active = true
		f.rig._pit_dragged = false
		f.rig._cockpit_mouse_look(0.0)
		_check("plain mouse click restores the default view", f.rig._pit_aim == Vector2.ZERO)
		f.rig._pit_aim_sm.y = 0.0
		f.rig._pit_aim = Vector2.ZERO
		f.rig._pit_dragged = false
		var xr_eye := XRCamera3D.new()
		root.add_child(xr_eye)
		var aircraft_basis: Basis = f.player.global_transform.basis.orthonormalized()
		xr_eye.global_transform = Transform3D(aircraft_basis, f.rig.camera.global_position)
		f.rig.xr_camera = xr_eye
		f.rig.vr_active = true
		_check("level VR gaze does not show the pilot legs", not f.rig._is_looking_down())
		xr_eye.global_transform.basis = aircraft_basis.rotated(aircraft_basis.x, deg_to_rad(-20.0))
		_check("VR gaze down detects the pilot legs", f.rig._is_looking_down())
		f.rig.vr_active = false
		f.rig.xr_camera = null
		xr_eye.free()
		var original_missiles: Dictionary = f.player.missiles.duplicate()
		f.player.missiles = {"AMRAAM": 2, "MK82": 0}
		ins._process(1.0 / 60.0)
		_check("stores display excludes weapons not carried", ins.wpn_ui.weapons.size() == 1
			and ins.wpn_ui.weapons[0].name == "AMRAAM")
		f.player.missiles = original_missiles
		f.player.global_position = Vector3(123.0, 456.0, 789.0)
		f.rig.mode = 1
		await process_frame
		var model_instance: MeshInstance3D = f.player.model_instance
		var model_bounds: AABB = model_instance.mesh.get_aabb()
		var seat_local := Vector3(model_bounds.position.x + model_bounds.size.x * 0.5,
			model_bounds.position.y + model_bounds.size.y * 0.54,
			model_bounds.position.z + model_bounds.size.z * 0.48)
		var seat_world: Vector3 = model_instance.global_transform * seat_local
		var cockpit_basis: Basis = f.player.global_transform.basis.orthonormalized()
		var expected_pilot_position: Vector3 = seat_world + cockpit_basis * Vector3(0.0, -0.8, -2.0)
		_check("pilot legs follow the aircraft position",
			f.rig.pilot_node.global_position.distance_to(expected_pilot_position) < 0.01,
			str(f.rig.pilot_node.global_position) + " / " + str(expected_pilot_position))
	f.free()
	await process_frame

	# Default style must still use the original archive pit.
	var g = FlightScene.new()
	g.plane_model = "OBJECTS/F-16DES.IFF"
	g.camera_mode = 1
	root.add_child(g)
	await process_frame
	await physics_frame
	_check("default style keeps original pit", g.cockpit_model != null and g.rig.cockpit_model == g.cockpit_model)
	g.free()
	await process_frame

	# Photo mode loads its local generated texture and the image-built shell.
	var p = FlightScene.new()
	p.plane_model = "OBJECTS/F-16DES.IFF"
	p.camera_mode = 1
	p.cockpit_style = "photo"
	root.add_child(p)
	await process_frame
	await physics_frame
	_check("photo cockpit texture creates its shell", p.photo_shell != null
		and p.photo_shell.get_child_count() > 0)
	_check("photo shell is attached to the camera rig", p.rig.cockpit_shell == p.photo_shell)
	var pins = p.cockpit_instruments
	var photo_panel: MeshInstance3D = p.photo_shell.get_child(0)
	var panel_z: float = photo_panel.position.z
	var panel_prio: int = (photo_panel.material_override as StandardMaterial3D).render_priority
	# Physical embedding: every live module sits BEHIND the panel plane and is
	# drawn before it, visible only through the panel's transparent cut-outs.
	var embedded := true
	var aspects_ok := true
	for key in ["raws", "alti", "speed", "mfd_l", "mfd_r", "comm", "mwarn"]:
		var face: MeshInstance3D = pins.get_node_or_null("face_" + key)
		if face == null or face.position.z >= panel_z:
			embedded = false
			continue
		if (face.material_override as StandardMaterial3D).render_priority >= panel_prio:
			embedded = false
		# Native framebuffer aspect: the module must not be stretched.
		var q: QuadMesh = face.mesh
		var ws := Vector2(q.size.x * face.scale.x, q.size.y * face.scale.y)
		var want := {"raws": 1.0, "alti": 1.0, "speed": 1.0, "mfd_l": 1.0,
			"mfd_r": 1.0, "comm": 512.0 / 160.0, "mwarn": 640.0 / 160.0}
		if absf(ws.x / ws.y - float(want[key])) > 0.05:
			aspects_ok = false
	_check("photo modules are physically recessed behind the panel", embedded)
	_check("photo modules keep their framebuffer aspect (no stretch)", aspects_ok)
	_check("photo HUD glass draws above the panel",
		(pins.hud_quad.material_override as StandardMaterial3D).render_priority > panel_prio)
	# The panel texture carries real cut-outs: alpha 0 at an MFD centre.
	var tex: Texture2D = (photo_panel.material_override as StandardMaterial3D).albedo_texture
	var img: Image = tex.get_image()
	var mfd: Dictionary = pins.PHOTO["mfd_l"]
	var px := int(mfd.pos.x * img.get_width())
	var py := int(mfd.pos.y * img.get_height())
	_check("panel texture has a transparent cut-out at the MFD rect",
		img != null and img.get_pixel(px, py).a < 0.05,
		"alpha=%.2f" % img.get_pixel(px, py).a)
	p.free()
	await process_frame

	print("f16_3d_cockpit_test failures=", failures)
	quit(failures)


func _check(label: String, ok: bool, info: String = "") -> void:
	if not ok:
		failures += 1
	print("%s %s %s" % ["PASS" if ok else "FAIL", label, info])
