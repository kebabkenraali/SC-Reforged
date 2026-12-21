## Flight over an original terrain area: free flight, or an original mission
## (player start, enemy aircraft, base targets, waypoints). Ground objects from
## the terrain's own object lists are always placed. Rendered with modern
## lighting, shadows, fog and post-processing.
extends Node3D

const Aircraft = preload("res://scripts/game/aircraft.gd")
const CameraRig = preload("res://scripts/game/camera_rig.gd")
const Hud = preload("res://scripts/game/hud.gd")
const Effects = preload("res://scripts/game/effects.gd")
const PauseMenu = preload("res://scripts/ui/pause_menu.gd")
const GroundObject = preload("res://scripts/game/ground_object.gd")
const RealSpaceModel = preload("res://scripts/formats/realspace_model.gd")
const Weapons = preload("res://scripts/game/weapons.gd")
const Missile = preload("res://scripts/game/missile.gd")
const Bomb = preload("res://scripts/game/bomb.gd")
const MissionVM = preload("res://scripts/game/mission_vm.gd")
const AircraftMeshes = preload("res://scripts/game/aircraft_meshes.gd")
const ExternalModels = preload("res://scripts/game/external_models.gd")
const Iff = preload("res://scripts/formats/iff.gd")

const ENEMY_MODELS := ["OBJECTS/MIG29.IFF", "OBJECTS/MIG21.IFF", "OBJECTS/MIG29GRA.IFF"]
const BULLET_SPEED := 1050.0
const BULLET_LIFE := 2.0
const DETECT_RANGE := 22000.0     # enemy fighters engage inside this distance
const ALLY_ENGAGE_RANGE := 10000.0  # wingmen break formation for bandits inside this distance
const GROUND_ATTACK_APPROACH_DISTANCE := 12000.0
const AUTOPILOT_COMBAT_BANK_LIMIT := 1.0471975512
const AUTOPILOT_ROUTE_BANK_LIMIT := 0.7853981634
const A2_DEPARTURE_DISTANCE := 25000.0
const A2_SYNTHETIC_RUNWAY_HALF_LENGTH := 2500.0
const A2_SYNTHETIC_RUNWAY_WIDTH := 80.0
## Non-combat aircraft (model name fragments): they never dogfight.
const TRANSPORT_MODELS := ["C130", "747", "L1011", "E-3", "E3SENTRY", "LEAR", "KC135", "CARGO"]
const LOCK_CONE := 0.52           # player missile lock half-angle (rad)
const SAFE_RADIUS := 8000.0       # terrain AA this close to the player start is friendly

signal exit_to_menu
signal restart
signal mission_result(success: bool)    # campaign mode: leave the debrief

const Debrief = preload("res://scripts/ui/debrief.gd")
const FEET_M := 0.3048         # metres per foot (original units are feet)
const GLIDE_SLOPE := 3.0          # degrees
## Threshold crossing height of the landing autopilot's glide path (m). A path
## from the threshold itself left no margin over the ground 500 m short of the
## MISN-1A runway (8 m above threshold level): full flights hit it.
const GLIDE_TCH := 15.0

var area := "CANYON"
var plane_model := "OBJECTS/F-16DES.IFF"
var camera_mode := 0
var vr_active := false        # OpenXR headset: place the rig at the pilot's eyes
var sbs_mode := false         # SBS flight HUD is aircraft-mounted, not a composition layer
var mission_file := ""
var campaign_mode := false
var campaign: Object = null          # Campaign instance (for loadout access)
var spawn_area := -1          # testing: start airborne near this mission area
var debug_log := false        # testing: print player and combat state every second
var det_log := false          # testing: DET determinism trace (see tmp/determinism_design.md)
var det_all := false          # testing: DET every frame instead of every 30 + state changes
var _det_last_nav := -1
var _det_last_hash := -1
var autopilot := false        # testing: the player's aircraft attacks the nearest enemy itself
var _script_autopilot_enabled := false
var endless_ammo := false     # testing: missiles/countermeasures are never depleted
var kill_enemies := false     # testing cheat (--kill_enemies): every enemy / target dies as it appears
var no_enemies := false       # testing (--no_enemies): no hostile aircraft or defences
var god_mode := false         # testing cheat (--god): the player aircraft cannot be damaged
var _loadout := {}            # the aircraft's original from the WPNS loadout, filled up by endless_ammo
var bomb_run := false         # testing: start at the computed release point for a mission target
var debrief_after := -1.0     # testing: end the mission (as landed) after this many seconds
var approach := false         # testing: start on final approach to the home runway
var aborted := false          # campaign: left through the pause menu (original exit code 5)
var auto_land_test := false   # testing (--autoland): start the auto-landing at once
var approach_dist := 8000.0   # --approach=M: distance from the threshold
var approach_high := 120.0    # --approach_high=M: height above the 3 deg slope
var approach_speed := 115.0   # --approach_speed=M/S

# Autopilot modes (toggled by player input)
var autopilot_waypoint := false   # follow mission waypoints
var autopilot_land := false       # land at home runway
# Waypoint approach reposition (F7): the old fast travel jumped straight onto
# the waypoint, which skipped the scenario area and left escorts flying the
# wrong leg. Instead the player and the friendly aircraft with them are placed
# on the approach, 10 km short of the active waypoint; the route and its scene
# triggers are still ahead of them.
var approach_jump := false        # true while the short reposition flyby plays
var _ft_flyby_left := 0.0         # real seconds left in that flyby
const JUMP_ANIM_S := 3.0          # length of the original-style jump cutscene
const TRAVEL_SAFE_M := 20000.0    # enemies inside this block the jump
const APPROACH_OFFSET_M := 10000.0  # spawn this far before the waypoint
var _approach_done_nav := -1        # last waypoint already repositioned by --fasttravel
var _log_timer := 0.0
var _ap_debug := ""
var _ap_run_out := false
var _ap_goaround := false         # landing autopilot: missed approach, fly out and re-enter
var _ap_goaround_reason := ""
var _ap_goaround_started := 0.0   # sim time the current go-around was latched
var _ap_departure_checked := false
var _ap_departure_active := false
var _ap_departure_target := Vector3.ZERO
var _ap_pr_cmd := NAN             # last pitch-rate command (debug)
## AI pilot may release weapons only with this explicit flag (--ap_fire).
## The original autopilot flies the route; it does not fight or fire.
var ap_fire := false
## Testing (--auto_loadout): pick the stores by mission content (air vs ground).
var auto_loadout := false

var mission
var ground_objects: Array = []
var targets: Array = []       # mission objectives (aircraft and ground objects)
var waypoints: Array = []     # [{ name, pos }]
var mission_complete := false
var _player_start := {}
var _a2_landing_direction := Vector3.ZERO
var _mesh_cache := {}

# Mission script state
var allies: Array = []           # friendly AI aircraft (wingmen, transports)
var nav_index := 0               # current waypoint of the player's route
var flags := {}                  # script flags (52 / 53)
var vm_vars := {}                # script variables (10/11/50/55/56/23)
var _actions := {}               # owner key -> { op, arg, t0 }
var _global_blocks: Array = []   # blocks not referenced by parts or scenes
var _script_timer := 0.0
var _pending_messages: Array = []

# Statistics for the debrief
var stats := {"shots": 0, "missiles": 0, "bombs": 0, "air_kills": 0, "ground_kills": 0, "wingman_air_kills": 0, "wingman_ground_kills": 0}
var radio_log: Array = []
var mission_over := false
var _t_start := 0.0
var _sim_time := 0.0             # simulated seconds (physics time: follows --speed and the time warp)
var _was_airborne := false
var _ground_time := 0.0          # seconds continuously on the ground after flight
var _td_valid := false           # first ground contact after being airborne (landing report)
var _td_pos := Vector3.ZERO
var _td_speed := 0.0
var _td_sim := 0.0
var _layer: CanvasLayer

# Cockpit audio (the player's own aircraft is heard non-positionally)
var _snd := {}                   # name -> AudioStreamPlayer
var _player_firing := false
var _hit_sound_cd := 0.0
var home_runway                  # ground object of the runway nearest the start
var _script_success := false     # PROG 0F / script flag / register 0 success
var _success_flag := -1          # flag gating the mission's success radio call
var _exit_code := 0              # PROG 0F n: 1 = success, other = failure
var _vm_prepared := {}           # B3-B5 prepared targets, keyed by owner

var _player_key := -1            # the player's PART id, used by its VM actions
var _part_nodes := {}            # PART index -> node
var _escort_ids := {}            # part id -> true when something escorts it (ally transport)
var _dormant := {}               # PART index -> true while waiting for activation
var _scene_wait := {}            # PART index -> scene k: aircraft created when the player enters scene k
var _scene_entered: Array = []
var _scene_left := {}            # scene index -> true once the player left its area (instrumentation)
var _chat_timer := 18.0           # cockpit radio chatter cadence
var _scene_timer := 0.0
var _pal: PackedColorArray
var _smooth := true
var _activating := false
var cockpit_model: MeshInstance3D   # original 3D cockpit (visible in cockpit view)
var cockpit_style := "original"    # "photo" = image-built F-16 cockpit shell
var photo_shell = null              # f16_photo_cockpit.gd instance when active
var cockpit_instruments: Node3D = null  # live gauges from the original FORM:CKPT layout
const CockpitInstrumentEditor := preload("res://scripts/ui/cockpit_instrument_editor.gd")
var _instrument_editor = null
var cockpit_windows = null              # kill-cam + event windows (Arcade / both modes)
var _pilot_node: Node3D = null      # small procedural pilot silhouette below the pit

var terrain
var player
var enemies: Array = []
var rig
var hud
var kills := 0
var _bullets: Array = []      # [{ pos, vel, life, owner }]
var _tracers: MultiMeshInstance3D
var _pause: Control
var _respawn_timer := -1.0
var _sun: DirectionalLight3D
var _env: Environment
var _max_object_height := 0.0
var missiles_in_flight: Array = []
var aa_sites: Array = []
var player_lock = null           # enemy aircraft the player's missiles would fire at
var ground_lock = null           # ground object an AGM would be fired at
var weapon_mode := "air"         # Weapons.MODES
var selected_weapon := ""        # exact store selected in the armament screen
var bombs_in_flight: Array = []
var _missile_meshes := {}
var _specs := {}
var _release_cooldown := 0.0
# Wingman radio (Y opens the menu, N cycles, Enter sends)
const WINGMAN_COMMANDS := ["ENGAGE", "COVER ME", "ATTACK MY TARGET", "RETURN TO BASE"]
var radio_menu_open := false
var radio_menu_index := 0
var wingman_command := ""


func _ready() -> void:
	_script_autopilot_enabled = autopilot
	var t0 := Time.get_ticks_msec()
	if mission_file != "":
		mission = SCData.mission(mission_file)
		if mission != null:
			area = mission.area
	var pal_name: String = SCData.world_palette(area)
	var world_pal: PackedColorArray = SCData.palette(pal_name)
	var obj_pal: PackedColorArray = SCData.palette()
	var smooth: bool = Settings.get_value("video", "smooth_textures")
	# Free flight has no _setup_mission call, but the cockpit and ground models
	# still need the object palette and texture setting.
	_pal = obj_pal
	_smooth = smooth

	_build_environment()
	terrain = SCData.terrain(area)
	if terrain != null:
		var type_cols: PackedColorArray = terrain.type_colors(SCData.read(pal_name))
		var terrain_mat := _terrain_material(world_pal, smooth)
		for chunk in terrain.build_chunks(type_cols, terrain_mat):
			add_child(chunk)
		_add_outer_ground(type_cols, terrain_mat)

	if terrain != null:
		for o in terrain.objects:
			_add_ground_object(o.model, o.destroyed, o.pos, 0.0, obj_pal, smooth)

	if mission != null:
		_setup_mission(obj_pal, smooth)
	else:
		player = _spawn(plane_model, obj_pal, smooth)
		var sp := Vector3(0, 0, terrain.world_size() * 0.25 if terrain else 0.0)
		sp.y = (terrain.height_at(sp.x, sp.z) if terrain else 0.0) + 1500.0
		_player_start = {"pos": sp, "heading": PI, "air": true}
	player.is_player = true
	player.crashed.connect(_on_player_down)
	player.destroyed.connect(_on_player_down)
	if mission != null and player.has_signal("damaged"):
		var pp = mission.player_part()
		player.set_meta("actor", mission.cast[pp.id] if pp != null and pp.id < mission.cast.size() else "")
		player.damaged.connect(_on_aircraft_damaged)
	_radio_player = AudioStreamPlayer.new()
	_radio_player.volume_db = 2.0
	add_child(_radio_player)
	_place_player()

	for i in (0 if no_enemies or mission != null else 4):
		var e = _spawn(ENEMY_MODELS[i % ENEMY_MODELS.size()], obj_pal, smooth)
		if e == null:
			continue
		e.destroyed.connect(_on_enemy_destroyed)
		e.crashed.connect(_on_enemy_destroyed)
		enemies.append(e)
		var ang := TAU * i / 4.0
		_place(e, Vector3(sin(ang), 0, cos(ang)) * 9000.0, ang + PI * 0.5)

	for e in enemies:
		e.hostile = true
	if not no_enemies:
		_setup_air_defences()
	for o in ground_objects:
		_max_object_height = maxf(_max_object_height, o.global_position.y + o.radius * 2.0)

	_tracers = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Effects.tracer_mesh()
	mm.instance_count = 256
	mm.visible_instance_count = 0
	_tracers.multimesh = mm
	_tracers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_tracers)

	rig = CameraRig.new()
	rig.target = player
	rig.mode = camera_mode
	rig.vr_active = vr_active
	rig.sbs_mode = sbs_mode
	add_child(rig)
	_setup_cockpit_model()
	# The armament screen starts on the first carried store of this aircraft.
	_select_default_weapon()

	var layer := CanvasLayer.new()
	add_child(layer)
	_layer = layer
	_setup_cockpit_audio()
	_t_start = _sim_time
	_find_home_runway()
	if approach and home_runway != null:
		_setup_approach()
	if debrief_after >= 0.0 and mission != null:
		get_tree().create_timer(debrief_after).timeout.connect(func(): _end_mission("landed"))
	hud = Hud.new()
	hud.scene = self
	layer.add_child(hud)
	if cockpit_instruments != null:
		cockpit_instruments.attach_hud(hud, layer)
	for pm in _pending_messages:
		hud.message(pm[0], pm[1])
	_pause = PauseMenu.new()
	_pause.resume.connect(_set_paused.bind(false))
	_pause.quit_to_menu.connect(func():
		get_tree().paused = false
		if campaign_mode:
			aborted = true    # the original's "abort": as if the mission was not flown
			mission_result.emit(false)
		else:
			exit_to_menu.emit())
	_pause.visible = false
	layer.add_child(_pause)
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_pause.process_mode = Node.PROCESS_MODE_WHEN_PAUSED

	Settings.changed.connect(_apply_settings)
	_apply_settings()
	if mission != null:
		var goal: String = " / ".join(mission.messages.slice(0, 3))
		_say("%s (%s): %s. Throttle: Shift, rotate: S." % [mission.name, mission_file.get_file().get_basename(), goal], 8.0)
	else:
		_say("%s - %s. Shoot down the MiGs (Space), C changes camera." % [area, player.display_name], 6.0)
	print("Flight scene ready in %d ms (palette %s)" % [Time.get_ticks_msec() - t0, pal_name])


func _spawn(model_name: String, pal: PackedColorArray, smooth: bool):
	var override_mesh = ExternalModels.override_mesh(model_name)
	var model = SCData.model(model_name)
	var modern: Mesh = null
	if override_mesh == null:
		if model == null:
			# No original data (e.g. the demo): the shipped procedural mesh is
			# the fallback for this aircraft.
			modern = AircraftMeshes.build(model_name)
		elif Settings.get_value("video", "modern_models", false):
			# Explicitly requested: procedural mesh instead of the original data.
			modern = AircraftMeshes.build(model_name)
	var use_mesh: Mesh = override_mesh if override_mesh != null else modern
	if model == null and use_mesh == null:
		push_warning("Model missing: " + model_name)
		return null
	var a = Aircraft.new()
	a.setup(model, pal, smooth, use_mesh, model_name)
	a.terrain = terrain
	if use_mesh == modern and modern != null:
		a.model_instance.set_surface_override_material(AircraftMeshes.ACCENT, AircraftMeshes.accent_material(model_name))
	add_child(a)
	if player != null:            # the player is created first and heard in the cockpit
		Sfx.attach_engine(a)
	return a


func _setup_mission(pal: PackedColorArray, smooth: bool) -> void:
	_pal = pal
	_smooth = smooth
	# The original tagged escort targets with its own side byte (MISN-1A's
	# cargo is side 1 like the MiGs, yet "C-130 joins you" makes it a
	# friend). An escort (a8) only makes the target a FRIEND when the
	# block owner is on the player's side; enemy escorts (Egypt's AWACS
	# flights) must keep their enemy classification.
	var start = mission.player_part()
	_success_flag = _find_success_flag("mission accomplished")
	_escort_ids.clear()
	for i in mission.parts.size():
		var p: Dictionary = mission.parts[i]
		if _camp_of(p) != _camp_of(start):
			continue
		for s in p.slots:
			if s >= 0 and s < mission.blocks.size():
				for id in mission.block_args(s, 0xa8):
					_escort_ids[id] = true
	player = _spawn("OBJECTS/%s.IFF" % start.model, pal, smooth)
	if player == null:
		player = _spawn(plane_model, pal, smooth)
	# The player is on the friendly side. It used to stay at the neutral
	# default 0: is_hostile_to() then treated the player as non-hostile for
	# every enemy (they never engaged), while _air_defences() used
	# `player.team != 1` and let even own-side AA fire at the player
	# (MISN-13B: ZSU-23 team=1 killed the player).
	player.team = 1
	player.god_mode = god_mode
	# Manual p. 14: original "Realistic Flight" applies only to the F-16,
	# reducing thrust 20% and increasing wing drag 20%. Our realistic mode
	# uses the same numbers; Arcade/other modes keep the original constants.
	if player != null and not Settings.is_arcade() and "F-16" in player.display_name.to_upper():
		player.thrust_mil *= 0.8
		player.thrust_ab *= 0.8
		player.drag_scale = 1.2
		print("FLIGHT: realistic F-16 modifiers (thrust 80%, drag 120%)")
	
	# Apply custom loadout from campaign (set by the loadout screen).
	if campaign != null:
		var custom_loadout = campaign._pending_loadout
		if custom_loadout != null and custom_loadout is Dictionary and not custom_loadout.is_empty():
			player.apply_loadout(custom_loadout)
		campaign._pending_loadout = null  # consume it

	var ground: float = terrain.height_at(start.pos.x, start.pos.z) if terrain else 0.0
	_player_start = {"pos": start.pos, "heading": -deg_to_rad(start.heading),
		"air": start.pos.y - ground > 30.0}
	_part_nodes[mission.parts.find(start)] = player
	_player_key = start.id
	# The player's route block gives the waypoints and their texts; fall back to areas.
	# Populate the waypoint list BEFORE running the route block: the block's A5
	# instructions resolve their route_index against this list, and running it
	# first left every early A5 with route_index = -1 (see _update_nav gate).
	for wp in mission.flight_nav_plan():
		var radius: float = float(wp.get("radius", 0.0))
		var wp_name: String = wp.get("label", "") if wp.get("label", "") != "" else "WP %d" % (waypoints.size() + 1)
		waypoints.append({"name": wp_name, "pos": wp.pos, "radius": radius})
	if waypoints.is_empty():
		for a in mission.areas:
			if a.name.length() > 1:
				waypoints.append({"name": a.name, "pos": a.pos, "radius": a.radius})
	for i in mission.dormant_part_indices():
		_dormant[i] = true
	# The player's own PROG route block (PART slot 3) is executable, not just
	# data: A1 takes off, A5 flies the scripted legs and A2 lands at the SPOT.
	if start.slots[3] >= 0:
		_run_block(start.slots[3], _player_key, true)
	# Aircraft listed in a scene with an area enter the world when the player
	# enters that area, as in the original (MISN-1A's MiGs belong to the
	# "Restricted Airspace" scene and were flying from the first frame).
	# Ground objects stay: they are static and targets must be visible.
	for k in mission.scenes.size():
		var sc: Dictionary = mission.scenes[k]
		if sc.area < 0 or sc.area >= mission.areas.size():
			continue
		for pi in sc.parts:
			if pi < mission.parts.size() and not _part_nodes.has(pi) and not _dormant.has(pi) \
					and mission.parts[pi].id != start.id and _is_aircraft("OBJECTS/%s.IFF" % mission.parts[pi].model):
				_scene_wait[pi] = k
	for i in mission.parts.size():
		if not _part_nodes.has(i) and not _dormant.has(i) and not _scene_wait.has(i):
			_spawn_part(i)
	_link_formations()
	_scene_entered.resize(mission.scenes.size())
	_scene_entered.fill(false)
	# Blocks nobody references are mission-wide logic, run every tick.
	var used := {}
	for p in mission.parts:
		for b in p.slots:
			used[b] = true
	for sc in mission.scenes:
		# on_leave (@5) is run once on the leave transition in _update_scenes,
		# not as a global block. A plain used-set exclusion regressed runs
		# (tmp/onleave_fix/summary.csv) but those single runs are themselves
		# unstable (MISN-7D also failed without any change), so the transition
		# experiment with repeats decides it (tmp/leave_probe/).
		for key in ["on_enter", "on_update", "on_leave"]:
			for b in sc.get(key, []):
				used[b] = true
	# on_leave (@5) is run once on the leave transition in _update_scenes and
	# is therefore excluded from the globals above. Its exact teardown
	# semantics are still being verified (tmp/leave_probe/, leave-once repeat).
	for b in mission.blocks.size():
		if not used.has(b):
			_global_blocks.append(b)


## Creates the node for one mission PART: airborne aircraft (and wingmen of
## the player) fly; everything else is a ground object.
func _spawn_part(i: int, spawn_pos_override: Variant = null):
	var part: Dictionary = mission.parts[i]
	var start = mission.player_part()
	var model_name: String = "OBJECTS/%s.IFF" % part.model
	if not SCData.has(model_name):
		return null
	var part_pos: Vector3 = spawn_pos_override if spawn_pos_override is Vector3 else part.pos
	var g: float = terrain.height_at(part_pos.x, part_pos.z) if terrain else 0.0
	var is_jet := _is_aircraft(model_name)
	# Aircraft with a speed (or brought in by the script) fly; parked ones have none.
	var airborne: bool = is_jet and (part_pos.y - g > 60.0 or part.speed > 0 or _activating)
	var wingman: bool = is_jet and part.leader == start.id and _camp_of(part) == _camp_of(start)
	# Map side to team: 1 = player/ally, 2 = enemy. Escort targets (the
	# transport an `a8` block sends its escorters after) are allies even
	# when their own side byte matches the enemy's.
	var team: int = 1 if (_camp_of(part) == _camp_of(start) or _escort_ids.has(part.id)) else 2
	var node
	if airborne or wingman:
		var a = _spawn(model_name, _pal, _smooth)
		var spawn_speed: float = maxf(part.speed * 0.5144, 180.0)
		if _is_transport_model(part.model):
			# The PART speed is the original cruise (C-130: 170 kt = 87 m/s; the
			# shared F-16 model has ~2x the lift needed at that speed). The floor
			# keeps it above the shared F-16 flight model's stall speed.
			a.cruise_speed = maxf(part.speed * 0.5144, 80.0)
			spawn_speed = a.cruise_speed
		if airborne:
			var pos: Vector3 = part_pos
			pos.y = maxf(pos.y, g + 300.0)
			a.respawn(pos, -deg_to_rad(part.heading), spawn_speed)
			# Enemies begin at their briefing position: they do not cruise
			# the whole map from the first frame (the original brought the
			# raiders in with the scenario scene). Wingmen/friendlies fly on.
			if team != 1 and not wingman and not _activating:
				a.standby = true
				a.hud_contact.connect(func(_pname: String): _contact_call(a))
		else:
			a.respawn(Vector3(part.pos.x, g + 2.2, part.pos.z), -deg_to_rad(part.heading), 0.0)
			a.on_ground = true
		a.team = team
		a.home = part_pos
		a.scene_ref = self
		a.patrol_radius = 6000.0
		a.formation_offset = part.offset if part.offset.length() > 1.0 else Vector3(90, 0, 300)
		a.attack_ids = mission.block_args(part.slots[1], 0xa7)
		for sp in mission.block_args(part.slots[1], 0xa5) + mission.block_args(part.slots[3], 0xa5):
			if sp < mission.spots.size():
				a.route.append(mission.spots[sp])
		if team != 1:  # enemy
			if no_enemies:
				a.hostile = false
				a.attack_ids = []
				a.missile_cooldown = 1e9
			a.destroyed.connect(_on_enemy_destroyed)
			a.crashed.connect(_on_enemy_destroyed)
			enemies.append(a)
			targets.append(a)
			a.missile_cooldown = randf_range(8.0, 15.0)
		else:
			allies.append(a)
		node = a
	else:
		# Allegiance comes from PART+0x2D (camp): 1 = own side, 0xFF = enemy,
		# 0 = neutral/other. REVERSED from STRIKE.EXE (0xB3043 copies it to the
		# runtime element, 0x55E11 to the plane); the old port read byte +0x1C,
		# which is NOT a friend/foe flag. See MISSION_PLAYABLE §28.
		var ground_team: int = 1 if _camp_of(part) == _camp_of(start) else 2
		node = _add_ground_object(part.model, part.destroyed, Vector3(part.pos.x, g, part.pos.z),
			-deg_to_rad(part.heading), _pal, _smooth)
		if node == null:
			return null
		node.team = ground_team
		node.hostile = _camp_of(part) == 255
		if _camp_of(part) == 255 and not part.model.begins_with("RWY"):
			node.is_target = true
			targets.append(node)
	_part_nodes[i] = node
	node.set_meta("part_model", part.model)   # original PART data of this aircraft/object
	node.set_meta("part_side", part.side)
	node.set_meta("part_camp", part.camp)     # the original's friend/foe byte (+0x2D)
	node.set_meta("part_id", part.id)
	var pilot_index: int = _campaign_pilot_index_for_part(i)
	if pilot_index > 0:
		node.set_meta("campaign_pilot_index", pilot_index)
	# Radio voice: the CAST entry of this part (INTEL/<actor>.IFF + SPEECH.PAK).
	node.set_meta("actor", mission.cast[part.id] if part.id >= 0 and part.id < mission.cast.size() else "")
	if node.has_signal("damaged"):
		node.damaged.connect(_on_aircraft_damaged)
		if team == 1 and node != player:
			node.destroyed.connect(_on_ally_down)
			node.crashed.connect(_on_ally_down)
	if node.get("velocity") != null:
		node.scripted = part.slots[1] >= 0
	node.destroyed.connect(_on_part_slot_destroyed.bind(part))
	if node.has_signal("crashed"):
		node.crashed.connect(_on_part_slot_destroyed.bind(part))
	_run_block(part.slots[0], part.id)
	# Spawn table for the DOS oracle comparison (KPI 5): time, side, model and
	# position of every PART that enters the world.
	if debug_log:
		print("SPWN t=%.1f team=%d side=%d area=%d model=%s pos=(%.0f,%.0f,%.0f)" % [
			_sim_time, team, part.side, part.area, part.model,
			node.global_position.x, node.global_position.y, node.global_position.z])
	return node


## PART camp byte (1 = own side, 0xFF = enemy, 0 = other). Test fixtures
## without the field fall back to 1 (own side).
func _camp_of(p: Dictionary) -> int:
	return int(p.get("camp", 1))


## Mission PART ids are local to one flight; map the friendly fighter lineup in
## PART-id order onto the campaign's active pilot slots instead.
func _campaign_pilot_index_for_part(part_index: int) -> int:
	if campaign == null or mission == null or part_index < 0 or part_index >= mission.parts.size():
		return -1
	var start = mission.player_part()
	if start == null:
		return -1
	var fighter_ids: Array[int] = []
	for candidate in mission.parts:
		if candidate.id == start.id or not (_camp_of(candidate) == _camp_of(start) or _escort_ids.has(candidate.id)):
			continue
		var model: String = String(candidate.model)
		if _is_aircraft("OBJECTS/%s.IFF" % model) and not _is_transport_model(model):
			fighter_ids.append(int(candidate.id))
	fighter_ids.sort()
	var lineup_index: int = fighter_ids.find(int(mission.parts[part_index].id))
	if lineup_index < 0:
		return -1
	var active_pilots: Array[int] = []
	var roster: Array = campaign.pilots
	for i in range(1, mini(roster.size(), 8)):
		var pilot: Array = roster[i]
		if pilot.size() > 2 and int(pilot[2]) == 1:
			active_pilots.append(i)
	return active_pilots[lineup_index] if lineup_index < active_pilots.size() else -1


## PART leader ids -> formation leaders (also used by aa "follow" in AI blocks).
func _link_formations() -> void:
	for i in _part_nodes:
		var n = _part_nodes[i]
		if n == player or not n.get("formation_offset") != null:
			continue
		var part: Dictionary = mission.parts[i]
		var lead_id: int = part.leader
		if lead_id < 0:
			var follow: Array = mission.block_args(part.slots[1], 0xaa)
			lead_id = follow[0] if not follow.is_empty() else -1
		var li: int = mission.part_index(lead_id) if lead_id >= 0 else -1
		if li >= 0 and _part_nodes.has(li) and _part_nodes[li] != n and _part_nodes[li].get("velocity") != null:
			n.formation_leader = _part_nodes[li]


## Executes the side effects of a script block that are understood: activate
## parts (90), set flags (55) and radio texts (ab). Conditions are not decoded,
## so their side effects run unconditionally when the block is triggered.
## HUD message that also works before the HUD exists (start blocks run early).
func _say(text: String, seconds := 3.0) -> void:
	if hud != null:
		hud.message(text, seconds)
	else:
		_pending_messages.append([text, seconds])
	Sfx.radio_blip()   # every cockpit message rides a radio squak


