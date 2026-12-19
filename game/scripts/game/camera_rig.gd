## Chase, cockpit and free-orbit cameras with smoothing.
extends Node3D

enum Mode { CHASE, COCKPIT, CLEAN, ORBIT, TARGET, VICTIM, WEAPON }
const NAMES := ["Chase", "Cockpit", "No cockpit", "Free orbit", "Target view", "Victim camera", "Weapon camera"]

var target: Node3D
## Focus of the target/victim/weapon cameras: the locked target or the
## launched weapon (set by the flight scene).
var focus: Node3D = null
## F7 pressed again: view from the target back at the player (manual p. 51).
var target_view_flip := false
var mode := Mode.CHASE
var fov := 70.0
var camera: Camera3D
var _orbit := Vector2(0.4, 0.25)
var _orbit_dist := 40.0
var _smoothed := Transform3D.IDENTITY
var _first := true
var cockpit_model: MeshInstance3D = null
var cockpit_shell: Node3D = null
var cockpit_instruments: Node3D = null   # live gauges inside the pit
var sbs_mode := false
# Procedural pilot silhouette below the pit (flight_scene builds the legs).
var pilot_node: Node3D = null
var vr_active := false           # OpenXR interface is initialized
# Flyby cutaway: a short scripted pass across the aircraft (waypoint reached).
var _flyby_prev := Mode.CHASE
var _flyby_t := -1.0
var _flyby_len := 3.0
# Waypoint jump animation: the original cut to a short cinematic when the
# aircraft "jumped" to the next area. Two beats: a fast pass from ahead of the
# nose down along the wing, then a pull-up into the trailing view.
var _jump_prev := Mode.CHASE
var _jump_t := -1.0
var _jump_len := 3.0
# Landing cinematic: first track the player, then settle at a fixed viewpoint
# beside the runway for the touchdown and roll-out.
var _land_t := -1.0
var _land_thr := Vector3.ZERO
var _land_dir := Vector3.FORWARD
var _land_ground_y := 0.0
const LAND_FOLLOW_S := 3.0
# Cockpit mouse look: drag the mouse to swing the view; a plain click resets
# the seat direction while releasing a drag preserves it. Degrees, clamped.
var _pit_aim := Vector2(0.0, 0.0)
var _pit_aim_sm := Vector2(0.0, 0.0)
var _pit_dragged := false
var _pit_mouse_press_active := false
var _pit_mouse_move := Vector2.ZERO   # accumulated mouse movement per frame
const PIT_AIM_MAX := 30.0     # degrees from the default view
const PIT_AIM_SPEED := 0.06   # degrees of smoothing per frame
const PIT_COCKPIT_OFFSET := Vector3(0.0, 0.9, -3.2)  # closer to the seat
const PIT_COCKPIT_PITCH_DEG := -1.0   # default near-level view (canopy + HUD, panel low)
const PILOT_LEGS_LOOK_DOWN_DEG := -12.0


var xr_origin: XROrigin3D = null
var xr_camera: XRCamera3D = null


func _ready() -> void:
	camera = Camera3D.new()
	camera.near = 0.3
	camera.far = 400000.0
	camera.doppler_tracking = Camera3D.DOPPLER_TRACKING_PHYSICS_STEP
	add_child(camera)
	if vr_active:
		# Proper Godot 4 XR setup: the headset's tracking drives XRCamera3D
		# relative to XROrigin3D. The origin follows the desktop camera's
		# transform, so every view mode (cockpit/chase) works in VR too.
		xr_origin = XROrigin3D.new()
		xr_origin.current = true
		add_child(xr_origin)
		xr_camera = XRCamera3D.new()
		xr_camera.near = 0.3
		xr_camera.far = 400000.0
		xr_origin.add_child(xr_camera)
		camera.current = false
		xr_camera.current = true


## Position the view. In VR the XROrigin3D carries the aircraft/camera pose
## and the headset's tracking is added on top by XRCamera3D.
func _set_cam(t: Transform3D) -> void:
	camera.global_transform = t
	if xr_origin != null:
		xr_origin.global_transform = t


