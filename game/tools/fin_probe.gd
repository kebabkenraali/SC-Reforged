## One-off probe: F-16 mesh surface AABBs (vertical fin presence/extent).
## Run: Godot --headless --path game --script res://tools/fin_probe.gd [-- --dir=...]
extends SceneTree


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if String(a).begins_with("--dir="):
			sc.mount(String(a).substr(6))
	if not sc.is_mounted():
		sc.auto_mount()
	for f in ["OBJECTS/F-16DES.IFF"]:
		var m = sc.model(f)
		if m == null:
			print("PROBE %s model null" % f)
			continue
		var mesh: ArrayMesh = m.build_mesh(sc.palette(), 0, true)
		print("PROBE %s surfaces=%d model_aabb=%s" % [f, mesh.get_surface_count(), str(m.aabb())])
		for si in mesh.get_surface_count():
			var mat = mesh.surface_get_material(si)
			var cull := -1
			if mat is BaseMaterial3D:
				cull = int((mat as BaseMaterial3D).cull_mode)
			var verts: PackedVector3Array = mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
			var lo := Vector3(1e9, 1e9, 1e9)
			var hi := Vector3(-1e9, -1e9, -1e9)
			for v in verts:
				lo = lo.min(v)
				hi = hi.max(v)
			var aabb := AABB(lo, hi - lo)
			print("  surface %d aabb pos=%s size=%s cull=%d" % [si, str(aabb.position), str(aabb.size), cull])
			# Fin check: vertices in the rear-upper region (Godot: -Z fwd, rear = +Z, up = +Y after sc_to_godot)
			var rear_top := 0
			var max_y_rear := -1e9
			var max_z := -1e9
			for v in verts:
				max_z = maxf(max_z, v.z)
				if v.z > aabb.size.z * 0.25 and v.y > aabb.size.y * 0.30:
					rear_top += 1
					max_y_rear = maxf(max_y_rear, v.y)
			print("    verts=%d rear_upper_verts=%d max_y_rear=%.2f max_z=%.2f" % [verts.size(), rear_top, max_y_rear, max_z])
	quit(0)
