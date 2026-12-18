class_name PlayerController
extends CharacterBody3D
## Lost Crown-inspired 2.5D Controller: 3-hit directional combo, Launcher, Plunge, Parry/Reckoning, Dodge, Chakram, Elixirs, Athra Surge, Shadow Anchor + Vehicles.

signal died
signal interact_pressed

var mode: String = "foot"
var hp: float = 100.0
var max_hp: float = 100.0
var oxygen: float = 100.0
var max_oxygen: float = 100.0
var surge: float = 0.0
var elixirs: int = 2
var max_elixirs: int = 2
var phoenix_ready: bool = true

var facing: float = 1.0
var virtual_move: Vector2 = Vector2.ZERO
var safe_return_pos: Vector3 = Vector3(0, 3, 0)

var _coyote_timer: float = 0.0
var _jump_buffer: float = 0.0
var _attack_buffer: float = 0.0
var _was_on_floor: bool = false
var _jumps_left: int = 2
var _dash_timer: float = 0.0
var _dash_cd: float = 0.0
var _invuln_timer: float = 0.0
var _attack_timer: float = 0.0
var _combo_step: int = 0
var _combo_reset_timer: float = 0.0
var _is_plunging: bool = false
var _parry_window: float = 0.0
var _parry_cd: float = 0.0
var _shoot_cd: float = 0.0
var _sonar_cd: float = 0.0
var _water_depth_count: int = 0
var _shake_strength: float = 0.0
var _anim_t: float = 0.0
var _cam_world_pos: Vector3 = Vector3(0, 2, 14)
var _cam_look_x: float = 2.4

var _shadow_anchor_node: Node3D = null
var _shadow_anchor_pos: Vector3 = Vector3.ZERO
var _has_shadow_anchor: bool = false

var _rig_container: Node3D
var _active_rig: Node3D
var _anim_player: AnimationPlayer = null
var _hero_light: OmniLight3D
var _parry_shield_mesh: MeshInstance3D
var _col_shape: CollisionShape3D
var _melee_area: Area3D
var _headlamp: SpotLight3D
var _camera: Camera3D
var _cam_target: Vector3 = Vector3(0, 2, 13.8)
var _hit_this_swing: Array = []


func _ready() -> void:
	collision_layer = 2 # Player
	collision_mask = 1 | 32 # World + Hazards
	safe_return_pos = global_position

	_col_shape = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.45
	_col_shape.shape = cap
	add_child(_col_shape)

	_rig_container = Node3D.new()
	add_child(_rig_container)

	_parry_shield_mesh = MeshFactory.make_sphere(
		1.05,
		MeshFactory.get_solid_mat(Color(1.0, 0.85, 0.25, 0.35), 0.2, 0.1, Color(1.0, 0.85, 0.25), 2.8, true),
		Vector3(0, 0.1, 0),
		Vector3(0.75, 1.15, 0.65)
	)
	_parry_shield_mesh.visible = false
	add_child(_parry_shield_mesh)

	_melee_area = Area3D.new()
	_melee_area.collision_layer = 0
	_melee_area.collision_mask = 4 | 64 # Enemy + Switches
	_melee_area.monitoring = false
	var m_shape := CollisionShape3D.new()
	var m_box := BoxShape3D.new()
	m_box.size = Vector3(1.9, 1.5, 1.4)
	m_shape.shape = m_box
	_melee_area.position = Vector3(1.05, 0.1, 0)
	_melee_area.add_child(m_shape)
	_melee_area.body_entered.connect(_on_melee_hit_body)
	_melee_area.area_entered.connect(_on_melee_hit_area)
	add_child(_melee_area)

	_headlamp = SpotLight3D.new()
	_headlamp.light_color = Color(0.65, 0.92, 1.0)
	_headlamp.light_energy = 4.5
	_headlamp.spot_range = 24.0
	_headlamp.spot_angle = 36.0
	_headlamp.position = Vector3(0.4, 0.4, 0.4)
	_headlamp.rotation_degrees = Vector3(0, -90, 0)
	_headlamp.visible = false
	add_child(_headlamp)

	_hero_light = OmniLight3D.new()
	_hero_light.light_color = Color(0.55, 0.88, 1.0)
	_hero_light.light_energy = 1.4
	_hero_light.omni_range = 6.5
	_hero_light.position = Vector3(0.3, 0.8, 1.8)
	add_child(_hero_light)

	_camera = Camera3D.new()
	_camera.fov = 46.0
	_camera.far = 180.0
	_camera.current = true
	_camera.top_level = true
	_cam_world_pos = global_position + Vector3(2.4, 1.8, 13.8)
	_camera.position = _cam_world_pos
	add_child(_camera)

	set_mode("foot")