func cycle() -> void:
	mode = (mode + 1) % Mode.size()
	_flyby_t = -1.0
	_jump_t = -1.0
	_land_t = -1.0
	_cine_t = -1.0
	camera.fov = fov
	_first = true
	_pit_aim = Vector2(0.0, 0.0)
	_pit_aim_sm = Vector2(0.0, 0.0)
	_pit_dragged = false
	_pit_mouse_press_active = false


## Jump straight to one camera view (original F1-F10 keys) instead of cycling.
## yaw_deg/pitch_deg preset the cockpit look direction (F3 left, F4 right,
## F5 back), in degrees.
func go(new_mode: int, yaw_deg := 0.0, pitch_deg := 0.0) -> void:
	mode = new_mode as Mode
	_flyby_t = -1.0
	_jump_t = -1.0
	_land_t = -1.0
	_cine_t = -1.0
	camera.fov = fov
	_first = true
	set_pit_aim(yaw_deg, pitch_deg)


## Preset the cockpit look direction. PIT_AIM_MAX only limits mouse dragging;
## presets may look further (the original F5 is the back view).
func set_pit_aim(yaw_deg: float, pitch_deg := 0.0) -> void:
	_pit_aim = Vector2(yaw_deg, pitch_deg)
	_pit_aim_sm = _pit_aim
	_pit_dragged = yaw_deg != 0.0 or pitch_deg != 0.0
	_pit_mouse_press_active = false
	_pit_mouse_move = Vector2.ZERO


## A cinematic flyby pass (about 3 s): the camera sweeps past the aircraft
## and returns to the previous view. Triggered when a waypoint is reached,
## cancelled by any camera cycle (as in the original's camera cuts).
func start_flyby(duration := 3.0) -> void:
	_flyby_prev = mode
	_flyby_len = duration
	_flyby_t = 0.0
	_first = true


func flyby_active() -> bool:
	return _flyby_t >= 0.0


func _flyby(dt: float) -> void:
	# Real time: fast travel runs at time_scale 8, which made a 5 s pass last
	# 0.6 s on screen.
	_flyby_t += dt / maxf(Engine.time_scale, 0.001)
	var k: float = clampf(_flyby_t / _flyby_len, 0.0, 1.0)
	var tx := target.global_transform
	var b := tx.basis.orthonormalized()
	# A dramatic sweep: start ahead-left of the nose, cross over the aircraft
	# and settle behind the tail (the original's pass at the waypoint).
	# Stay on the left side of the aircraft: crossing straight over the top
	# makes looking_at() roll 180 degrees and reads as a spin.
	var side: float = lerpf(-1.0, -0.28, k)
	var pos: Vector3 = tx.origin + b * Vector3(side * 70.0, lerpf(6.0, 15.0, k), lerpf(40.0, -18.0, k))
	var look: Vector3 = tx.origin + b * Vector3(0.0, 0.0, 6.0)
	var up: Vector3 = (b * Vector3.UP).lerp(Vector3.UP, k).normalized()
	_set_cam(Transform3D(Basis.looking_at(look - pos, up), pos))
	if _flyby_t >= _flyby_len:
		mode = _flyby_prev
		_flyby_t = -1.0
		_first = true


## Starts the waypoint-jump animation. Real time, like the flyby: a test run at
## time_scale 10 still shows the full pass. Any camera cycle cancels it.
func start_jump(duration := 3.0) -> void:
	_jump_prev = mode
	_jump_len = duration
	_jump_t = 0.0
	_flyby_t = -1.0
	_first = true


func _jump(dt: float) -> void:
	_jump_t += dt / maxf(Engine.time_scale, 0.001)
	var k: float = clampf(_jump_t / _jump_len, 0.0, 1.0)
	var tx := target.global_transform
	var b := tx.basis.orthonormalized()
	var pos: Vector3
	var look: Vector3
	# One continuous path: the old two-phase version snapped the look target
	# at k=0.6 (b*(-26,1,-20) -> -b.z*20) and the camera spun on the cut.
	var s := smoothstep(0.0, 1.0, k)
	pos = tx.origin + b * Vector3(lerpf(-95.0, 0.0, s), lerpf(15.0, 7.0, s), lerpf(95.0, 26.0, s))
	look = tx.origin - b.z * lerpf(0.0, 60.0, s)
	var up := (b * Vector3.UP).lerp(Vector3.UP, s).normalized()
	_set_cam(Transform3D(Basis.looking_at(look - pos, up), pos))
	camera.fov = lerpf(fov, fov * 0.82, sin(k * PI))
	if _jump_t >= _jump_len:
		camera.fov = fov
		mode = _jump_prev
		_jump_t = -1.0
		_first = true


