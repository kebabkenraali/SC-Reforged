## Screenshot-derived Strike Commander cockpit modules: RWR, ICP/UFC, ANN,
## left radar CRT with AARD/AGRD + zoom, right status CRT (fuel/damage/ECM),
## standby gauges and fuel state. All are rendered into their own framebuffers.
extends SceneTree


var failures := 0


## Missile stand-in: the flight scene steps every entry of missiles_in_flight,
## so the fake keeps the same contract without a real seeker/spec.
class FakeMissile extends Node3D:
	var alive := true
	var target = null

	func step(_dt: float, _terrain) -> bool:
		return alive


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
	var inst = f.cockpit_instruments
	_check("F-16 cockpit instruments exist", inst != null)
	if inst == null:
		print("cockpit_systems_test failures=", failures)
		quit(failures)
		return

	# Screenshot modules: each has its own Control + SubViewport + face quad.
	_check("RWR is merged into the radar scope (no second round display)",
		inst.get_node_or_null("face_rwr") == null and inst.radar_scope != null)
	_check("ICP/UFC keypad", inst.icp_display != null and inst.icp_viewport != null)
	_check("ANN warning panel", inst.ann_display != null and inst.ann_viewport != null)
	_check("right CRT weapon/status display", inst.status_display != null and inst.status_viewport != null)
	_check("standby ALT/KTS gauges", inst.altitude_gauge != null and inst.speed_gauge != null)
	_check("left CRT radar", inst.radar_scope != null and inst.radar_viewport != null)

	# Module textures map onto the correct quads.
	var status_face: MeshInstance3D = inst.get_node("face_mfd_r")
	_check("right CRT texture mapped", status_face.material_override.albedo_texture == inst.status_viewport.get_texture())


	# Depth order: the backing plate must be BEHIND the face (further from
	# the pilot, -Z) and drawn first, or it hides the screen contents.
	var face_raws: MeshInstance3D = inst.get_node("face_raws")
	var bezel_raws: MeshInstance3D = inst.get_node("bezel_raws")
	_check("bezel is behind the instrument face", bezel_raws.position.z < face_raws.position.z)
	_check("bezel draws before the face",
		bezel_raws.material_override.render_priority < face_raws.material_override.render_priority)
	# The standby ADI must not share the radar scope position, and it is a
	# round instrument rendered into its own framebuffer.
	var adi_face: MeshInstance3D = inst.get_node_or_null("face_adi")
	_check("ADI has its own standby position",
		adi_face != null and adi_face.position.distance_to(face_raws.position) > 0.5)
	_check("ADI is the round AdiScope framebuffer",
		inst.adi_scope != null and inst.adi_scope.get_parent() == inst.adi_viewport
		and adi_face.material_override.albedo_texture == inst.adi_viewport.get_texture())

	# Radar scope: the original game draws RAWS at INFO x=84 y=112 (36x32 px on
	# a 320x200 screen) - the round scope at the pilot's LEFT. The live radar
	# must be anchored there, not at a generic layout position.
	# The pilot-approved layout (APPROVED_LAYOUT) wins over the data-derived
	# default for the F-16; the editor's saved layout matches it.
	var approved: Dictionary = inst.APPROVED_LAYOUT
	_check("radar face at the approved cockpit position",
		face_raws.position.distance_to(approved["face_raws"].pos) < 0.01)
	_check("radar scope on the pilot's left", face_raws.position.x < -1.0 and face_raws.position.y < 0.0)
	_check("radar size from the original NORM shape",
		inst._raws_size("f16").distance_to(Vector2(36.0 / 320.0 * 18.0, 32.0 / 200.0 * 10.125)) < 0.01)
	# Original panel order from FORM:INST INFO: AIRSPEED x=125 (left),
	# ALTIMETER x=161 (right), both y=166.
	var alti_face: MeshInstance3D = inst.get_node("face_alti")
	var speed_face: MeshInstance3D = inst.get_node("face_speed")
	_check("altimeter is right of the airspeed indicator", alti_face.position.x > speed_face.position.x)
	_check("ALT/KTS at the approved positions",
		alti_face.position.distance_to(approved["face_alti"].pos) < 0.01
		and speed_face.position.distance_to(approved["face_speed"].pos) < 0.01)
	_check("standby gauges sit low on the panel", alti_face.position.y < -2.0 and speed_face.position.y < -2.0)

	# Armament line: only the store selected in the armament screen is shown.
	var Hud = preload("res://scripts/game/hud.gd")
	var Weapons = preload("res://scripts/game/weapons.gd")
	var stores := {"SWINDERM": 2, "AMRAAM": 4, "MK82": 1, "AGM-65D": 0}
	_check("HUD arms show only the selected store",
		Hud.arms_text(stores, "air", "AMRAAM") == "%s 4" % Weapons.label("AMRAAM"))
	_check("HUD arms exclude empty stores",
		not Hud.arms_text(stores, "air", "").contains(Weapons.label("AGM-65D")))
	_check("HUD arms list the mode's stores without a selection",
		Hud.arms_text(stores, "air", "").contains(Weapons.label("SWINDERM"))
		and Hud.arms_text(stores, "air", "").contains(Weapons.label("AMRAAM")))
	_check("selected store is carried at mission start", f.selected_weapon != "")
	var first_weapon: String = f.selected_weapon
	f._cycle_weapon_mode()
	_check("weapon select cycles to another carried store",
		f.selected_weapon != first_weapon and f.player.missiles.get(f.selected_weapon, 0) > 0)
	_check("weapon mode follows the selected store",
		f.weapon_mode == Weapons.mode_of(f.selected_weapon))
	# ADI receives pitch and bank; its _draw rotates the horizon opposite to
	# the bank (draw_set_transform(-roll_deg)).
	f.player.rotate_object_local(Vector3(0, 0, 1), deg_to_rad(30))
	inst._process(1.0 / 60.0)
	var banked_roll := rad_to_deg(atan2(f.player.global_transform.basis.x.y, f.player.global_transform.basis.y.y))
	_check("ADI receives the bank angle", absf(inst.adi_scope.roll_deg - banked_roll) < 0.5)

	# F-22 uses its own original layout (f22Layout): RWR nearly centred and
	# no ALT/KTS/COMM instruments (they are not in F22-CKPT).
	var f22_aircraft := Node3D.new()
	root.add_child(f22_aircraft)
	var f22_inst = preload("res://scripts/game/cockpit_instruments.gd").new()
	f22_aircraft.add_child(f22_inst)
	f22_inst.setup(null, Vector3.ZERO, false, ["raws", "mwarn"], "f22")
	var f22_raws: MeshInstance3D = f22_inst.get_node("face_raws")
	_check("F-22 radar at its original RAWS position",
		f22_raws.position.distance_to(f22_inst._raws_position("f22")) < 0.01)
	_check("F-22 radar uses its own original rect",
		f22_inst._raws_position("f22").distance_to(f22_inst._screen_point((139.0 + 21.5) / 320.0, (104.0 + 16.0) / 200.0)) < 0.01)
	_check("F-22 has no ALT/KTS gauges", f22_inst.get_node_or_null("face_alti") == null
		and f22_inst.get_node_or_null("face_speed") == null and f22_inst.alti_label == null)
	_check("F-22 has the warning panel", f22_inst.get_node_or_null("face_mwarn") != null)
	var f22_bezel: MeshInstance3D = f22_inst.get_node("bezel_raws")
	_check("F-22 bezel is behind its face", f22_bezel.position.z < f22_raws.position.z)
	f22_aircraft.free()

	# libRealSpace radar modes + 10/20/40/80 km zoom.
	_check("radar starts in AIR at 20 km", inst.radar_mode == "AIR" and inst.radar_scope.range_km == 20)
	inst.cycle_radar_mode()
	_check("radar cycles to GROUND", inst.radar_mode == "GROUND" and inst.radar_scope.mode_name == "GROUND")
	inst.cycle_radar_zoom()
	_check("radar zooms to 40 km", inst.radar_scope.range_km == 40)
	for i in 4:
		inst.cycle_radar_zoom()
	_check("radar zoom wraps", inst.radar_scope.range_km == inst.RADAR_RANGES_KM[inst.radar_zoom])

	# Live data: fuel, damage, countermeasures, warnings update from the player.
	f.player.fuel = 0.08
	f.player.health = f.player.max_health * 0.2
	var m := FakeMissile.new()
	root.add_child(m)
	m.target = f.player
	m.global_position = f.player.global_position + Vector3(0, 0, -1500.0)
	f.missiles_in_flight.append(m)
	inst._process(1.0 / 60.0)
	_check("right CRT shows low fuel", inst.status_display.fuel <= 0.08)
	_check("right CRT shows damage", inst.status_display.hull <= 0.2)
	_check("ANN master caution lit", inst.ann_display.master)
	_check("ANN missile warning lit", inst.ann_display.missile)
	_check("ANN engine warning lit", inst.ann_display.engine)
	_check("merged scope shows the incoming missile as a threat",
		inst.radar_scope.threats.size() > 0)

	# Fuel state exists and burns when the aircraft runs.
	var before: float = f.player.fuel
	f.player.afterburner = true
	await physics_frame
	_check("fuel drains under afterburner", f.player.fuel < before)

	f.free()
	print("cockpit_systems_test failures=", failures)
	quit(failures)


func _check(name: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", name])
	if not ok:
		failures += 1
