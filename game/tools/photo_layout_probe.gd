## Diagnostic: project the photo-cockpit module rects and the live faces to
## SCREEN space so the panel holes and the instruments can be compared
## directly against a screenshot.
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
	f.cockpit_style = "photo"
	root.add_child(f)
	await process_frame
	await physics_frame
	var inst = f.cockpit_instruments
	var cam: Camera3D = f.rig.camera
	var xf: Transform3D = f.player.global_transform
	for key in inst.PHOTO:
		var e: Dictionary = inst.PHOTO[key]
		var pos: Vector3 = inst.eye_local + Vector3((e.pos.x - 0.5) * inst.PHOTO_W,
			(0.5 - e.pos.y) * inst.PHOTO_H + inst.PHOTO_Y, inst.PHOTO_Z)
		var w: float = e.size.x * inst.PHOTO_W
		var h: float = e.size.y * inst.PHOTO_H
		var tl: Vector2 = cam.unproject_position(xf * (pos + Vector3(-w * 0.5, h * 0.5, 0)))
		var br: Vector2 = cam.unproject_position(xf * (pos + Vector3(w * 0.5, -h * 0.5, 0)))
		var face: MeshInstance3D = inst.get_node_or_null("face_" + key)
		var ftl := Vector2.ZERO
		var fbr := Vector2.ZERO
		if face != null:
			var q: QuadMesh = face.mesh
			var fw: float = q.size.x * face.scale.x * 0.5
			var fh: float = q.size.y * face.scale.y * 0.5
			var fp: Vector3 = face.position
			ftl = cam.unproject_position(xf * (fp + Vector3(-fw, fh, 0)))
			fbr = cam.unproject_position(xf * (fp + Vector3(fw, -fh, 0)))
		print("%-6s hole=(%.1f, %.1f)-(%.1f, %.1f)  face=(%.1f, %.1f)-(%.1f, %.1f)  d=(%.1f, %.1f)" % [
			key, tl.x, tl.y, br.x, br.y, ftl.x, ftl.y, fbr.x, fbr.y,
			(ftl.x - tl.x + fbr.x - br.x) * 0.5, (ftl.y - tl.y + fbr.y - br.y) * 0.5])
	f.free()
	quit(0)