func set_mode(new_mode: String) -> void:
	mode = new_mode
	_is_plunging = false
	for c in _rig_container.get_children():
		c.queue_free()

	var is_vehicle: bool = mode in ["vehicle_land", "submarine", "aircraft"]
	max_hp = GameState.get_vehicle_max_hp() if is_vehicle else GameState.get_max_hp()
	hp = max_hp
	max_oxygen = GameState.get_max_oxygen()
	oxygen = max_oxygen
	max_elixirs = GameState.get_max_elixirs()
	elixirs = max_elixirs
	phoenix_ready = true

	var shape_box := BoxShape3D.new()
	match mode:
		"vehicle_land":
			_active_rig = MeshFactory.build_trailbike_rig()
			shape_box.size = Vector3(1.9, 1.15, 0.8)
			_col_shape.shape = shape_box
			_headlamp.visible = true
			_cam_target = Vector3(4.5, 2.2, 15.5)
		"submarine":
			_active_rig = MeshFactory.build_submarine_rig()
			shape_box.size = Vector3(2.1, 1.15, 0.9)
			_col_shape.shape = shape_box
			_headlamp.visible = true
			_cam_target = Vector3(3.8, 1.2, 15.5)
		"aircraft":
			_active_rig = MeshFactory.build_aircraft_rig()
			shape_box.size = Vector3(2.0, 0.85, 0.9)
			_col_shape.shape = shape_box
			_headlamp.visible = false
			_cam_target = Vector3(5.0, 1.0, 17.0)
		"diving":
			_active_rig = MeshFactory.build_explorer_rig()
			var cap := CapsuleShape3D.new()
			cap.radius = 0.38
			cap.height = 1.45
			_col_shape.shape = cap
			_headlamp.visible = true
			_cam_target = Vector3(2.4, 1.2, 14.0)
		_:
			_active_rig = MeshFactory.build_explorer_rig()
			var cap2 := CapsuleShape3D.new()
			cap2.radius = 0.38
			cap2.height = 1.45
			_col_shape.shape = cap2
			_headlamp.visible = (GameState.get_stage_info(GameState.current_stage_index).get("chapter", 1) == 4)
			_cam_target = Vector3(2.4, 1.8, 13.8)

	_rig_container.add_child(_active_rig)
	_anim_player = _find_anim_player(_active_rig)
	if _anim_player:
		for loop_name in ["idle", "run", "swim", "fall"]:
			if _anim_player.has_animation(loop_name):
				_anim_player.get_animation(loop_name).loop_mode = Animation.LOOP_LINEAR
		_play_anim("idle")
	_sync_telemetry()


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var found := _find_anim_player(c)
		if found:
			return found
	return null


func _play_anim(anim_name: String) -> void:
	if _anim_player == null or not _anim_player.has_animation(anim_name):
		return
	if _anim_player.current_animation != anim_name:
		_anim_player.play(anim_name, 0.10)


func enter_water() -> void:
	_water_depth_count += 1
	if mode == "foot":
		mode = "diving"
		_is_plunging = false
		_headlamp.visible = true
		_sync_telemetry()


func exit_water() -> void:
	_water_depth_count = maxi(0, _water_depth_count - 1)
	if _water_depth_count == 0 and mode == "diving":
		mode = "foot"
		oxygen = max_oxygen
		_headlamp.visible = (GameState.get_stage_info(GameState.current_stage_index).get("chapter", 1) == 4)
		velocity.y = maxf(velocity.y, 9.5)
		_sync_telemetry()


func refill_at_shrine() -> void:
	max_elixirs = GameState.get_max_elixirs()
	elixirs = max_elixirs
	hp = max_hp
	oxygen = max_oxygen
	phoenix_ready = true
	_sync_telemetry()


func refill_oxygen(amount: float) -> void:
	oxygen = minf(max_oxygen, oxygen + amount)
	_sync_telemetry()


func heal(amount: float) -> void:
	hp = minf(max_hp, hp + amount)
	_sync_telemetry()


func add_surge(amount: float) -> void:
	var mult := 1.5 if GameState.has_amulet("surge_dynamo") else 1.0
	surge = minf(100.0, surge + amount * mult)
	_sync_telemetry()


func try_parry_incoming(attacker_pos: Vector3, unblockable: bool, attacker_node: Node = null) -> bool:
	if _parry_window <= 0.0 or unblockable:
		return false

	_parry_window = 0.0
	_parry_shield_mesh.visible = false
	_invuln_timer = maxf(_invuln_timer, 0.55)
	_shake_strength = 0.35
	_vibrate(45)
	AudioManager.play_sfx("parry_clang")
	GameState.trigger_hitstop(0.08)
	MeshFactory.spawn_shock_ring(get_parent(), global_position, Color(1.0, 0.88, 0.25), 3.6, 0.25)
	add_surge(35.0)
	GameState.combat_callout.emit("RECKONING!", global_position + Vector3(0, 1.4, 0), Color(1.0, 0.88, 0.25))

	var counter_mult := 1.45 if GameState.has_amulet("chrono_mirror") else 1.0
	if attacker_node and attacker_node.has_method("reflect_by_parry"):
		attacker_node.reflect_by_parry(2.0 * counter_mult)
	elif attacker_node and attacker_node.has_method("on_parried"):
		attacker_node.on_parried(48.0 * GameState.get_weapon_multiplier() * counter_mult)
	elif attacker_pos != Vector3.ZERO:
		facing = signf(attacker_pos.x - global_position.x)
		MeshFactory.spawn_slash_arc(get_parent(), global_position, facing, Color(1.0, 0.88, 0.25), 1.35)
	return true


