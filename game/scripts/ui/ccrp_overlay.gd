## CCRP-style bomb-release overlay inside the tracking viewport (manual p. 36).
## The death dot marks the predicted impact; the fall line runs toward the
## target and two bars converge as the release point approaches.
extends Control

const Bomb = preload("res://scripts/game/bomb.gd")

var windows = null
var host_scene = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	if windows == null:
		return
	if windows.follow == null or not is_instance_valid(windows.follow):
		return
	var bomb = windows.follow
	if not bomb.has_method("predict_impact"):
		return
	var terrain_data = host_scene.get("terrain") if host_scene != null else null
	if terrain_data == null:
		return
	var impact = Bomb.predict_impact(bomb.global_position, bomb.velocity, bomb.spec.drag, terrain_data)
	if impact == null:
		return
	var cam: Camera3D = windows.track_cam
	if cam == null:
		return
	var aim: Vector3 = impact
	if windows.look != null and is_instance_valid(windows.look):
		aim = windows.look.center() if windows.look.has_method("center") else windows.look.global_position
	if cam.is_position_behind(impact) or cam.is_position_behind(aim):
		return
	var a: Vector2 = cam.unproject_position(impact)
	var b: Vector2 = cam.unproject_position(aim)
	draw_line(a, b, Color(0.35, 1.0, 0.45, 0.9), 2.0)
	draw_arc(a, 8.0, 0.0, TAU, 16, Color(1.0, 0.72, 0.25, 0.95), 2.0)
	draw_circle(a, 2.0, Color(1.0, 0.72, 0.25, 0.95))
	# Bars meet when the bomb is ready to release.
	var t: float = clampf((a - b).length() / 160.0, 0.0, 1.0)
	var mid: Vector2 = a.lerp(b, 0.5)
	var down: Vector2 = Vector2(0, -24.0 * (1.0 - t))
	var up: Vector2 = Vector2(0, 24.0 * (1.0 - t))
	draw_line(mid + down + Vector2(-18, 0), mid + down + Vector2(18, 0), Color(1.0, 0.72, 0.25, 0.95), 3.0)
	draw_line(mid + up + Vector2(-18, 0), mid + up + Vector2(18, 0), Color(1.0, 0.72, 0.25, 0.95), 3.0)
