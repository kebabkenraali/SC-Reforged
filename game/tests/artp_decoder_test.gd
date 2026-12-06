## ARTP decoder must parse a synthetic simple layout AND safely reject the
## real F16-CKPT ARTP chunk (whose layout is not a plain vertex/triangle list).
extends SceneTree

func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Decoder = load("res://scripts/formats/artp_decoder.gd")
	var failures := 0
	# Synthetic: 3 vertices, 1 triangle, material 0
	var syn := PackedByteArray()
	syn.append_array(_u32(3))
	syn.append_array(_u32(1))
	syn.append_array(_i16(0)); syn.append_array(_i16(0)); syn.append_array(_i16(0))
	syn.append_array(_i16(1)); syn.append_array(_i16(0)); syn.append_array(_i16(0))
	syn.append_array(_i16(0)); syn.append_array(_i16(1)); syn.append_array(_i16(0))
	syn.append_array(_u16(0)); syn.append_array(_u16(0)); syn.append_array(_u16(1))
	syn.append_array(_u16(0)); syn.append_array(_u16(0))
	var meshes: Array = Decoder.decode(syn)
	if meshes.size() != 1:
		print("FAIL synthetic decode: ", meshes.size(), " meshes")
		failures += 1
	else:
		print("PASS synthetic decode: ", meshes.size(), " mesh, ", meshes[0].mesh.get_surface_count(), " surface")
	# Real ARTP must be rejected safely (returns empty)
	var Iff = load("res://scripts/formats/iff.gd")
	var buf: PackedByteArray = sc.read("OBJECTS/F16-CKPT.IFF")
	var nodes = Iff.parse(buf)
	var ck = Iff.find(nodes, ["FORM:CKPT"])
	var artp = Iff.find(ck.children, ["ARTP"])
	var real: Array = Decoder.decode(buf.slice(artp.off, artp.off + artp.size))
	if real.size() != 0:
		print("FAIL real ARTP should be rejected, got ", real.size(), " meshes")
		failures += 1
	else:
		print("PASS real ARTP safely rejected (layout not plain vertex/triangle)")
	print("artp_decoder_test failures=", failures)
	quit(failures)

func _u32(v: int) -> PackedByteArray:
	var b := PackedByteArray(); b.resize(4); b.encode_u32(0, v); return b
func _u16(v: int) -> PackedByteArray:
	var b := PackedByteArray(); b.resize(2); b.encode_u16(0, v); return b
func _i16(v: int) -> PackedByteArray:
	var b := PackedByteArray(); b.resize(2); b.encode_u16(0, v); return b