func take_damage(amount: float, unblockable: bool = false, attacker_pos: Vector3 = Vector3.ZERO) -> void:
	if _invuln_timer > 0.0 or _dash_timer > 0.0:
		return
	if _parry_window > 0.0 and not unblockable:
		try_parry_incoming(attacker_pos, false, null)
		return

	hp -= amount
	_invuln_timer = 0.65
	_shake_strength = 0.45
	_vibrate(55)
	AudioManager.play_sfx("hurt")
	GameState.combat_callout.emit("-%d" % int(roundf(amount)), global_position + Vector3(0, 1.2, 0), Color(1.0, 0.3, 0.3))

	if hp <= 0.0 and phoenix_ready and GameState.has_amulet("phoenix_ember"):
		phoenix_ready = false
		hp = max_hp * 0.35
		_invuln_timer = 1.5
		MeshFactory.spawn_shock_ring(get_parent(), global_position, Color(1.0, 0.55, 0.15), 5.5, 0.4)
		AudioManager.play_sfx("surge_burst")
		GameState.combat_callout.emit("PHOENIX EMBER!", global_position + Vector3(0, 1.6, 0), Color(1.0, 0.6, 0.2))
		_sync_telemetry()
		return

	_sync_telemetry()
	if hp <= 0.0:
		hp = 0.0
		_sync_telemetry()
		died.emit()


func _get_move_vector() -> Vector2:
	var ix := Input.get_axis("move_left", "move_right")
	var iy := Input.get_axis("move_up", "move_down")
	if absf(virtual_move.x) > absf(ix):
		ix = virtual_move.x
	if absf(virtual_move.y) > absf(iy):
		iy = virtual_move.y
	return Vector2(clampf(ix, -1.0, 1.0), clampf(iy, -1.0, 1.0))


func _physics_process(delta: float) -> void:
	_anim_t += delta
	if _invuln_timer > 0.0:
		_invuln_timer -= delta
		_rig_container.visible = int(_invuln_timer * 20.0) % 2 == 0
	else:
		_rig_container.visible = true

	if _dash_cd > 0.0:
		_dash_cd -= delta
	if _shoot_cd > 0.0:
		_shoot_cd -= delta
	if _sonar_cd > 0.0:
		_sonar_cd -= delta
	if _parry_cd > 0.0:
		_parry_cd -= delta
	if _combo_reset_timer > 0.0:
		_combo_reset_timer -= delta
		if _combo_reset_timer <= 0.0:
			_combo_step = 0

	if _parry_window > 0.0:
		_parry_window -= delta
		_parry_shield_mesh.visible = true
		if _parry_window <= 0.0:
			_parry_shield_mesh.visible = false
	else:
		_parry_shield_mesh.visible = false

	if _attack_timer > 0.0:
		_attack_timer -= delta
		if _attack_timer <= 0.0:
			_melee_area.monitoring = false
			_set_blade_visible(false)

	if Input.is_action_just_pressed("interact"):
		interact_pressed.emit()

	if Input.is_action_just_pressed("heal"):
		_use_elixir()

	if Input.is_action_just_pressed("surge"):
		_trigger_athra_surge()

	if Input.is_action_just_pressed("parry") and _parry_cd <= 0.0:
		# Instant Parry-Cancel from attack recovery!
		_attack_timer = 0.0
		_melee_area.monitoring = false
		_parry_window = 0.44 if GameState.has_amulet("chrono_mirror") else 0.32
		_parry_cd = 0.45
		AudioManager.play_sfx("switch", 0.15)

	if Input.is_action_just_pressed("attack"):
		_attack_buffer = 0.18
	elif _attack_buffer > 0.0:
		_attack_buffer -= delta

	if Input.is_action_just_pressed("shadow") and mode == "foot":
		_toggle_shadow_anchor()

	var mv := _get_move_vector()
	match mode:
		"foot":
			_process_foot(delta, mv)
		"vehicle_land":
			_process_land_vehicle(delta, mv)
		"diving":
			_process_diving(delta, mv)
		"submarine":
			_process_submarine(delta, mv)
		"aircraft":
			_process_aircraft(delta, mv)

	move_and_slide()
	position.z = 0.0

	if not _was_on_floor and is_on_floor() and mode == "foot" and not _is_plunging:
		MeshFactory.spawn_shock_ring(get_parent(), global_position - Vector3(0, 0.72, 0), Color(0.75, 0.85, 0.75), 1.4, 0.18)
	_was_on_floor = is_on_floor()

	if _is_plunging and is_on_floor():
		_is_plunging = false
		_on_plunge_landed()

	if is_on_floor() and mode in ["foot", "vehicle_land"]:
		safe_return_pos = global_position + Vector3(0, 1.0, 0)

	if global_position.y < -36.0:
		take_damage(30.0, true)
		if hp > 0.0:
			global_position = safe_return_pos
			velocity = Vector3.ZERO

	_update_visuals(delta, mv)
	_update_camera(delta)
	_sync_telemetry()