## Starts the autoland shot. The camera follows the aircraft for a few seconds,
## then drifts to a fixed spot beside the runway and pans to track it down
## the runway (telephoto punch-in as it closes).
func start_landing_anim(threshold: Vector3, direction: Vector3, ground_y: float) -> void:
	_land_thr = threshold
	_land_dir = direction.normalized()
	_land_ground_y = ground_y
	_land_t = 0.0
	_jump_t = -1.0
	_flyby_t = -1.0
	_first = true


func stop_landing_anim() -> void:
	_land_t = -1.0
	_first = true
	if camera != null:
		camera.fov = fov


func landing_anim_active() -> bool:
	return _land_t >= 0.0


func _landing_anim(dt: float) -> void:
	_land_t += dt / maxf(Engine.time_scale, 0.001)
	if not is_instance_valid(target):
		return
	var tx := target.global_transform
	var side: Vector3 = _land_dir.cross(Vector3.UP).normalized()
	var gy: float = _land_ground_y
	# Along-track position of the aircraft relative to the threshold:
	# negative on the approach, positive on the runway.
	var along: float = (tx.origin - _land_thr).dot(_land_dir)
	var look: Vector3 = tx.origin
	if target.get("velocity") != null:
		var lead: Vector3 = target.velocity * 0.25
		look += lead.limit_length(25.0)
	# A four-shot cinematic sequence driven by `along` (not by time), so it
	# always shows the approach, the flare and the rollout in order:
	#   A far follow -> B low hero shot from beside the threshold ->
	#   C tight low short-final -> D trackside for the flare + roll-out.
	var pos: Vector3
	var cam_fov: float
	if along < -3500.0:
		var b := tx.basis.orthonormalized()
		pos = tx.origin + b * Vector3(40.0, 8.0, 10.0)
		look = tx.origin + b * Vector3(0.0, 1.0, -8.0)
		cam_fov = fov
	elif along < -1200.0:
		var s := smoothstep(0.0, 1.0, inverse_lerp(-3500.0, -1200.0, along))
		var b := tx.basis.orthonormalized()
		var a_pos: Vector3 = tx.origin + b * Vector3(40.0, 8.0, 10.0)
		var a_look: Vector3 = tx.origin + b * Vector3(0.0, 1.0, -8.0)
		var b_pos: Vector3 = _land_thr - _land_dir * 1800.0 + side * 220.0
		b_pos.y = gy + 35.0
		pos = a_pos.lerp(b_pos, s)
		look = a_look.lerp(look, s)
		cam_fov = lerpf(fov, 45.0, s)
	elif along < -120.0:
		var s := smoothstep(0.0, 1.0, inverse_lerp(-1200.0, -120.0, along))
		var b_pos: Vector3 = _land_thr - _land_dir * 1200.0 + side * 160.0
		b_pos.y = gy + 22.0
		var c_pos: Vector3 = _land_thr - _land_dir * 250.0 + side * 90.0
		c_pos.y = gy + 8.0
		pos = b_pos.lerp(c_pos, s)
		cam_fov = lerpf(45.0, 34.0, s)
	else:
		var s := clampf(along / 1200.0, 0.0, 1.0)
		var c_pos: Vector3 = _land_thr + _land_dir * 250.0 + side * 90.0
		c_pos.y = gy + 8.0
		var d_pos: Vector3 = _land_thr + _land_dir * 700.0 + side * 140.0
		d_pos.y = gy + 12.0 + 24.0 * s
		pos = c_pos.lerp(d_pos, s)
		cam_fov = lerpf(34.0, 42.0, s)
	_set_cam(Transform3D(Basis.looking_at(look - pos, Vector3.UP), pos))
	if camera != null:
		camera.fov = cam_fov