# --- Radio: the original INTEL profiles with their SPEECH.PAK voices ---------
#
# Every CAST actor has a radio profile (INTEL/<actor>.IFF MSGS) whose message
# ids mean the same in every profile; SCData.radio_voice() plays the recording.
#   0 no  1 yes  2..5 status great..critical  6 requesting help  7 I'm hit
#   8 returning to base  9 ejecting / going down  10 hit bad  11 target ahead
#   12 bandits inbound  13 target destroyed  14 friendly fire  15 nice kill
#   16 watch your six  17 missile on you  18 I'll take this one  19 ground fire
#   20..27 mission lines (enemies: death cries)  28 how's it going
#   29 runway clear for takeoff  30 runway clear for landing
const R_STATUS := [2, 3, 4, 5]
const R_DEATH := [9, 23, 24, 25, 26, 27]

var _radio_player: AudioStreamPlayer
var _radio_queue: Array = []        # [{ actor, id, text, speaker }]
var _radio_free_s := 0.0            # _sim_time when the channel is free again
var _radio_cool := {}               # "actor:id" -> _sim_time (s) when allowed again
var _radio_quiet_s := 0.0           # last radio line, sim time (for quiet-time chatter)
var _radio_flags := {}              # one-shot calls already made (takeoff, landing)


## Queues radio message `id` of `actor`. Script lines (priority) go first;
## repeated situational calls are rate-limited per actor and line.
## Scheduling uses _sim_time, not the wall clock: with a fixed --seed the
## whole radio timeline must repeat exactly (oracle determinism, SC-P2-001).
func radio_call(actor: String, id: int, cooldown := 25.0, priority := false) -> bool:
	if actor == "" or actor == "NULL":
		return false
	var r: Dictionary = SCData.radio(actor)
	var text: String = String(r.msgs.get(id, "")).strip_edges()
	if text == "" or text == ".":
		return false
	var now := _sim_time
	var key := "%s:%d" % [actor, id]
	if _radio_cool.get(key, 0.0) > now:
		return false
	_radio_cool[key] = now + cooldown
	var item := {"actor": actor, "id": id, "text": text, "speaker": r.speaker, "prio": priority}
	if priority:
		# After earlier script lines (keeps their order), before chatter.
		var at := 0
		while at < _radio_queue.size() and _radio_queue[at].prio:
			at += 1
		_radio_queue.insert(at, item)
	else:
		if _radio_queue.size() >= 3:
			return false            # stale chatter is dropped, not delayed
		_radio_queue.append(item)
	return true


func _actor(n) -> String:
	if n == null or not is_instance_valid(n):
		return ""
	return String(n.get_meta("actor", "")) if n.has_meta("actor") else ""


## Pump: one line at a time, voice when the original has one. Paced on
## _sim_time so the line order and timing repeat with a fixed seed.
func _radio_pump() -> void:
	if _radio_queue.is_empty() or _sim_time < _radio_free_s:
		return
	var it: Dictionary = _radio_queue.pop_front()
	var dur: float = clampf(it.text.length() * 0.06, 2.0, 5.0)
	var voice: AudioStreamWAV = SCData.radio_voice(it.actor, it.id)
	Sfx.radio_blip()
	if voice != null and _radio_player != null:
		_radio_player.stream = voice
		_radio_player.play()
		dur = voice.get_length() + 0.5
	radio_log.append("%s: %s" % [it.speaker, it.text])
	if cockpit_windows != null:
		var low := String(it.text).to_lower()
		if low.contains("mission accomplished") or low.contains("we're safe") or low.contains("runway is clear"):
			cockpit_windows.show_event("%s: %s" % [it.speaker, it.text], 5.0)
	if DisplayServer.get_name() == "headless":
		print("RADIO [%s #%d%s] %s: %s" % [it.actor, it.id, " voice %.1fs" % voice.get_length() if voice != null else "", it.speaker, it.text])
	if hud != null:
		hud.message("%s: %s" % [it.speaker, it.text], maxf(dur + 1.0, 3.5))
	_radio_free_s = _sim_time + dur
	_radio_quiet_s = _sim_time


## Wingman = first live allied aircraft with a radio profile.
func _wingman_actor() -> String:
	for a in allies:
		if is_instance_valid(a) and a.alive and _actor(a) != "":
			return _actor(a)
	return ""


## The base / tower: the player-side part whose profile has the runway calls.
func _base_actor() -> String:
	if mission == null:
		return ""
	var start = mission.player_part()
	for p in mission.parts:
		if _camp_of(p) == _camp_of(start) and p.id != start.id and p.id < mission.cast.size():
			var r: Dictionary = SCData.radio(mission.cast[p.id])
			if r.msgs.has(29) and r.msgs.has(30):
				return mission.cast[p.id]
	return ""


## Enemy contact: the wingman calls the bandits (the player has no recordings).
func _contact_call(_n) -> void:
	var wing := _wingman_actor()
	if wing != "":
		radio_call(wing, 12, 40.0)
	else:
		radio_call(_actor(player), 12, 40.0)


func _on_aircraft_damaged(a, amount: float, cause) -> void:
	if amount <= 0.0 or not a.alive:
		return
	var who := _actor(a)
	if a == player:
		# Detail for triage: the cause node used to print as a generic Node3D,
		# which made the killer unidentifiable (13B: dies at ~24 s, 0/4).
		var cmodel = null
		var cteam = null
		var cpart := -1
		if cause != null:
			cmodel = cause.get("model_name")
			if cmodel == null:
				cmodel = cause.get("display_name")
			if cmodel == null:
				cmodel = cause.get_meta("part_model", "?")
			cteam = cause.get("team")
			cpart = cause.get_meta("part_id", -1)
		print("DMG player amount=%.1f cause=%s model=%s part=%s team=%s hp=%.1f sim=%.1f" % [
			amount, str(cause), str(cmodel), str(cpart), str(cteam), a.health, _sim_time])
		radio_call(_wingman_actor(), 16, 30.0)               # watch your six
	elif allies.has(a):
		if cause == player:
			radio_call(who, 14, 30.0)                         # friendly fire
		elif a.health < a.max_health * 0.35:
			radio_call(who, 6, 45.0)                          # requesting assistance
		else:
			radio_call(who, 7, 30.0)                          # I'm hit


func _on_ally_down(a) -> void:
	radio_call(_actor(a), 9, 600.0, true)                     # ejecting / going down


## Quiet-time traffic (replaces the invented chatter lines): the base asks
## how it's going, the wingman answers with its real condition; near home
## after the route the tower clears the landing.
func _radio_chatter() -> void:
	if player == null or not player.alive or mission == null:
		return
	var base := _base_actor()
	if not _radio_flags.has("landing") and nav_index >= waypoints.size() and home_runway != null \
			and player.global_position.distance_to(_home_runway_center()) < 12000.0:
		_radio_flags["landing"] = true
		radio_call(base, 30, 600.0, true)
		return
	if _sim_time - _radio_quiet_s < 60.0:
		return
	var wing := _wingman_actor()
	if wing == "":
		return
	var w = null
	for a in allies:
		if _actor(a) == wing:
			w = a
	var k: int = clampi(int((1.0 - w.health / maxf(w.max_health, 1.0)) * 4.0), 0, 3)
	if radio_call(base, 28, 180.0):
		radio_call(wing, R_STATUS[k], 180.0)
	else:
		radio_call(wing, 28 if SCData.radio(wing).msgs.has(28) else R_STATUS[k], 180.0)


func _run_block(b: int, key := -1, stop_on_busy := false) -> void:
	if mission != null and b >= 0:
		MissionVM.run(mission.block(b), key, self, stop_on_busy, b)


## Destroys/crashes of a PART run its destroyed slot (2). The debug line prints
## which part and block fired so a script failure can be traced to its source.
func _on_part_slot_destroyed(_n, part: Dictionary) -> void:
	if debug_log and part.slots[2] >= 0:
		print("SLOT destroyed part_id=%d model=%s block=%d t=%.1f" % [
			part.id, part.model, part.slots[2], _sim_time])
	_run_block(part.slots[2], part.id)


func _activate(id: int) -> void:
	var i: int = mission.part_index(id)
	if i >= 0 and _scene_wait.has(i):    # a script may bring a scene ship in early
		_scene_wait.erase(i)
		_dormant[i] = true
	if i < 0 or not _dormant.has(i):
		return
	_dormant.erase(i)
	_activating = true
	var n = _spawn_part(i, _activation_spawn_position(i))
	_activating = false
	if debug_log:
		if id == 0:
			print("MISN-1C_DEBUG: C-130 (id=0) ACTIVATE: i=%d n=%s dormant_erased=true" % [i, n])
		var pp: Dictionary = mission.parts[i]
		# Where the node actually entered the world (the PART position can be a
		# placeholder below the terrain, see _activation_spawn_position).
		var at: Vector3 = n.global_position if n != null else pp.pos
		var g: float = terrain.height_at(at.x, at.z) if terrain else 0.0
		print("ACTIVATE id=%d %s pos=%s agl=%.0f part_pos=%s node=%s" % [id, pp.model, at.round(), at.y - g, pp.pos.round(), n])
	if n != null:
		_link_formations()
		if n.get("velocity") != null and enemies.has(n):
			_contact_call(n)
		# An escorted aircraft joins the flight (MISN-1A: the C-130 at the
		# Rendezvous): play the join-up with the fighters sliding into formation.
		if _escort_ids.has(id) and n.get("velocity") != null and player.alive and not player.on_ground \
				and n.global_position.distance_to(player.global_position) < 20000.0:
			_start_joinup(n)


func _activation_spawn_position(i: int) -> Variant:
	var part: Dictionary = mission.parts[i]
	if not _is_aircraft("OBJECTS/%s.IFF" % part.model) or part.relative_alt:
		return null
	var part_ground: float = terrain.height_at(part.pos.x, part.pos.z) if terrain else 0.0
	if part.pos.y >= part_ground - 100.0:
		return null

	for sc in mission.scenes:
		if sc.area < 0 or sc.area >= mission.areas.size():
			continue
		var activates_part := false
		for key in ["on_enter", "on_update", "on_leave"]:
			for block_id in sc.get(key, []):
				if part.id in mission.block_args(block_id, 0x90):
					activates_part = true
					break
		if not activates_part:
			continue
		var pos: Vector3 = mission.areas[sc.area].pos
		var ground: float = terrain.height_at(pos.x, pos.z) if terrain else 0.0
		pos.y = maxf(pos.y, ground + 300.0)
		return pos
	return null


## One script tick: mission-wide blocks, the blocks of entered scenes and the
## AI block of every live part.
func _script_tick() -> void:
	for b in _global_blocks:
		_run_block(b, -100 - b)
	for k in mission.scenes.size():
		if _scene_entered[k]:
			var sc: Dictionary = mission.scenes[k]
			# @3 (activated) and @7 (mission update) both resolve every tick;
			# @5 (on leaving) is reserved for scene teardown.
			for b in sc.get("on_enter", []):
				_run_block(b, -1000 - k)
			for b in sc.get("on_update", []):
				_run_block(b, -2000 - k)
	for i in _part_nodes.keys():
		var n = _part_nodes[i]
		var part: Dictionary = mission.parts[i]
		if n == player:
			# The player's route block (slot 3) is the state machine that runs
			# A1/A5/AB/A2; slots 0/1 are activation and AI, absent for PLAYER.
			if part.slots[3] >= 0:
				_run_block(part.slots[3], _player_key, true)
			if part.slots[1] >= 0:
				_run_block(part.slots[1], _player_key)
		elif is_instance_valid(n) and n.alive and part.slots[1] >= 0:
			if part.id == 0 and debug_log:
				print("MISN-1C_DEBUG: C-130 (id=0) AI tick: slot=%d block=%d" % [part.slots[1], part.slots[1]])
			_run_block(part.slots[1], part.id)
	# The success flag can be the last event of a mission (e.g. an escorted
	# transport landing in MISN-1C sets it after the final kill/waypoint).
	# _check_mission is otherwise only called from kill/waypoint events, so
	# poll it at every script tick too; it early-returns once complete, and
	# the nav guard inside keeps it from finishing the route early.
	if not mission_over:
		_check_mission()


func _node_for(id: int):
	var i: int = mission.part_index(id)
	if i >= 0 and _part_nodes.has(i) and is_instance_valid(_part_nodes[i]):
		return _part_nodes[i]
	return null


# --- host interface for MissionVM ------------------------------------------
# The original interpreter (STRIKE.EXE, see docs/PROG_VM.md) keeps one
# mission-wide variable array: "flags" are variables holding 0 / 1.

var _vm_states := {}      # owner/program -> accumulator, action status, and continuation
var _vm_regs := {}        # mission registers 0..7 (14 n), read by the engine
var _vm_globals := {}     # op -> last argument (0f, d0, c0, 94, 99 ... not decoded)
var _vm_list_flags := {}  # 80 / 81 / 82 n state bytes
var _vm_waits := {}       # owner key -> a0 timer start (sim seconds)

func vm_state(key: int) -> Dictionary:
	return vm_state_for_program(key, -1)


func vm_state_for_program(key: int, program_id: int) -> Dictionary:
	var state_key := "%d:%d" % [key, program_id]
	if not _vm_states.has(state_key):
		_vm_states[state_key] = {"acc": 0, "e": 0, "cond": 0}
	return _vm_states[state_key]


func vm_block(n: int) -> Array:
	return mission.block(n) if mission != null and n >= 0 and n < mission.blocks.size() else []


func vm_var(n: int) -> int:
	return vm_vars.get(n, 0)


func vm_set_var(n: int, v: int) -> void:
	if debug_log and vm_vars.get(n) != v:
		print("VMSET var%d=%d sim=%.1f vars=%s" % [n, v, _sim_time, vm_vars])
	vm_vars[n] = v


func vm_set_register(n: int, v: int) -> void:
	_vm_regs[n] = v
	if debug_log and n == 0:
		print("VMSET reg0=%d sim=%.1f vars=%s" % [v, _sim_time, vm_vars])
	if n == 0:
		if v == 1:
			_script_success = true
			_check_mission()
		elif v == 2:
			vm_end(false)


func vm_global(op: int, arg: int) -> void:
	_vm_globals[op] = arg
	if op == 0xc0:
		# sub_53504 indexes a 9-byte cue table on the scenario object and
		# asks the engine to play that module. Route it to GAMEFLOW.ADL so
		# the original cue numbers stay audible in the remake.
		Music.play("SOUND/GAMEFLOW.ADL", -1, arg, true)
	if op == 0xbe:
		# BE is the action dispatcher's pre-pass on a part: only a live part
		# gets its current action re-armed.
		var n = _node_for(arg)
		if n != null and n.alive:
			var act: Dictionary = _actions.get(arg, {})
			if not act.is_empty():
				vm_action(arg, int(act.get("op", 0)), int(act.get("arg", 0)), int(act.get("extra", -1)))
	if op == 0x0f:
		# libRealSpace: SET_EXIT_CODE. 1 = mission accomplished, other = failed.
		# The original scripts in MISN-14B / MISN-15A end this way; relying on
		# an English "mission accomplished" radio substring is not 1:1.
		_exit_code = arg
		if arg == 1:
			vm_end(true)
		else:
			vm_end(false)
	# b6/b7, b8/b9: set / clear object bits 0x10 / 0x20 of part `arg`.
	if op in [0xb6, 0xb7, 0xb8, 0xb9]:
		# Decompiled STRIKE.EXE: B6/B7 set/clear bit 0x10 (nav-map visibility),
		# B8/B9 set/clear bit 0x20 (player-team membership).
		var n = _node_for(arg)
		if n != null:
			var bit: int = 0x10 if op in [0xb6, 0xb7] else 0x20
			var bits: int = n.get_meta("sc_bits", 0)
			n.set_meta("sc_bits", (bits | bit) if op in [0xb6, 0xb8] else (bits & ~bit))
			if op in [0xb6, 0xb7]:
				n.set_meta("nav_visible", op == 0xb6)
			elif op in [0xb8, 0xb9] and "team" in n:
				n.team = 1 if op == 0xb8 else 2


func vm_list_flag(n: int, on: bool) -> void:
	_vm_list_flags[n] = on


func vm_list_flag_get(n: int) -> bool:
	return _vm_list_flags.get(n, false)


func vm_alive(id: int) -> bool:
	# A scene ship not created yet is alive (it is waiting in its area): the
	# C-130's "all MiGs gone" check passed at once when they counted as dead.
	var i: int = mission.part_index(id)
	if i >= 0 and _scene_wait.has(i):
		return true
	var n = _node_for(id)
	return n != null and n.alive


## 92 alive / 93 destroyed / 98 present in the world (the original tests
## object bit 0 / bit 1 of its state byte and its world-entity pointer).
func vm_part_state(op: int, id: int) -> bool:
	var i: int = mission.part_index(id)
	if i < 0:
		return false
	var n = _node_for(id)
	match op:
		0x92:
			return vm_alive(id)
		0x93:
			return n != null and not n.alive and not n.get_meta("removed", false)
		0x98:
			return n != null and n.alive and not _scene_wait.has(i) and not _dormant.has(i)
	return false


## Script owner usable for actions / distances: alive and in the world.
func vm_owner_ready(key: int) -> bool:
	if key < 0:
		return false
	var n = _node_for(key)
	return n != null and n.alive


## 95 id: 3D distance owner -> part, 96 id: altitude of part, 97 n: 3D
## distance owner -> SPOT n. Original units: 1000 ft (positions are 24.8
## fixed-point feet; the engine divides the length by 1000 and shifts by 8),
## capped at 255. No owner (or no target) gives 0, like the original.
func vm_measure(key: int, op: int, arg: int) -> int:
	if op == 0x96:
		var t = _node_for(arg)
		if t == null:
			return 0
		return mini(int((t.global_position.y / FEET_M - 2250.0) / 100.0), 255)
	var owner = _node_for(key) if key >= 0 else null
	if owner == null:
		return 0
	var target: Vector3
	if op == 0x97:
		if arg < 0 or arg >= mission.spots.size():
			return 0
		target = mission.spots[arg]
	else:
		var i: int = mission.part_index(arg)
		if i < 0:
			return 0
		# A scene ship still waiting in its area is far away (not "here").
		if _scene_wait.has(i):
			return 255
		var t2 = _node_for(arg)
		if t2 == null:
			return 0
		target = t2.global_position
	return mini(int(owner.global_position.distance_to(target) / FEET_M / 1000.0), 255)


## a0 k: wait k seconds on the owner's timer (the original restarts the
## timer on the next a0 once it has run out).
func vm_wait(key: int, secs: int) -> bool:
	if not _vm_waits.has(key):
		_vm_waits[key] = _sim_time
		return secs <= 0
	if _sim_time - _vm_waits[key] >= secs:
		_vm_waits.erase(key)
		return true
	return false


func vm_activate(id: int) -> void:
	_activate(id)


## Removes a part without an explosion (e.g. a transport that has landed).
func vm_remove(id: int) -> void:
	var n = _node_for(id)
	if n == null or not n.alive or n == player:
		return
	n.alive = false
	n.visible = false
	n.set_physics_process(false)
	n.set_meta("removed", true)   # left the mission (landed), not lost: the debrief counts it home


## Finds the script flag that gates the original success radio call. The
## phrase is read once from the original INTEL data only to identify WHICH
## flag is the success flag; runtime success comes from the flag's value.
func _find_success_flag(phrase: String) -> int:
	if mission == null:
		return -1
	for b in mission.blocks:
		var flag := -1
		for ins in b:
			if ins.size() < 2:
				continue
			if int(ins[0]) == 0x45:
				flag = int(ins[1])
			elif int(ins[0]) == 0xab and flag >= 0:
				for c in mission.cast:
					var r = SCData.radio(c)
					if r.msgs.has(int(ins[1])) and phrase in String(r.msgs[int(ins[1])]).to_lower():
						return flag
	return -1


func vm_message(key: int, n: int) -> void:
	if key >= 0 and key < mission.cast.size():
		var r: Dictionary = SCData.radio(mission.cast[key])
		if r.msgs.has(n):
			var text: String = r.msgs[n]
			# Script radio goes first in the queue, with the original voice.
			radio_call(mission.cast[key], n, 30.0, true)
			# The original sets a flag before the success call (MISN-1A: 12).
			# Use that value, never the English text, when the flag is known.
			if _success_flag >= 0 and vm_var(_success_flag) == 1:
				_script_success = true
				_check_mission()
			elif _success_flag < 0 and text.to_lower().begins_with("mission accomplished"):
				_script_success = true
				_check_mission()
			elif text.to_lower().begins_with("mission failed"):
				vm_end(false)
			return
	if n < mission.messages.size():
		_say("RADIO: %s" % mission.messages[n], 5.0)


## PROG 94/99: destroy a part from script (MISN-1C removes escorts this way).
func vm_destroy(id: int) -> void:
	var n = _node_for(id)
	if n == null or not n.alive:
		return
	if n.has_method("damage"):
		if n.get("god_mode") != null:
			n.god_mode = false
		n.damage(1.0e9, self)


func vm_end(success: bool) -> void:
	if mission_complete:
		return
	if success:
		mission_complete = true
		_say("MISSION COMPLETE", 10.0)
	else:
		_say("MISSION FAILED", 6.0)
		get_tree().create_timer(4.0).timeout.connect(func(): _end_mission("script_failed"))


## Flies the player's active PROG action under --autopilot. Returns true when
## the script owns the controls this frame.
func _script_autopilot() -> bool:
	if not autopilot or _player_key < 0 or player == null or not player.alive:
		return false
	var act: Dictionary = _actions.get(_player_key, {})
	if act.is_empty():
		return false
	match int(act.get("op", -1)):
		0xa1:
			if player.on_ground:
				player.throttle = 1.0
				player.afterburner = true
				player.brakes = false
				player.controls = Vector3(0.5, 0.0, 0.0)
			return true
		0xa2:
			# P0.1 follow-up (@runtime): delay the A2 land lock until objectives
			# are done. In direct flights the script issues A2 while ground
			# targets are still alive; locking here skips _autopilot() forever
			# because _process returns early at line 2147 when this returns
			# true. Return false instead so _autopilot() can finish the work.
			if targets_left() > 0 and not _script_success:
				return false
			if not player.on_ground:
				autopilot = false
				autopilot_waypoint = false
				autopilot_land = true
			return true
		0xa3, 0xa4, 0xa5, 0xac:
			# A5 legs are flown by the flight autopilot over the same SPOTs.
			return false
	return false


## B3-B5 prepare hook (kept for compatibility): the STRIKE.EXE action
## handlers resolve their target directly - b3/b5 by part id through the
## mission entity table (sub_56d61), b4 by SPOT index (sub_56fe0) - and
## vm_action below acts on that resolution.
func vm_prepare_action(key: int, op: int, arg: int, extra: int) -> void:
	_vm_prepared[key] = {"op": op, "arg": arg, "extra": extra}
	var target_id: int = extra if extra >= 0 else arg
	var n = _node_for(target_id)
	if n != null and n.has_method("center"):
		var act: Dictionary = _actions.get(key, {})
		if not act.is_empty():
			act["prepared_target"] = target_id
			_actions[key] = act


func _player_route_index_for_spot(spot_id: int, start_index: int) -> int:
	if mission == null or spot_id < 0 or spot_id >= mission.spots.size():
		return -1
	var target: Vector3 = mission.spots[spot_id]
	for i in range(maxi(start_index, 0), waypoints.size()):
		var waypoint: Dictionary = waypoints[i]
		var pos: Vector3 = waypoint.get("pos", Vector3.INF)
		if pos.distance_squared_to(target) < 1.0:
			return i
	return -1


## Starts an action for the owner unless it is already the current one.
## `extra` is the "09 x" argument that follows the instruction.
## Decoded actions (STRIKE.EXE dispatcher 0x56499, table 0x56a0e):
## a1 take off, a2 land at SPOT, a3/a4/a5/a9/ac/bf/b4 fly to SPOT,
## a7/b3/b5 attack the part with id=arg, a8 escort, aa follow (arg 0xff =
## keep current leader), b1 formation link by part INDEX, b2 clear link.
## Remaining OPEN: how a9/bf differ from a5, and op-level distinctions
## inside the entity method (see docs/PROG_VM.md).
func vm_action(key: int, op: int, arg: int, extra := -1) -> void:
	if key == _player_key and _script_autopilot_enabled:
		if op == 0xa2:
			# P0.1 follow-up: delay A2 land lock until objectives done.
			# Setting autopilot_land=true here would skip _autopilot()
			# entirely (autopilot=false). Only lock if targets done
			# or script succeeded; _script_autopilot() re-checks each tick.
			if targets_left() == 0 or _script_success:
				autopilot = false
				autopilot_waypoint = false
				autopilot_land = true
			# else: keep autopilot=true so _autopilot() can finish targets;
			# _script_autopilot() will lock later when targets_left()==0.
		elif op in [0xa1, 0xa3, 0xa4, 0xa5, 0xa9, 0xac, 0xbf, 0xb4]:
			autopilot = true
			autopilot_waypoint = false
			autopilot_land = false
	var cur = _actions.get(key)
	if cur != null and cur.op == op and cur.arg == arg:
		return
	if key == 0 and debug_log:
		if op == 0xa2:
			print("MISN-1C_DEBUG: C-130 (id=0) received A2 land command at SPOT %d" % arg)
		print("MISN-1C_DEBUG: C-130 (id=0) vm_action op=%02x arg=%d" % [op, arg])
	if key == _player_key and op == 0xa2:
		_ap_departure_checked = false
		_ap_departure_active = false
	var route_index: int = _player_route_index_for_spot(arg, nav_index) if key == _player_key and op == 0xa5 else -1
	_actions[key] = {"op": op, "arg": arg, "extra": extra, "t0": _sim_time, "route_index": route_index}
	if debug_log:
		print("VMACT key=%d op=%02x arg=%d extra=%d" % [key, op, arg, extra])
	var a = _node_for(key) if key >= 0 else null
	if a == null or a.get("velocity") == null:
		return
	if not op in [0xa1, 0xa2, 0xa3, 0xa4, 0xa5, 0xa9, 0xac, 0xbf,
			0xa7, 0xa8, 0xaa, 0xb1, 0xb2, 0xb3, 0xb4, 0xb5]:
		return
	var prev_leader = a.formation_leader
	a.takeoff = false
	a.attack_ids = []
	a.route = []
	a.route_index = 0
	a.formation_leader = null
	a.land_at = null
	match op:
		0xa1:
			a.takeoff = a.on_ground
			var pi: int = mission.part_index(key)
			if pi >= 0 and mission.parts[pi].leader == mission.player_id:
				a.takeoff_after = player
		0xa2, 0xa3, 0xa4, 0xa5, 0xa9, 0xac, 0xbf, 0xb4:
			var spot_id: int = arg
			if spot_id < mission.spots.size():
				a.route = [mission.spots[spot_id]]
				if op == 0xa2:
					# A real approach: the original checks its script conditions
					# while the landing runs (MISN-1A's "We're safe").
					var sp: Vector3 = mission.spots[spot_id]
					if key == _player_key:
						var destination_runway = _runway_near_spot(sp)
						if destination_runway != null:
							home_runway = destination_runway
						var to_spot := Vector3(sp.x - player.global_position.x, 0.0, sp.z - player.global_position.z)
						if to_spot.length() < 1500.0:
							to_spot = Vector3(player.velocity.x, 0.0, player.velocity.z)
						if to_spot.length() < 0.1:
							to_spot = Vector3(-player.global_transform.basis.z.x, 0.0, -player.global_transform.basis.z.z)
						_a2_landing_direction = to_spot.normalized()
					a.land_at = Vector3(sp.x, terrain.height_at(sp.x, sp.z) if terrain else sp.y, sp.z)
		0xa7, 0xb3, 0xb5:
			# Attack the part with id=arg (original resolves the id through
			# the mission entity table, sub_56d61, then pursues its position;
			# an unresolvable id such as b5's 255 finishes at once).
			a.attack_ids = [arg]
		0xa8:
			var lead8 = _node_for(arg)
			if lead8 != null and lead8.get("velocity") != null and lead8 != a:
				a.formation_leader = lead8
		0xaa:
			if arg == 0xff:
				# Follow own leader (original reads the owner's leader byte).
				a.formation_leader = prev_leader
			else:
				var leada = _node_for(arg)
				if leada != null and leada.get("velocity") != null and leada != a:
					a.formation_leader = leada
		0xb1:
			# Arg indexes the mission part array (original slot table at
			# mission+0x24/0x26), it is NOT a part id.
			var leadb = null
			if arg >= 0 and arg < mission.parts.size():
				leadb = _node_for(int(mission.parts[arg].id))
			if leadb != null and leadb.get("velocity") != null and leadb != a:
				a.formation_leader = leadb
		0xb2:
			a.formation_leader = null


func vm_action_done(key: int) -> bool:
	var act = _actions.get(key)
	if act == null:
		return true
	var a = _node_for(key) if key >= 0 else null
	match act.op:
		0xa1:
			if a == null or a.get("velocity") == null:
				return true
			var g: float = terrain.height_at(a.global_position.x, a.global_position.z) if terrain else 0.0
			return not a.on_ground and a.global_position.y - g > 200.0
		0xa2, 0xa3, 0xa4, 0xa5, 0xa9, 0xac, 0xbf, 0xb4:
			var sid: int = act.arg
			if a == null or sid >= mission.spots.size():
				return true
			if act.op == 0xa5 and key == _player_key:
				var route_index: int = int(act.get("route_index", -1))
				if route_index >= 0 and nav_index < route_index:
					return false
			var sp: Vector3 = mission.spots[sid]
			var flat := Vector2(sp.x - a.global_position.x, sp.z - a.global_position.z).length()
			if act.op == 0xa2:
				# Landed: over the spot and down near the ground. The transport
				# then rolls clear of the runway before the script removes it.
				var g2: float = terrain.height_at(a.global_position.x, a.global_position.z) if terrain else 0.0
				if flat < 1500.0 and a.global_position.y - g2 < 120.0:
					if key == _player_key:
						# The player's A2 is complete on touchdown at the scripted
						# SPOT; the landing sequence (rollout, debrief) continues
						# from here. The player never uses the NPC taxi.
						vm_remove(key)
						return true
					# NPC transport: rolls clear of the runway before the script
					# removes it.
					if not act.has("taxi_to"):
						var fwd: Vector3 = -a.global_transform.basis.z
						fwd.y = 0.0
						fwd = fwd.normalized()
						var side: Vector3 = fwd.cross(Vector3.UP).normalized()
						var spot: Vector3 = a.global_position + fwd * 220.0 + side * 150.0
						spot.y = (terrain.height_at(spot.x, spot.z) if terrain else 0.0) + 2.2
						act.taxi_to = spot
						act.taxi_t0 = _sim_time
						a.taxi_to = spot
						print("TRANSPORT landed, taxiing aside to %s" % str(spot))
					var elapsed: float = _sim_time - float(act.taxi_t0)
					var parked: bool = a.global_position.distance_to(act.taxi_to) < 30.0 \
						or (elapsed > 1.0 and a.speed() < 1.0) or elapsed > 30.0
					if parked or not a.alive:
						a.taxi_to = null
						if not act.has("event_shown"):
							act.event_shown = true
							if cockpit_windows != null:
								cockpit_windows.show_event("Escort aircraft landed - mission accomplished!", 6.0)
						vm_remove(key)
						return true
					return false
				return false
			return flat < 1500.0
		0xa7, 0xb3, 0xb5:
			return not vm_alive(act.arg)
		0xaa:
			if int(act.arg) == 0xff:
				if a == null:
					return true
				var lead_now = a.get("formation_leader")
				return lead_now == null or not is_instance_valid(lead_now) or not lead_now.alive
			return not vm_alive(act.arg)
		0xb1:
			# Arg is a part-array index here (see vm_action).
			if int(act.arg) < 0 or int(act.arg) >= mission.parts.size():
				return true
			return not vm_alive(int(mission.parts[int(act.arg)].id))
		0xa8, 0xb2:
			return not vm_alive(act.arg)
	return true


