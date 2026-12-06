## Image-built cockpit shell for the F-16. The background is a purpose-built
## front panel (tools/gen_f16_panel.py) with empty dark recesses at the live
## instrument positions, so the gauges drawn by cockpit_instruments.gd sit in
## their own clean wells instead of over a photographic cockpit's painted gauges.
## No original game art is stored.
extends Node3D

const PHOTO_W := 100.2
const PHOTO_H := 56.4
const PHOTO_Y := 5.0    # measured: lower edge must clear the runway at the bottom
const PLANE_Z := -33.0

var parts: Array[MeshInstance3D] = []


func setup(seat: Vector3, texture: Texture2D) -> void:
	var img: Image = texture.get_image()
	if img == null or img.is_empty():
		return
	var w := img.get_width()
	var h := img.get_height()
	# Front plane: same projection as cockpit_instruments.PHOTO_* calibration.
	# The panel already carries bezels, glareshield and consoles, so a single
	# plane is enough; the live gauges fill its recesses.
	_panel("photo_main", img, Rect2i(0, 0, w, h), seat + Vector3(0, PHOTO_Y, PLANE_Z),
		Vector2(PHOTO_W, PHOTO_H), Vector3.ZERO, true, 100)


func _frame(name: String, seat: Vector3, frac: Vector2, frac_size: Vector2,
		color: Color, priority := 120) -> void:
	var mesh := QuadMesh.new()
	mesh.size = Vector2(frac_size.x * PHOTO_W, frac_size.y * PHOTO_H)
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.position = seat + Vector3((frac.x - 0.5) * PHOTO_W,
		(0.5 - frac.y) * PHOTO_H + PHOTO_Y, PLANE_Z + 0.2)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = true
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.render_priority = priority  # behind live instruments, above photo
	mi.material_override = mat
	add_child(mi)
	parts.append(mi)


func _panel(name: String, src: Image, rect: Rect2i, pos: Vector3, size: Vector2,
		rot: Vector3, no_depth: bool, priority: int) -> void:
	var cropped := src.get_region(rect)
	if cropped == null or cropped.is_empty():
		return
	var mesh := QuadMesh.new()
	mesh.size = size
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = ImageTexture.create_from_image(cropped)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.render_priority = priority
	if no_depth:
		mat.no_depth_test = true
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mi.material_override = mat
	add_child(mi)
	parts.append(mi)