## Cinematic shot around another aircraft (the join-up with the MISN-1A
## C-130): the camera starts ahead and low on the left of `focus`, sweeps
## along its side and ends high behind it, looking at the formation slots.
## Real time, like the flyby. Any camera cycle ends it.
var _cine_focus: Node3D
var _cine_t := -1.0
var _cine_len := 7.0

func start_cinematic(focus: Node3D, duration := 7.0) -> void:
	_cine_focus = focus
	_cine_len = duration
	_cine_t = 0.0
	_flyby_t = -1.0


func cinematic_active() -> bool:
	return _cine_t >= 0.0


## Advances the cinematic clock from the PHYSICS step (fixed dt), not from
## _process: the joinup end condition reads cinematic_active(), so a
## wall-clock-driven timer made the player's joinup release frame differ
## between otherwise identical runs (DET pair #5/#6, frame 1001).
func advance_cinematic(dt: float) -> void:
	if _cine_t < 0.0:
		return
	_cine_t += dt / maxf(Engine.time_scale, 0.001)
	if _cine_t >= _cine_len:
		_cine_t = -1.0
		_first = true


func _cinematic(_dt: float) -> void:
	if _cine_focus == null or not is_instance_valid(_cine_focus) or not _cine_focus.alive:
		_cine_t = -1.0
		_first = true
		return
	var k: float = smoothstep(0.0, 1.0, clampf(_cine_t / _cine_len, 0.0, 1.0))
	var tx := _cine_focus.global_transform
	var b := tx.basis.orthonormalized()
	# Model space: -Z forward, +X right, +Y up.
	# Behind-left of the transport, drifting up and in: the fighters coming
	# from behind fly past the camera into their slots. Heading-only frame and
	# world up, so the shot stays level while the transport banks.
	var fwd := Vector3(-b.z.x, 0.0, -b.z.z).normalized()
	var right := fwd.cross(Vector3.UP).normalized()
	var pos: Vector3 = tx.origin + right * lerpf(-110.0, -55.0, k) + Vector3.UP * lerpf(20.0, 38.0, k) - fwd * lerpf(230.0, 130.0, k)
	var look: Vector3 = tx.origin + right * 25.0 - fwd * 45.0
	_set_cam(Transform3D(Basis.looking_at(look - pos, Vector3.UP), pos))


func mode_name() -> String:
	return NAMES[mode]


## Cockpit mouse look: dragging swings the view, a plain left click returns to
## the default seat direction (after a short press so accidental presses while
## moving elsewhere do not reset).
func _cockpit_mouse_look(dt: float) -> void:
	var pressed: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var d: Vector2 = _pit_mouse_move
	_pit_mouse_move = Vector2.ZERO
	if pressed:
		_pit_mouse_press_active = true
		if d.length() > 0.02:
			_apply_cockpit_mouse_delta(d)
			_pit_dragged = true
	elif _pit_mouse_press_active:
		# Left click (no real drag) returns the view to the default seat.
		if not _pit_dragged:
			_pit_aim = Vector2(0.0, 0.0)
		_pit_mouse_press_active = false
		_pit_dragged = false
	_pit_aim.x = clampf(_pit_aim.x, -PIT_AIM_MAX, PIT_AIM_MAX)
	_pit_aim.y = clampf(_pit_aim.y, -PIT_AIM_MAX, PIT_AIM_MAX)
	_pit_aim_sm.x = move_toward(_pit_aim_sm.x, _pit_aim.x, PIT_AIM_SPEED)
	_pit_aim_sm.y = move_toward(_pit_aim_sm.y, _pit_aim.y, PIT_AIM_SPEED)


func _apply_cockpit_mouse_delta(delta: Vector2) -> void:
	var speed: float = float(Settings.get_value("controls", "mouse_sensitivity"))
	_pit_aim.x -= delta.x * 0.20 * speed
	_pit_aim.y -= delta.y * 0.20 * speed
	_pit_aim.x = clampf(_pit_aim.x, -PIT_AIM_MAX, PIT_AIM_MAX)
	_pit_aim.y = clampf(_pit_aim.y, -PIT_AIM_MAX, PIT_AIM_MAX)