## Scene "on enter" blocks run when the player first comes within the area.
func _update_scenes() -> void:
	for k in mission.scenes.size():
		var sc: Dictionary = mission.scenes[k]
		var inside: bool = sc.area < 0
		if not inside and sc.area < mission.areas.size():
			var a: Dictionary = mission.areas[sc.area]
			var reach: float = maxf(a.radius, 6000.0)
			# The player, or an escorted ally flying through on its own (MISN-1A:
			# the C-130 crosses the MiGs' restricted airspace on its way to the
			# cargo field - "protect the C-130 until you reach Cargo Destination").
			var who: Array = [player]
			for ally in allies:
				if ally.alive and _escort_ids.has(ally.get_meta("part_id", -1)):
					who.append(ally)
			for w in who:
				if Vector2(a.pos.x - w.global_position.x, a.pos.z - w.global_position.z).length() < reach:
					inside = true
					break
		if _scene_entered[k]:
			# on_leave (@5) runs once when the player leaves the area (the
			# 2026-12-15 probe showed leave events do happen: 1C 4, 7D 6).
			# The blocks are no longer collected as globals (see the used-set
			# comment in _setup_mission).
			if not inside and not _scene_left.has(k):
				_scene_left[k] = true
				print("SCENE_LEAVE k=%d area=%d sim=%.1f" % [k, sc.area, _sim_time])
				for b in sc.get("on_leave", []):
					_run_block(b, -3000 - k)
			continue
		if inside:
			_scene_entered[k] = true
			# The scene's own aircraft enter the world now.
			var spawned := 0
			for pi in _scene_wait.keys():
				if _scene_wait[pi] == k:
					_scene_wait.erase(pi)
					if _spawn_part(pi) != null:
						spawned += 1
			if spawned > 0:
				_link_formations()
			# Scene entry is a camera cutaway in the original; the radio calls
			# come from the scene's own script blocks (no debug "Scene n" text).
			if rig != null and not player.on_ground and sc.area >= 0:
				rig.start_flyby(4.0)


## Advances the player's route when a waypoint is reached. The original's
## "waypoint" was the scenario area - arrival radius is the area radius.
func _update_nav() -> void:
	# A reposition jump has already advanced the route; ignore the arrival check
	# until the flyby finishes so the same waypoint is not counted twice.
	if approach_jump:
		return
	if waypoints.is_empty() or nav_index >= waypoints.size() or player.on_ground:
		return
	var wp: Dictionary = waypoints[nav_index]
	# The original entered an AREA to complete a leg, but a 200 m/s fighter
	# cannot turn inside a 1.5 km bubble; keep the 6 km arrival threshold that
	# lets the autopilot complete the SAME SPOT sequence. Scene entry above
	# applies the same 6 km floor (maxf(area.radius, 6000)). Whether the DOS
	# original used the raw AREA radius is OPEN; measured port-side
	# difference: docs/HEADLESS_AUDIT_2026-12-11.md (79/285 waypoints).
	var reach := 6000.0
	if wp.has("radius"):
		reach = maxf(6000.0, float(wp.radius))
	var player_action: Dictionary = _actions.get(_player_key, {})
	if int(player_action.get("op", -1)) == 0xa5 \
			and int(player_action.get("route_index", -1)) == nav_index \
			and not vm_action_done(_player_key):
		reach = minf(reach, 1500.0)
	if Vector2(wp.pos.x - player.global_position.x, wp.pos.z - player.global_position.z).length() < reach:
		nav_index += 1
		# A waypoint is the centre of its scenario area. Run the scene check at
		# the instant of arrival: the 0.5 s scene timer can miss the short window
		# when a fast run crosses the area, and the escorted aircraft (C-130 in
		# MISN-1A) would never be activated.
		_update_scenes()
		if nav_index < waypoints.size():
			_say("Waypoint %s" % waypoints[nav_index].name, 4.0)
			# Waypoint-to-waypoint fast travel (the original ran these legs with
			# the autopilot at accelerated time when the airspace was clear).
			if rig != null and not player.on_ground and not approach_jump and not rig.flyby_active():
				rig.start_flyby(4.0)   # cinematic cutaway as the route turns over
		_check_mission()


## F7: reposition onto the approach to the active waypoint. The old fast
## travel dropped the plane ON the waypoint, which skipped the scenario area:
## the escorted aircraft continued on its own leg, the autopilot turned toward
## the wrong waypoint and the bandits only spawned back at the airfield. The
## replacement places the player and its friendly aircraft 10 km short, with
## the waypoint and its triggers still ahead. Pressing F7 during the short
## flyby is ignored, so one press = one approach.
func _trigger_waypoint_approach() -> void:
	if approach_jump:
		return
	if not player.alive or player.on_ground:
		_say("Waypoint approach: airborne only.", 2.0)
		return
	if waypoints.is_empty() or nav_index >= waypoints.size():
		_say("Waypoint approach: no active waypoint.", 2.0)
		return
	var nearest := _nearest_active_enemy()
	# After the fast-travel hold expires, jump anyway: a mission whose targets
	# cannot be killed must not block the campaign forever.
	var forced: bool = _hold_until > 0.0 and _hold_nav == nav_index and _sim_time >= _hold_until
	if nearest < TRAVEL_SAFE_M and not forced:
		_say("Cannot reposition - enemies within %d km." % int(nearest / 1000.0), 2.5)
		return
	var target_name: String = waypoints[nav_index].name
	_approach_done_nav = nav_index
	_spawn_at_waypoint_approach()
	approach_jump = true
	_ft_flyby_left = JUMP_ANIM_S
	if rig != null:
		rig.start_jump(JUMP_ANIM_S)
	_say("Approaching %s" % target_name, 2.5)
	print("APPROACH reposition -> %s (%d/%d)" % [target_name, nav_index, waypoints.size()])


## Places the player 10 km before the active waypoint along the incoming leg,
## pointing at it. The friendly aircraft with the player are placed in the
## same formation, and friendly aircraft still waiting on the runway or for a
## scene are spawned beside them. Nav_index is NOT advanced: the last leg is
## flown normally so the area's script activates in the original order.
func _spawn_at_waypoint_approach() -> void:
	var wp: Dictionary = waypoints[nav_index]
	var pos: Vector3
	var heading: float
	var speed: float = maxf(player.speed(), 200.0)
	var final_stop: bool = nav_index == waypoints.size() - 1
	if final_stop and home_runway != null and home_runway.mesh_instance != null and home_runway.mesh_instance.mesh != null:
		# Head Home: keep the stable 8 km final, otherwise the landing autopilot
		# circles in a permanent go-around (same pose as --approach).
		var box: AABB = home_runway.mesh_instance.mesh.get_aabb()
		var xf: Transform3D = home_runway.mesh_instance.global_transform
		var center: Vector3 = xf * box.get_center()
		var along_x := box.size.x > box.size.z
		var axis: Vector3 = (xf.basis * (Vector3.RIGHT if along_x else Vector3.BACK)).normalized()
		axis.y = 0.0
		axis = axis.normalized()
		var half := maxf(box.size.x, box.size.z) * 0.5
		var side: Vector3 = axis.cross(Vector3.UP).normalized()
		axis *= _landing_end_sign(center, axis, half)
		var threshold: Vector3 = center + axis * half
		pos = center + axis * (half + 8000.0) - side * 60.0
		pos.y = threshold.y + tan(deg_to_rad(GLIDE_SLOPE)) * 8000.0 + 120.0
		heading = atan2(axis.x, axis.z)
		speed = 150.0
	else:
		# Incoming leg: previous waypoint -> active waypoint (or the player's
		# current position for the first leg). Stop 10 km short of the target.
		var from_pos: Vector3 = waypoints[nav_index - 1].pos if nav_index > 0 else player.global_position
		var dir: Vector3 = wp.pos - from_pos
		dir.y = 0.0
		if dir.length() > 1.0:
			dir = dir.normalized()
		else:
			dir = -player.global_transform.basis.z
			dir.y = 0.0
			dir = dir.normalized()
		pos = wp.pos - dir * APPROACH_OFFSET_M
		pos.y = maxf(pos.y, _ground(pos) + 1500.0)
		heading = atan2(-dir.x, -dir.z)
	# Transform/velocity only: respawn() would also heal and re-arm the player.
	player.global_transform = Transform3D(Basis(Vector3.UP, heading), pos)
	player.velocity = -player.global_transform.basis.z * speed
	player.on_ground = false
	_place_friendlies_at_approach()


## Keeps every friendly aircraft with the player after a reposition. Aircraft
## that were still waiting for their scene (a scripted wingman on the runway,
## for example) are spawned beside the player instead of being left behind.
func _place_friendlies_at_approach() -> void:
	var t: Transform3D = player.global_transform
	var spawn_side: Vector3 = t.basis * Vector3.RIGHT
	for a in allies:
		if a == player or a == null or not is_instance_valid(a) or not a.alive:
			continue
		var offset: Vector3 = a.formation_offset if a.get("formation_offset") != null else Vector3.ZERO
		a.global_transform = Transform3D(t.basis, t.origin + t.basis * offset)
		a.velocity = player.velocity
		a.on_ground = false
		a.takeoff = false
		a.standby = false
	if mission == null:
		return
	var start = mission.player_part()
	for pi in _scene_wait.keys():
		if pi >= mission.parts.size():
			continue
		var part: Dictionary = mission.parts[pi]
		var friendly: bool = _camp_of(part) == _camp_of(start) or _escort_ids.has(part.id)
		if not friendly or not _is_aircraft("OBJECTS/%s.IFF" % part.model):
			continue
		var k: int = _scene_wait.size()
		var spot: Vector3 = t.origin + spawn_side * (120.0 + 80.0 * (k % 3)) \
			- t.basis.z * (250.0 + 120.0 * (k % 2))
		spot.y = maxf(spot.y, _ground(spot) + 1500.0)
		if _spawn_part(pi, spot) != null:
			_scene_wait.erase(pi)
	_link_formations()


## Counts down the flyby after a reposition. No flight model runs in this
## state; the camera cut is the only thing the player sees during it.
func _update_approach_jump(dt: float) -> void:
	if not approach_jump:
		return
	_ft_flyby_left -= dt
	if _ft_flyby_left <= 0.0:
		approach_jump = false
		_ft_flyby_left = 0.0


func _stop_approach_jump(msg: String) -> void:
	approach_jump = false
	_ft_flyby_left = 0.0
	_say(msg, 2.5)
	print("APPROACH stop: %s" % msg)


## Nearest live, non-standby (i.e. actively engaging) enemy distance, or a huge
## value when the airspace is clear.
func _nearest_active_enemy() -> float:
	var nearest := 1e12
	for e in enemies:
		if e != null and e.alive and not e.get("standby"):
			nearest = minf(nearest, e.global_position.distance_to(player.global_position))
	return nearest


## Ground weapons (FORM SWPN) become AA guns or SAM launchers. In free flight
## everything beyond SAFE_RADIUS of the player start is hostile.
func _setup_air_defences() -> void:
	var start: Vector3 = _player_start.pos
	for o in ground_objects:
		var m = SCData.model("OBJECTS/%s.IFF" % o.display_name)
		if m == null:
			continue
		var w: Dictionary = Weapons.ground_weapon(m)
		if w.is_empty():
			continue
		o.weapon = w
		o.ammo = w.ammo
		o.cooldown = randf_range(1.0, 4.0)
		if mission == null or not o.has_meta("from_mission"):
			o.hostile = (o.team != 1) or Vector2(o.global_position.x - start.x, o.global_position.z - start.z).length() > SAFE_RADIUS
		aa_sites.append(o)


func _is_aircraft(model_name: String) -> bool:
	var m = SCData.model(model_name)
	return m != null and m.object_chunk(["FORM:JETP"]) != null


func _add_ground_object(model: String, wreck: String, pos: Vector3, heading: float, pal: PackedColorArray, smooth: bool):
	var entry = _cached_mesh(model, pal, smooth)
	if entry == null:
		return null
	var wreck_entry = _cached_mesh(wreck, pal, smooth) if wreck != "" else null
	var obj = GroundObject.new()
	obj.setup(entry.mesh, entry.aabb, wreck_entry.mesh if wreck_entry else null, model)
	var m = SCData.model("OBJECTS/%s.IFF" % model)
	if m != null and Weapons.strength(m) > 0.0:
		obj.health = maxf(10.0, Weapons.strength(m))
	elif obj.blast_only:
		obj.health = 8.0     # RNWY / DAMG in the original runway objects
	add_child(obj)
	obj.global_position = pos
	obj.rotation.y = heading
	obj.destroyed.connect(_on_ground_destroyed)
	if mission != null and _player_start.has("pos"):
		obj.set_meta("from_mission", true)
	ground_objects.append(obj)
	return obj


func _cached_mesh(model: String, pal: PackedColorArray, smooth: bool):
	if not _mesh_cache.has(model):
		var m = SCData.model("OBJECTS/%s.IFF" % model)
		if m != null:
			_mesh_cache[model] = {"mesh": m.build_mesh(pal, 0, smooth), "aabb": m.aabb()}
		else:
			_mesh_cache[model] = _runway_mesh(model)
	return _mesh_cache[model]


## Runways have no polygons in the original data, only extents.
func _runway_mesh(model: String):
	var ext: Dictionary = RealSpaceModel.extents(SCData.read("OBJECTS/%s.IFF" % model))
	if ext.is_empty() or not ext.runway:
		return null
	var size: Vector3 = ext.max - ext.min
	var along_x := size.x > size.z
	var plane := PlaneMesh.new()
	plane.size = Vector2(size.z, size.x) if along_x else Vector2(size.x, size.z)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/runway.gdshader")
	mat.set_shader_parameter("length_m", maxf(size.x, size.z))
	mat.set_shader_parameter("width_m", minf(size.x, size.z))
	plane.material = mat
	var mesh := ArrayMesh.new()
	var arrays := plane.get_mesh_arrays()
	if along_x:
		# Rotate the plane 90 degrees so its long axis follows x.
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for i in verts.size():
			verts[i] = Vector3(verts[i].z, verts[i].y, -verts[i].x)
		arrays[Mesh.ARRAY_VERTEX] = verts
	var center: Vector3 = (ext.max + ext.min) * 0.5
	var verts2: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in verts2.size():
		verts2[i] += Vector3(center.x, 0.0, center.z)
	arrays[Mesh.ARRAY_VERTEX] = verts2
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, mat)
	return {"mesh": mesh, "aabb": AABB(Vector3(ext.min.x, 0.0, ext.min.z), Vector3(size.x, 0.01, size.z))}


func _place_player() -> void:
	if bomb_run and _setup_bomb_run():
		return
	if mission != null and spawn_area >= 0 and spawn_area < mission.areas.size():
		var a: Vector3 = mission.areas[spawn_area].pos
		var g: float = terrain.height_at(a.x, a.z + 2500.0) if terrain else 0.0
		player.respawn(Vector3(a.x, g + 450.0, a.z + 2500.0), 0.0, 180.0)
		_rearm_player()
		return
	var pos: Vector3 = _player_start.pos
	if _player_start.air:
		player.respawn(pos, _player_start.heading)
		_rearm_player()
		return
	var g: float = terrain.height_at(pos.x, pos.z) if terrain else 0.0
	player.respawn(Vector3(pos.x, g + 2.2, pos.z), _player_start.heading, 0.0)
	player.on_ground = true
	player.throttle = 0.0
	_rearm_player()


## Testing: put the player where a MK-82 released now lands on the nearest
## ground target, select bombs and release a pair on the next frame.
func _setup_bomb_run() -> bool:
	var tgt = null
	for t in targets:
		if t.has_method("center") and t.hittable:
			tgt = t
			break
	if tgt == null:
		return false
	_rearm_player()
	var alt: float = tgt.global_position.y + 600.0
	var vel := Vector3(0, 0, -220.0)
	var start: Vector3 = tgt.global_position
	for i in range(4):   # refine the release point against the real terrain
		var impact = Bomb.predict_impact(Vector3(start.x, alt, start.z), vel, spec("MK82").drag, terrain)
		if impact == null:
			break
		start += Vector3(tgt.global_position.x - impact.x, 0.0, tgt.global_position.z - impact.z)
	player.respawn(Vector3(start.x, alt, start.z), 0.0, 220.0)
	weapon_mode = "bomb"
	get_tree().create_timer(0.05).timeout.connect(func():
		_player_bomb()
		get_tree().create_timer(0.3).timeout.connect(_player_bomb))
	print("BOMBRUN target=%s at %s" % [tgt.display_name, tgt.global_position])
	return true


func _rearm_player() -> void:
	var m = SCData.model(player.model_name)
	if m != null:
		player.missiles = Weapons.loadout(m)
		if Settings.is_arcade():
			for k in player.missiles:
				player.missiles[k] += 2
		# Test flights (endless ammo): carry every weapon type so each
		# weapon path can be verified in one playthrough.
		if endless_ammo:
			for k in Weapons.MISSILES:
				player.missiles[k] = maxi(int(player.missiles.get(k, 0)), 8)
		# AI loadout choice (--auto_loadout): bias the stores by mission
		# content, keeping whatever the aircraft default carries otherwise.
		if auto_loadout:
			var auto := _auto_loadout_for_mission()
			for k in auto:
				player.missiles[k] = auto[k]
			if debug_log:
				print("AUTOLOADOUT %s -> %s" % [auto.keys(), player.missiles])
		_loadout = player.missiles.duplicate()


## Best stores for this mission: air-to-air when hostile aircraft dominate,
## air-to-ground when ground targets dominate. Other weapon slots keep the
## aircraft's own default. Mission data decides, not a guess.
func _auto_loadout_for_mission() -> Dictionary:
	var air := 0
	var ground := 0
	if mission != null:
		for p in mission.parts:
			if _camp_of(p) != 255:
				continue
			if _is_aircraft("OBJECTS/%s.IFF" % p.model):
				air += 1
			else:
				ground += 1
	if air > ground:
		return {"SWINDERM": 6, "AMRAAM": 6, "AGM-65D": 2, "MK82": 2}
	if ground > air:
		return {"SWINDERM": 4, "AMRAAM": 2, "AGM-65D": 8, "MK82": 8}
	return {}


func _place(a, flat_pos: Vector3, heading: float) -> void:
	var ground: float = terrain.height_at(flat_pos.x, flat_pos.z) if terrain else 0.0
	a.respawn(Vector3(flat_pos.x, ground + 1500.0, flat_pos.z), heading)


func _build_environment() -> void:
	# Modern sky: altitude-graded colours, sun disc and glow from the sun light.
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = preload("res://shaders/sky.gdshader")
	var sky := Sky.new()
	sky.sky_material = sky_mat
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_env.ambient_light_energy = 0.45
	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.tonemap_exposure = 0.95
	_env.glow_enabled = true
	_env.glow_intensity = 0.6
	_env.glow_bloom = 0.05
	# Increased fog density to hide terrain edges at map boundary (~110km).
	# Original value 0.000012 gave only ~70% fog at map edge.
	# New value 0.000025 gives ~94% fog at 110km, ~99.9% at outer ground (600km).
	_env.fog_light_color = Color(0.68, 0.74, 0.82)
	_env.fog_density = 0.000025
	_env.fog_aerial_perspective = 0.4
	_env.fog_sky_affect = 0.2
	var we := WorldEnvironment.new()
	we.environment = _env
	add_child(we)

	_sun = DirectionalLight3D.new()
	_sun.rotation = Vector3(deg_to_rad(-38.0), deg_to_rad(-35.0), 0.0)
	_sun.light_energy = 1.45
	_sun.light_color = Color(1.0, 0.96, 0.9)
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	_sun.directional_shadow_max_distance = 3000.0
	_sun.shadow_bias = 0.05
	add_child(_sun)
	_add_clouds()


## Two drifting translucent cloud layers add depth and hide the flat horizon.
func _add_clouds() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.004
	noise.fractal_octaves = 4
	var tex := NoiseTexture2D.new()
	tex.noise = noise
	tex.seamless = true
	tex.width = 512
	tex.height = 512
	for cfg in [[3600.0, 0.5, 0.00006], [4600.0, 0.35, 0.00004]]:
		var plane := PlaneMesh.new()
		plane.size = Vector2(130000, 130000)
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/clouds.gdshader")
		m.set_shader_parameter("noise_tex", tex)
		m.set_shader_parameter("alpha", cfg[1])
		m.set_shader_parameter("scale", cfg[2])
		plane.material = m
		var mi := MeshInstance3D.new()
		mi.mesh = plane
		mi.position.y = cfg[0]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


## Large skirt around the map so the horizon is not an empty edge.
func _add_outer_ground(type_cols: PackedColorArray, mat: Material) -> void:
	var info: Dictionary = terrain.border_info()
	var c: Color = type_cols[info.type].srgb_to_linear() if info.type < type_cols.size() else Color.GRAY
	c.a = 1.0 if info.type == 0 else 0.0
	var half := 600000.0
	var inner: float = terrain.world_size() * 0.5 - 1.0
	# Place outer ground slightly below the average border height so it blends
	# with the terrain edge and fog hides the transition.
	var y: float = info.height - 50.0
	var verts := PackedVector3Array()
	# Four slabs around the map, leaving the playable square open.
	for r in [Rect2(-half, -half, 2 * half, half - inner), Rect2(-half, inner, 2 * half, half - inner),
			Rect2(-half, -inner, half - inner, 2 * inner), Rect2(inner, -inner, half - inner, 2 * inner)]:
		var a := Vector3(r.position.x, y, r.position.y)
		var b := Vector3(r.end.x, y, r.position.y)
		var d: Vector3 = Vector3(r.end.x, y, r.end.y)
		var e := Vector3(r.position.x, y, r.end.y)
		verts.append_array([a, b, d, a, d, e])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	var normals := PackedVector3Array()
	var cols := PackedColorArray()
	var uv2 := PackedVector2Array()
	for v in verts:
		normals.append(Vector3.UP)
		cols.append(c)
		# Use tile 255 (no tile) so the shader uses only the base color + fog
		uv2.append(Vector2(255, 0))
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_TEX_UV] = uv2
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _terrain_material(pal: PackedColorArray, smooth: bool) -> Material:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/terrain.gdshader")
	var tiles: Texture2DArray = terrain.tile_array(SCData.read("TXM/TXMPACK.PAK"), pal)
	mat.set_shader_parameter("tiles", tiles)
	mat.set_shader_parameter("tiles_nearest", tiles)
	mat.set_shader_parameter("pixel_tiles", not smooth)
	# Modern touch: procedural detail breaks up the large flat-coloured cells.
	var noise := FastNoiseLite.new()
	noise.frequency = 0.02
	noise.fractal_octaves = 5
	var tex := NoiseTexture2D.new()
	tex.noise = noise
	tex.seamless = true
	tex.width = 512
	tex.height = 512
	tex.generate_mipmaps = true
	mat.set_shader_parameter("detail", tex)
	return mat


func _apply_settings() -> void:
	_sun.shadow_enabled = Settings.get_value("video", "shadows")
	_env.fog_enabled = Settings.get_value("video", "fog")
	_env.ssao_enabled = Settings.get_value("video", "ssao")
	if rig:
		rig.fov = Settings.get_value("video", "fov")


func _set_paused(p: bool) -> void:
	get_tree().paused = p
	_pause.visible = p
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if _instrument_editor != null:
		var was_active: bool = _instrument_editor.active
		var consumed: bool = _instrument_editor.handle_input(event)
		if consumed:
			get_viewport().set_input_as_handled()
			return
		if was_active or _instrument_editor.active:
			# While editing instruments, do not fire weapons, change camera,
			# pause, or operate autopilot with the same key events.
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("pause"):
		_set_paused(not get_tree().paused)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("camera_cycle"):
		rig.cycle()
	elif event.is_action_pressed("view_cockpit"):
		if rig.mode == CameraRig.Mode.COCKPIT:
			# Manual p. 51: F1 in cockpit view zooms the HUD in and out.
			if hud != null:
				hud.zoom = 1.0 if hud.zoom > 1.0 else 1.5
				_say("HUD zoom %d%%" % int(hud.zoom * 100.0), 1.5)
			rig.set_pit_aim(0.0, 0.0)
		else:
			rig.go(CameraRig.Mode.COCKPIT)
	elif event.is_action_pressed("view_chase"):
		rig.go(CameraRig.Mode.CHASE)
	elif event.is_action_pressed("view_left"):
		rig.go(CameraRig.Mode.COCKPIT, -60.0)
	elif event.is_action_pressed("view_right"):
		rig.go(CameraRig.Mode.COCKPIT, 60.0)
	elif event.is_action_pressed("view_back"):
		rig.go(CameraRig.Mode.COCKPIT, 180.0)
	elif event.is_action_pressed("view_external"):
		rig.go(CameraRig.Mode.ORBIT)
	elif event.is_action_pressed("view_target"):
		_target_camera()
	elif event.is_action_pressed("view_gun"):
		# Gun camera keeps the HUD readable, like the original; the remake's
		# no-cockpit view is the closest equivalent.
		rig.go(CameraRig.Mode.CLEAN)
	elif event.is_action_pressed("view_victim"):
		_victim_camera()
	elif event.is_action_pressed("view_weapon"):
		_weapon_camera()
	elif event.is_action_pressed("toggle_airspeed"):
		if hud != null:
			hud.airspeed_true = not hud.airspeed_true
	elif event.is_action_pressed("missile") and player.alive:
		_player_release()
	elif event.is_action_pressed("weapon_select"):
		_cycle_weapon_mode()
	elif event.is_action_pressed("countermeasure") and player.alive:
		_drop_countermeasure(player)


## Locked target for the cameras: radar lock first, then a ground lock.
func _camera_focus() -> Node3D:
	for n in [player_lock, ground_lock]:
		if n != null and is_instance_valid(n) and n.get("alive") != false:
			return n
	return null


## F7: player/target camera; pressing again reverses the view (manual p. 51).
func _target_camera() -> void:
	var tgt := _camera_focus()
	if tgt == null and rig.mode != CameraRig.Mode.TARGET:
		_say("Target tracking OFF", 1.5)
		return
	if rig.mode == CameraRig.Mode.TARGET:
		rig.target_view_flip = not rig.target_view_flip
	else:
		rig.focus = tgt
		rig.target_view_flip = false
		rig.go(CameraRig.Mode.TARGET)
	_say("Target view: %s" % ("from target" if rig.target_view_flip else "at target"), 1.5)


## F9: victim camera toggles a close-up of the engaged target (manual p. 51).
func _victim_camera() -> void:
	if rig.mode == CameraRig.Mode.VICTIM:
		rig.go(CameraRig.Mode.COCKPIT)
		_say("Victim View OFF", 1.5)
		return
	var tgt := _camera_focus()
	if tgt == null:
		_say("Victim Camera: no target", 2.0)
		return
	rig.focus = tgt
	rig.go(CameraRig.Mode.VICTIM)
	_say("Victim View ON", 1.5)


## F10: weapon camera follows the last launched weapon (manual p. 51).
func _weapon_camera() -> void:
	if rig.mode == CameraRig.Mode.WEAPON:
		rig.go(CameraRig.Mode.COCKPIT)
		_say("Weapon Camera OFF", 1.5)
		return
	var live: Array = missiles_in_flight.filter(func(m): return is_instance_valid(m))
	if live.is_empty():
		_say("Weapon Camera: no weapon in flight", 2.0)
		return
	rig.focus = live.back()
	rig.go(CameraRig.Mode.WEAPON)
	_say("Weapon Camera ON", 1.5)


## Bullet impacts, rate limited so a burst is not a wall of noise.
func _hit_sound(pos: Vector3) -> void:
	if _hit_sound_cd <= 0.0:
		_hit_sound_cd = 0.12
		Sfx.play_at("hit", pos, -4.0)


func _setup_cockpit_audio() -> void:
	for n in ["engine", "afterburner", "gun"]:
		var p := AudioStreamPlayer.new()
		p.stream = Sfx.gun_for(SCData.model(player.model_name)) if n == "gun" else Sfx.stream(n)
		p.volume_db = -80.0
		add_child(p)
		if p.stream != null:
			p.play()
		_snd[n] = p
	for n in ["warning", "lock"]:
		var p := AudioStreamPlayer.new()
		p.stream = Sfx.tone(n)
		p.volume_db = -14.0
		add_child(p)
		_snd[n] = p


## Engine pitch follows throttle and speed; tones follow lock and threats.
func _update_cockpit_audio(dt: float) -> void:
	_hit_sound_cd -= dt
	if _snd.is_empty():
		return
	var alive: bool = player.alive
	var thr: float = player.throttle if alive else 0.0
	_snd.engine.pitch_scale = 0.75 + thr * 0.45 + clampf(player.speed() / 600.0, 0.0, 0.3)
	_snd.engine.volume_db = lerpf(-14.0, -3.0, thr) if alive else -80.0
	_snd.afterburner.volume_db = -2.0 if alive and player.afterburner else -80.0
	_snd.gun.volume_db = 0.0 if alive and _player_firing and not player.on_ground else -80.0
	var threats := 0
	for m in missiles_in_flight:
		if m.alive and m.target == player:
			threats += 1
	_set_tone("warning", alive and threats > 0)
	_set_tone("lock", alive and (player_lock != null or ground_lock != null))