func _use_elixir() -> void:
	if elixirs <= 0 or hp >= max_hp:
		return
	elixirs -= 1
	var amt := max_hp * 0.55
	heal(amt)
	AudioManager.play_sfx("heal_chime")
	MeshFactory.spawn_shock_ring(get_parent(), global_position, Color(0.25, 1.0, 0.55), 3.0, 0.28)
	GameState.combat_callout.emit("ELIXIR +%d" % int(roundf(amt)), global_position + Vector3(0, 1.4, 0), Color(0.3, 1.0, 0.55))


func _trigger_athra_surge() -> void:
	if surge < 100.0:
		return
	surge = 0.0
	_invuln_timer = 1.0
	_shake_strength = 0.6
	AudioManager.play_sfx("surge_burst")
	GameState.trigger_hitstop(0.08)
	MeshFactory.spawn_shock_ring(get_parent(), global_position, Color(0.25, 0.95, 1.0), 8.5, 0.42)
	GameState.combat_callout.emit("HORIZON TEMPEST!", global_position + Vector3(0, 1.8, 0), Color(0.35, 0.95, 1.0))

	var dmg := 95.0 * GameState.get_weapon_multiplier()
	for node in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(node) and node.global_position.distance_to(global_position) <= 8.5:
			if node.has_method("take_damage"):
				node.take_damage(dmg, true, global_position)

	_sync_telemetry()


func _toggle_shadow_anchor() -> void:
	if not _has_shadow_anchor:
		_has_shadow_anchor = true
		_shadow_anchor_pos = global_position
		_shadow_anchor_node = MeshFactory.make_sphere(
			0.48,
			MeshFactory.get_solid_mat(Color(0.25, 0.92, 1.0, 0.6), 0.2, 0.1, Color(0.25, 0.95, 1.0), 3.0, true),
			_shadow_anchor_pos + Vector3(0, 0.2, 0),
			Vector3(0.75, 1.6, 0.75)
		)
		get_parent().add_child(_shadow_anchor_node)
		AudioManager.play_sfx("shadow_warp")
		GameState.combat_callout.emit("SHADOW ANCHOR SET", global_position + Vector3(0, 1.5, 0), Color(0.35, 0.95, 1.0))
	else:
		_has_shadow_anchor = false
		if is_instance_valid(_shadow_anchor_node):
			_shadow_anchor_node.queue_free()
		_shadow_anchor_node = null
		MeshFactory.spawn_shock_ring(get_parent(), global_position, Color(0.3, 0.92, 1.0), 2.8, 0.22)
		global_position = _shadow_anchor_pos
		velocity = Vector3.ZERO
		MeshFactory.spawn_shock_ring(get_parent(), global_position, Color(0.3, 0.92, 1.0), 3.2, 0.25)
		AudioManager.play_sfx("shadow_warp")
		GameState.combat_callout.emit("SHADOW WARP!", global_position + Vector3(0, 1.5, 0), Color(0.35, 0.95, 1.0))
	_sync_telemetry()


func _process_foot(delta: float, mv: Vector2) -> void:
	if absf(mv.x) > 0.15 and _dash_timer <= 0.0:
		facing = signf(mv.x)

	var max_jumps := 3 if GameState.has_amulet("skyward_wing") else 2
	if is_on_floor():
		_coyote_timer = 0.13
		_jumps_left = max_jumps
	else:
		_coyote_timer -= delta

	if Input.is_action_just_pressed("jump"):
		_jump_buffer = 0.13
	else:
		_jump_buffer -= delta

	if Input.is_action_just_pressed("dash") and _dash_cd <= 0.0:
		# Instant Dodge-Cancel from attack!
		_attack_timer = 0.0
		_melee_area.monitoring = false
		_dash_timer = 0.22
		_dash_cd = GameState.get_dash_cooldown()
		velocity.x = facing * 21.5
		velocity.y = 0.0
		_vibrate(14)
		_spawn_afterimage()
		AudioManager.play_sfx("dash")

	if _dash_timer > 0.0:
		_dash_timer -= delta
	elif not _is_plunging:
		var target_vx := mv.x * 9.2
		velocity.x = move_toward(velocity.x, target_vx, delta * (72.0 if is_on_floor() else 46.0))
		if is_on_wall_only() and velocity.y < 0.0 and absf(mv.x) > 0.2:
			velocity.y = maxf(velocity.y - 11.0 * delta, -3.2)
		else:
			velocity.y -= 28.0 * delta

	if _jump_buffer > 0.0:
		if _coyote_timer > 0.0:
			velocity.y = 13.0
			_jumps_left = max_jumps - 1
			_coyote_timer = 0.0
			_jump_buffer = 0.0
			AudioManager.play_sfx("jump")
		elif is_on_wall_only():
			var wn := get_wall_normal()
			velocity.x = wn.x * 11.2
			velocity.y = 12.6
			facing = signf(wn.x)
			_jump_buffer = 0.0
			AudioManager.play_sfx("jump")
		elif _jumps_left > 0:
			velocity.y = 11.8
			_jumps_left -= 1
			_jump_buffer = 0.0
			AudioManager.play_sfx("double_jump")

	if _attack_buffer > 0.0 and _attack_timer <= 0.0:
		_attack_buffer = 0.0
		if not is_on_floor() and mv.y > 0.55:
			_trigger_plunge()
		elif mv.y < -0.55:
			_trigger_launcher()
		else:
			_trigger_combo_slash()

	if Input.is_action_just_pressed("shoot") and _shoot_cd <= 0.0:
		_shoot_cd = 0.24
		var aim := Vector3(mv.x, -mv.y, 0)
		if aim.length() < 0.25:
			aim = _find_auto_aim_dir()
		_fire_projectile("chakram", aim.normalized() * 22.0, 20.0 * GameState.get_ranged_multiplier())
		AudioManager.play_sfx("shoot")


