## Virtual cockpit against the original data: every flyable aircraft must load
## without errors, and the three aircraft that ship an original 3D cockpit must
## get that model attached to the camera rig in cockpit view.
extends SceneTree


var failures := 0


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var FlightScene = load("res://scripts/game/flight_scene.gd")
	var Menu = load("res://scripts/ui/main_menu.gd")
	var aircraft: Array = Menu.aircraft_models()
	var with_data := 0
	print("cockpit test: ", aircraft.size(), " flyable aircraft")
	for model_path in aircraft:
		var f = FlightScene.new()
		f.plane_model = model_path
		f.camera_mode = 1   # CameraRig.Mode.COCKPIT
		root.add_child(f)
		await process_frame
		await physics_frame
		var name: String = f.player.display_name.to_upper() if f.player != null else "?"
		var ok: bool = f.player != null
		if not ok:
			print("FAIL ", model_path, " no player")
			failures += 1
			f.free()
			continue
		var expected: String = _cockpit_for(name)
		var has_original: bool = expected != "" and sc.has(expected)
		if has_original:
			with_data += 1
			if f.cockpit_model == null:
				print("FAIL ", name, " original cockpit not attached (", expected, ")")
				failures += 1
			elif f.rig.cockpit_model != f.cockpit_model:
				print("FAIL ", name, " cockpit not handed to camera rig")
				failures += 1
			elif f.cockpit_model.mesh == null or f.cockpit_model.mesh.get_surface_count() == 0:
				print("FAIL ", name, " cockpit mesh has no surfaces")
				failures += 1
		# Pilot silhouette: two procedural legs hang below the pit for every
		# aircraft, but stay out of the forward view until the pilot looks down.
		if f.rig.pilot_node == null:
			print("FAIL ", name, " pilot silhouette missing")
			failures += 1
		elif f.rig.pilot_node.get_child_count() != 2:
			print("FAIL ", name, " pilot silhouette should have 2 legs (got ",
				f.rig.pilot_node.get_child_count(), ")")
			failures += 1
		elif f.rig.pilot_node.visible:
			print("FAIL ", name, " pilot silhouette visible in the forward cockpit view")
			failures += 1
		elif not has_original:
			# Aircraft without a shipped cockpit get the procedural legs only.
			if f.cockpit_model != null:
				print("FAIL ", name, " invented a cockpit without original data")
				failures += 1
		if name == "F-16DES" and f.cockpit_instruments != null:
			var original_stores: Dictionary = f.player.missiles.duplicate()
			f.player.missiles = {"AMRAAM": 2, "MK82": 0}
			f.cockpit_instruments._process(1.0 / 60.0)
			var displayed_stores: Array[Dictionary] = f.cockpit_instruments.stores_display.weapons
			if displayed_stores.size() != 1 or displayed_stores[0].name != "AMRAAM":
				print("FAIL F-16 store display includes a weapon with no rounds: ", displayed_stores)
				failures += 1
			f.player.missiles = original_stores
		if name == "F-22" and f.cockpit_instruments != null:
			# MONI/MFDS screens exist in F22-CKPT too: the right CRT and the
			# comm strip must be built even though FORM:INST has only RAWS+MWRN.
			if f.cockpit_instruments.status_display == null or f.cockpit_instruments.icp_display == null:
				print("FAIL F-22 missing MFD/COMM screens (status=",
					f.cockpit_instruments.status_display != null, " icp=",
					f.cockpit_instruments.icp_display != null, ")")
				failures += 1
		var cam: Transform3D = f.rig.camera.global_transform
		if not is_finite(cam.origin.x) or not is_finite(cam.origin.y) or not is_finite(cam.origin.z):
			print("FAIL ", name, " cockpit camera has non-finite position")
			failures += 1
		print("%-12s cockpit=%-6s original=%s" % [name,
			"yes" if f.cockpit_model != null else "none", expected])
		f.free()
		await process_frame
	_check("four aircraft have original cockpit data", with_data == 4, str(with_data))
	# F-16/F-22 screen split: MONI/MFDS screens come from each aircraft's CKPT,
	# while FORM:INST keys stay aircraft-specific (F-22: RAWS+MWRN only).
	var Profile = load("res://scripts/game/cockpit_profile.gd")
	var f16: Dictionary = Profile.get_profile_static("F-16")
	var f22: Dictionary = Profile.get_profile_static("F-22")
	_check("F-16 screens include MFD/COMM", f16.screens.has("mfd_l") and f16.screens.has("mfd_r") and f16.screens.has("comm"), str(f16.screens))
	_check("F-22 screens include MFD/COMM", f22.screens.has("mfd_l") and f22.screens.has("mfd_r") and f22.screens.has("comm"), str(f22.screens))
	_check("F-22 instruments exclude MFD/COMM", not f22.instruments.has("mfd_l") and not f22.instruments.has("comm"), str(f22.instruments))
	_check("F-22 keeps RAWS+MWRN instruments", f22.instruments.has("raws") and f22.instruments.has("mwarn"), str(f22.instruments))
	print("cockpit_test failures=", failures)
	quit(failures)


func _cockpit_for(name: String) -> String:
	# Mirror of flight_scene.COCKPIT_MODELS for data that exists in SC.dat.
	var table: Dictionary = {
		"F-16DES": "OBJECTS/F16-CKPT.IFF",
		"F-16GRAY": "OBJECTS/F16-CKPT.IFF",
		"F-16": "OBJECTS/F16-CKPT.IFF",
		"F16": "OBJECTS/F16-CKPT.IFF",
		"F-22": "OBJECTS/F22-CKPT.IFF",
		"F22": "OBJECTS/F22-CKPT.IFF",
		"F-22B": "OBJECTS/F22BCKPT.IFF",
		"F22B": "OBJECTS/F22BCKPT.IFF",
	}
	if table.has(name):
		return table[name]
	var norm := name.replace("-", "").replace("_", "")
	for suffix in ["DES", "GRAY", "GRA", "DEF", "EARLY"]:
		if norm.ends_with(suffix):
			norm = norm.substr(0, norm.length() - suffix.length())
	var sc = root.get_node("SCData")
	for candidate in ["OBJECTS/%s-CKPT.IFF" % norm, "OBJECTS/%sCKPT.IFF" % norm]:
		if sc.has(candidate):
			return candidate
	return ""


func _check(label: String, ok: bool, info: String) -> void:
	if not ok:
		failures += 1
	print("%s %s %s" % ["PASS" if ok else "FAIL", label, info])


