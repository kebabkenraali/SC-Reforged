## Dumps the structure of one RealSpace model for documentation: the IFF chunk
## tree, LOD levels, triangle/texture counts, object chunks, extents and the
## axis/scale hypothesis. Read-only research tool.
## Usage: godot --headless --path game --script res://tools/dump_realspace.gd --dir=... -- OBJECTS/F-16DES.IFF
extends SceneTree

const Iff = preload("res://scripts/formats/iff.gd")
const RealSpaceModel = preload("res://scripts/formats/realspace_model.gd")


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var path := "OBJECTS/F-16DES.IFF"
	for a in OS.get_cmdline_user_args():
		if a.to_upper().ends_with(".IFF"):
			path = a
	var buf: PackedByteArray = sc.read(path)
	print("FILE ", path, " ", buf.size(), " bytes")
	if buf.is_empty():
		print("not found")
		quit(1)
		return
	print("=== IFF tree (depth 4) ===")
	for node in Iff.parse(buf):
		_print_node(buf, node, 0)
	var m = sc.model(path)
	if m == null:
		print("model parse failed")
		quit(1)
		return
	print("=== model ===")
	print("vertices ", m.vertices.size())
	print("triangles ", m.triangles.size())
	print("lod count ", m.lod_count())
	for i in m.lod_count():
		print("  lod ", i, " distance ", int(m.lods[i].distance), " tris ", m.triangle_ids_for_lod(i).size())
	print("textures ", m.textures.size())
	for t in m.textures:
		print("  tex '", t.name, "' ", t.w, "x", t.h, " pixels ", t.pixels.size())
	print("uv-mapped triangles ", m.uv_map.size())
	print("object chunks ", m.object_chunks.size())
	for c in m.object_chunks:
		print("  objt ", c.id, " size ", c.size)
	var box: AABB = m.aabb()
	print("aabb (Godot m) ", box)
	print("extents ", RealSpaceModel.extents(buf))
	print("axis/scale hypothesis: source x=right y=forward z=up; MODEL_SCALE=", RealSpaceModel.MODEL_SCALE,
		" units->m (an F-16 is ~8000 units long) - not runtime-confirmed")
	quit(0)


func _print_node(buf: PackedByteArray, node, depth: int) -> void:
	print("  ".repeat(depth), node.id, " off=", node.off, " size=", node.size)
	if depth >= 4:
		return
	for child in node.children:
		_print_node(buf, child, depth + 1)