func _process_land_vehicle(delta: float, mv: Vector2) -> void:
	if absf(mv.x) > 0.15:
		facing = signf(mv.x)

	if Input.is_action_just_pressed("dash") and _dash_cd <= 0.0:
		_dash_timer = 0.44
		_dash_cd = GameState.get_dash_cooldown() + 0.30
		AudioManager.play_sfx("dash")

	var max_spd := 27.5 if _dash_timer > 0.0 else 17.5
	if _dash_timer > 0.0:
		_dash_timer -= delta
		velocity.x = move_toward(velocity.x, facing * max_spd, delta * 58.0)
	else:
		velocity.x = move_toward(velocity.x, mv.x * max_spd, delta * 30.0)

	if is_on_floor():
		_coyote_timer = 0.12
	else:
		_coyote_timer -= delta

	if Input.is_action_just_pressed("jump") and _coyote_timer > 0.0:
		velocity.y = 13.0
		_coyote_timer = 0.0
		AudioManager.play_sfx("jump")
	else:
		velocity.y -= 28.0 * delta

	if (Input.is_action_pressed("shoot") or Input.is_action_pressed("attack")) and _shoot_cd <= 0.0:
		_shoot_cd = 0.16
		_fire_projectile("pulse", Vector3(facing * 27.0, 0, 0), 20.0 * GameState.get_ranged_multiplier())
		AudioManager.play_sfx("shoot")


func _process_diving(delta: float, mv: Vector2) -> void:
	if absf(mv.x) > 0.15:
		facing = signf(mv.x)

	var o2_rate := 1.5 if GameState.has_amulet("tide_walker") else 2.5
	var swim_mult := 1.3 if GameState.has_amulet("tide_walker") else 1.0
	oxygen -= delta * o2_rate
	if oxygen <= 0.0:
		oxygen = 0.0
		hp -= delta * 7.5
		if hp <= 0.0:
			hp = 0.0
			died.emit()

	if Input.is_action_just_pressed("dash") and _dash_cd <= 0.0:
		_dash_timer = 0.25
		_dash_cd = GameState.get_dash_cooldown()
		var dir := Vector3(mv.x, -mv.y, 0)
		if dir.length() < 0.2:
			dir = Vector3(facing, 0, 0)
		velocity = dir.normalized() * 17.0
		AudioManager.play_sfx("dash")

	if _dash_timer > 0.0:
		_dash_timer -= delta
	else:
		var target := Vector3(mv.x * 7.6 * swim_mult, -mv.y * 6.8 * swim_mult - 0.3, 0)
		velocity = velocity.move_toward(target, delta * 24.0)

	if Input.is_action_just_pressed("jump"):
		velocity.y = maxf(velocity.y + 6.5, 7.5)

	if Input.is_action_just_pressed("attack") and _attack_timer <= 0.0:
		_trigger_combo_slash()

	if Input.is_action_just_pressed("shoot") and _shoot_cd <= 0.0:
		_shoot_cd = 0.28
		_fire_projectile("harpoon", Vector3(facing * 17.5, -mv.y * 3.5, 0), 22.0 * GameState.get_ranged_multiplier())
		AudioManager.play_sfx("shoot")