func _is_looking_down() -> bool:
	if vr_active and xr_camera != null:
		var forward: Vector3 = -xr_camera.global_transform.basis.z.normalized()
		var aircraft_up: Vector3 = target.global_transform.basis.y.normalized()
		return forward.dot(aircraft_up) < -sin(deg_to_rad(absf(PILOT_LEGS_LOOK_DOWN_DEG)))
	return _pit_aim_sm.y + PIT_COCKPIT_PITCH_DEG <= PILOT_LEGS_LOOK_DOWN_DEG


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_pit_mouse_move += event.relative
	if mode == Mode.ORBIT or mode == Mode.VICTIM:
		if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			_orbit += Vector2(-event.relative.x, event.relative.y) * 0.005 * float(Settings.get_value("controls", "mouse_sensitivity"))
			_orbit.y = clampf(_orbit.y, -1.4, 1.4)
		elif event is InputEventMouseButton and event.pressed:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_orbit_dist = maxf(12.0, _orbit_dist * 0.9)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_orbit_dist = minf(400.0, _orbit_dist * 1.1)


func _process(dt: float) -> void:
	if target == null:
		return
	camera.fov = fov
	var tx := target.global_transform
	var model: Node3D = target.get("model_instance")
	# During a flyby the camera is outside even if the chosen view is the
	# cockpit: show the aircraft (it was hidden -> the pass showed empty sky).
	var in_seat: bool = mode == Mode.COCKPIT or mode == Mode.CLEAN
	var cutaway: bool = _flyby_t >= 0.0 or _jump_t >= 0.0 or _cine_t >= 0.0 or _land_t >= 0.0
	var outside: bool = not in_seat or cutaway
	if model:
		model.visible = outside and target.alive
	if cockpit_model != null:
		# "No cockpit" keeps the seat camera but drops the pit mesh and legs.
		cockpit_model.visible = in_seat and mode == Mode.COCKPIT and not cutaway and target.alive
	if cockpit_shell != null:
		cockpit_shell.visible = in_seat and mode == Mode.COCKPIT and not cutaway and target.alive
	if pilot_node != null:
		pilot_node.visible = in_seat and mode == Mode.COCKPIT and not cutaway and target.alive \
			and _is_looking_down()
	if cockpit_instruments != null:
		# Keep the original panel in cockpit view; the clean seat view gets a
		# lower floating instrument cluster without the cockpit shell.
		var cockpit_view: bool = mode == Mode.COCKPIT and not cutaway and target.alive
		var clean_view: bool = mode == Mode.CLEAN and not cutaway and target.alive
		if cockpit_instruments.has_method("set_camera_view"):
			cockpit_instruments.set_camera_view(cockpit_view, clean_view)
		var hud_glass = cockpit_instruments.get("hud_quad")
		if hud_glass is MeshInstance3D:
			# In XR the HUD is rendered by the composition layer; avoid a second
			# aircraft-mounted copy over the same flight symbology.
			hud_glass.visible = in_seat and (not vr_active or sbs_mode) and not cutaway and target.alive
		# Above the seat's tail: the legs hang down and read in front of the
		# flat pit silhouette.
		var mi: Node3D = target.get("model_instance")
		if mi != null and mi.mesh != null:
			var bb: AABB = mi.mesh.get_aabb()
			var seat := Vector3(bb.position.x + bb.size.x * 0.5,
				bb.position.y + bb.size.y * 0.54,
				bb.position.z + bb.size.z * 0.48)
			var seat_world: Vector3 = mi.global_transform * seat
			var cockpit_basis: Basis = tx.basis.orthonormalized()
			pilot_node.global_transform = Transform3D(cockpit_basis,
				seat_world + cockpit_basis * Vector3(0.0, -0.8, -2.0))
	if in_seat and not vr_active:
		_cockpit_mouse_look(dt)
	if _cine_t >= 0.0:
		_cinematic(dt)
		return
	if _land_t >= 0.0:
		_landing_anim(dt)
		return
	if _jump_t >= 0.0:
		_jump(dt)
		return
	if _flyby_t >= 0.0:
		_flyby(dt)
		return
	var desired: Transform3D
	match mode:
		Mode.CHASE:
			var b := tx.basis.orthonormalized()
			# Slight right-rear quarter offset: dead-centre chase hides the
			# vertical fin edge-on against the spine.
			var pos := tx.origin + b * Vector3(3.5, 4.5, 24.0)
			var look := tx.origin - b.z * 60.0
			desired = Transform3D(Basis.looking_at(look - pos, b.y), pos)
			var k := 1.0 if _first else 1.0 - exp(-dt * 6.0)
			_smoothed = _smoothed.interpolate_with(desired, k)
			_set_cam(_smoothed)
		Mode.COCKPIT, Mode.CLEAN:
			var pos := tx.origin + tx.basis * PIT_COCKPIT_OFFSET
			# Sit IN the seat: derive the cockpit spot from the model's AABB
			# (the RealSpace meshes point their nose at +z in mesh space, the
			# canopy sits ~38 % back from the nose). The AABB is in MESH
			# space, so it must be transformed by the model_instance node -
			# not by the aircraft basis (the mesh may be yawed 180 degrees
			# relative to the airframe).
			var mi: Node3D = target.get("model_instance")
			if mi != null and mi.mesh != null:
				var bb: AABB = mi.mesh.get_aabb()
				# Move well forward in the pit, to the control-stick / legs
				# position the original view was framed from: low in the mesh
				# and toward the front, not the rear seat corner.
				# Original libRealSpace: pilot eye ~3 units above the plane
				# origin, instruments at 5.8-6.2 units in front. Inside the pit
				# mesh that means forward (+Z in mesh space) and high in Y.
				var seat := Vector3(bb.position.x + bb.size.x * 0.5,
					bb.position.y + bb.size.y * 0.54,
					bb.position.z + bb.size.z * 0.48)
				pos = mi.global_transform * seat
			var cam_basis := tx.basis.orthonormalized()
			if not vr_active:
				cam_basis = cam_basis.rotated(Vector3.UP, deg_to_rad(_pit_aim_sm.x))
				cam_basis = cam_basis.rotated(cam_basis.x, deg_to_rad(_pit_aim_sm.y + PIT_COCKPIT_PITCH_DEG))
			_set_cam(Transform3D(cam_basis, pos))
		Mode.ORBIT:
			var dir := Vector3(sin(_orbit.x) * cos(_orbit.y), sin(_orbit.y), cos(_orbit.x) * cos(_orbit.y))
			var pos := tx.origin + dir * _orbit_dist
			_set_cam(Transform3D(Basis.looking_at(tx.origin - pos, Vector3.UP), pos))
		Mode.TARGET:
			# F7: keep player and target in view. First press looks at the target
			# from the player's seat, the second reverses (target foreground).
			var tgt: Node3D = focus if is_instance_valid(focus) else target
			var eye_node: Node3D = tgt if target_view_flip else target
			var look_node: Node3D = target if target_view_flip else tgt
			var eye_t := eye_node.global_transform
			var look := look_node.global_position
			var pos := eye_t.origin + eye_t.basis * Vector3(0.0, 1.2, -2.0)
			if look.distance_to(pos) < 0.5:
				look = pos - eye_t.basis.z * 10.0
			_set_cam(Transform3D(Basis.looking_at(look - pos, Vector3.UP), pos))
		Mode.VICTIM:
			# F9: close-up of the target being engaged, orbitable with the mouse.
			var tgt: Node3D = focus if is_instance_valid(focus) else target
			var tt := tgt.global_transform
			var dir := Vector3(sin(_orbit.x) * cos(_orbit.y), sin(_orbit.y), cos(_orbit.x) * cos(_orbit.y))
			var pos := tt.origin + dir * minf(_orbit_dist, 30.0)
			_set_cam(Transform3D(Basis.looking_at(tt.origin - pos, Vector3.UP), pos))
		Mode.WEAPON:
			# F10: ride behind the last launched weapon, looking along it.
			var wpn: Node3D = focus if is_instance_valid(focus) else target
			var wt := wpn.global_transform
			var pos := wt.origin + wt.basis * Vector3(0.0, 5.0, 16.0)
			_set_cam(Transform3D(Basis.looking_at(wt.origin - pos, wt.basis.y), pos))
	_first = false