func _set_tone(n: String, on: bool) -> void:
	var p: AudioStreamPlayer = _snd[n]
	if on and not p.playing:
		p.play()
	elif not on and p.playing:
		p.stop()


## Join-up cinematic: the escort `lead` has just appeared; the player and the
## fighter wingmen slide into formation slots behind it (player right, wingman
## left) while the camera sweeps along the transport. The planes ride on the
## scripted pose (their physics paused) and leave with the lead's speed and
## heading. Real time, like the flyby; a camera cycle ends the shot early.
const JOINUP_LEN := 7.0
const JOINUP_SLOTS := [Vector3(65.0, 10.0, 85.0), Vector3(-65.0, 10.0, 85.0), Vector3(-120.0, 18.0, 150.0)]
var _joinup := {}   # {lead, t, planes: [{node, slot, from: Transform3D}]}

func _start_joinup(lead) -> void:
	var planes := [player]
	for a in allies:
		if a != lead and a.alive and not a.on_ground and not _is_transport(a) \
				and a.global_position.distance_to(lead.global_position) < 25000.0:
			planes.append(a)
	var list := []
	var lb: Basis = lead.global_transform.basis.orthonormalized()
	for i in mini(planes.size(), JOINUP_SLOTS.size()):
		var p = planes[i]
		var slot: Vector3 = JOINUP_SLOTS[i]
		var from: Transform3D = p.global_transform
		var slot_world: Vector3 = lead.global_transform.origin + lb * slot
		if from.origin.distance_to(slot_world) > 700.0:
			# Too far to slide in on camera: start just out of the shot, behind
			# and wide of the slot (the original cut between views the same way).
			from = Transform3D(lb, lead.global_transform.origin + lb * (slot + Vector3(signf(slot.x) * 260.0, 40.0, 420.0)))
		p.set_physics_process(false)
		# Kept in the lead's own frame: the slide follows the transport through
		# its turns (a world-space start drifted away while it banked).
		var lead_tf: Transform3D = Transform3D(lb, lead.global_transform.origin)
		list.append({"node": p, "slot": slot, "rel": lead_tf.affine_inverse() * from})
	_joinup = {"lead": lead, "t": 0.0, "planes": list}
	if rig != null:
		rig.start_cinematic(lead, JOINUP_LEN)
	if hud != null:
		hud.visible = false
	_say("Joining up with the %s." % lead.display_name, 4.0)
	print("JOINUP %s: %d aircraft into formation" % [lead.display_name, list.size()])


func _update_joinup(dt: float) -> void:
	var lead = _joinup.lead
	_joinup.t += dt / maxf(Engine.time_scale, 0.001)
	var done: bool = _joinup.t >= JOINUP_LEN or lead == null or not is_instance_valid(lead) or not lead.alive \
			or (rig != null and not rig.cinematic_active() and _joinup.t > 0.2)
	var k: float = smoothstep(0.0, 1.0, clampf(_joinup.t / (JOINUP_LEN * 0.85), 0.0, 1.0))
	for e in _joinup.planes:
		var p = e.node
		if not is_instance_valid(p) or not p.alive:
			continue
		if lead != null and is_instance_valid(lead) and lead.alive:
			var lb: Basis = lead.global_transform.basis.orthonormalized()
			var lead_tf := Transform3D(lb, lead.global_transform.origin)
			# Slide from the start pose to the slot in the lead's own frame.
			var rel: Transform3D = e.rel.interpolate_with(Transform3D(Basis(), e.slot), k)
			p.global_transform = lead_tf * rel
			if debug_log and Engine.get_physics_frames() % 30 == 0:
				print("JOINUP t=%.1f k=%.2f %s rel=%s" % [_joinup.t, k, p.display_name, (lead_tf.affine_inverse() * p.global_transform.origin).round()])
			p.velocity = lead.velocity
			p.on_ground = false
		if done:
			p.set_physics_process(true)
			if p == player:
				player.throttle = clampf(player.throttle, 0.5, 0.9)
	if done:
		_joinup = {}
		if hud != null:
			hud.visible = true


## DET trace helper: order-independent hash of the VM variables (sorted
## keys), so a VM divergence shows as a vars_hash change, not dictionary order.
func _det_hash() -> int:
	var keys: Array = vm_vars.keys()
	keys.sort()
	var h: int = 17
	for k in keys:
		h = (h * 31 + int(k) * 131 + int(vm_vars[k])) & 0x7fffffff
	return h


## DET environment hash: quantised pos/vel/hp/alive of every enemy aircraft,
## so a divergence in the AI or any other body shows before the player feels it.
func _det_env_hash() -> int:
	var h: int = 7
	for e in enemies:
		if not is_instance_valid(e):
			continue
		var p: Vector3 = e.global_position
		var v: Vector3 = e.velocity
		h = (h * 31 + int(round(p.x * 100.0))) & 0x7fffffff
		h = (h * 31 + int(round(p.y * 100.0))) & 0x7fffffff
		h = (h * 31 + int(round(p.z * 100.0))) & 0x7fffffff
		h = (h * 31 + int(round(v.x * 100.0))) & 0x7fffffff
		h = (h * 31 + int(round(v.y * 100.0))) & 0x7fffffff
		h = (h * 31 + int(round(v.z * 100.0))) & 0x7fffffff
		h = (h * 31 + int(round(e.health * 10.0))) & 0x7fffffff
		h = (h * 31 + (1 if e.alive else 0)) & 0x7fffffff
	return h


func _physics_process(dt: float) -> void:
	_sim_time += dt
	if det_log and player != null:
		# Determinism trace: every frame with --det_all, else every 30 frames
		# and on every nav/VM state change, so two fixed-seed runs can be
		# diffed to the FIRST diverging field.
		var vh: int = _det_hash()
		if det_all or Engine.get_physics_frames() % 30 == 0 or nav_index != _det_last_nav or vh != _det_last_hash:
			_det_last_nav = nav_index
			_det_last_hash = vh
			var dp: Vector3 = player.global_position
			var dv: Vector3 = player.velocity
			var dc: Vector3 = player.controls
			var dr: Vector3 = player.global_transform.basis.get_euler() * (180.0 / PI)
			var ap_tok: String = _ap_debug.get_slice(" ", 0) if _ap_debug != "" else "-"
			var pl_op: int = int(_actions.get(_player_key, {}).get("op", -1))
			var cin: int = 1 if rig != null and rig.cinematic_active() else 0
			print("DET frame=%d sim=%.9f pos=(%.9f,%.9f,%.9f) vel=(%.9f,%.9f,%.9f) rot=(%.6f,%.6f,%.6f) aoa=%.9f gf=%.6f nav=%d ap=%s ctl=(%.9f,%.9f,%.9f) thr=%.2f ab=%d hp=%.0f envh=%d vars_hash=%d behind=%d jt=%.6f op=%02x vdone=%d cin=%d" % [
				Engine.get_physics_frames(), _sim_time, dp.x, dp.y, dp.z, dv.x, dv.y, dv.z,
				dr.x, dr.y, dr.z, player.aoa, player.g_force, nav_index, ap_tok,
				dc.x, dc.y, dc.z, player.throttle, 1 if player.afterburner else 0, player.health,
				_det_env_hash(), vh, player._towards_behind_dir, float(_joinup.get("t", 0.0)),
				pl_op, 1 if vm_action_done(_player_key) else 0, cin])
	if auto_land_test and _land_anim.is_empty() and player != null and player.alive and not player.on_ground:
		auto_land_test = false
		start_auto_land()
	if not _land_anim.is_empty():
		_update_auto_land(dt)
	# Cinematic landing camera for the A2 controller path too (the spline
	# autoland starts it itself): run from the final phase until touchdown.
	if rig != null and player != null:
		if autopilot_land and not player.on_ground and not mission_over and not rig.landing_anim_active() and home_runway != null:
			var fr_cam := _runway_frame()
			if not fr_cam.is_empty():
				rig.start_landing_anim(fr_cam.threshold, fr_cam.dir, _ground(fr_cam.threshold))
		elif rig.landing_anim_active() and (player.on_ground or mission_over):
			rig.stop_landing_anim()
	if not _joinup.is_empty():
		# The cinematic clock must advance on the same fixed step as the
		# joinup timer (it decides the joinup end frame - see camera_rig.gd).
		if rig != null:
			rig.advance_cinematic(dt)
		_update_joinup(dt)
	_update_cockpit_audio(dt)
	_player_input(dt)
	_update_approach_jump(dt)
	if mission != null and not mission_over and player.alive:
		var agl: float = player.global_position.y - (terrain.height_at(player.global_position.x, player.global_position.z) if terrain else 0.0)
		if not player.on_ground and agl > 100.0:
			_was_airborne = true
			_ground_time = 0.0
		elif not player.on_ground:
			_ground_time = 0.0   # a bounce or hop restarts the landing timer
		elif player.on_ground and _was_airborne:
			# First ground contact after being airborne: the touchdown point
			# and speed the roll-out decomposition needs (LAND_REPORT).
			if not _td_valid:
				_td_valid = true
				_td_pos = player.global_position
				_td_speed = player.speed()
				_td_sim = _sim_time
			if player.speed() < 15.0:
				_end_mission("landed")
			else:
				# Landing decision (user 2026-12-20): once down, the flight
				# ends with the script's verdict instead of waiting for every
				# target - a slow roll-out must not keep the mission open
				# (E2 s=1234: parked at base while one F-18 flew away).
				_ground_time += dt
				if _ground_time > 10.0:
					_end_mission("landed")
	if mission != null:
		_scene_timer -= dt
		if _scene_timer <= 0.0:
			_scene_timer = 0.5
			_update_scenes()
			_script_tick()
		# Update navigation every physics frame for accurate waypoint tracking
		_update_nav()
		# Radio traffic: the cockpit is never silent - wingmen call their
		# moves, the tower nags about the approach, New Job timing etc.
		_chat_timer -= dt
		if _chat_timer <= 0.0:
			_chat_timer = randf_range(22.0, 45.0)
			_radio_chatter()
		# Tower clears the take-off once the player is on the runway.
		if not _radio_flags.has("takeoff") and player.on_ground and player.alive:
			_radio_flags["takeoff"] = true
			radio_call(_base_actor(), 29, 600.0, true)
		_radio_pump()
	if kill_enemies:
		# Cheat for route / landing tests: credited to the player so the
		# mission script and the debrief see ordinary kills.
		# P0.6: never kill escorted transports/allies. A parked ally transport
		# in a hostile area lands in `targets` via the ground branch
		# (is_target=true); killing it fires its destroyed slot and fails
		# escort missions (MISN-1C C-130: var0/reg7 -> script failed).
		for t in targets:
			if not is_instance_valid(t) or not t.alive or not t.has_method("damage"):
				continue
			if _escort_ids.has(t.get_meta("part_id", -1)):
				continue
			if _is_transport_model(str(t.get_meta("part_model", ""))):
				continue
			if int(t.get("team")) == 1:
				continue
			t.damage(t.health + 1.0, player)
	_update_lock()
	_enemy_ai()
	_air_defences(dt)
	_update_missiles(dt)
	_update_bombs(dt)
	_release_cooldown -= dt
	if endless_ammo:
		# Testing: the original loadout is refilled every tick, harhautteet also.
		player.countermeasures = 30
		for name in _loadout:
			if player.missiles.get(name, 0) < _loadout[name]:
				player.missiles[name] = _loadout[name]
	_update_bullets(dt)
	if debug_log:
		_log_timer += dt
		if _log_timer >= 1.0:
			_log_timer = 0.0
			var g: float = terrain.height_at(player.global_position.x, player.global_position.z) if terrain else 0.0
			var nearest := 1e9
			var info := ""
			for e in enemies:
				if e.alive and e.global_position.distance_to(player.global_position) < nearest:
					nearest = e.global_position.distance_to(player.global_position)
					var to: Vector3 = player.global_position - e.global_position
					var loc: Vector3 = e.global_transform.basis.transposed() * to.normalized()
					info = "ang=%.0f loc=(%.2f,%.2f,%.2f) ctrl=%s bank=%.0f spd=%.0f cd=%.0f msl=%s" % [
					rad_to_deg((-e.global_transform.basis.z).angle_to(to.normalized())), loc.x, loc.y, loc.z,
					e.controls, rad_to_deg(-e.global_transform.basis.get_euler().z), e.speed(), e.missile_cooldown, e.missiles]
			if mission != null:
				var wing := ""
				for a in allies:
					var ga: float = terrain.height_at(a.global_position.x, a.global_position.z)
					var err := -1.0
					if a.formation_leader != null and is_instance_valid(a.formation_leader):
						err = a.global_position.distance_to(a.formation_leader.global_transform * a.formation_offset)
					var land_d: float = -1.0
					if a.get("land_at") is Vector3:
						land_d = Vector2(a.land_at.x - a.global_position.x, a.land_at.z - a.global_position.z).length()
					wing += " %s spd=%.0f agl=%.0f ground=%s takeoff=%s lead=%s slot_err=%.0f route=%d land_d=%.0f atk=%s" % [a.display_name, a.speed(), a.global_position.y - ga,
						a.on_ground, a.takeoff, a.formation_leader != null, err, a.route.size(), land_d, a.attack_point != null]
				wing += " vars=%s" % vm_vars
				print("LOG nav=%d/%d dormant=%d scenes=%s flags=%s enemies=%d%s" % [nav_index, waypoints.size(), _dormant.size(),
					_scene_entered, vm_vars.keys().filter(func(k): return vm_vars[k] == 1), enemies.size(), wing])
			if not _snd.is_empty():
				print("LOG audio engine=%s pitch=%.2f vol=%.0fdB ab=%.0fdB warning=%s lock=%s 3d_players=%d" % [_snd.engine.playing,
					_snd.engine.pitch_scale, _snd.engine.volume_db, _snd.afterburner.volume_db, _snd.warning.playing,
					_snd.lock.playing, get_tree().root.find_children("*", "AudioStreamPlayer3D", true, false).size()])
			print("LOG mode=%s glock=%s targets=%d bombs=%d stores=%s %s%s" % [weapon_mode, ground_lock.display_name if ground_lock else "-",
				targets_left(), bombs_in_flight.size(), player.missiles, _ap_debug + " ".join(bombs_in_flight.map(func(b): return "b%s v%s" % [b.global_position.round(), b.velocity.round()])), _lock_debug()])
			print("LOG agl=%.0f spd=%.0f hp=%.0f alive=%s enemies_alive=%d nearest=%.0f missiles=%d bullets=%d" % [
				player.global_position.y - g, player.speed(), player.health, player.alive,
				enemies.filter(func(e): return e.alive).size(), nearest, missiles_in_flight.size(), _bullets.size()], info)
	if _respawn_timer > 0.0:
		_respawn_timer -= dt
		if _respawn_timer <= 0.0:
			_place_player()
			_say("New aircraft ready.", 3.0)


func _player_input(dt: float) -> void:
	if _instrument_editor != null and _instrument_editor.active:
		return
	if not player.alive:
		return
	if Input.is_action_just_pressed("auto_land"):
		start_auto_land()
	# libRealSpace RADAR_MODE_TOGGLE (our G/T: V is weapon_select). The toggle
	# reaches both cockpit implementations so the HUD and 3D pit stay in sync.
	if Input.is_action_just_pressed("radar_mode"):
		if cockpit_instruments != null and cockpit_instruments.has_method("cycle_radar_mode"):
			cockpit_instruments.cycle_radar_mode()
	if Input.is_action_just_pressed("radar_zoom"):
		if cockpit_instruments != null and cockpit_instruments.has_method("cycle_radar_zoom"):
			cockpit_instruments.cycle_radar_zoom()
	_wingman_radio_input()
	if not _land_anim.is_empty():
		return    # the auto-landing flies the aircraft

	# Autopilot toggles (F5 = waypoint, F6 = land, F7 = waypoint approach). F1-F4
	# are left free for the original discrete camera views.
	if Input.is_action_just_pressed("autopilot_waypoint"):
		autopilot_waypoint = not autopilot_waypoint
		autopilot_land = false  # mutually exclusive
		_say("Autopilot waypoint %s" % ("ON" if autopilot_waypoint else "OFF"), 2.0)
	if Input.is_action_just_pressed("autopilot_land"):
		autopilot_land = not autopilot_land
		autopilot_waypoint = false  # mutually exclusive
		_say("Autopilot land %s" % ("ON" if autopilot_land else "OFF"), 2.0)
		if autopilot_land:
			# If the base is far away or the geometry is bad, fast-forward:
			# teleport onto a clean 8 km final like the original's approach
			# fast-forward, with a camera cut and a radio note.
			var d_home: float = _home_runway_center().distance_to(player.global_position) if home_runway != null else 0.0
			if d_home > 25000.0:
				_setup_approach()
				_say("Fast-forwarded onto the approach.", 4.0)
				if rig != null:
					rig.start_flyby(4.0)
	if Input.is_action_just_pressed("next_waypoint"):
		_trigger_waypoint_approach()
	# Test flag (--fasttravel kept as a compatibility alias): reposition 10 km
	# before each waypoint in turn, so the whole route and its scenes are flown.
	var auto_approach: bool = OS.get_cmdline_args().has("--fasttravel") \
		or OS.get_cmdline_user_args().has("--fasttravel") \
		or OS.get_cmdline_args().has("--approachjump") \
		or OS.get_cmdline_user_args().has("--approachjump")
	if auto_approach:
		# Do not jump ahead while scenario targets are still alive: the jump
		# would leave them behind and the mission ends "incomplete" even
		# though every waypoint was reached.
		if not approach_jump and not player.on_ground and player.alive \
				and nav_index != _approach_done_nav \
				and nav_index < waypoints.size() and player.speed() > 60.0 \
				and _jump_allowed() \
				and player.global_position.y - (terrain.height_at(player.global_position.x, player.global_position.z) if terrain else 0.0) > 120.0:
			_trigger_waypoint_approach()

	# F8: hand the aircraft to the AI pilot (it flies and evades; it releases
	# weapons only with --ap_fire, because the original autopilot does not
	# fight - then it hands over to the landing autopilot). Toggling it off
	# returns control to the player.
	if Input.is_action_just_pressed("autopilot_combat"):
		autopilot = not autopilot
		_script_autopilot_enabled = autopilot
		if autopilot:
			autopilot_waypoint = false
			autopilot_land = false
		else:
			autopilot_waypoint = false
			autopilot_land = false
		_say("AI pilot %s" % ("ON - the computer flies and fights" if autopilot else "OFF - you have the controls"), 2.5)

	# The player's PROG route block runs in the VM above (A1/A5/AB/A2).
	# A1/A2 are the original takeoff and landing instructions: let them
	# control the aircraft instead of the hard-coded remake poses. A5 legs
	# still use the flight autopilot over the same SPOT sequence.
	if autopilot and _script_autopilot():
		return

	# Combat autopilot (original --autopilot flag)
	if autopilot:
		
		if player.on_ground:
			player.throttle = 1.0
			player.afterburner = true
			player.brakes = false
			# Apply pitch up for rotation once we have some speed
			var pitch_input := 0.5 if player.speed() > 50.0 else 0.0
			player.controls = Vector3(pitch_input, 0.0, 0.0)
			return
		_autopilot()
		return

	# Waypoint autopilot: follow mission route
	if autopilot_waypoint:
		_autopilot_waypoint()
		return

	# Reposition: during the flyby only the camera moves, so no steering is
	# applied here.
	if approach_jump:
		return

	# Landing autopilot: approach and land at home runway
	if autopilot_land:
		_autopilot_land()
		return

	var invert := -1.0 if Settings.get_value("controls", "invert_pitch") else 1.0
	player.controls = Vector3(
		Input.get_axis("pitch_down", "pitch_up") * invert,
		Input.get_axis("roll_left", "roll_right"),
		Input.get_axis("yaw_left", "yaw_right"))
	var dthr := Input.get_action_strength("throttle_up") - Input.get_action_strength("throttle_down")
	player.throttle = clampf(player.throttle + dthr * 0.6 * dt, 0.0, 1.0)
	player.afterburner = Input.is_action_pressed("afterburner") or player.throttle >= 0.999 and Input.is_action_pressed("throttle_up")
	player.brakes = Input.is_action_pressed("brakes")
	_player_firing = Input.is_action_pressed("fire")
	if Input.is_action_pressed("fire") and player.can_fire():
		player.consume_round(0.05)
		_fire(player)


## Terrain pull-up: true when the plane must climb at once - the ballistic
## path in the next ~2 seconds comes closer to the terrain than the pull
## radius allows (a hard turn at high speed cannot recover that).
func _terrain_pullup_needed() -> bool:
	if terrain == null:
		return false
	var v: Vector3 = player.velocity
	if v.length() < 30.0:
		return false
	for t in [0.6, 1.2, 1.8]:
		var pos: Vector3 = player.global_position + v * t + Vector3.DOWN * (4.9 * t * t)
		var g: float = terrain.height_at(pos.x, pos.z)
		if pos.y - g < maxf(250.0, v.length() * 0.4):
			return true
	# Dive recovery: the 1.8 s look-ahead is far too short for a steep, fast
	# dive (418 m/s at -41 deg needs ~700 m to level out, plus G onset time).
	# Height lost in a pull-out on a ~6 G usable circle: r * (1 - cos(dive))
	# plus 1.5 s of sink while the plane rolls upright and the G builds.
	var spd: float = v.length()
	if v.y < 0.0:
		var dive: float = asin(clampf(-v.y / spd, 0.0, 1.0))
		var r: float = spd * spd / (9.81 * 6.0)
		var need: float = r * (1.0 - cos(dive)) - v.y * 1.5 + 300.0
		var p: Vector3 = player.global_position
		var ahead: Vector3 = p + Vector3(v.x, 0.0, v.z) * 2.0
		var ground: float = maxf(terrain.height_at(p.x, p.z), terrain.height_at(ahead.x, ahead.z))
		if p.y - ground < need:
			return true
	return false


## Terrain pull-up: steer at a point 45 deg up along the current horizontal
## track (relative to the plane - steer_towards takes a world position).
func _terrain_pullup() -> void:
	_ap_debug = "terrain pull-up agl=%.0f speed=%.0f vy=%.0f" % [
		player.global_position.y - terrain.height_at(player.global_position.x, player.global_position.z),
		player.speed(), player.velocity.y]
	var fwd: Vector3 = -player.global_transform.basis.z
	var out := Vector3(fwd.x, 0.0, fwd.z)
	if out.length() < 0.05:   # nose straight down/up: use the velocity's track
		out = Vector3(player.velocity.x, 0.0, player.velocity.z)
	if out.length() < 0.05:
		out = Vector3.FORWARD
	player.steer_towards(player.global_position + out.normalized() * 9000.0 + Vector3.UP * 9000.0, 1.0, 250.0)
	player.pitch_rate_override = 1.0
	player.throttle = 1.0
	player.afterburner = player.speed() < 240.0
	player.brakes = false