func _process_submarine(delta: float, mv: Vector2) -> void:
	if absf(mv.x) > 0.15:
		facing = signf(mv.x)

	if Input.is_action_just_pressed("dash") and _dash_cd <= 0.0:
		_dash_timer = 0.35
		_dash_cd = GameState.get_dash_cooldown() + 0.2
		AudioManager.play_sfx("dash")

	var spd := 18.5 if _dash_timer > 0.0 else 11.8
	if _dash_timer > 0.0:
		_dash_timer -= delta

	velocity = velocity.move_toward(Vector3(mv.x * spd, -mv.y * 9.0, 0), delta * 25.0)

	if Input.is_action_just_pressed("attack") and _sonar_cd <= 0.0:
		_sonar_cd = 1.25
		_fire_projectile("sonar", Vector3.ZERO, 14.0 * GameState.get_ranged_multiplier())
		AudioManager.play_sfx("sonar")

	if Input.is_action_pressed("shoot") and _shoot_cd <= 0.0:
		_shoot_cd = 0.30
		_fire_projectile("torpedo", Vector3(facing * 19.0, 0, 0), 30.0 * GameState.get_ranged_multiplier())
		AudioManager.play_sfx("torpedo")


func _process_aircraft(delta: float, mv: Vector2) -> void:
	facing = 1.0
	if Input.is_action_just_pressed("dash") and _dash_cd <= 0.0:
		_dash_timer = 0.32
		_dash_cd = GameState.get_dash_cooldown()
		AudioManager.play_sfx("dash")

	var forward_spd := 22.5 if _dash_timer > 0.0 else 14.0
	if _dash_timer > 0.0:
		_dash_timer -= delta

	velocity = velocity.move_toward(Vector3(forward_spd + mv.x * 6.5, -mv.y * 10.5, 0), delta * 36.0)

	if Input.is_action_pressed("attack") and _shoot_cd <= 0.0:
		_shoot_cd = 0.13
		_fire_projectile("laser", Vector3(33.0, 0, 0), 17.0 * GameState.get_ranged_multiplier())
		AudioManager.play_sfx("shoot")

	if Input.is_action_just_pressed("shoot") and _sonar_cd <= 0.0:
		_sonar_cd = 0.62
		_fire_projectile("torpedo", Vector3(27.0, 0, 0), 36.0 * GameState.get_ranged_multiplier())
		AudioManager.play_sfx("torpedo")


func _trigger_combo_slash() -> void:
	_combo_step = (_combo_step % 3) + 1
	_combo_reset_timer = 0.65
	_attack_timer = 0.20 if _combo_step < 3 else 0.26
	_hit_this_swing.clear()
	_melee_area.position = Vector3(facing * 1.1, 0.1, 0)
	_melee_area.monitoring = true
	_set_blade_visible(true)
	if is_on_floor():
		velocity.x = facing * (4.5 if _combo_step < 3 else 8.0)

	var arc_col := Color(0.3, 0.95, 1.0) if _combo_step < 3 else Color(1.0, 0.85, 0.25)
	var arc_scale := 1.0 if _combo_step < 3 else 1.4
	MeshFactory.spawn_slash_arc(get_parent(), global_position, facing, arc_col, arc_scale)
	AudioManager.play_sfx("combo_finisher" if _combo_step == 3 else "slash")


func _trigger_launcher() -> void:
	_combo_step = 0
	_attack_timer = 0.24
	_hit_this_swing.clear()
	_melee_area.position = Vector3(facing * 0.95, 0.6, 0)
	_melee_area.monitoring = true
	_set_blade_visible(true)
	velocity.y = 11.2
	MeshFactory.spawn_slash_arc(get_parent(), global_position + Vector3(0, 0.4, 0), facing, Color(0.4, 1.0, 0.7), 1.25)
	AudioManager.play_sfx("combo_finisher")


func _trigger_plunge() -> void:
	_is_plunging = true
	_attack_timer = 0.55
	_hit_this_swing.clear()
	_melee_area.position = Vector3(0, -0.6, 0)
	_melee_area.monitoring = true
	_set_blade_visible(true)
	velocity.x = 0.0
	velocity.y = -24.0
	AudioManager.play_sfx("slash")


func _on_plunge_landed() -> void:
	_shake_strength = 0.35
	AudioManager.play_sfx("heavy_slam")
	MeshFactory.spawn_shock_ring(get_parent(), global_position - Vector3(0, 0.5, 0), Color(0.3, 0.95, 1.0), 4.0, 0.25)
	var dmg := 40.0 * GameState.get_weapon_multiplier()
	for node in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(node) and node.global_position.distance_to(global_position) <= 3.6:
			if node.has_method("take_damage"):
				node.take_damage(dmg, true, global_position)
				add_surge(10.0)


func _set_blade_visible(vis: bool) -> void:
	if _active_rig == null:
		return
	var arm := _active_rig.get_node_or_null("BodyPivot/WeaponArm")
	if arm == null:
		arm = _active_rig.get_node_or_null("WeaponArm")
	if arm:
		var blade := arm.get_node_or_null("EnergyBlade")
		if blade:
			blade.visible = vis


func _on_melee_hit_body(body: Node) -> void:
	if body in _hit_this_swing:
		return
	if body.has_method("take_damage"):
		_hit_this_swing.append(body)
		var base := 22.0
		if _combo_step == 2:
			base = 27.0
		elif _combo_step == 3:
			base = 40.0
		elif _is_plunging:
			base = 34.0
		var dmg := base * GameState.get_weapon_multiplier()
		body.take_damage(dmg, _combo_step == 3, global_position)
		add_surge(12.0 if _combo_step == 3 else 8.0)
		AudioManager.play_sfx("hit")
		_shake_strength = 0.22 if _combo_step == 3 else 0.12
		if _combo_step == 3:
			GameState.trigger_hitstop(0.045)
		GameState.combat_callout.emit("%d" % int(roundf(dmg)), body.global_position + Vector3(0, 1.0, 0), Color.WHITE)


