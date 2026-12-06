extends SceneTree

func _initialize() -> void:
	for v in [100, 110, 120, 127, 128, 150, 200]:
		var m := StandardMaterial3D.new()
		m.render_priority = v
		print("set priority ", v, " -> ", m.render_priority)
	quit(0)