func _autopilot() -> void:
	# Reset the branch token each frame so a stale token from an earlier frame
	# cannot be mistaken for evidence of which branch ran now.
	_ap_debug = ""	# Route complete and no live objectives (or the script called the mission done):
	# hand over to the landing autopilot - the original lands at the base.
	# Checked FIRST: once the goal is met the autopilot must not drift into
	# the ground-attack loop (it never hands over from there).
	var remaining := 0
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			remaining += 1
	var player_action: Dictionary = _actions.get(_player_key, {})
	var player_action_op: int = int(player_action.get("op", -1))
	var player_route_action_active: bool = player_action_op in [0xa3, 0xa4, 0xa5, 0xa9, 0xac, 0xbf, 0xb4]
	var player_route_action_pending: bool = player_route_action_active and not vm_action_done(_player_key)
	var ground_target = _ap_gtgt if is_instance_valid(_ap_gtgt) and _ap_gtgt.alive else _nearest_live_ground_target()
	# _update_nav advances past the last waypoint only after it is reached.
	# P0.1 follow-up: airborne enemies dying must not hand over to landing
	# while mission ground targets are still alive (direct MISN-1C flights
	# landed "incomplete" with 0 ground kills because remaining hit 0
	# first). Land only when the script succeeded, or when both the air
	# enemies and every target are gone.
	if waypoints.size() > 0 and nav_index >= waypoints.size() and not player_route_action_active \
			and (_script_success or (remaining == 0 and targets_left() == 0)):
		autopilot = false
		autopilot_land = true
		# The original's last leg can end well off the runway axis (MISN-1A
		# comes home from Nouakchott, west of the field). Put the aircraft on a
		# clean 8 km final first, like the F6 fast-forward, instead of letting
		# the landing autopilot circle for ever outside the glideslope cone.
		if home_runway != null and not player.on_ground:
			_setup_approach()
		_say("Combat done - autopilot: landing.", 4.0)
		_autopilot_land()
		return
	if _terrain_pullup_needed():
		_terrain_pullup()
		return
	# Incoming missile: defend first. Continuing the attack through a missile
	# shot was the last killer in the 6D chase (F-16GRAY 2x70 while turning).
	if not player.incoming.is_empty() and player.alive:
		_autopilot_evade()
		return
	if player_route_action_active:
		if not player_route_action_pending:
			return
		if nav_index >= waypoints.size():
			var spot_id: int = int(player_action.get("arg", -1))
			if mission != null and spot_id >= 0 and spot_id < mission.spots.size():
				var spot: Vector3 = mission.spots[spot_id]
				var cruise: float = maxf(spot.y, terrain.height_at(spot.x, spot.z) + 1000.0) if terrain else spot.y
				var route_aim := _clear_ground_aim(Vector3(spot.x, cruise, spot.z), 1000.0)
				player.steer_towards(route_aim, 0.55, 300.0, AUTOPILOT_ROUTE_BANK_LIMIT, 0.0, 0.0)
				_autopilot_route_power()
				var spot_delta: Vector3 = Vector3(spot.x - player.global_position.x, 0.0, spot.z - player.global_position.z)
				var spot_local: Vector3 = player.global_transform.basis.transposed() * spot_delta.normalized()
				var bearing: float = rad_to_deg(atan2(spot_local.x, -spot_local.z))
				var bank: float = rad_to_deg(-player.global_transform.basis.get_euler().z)
				_ap_debug = "script route op=%02x spot=%d dist=%.0f bearing=%.0f agl=%.0f target_y=%.0f spd=%.0f bank=%.0f roll=%.2f" % [
					player_action_op, spot_id, player.global_position.distance_to(spot), bearing,
					player.global_position.y - (terrain.height_at(player.global_position.x, player.global_position.z) if terrain else 0.0),
					route_aim.y, player.speed(), bank, player.controls.y]
				return
	# Escort/guard (2026-12-20): a protected own-side aircraft under threat IS
	# the mission. Stay with it instead of racing past - 11A's AWACS is killed
	# 30-60 s after spawn whenever the player is elsewhere. Persistent: keep
	# station beside it while it is threatened, not one pass and away.
	var guarded = _guarded_friendly()
	if guarded != null:
		var d_guard: float = guarded.global_position.distance_to(player.global_position)
		if d_guard > 3500.0:
			var guard_aim: Vector3 = guarded.global_position + guarded.velocity * 2.0
			if terrain:
				guard_aim.y = maxf(guard_aim.y, terrain.height_at(guard_aim.x, guard_aim.z) + 400.0)
			player.steer_towards(guard_aim, 0.7, 350.0, AUTOPILOT_ROUTE_BANK_LIMIT)
			player.throttle = 1.0
			player.afterburner = true
			_ap_debug = "guard %s dist=%.0f" % [guarded.display_name, d_guard]
			return
	# Target choice: nearest enemy, but a bandit whose script orders it at an
	# escorted ally (MISN-1A: MiG id 5 hunts the C-130) counts as 15 km
	# closer - losing the escort fails the mission, losing a dogfight does not.
	var best = null
	var best_score := 1e12
	for e in enemies:
		if not e.alive:
			continue
		# P0.1 follow-up: only airborne enemies block the ground attack.
		# Standby/parked jets sit in `enemies` from spawn, so without this
		# skip _autopilot_ground() is never reached in direct flights
		# (agm_fix2: 361 air-target ticks, 0 ground ticks, ground kills 0).
		# Parked jets are still destroyed via _nearest_live_ground_target().
		if e.get("on_ground") == true or e.get("standby") == true:
			continue
		var score: float = e.global_position.distance_to(player.global_position)
		if _threatens_friendly(e):
			score -= 15000.0
		if score < best_score:
			best_score = score
			best = e
	if best != null and _sim_time < _ap_route_priority_until \
			and best.global_position.distance_to(player.global_position) > 3000.0 \
			and not _threatens_friendly(best):
		# Break-off follow-through: without this the next bandit is picked at
		# once and the same chase restarts (E2 s=1234 circled for 900 s).
		# A genuine intercept with closure is kept (tests: "genuine intercept
		# with closure is not broken off").
		var to_b: Vector3 = (best.global_position - player.global_position).normalized()
		var closure: float = (player.velocity - best.velocity).dot(to_b)
		if closure < 150.0:
			best = null
	# Mission-first guard (2026-12-20, user: the autopilot exists ONLY to verify
	# that every flight mission can be completed and to reach branch lines):
	# while a route waypoint is pending, a bandit is pursued only when it is a
	# mission target, threatens a friendly, or is actually coming at us. Any
	# other contact would keep the aircraft circling for ever (E2: 5/5 runs
	# timed out; 11A: "Defend sentry" never reached).
	if best != null and nav_index < waypoints.size() \
			and not _threatens_friendly(best) and not targets.has(best):
		var to_r: Vector3 = (best.global_position - player.global_position).normalized()
		var bandit_closure: float = -best.velocity.dot(to_r)
		if bandit_closure < 100.0 and best.global_position.distance_to(player.global_position) > 2000.0:
			best = null
	# Persistent guard: do not be dragged away from the protected aircraft.
	if best != null and guarded != null \
			and best.global_position.distance_to(guarded.global_position) > 8000.0:
		best = null
	if best == null:
		_ap_fight_t0 = -1.0
		_ap_fight_start_dist = 0.0
		if guarded != null:
			# On station: hold an orbit beside the protected aircraft and keep
			# its attackers covered instead of leaving for the route.
			var hold: Vector3 = guarded.global_position + Vector3(2500.0, 400.0, 0.0)
			if terrain:
				hold.y = maxf(hold.y, terrain.height_at(hold.x, hold.z) + 500.0)
			player.steer_towards(hold, 0.6, 300.0, AUTOPILOT_ROUTE_BANK_LIMIT)
			player.throttle = 0.9
			player.afterburner = false
			_ap_debug += " guard-hold %s dist=%.0f" % [guarded.display_name,
				guarded.global_position.distance_to(player.global_position)]
			return
		# Nothing in the air: ground targets if any, otherwise fly the route
		# (scene ships only appear when the route reaches their area).
		if ground_target != null and nav_index < waypoints.size() \
				and ground_target.global_position.distance_to(player.global_position) > GROUND_ATTACK_APPROACH_DISTANCE:
			_ap_debug = "route ground target=%s dist=%.0f nav=%d/%d" % [
				ground_target.display_name, ground_target.global_position.distance_to(player.global_position),
				nav_index, waypoints.size()]
			if _terrain_pullup_needed():
				_terrain_pullup()
			else:
				_autopilot_waypoint()
		elif ground_target != null:
			_autopilot_ground()
		elif nav_index < waypoints.size():
			if _terrain_pullup_needed():
				_terrain_pullup()
			else:
				_autopilot_waypoint()
		else:
			autopilot = false
			autopilot_land = true
		return
	var to: Vector3 = best.global_position - player.global_position
	var dist: float = to.length()
	var nose: Vector3 = -player.global_transform.basis.z
	var ang: float = nose.angle_to(to.normalized())
	# Terrain pull-up overrides everything: survived missions need the plane
	# down alive, not down into the hillside.
	if _terrain_pullup_needed():
		_terrain_pullup()
		return
	# Far from any fighter (or out of air-to-air missiles): follow the route
	# like a player would - waypoints trigger the mission script - cruising
	# 1500 m above the ground. Without missiles only inside 2.5 km is the
	# cannon worth chasing after, otherwise the mission route is important.
	var stores := _air_stores()
	_ap_debug = "air tgt=%s dist=%.0f tgt_y=%.0f stores=%d nav=%d/%d left=%d" % [best.display_name, dist, best.global_position.y, stores, nav_index, waypoints.size(), remaining]
	var defend: bool = _threatens_friendly(best)
	# Break off a turning fight that cannot be won: with no air-to-air stores
	# left and the bandit still outside the cannon's reach after two minutes,
	# the old AI circled at the bank limit until the mission timeout (campaign
	# MID1 run: 6000 s and no decision). Prefer ground work, then the route,
	# then landing.
	if _ap_fight_t0 < 0.0:
		_ap_fight_t0 = _sim_time
		_ap_fight_start_dist = dist
	# A chase with missiles still aboard can be just as unwinnable as one
	# without: a turning bandit outside every launch envelope keeps the
	# aircraft circling at the combat bank limit (MID1 stage 4: nav 1/2,
	# pitch +/-80 deg for >4000 sim seconds, no decision). Break off when
	# two minutes pass without 3 km of closure, not only when stores run out.
	# A genuine intercept from 30 km that closes inside two minutes is kept.
	var no_progress: bool = dist > _ap_fight_start_dist - 3000.0
	if dist > 2500.0 and not defend and _sim_time - _ap_fight_t0 > 120.0 \
			and (stores == 0 or no_progress):
		_ap_fight_t0 = -1.0
		_ap_fight_start_dist = 0.0
		_ap_route_priority_until = _sim_time + 120.0
		if ground_target != null:
			_autopilot_ground()
			return
		if nav_index < waypoints.size():
			_autopilot_waypoint()
			return
		autopilot = false
		autopilot_land = true
		_say("Breaking off - no weapons left." if stores == 0 else "Breaking off - no progress.", 3.0)
		return
	# Close turning fight without a single lock: the bandit out-turns the
	# aircraft (6D A-10: pitch +/-80 deg, aspect ~100, no lock, until its gun
	# killed us at 8% hull). Extend for 20 s instead of circling, then come
	# back from a better aspect. 90 s keeps a normal dogfight with locks.
	# Smart re-engagement (user decision 2026-12-20): only come back with
	# energy and a usable aspect; otherwise extend again, and after three
	# fruitless extensions leave the fight for ground work / the route /
	# landing instead of circling for ever (E2 s=1234 ran 900 s).
	if not defend and dist <= 2500.0 and player_lock != best and ang > 0.5 \
			and _sim_time - _ap_fight_t0 > 90.0 and _sim_time > _ap_extend_until:
		var to_us: Vector3 = (player.global_position - best.global_position).normalized()
		var aspect_deg: float = rad_to_deg(best.global_transform.basis.z.dot(to_us))
		var favorable: bool = player.speed() > 170.0 and aspect_deg < 60.0
		if favorable:
			_ap_extend_count = 0
		elif _ap_extend_count >= 2:
			_ap_extend_count = 0
			_ap_fight_t0 = -1.0
			if ground_target != null:
				_autopilot_ground()
				return
			if nav_index < waypoints.size():
				_autopilot_waypoint()
				return
			autopilot = false
			autopilot_land = true
			_say("Breaking off - cannot re-engage.", 3.0)
			return
		else:
			_ap_extend_count += 1
			_ap_extend_until = _sim_time + 20.0
			_ap_fight_t0 = _sim_time
			_say("Extending - no energy for a re-engage.", 2.0)
	# P0.1 follow-up: a far-off bandit must not keep the aircraft on the
	# route past its ground objectives for the whole sortie (direct
	# MISN-1C flights never entered _autopilot_ground(): every tick had
	# a live enemy somewhere). Attack the ground target instead when it
	# is inside approach range; escort defence above still wins.
	if dist > GROUND_ATTACK_APPROACH_DISTANCE and not defend and ground_target != null \
			and ground_target.global_position.distance_to(player.global_position) <= GROUND_ATTACK_APPROACH_DISTANCE:
		_autopilot_ground()
		return
	# P0.1 (p01_instrumented.out): route finished + ground-suitable target
	# alive + stores left + not defending the escort -> finish the ground
	# work. A bandit inside 12 km otherwise reclaims every tick below and
	# _autopilot_ground() never runs (agm dist= 0x, ground kills 0).
	if waypoints.size() > 0 and nav_index >= waypoints.size() and not defend and ground_target != null \
			and (ground_objects.has(ground_target) or ground_target.get("on_ground") == true or ground_target.get("standby") == true) \
			and (player.missiles.get("AGM-65D", 0) > 0 or not next_bomb_spec().is_empty()):
		_autopilot_ground()
		return
	if ((dist > 12000.0 and not defend) or (stores == 0 and dist > 2500.0)) and nav_index < waypoints.size():
		var wp: Vector3 = waypoints[nav_index].pos
		var cruise := maxf(wp.y, terrain.height_at(wp.x, wp.z) + 1500.0) if terrain else wp.y
		var route_aim := _clear_ground_aim(Vector3(wp.x, cruise, wp.z), 1500.0)
		player.steer_towards(route_aim, 0.5, 300.0, AUTOPILOT_ROUTE_BANK_LIMIT, 0.0, 0.0)
		_autopilot_route_power()
		return
	# Pursuit: aim ahead of the target. Head-on at long range, with the lead
	# shrinking near the gun range (Manual p. 59: the Vulcan's effective range
	# with your target is about 1 nautical mile, 1850 m). Close to the ring
	# the aim becomes the gun pipper: the target plus the shell's flight lead
	# (shell speed 1050 m/s), which the on-screen "predictor gunsight" does.
	var lead_t: float = dist / 1050.0 if dist < 2400.0 else clampf(dist / 900.0, 0.0, 6.0)
	var aim: Vector3 = best.global_position + best.velocity * lead_t
	var spd_now: float = player.speed()
	if spd_now < 160.0:
		aim.y = minf(aim.y, player.global_position.y - 600.0)
	elif spd_now < 210.0 and aim.y > player.global_position.y:
		# Energy guard: a zoom climb at low speed ends in a stall and a long
		# climb/dive cycle that never closes the target. Level off (or slight
		# descent) until the aircraft has accelerated again.
		aim.y = player.global_position.y - 250.0
	# Hard stall guard: at very low speed never aim above a shallow climb
	# whatever the bandit does. The 210 m/s guard above still allowed a
	# near-vertical chase (6D: 135 -> 58 m/s climbing 7 km after an A-10,
	# hull 8% -> -72%): the aim point was far above but close in, so the
	# pitch command stayed full up. Cap the climb slope instead.
	var horiz_aim: float = Vector2(aim.x - player.global_position.x,
		aim.z - player.global_position.z).length()
	if horiz_aim > 1.0 and spd_now < 130.0:
		aim.y = minf(aim.y, player.global_position.y + horiz_aim * 0.15)
	if _sim_time < _ap_extend_until and dist > 1.0:
		# Disengaging from an unwinnable turning fight: point away, stay level.
		aim = player.global_position - to.normalized() * 3000.0
		aim.y = player.global_position.y
	# Terrain safety: do not let the bandit drag you into the ground. When
	# low, never aim below your own level and keep the aim above the terrain
	# the target flies over.
	if terrain:
		if aim.x != 0.0 or aim.z != 0.0:
			var g_aim: float = terrain.height_at(aim.x, aim.z)
			var agl_self: float = player.global_position.y - terrain.height_at(player.global_position.x, player.global_position.z)
			var floor_m: float = 500.0 if agl_self < 1200.0 else 250.0
			aim.y = maxf(aim.y, g_aim + floor_m)
			if agl_self < 1000.0 and aim.y < player.global_position.y:
				aim.y = player.global_position.y
	player.steer_towards(aim, lerpf(0.05, 1.0, clampf((player.speed() - 120.0) / 110.0, 0.0, 1.0)),
		300.0, AUTOPILOT_COMBAT_BANK_LIMIT)
	# Gun fight: hold corner speed for the tightest turn (radius = v^2/(g*n)).
	# Full afterburner widens the turn and the nose never catches the pipper.
	if dist < 2500.0 and player_lock != best:
		player.throttle = 0.75 if player.speed() > 200.0 else 1.0
		player.afterburner = player.speed() < 165.0
	else:
		player.throttle = 1.0
		player.afterburner = player.speed() < 250.0 and dist > 1500.0
	# Cannon "IN RNG" pass: inside 1 NM with the nose on the pipper
	# (manual: the 20mm Vulcan fires 30 shells/s).
	var pipper: Vector3 = best.global_position + best.velocity * (dist / 1050.0)
	var ang_pipper: float = nose.angle_to((pipper - player.global_position).normalized())
	var in_gun_range := dist < 1850.0 and ang_pipper < 0.10
	var arcade_range: float = 1.5 if Settings.is_arcade() else 1.0
	var heat_range: float = Weapons.missile("SWINDERM").range * arcade_range
	var radar_range: float = Weapons.missile("AMRAAM").range * arcade_range
	var heat_available: bool = player.missiles.get("SWINDERM", 0) > 0 and dist > 250.0 and dist <= heat_range
	var radar_available: bool = player.missiles.get("AMRAAM", 0) > 0 and dist > 1500.0 and dist <= radar_range
	_ap_debug += " aspect=%.0f pipper=%.0f gun=%s lock=%s hp=%.0f mslcd=%.1f stores=%s" % [
		rad_to_deg(ang), rad_to_deg(ang_pipper), in_gun_range, player_lock == best,
		best.health, player.missile_cooldown, player.missiles]
	# While guarding a threatened friendly, launch earlier: the AMRAAM is
	# fire-and-forget with 16 km reach, so a wider cone is justified to save
	# the sentry (11A: the AI closed from 8 km but the AWACS died first).
	var defend_launch: bool = guarded != null and dist < radar_range
	if ap_fire:
		if in_gun_range and player.can_fire():
			player.consume_round(0.033)
			_fire(player)
		# Missiles: only when outside effective gun range and the target is in
		# aspect. 0.5 rad (~29 deg) matches the seeker's acquisition cone; 0.35
		# kept a locked bandit at 21 deg unengaged (E2 s=22).
		elif not in_gun_range and best.health > 20.0 and (ang < 0.5 or (defend_launch and ang < 0.9)) \
				and (heat_available or radar_available) and player.missile_cooldown <= 0.0:
			player_lock = best
			player.missile_cooldown = 12.0
			_player_missile()


## Nearest living own-side aircraft (not the player) with a hostile aircraft
## within 8 km: the asset the mission asks us to protect. Only script-critical
## parts qualify (more than one script slot, e.g. MISN-11A's AWACS has
## start/AI/destroyed) - a plain wingman must not pin the autopilot for ever
## (guard-hold F-15 for 14 000 s kept the route at 0/2).
func _guarded_friendly():
	# Time-boxed (2026-12-20): a protected aircraft that stays "threatened"
	# for ever must not pin the autopilot. MISN-1A: the guarded F-16des flew
	# away to 16 km while nav stayed 2/4 for 5000 sim seconds and the flight
	# timed out. One episode may last 120 s; after that the route gets a
	# 240 s turn before the same aircraft can be guarded again.
	if _sim_time < _ap_guard_cool:
		return null
	var best = null
	var best_d := 1e9
	for a in allies:
		if not is_instance_valid(a) or not a.alive or a == player or a.get("on_ground") == true:
			continue
		if not _is_script_critical(a):
			continue
		var threatened := false
		for e in enemies:
			if is_instance_valid(e) and e.alive \
					and e.global_position.distance_to(a.global_position) < 8000.0:
				threatened = true
				break
		if threatened:
			var d: float = a.global_position.distance_to(player.global_position)
			if d < best_d:
				best_d = d
				best = a
	if best == null:
		_ap_guard_until = 0.0
		return null
	if _ap_guard_until <= 0.0:
		_ap_guard_until = _sim_time + 120.0
	elif _sim_time > _ap_guard_until:
		_ap_guard_until = 0.0
		_ap_guard_cool = _sim_time + 240.0
		return null
	return best


## True for a spawned node whose mission part owns more than one script slot
## (start/AI/destroyed...) - the original script treats it as an objective.
func _is_script_critical(a) -> bool:
	if mission == null:
		return false
	for pi in mission.parts.size():
		if _part_nodes.get(pi) == a:
			return mission.parts[pi].slots.size() > 1
	return false


## True when the script sends this enemy after a living friendly aircraft
## (escort, sentry or any own-side part). Escort defence already outranked
## the route; a protected sentry is the same class - losing it can fail the
## mission outright (MISN-11A: the AWACS's death drives "Mission failed").
func _threatens_friendly(e) -> bool:
	if e.standby:
		return false
	for id in e.attack_ids:
		var n = _node_for(id)
		if n != null and n.alive and n != player and n.get("team") == player.team:
			return true
	# Proximity: an enemy circling an own-side aircraft threatens it even when
	# the script does not name the target (11A: the AWACS dies on spawn).
	for a in allies:
		if is_instance_valid(a) and a.alive and a != player \
				and a.global_position.distance_to(e.global_position) < 8000.0:
			return true
	return false


## True when the script sends this enemy after an escorted, still living ally.
func _threatens_escort(e) -> bool:
	if e.standby or e.attack_ids.is_empty():
		return false
	for id in e.attack_ids:
		if _escort_ids.has(id):
			var n = _node_for(id)
			if n != null and n.alive:
				return true
	return false


## Remaining air-to-air stores (SWINDERM/SWINDERJ/AMRAAM etc.).
func _air_stores() -> int:
	var n := 0
	for name in player.missiles:
		if Weapons.mode_of(name) == "air":
			n += player.missiles.get(name, 0)
	return n


## The air-to-air weapon in range at this distance: Sidewinder inside its
## envelope, otherwise the AMRAAM (the HUD's IN RNG readout uses this).
func aa_weapon_range(dist: float) -> float:
	return Weapons.MISSILES.SWINDERM.range if dist < Weapons.MISSILES.SWINDERM.range \
			else Weapons.MISSILES.AMRAAM.range


## Testing: dive on the nearest live target, launch AGMs, then bomb on the pipper.
var _ap_gtgt = null            # ground target the autopilot works on (no dithering)
var _ap_along := 0.0           # last bomb-run impact offset along track (run-out trigger)
var _ap_fight_t0 := -1.0       # sim time when the current air chase started
var _ap_fight_start_dist := 0.0  # range at the start, for stall detection
var _hold_nav := -1           # waypoint whose jump is held while targets live
var _hold_until := 0.0        # sim time when the hold expires
var _ap_egress := false       # AGM lock lost close-in: climbing away until re-acquire
var _ap_extend_until := 0.0    # air chase disengaged until this sim time (re-engage)
var _ap_extend_count := 0     # fruitless extensions in this chase (3 -> leave the fight)
var _ap_route_priority_until := 0.0  # after a break-off the route outranks far bandits
var _ap_guard_until := 0.0    # one guard episode is time-boxed - the route must progress
var _ap_guard_cool := 0.0     # after a long guard the route gets a turn before guarding again
var _ap_agm_lock_timeout := 0.0  # sim time when AGM mode was entered without a lock
var _thr_cross_logged := false  # runway threshold crossing printed once


## Fast-travel may jump past a waypoint only when nothing is left to fight
## there - or when the autopilot has had a fair try and the mission must not
## block the campaign. The 3-attempt debrief rule then moves the story on.
func _jump_allowed() -> bool:
	if targets_left() == 0:
		return true
	if _hold_nav != nav_index:
		_hold_nav = nav_index
		_hold_until = _sim_time + 120.0
	return _sim_time >= _hold_until


func _autopilot_ground() -> void:
	var tgt = _ap_gtgt
	if not is_instance_valid(tgt) or not tgt.alive:
		tgt = _nearest_live_ground_target()
		_ap_gtgt = tgt
	if tgt == null:
		player.steer_towards(player.global_position - player.global_transform.basis.z * 3000.0)
		return
	if _terrain_pullup_needed():
		_terrain_pullup()
		return
	var dist: float = Vector2(tgt.global_position.x - player.global_position.x, tgt.global_position.z - player.global_position.z).length()
	# Missiles before bombs: open every ground attack with the AGMs while
	# there are any left, even when the loadout already selected bombs.
	# Stay in AGM mode once selected for this target; do not cycle away
	# just because the lock is momentarily null (causes mode oscillation
	# every tick, preventing lock acquisition and firing).
	var agm_left: int = player.missiles.get("AGM-65D", 0)
	var was_agm := weapon_mode == "agm"
	if agm_left > 0 and weapon_mode != "agm":
		for i in 3:
			_cycle_weapon_mode()
			if weapon_mode == "agm":
				break
		# Entering AGM mode: start lock acquisition timeout
		if weapon_mode == "agm" and not was_agm:
			_ap_agm_lock_timeout = _sim_time + 15.0  # 15 seconds to acquire lock
	elif weapon_mode == "air" or (weapon_mode == "agm" and agm_left == 0):
		_cycle_weapon_mode()
	# AGM lock timeout: if no lock for 15 seconds, cycle to bombs
	if weapon_mode == "agm" and ground_lock == null and agm_left > 0 and _sim_time > _ap_agm_lock_timeout:
		_cycle_weapon_mode()
		_ap_agm_lock_timeout = 0.0
	# Reset timeout when lock is acquired
	if weapon_mode == "agm" and ground_lock != null:
		_ap_agm_lock_timeout = 0.0

	var fwd2 := Vector2(player.velocity.x, player.velocity.z)
	if fwd2.length() < 1.0:
		var bz: Vector3 = -player.global_transform.basis.z
		fwd2 = Vector2(bz.x, bz.z)
	fwd2 = fwd2.normalized()
	# P0.1 (@runtime): parked Aircraft targets have no center() method.
	# Use center() when present (GroundObject), else global_position.
	var aim: Vector3 = tgt.center() if tgt.has_method("center") else tgt.global_position
	var sp := next_bomb_spec() if weapon_mode == "bomb" else {}
	var bomb_run: bool = not sp.is_empty() and fwd2.length() > 0.5

	if bomb_run:
		# Fly at the computed release point, not at the target itself. Solving
		# the CCIP backwards with the current speed/altitude gives a point a
		# bomb dropped there will actually hit (the old code aimed at the
		# target, overflew it and then circled with the impact always behind).
		# P0.2 (lapimeno25.log: along < -1000 on 98.9% of bomb ticks, gate
		# |along|<60 hit 1/6156): the old solve iterated X/Z at the player's
		# current altitude and THEN clamped release.y to terrain+900, so the
		# flown release was higher than the solved one and every bomb
		# overshot. Fix: fix the release altitude FIRST (terrain-safe leg
		# altitude along the approach), seed with a ballistic throw estimate,
		# iterate X/Z at that fixed altitude to convergence.
		var tgt_g2: float = terrain.height_at(tgt.global_position.x, tgt.global_position.z) if terrain else tgt.global_position.y
		var rel_y: float = maxf(player.global_position.y - 250.0, tgt_g2 + 900.0)
		var h_agl: float = maxf(rel_y - tgt_g2, 100.0)
		var throw_est: float = maxf(player.speed(), 50.0) * sqrt(2.0 * h_agl / 9.81) * 0.75
		var est_rx: float = tgt.global_position.x - fwd2.x * throw_est
		var est_rz: float = tgt.global_position.z - fwd2.y * throw_est
		if terrain != null:
			# Terrain along the approach leg too: _clear_ground_aim below
			# would otherwise raise the aim above the solved altitude.
			for k in range(1, 7):
				var t00: float = float(k) / 7.0
				var lx: float = lerpf(player.global_position.x, est_rx, t00)
				var lz: float = lerpf(player.global_position.z, est_rz, t00)
				rel_y = maxf(rel_y, terrain.height_at(lx, lz) + 900.0)
		var release := Vector3(est_rx, rel_y, est_rz)
		for i in 8:
			var imp = Bomb.predict_impact(release, player.velocity, sp.drag, terrain)
			if imp == null:
				break
			var dx: float = tgt.global_position.x - imp.x
			var dz: float = tgt.global_position.z - imp.z
			release.x += dx
			release.z += dz
			if absf(dx) < 5.0 and absf(dz) < 5.0:
				break
		var ahead: float = Vector2(release.x - player.global_position.x,
			release.z - player.global_position.z).dot(fwd2)
		if ahead < -800.0 and not _ap_run_out:
			_ap_run_out = true
		if _ap_run_out:
			var away := Vector2(player.global_position.x - tgt.global_position.x,
				player.global_position.z - tgt.global_position.z).normalized()
			aim = Vector3(tgt.global_position.x + away.x * 4000.0,
				player.global_position.y + 600.0,
				tgt.global_position.z + away.y * 4000.0)
			if dist > 4000.0:
				_ap_run_out = false
		else:
			aim = release
	elif dist > 6000.0:
		# P0.1 (b): descend inbound to about 1500 m AGL instead of holding
		# cruise altitude. At 4000+ m AGL the 20-degree AGM cone and the
		# 10 km range leave no lock window at all; at ~1500 m AGL the
		# proven lock geometry (dist 9102 m) opens up. Never climb inbound.
		var tgt_g: float = terrain.height_at(tgt.global_position.x, tgt.global_position.z) if terrain else tgt.global_position.y
		aim.y = minf(player.global_position.y, tgt_g + 1500.0)
	# Just fired an AGM inside the site's envelope: break off upwards instead
	# of overflying the point defences.
	if weapon_mode == "agm" and player.missile_cooldown > 5.0 and dist < 4500.0:
		aim = tgt.global_position + Vector3.UP * 2500.0
	# Never dive straight at a nearby ground target: a 75-degree dive at
	# 400 m/s has no pull-out margin. Cap the descent to ~14 degrees.
	# P0.1 (a): with AGMs aboard, no lock yet and the target already inside
	# 6 km, the 14-degree cap keeps the target outside the 20-degree lock
	# cone for the whole pass (depression grows as the range closes).
	# Allow a ~31-degree terminal dive then; the terrain pull-up guard at
	# the top of _autopilot() still overrides, and _clear_ground_aim below
	# keeps the aim point 900 m above the terrain on the leg.
	var horiz: float = Vector2(aim.x - player.global_position.x, aim.z - player.global_position.z).length()
	var dive_cap: float = 0.25
	if weapon_mode == "agm" and ground_lock == null and agm_left > 0 and dist < 6000.0 and not bomb_run:
		dive_cap = 0.6
	if horiz > 1.0:
		aim.y = maxf(aim.y, player.global_position.y - horiz * dive_cap)
	# Lock lost close-in: do not keep diving at the point defences. Egress
	# up and away and re-enter for another pass (MISN-1B diag2: dist 171 m,
	# speed bleeding to ~120 m/s inside triple AA, hull 100 -> -2).
	# Hysteresis: without it the dist<1500 condition flips every tick and the
	# aircraft orbits at ~1.2 km inside the AA (diag3: dist 1146-1213 for the
	# whole endgame). Keep egressing until the lock returns or the target is
	# 3 km behind.
	if _ap_egress and (ground_lock != null or dist > 3000.0):
		_ap_egress = false
	if weapon_mode == "agm" and ground_lock == null and agm_left > 0 and dist < 1500.0 and not bomb_run:
		_ap_egress = true
	if _ap_egress:
		var away2 := Vector2(player.global_position.x - tgt.global_position.x,
			player.global_position.z - tgt.global_position.z).normalized()
		aim = Vector3(tgt.global_position.x + away2.x * 4000.0,
			player.global_position.y + 800.0,
			tgt.global_position.z + away2.y * 4000.0)
	# Cannon strafe: with no AGMs and no bombs left the gun is the only
	# weapon for the remaining ground targets. Aim at the target on the way
	# in; once it is behind, extend away instead of circling inside the AA.
	var no_ground_stores: bool = agm_left == 0 and next_bomb_spec().is_empty()
	if no_ground_stores \
			and Vector2(player.velocity.x, player.velocity.z).dot(
				Vector2(aim.x - player.global_position.x, aim.z - player.global_position.z)) < 0.0:
		var away3 := Vector2(player.global_position.x - tgt.global_position.x,
			player.global_position.z - tgt.global_position.z).normalized()
		aim = Vector3(tgt.global_position.x + away3.x * 4000.0,
			player.global_position.y + 800.0,
			tgt.global_position.z + away3.y * 4000.0)
	# A ground-attack aim can sit behind a ridge: sample the whole leg and
	# keep the steering point above the highest ground on the way there.
	aim = _clear_ground_aim(aim, 900.0)
	var floor_m: float = maxf(600.0, player.speed() * 2.5)
	player.steer_towards(aim, 0.6, floor_m)
	player.throttle = 1.0 if bomb_run else 0.9
	player.afterburner = bomb_run and player.speed() < 230.0
	if weapon_mode == "agm":
		_ap_debug = "agm dist=%.0f glock=%s cd=%.1f" % [dist, "yes" if ground_lock != null else "no", player.missile_cooldown]
		if ap_fire and ground_lock != null and player.missile_cooldown <= 0.0:
			player.missile_cooldown = 8.0
			_player_agm()
	if bomb_run:
		var impact = Bomb.predict_impact(player.global_position, player.velocity, sp.drag, terrain)
		if impact != null:
			var miss := Vector2(tgt.global_position.x - impact.x, tgt.global_position.z - impact.z)
			var along := miss.dot(fwd2)
			var cross: float = (miss - fwd2 * along).length()
			_ap_along = along
			_ap_debug = "dist=%.0f along=%.0f cross=%.0f" % [dist, along, cross]
			if ap_fire and absf(along) < 60.0 and cross < 60.0:
				_player_bomb()
				_ap_run_out = false
	# Cannon strafe (see the aim block above): fire inside 1.6 km when the
	# nose is on the target. The terrain pull-up guard runs at the top.
	if no_ground_stores and dist < 1600.0:
		_ap_debug = "gun dist=%.0f" % dist
		if ap_fire and player.can_fire():
			var to_t3: Vector3 = aim - player.global_position
			if to_t3.length() > 1.0 \
					and (-player.global_transform.basis.z).angle_to(to_t3.normalized()) < 0.06:
				player.consume_round(0.033)
				_fire(player)


func _nearest_live_ground_target():
	var nearest = null
	var nearest_distance := INF
	var nearest_suitable = null
	var nearest_suitable_distance := INF
	for target in targets:
		# P0.1 (@runtime): do not require center() here. Direct MISN-1C ground
		# targets are parked Aircraft nodes (no center method); requiring it
		# made every ground target invisible and _autopilot_ground() never
		# ran. _autopilot_ground() now uses global_position when center()
		# is absent. Transport/escort filtering below still applies.
		if not is_instance_valid(target) or not target.alive:
			continue
		# Älä kohdista kuljetuslentokoneita eikä saatettavia kohteita (MISN-1C: C-130)
		var model_name = target.get("model_name")
		if model_name != null:
			var is_transport := false
			for frag in TRANSPORT_MODELS:
				if String(model_name).begins_with(frag):
					is_transport = true
					break
			if is_transport:
				continue
		if target.get_meta("part_id", -1) in _escort_ids:
			continue
		# P0 (@runtime, E2/E3): same-side objects are never engaged. The ground
		# branch marks every object outside the home area as hostile+target
		# regardless of side, so the autopilot used to destroy friendly
		# buildings (E2: nbldg2 -> block 13 -> var0=1 -> "Mission failed").
		# Mirrors the team filter already used by _update_lock (line ~3835).
		var tteam = target.get("team")
		if tteam != null and int(tteam) == 1:
			continue
		var distance: float = target.global_position.distance_to(player.global_position)
		if distance < nearest_distance:
			nearest = target
			nearest_distance = distance
		# P0.1 (p01_instrumented.out): flying aircraft also sit in `targets`
		# and used to win this pick (tgt=MIRAGE inGO=false), so the ground
		# profile chased a flying jet it can never lock. Prefer targets the
		# AGM profile can actually engage: ground objects and parked jets.
		var suitable: bool = ground_objects.has(target) \
			or target.get("on_ground") == true or target.get("standby") == true
		if suitable and distance < nearest_suitable_distance:
			nearest_suitable = target
			nearest_suitable_distance = distance
	return nearest_suitable if nearest_suitable != null else nearest