func _on_melee_hit_area(area: Area3D) -> void:
	if area.has_method("trigger_by_projectile"):
		area.trigger_by_projectile()


func _fire_projectile(kind: String, vel: Vector3, dmg: float) -> void:
	var proj := Projectile.new()
	proj.setup(kind, vel, dmg, true)
	get_parent().add_child(proj)
	proj.global_position = global_position + Vector3(facing * 0.95, 0.1, 0)


func _spawn_afterimage() -> void:
	var ghost := MeshFactory.make_box(
		Vector3(0.55, 1.25, 0.35),
		MeshFactory.get_solid_mat(Color(0.25, 0.92, 1.0, 0.5), 0.1, 0.2, Color(0.25, 0.92, 1.0), 2.2, true),
		global_position
	)
	get_parent().add_child(ghost)
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "scale", Vector3(0.6, 0.6, 0.6), 0.22)
	tw.tween_callback(ghost.queue_free)


func _update_visuals(delta: float, mv: Vector2) -> void:
	_rig_container.rotation.y = lerpf(_rig_container.rotation.y, 0.0 if facing > 0 else PI, delta * 15.0)
	_headlamp.rotation_degrees.y = -90.0 if facing > 0 else 90.0
	_headlamp.position.x = facing * 0.45

	if _active_rig == null:
		return
	if mode == "aircraft":
		_active_rig.rotation_degrees.z = lerpf(_active_rig.rotation_degrees.z, clampf(velocity.y * 2.4, -28.0, 28.0), delta * 10.0)
		_active_rig.rotation_degrees.x = lerpf(_active_rig.rotation_degrees.x, 360.0 if _dash_timer > 0.0 else clampf(-velocity.y * 1.5, -20.0, 20.0), delta * 10.0)
	elif mode == "vehicle_land":
		_active_rig.rotation_degrees.z = lerpf(_active_rig.rotation_degrees.z, clampf(velocity.y * 1.6, -20.0, 24.0), delta * 10.0)
	elif mode == "submarine":
		var prop := _active_rig.get_node_or_null("Propeller")
		if prop:
			prop.rotation.x += delta * 18.0
		_active_rig.rotation_degrees.z = lerpf(_active_rig.rotation_degrees.z, clampf(velocity.y * 2.0, -22.0, 22.0), delta * 8.0)
	else:
		if _anim_player:
			if mode == "diving":
				_play_anim("swim")
			elif _parry_window > 0.0:
				_play_anim("parry")
			elif _attack_timer > 0.0:
				_play_anim("attack%d" % clampi(_combo_step, 1, 3))
			elif _dash_timer > 0.0:
				_play_anim("dash")
			elif not is_on_floor():
				_play_anim("jump" if velocity.y > 0.0 else "fall")
			elif absf(velocity.x) > 0.8:
				_play_anim("run")
			else:
				_play_anim("idle")
			return

		var body_pivot := _active_rig.get_node_or_null("BodyPivot")
		var hip_l := _active_rig.get_node_or_null("BodyPivot/HipL")
		var hip_r := _active_rig.get_node_or_null("BodyPivot/HipR")
		var knee_l := _active_rig.get_node_or_null("BodyPivot/HipL/KneeL")
		var knee_r := _active_rig.get_node_or_null("BodyPivot/HipR/KneeR")
		var arm_l := _active_rig.get_node_or_null("BodyPivot/ArmL")
		var arm_w := _active_rig.get_node_or_null("BodyPivot/WeaponArm")
		var cape_top := _active_rig.get_node_or_null("BodyPivot/CapeTop")
		var cape_tip := _active_rig.get_node_or_null("BodyPivot/CapeTop/CapeTip")

		if body_pivot:
			if mode == "diving":
				body_pivot.rotation_degrees.z = lerpf(body_pivot.rotation_degrees.z, -58.0 + clampf(velocity.y * 3.0, -25.0, 25.0), delta * 8.0)
			elif _is_plunging:
				body_pivot.rotation_degrees.z = lerpf(body_pivot.rotation_degrees.z, -35.0, delta * 14.0)
			else:
				var lean := -clampf(absf(velocity.x) * 1.6, 0.0, 18.0)
				body_pivot.rotation_degrees.z = lerpf(body_pivot.rotation_degrees.z, lean, delta * 12.0)

		if hip_l and hip_r and knee_l and knee_r:
			if mode == "diving":
				var kick := sin(_anim_t * 10.0) * 0.45
				hip_l.rotation.z = -0.3 + kick
				hip_r.rotation.z = -0.3 - kick
				knee_l.rotation.z = -0.2
				knee_r.rotation.z = -0.2
			elif not is_on_floor():
				hip_l.rotation.z = lerpf(hip_l.rotation.z, 0.55, delta * 12.0)
				hip_r.rotation.z = lerpf(hip_r.rotation.z, -0.35, delta * 12.0)
				knee_l.rotation.z = lerpf(knee_l.rotation.z, -0.85, delta * 12.0)
				knee_r.rotation.z = lerpf(knee_r.rotation.z, -0.45, delta * 12.0)
			elif absf(velocity.x) > 0.8:
				var ph := _anim_t * 14.0
				hip_l.rotation.z = sin(ph) * 0.72
				hip_r.rotation.z = -sin(ph) * 0.72
				knee_l.rotation.z = minf(0.0, -cos(ph) * 0.65)
				knee_r.rotation.z = minf(0.0, cos(ph) * 0.65)
			else:
				hip_l.rotation.z = lerpf(hip_l.rotation.z, 0.08, delta * 10.0)
				hip_r.rotation.z = lerpf(hip_r.rotation.z, -0.08, delta * 10.0)
				knee_l.rotation.z = lerpf(knee_l.rotation.z, 0.0, delta * 10.0)
				knee_r.rotation.z = lerpf(knee_r.rotation.z, 0.0, delta * 10.0)

		if arm_l and arm_w:
			if _parry_window > 0.0:
				arm_w.rotation.z = lerpf(arm_w.rotation.z, 1.35, delta * 22.0)
			elif _attack_timer > 0.0:
				var swing_dir := -1.2 if _combo_step == 2 else 1.5
				arm_w.rotation.z = lerpf(arm_w.rotation.z, swing_dir, delta * 26.0)
			elif absf(velocity.x) > 0.8 and is_on_floor():
				arm_l.rotation.z = -sin(_anim_t * 14.0) * 0.55
				arm_w.rotation.z = lerpf(arm_w.rotation.z, -0.35 + sin(_anim_t * 14.0) * 0.25, delta * 12.0)
			else:
				arm_l.rotation.z = lerpf(arm_l.rotation.z, sin(_anim_t * 2.5) * 0.06, delta * 8.0)
				arm_w.rotation.z = lerpf(arm_w.rotation.z, sin(_anim_t * 2.5) * 0.08, delta * 8.0)

		if cape_top and cape_tip:
			var speed_billow := clampf(absf(velocity.x) * 0.045, 0.0, 0.65)
			cape_top.rotation.z = -0.18 - speed_billow + sin(_anim_t * 6.5) * 0.12
			cape_tip.rotation.z = -0.15 - speed_billow * 0.6 + cos(_anim_t * 8.0) * 0.18


