## FORM:INST INFO fields from the real CKPT data. RAWS x/y (F-16 84,112,
## F-22 139,104) and the ALT/KTS positions feed the live instrument rects.
extends SceneTree

const ScCkpt = preload("res://scripts/formats/sc_ckpt.gd")

var failures := 0


func _check(name: String, got: Vector2i, want: Vector2i) -> void:
	if got == want:
		print("PASS ", name, " ", got)
	else:
		failures += 1
		print("FAIL ", name, " got ", got, " want ", want)


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var f16: PackedByteArray = sc.read("OBJECTS/F16-CKPT.IFF")
	_check("F-16 RAWS INFO x/y", ScCkpt.info_xy(f16, "RAWS"), Vector2i(84, 112))
	_check("F-16 ALTI INFO x/y", ScCkpt.info_xy(f16, "ALTI"), Vector2i(161, 166))
	_check("F-16 AIRS INFO x/y", ScCkpt.info_xy(f16, "AIRS"), Vector2i(125, 166))
	var f22: PackedByteArray = sc.read("OBJECTS/F22-CKPT.IFF")
	_check("F-22 RAWS INFO x/y", ScCkpt.info_xy(f22, "RAWS"), Vector2i(139, 104))
	print("ckpt_info_test failures=", failures)
	quit(failures)