## Raises a steering point above the highest terrain between the aircraft and
## the aim. The ground-attack autopilot used to dive into a ridge while leaving
## a target: its aim was clear, but the ground along the leg was not.
func _clear_ground_aim(aim: Vector3, margin: float) -> Vector3:
	if terrain == null:
		return aim
	var g: float = terrain.height_at(aim.x, aim.z)
	for i in range(1, 9):
		var q: Vector3 = player.global_position.lerp(aim, float(i) / 9.0)
		g = maxf(g, terrain.height_at(q.x, q.z))
	aim.y = maxf(aim.y, g + margin)
	return aim


## Navpoint jump: teleport to the next waypoint (the original SC behaviour).
func _jump_next_navpoint() -> void:
	if waypoints.is_empty():
		_say("No waypoints.", 2.0)
		return
	if nav_index + 1 >= waypoints.size() and nav_index >= waypoints.size():
		_say("Already at final waypoint.", 2.0)
		return
	var idx: int = minf(nav_index + 1, waypoints.size())
	if idx < waypoints.size():
		var wp: Dictionary = waypoints[idx]
		var g: float = terrain.height_at(wp.pos.x, wp.pos.z) if terrain else 0.0
		var pos: Vector3 = Vector3(wp.pos.x, maxf(wp.pos.y, g + 1500.0), wp.pos.z)
		player.global_position = pos
		player.velocity = (-player.global_transform.basis.z) * player.speed()
		nav_index = idx
		_say("Jumped to waypoint: %s" % wp.name, 3.0)
		# The original's navpoint jump cut to a flyby of the plane at the new spot.
		if rig != null:
			rig.start_flyby(4.0)
	else:
		nav_index = idx
		_say("Route complete.", 3.0)
	_check_mission()


## Waypoint autopilot: follow the mission route (waypoints from nav_plan).
## Wing Commander style: smooth banking turns, lead turns, altitude management.
func _autopilot_route_power() -> void:
	player.throttle = 1.0
	player.afterburner = player.speed() < 220.0
	player.brakes = false


func _autopilot_waypoint() -> void:
	if waypoints.is_empty() or nav_index >= waypoints.size():
		# Free flight or route done: cruise straight ahead, keep clear of the ground.
		var fwd: Vector3 = -player.global_transform.basis.z
		var ahead: Vector3 = player.global_position + fwd * 8000.0
		var g: float = terrain.height_at(ahead.x, ahead.z) if terrain else 0.0
		ahead.y = maxf(player.global_position.y, g + 1200.0)
		player.steer_towards(ahead, 0.4, 400.0)
		player.throttle = 0.8
		player.afterburner = false
		return

	var wp: Vector3 = waypoints[nav_index].pos
	var cruise := maxf(wp.y, terrain.height_at(wp.x, wp.z) + 900.0) if terrain else wp.y
	var target_pos := Vector3(wp.x, cruise, wp.z)
	var to: Vector3 = target_pos - player.global_position
	var dist_h: float = Vector2(to.x, to.z).length()

	# Lead turn: start turning before reaching waypoint (Wing Commander style)
	var turn_anticipation := 3000.0  # Start turning 3km before waypoint
	if dist_h < turn_anticipation and nav_index + 1 < waypoints.size():
		# Blend towards next waypoint for smooth turn
		var next_wp: Vector3 = waypoints[nav_index + 1].pos
		var next_cruise := maxf(next_wp.y, terrain.height_at(next_wp.x, next_wp.z) + 900.0) if terrain else next_wp.y
		var next_pos := Vector3(next_wp.x, next_cruise, next_wp.z)
		var blend := 1.0 - (dist_h / turn_anticipation)
		target_pos = target_pos.lerp(next_pos, blend * 0.5)
		cruise = lerpf(cruise, next_cruise, blend * 0.5)
		target_pos.y = cruise

	# If close to waypoint horizontally, the single advance point is
	# _update_nav(); the waypoint autopilot only aims at the current one.
	target_pos = _clear_ground_aim(target_pos, 900.0)
	player.steer_towards(target_pos, 0.55, 300.0, AUTOPILOT_ROUTE_BANK_LIMIT, 0.0, 0.0)
	_autopilot_route_power()


## Direct pitch-rate vertical-speed command: rotate the nose until the
## wanted vertical speed is met; used by the landing autopilot phases,
## since the FBW stick cannot command a deeper than trim-default sink.
##
## `k` is the gain on the FLIGHT-PATH ANGLE error (1/s). The old law used
## k on the vertical-speed error (0.08 per m/s = ~13/s in path angle at
## 160 m/s); with the ~1.5 s lag from pitch to flight path that loop had a
## damping ratio of ~0.1 and slammed between +-0.42 rad/s on every approach
## that did not start on the slope (vs -35 .. +13 m/s, crash short of the
## runway in every full MISN-1A flight). k ~0.8 gives a damping ratio ~0.5.
func _ap_vs_pitch(vs_cmd: float, k := 0.8, lmt := 0.3) -> void:
	var v: float = maxf(player.speed(), 50.0)
	var gamma: float = asin(clampf(player.velocity.y / v, -1.0, 1.0))
	var gamma_c: float = asin(clampf(vs_cmd / v, -0.5, 0.5))
	var rate: float = clampf((gamma_c - gamma) * k, -lmt, lmt)
	player.pitch_rate_override = rate
	_ap_pr_cmd = rate
	player.controls.x = 0.0


## Landing autopilot helper: level-bank turn towards `target` (horizontal)
## while a vertical-speed controller holds altitude `alt`, and a throttle /
## speed-brake controller holds `spd` m/s. Stable for targets behind the plane.
func _ap_level_to(target: Vector3, alt: float, max_bank: float, spd: float) -> void:
	player.steer_heading(target, max_bank)
	var vs_cmd: float = clampf((alt - player.global_position.y) / 10.0, -25.0, 20.0)
	_ap_vs_pitch(vs_cmd, 0.8, 0.3)
	var spd_err: float = spd - player.speed()
	player.throttle = clampf(0.55 + spd_err * 0.02, 0.15, 1.0)
	player.afterburner = spd_err > 40.0
	player.brakes = spd_err < -40.0


## Speed hold with the throttle/brakes pair: the FBW stick only shapes the
## descent; thrust manages the approach speed (a real ILS pairing).
func _ap_autothrottle(spd: float) -> void:
	var err: float = spd - player.speed()
	player.throttle = clampf(player.throttle + err * 0.01, 0.03, 0.9)
	player.brakes = player.speed() > spd + 10.0


## Landing autopilot: approach and land at home runway.
## Phases: far approach -> glide intercept (3°) -> short final on centerline
## -> flare over the threshold -> rollout -> mission end.
## Vertical-speed hold through the fly-by-wire stick: the FBW stick commands
## load factor and its neutral trim already holds the flight path (bank and
## climb compensation), so a load-factor delta reaches the wanted vertical
## speed. `tc` is the catch-up time constant in seconds.
func _ap_vs_hold(vs_cmd: float, tc := 2.0) -> void:
	var vs_err: float = vs_cmd - player.velocity.y
	var dn: float = vs_err / (9.81 * tc)
	# stick >= 0: n = neutral + stick*(max_g - neutral); stick < 0: push maps
	# stick*(neutral + 3). With neutral ~ 1 in level flight: denom 8.0 / 4.0.
	var denom: float = (player.max_g - 1.0) if dn >= 0.0 else 4.0
	player.controls.x = clampf(dn / denom, -1.0, 1.0)


## Defensive break against an incoming missile: beam it (fly perpendicular
## to its line of sight), dive for energy and dump countermeasures. The aim
## keeps terrain clearance so the evade never flies into a hill.
func _autopilot_evade() -> void:
	var m = null
	for cand in player.incoming:
		if is_instance_valid(cand) and cand.get("alive") != false:
			m = cand
			break
	if m == null:
		return
	var to_m: Vector3 = m.global_position - player.global_position
	var mdist: float = to_m.length()
	# Beam relative to the MISSILE's path, not the bearing to it: the seeker
	# has to turn hardest when the line-of-sight rotates across its velocity
	# vector (improved evasion, user decision 2026-12-20).
	var mvel: Vector3 = m.get("velocity") if m.get("velocity") != null else to_m
	var beam: Vector3 = mvel.cross(Vector3.UP)
	if beam.length() < 1.0:
		beam = to_m.cross(Vector3.UP)
	if beam.length() < 1.0:
		beam = player.global_transform.basis.x
	beam = beam.normalized()
	# Turn to the side the aircraft already leans to - less bank to reverse.
	if beam.dot(player.global_transform.basis.x) < 0.0:
		beam = -beam
	var aim: Vector3 = player.global_position + beam * 3000.0
	if terrain:
		# Close-in: drop under the missile's lead while staying above the
		# terrain; far out: keep the altitude but never dive into a hill.
		var floor_y: float = terrain.height_at(aim.x, aim.z) + (600.0 if mdist < 2500.0 else 800.0)
		if mdist < 2500.0:
			aim.y = maxf(floor_y, player.global_position.y - 300.0)
		else:
			aim.y = maxf(floor_y, player.global_position.y - 150.0)
	player.steer_towards(aim, 0.8, 350.0, AUTOPILOT_COMBAT_BANK_LIMIT)
	player.throttle = 1.0
	player.afterburner = true
	# A decoy can only blind a seeker that is close enough to see it
	# (Missile.offer_decoy: 2600 m), so do not spend the 30 rounds from
	# long range - the beam turn is what defeats a far missile.
	if mdist < 3000.0:
		_drop_countermeasure(player)
	_ap_debug = "evade mdist=%.0f cm=%d" % [to_m.length(), player.countermeasures]


func _autopilot_land() -> void:
	if home_runway == null and not (player.land_at is Vector3):
		_say("No home runway found", 3.0)
		autopilot_land = false
		return
	# On the ground: roll out. Done BEFORE landing_info() because that draws
	# no runway box past touchdown (landing_info returns empty) - aborting
	# here bounced the plane back into the air right after contact.
	if player.on_ground:
		player.throttle = 0.0
		player.brakes = true
		player.controls = Vector3(0.0, 0.0, 0.0)
		if player.speed() < 5.0:
			_say("Landed successfully", 3.0)
			autopilot_land = false
			_end_mission("landed")
		return
	if not _ap_departure_checked:
		_ap_departure_checked = true
		var home_center: Vector3 = _home_runway_center() if home_runway != null else player.land_at
		var home_distance: float = Vector2(home_center.x - player.global_position.x,
			home_center.z - player.global_position.z).length()
		var departure_agl: float = player.global_position.y - terrain.height_at(player.global_position.x, player.global_position.z)
		if player.land_at is Vector3 and home_distance < 2500.0 and player.speed() < 100.0 and departure_agl < 400.0:
			var departure_direction := Vector3(player.velocity.x, 0.0, player.velocity.z)
			if departure_direction.length() < 10.0:
				departure_direction = -player.global_transform.basis.z
				departure_direction.y = 0.0
			departure_direction = departure_direction.normalized()
			_ap_departure_target = player.global_position + departure_direction * A2_DEPARTURE_DISTANCE
			_ap_departure_active = true
	if _ap_departure_active:
		var departure_ground: float = terrain.height_at(player.global_position.x, player.global_position.z)
		var departure_center: Vector3 = _home_runway_center() if home_runway != null else player.land_at
		var departure_alt: float = maxf(departure_center.y + 1200.0, departure_ground + 900.0)
		var active_agl: float = player.global_position.y - departure_ground
		var departure_distance: float = Vector2(_ap_departure_target.x - player.global_position.x,
			_ap_departure_target.z - player.global_position.z).length()
		if departure_distance < 1000.0 and active_agl > 900.0 and player.speed() > 150.0:
			_ap_departure_active = false
			player._behind_dir = 0
		else:
			player.steer_heading(Vector3(_ap_departure_target.x, departure_alt, _ap_departure_target.z), 0.65)
			_ap_vs_hold(clampf((departure_alt - player.global_position.y) / 8.0, -10.0, 18.0))
			player.throttle = 1.0
			player.afterburner = player.speed() < 220.0
			player.brakes = false
			_ap_debug = "land departure d=%.0f agl=%.0f alt=%.0f spd=%.0f" % [
				departure_distance, active_agl, departure_alt, player.speed()]
			return
	var info := landing_info()
	if info.is_empty():
		if mission == null or not player.alive:
			_say("Landing data unavailable", 3.0)
			autopilot_land = false
			return
		# Out of the 20 km approach zone: head for the base at a safe height.
		if _terrain_pullup_needed():
			_terrain_pullup()
			return
		var home: Vector3 = _home_runway_center()
		var alt: float = maxf(home.y + 1200.0, terrain.height_at(player.global_position.x, player.global_position.z) + 900.0)
		_ap_level_to(home, alt, 0.8, 180.0)
		_ap_debug = "land enroute d=%.0f" % player.global_position.distance_to(_home_runway_center())
		return
	var threshold: Vector3 = info.threshold
	var corners: Array[Vector3] = info.corners
	var center: Vector3 = (corners[0] + corners[2]) * 0.5
	var dir: Vector3 = (center - threshold).normalized()
	var side: Vector3 = dir.cross(Vector3.UP).normalized()
	var runway_half: float = float(info.get("runway_half", 0.0))
	var runway_width: float = float(info.get("runway_width", 0.0))
	# Lateral offset shrinks on final: 60 m out wide, dead center inside 1.5 km.
	var lat_m: float = clampf((Vector2(threshold.x, threshold.z).distance_to(
		Vector2(player.global_position.x, player.global_position.z)) - 1500.0) / 6500.0, 0.0, 1.0) * 60.0

	# Level-bank tracking + direct pitch-rate control: the fly-by-wire stick
	# clamps into the trim equilibrium and cannot deepen the descent below
	# ~-3 m/s, so the pitch rate is commanded straight (the stick is zeroed
	# to keep steer_heading's roll in charge of the turn).
	var to_thresh: Vector3 = threshold - player.global_position
	var dist_2d: float = Vector2(to_thresh.x, to_thresh.z).length()
	var along: float = (player.global_position - threshold).dot(dir)
	var approach_distance: float = maxf(0.0, -along)
	var agl: float = player.global_position.y - terrain.height_at(player.global_position.x, player.global_position.z)
	var target_agl: float = GLIDE_TCH + tan(deg_to_rad(GLIDE_SLOPE)) * approach_distance
	# Terminal guidance targets the mission landing SPOT when it lies on the
	# runway; otherwise it falls back to the runway centre.
	var overrun: Vector3 = _landing_target(center, dir, side, runway_half, runway_width)
	# Never aim past the touchdown zone: a far aim point (runway end / distant
	# SPOT) pulled the flare kilometres down the strip (1A 2026-12-15: touch
	# ~3.3 km past a 702 m runway, rollout along=4588).
	if (overrun - threshold).dot(dir) > 300.0:
		overrun = threshold + dir * 300.0
	# Power-the-glide controller: below the glideslope add power, above it cut
	# power. Keeps the 3-degree interception stable: the flight model's
	# throttle/trim equilibrium has a sinking bias, and the old point-steering
	# flip-flopped between climb and dive (phugoid).
	# One datum: the glide slope is a line above the THRESHOLD, so the error is
	# measured from the threshold height, not from the ground under the plane.
	# (With the local AGL, terrain 60-200 m below the field on the MISN-1A
	# approach read as "high" -> dive, then rising ground read as "low".)
	# The local ground only acts as a safety floor (terrain_floor below).
	var h: float = player.global_position.y - threshold.y
	var gs_err: float = h - target_agl
	# One-shot measurement at the threshold crossing: the height there decides
	# whether a runway overshoot is an approach problem or a flare problem.
	if along >= 0.0 and not _thr_cross_logged:
		_thr_cross_logged = true
		var spot_s := "none"
		if player.land_at is Vector3:
			spot_s = "(%.0f,%.0f,%.0f)" % [player.land_at.x, player.land_at.y, player.land_at.z]
		print("THRESHOLD CROSS agl=%.1f h=%.1f gs_err=%.1f spd=%.0f thr=(%.0f,%.0f,%.0f) ctr=(%.0f,%.0f,%.0f) spot=%s" % [
			agl, h, gs_err, player.speed(), threshold.x, threshold.y, threshold.z,
			center.x, center.y, center.z, spot_s])
	var terrain_floor: float = minf(target_agl, 40.0 + approach_distance * 0.02)
	var glide_power: float = clampf(0.55 + 0.4 * clampf(-gs_err / 150.0, -0.35, 1.0), 0.2, 0.95)
	var script_land_distance := -1.0
	if player.land_at is Vector3:
		script_land_distance = Vector2(player.land_at.x - player.global_position.x,
			player.land_at.z - player.global_position.z).length()
	var player_action: Dictionary = _actions.get(_player_key, {})
	var player_action_op: int = int(player_action.get("op", -1))
	var player_action_arg: int = int(player_action.get("arg", -1))
	var landing_runway_name: String = home_runway.display_name if home_runway != null else "A2 SPOT"
	_ap_debug = "land d=%.0f h=%.0f agl=%.0f tgt=%.0f pw=%.2f spd=%.0f spot=%.0f runway=%s vmkey=%d vmop=%02x vmarg=%d cs=%.2f pr=%.2f pit=%.2f vs=%.1f gr=%s takeoff=%s taxi=%s autoland=%s auto=%s" % [
		dist_2d, h, agl, target_agl, glide_power, player.speed(), script_land_distance,
		landing_runway_name, _player_key, player_action_op, player_action_arg,
		player.controls.x, _ap_pr_cmd,
		player.global_transform.basis.get_euler().x,
		player.velocity.y, str(player.on_ground), str(player.takeoff), str(player.taxi_to),
		str(autopilot_land), str(autopilot)]

	# Phase 1: Far approach (> 7.5 km): line up 120 m above the glide slope
	# (the original "come in high" briefing) so the descent is steady and the
	# terrain hills are cleared.
	player.brakes = false
	# Along-track position: < 0 on the approach side, > 0 past the threshold.
	# Lateral offset from the extended centreline and the approach cone the
	# final phases need: outside it the plane goes back to phase 1, which
	# joins the line 6.5+ km out (a plane 1 km off the line at the threshold
	# used to "commit" and dive into the ground beside the runway).
	var lat: float = (player.global_position - threshold).dot(side)
	var on_cone: bool = absf(lat) < 300.0 + absf(along) * 0.12
	_ap_debug += " along=%.0f lat=%.0f" % [along, lat]
	var closing: bool = Vector2(player.velocity.x, player.velocity.z).dot(Vector2(to_thresh.x, to_thresh.z)) > 0.0
	var overflown: bool = along > 2600.0 and agl > 160.0
	# Missed approach: too high or too low on final, flown past the threshold,
	# or heading away inside the final-approach zone. Fly out and re-enter.
	var goaround_reasons: Array[String] = []
	if not _ap_goaround and not player.on_ground:
		if overflown:
			goaround_reasons.append("overflown")
		elif dist_2d <= 7500.0 and on_cone:
			var too_high_limit: float = 500.0 + approach_distance * 0.05
			var too_high: bool = approach_distance < 4000.0 and gs_err > too_high_limit
			var too_low_limit: float = maxf(500.0, target_agl * 0.75)
			var too_low: bool = approach_distance > 1200.0 and gs_err < -too_low_limit
			var leaving: bool = along > -2500.0 and along < 0.0 and dist_2d > 1500.0 and not closing
			var wrong_way: bool = along > -2500.0 and Vector2(player.velocity.x, player.velocity.z).dot(Vector2(dir.x, dir.z)) < 0.0
			if too_high:
				goaround_reasons.append("too_high %.0f>%.0f" % [gs_err, too_high_limit])
			if too_low:
				goaround_reasons.append("too_low %.0f<%.0f" % [gs_err, -too_low_limit])
			if leaving:
				goaround_reasons.append("leaving")
			if wrong_way:
				goaround_reasons.append("wrong_way")
	if not goaround_reasons.is_empty():
		# The clock keeps running across re-latches: releasing and re-latching
		# must not postpone the clean-final reset forever.
		if _ap_goaround_started == 0.0:
			_ap_goaround_started = _sim_time
		_ap_goaround = true
		_ap_goaround_reason = ",".join(goaround_reasons)
		player._behind_dir = 0
		_say("Go around.", 3.0)
	# Clear only beyond the 7.5 km gate zone on the approach side: the turn
	# back onto the line then happens in phase 1, which has no gates.
	# (Clearing at 6.5 km re-armed the "leaving" gate at once and the plane
	# looped the pattern until the timeout.)
	# The lateral gate alone could deadlock: a plane re-entering 3 km off the
	# line converges ~12 m/s sideways, so at 8.5 km it was still 2.5 km out and
	# the go-around never cleared (observed on a campaign return). After a
	# grace period the lateral gate is dropped - phase 1 joins from anywhere.
	var goaround_grace: bool = _sim_time - _ap_goaround_started > 90.0
	if _ap_goaround and along < -8500.0 and (absf(lat) < 1500.0 or goaround_grace):
		_ap_goaround = false
		_ap_goaround_reason = ""
		player._behind_dir = 0
	# A go-around that cannot converge (the return join comes from an
	# arbitrary position, e.g. from behind the field) is abandoned after two
	# minutes: reset onto a clean final, like the original's fast-forward when
	# the landing autopilot is engaged with bad geometry. The route state is
	# kept so the mission script is unaffected.
	if _ap_goaround and _sim_time - _ap_goaround_started > 120.0:
		var saved_nav: int = nav_index
		_setup_approach()
		nav_index = saved_nav
		_ap_goaround = false
		_ap_goaround_reason = ""
		player._behind_dir = 0
		# A fresh two-minute window for the new approach attempt.
		_ap_goaround_started = _sim_time
		_say("Re-joining the approach.", 2.0)
		return
	if dist_2d > 7500.0 or _ap_goaround or not on_cone:
		# Terrain first: the approach line can run below hills between the
		# plane and the base.
		if _terrain_pullup_needed():
			_terrain_pullup()
			return
		var approach_pos: Vector3
		var alt: float
		var ground_here: float = terrain.height_at(player.global_position.x, player.global_position.z)
		if _ap_goaround:
			# Out to a point 9 km down the approach line, 700 m above the
			# field (released at 8.5 km, see above).
			approach_pos = threshold - dir * 9000.0
			# At the glide slope's height at the release point (+80 m), so the
			# plane comes back onto the line instead of 200-350 m above it
			# (the old fixed 700 m re-triggered "too high" -> endless loops).
			alt = maxf(threshold.y + GLIDE_TCH + tan(deg_to_rad(GLIDE_SLOPE)) * 9000.0 + 80.0, ground_here + 300.0)
		else:
			# Aim 3 km ahead along the extended centreline (towards the field):
			# aiming at the abeam point (same distance) puts the target right
			# under the plane once it is on the line, and the turn then
			# circles forever (dive-zoom-stall loop, never lands).
			# Follow a point 3.5 km ahead along the extended centreline. A fixed
			# pre-threshold point falls behind and makes the aircraft orbit it.
			var aim_along: float = along + 3500.0
			approach_pos = threshold + dir * aim_along
			# On the glide slope at the plane's own distance (+40 m), so phase 2
			# starts on the slope. The terrain pull-up above handles hills; a
			# fixed 300 m local floor kept near-final off-cone intercepts too high.
			alt = maxf(threshold.y + target_agl + 40.0, ground_here + 80.0)
		# Level-bank turn + vertical-speed hold: point-steering (steer_towards)
		# banks 77 deg and zooms at a target behind the plane (stall loops).
		var aim_delta: Vector3 = approach_pos - player.global_position
		var aim_local: Vector3 = player.global_transform.basis.transposed() * Vector3(aim_delta.x, 0.0, aim_delta.z).normalized()
		var aim_bearing: float = rad_to_deg(atan2(aim_local.x, -aim_local.z))
		_ap_level_to(approach_pos, alt, 1.0471975512, 170.0)
		var track: Vector3 = Vector3(player.velocity.x, 0.0, player.velocity.z)
		var track_bearing := 0.0
		if track.length() > 0.1:
			var track_local: Vector3 = player.global_transform.basis.transposed() * track.normalized()
			track_bearing = rad_to_deg(atan2(track_local.x, -track_local.z))
		var bank: float = rad_to_deg(-player.global_transform.basis.get_euler().z)
		_ap_debug += " ga=%s(%s) cone=%s aim=%.0f bearing=%.0f altcmd=%.0f bank=%.0f roll=%.2f track=%.0f turn=%d" % [
			_ap_goaround, _ap_goaround_reason, on_cone, aim_delta.length(), aim_bearing, alt,
			bank, player.controls.y, track_bearing, player._behind_dir]
		return
	# Phase 2: Final approach (3-7.5 km): dead-centre line with the
	# vertical-speed controller (a stable glide hand-off; the point-steering
	# variant oscillated between climb and dive). Pitch is driven through the
	# fly-by-wire stick (load factor): its neutral-trim automatically holds
	# the flight path even banked, so no manual bank compensation needed.
	# Phases are gated by the distance ALONG the centreline, and the lateral
	# steering pursues a point on the centreline ahead of the plane: steering
	# at the runway centre let a plane that came out of the pattern turn
	# a few hundred metres off the line cross the threshold abeam (never
	# inside 500 m of it, so no touchdown) and go around for ever.
	if along < -3000.0:
		player.steer_heading(threshold + dir * (along + 2500.0), 0.8)
		# Nominal glide sink (-v sin 3 deg, ~8 m/s at 150 m/s) plus a
		# correction: below the slope (gs_err < 0) -> sink less.
		# A large glide error needs a steep descent early: with the old -10 m/s
		# cap the aircraft reached the threshold ~950 m high at 400 m/s
		# (measured 2026-12-15) and then floated kilometres past a 702 m runway.
		var vs_cmd: float = -player.speed() * sin(deg_to_rad(GLIDE_SLOPE)) + clampf(-gs_err / 12.0, -25.0 if agl > 300.0 else -10.0, 7.0)
		if agl < terrain_floor:
			vs_cmd = maxf(vs_cmd, (terrain_floor - agl) * 0.5)
		_ap_vs_pitch(vs_cmd, 0.8, 0.3)
		_ap_autothrottle(120.0)   # bleed to the short-final speed
		player.afterburner = false
		return
	# Phase 3: Short final (1.5-3 km): dead center on the glide slope, slowing
	# for the touchdown speed. A touch at ~144 m/s rolled ~1.6 km past a 702 m
	# runway (measured 2026-12-15: along=2754), so the flare-entry speed is the
	# real problem, not the brakes. Target ~95 m/s (~1.5 x stall): the
	# touchdown then needs only ~0.5-0.7 km of roll-out. The speed bleeds under
	# the autothrottle; brakes bite only on a real overspeed (+10 m/s).
	if along < -1500.0:
		player.steer_heading(threshold + dir * (along + 1500.0), 0.35)
		var vs_cmd2: float = -player.speed() * sin(deg_to_rad(GLIDE_SLOPE)) + clampf(-gs_err / 8.0, -20.0 if agl > 300.0 else -8.0, 5.0)   # above the slope -> sink more
		if agl < terrain_floor:
			vs_cmd2 = maxf(vs_cmd2, (terrain_floor - agl) * 0.5)
		_ap_vs_pitch(vs_cmd2, 0.8, 0.3)
		_ap_autothrottle(95.0)   # flare entry: sets the touchdown speed (idle in the flare)
		player.afterburner = false
		return
	# Terminal commit begins 1.5 km out so the aircraft can arrest sink before
	# crossing the threshold, then follows the overrun line to touchdown.
	# and touch down. Widened from 60 m so a slightly high short final still
	# lands on the strip instead of floating past it into a go-around.
	# (The old "or below the slope by 25 m" clause committed a low plane early
	# and pushed it down harder - into the ground short of the runway.)
	if along > -1500.0:
		player.steer_heading(overrun, 0.15)
		var sink: float
		if gs_err > 100.0 and agl > 60.0:
			var catch_vs: float = -player.speed() * sin(deg_to_rad(GLIDE_SLOPE)) + clampf(-gs_err / 8.0, -8.0, 5.0)
			sink = clampf(-catch_vs, 6.0, 10.0)
		elif gs_err < -100.0:
			sink = clampf((agl - 2.5) * 0.05 + 0.9, 1.2, 3.0)
		else:
			# Cap below the 7 m/s soft-landing limit but steep enough to put
			# the aircraft down inside the touchdown zone.
			sink = clampf((agl - 2.5) * 0.35 + 0.9, 1.2, 6.0)
		var spot_target_offset := overrun.distance_to(player.land_at) if player.land_at is Vector3 else -1.0
		_ap_debug += " flare_sink=%.1f target_offset=%.1f spot_target=%.1f" % [
			sink, overrun.distance_to(center), spot_target_offset]
		_ap_vs_pitch(-sink, 1.5, 0.35)
		player.throttle = 0.04
		# Speedbrakes stay on through the flare until the touchdown speed:
		# idle drag alone equilibrated at ~144 m/s (measured 2026-12-15) and
		# the 702 m runway cannot absorb that roll-out.
		player.brakes = player.speed() > 100.0
		player.afterburner = false
		return

	# Phase 4: over the runway (0-500 m): glide to the overrun point.
	if agl > 25.0:
		player.steer_heading(overrun, 0.2)
		var vs_cmd3: float = clampf((5.0 - agl) / 12.0, -3.0, 2.0)
		_ap_vs_pitch(vs_cmd3, 0.8, 0.3)
		_ap_autothrottle(85.0)
		player.afterburner = false
		return

	# Phase 6: On ground - rollout (handled at the top of this function)

	# Fallback: just aim for threshold
	player.steer_towards(threshold, 0.5, 200.0)
	player.throttle = 0.3
	player.afterburner = false


func _fire(shooter, spread_rad := 0.002) -> void:
	if shooter == player:
		stats.shots += 1
	var b: Basis = shooter.global_transform.basis
	var muzzle: Vector3 = shooter.global_position - b.z * 6.0 + b.x * 0.9
	var spread := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0.0) * spread_rad
	var dir := (-b.z + b * spread).normalized()
	_bullets.append({"pos": muzzle, "vel": shooter.velocity + dir * BULLET_SPEED, "life": BULLET_LIFE,
		"owner": shooter, "damage": 12.0, "air_only": false})


# --- combat ------------------------------------------------------------------

