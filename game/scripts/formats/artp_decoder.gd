## Experimental ARTP-chunk decoder for FORM:CKPT files (F16-CKPT.IFF, F22-CKPT.IFF).
##
## STATUS: experimental / best-effort. The real ARTP binary layout is NOT yet
## confirmed (see docs/REVERSE_ENGINEERING_WORKPLAN_10H.md risk table). The
## verified cockpit path in flight_scene.gd uses FORM:REAL -> OBJS (F16PITXP)
## via realspace_model.gd; this decoder is NOT wired into that path.
##
## Header analysis of the real ARTP chunk (game/tools/artp_header_dump.gd):
##   off=0xB0 size=65993 (F16-CKPT.IFF), first bytes:
##     C9 01 01 00 18 00 00 20 62 49 00 20 45 63 00 20 ...
##   u32[0] = 65993 = chunk size; subsequent u16/u16 pairs with high word
##   0x2000 look like fixed-point/offset tables, NOT a plain vertex count.
##   The simple vertex/triangle interpretation below is a PLACEHOLDER that is
##   only used when the bytes happen to fit; otherwise decode() returns [].
##
## Reference: docs/DEKOMPILU/STRIKE.EXE.asm, libRealSpace SCJetVirtualCockpit.cpp.

extends RefCounted

class_name ARTPDecoder


## Decode ARTP binary data into mesh instances, or [] if the layout is unknown.
## artp_bytes: raw ARTP chunk payload (without IFF header).
static func decode(artp_bytes: PackedByteArray) -> Array[MeshInstance3D]:
	if artp_bytes.size() < 8:
		return []

	var offset := 0
	var vertex_count := _read_u32(artp_bytes, offset)
	offset += 4
	var triangle_count := _read_u32(artp_bytes, offset)
	offset += 4

	# Sanity gate: plausible counts must fit inside the remaining buffer and
	# match a simple vertex/triangle layout. The real ARTP header (size, then
	# fixed-point tables) will NOT pass this gate -> returns [] safely.
	var needed := 4 + vertex_count * 6 + triangle_count * 10
	if vertex_count <= 0 or triangle_count <= 0 or vertex_count > 65535 or triangle_count > 65535:
		return []
	if needed > artp_bytes.size():
		return []

	var vertices: Array[Vector3] = []
	for i in vertex_count:
		var x := _read_i16(artp_bytes, offset)
		offset += 2
		var y := _read_i16(artp_bytes, offset)
		offset += 2
		var z := _read_i16(artp_bytes, offset)
		offset += 2
		vertices.append(Vector3(x, y, z))

	var triangles: Array = []
	for i in triangle_count:
		var v0 := _read_u16(artp_bytes, offset)
		offset += 2
		var v1 := _read_u16(artp_bytes, offset)
		offset += 2
		var v2 := _read_u16(artp_bytes, offset)
		offset += 2
		var mat_id := _read_u16(artp_bytes, offset)
		offset += 2
		var flags := _read_u16(artp_bytes, offset)
		offset += 2
		if v0 >= vertices.size() or v1 >= vertices.size() or v2 >= vertices.size():
			return []
		triangles.append({"v0": v0, "v1": v1, "v2": v2, "mat": mat_id, "flags": flags})

	# Group triangles by material for surface creation.
	var by_material := {}
	for t in triangles:
		var m: int = t.mat
		if not by_material.has(m):
			by_material[m] = []
		by_material[m].append(t)

	var meshes: Array[MeshInstance3D] = []
	for mat_id in by_material.keys():
		var tris: Array = by_material[mat_id]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for t in tris:
			st.add_vertex(vertices[t.v0])
			st.add_vertex(vertices[t.v1])
			st.add_vertex(vertices[t.v2])
		var mesh := st.commit()
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		meshes.append(mi)

	return meshes


static func _read_i16(buf: PackedByteArray, offset: int) -> int:
	if offset + 2 > buf.size():
		return 0
	return buf.decode_s16(offset)


static func _read_u16(buf: PackedByteArray, offset: int) -> int:
	if offset + 2 > buf.size():
		return 0
	return buf.decode_u16(offset)


static func _read_u32(buf: PackedByteArray, offset: int) -> int:
	if offset + 4 > buf.size():
		return 0
	return buf.decode_u32(offset)