func _find_auto_aim_dir() -> Vector3:
	var best_dir := Vector3(facing, 0, 0)
	var best_dist := 18.0
	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node):
			continue
		var diff: Vector3 = node.global_position - global_position
		diff.z = 0.0
		if diff.x * facing <= 0.0:
			continue
		var d := diff.length()
		if d < best_dist and absf(diff.y) < d * 0.65:
			best_dist = d
			best_dir = diff.normalized()
	return best_dir


func _vibrate(ms: int) -> void:
	if bool(GameState.settings.get("haptics_enabled", true)):
		Input.vibrate_handheld(ms)


func _update_camera(delta: float) -> void:
	_cam_look_x = lerpf(_cam_look_x, facing * absf(_cam_target.x), delta * 3.2)
	var speed_zoom := clampf(velocity.length() * 0.14, 0.0, 3.2)
	var goal_x := global_position.x + _cam_look_x
	var goal_z := _cam_target.z + speed_zoom

	# Platformer vertical deadzone: ignores small hops, tracks real falls/climbs smoothly
	var goal_y := _cam_world_pos.y
	var target_y := global_position.y + _cam_target.y
	if is_on_floor() or mode != "foot" or absf(target_y - _cam_world_pos.y) > 1.4:
		goal_y = target_y

	_cam_world_pos.x = lerpf(_cam_world_pos.x, goal_x, delta * 6.8)
	_cam_world_pos.y = lerpf(_cam_world_pos.y, goal_y, delta * (5.2 if is_on_floor() else 3.2))
	_cam_world_pos.z = lerpf(_cam_world_pos.z, goal_z, delta * 4.0)
	_camera.global_position = _cam_world_pos

	if _shake_strength > 0.01 and bool(GameState.settings.get("screen_shake", true)):
		_camera.h_offset = randf_range(-_shake_strength, _shake_strength)
		_camera.v_offset = randf_range(-_shake_strength, _shake_strength)
		_shake_strength = move_toward(_shake_strength, 0.0, delta * 1.9)
	else:
		_camera.h_offset = 0.0
		_camera.v_offset = 0.0


func _sync_telemetry() -> void:
	GameState.update_player_telemetry(hp, max_hp, oxygen, max_oxygen, surge, elixirs, max_elixirs, _has_shadow_anchor, global_position, mode)