## Enemy fighters: patrol until the player is within DETECT_RANGE, then lead
## pursuit with guns and missiles; break and drop countermeasures when shot at.
func _enemy_ai() -> void:
	# Allied fighters (the wingman) run the same combat logic: before this
	# they never fired a shot, so the MiG ordered to attack Stern always won.
	var fighters: Array = enemies.duplicate()
	for a in allies:
		if a.alive and not a.on_ground and not _is_transport(a):
			fighters.append(a)
	for e in fighters:
		if not e.alive:
			continue
		# A raider holding its briefing position (standby) is not in the fight
		# yet - the scenario block activates it. Letting it shoot first made a
		# contact fire a missile before its scene ever ran.
		if e.standby:
			continue
		e.evading = not e.incoming.is_empty()
		if e.evading and e.cm_cooldown <= 0.0 and e.countermeasures > 0 and randf() < 0.05:
			_drop_countermeasure(e)

		# Build list of valid hostile targets using team-based IFF. Enemies
		# still holding their briefing position (standby) are not engaged.
		var potential_targets: Array = []
		for c in [player] + allies + enemies:
			if c != e and c.alive and not c.on_ground and not c.standby and e.is_hostile_to(c):
				potential_targets.append(c)
		var engage_range: float = DETECT_RANGE if e.team != 1 else ALLY_ENGAGE_RANGE

		var tgt = null
		if e.scripted and not e.attack_ids.is_empty():
			# Scripted target: only attack if it's hostile
			for id in e.attack_ids:
				var ti: int = mission.part_index(id) if mission != null else -1
				if ti >= 0 and _part_nodes.has(ti) and is_instance_valid(_part_nodes[ti]) and _part_nodes[ti].alive \
						and _part_nodes[ti].get("velocity") != null:
					var candidate = _part_nodes[ti]
					if e.is_hostile_to(candidate):
						tgt = candidate
						break
		else:
			# Free hunt: pick nearest hostile target
			var best_dist := 1e9
			for pt in potential_targets:
				var d: float = pt.global_position.distance_to(e.global_position)
				if d < best_dist:
					best_dist = d
					tgt = pt

		if tgt == null or not tgt.alive or tgt.on_ground:
			e.attack_point = null
			continue
		var to: Vector3 = tgt.global_position - e.global_position
		var dist: float = to.length()
		if dist > engage_range:
			e.attack_point = null
			continue
		e.attack_point = tgt.global_position + tgt.velocity * clampf(dist / 900.0, 0.0, 2.5)
		var fwd: Vector3 = -e.global_transform.basis.z
		var ang := fwd.angle_to(to / maxf(dist, 1.0))

		# Cannon: prefer the gun when in envelope (do not spam missiles at close range).
		var gun_env := dist < 1400.0 and ang < 0.18
		if gun_env and e.can_fire():
			var now := _sim_time
			if e.get_meta("gun_burst_until", 0.0) <= now:
				if randf() < 0.35:
					e.set_meta("gun_burst_until", now + randf_range(0.18, 0.55))
					Sfx.play_at("gun", e.global_position, -2.0)
			if e.get_meta("gun_burst_until", 0.0) > now:
				e.consume_round(0.06)
				_fire(e, 0.01)

		# Missiles: only when outside a good gun shot and the target is in the seeker cone.
		if not gun_env and e.missile_cooldown <= 0.0 and ang < 0.35 and dist > 1200.0:
			for name in e.missiles:
				if Weapons.mode_of(name) == "air" and e.missiles[name] > 0 and dist < Weapons.missile(name).range:
					_launch_missile(e, name, tgt)
					e.missiles[name] -= 1
					e.missile_cooldown = randf_range(10.0, 18.0)
					break



func _is_transport(a) -> bool:
	return _is_transport_model(str(a.get_meta("part_model", a.model_name)))


func _is_transport_model(model: String) -> bool:
	var m: String = model.to_upper()
	for t in TRANSPORT_MODELS:
		if m.contains(t):
			return true
	return false


## AA guns fire leading flak bursts; SAM sites launch guided missiles. Both need
## line of sight over the terrain and the target inside range and ceiling.
func _air_defences(dt: float) -> void:
	# Aircraft a site may engage. The SITE's team decides (2026-12-15: the old
	# test used the PLAYER's team, which was never set (0 = neutral), so an
	# own-side ZSU-23 shot the player down in MISN-13B).
	var hostile_aircraft: Array = []
	if player.alive and not player.on_ground:
		hostile_aircraft.append(player)
	for a in allies:
		if a.alive and not a.on_ground:
			hostile_aircraft.append(a)

	for o in aa_sites:
		if not o.alive or not o.hostile:
			continue
		o.cooldown -= dt
		if o.cooldown > 0.0:
			continue
		var muzzle: Vector3 = o.center() + Vector3.UP * 3.0
		
		# Find best target among hostile aircraft
		var best_target = null
		var best_dist := 1e9
		for target in hostile_aircraft:
			if target.team == o.team:
				continue  # same side as the site: never a target
			var muzzle_to_target: Vector3 = target.global_position - muzzle
			var dist: float = muzzle_to_target.length()
			if dist < best_dist and dist <= o.weapon.range and muzzle_to_target.y <= o.weapon.ceiling and _line_of_sight(muzzle, target.global_position):
				best_dist = dist
				best_target = target
		
		if best_target == null:
			o.cooldown = 0.5
			continue
		
		var to: Vector3 = best_target.global_position - muzzle
		var dist: float = to.length()
		
		if o.weapon.missile:
			if o.ammo <= 0:
				continue
			o.ammo -= 1
			o.cooldown = randf_range(10.0, 16.0)
			_launch_missile(o, o.weapon.name, best_target)
		else:
			o.cooldown = 0.11
			var speed := 900.0
			var lead: Vector3 = best_target.global_position + best_target.velocity * (dist / speed)
			var dir := (lead - muzzle).normalized()
			var jitter := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.012
			_bullets.append({"pos": muzzle, "vel": (dir + jitter).normalized() * speed,
				"life": dist / speed + 0.6, "owner": o, "damage": 6.0, "air_only": true})


func _line_of_sight(a: Vector3, b: Vector3) -> bool:
	if terrain == null:
		return true
	for i in range(1, 12):
		var p := a.lerp(b, i / 12.0)
		if terrain.height_at(p.x, p.z) > p.y:
			return false
	return true


func _launch_missile(shooter: Node3D, name: String, target: Node3D) -> void:
	var m = Missile.new()
	var from: Vector3
	var dir: Vector3
	var vel := Vector3.ZERO
	if shooter.get("velocity") != null:
		var b: Basis = shooter.global_transform.basis
		from = shooter.global_position - b.y * 1.5
		dir = -b.z
		vel = shooter.velocity
	else:
		from = shooter.center() + Vector3.UP * 4.0
		dir = ((target.global_position - from).normalized() + Vector3.UP * 0.5).normalized()
	if shooter == player:
		stats.missiles += 1
	Sfx.play_at("missile_launch", shooter.global_position, 2.0 if shooter == player else 0.0)
	m.setup(name, _missile_mesh(name), from, dir, vel, spec(name))
	m.target = target
	m.shooter = shooter
	m.arcade = shooter == player and Settings.is_arcade()
	m.detonated.connect(_on_missile_detonated)
	add_child(m)
	missiles_in_flight.append(m)
	target.incoming.append(m)
	if shooter == player and cockpit_windows != null:
		cockpit_windows.show_missile(m, target, Weapons.label(name))
		cockpit_windows.show_target(target, Weapons.label(name))
	if target == player and shooter != player and cockpit_windows != null and is_instance_valid(shooter):
		cockpit_windows.show_target(shooter, "INCOMING " + Weapons.label(name))
	if target == player:
		_say("MISSILE WARNING - %s! Countermeasures: F" % Weapons.missile(name).label, 3.0)
		radio_call(_wingman_actor(), 17, 15.0, true)          # watch it, missile on you
	elif allies.has(target):
		radio_call(_actor(target), 17, 15.0, true)


## Weapon parameters with the original WDAT damage / blast radius and the
## DYNM missile max speed applied when the object data provides them.
func spec(name: String) -> Dictionary:
	if not _specs.has(name):
		var base: Dictionary = Weapons.BOMBS[name] if Weapons.is_bomb(name) else Weapons.missile(name)
		var model = SCData.model(base.model)
		var s0: Dictionary = Weapons.apply_wdat(base, model) if base.get("ground", Weapons.is_bomb(name)) else base
		if not Weapons.is_bomb(name):
			s0 = Weapons.apply_dmiss(s0, model)
		_specs[name] = s0
	return _specs[name]


func _on_missile_detonated(m, hit: bool) -> void:
	if m.spec.has("blast"):
		_blast(m.global_position, m.spec.damage, m.spec.blast, m.target if hit else null, m.shooter)


## Splash damage with linear falloff to ground objects and aircraft.
func _blast(pos: Vector3, damage: float, radius: float, exclude = null, cause = null) -> void:
	Sfx.play_at("explosion_big" if radius > 15.0 else "explosion_small", pos, 4.0)
	var fx := Effects.explosion(clampf(radius * 0.35, 4.0, 25.0))
	add_child(fx)
	fx.global_position = pos
	for o in ground_objects:
		if o == exclude or not o.alive or not (o.hittable or o.blast_only):
			continue
		var d: float = maxf(0.0, o.center().distance_to(pos) - o.radius * 0.5)
		if o.blast_only:
			# Long thin runways: distance to the strip, not to its centre.
			var local: Vector3 = o.global_transform.affine_inverse() * pos
			var box: AABB = o.mesh_instance.mesh.get_aabb()
			d = Vector2(maxf(0.0, absf(local.x - box.get_center().x) - box.size.x * 0.5),
				maxf(0.0, absf(local.z - box.get_center().z) - box.size.z * 0.5)).length()
		if d < radius:
			o.damage(damage * clampf(1.0 - d / radius, 0.25, 1.0), cause)
	for a in enemies + allies + [player]:
		if a == exclude or not a.alive:
			continue
		var d: float = a.global_position.distance_to(pos)
		if d < radius:
			a.damage(damage * 0.5 * (1.0 - d / radius), cause)


func _missile_mesh(name: String) -> Mesh:
	if not _missile_meshes.has(name):
		var m = SCData.model((Weapons.BOMBS[name] if Weapons.is_bomb(name) else Weapons.missile(name)).model)
		_missile_meshes[name] = m.build_mesh(SCData.palette(), 0, true) if m != null else null
	return _missile_meshes[name]


func _update_missiles(dt: float) -> void:
	missiles_in_flight = missiles_in_flight.filter(func(m): return m.step(dt, terrain))


func _drop_countermeasure(a) -> void:
	if a.countermeasures <= 0 or a.cm_cooldown > 0.0:
		return
	a.countermeasures -= 1
	a.cm_cooldown = 0.5
	var pos: Vector3 = a.global_position - a.velocity * 0.15 + Vector3.DOWN * 30.0
	var fx := Effects.explosion(1.2)
	add_child(fx)
	fx.global_position = a.global_position - a.velocity * 0.03
	for m in a.incoming:
		m.offer_decoy(a, pos)


## P0.1 instrumentation (debug_log only): classify AGM lock candidates so a
## direct-flight log shows list membership, flags, LOS, angle and range for
## the autopilot's chosen ground target instead of guessing the root cause.
func _lock_debug() -> String:
	var go_alive := 0
	var go_ok := 0
	var go1_name := "-"
	for o in ground_objects:
		if is_instance_valid(o) and o.alive:
			go_alive += 1
			if o.get("hittable") == true and (o.get("hostile") == true or o.get("is_target") == true):
				go_ok += 1
				if go1_name == "-":
					go1_name = str(o.get("display_name"))
	var tgt_alive := 0
	var tgt_parked := 0
	var alive_names: Array[String] = []
	for t in targets:
		if is_instance_valid(t) and t.alive:
			tgt_alive += 1
			if alive_names.size() < 6:
				alive_names.append(str(t.get("display_name")))
			if t.get("on_ground") == true or t.get("standby") == true:
				tgt_parked += 1
	var s := " lockdbg go=%d/%d(%s) tgt=%d parked=%d alive=[%s]" % [go_ok, go_alive, go1_name, tgt_alive, tgt_parked, ",".join(alive_names)]
	var joy = _ap_gtgt if is_instance_valid(_ap_gtgt) and _ap_gtgt.alive else _nearest_live_ground_target()
	if joy != null:
		var pos: Vector3 = joy.center() if joy.has_method("center") else joy.global_position
		var nose: Vector3 = -player.global_transform.basis.z
		var to: Vector3 = pos - player.global_position
		var ang_deg: float = rad_to_deg(nose.angle_to(to.normalized())) if to.length() > 0.01 else 180.0
		var rng: float = float(Weapons.MISSILES["AGM-65D"].range)
		s += " tgt=%s inGO=%s dist=%.0f ang=%.1f/20.0deg range=%s los=%s hit=%s hos=%s ist=%s ctr=%s" % [
			joy.display_name, ground_objects.has(joy), to.length(), ang_deg, to.length() <= rng,
			_line_of_sight(player.global_position, pos + Vector3.UP * 4.0),
			str(joy.get("hittable")), str(joy.get("hostile")), str(joy.get("is_target")), joy.has_method("center")]
	return s


## Best hostile aircraft (air mode) or ground target (AGM mode) inside the
## player's forward lock cone.
## Designated-target window follows the current lock (air or ground).
func _update_target_window() -> void:
	if cockpit_windows == null:
		return
	var t = player_lock if player_lock != null else ground_lock
	if t != null and is_instance_valid(t):
		var nm: String = String(t.get("display_name")) if t.get("display_name") != null else "TARGET"
		cockpit_windows.show_target(t, nm)


func _update_lock() -> void:
	player_lock = null
	ground_lock = null
	if not player.alive:
		return
	var arcade := Settings.is_arcade()
	var range_mul := 1.5 if arcade else 1.0
	if weapon_mode == "agm":
		var nose: Vector3 = -player.global_transform.basis.z
		var best_g := 0.35 if not arcade else 0.5
		for o in ground_objects:
			if not o.alive or not o.hittable or not (o.hostile or o.is_target):
				continue
			var to: Vector3 = o.center() - player.global_position
			if to.length() > Weapons.MISSILES["AGM-65D"].range * range_mul:
				continue
			var ang := nose.angle_to(to.normalized())
			if ang < best_g and _line_of_sight(player.global_position, o.center() + Vector3.UP * 4.0):
				best_g = ang
				ground_lock = o
		# P0.1 (measured, p01_instrumented.out): parked enemy jets are Aircraft
		# nodes in `targets` only - not in `ground_objects`, no center(), no
		# hittable/is_target. The loop above can never lock them (inGO=false
		# on every lockdbg sample, glock never named). Scan parked targets
		# with the same cone/range/LOS; friendly parked aircraft excluded by
		# team, transports/escorts mirror _nearest_live_ground_target().
		for t in targets:
			if not is_instance_valid(t) or not t.alive:
				continue
			if t.get("on_ground") != true and t.get("standby") != true:
				continue
			if t.get("team") == 1:
				continue
			var tmodel = t.get("model_name")
			if tmodel != null:
				var is_transport := false
				for frag in TRANSPORT_MODELS:
					if String(tmodel).begins_with(frag):
						is_transport = true
						break
				if is_transport:
					continue
			if t.get_meta("part_id", -1) in _escort_ids:
				continue
			var tpos: Vector3 = t.center() if t.has_method("center") else t.global_position
			var tto: Vector3 = tpos - player.global_position
			if tto.length() > Weapons.MISSILES["AGM-65D"].range * range_mul:
				continue
			var tang := nose.angle_to(tto.normalized())
			if tang < best_g and _line_of_sight(player.global_position, tpos + Vector3.UP * 4.0):
				best_g = tang
				ground_lock = t
		_update_target_window()
		return
	var fwd: Vector3 = -player.global_transform.basis.z
	var best := 0.75 if arcade else LOCK_CONE
	for e in enemies:
		if not e.alive:
			continue
		var to: Vector3 = e.global_position - player.global_position
		if to.length() > Weapons.MISSILES.AMRAAM.range * range_mul:
			continue
		var ang := fwd.angle_to(to.normalized())
		if ang < best:
			best = ang
			player_lock = e
	_update_target_window()


## Selects the next carried store (the armament screen highlight follows it).
func _cycle_weapon_mode() -> void:
	var carried: Array[String] = []
	for mode in Weapons.MODES:
		for name in player.missiles:
			if player.missiles[name] > 0 and Weapons.mode_of(name) == mode:
				carried.append(String(name))
	if carried.is_empty():
		return
	var next: String = carried[(carried.find(selected_weapon) + 1) % carried.size()]
	selected_weapon = next
	weapon_mode = Weapons.mode_of(next)
	_say("Weapon: %s" % Weapons.label(next), 1.5)


## First carried store, used when the mission starts.
func _select_default_weapon() -> void:
	selected_weapon = ""
	for mode in Weapons.MODES:
		for name in player.missiles:
			if player.missiles[name] > 0 and Weapons.mode_of(name) == mode:
				selected_weapon = String(name)
				weapon_mode = mode
				return


## Wingman radio command menu (the comm panel): Y opens/closes, N cycles,
## Enter sends. The orders drive the friendly AI through its own fields.
func _wingman_radio_input() -> void:
	if Input.is_action_just_pressed("radio_menu"):
		radio_menu_open = not radio_menu_open
		radio_menu_index = 0
		return
	if not radio_menu_open:
		return
	if Input.is_action_just_pressed("radio_next"):
		radio_menu_index = (radio_menu_index + 1) % WINGMAN_COMMANDS.size()
	if Input.is_action_just_pressed("radio_send"):
		_order_wingmen(WINGMAN_COMMANDS[radio_menu_index])
		radio_menu_open = false


## Lines for the comm/ICP display while the menu is open.
func radio_menu_lines() -> Array:
	if not radio_menu_open:
		return []
	var out := []
	for i in WINGMAN_COMMANDS.size():
		out.append("%s %s" % [">" if i == radio_menu_index else " ", WINGMAN_COMMANDS[i]])
	return out


func _order_wingmen(order: String) -> void:
	var wingmen: Array = []
	for a in allies:
		if a != null and is_instance_valid(a) and a.alive and a != player:
			wingmen.append(a)
	if wingmen.is_empty():
		_say("No wingman on the radio.", 2.0)
		return
	for w in wingmen:
		match order:
			"ENGAGE":
				w.formation_leader = null
				w.route = []
				w.attack_ids = []
				var tgt = _nearest_enemy_to(w.global_position)
				w.attack_point = tgt.global_position if tgt != null else null
			"COVER ME":
				w.formation_leader = player
				w.formation_offset = Vector3(60, 0, 40)
				w.attack_ids = []
				w.route = []
			"ATTACK MY TARGET":
				if player_lock == null or not player_lock.has_meta("part_id"):
					_say("No target locked.", 2.0)
					return
				w.formation_leader = null
				w.route = []
				w.attack_ids = [int(player_lock.get_meta("part_id"))]
			"RETURN TO BASE":
				w.formation_leader = null
				w.attack_ids = []
				if home_runway != null:
					w.route = [_home_runway_center()]
					w.land_at = _home_runway_center()
	wingman_command = order
	_say("Wingman: %s" % order.to_lower(), 2.0)


func _nearest_enemy_to(pos: Vector3):
	var best = null
	var best_dist := 1.0e9
	for e in enemies:
		if e == null or not e.alive:
			continue
		var d: float = e.global_position.distance_to(pos)
		if d < best_dist:
			best_dist = d
			best = e
	return best


func _player_release() -> void:
	match weapon_mode:
		"agm":
			_player_agm()
		"bomb":
			_player_bomb()
		_:
			_player_missile()


func _player_agm() -> void:
	if ground_lock == null:
		_say("No ground lock - point the nose at a ground target.", 2.0)
		return
	for name in _release_order(func(n): return Weapons.mode_of(n) == "agm"):
		if player.missiles[name] > 0:
			player.missiles[name] -= 1
			_launch_missile(player, name, ground_lock)
			_say("%s launched at %s" % [Weapons.label(name), ground_lock.display_name], 2.0)
			return
	_say("No AGMs left.", 2.0)


## Stores to try on release: the one selected in the armament screen first,
## then the rest of the same kind (so an empty selection never blocks firing).
func _release_order(kind: Callable) -> Array:
	var order: Array = []
	if selected_weapon != "" and kind.call(selected_weapon) and player.missiles.get(selected_weapon, 0) > 0:
		order.append(selected_weapon)
	for name in player.missiles:
		if kind.call(name) and not order.has(name):
			order.append(String(name))
	return order


func _player_bomb() -> void:
	if _release_cooldown > 0.0:
		return
	for name in _release_order(func(n): return Weapons.is_bomb(n)):
		if player.missiles[name] > 0:
			player.missiles[name] -= 1
			_release_cooldown = 0.25
			stats.bombs += 1
			var b = Bomb.new()
			b.setup(name, spec(name), _missile_mesh(name), player.global_position - player.global_transform.basis.y * 1.8, player.velocity)
			b.shooter = player
			b.impacted.connect(func(bomb, pos): _blast(pos, bomb.spec.damage, bomb.spec.blast, null, bomb.shooter))
			add_child(b)
			bombs_in_flight.append(b)
			if cockpit_windows != null:
				cockpit_windows.show_bomb(b, Weapons.label(name))
				if ground_lock != null and is_instance_valid(ground_lock):
					cockpit_windows.show_target(ground_lock, String(ground_lock.get("display_name")))
			return
	_say("No bombs left.", 2.0)


func _update_bombs(dt: float) -> void:
	bombs_in_flight = bombs_in_flight.filter(func(b): return b.step(dt, terrain, ground_objects))


## Drag of the bomb that would be released next (for the CCIP pipper).
func next_bomb_spec() -> Dictionary:
	for name in _release_order(func(n): return Weapons.is_bomb(n)):
		if player.missiles[name] > 0:
			return spec(name)
	return {}


## Short range: heat seeker first; otherwise radar missile.
func _player_missile() -> void:
	if player_lock == null:
		_say("No lock - turn towards an enemy.", 2.0)
		return
	var dist: float = player_lock.global_position.distance_to(player.global_position)
	var arcade := Settings.is_arcade()
	var order := ["SWINDERM", "AMRAAM"] if dist < Weapons.MISSILES.SWINDERM.range * (1.5 if arcade else 1.0) else ["AMRAAM"]
	# The store selected in the armament screen is tried first.
	if selected_weapon != "" and Weapons.mode_of(selected_weapon) == "air":
		order.erase(selected_weapon)
		order.push_front(selected_weapon)
	for name in order:
		if player.missiles.get(name, 0) > 0 and dist < Weapons.missile(name).range * (1.5 if arcade else 1.0):
			player.missiles[name] -= 1
			_launch_missile(player, name, player_lock)
			_say("%s launched at %s" % [Weapons.missile(name).label, player_lock.display_name], 2.0)
			return
	_say("No suitable missiles left.", 2.0)


func _update_bullets(dt: float) -> void:
	var mm := _tracers.multimesh
	var alive_bullets := []
	for bl in _bullets:
		var from: Vector3 = bl.pos
		bl.vel += Vector3.DOWN * 9.81 * dt
		bl.pos = from + bl.vel * dt
		bl.life -= dt
		var hit := false
		for e in enemies + allies + [player]:
			if e == bl.owner or not e.alive:
				continue
			if Geometry3D.segment_intersects_sphere(from, bl.pos, e.global_position, e.radius).size() > 0:
				e.damage(bl.damage, bl.owner)
				_hit_sound(bl.pos)
				hit = true
				break
		if not hit and not bl.air_only and bl.pos.y < _max_object_height:
			for o in ground_objects:
				if o != bl.owner and o.alive and o.hittable and Geometry3D.segment_intersects_sphere(from, bl.pos, o.center(), o.radius).size() > 0:
					o.damage(bl.damage, bl.owner)
					_hit_sound(bl.pos)
					hit = true
					break
		if terrain and bl.pos.y < terrain.height_at(bl.pos.x, bl.pos.z):
			hit = true
		if not hit and bl.life > 0.0:
			alive_bullets.append(bl)
	_bullets = alive_bullets
	var n := mini(_bullets.size(), mm.instance_count)
	for i in n:
		var bl: Dictionary = _bullets[i]
		var v: Vector3 = bl.vel
		var xf := Transform3D(Basis.looking_at(v.normalized(), Vector3.UP if absf(v.normalized().y) < 0.99 else Vector3.RIGHT), bl.pos)
		mm.set_instance_transform(i, xf)
	mm.visible_instance_count = n


func _on_ground_destroyed(o) -> void:
	if o.is_target or o.hostile:
		if o.get("last_hit_by") == player or o.get("last_hit_by") == null:
			stats.ground_kills += 1
		else:
			stats.wingman_ground_kills += 1
	kills += 1
	if debug_log:
		# Dynamic ownership proof (MISN-BW): which PART models die, in order,
		# so the static var0-writer analysis can be checked against a run.
		print("DESTROYED %s part=%d model=%s side=%d pos=%s" % [
			o.display_name, int(o.get_meta("part_id", -1)), str(o.get_meta("part_model", "")),
			int(o.get_meta("part_side", -1)), o.center() if o.has_method("center") else o.global_position])
	_say("%s destroyed!" % o.display_name, 3.0)
	_check_mission()


func _runway_mesh_center(runway) -> Vector3:
	if runway == null or not is_instance_valid(runway):
		return Vector3.ZERO
	var mesh_instance = runway.get("mesh_instance")
	if mesh_instance == null or mesh_instance.mesh == null:
		return runway.global_position
	var box: AABB = mesh_instance.mesh.get_aabb()
	return mesh_instance.global_transform * box.get_center()


func _home_runway_center() -> Vector3:
	return _runway_mesh_center(home_runway)


func _is_home_runway_position(pos: Vector3, max_distance := 4000.0) -> bool:
	if player.land_at is Vector3 and pos.distance_to(player.land_at) < 1500.0:
		return true
	if home_runway == null or not is_instance_valid(home_runway):
		return not (player.land_at is Vector3)
	var mesh_instance = home_runway.get("mesh_instance")
	if mesh_instance == null or mesh_instance.mesh == null:
		return pos.distance_to(home_runway.global_position) < max_distance
	var box: AABB = mesh_instance.mesh.get_aabb()
	var local: Vector3 = mesh_instance.global_transform.affine_inverse() * pos
	var center: Vector3 = box.get_center()
	var half: Vector3 = box.size * 0.5
	var outside := Vector3(
		maxf(absf(local.x - center.x) - half.x, 0.0),
		maxf(absf(local.y - center.y) - half.y, 0.0),
		maxf(absf(local.z - center.z) - half.z, 0.0))
	return outside.length() < max_distance


func _landing_target(center: Vector3, dir: Vector3, side: Vector3, half: float, width: float) -> Vector3:
	if not player.land_at is Vector3:
		return center
	var offset: Vector3 = player.land_at - center
	var along: float = clampf(offset.dot(dir), -half, half)
	var lateral: float = clampf(offset.dot(side), -width * 0.5, width * 0.5)
	return center + dir * along + side * lateral


## Runway object nearest the player's start: target of the landing aid.
func _find_home_runway() -> void:
	if not _player_start.has("pos"):
		return
	var best := 1e12
	for o in ground_objects:
		if o.blast_only:
			var d: float = _runway_mesh_center(o).distance_squared_to(_player_start.pos)
			if d < best:
				best = d
				home_runway = o


func _runway_near_spot(spot: Vector3):
	var nearest = home_runway if is_instance_valid(home_runway) else null
	var best: float = _runway_mesh_center(nearest).distance_squared_to(spot) if nearest != null else INF
	for runway in ground_objects:
		if not is_instance_valid(runway) or not runway.blast_only:
			continue
		var distance: float = _runway_mesh_center(runway).distance_squared_to(spot)
		if distance < best:
			best = distance
			nearest = runway
	return nearest


## Landing aid for the HUD: runway corners, approach direction, glide slope
## and centre-line deviations. Empty when not heading home or too far away.
func landing_info() -> Dictionary:
	if mission == null or not player.alive or player.on_ground:
		return {}
	if player.land_at is Vector3 and (home_runway == null or
			_home_runway_center().distance_to(player.land_at) > 3000.0):
		return _script_spot_landing_info(player.land_at)
	if home_runway == null:
		return {}
	var heading_home: bool = autopilot_land or nav_index >= waypoints.size() - 1 or mission_complete or _script_success
	var box: AABB = home_runway.mesh_instance.mesh.get_aabb()
	var xf: Transform3D = home_runway.mesh_instance.global_transform
	var center: Vector3 = xf * box.get_center()
	if not heading_home or center.distance_to(player.global_position) > 20000.0:
		return {}
	var along_x := box.size.x > box.size.z
	var axis: Vector3 = (xf.basis * (Vector3.RIGHT if along_x else Vector3.BACK)).normalized()
	axis.y = 0.0
	axis = axis.normalized()
	var half := maxf(box.size.x, box.size.z) * 0.5
	var width := minf(box.size.x, box.size.z)
	# Land from the end with the clear approach (see _landing_end_sign), fixed
	# for the whole flight. Picking the end nearest the aircraft sent every
	# full MISN-1A flight over a hump that rises 24 m above the 3 deg slope
	# just before the north threshold.
	axis *= _landing_end_sign(center, axis, half)
	var threshold: Vector3 = center + axis * half
	var dir := -axis
	var rel: Vector3 = player.global_position - threshold
	var dist := maxf(0.0, -rel.dot(dir))
	var ideal := threshold.y + tan(deg_to_rad(GLIDE_SLOPE)) * dist
	var side := dir.cross(Vector3.UP)
	var corners: Array[Vector3] = []
	for k in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		corners.append(center + axis * half * k.x + side * width * 0.5 * k.y)
	var hdg := fposmod(rad_to_deg(atan2(dir.x, -dir.z)), 360.0)
	return {"distance": dist, "gs_error": player.global_position.y - ideal,
		"loc_error": rel.dot(side), "corners": corners, "runway": "%02d" % int(roundf(hdg / 10.0)) if roundf(hdg / 10.0) > 0 else "36",
		"threshold": threshold, "runway_half": half, "runway_width": width}


func _script_spot_landing_info(spot: Vector3) -> Dictionary:
	var center := Vector3(spot.x, terrain.height_at(spot.x, spot.z) if terrain else spot.y, spot.z)
	var dir: Vector3 = Vector3(_a2_landing_direction.x, 0.0, _a2_landing_direction.z)
	if dir.length() < 0.1:
		dir = Vector3(spot.x - player.global_position.x, 0.0, spot.z - player.global_position.z)
		if dir.length() < 100.0:
			dir = Vector3(player.velocity.x, 0.0, player.velocity.z)
		if dir.length() < 0.1:
			dir = Vector3(-player.global_transform.basis.z.x, 0.0, -player.global_transform.basis.z.z)
	dir = dir.normalized()
	var side := dir.cross(Vector3.UP).normalized()
	var threshold := center - dir * A2_SYNTHETIC_RUNWAY_HALF_LENGTH
	var corners: Array[Vector3] = [
		center - dir * A2_SYNTHETIC_RUNWAY_HALF_LENGTH - side * A2_SYNTHETIC_RUNWAY_WIDTH * 0.5,
		center + dir * A2_SYNTHETIC_RUNWAY_HALF_LENGTH - side * A2_SYNTHETIC_RUNWAY_WIDTH * 0.5,
		center + dir * A2_SYNTHETIC_RUNWAY_HALF_LENGTH + side * A2_SYNTHETIC_RUNWAY_WIDTH * 0.5,
		center - dir * A2_SYNTHETIC_RUNWAY_HALF_LENGTH + side * A2_SYNTHETIC_RUNWAY_WIDTH * 0.5
	]
	var rel: Vector3 = player.global_position - threshold
	var distance: float = maxf(0.0, -rel.dot(dir))
	var ideal: float = threshold.y + tan(deg_to_rad(GLIDE_SLOPE)) * distance
	var heading: float = fposmod(rad_to_deg(atan2(dir.x, -dir.z)), 360.0)
	return {"distance": distance, "gs_error": player.global_position.y - ideal,
		"loc_error": rel.dot(side), "corners": corners, "runway": "A2",
		"threshold": threshold, "runway_half": A2_SYNTHETIC_RUNWAY_HALF_LENGTH,
		"runway_width": A2_SYNTHETIC_RUNWAY_WIDTH}


## Which runway end to land from: +1 / -1 along `axis`. The end whose 3 deg
## glide slope (0.3-10 km out) keeps the most clearance over the terrain
## wins; computed once per runway and kept for the flight, so the approach
## does not flip while the plane manoeuvres around the field.
var _land_end := {}   # runway node -> sign
func _landing_end_sign(center: Vector3, axis: Vector3, half: float) -> float:
	if _land_end.has(home_runway):
		return _land_end[home_runway]
	var best_sign := 1.0
	var best_clear := -1e9
	for s in [1.0, -1.0]:
		var thr: Vector3 = center + axis * s * half
		var worst := 1e9
		var d := 300.0
		while d <= 10000.0:
			var p: Vector3 = thr + axis * s * d
			var slope_y: float = thr.y + tan(deg_to_rad(GLIDE_SLOPE)) * d
			worst = minf(worst, slope_y - (terrain.height_at(p.x, p.z) if terrain else 0.0))
			d += 100.0
		if worst > best_clear:
			best_clear = worst
			best_sign = s
	_land_end[home_runway] = best_sign
	if debug_log or DisplayServer.get_name() == "headless":
		print("LANDING: runway end %+d, min glide-slope clearance %.0f m" % [best_sign, best_clear])
	return best_sign


## Testing: 8 km final, slightly high and left, heading for the home runway.
func _setup_approach() -> void:
	nav_index = max(0, waypoints.size() - 1)
	# Place the aircraft on a stable final: 8 km out from the nearest runway
	# end, on the extended centreline, 120 m above the 3° glide slope,
	# facing into the runway. Computed horizontally so the threshold
	# end-pick in landing_info() stays consistent.
	player.on_ground = false
	var box: AABB = home_runway.mesh_instance.mesh.get_aabb()
	var xf: Transform3D = home_runway.mesh_instance.global_transform
	var center: Vector3 = xf * box.get_center()
	var along_x := box.size.x > box.size.z
	var axis: Vector3 = (xf.basis * (Vector3.RIGHT if along_x else Vector3.BACK)).normalized()
	axis.y = 0.0
	axis = axis.normalized()
	var half := maxf(box.size.x, box.size.z) * 0.5
	var side: Vector3 = axis.cross(Vector3.UP).normalized()
	# The same end the landing autopilot uses (terrain clearance), so this
	# test flies the approach a full mission really gets.
	axis *= _landing_end_sign(center, axis, half)
	var threshold_end: Vector3 = center + axis * half
	var pos: Vector3 = center + axis * (half + approach_dist) - side * 60.0
	pos.y = threshold_end.y + tan(deg_to_rad(GLIDE_SLOPE)) * approach_dist + approach_high
	player.global_position = pos
	# Face from the spawn point toward the runway interior.
	var face := axis
	player.respawn(pos, atan2(face.x, face.z), approach_speed)
	player.throttle = 0.65
	autopilot_land = true   # --approach: the landing autopilot takes over at once


## Virtual cockpit from the original data. The CD-ROM edition ships real 3D
## cockpit models in OBJECTS/F16-CKPT.IFF and OBJECTS/F22-CKPT.IFF; Tactical
## Operations adds OBJECTS/F22BCKPT.IFF. The mapping is handled by
## cockpit_profile.gd, which reads the original CKPT data to determine which
## instruments each aircraft has.
func _setup_cockpit_model() -> void:
	if player == null or rig == null:
		return
	if cockpit_model != null and is_instance_valid(cockpit_model):
		cockpit_model.queue_free()
	cockpit_model = null
	photo_shell = null
	rig.cockpit_model = null
	rig.cockpit_shell = null
	rig.pilot_node = null
	# Pilot silhouette exists for every aircraft: textured pit on aircraft with
	# an original 3D pit, procedural legs elsewhere.
	_build_pilot_legs()
	rig.pilot_node = _pilot_node
	var key: String = player.display_name.to_upper()
	var profile = preload("res://scripts/game/cockpit_profile.gd").get_profile_static(key)
	if profile == null or profile == {}:
		print("cockpit: no original cockpit profile for ", key)
		return
	var path: String = ""
	if profile.has("ckpt"):
		path = profile.ckpt
	if path == "" or not SCData.has(path):
		print("cockpit: no original CKPT model for ", key)
		return
	# FORM:CKPT is NOT a RealSpace model: it holds instruments, HUD and a
	# FORM:REAL / OBJS entry naming the 3D pit mesh (F16PITXP, F22PIT, ...).
	var buf: PackedByteArray = SCData.read(path)
	var nodes = Iff.parse(buf)
	var root = Iff.find(nodes, ["FORM:CKPT"])
	var real = Iff.find(root.children if root != null else [], ["FORM:REAL"])
	var objs = Iff.find(real.children if real != null else [], ["OBJS"])
	var pit_name: String = Iff.cstr(buf, objs.off, objs.size) if objs != null else ""
	pit_name = pit_name.replace(" ", "").strip_edges().to_upper()
	var model_path: String = "OBJECTS/%s.IFF" % pit_name
	if profile.has("pit"):
		model_path = profile.pit
	if pit_name == "":
		model_path = "OBJECTS/F16PITXP.IFF" if "F16" in key else "OBJECTS/F22PIT.IFF"
	var m = SCData.model(model_path)
	if m == null:
		push_warning("Cockpit model could not be parsed: " + model_path)
		return
	var ckpt := MeshInstance3D.new()
	# Verified path: FORM:REAL -> OBJS names the pit mesh (F16PITXP/F22PIT),
	# loaded through realspace_model.gd. The experimental ARTP decoder is kept
	# in scripts/formats/artp_decoder.gd for research only; its layout is not
	# confirmed and it safely returns [] on the real chunk (see artp_decoder_test).
	ckpt.mesh = m.build_mesh(_pal, 0, _smooth)
	ckpt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	player.add_child(ckpt)   # aligned with the aircraft body
	ckpt.visible = false
	cockpit_model = ckpt
	rig.cockpit_model = ckpt
	rig.pilot_node = _pilot_node
	# Live instruments at the original FORM:CKPT quad positions, measured from
	# the SAME seat the camera uses (aircraft model_instance AABB, not the pit
	# mesh AABB — they differ by ~37 units on the F-16).
	var seat := Vector3.ZERO
	var mi = player.get("model_instance")
	if mi != null and mi.mesh != null:
		var bb: AABB = mi.mesh.get_aabb()
		var local_seat := Vector3(bb.position.x + bb.size.x * 0.5,
			bb.position.y + bb.size.y * 0.54,
			bb.position.z + bb.size.z * 0.48)
		seat = mi.transform * local_seat
	var cockpit_layout := "f16"
	if profile.has("layout"):
		cockpit_layout = String(profile.layout)
	# The photo and 3d shells are F-16 implementations (F-16 panel photo /
	# F-16PIT rebuild). Other aircraft keep the data-driven original cockpit
	# until their own shells exist - an F-16 shell on an F-22 would be wrong.
	var f16_shell: bool = cockpit_layout == "f16"
	var use_photo: bool = f16_shell and cockpit_style == "photo" and profile.has("ckpt") and SCData.has(profile.ckpt)
	var use_3d: bool = f16_shell and cockpit_style == "3d" and profile.has("ckpt") and SCData.has(profile.ckpt)
	var photo_loaded := false
	var cockpit_instruments_profile: Array = []
	if profile.has("instruments"):
		cockpit_instruments_profile = profile.instruments
	var cockpit_screens: Array = []
	if profile.has("screens"):
		cockpit_screens = profile.screens
	var cockpit_ckpt := String(profile.get("ckpt", ""))
	if use_photo:
		# Image-built 3D cockpit shell: a full-screen front plane keeps the live
		# instruments aligned, cropped side consoles/knee/canopy add parallax.
		var texture_path := "res://textures/f16_cockpit_panel.png"
		var img: Image
		if ResourceLoader.exists(texture_path):
			var texture: Texture2D = load(texture_path)
			if texture != null:
				img = texture.get_image()
		if img == null:
			img = Image.load_from_file(ProjectSettings.globalize_path(texture_path))
		var tex := ImageTexture.create_from_image(img) if img != null and not img.is_empty() else null
		if tex != null:
			var shell = preload("res://scripts/game/f16_photo_cockpit.gd").new()
			player.add_child(shell)
			shell.setup(seat, tex)
			photo_shell = shell
			photo_loaded = true
			rig.cockpit_shell = shell
			rig.cockpit_model = null
			print("cockpit: photo shell attached")
	var instruments
	if use_3d:
		rig.cockpit_model = null
		instruments = preload("res://scripts/game/f16_3d_cockpit.gd").new()
	else:
		instruments = preload("res://scripts/game/cockpit_instruments.gd").new()
	instruments.name = "CockpitInstruments"
	player.add_child(instruments)
	var layout_name := cockpit_layout
	if use_3d:
		instruments.setup(self, seat)
	else:
		instruments.setup(self, seat, photo_loaded, cockpit_instruments_profile, layout_name, cockpit_screens, cockpit_ckpt)
	cockpit_instruments = instruments
	rig.cockpit_instruments = instruments
	var windows = preload("res://scripts/game/cockpit_windows.gd").new()
	instruments.add_child(windows)
	windows.name = "CockpitWindows"
	windows.setup(self, seat, player, Settings.is_arcade())
	cockpit_windows = windows
	if _instrument_editor == null:
		_instrument_editor = CockpitInstrumentEditor.new()
		add_child(_instrument_editor)
	if not photo_loaded:
		# The photo panel defines the module positions (physical cut-outs):
		# a saved free-form layout must not pull them out of their recesses.
		_instrument_editor.setup(instruments, layout_name)
	print("cockpit model attached: ", model_path, " from ", path)


## A small procedural pilot silhouette for aircraft without an original one,
## standing at the bottom of the pit behind the seat: two legs as capsules, so
## the textured pit reads with a person in it instead of flat geometry.
func _build_pilot_legs() -> void:
	if _pilot_node != null and is_instance_valid(_pilot_node):
		_pilot_node.queue_free()
	_pilot_node = Node3D.new()
	_pilot_node.name = "pilot_silhouette"
	player.add_child(_pilot_node)
	for i in 2:
		var leg := CapsuleMesh.new()
		leg.height = 0.75
		leg.radius = 0.2
		var mi := MeshInstance3D.new()
		mi.mesh = leg
		var x: float = -0.3 if i == 0 else 0.3
		mi.position = Vector3(x, -0.4, 0.0)
		_pilot_node.add_child(mi)


## Flight results for the campaign, as the original STRIKE.EXE writes them to
## misn2op.iff: mission registers (STAT; reg 0 = success, reg 1 = payment in
## k$), planes lost (JETS: the player's and the squadron's fighters), the
## player's kills (KILL), remaining stores (WPNS), dead wingmen (DIED),
## score change (SCOR) and the abort flag (EXIT 5).
func campaign_report(success: bool) -> Dictionary:
	var jets := 0 if player.alive else 1
	var fallen_pilots: Array[int] = []
	var wpns := {}
	for w in player.missiles:
		wpns[w] = int(player.missiles[w])
	for a in allies:
		if not a.alive and not a.get_meta("removed", false) and not _is_transport(a):
			jets += 1
			var pilot_index: int = int(a.get_meta("campaign_pilot_index", -1))
			if pilot_index > 0 and not fallen_pilots.has(pilot_index):
				fallen_pilots.append(pilot_index)
	fallen_pilots.sort()
	var score_delta: int = (100 if success else 0) + stats.air_kills * 10 + stats.ground_kills * 5
	# misn2op +0xF8: the mechanic's loss-talk branch selector (2 = scold).
	var mechanic_field := 2 if jets >= 2 else (1 if jets == 1 else 0)
	return {"ok": success, "aborted": aborted, "regs": _vm_regs.duplicate(),
		"jets_lost": jets, "mechanic_field": mechanic_field,
		"kills_air": stats.air_kills, "kills_ground": stats.ground_kills,
		"weapons": wpns, "wingmen_lost": fallen_pilots, "score": score_delta}


# --- auto-landing animation (L) -----------------------------------------------
# A precomputed, physics-free landing: the aircraft follows a fixed path
# (join the centreline, 3 deg glide, flare, touchdown, roll-out) instead of the
# flight model, so it cannot balloon or climb away. Far from the field the
# view cuts to 9 km final first, like the original autopilot's jumps. The
# original also refused the autopilot with enemies inside 10 nm.
const AUTOLAND_TOUCHDOWN_SPEED := 72.0
var _land_anim := {}

func start_auto_land() -> void:
	if not _land_anim.is_empty() or mission_over or player == null or not player.alive or player.on_ground:
		return
	if home_runway == null:
		_say("Auto-landing: no runway.", 3.0)
		return
	if _nearest_active_enemy() < 18520.0:
		_say("Auto-landing not available: enemies within 10 nm.", 3.0)
		return
	var fr := _runway_frame()
	var t: Vector3 = fr.threshold
	var dir: Vector3 = fr.dir
	var tan_gs: float = tan(deg_to_rad(GLIDE_SLOPE))
	var curve := Curve3D.new()
	curve.bake_interval = 4.0
	var p: Vector3 = player.global_position
	var along: float = (p - t).dot(dir)
	var final_d := 6000.0
	var f: Vector3 = t - dir * final_d
	f.y = t.y + GLIDE_TCH + tan_gs * final_d
	var start_d := final_d
	var cut: bool = p.distance_to(f) > 12000.0 or along > -2500.0
	if cut:
		# Jump to a short 3.5 km final on the extended centreline: the landing
		# is quick enough to watch from start to touchdown in the cinematic.
		start_d = 3500.0
		var c: Vector3 = t - dir * start_d
		c.y = maxf(t.y + GLIDE_TCH + tan_gs * start_d, _ground(c) + 150.0)
		curve.add_point(c)
	else:
		# Smooth join from the present track onto the centreline at 6 km.
		var h: Vector3 = Vector3(player.velocity.x, 0.0, player.velocity.z)
		h = h.normalized() if h.length() > 1.0 else Vector3(dir.x, 0.0, dir.z)
		var k: float = clampf(p.distance_to(f) * 0.4, 800.0, 4000.0)
		var c1: Vector3 = p + h * k
		var c2: Vector3 = f - dir * k
		for i in 40:
			var u: float = i / 40.0
			var q: Vector3 = p.bezier_interpolate(c1, c2, f, u)
			q.y = maxf(q.y, _ground(q) + 120.0)
			curve.add_point(q)
	# 3 deg glide down to the threshold crossing height.
	var d := start_d if cut else final_d
	d -= 150.0
	while d > 0.0:
		var g: Vector3 = t - dir * d
		g.y = maxf(t.y + GLIDE_TCH + tan_gs * d, _ground(g) + (25.0 if d > 1000.0 else 8.0))
		curve.add_point(g)
		d -= 150.0
	# Flare over the first 300 m, touchdown, roll-out inside the runway.
	var touchdown: float = 300.0
	for i in range(1, 7):
		var u2: float = i / 6.0
		var fl: Vector3 = t + dir * (touchdown * u2)
		var gy: float = _ground(fl) + 2.2
		fl.y = lerpf(t.y + GLIDE_TCH, gy, 1.0 - pow(1.0 - u2, 2.0))
		curve.add_point(fl)
	var stop_at: float = maxf(touchdown + 400.0, fr.length - 150.0)
	var r := touchdown + 100.0
	while r <= stop_at:
		var ro: Vector3 = t + dir * r
		ro.y = _ground(ro) + 2.2
		curve.add_point(ro)
		r += 100.0
	var length: float = curve.get_baked_length()
	# Arc length of the touchdown point: nearest baked offset to it.
	var td_point: Vector3 = t + dir * touchdown
	var s_td: float = curve.get_closest_offset(Vector3(td_point.x, _ground(td_point) + 2.2, td_point.z))
	_land_anim = {"curve": curve, "s": 0.0, "length": length, "s_td": s_td,
		"v0": 150.0 if cut else clampf(player.speed(), 110.0, 220.0), "bank": 0.0}
	player.set_physics_process(false)
	autopilot = false
	autopilot_land = false
	autopilot_waypoint = false
	if approach_jump:
		_stop_approach_jump("")
	if cut and rig != null:
		# Own landing shot: follow the jet first, end parked beside the runway.
		rig.start_landing_anim(t, dir, _ground(t))
	_say("AUTO-LANDING", 4.0)
	print("AUTOLAND start: path %.0f m, touchdown at %.0f m, cut=%s" % [length, s_td, cut])


func _ground(q: Vector3) -> float:
	return terrain.height_at(q.x, q.z) if terrain else 0.0


## Landing end of the home runway: threshold, landing direction, length.
func _runway_frame() -> Dictionary:
	var box: AABB = home_runway.mesh_instance.mesh.get_aabb()
	var xf: Transform3D = home_runway.mesh_instance.global_transform
	var center: Vector3 = xf * box.get_center()
	var along_x := box.size.x > box.size.z
	var axis: Vector3 = (xf.basis * (Vector3.RIGHT if along_x else Vector3.BACK)).normalized()
	axis.y = 0.0
	axis = axis.normalized()
	var half := maxf(box.size.x, box.size.z) * 0.5
	axis *= _landing_end_sign(center, axis, half)
	return {"threshold": center + axis * half, "dir": -axis, "length": half * 2.0}


func _update_auto_land(dt: float) -> void:
	var a: Dictionary = _land_anim
	var curve: Curve3D = a.curve
	var s: float = a.s
	var s_td: float = a.s_td
	var v: float
	if s < s_td:
		v = lerpf(a.v0, AUTOLAND_TOUCHDOWN_SPEED, clampf(s / maxf(s_td, 1.0), 0.0, 1.0))
	else:
		var decel: float = AUTOLAND_TOUCHDOWN_SPEED * AUTOLAND_TOUCHDOWN_SPEED / (2.0 * maxf(a.length - s_td, 50.0))
		v = sqrt(maxf(0.0, AUTOLAND_TOUCHDOWN_SPEED * AUTOLAND_TOUCHDOWN_SPEED - 2.0 * decel * (s - s_td)))
		v = maxf(v, 2.0)
	s = minf(s + v * dt, a.length)
	a.s = s
	var pos: Vector3 = curve.sample_baked(s, true)
	var ahead: Vector3 = curve.sample_baked(minf(s + 30.0, a.length), true)
	var behind: Vector3 = curve.sample_baked(maxf(s - 30.0, 0.0), true)
	var fwd: Vector3 = (ahead - behind)
	if fwd.length() < 0.1:
		fwd = -player.global_transform.basis.z
	fwd = fwd.normalized()
	# Bank from the turn rate one second ahead.
	var far: Vector3 = curve.sample_baked(minf(s + maxf(v, 20.0), a.length), true)
	var far2: Vector3 = curve.sample_baked(minf(s + maxf(v, 20.0) + 30.0, a.length), true)
	var fwd2: Vector3 = (far2 - far)
	var bank_target := 0.0
	if fwd2.length() > 0.1 and s < s_td:
		var h1 := Vector2(fwd.x, fwd.z).normalized()
		var h2 := Vector2(fwd2.x, fwd2.z).normalized()
		var turn: float = h1.angle_to(h2)            # rad per second (look-ahead = 1 s)
		bank_target = clampf(atan(v * turn / 9.81), -0.5, 0.5)
	a.bank = lerpf(a.bank, bank_target, clampf(dt * 2.0, 0.0, 1.0))
	var b := Basis.looking_at(fwd, Vector3.UP)
	b = Basis(fwd, a.bank) * b
	# Nose attitude: a few degrees up on the glide, more in the flare, level
	# on the roll-out.
	var aoa := 0.08
	if s > s_td - 400.0 and s < s_td:
		aoa = lerpf(0.08, 0.15, clampf((s - (s_td - 400.0)) / 400.0, 0.0, 1.0))
	elif s >= s_td:
		aoa = lerpf(0.15, 0.0, clampf((s - s_td) / 250.0, 0.0, 1.0))
	b = Basis(b.x, aoa) * b
	player.global_transform = Transform3D(b, pos)
	player.velocity = fwd * v
	player.on_ground = s >= s_td
	player.throttle = 0.35 if s < s_td else 0.0
	player.brakes = s >= s_td
	player.afterburner = false
	_was_airborne = true
	if s >= a.length - 0.5 or (s >= s_td and v <= 2.0):
		player.velocity = Vector3.ZERO
		player.on_ground = true
		player.set_physics_process(true)
		_land_anim = {}
		if rig != null:
			rig.stop_landing_anim()
		print("AUTOLAND done")


## Ends a mission and shows the debrief. reason: landed / lost / script_failed / quit
## Debrief statistics. In campaign mode the mission's payment (VM register 1,
## in k$) is included - it is only known after the flight, which is why the
## briefing cannot show it. Fuel left comes from the new fuel state.
func _debrief_stats(t: float, targets_dead: int, allies_alive: int) -> Array:
	var rows := [["Flight time", "%d:%02d" % [int(t) / 60, int(t) % 60]],
		["Targets destroyed", "%d / %d" % [targets_dead, targets_dead + targets_left()]],
		["Air kills", stats.air_kills], ["Ground kills", stats.ground_kills],
		["Wingman kills", stats.wingman_air_kills + stats.wingman_ground_kills],
		["Rounds fired", stats.shots], ["Missiles fired", stats.missiles], ["Bombs dropped", stats.bombs],
		["Hull", "%d %%" % int(maxf(player.health, 0.0)) if player.alive else "lost"],
		["Fuel left", "%d %%" % int(roundf(player.fuel * 100.0))],
		["Wingmen", "%d / %d" % [allies_alive, allies.size()]]]
	if campaign_mode:
		rows.insert(0, ["Payment", "%d k$" % int(_vm_regs.get(1, 0))])
	return rows


func _end_mission(reason: String) -> void:
	if mission_over or mission == null:
		return
	mission_over = true
	# Refresh the script-success state at the final moment: the flag may
	# have been set by a script block after the last kill/waypoint event
	# that called _check_mission (see the poll at the end of _script_tick).
	if _success_flag >= 0 and vm_var(_success_flag) == 1:
		_script_success = true
	var done: bool = mission_complete or _script_success or targets_left() == 0
	var result := "failed"
	var why := ""
	match reason:
		"landed":
			var home: bool = _is_home_runway_position(player.global_position)
			var spot_distance: float = Vector2(player.land_at.x - player.global_position.x,
				player.land_at.z - player.global_position.z).length() if player.land_at is Vector3 else -1.0
			# along: position along the runway centreline from the threshold
			# (negative = before it); rwy_len: usable runway length. Needed to
			# prove whether the touchdown is on the strip or past its end.
			var fr_rep := _runway_frame()
			var along_rep := -99999.0
			var len_rep := -1.0
			if not fr_rep.is_empty():
				along_rep = (player.global_position - fr_rep.threshold).dot(fr_rep.dir)
				len_rep = float(fr_rep.get("length", -1.0))
			# Touchdown and roll-out decomposition (audit B9/A4): the point and
			# speed of the first ground contact make the "touchdown offset vs
			# roll-out" split measurable instead of inferred.
			var td_along := -99999.0
			var rollout := -1.0
			var decel := -1.0
			if _td_valid and not fr_rep.is_empty():
				td_along = (_td_pos - fr_rep.threshold).dot(fr_rep.dir)
				rollout = along_rep - td_along
				if rollout > 1.0:
					decel = (_td_speed * _td_speed) / (2.0 * rollout)
			print("LAND_REPORT home=%s runway=%s runway_dist=%.0f spot_dist=%.0f along=%.0f rwy_len=%.0f td_along=%.0f td_spd=%.1f rollout=%.0f decel=%.2f td_sim=%.1f player=%s" % [
				home, str(home_runway.display_name) if home_runway != null else "none",
				player.global_position.distance_to(_home_runway_center()), spot_distance, along_rep, len_rep,
				td_along, _td_speed, rollout, decel, _td_sim, player.global_position])
			result = "success" if done and home else "incomplete"
			why = "Landed at base." if home else "Landed away from base."
			if not done:
				why += " Objectives not completed."
		"lost":
			why = "Aircraft lost."
		"script_failed":
			why = "Mission failed."
		_:
			result = "success" if done else "incomplete"
			why = "Mission aborted."
	var wps := []
	for i in waypoints.size():
		wps.append({"name": waypoints[i].name, "reached": i < nav_index or (result == "success" and i == waypoints.size() - 1)})
	var t := _sim_time - _t_start
	var allies_alive := 0
	for a in allies:
		if is_instance_valid(a) and (a.alive or a.get_meta("removed", false)):
			allies_alive += 1
	var targets_dead := 0
	for tgt in targets:
		if is_instance_valid(tgt) and not tgt.alive:
			targets_dead += 1
	var d = Debrief.new()
	d.report = {"result": result, "reason": why, "mission": mission.name, "file": mission_file.get_file().get_basename(),
		"waypoints": wps, "log": radio_log,
		"stats": _debrief_stats(t, targets_dead, allies_alive)}
	d.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	d.fly_again.connect(func(): get_tree().paused = false; restart.emit())
	d.campaign_mode = campaign_mode
	d.main_menu.connect(func():
		get_tree().paused = false
		if campaign_mode:
			mission_result.emit(result == "success")
		else:
			exit_to_menu.emit())
	_layer.add_child(d)
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _check_mission() -> void:
	if mission == null or mission_complete or mission_over:
		return
	if _success_flag >= 0 and vm_var(_success_flag) == 1:
		_script_success = true
	if targets_left() > 0 and not _script_success:
		return
	# The original route ends at "Head Home" (the base, SPOT 2); a2 02 lands
	# there. Do not call the mission complete until the player has flown the
	# whole route - i.e. every waypoint including the final one is reached
	# (nav_index has advanced past the last entry).
	if nav_index < waypoints.size():
		if not flags.has(-1):
			flags[-1] = true
			_say("Targets destroyed - return to %s to finish." % waypoints[waypoints.size() - 1].name, 6.0)
		return
	mission_complete = true
	_say("MISSION COMPLETE", 10.0)


func targets_left() -> int:
	# Enemy aircraft of scenes not entered yet are targets still to come.
	var pending := 0
	if mission != null:
		var camp: int = _camp_of(mission.player_part())
		for pi in _scene_wait:
			var p: Dictionary = mission.parts[pi]
			if _camp_of(p) != camp and not _escort_ids.has(p.id):
				pending += 1
	var alive: int = 0
	for t in targets:
		if not (is_instance_valid(t) and t.alive):
			continue
		# Objectives are hostile: own-side objects (MISN-1C counts friendly
		# ground structures) and escorted transports are never objectives,
		# or the mission stays permanently incomplete (13/14).
		if t.get("team") == 1:
			continue
		if _escort_ids.has(t.get_meta("part_id", -1)):
			continue
		alive += 1
	return alive + pending


func _on_enemy_destroyed(e) -> void:
	if e.is_player:
		return
	kills += 1
	# Kill attribution: only kills where the last damage came from the player
	# count on the debrief's own line; wingman kills get their own tally.
	if e.get("last_hit_by") == player or e.get("last_hit_by") == null:
		stats.air_kills += 1
	else:
		stats.wingman_air_kills += 1
	_say("%s destroyed! (%d)" % [e.display_name, kills], 3.0)
	# Radio: the victim's own last words, then the wingman's call on the kill.
	var victim := _actor(e)
	var cries: Array = []
	if victim != "":
		for id in R_DEATH:
			if SCData.radio(victim).msgs.has(id):
				cries.append(id)
	if not cries.is_empty():
		radio_call(victim, cries[randi() % cries.size()], 5.0)
	if e.get("last_hit_by") == player or e.get("last_hit_by") == null:
		radio_call(_wingman_actor(), 15 if randf() < 0.3 else 13, 20.0)
	_check_mission()
	if mission != null:
		return
	await get_tree().create_timer(12.0).timeout
	if is_inside_tree():
		var ang := randf() * TAU
		_place(e, player.global_position * Vector3(1, 0, 1) + Vector3(sin(ang), 0, cos(ang)) * 12000.0, ang + PI)


func _on_player_down(_p) -> void:
	if mission != null:
		_say("Aircraft lost.", 3.0)
		get_tree().create_timer(3.0).timeout.connect(func(): _end_mission("lost"))
		return
	_say("Aircraft lost - new aircraft in 4 seconds.", 4.0)
	_respawn_timer = 4.0
