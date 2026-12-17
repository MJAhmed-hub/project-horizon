class_name PlayerController
extends CharacterBody3D
## Unified 2.5D controller supporting On-Foot, Land Vehicle, Diving, Submarine, and Aircraft modes.

signal died
signal interact_pressed

var mode: String = "foot"
var hp: float = 100.0
var max_hp: float = 100.0
var oxygen: float = 100.0
var max_oxygen: float = 100.0
var energy: float = 100.0

var facing: float = 1.0
var virtual_move: Vector2 = Vector2.ZERO
var safe_return_pos: Vector3 = Vector3(0, 3, 0)

var _coyote_timer: float = 0.0
var _jump_buffer: float = 0.0
var _jumps_left: int = 2
var _dash_timer: float = 0.0
var _dash_cd: float = 0.0
var _invuln_timer: float = 0.0
var _attack_timer: float = 0.0
var _shoot_cd: float = 0.0
var _sonar_cd: float = 0.0
var _water_depth_count: int = 0
var _shake_strength: float = 0.0
var _anim_t: float = 0.0

var _rig_container: Node3D
var _active_rig: Node3D
var _col_shape: CollisionShape3D
var _melee_area: Area3D
var _headlamp: SpotLight3D
var _camera: Camera3D
var _cam_target: Vector3 = Vector3(0, 2, 13.5)


func _ready() -> void:
	collision_layer = 2 # Layer 2: Player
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

	_melee_area = Area3D.new()
	_melee_area.collision_layer = 0
	_melee_area.collision_mask = 4 # Enemy
	_melee_area.monitoring = false
	var m_shape := CollisionShape3D.new()
	var m_box := BoxShape3D.new()
	m_box.size = Vector3(1.6, 1.3, 1.2)
	m_shape.shape = m_box
	_melee_area.position = Vector3(1.0, 0.1, 0)
	_melee_area.add_child(m_shape)
	_melee_area.body_entered.connect(_on_melee_hit)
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

	_camera = Camera3D.new()
	_camera.fov = 46.0
	_camera.far = 160.0
	_camera.current = true
	_camera.position = Vector3(2.0, 2.0, 14.0)
	add_child(_camera)

	set_mode("foot")


func set_mode(new_mode: String) -> void:
	mode = new_mode
	for c in _rig_container.get_children():
		c.queue_free()

	var is_vehicle := mode in ["vehicle_land", "submarine", "aircraft"]
	max_hp = GameState.get_vehicle_max_hp() if is_vehicle else GameState.get_max_hp()
	hp = max_hp
	max_oxygen = GameState.get_max_oxygen()
	oxygen = max_oxygen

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
	_sync_telemetry()


func enter_water() -> void:
	_water_depth_count += 1
	if mode == "foot":
		mode = "diving"
		_headlamp.visible = true
		_sync_telemetry()


func exit_water() -> void:
	_water_depth_count = maxi(0, _water_depth_count - 1)
	if _water_depth_count == 0 and mode == "diving":
		mode = "foot"
		oxygen = max_oxygen
		_headlamp.visible = (GameState.get_stage_info(GameState.current_stage_index).get("chapter", 1) == 4)
		velocity.y = maxf(velocity.y, 9.0)
		_sync_telemetry()


func refill_oxygen(amount: float) -> void:
	oxygen = minf(max_oxygen, oxygen + amount)
	_sync_telemetry()


func heal(amount: float) -> void:
	hp = minf(max_hp, hp + amount)
	_sync_telemetry()


func take_damage(amount: float) -> void:
	if _invuln_timer > 0.0 or _dash_timer > 0.0:
		return
	hp -= amount
	_invuln_timer = 0.65
	_shake_strength = 0.45
	AudioManager.play_sfx("hurt")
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
	if _attack_timer > 0.0:
		_attack_timer -= delta
		if _attack_timer <= 0.0:
			_melee_area.monitoring = false
			_set_blade_visible(false)

	energy = minf(100.0, energy + delta * 18.0)

	if Input.is_action_just_pressed("interact"):
		interact_pressed.emit()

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

	if is_on_floor() and mode in ["foot", "vehicle_land"]:
		safe_return_pos = global_position + Vector3(0, 1.0, 0)

	if global_position.y < -36.0:
		take_damage(30.0)
		if hp > 0.0:
			global_position = safe_return_pos
			velocity = Vector3.ZERO

	_update_visuals(delta, mv)
	_update_camera(delta)
	_sync_telemetry()


func _process_foot(delta: float, mv: Vector2) -> void:
	if absf(mv.x) > 0.15 and _dash_timer <= 0.0:
		facing = signf(mv.x)

	if is_on_floor():
		_coyote_timer = 0.12
		_jumps_left = 2
	else:
		_coyote_timer -= delta

	if Input.is_action_just_pressed("jump"):
		_jump_buffer = 0.12
	else:
		_jump_buffer -= delta

	if Input.is_action_just_pressed("dash") and _dash_cd <= 0.0:
		_dash_timer = 0.20
		_dash_cd = GameState.get_dash_cooldown()
		velocity.x = facing * 19.5
		velocity.y = 0.0
		AudioManager.play_sfx("dash")

	if _dash_timer > 0.0:
		_dash_timer -= delta
	else:
		var target_vx := mv.x * 8.6
		velocity.x = move_toward(velocity.x, target_vx, delta * (65.0 if is_on_floor() else 42.0))
		if is_on_wall_only() and velocity.y < 0.0 and absf(mv.x) > 0.2:
			velocity.y = maxf(velocity.y - 12.0 * delta, -3.5)
		else:
			velocity.y -= 28.0 * delta

	if _jump_buffer > 0.0:
		if _coyote_timer > 0.0:
			velocity.y = 12.8
			_jumps_left = 1
			_coyote_timer = 0.0
			_jump_buffer = 0.0
			AudioManager.play_sfx("jump")
		elif is_on_wall_only():
			var wn := get_wall_normal()
			velocity.x = wn.x * 10.5
			velocity.y = 12.2
			facing = signf(wn.x)
			_jump_buffer = 0.0
			AudioManager.play_sfx("jump")
		elif _jumps_left > 0:
			velocity.y = 11.6
			_jumps_left -= 1
			_jump_buffer = 0.0
			AudioManager.play_sfx("double_jump")

	if Input.is_action_just_pressed("attack") and _attack_timer <= 0.0:
		_trigger_melee()

	if Input.is_action_just_pressed("shoot") and _shoot_cd <= 0.0:
		_shoot_cd = 0.24
		_fire_projectile("pulse", Vector3(facing * 20.0, 0, 0), 16.0 * GameState.get_weapon_multiplier())
		AudioManager.play_sfx("shoot")


func _process_land_vehicle(delta: float, mv: Vector2) -> void:
	if absf(mv.x) > 0.15:
		facing = signf(mv.x)

	if Input.is_action_just_pressed("dash") and _dash_cd <= 0.0:
		_dash_timer = 0.42
		_dash_cd = GameState.get_dash_cooldown() + 0.35
		AudioManager.play_sfx("dash")

	var max_spd := 26.0 if _dash_timer > 0.0 else 16.5
	if _dash_timer > 0.0:
		_dash_timer -= delta
		velocity.x = move_toward(velocity.x, facing * max_spd, delta * 55.0)
	else:
		var target := mv.x * max_spd
		velocity.x = move_toward(velocity.x, target, delta * 28.0)

	if is_on_floor():
		_coyote_timer = 0.10
	else:
		_coyote_timer -= delta

	if Input.is_action_just_pressed("jump") and _coyote_timer > 0.0:
		velocity.y = 12.6
		_coyote_timer = 0.0
		AudioManager.play_sfx("jump")
	else:
		velocity.y -= 28.0 * delta

	if (Input.is_action_pressed("shoot") or Input.is_action_pressed("attack")) and _shoot_cd <= 0.0:
		_shoot_cd = 0.16
		_fire_projectile("pulse", Vector3(facing * 26.0, 0, 0), 18.0 * GameState.get_weapon_multiplier())
		AudioManager.play_sfx("shoot")


func _process_diving(delta: float, mv: Vector2) -> void:
	if absf(mv.x) > 0.15:
		facing = signf(mv.x)

	# Oxygen drain underwater
	oxygen -= delta * 2.5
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
		velocity = dir.normalized() * 16.0
		AudioManager.play_sfx("dash")

	if _dash_timer > 0.0:
		_dash_timer -= delta
	else:
		var target := Vector3(mv.x * 7.2, -mv.y * 6.5 - 0.35, 0)
		velocity = velocity.move_toward(target, delta * 22.0)

	if Input.is_action_just_pressed("jump"):
		velocity.y = maxf(velocity.y + 6.5, 7.5)

	if Input.is_action_just_pressed("attack") and _attack_timer <= 0.0:
		_trigger_melee()

	if Input.is_action_just_pressed("shoot") and _shoot_cd <= 0.0:
		_shoot_cd = 0.30
		_fire_projectile("harpoon", Vector3(facing * 16.5, -mv.y * 3.0, 0), 20.0 * GameState.get_weapon_multiplier())
		AudioManager.play_sfx("shoot")


func _process_submarine(delta: float, mv: Vector2) -> void:
	if absf(mv.x) > 0.15:
		facing = signf(mv.x)

	if Input.is_action_just_pressed("dash") and _dash_cd <= 0.0:
		_dash_timer = 0.35
		_dash_cd = GameState.get_dash_cooldown() + 0.2
		AudioManager.play_sfx("dash")

	var spd := 18.0 if _dash_timer > 0.0 else 11.2
	if _dash_timer > 0.0:
		_dash_timer -= delta

	var target := Vector3(mv.x * spd, -mv.y * 8.5, 0)
	velocity = velocity.move_toward(target, delta * 24.0)

	if Input.is_action_just_pressed("attack") and _sonar_cd <= 0.0:
		_sonar_cd = 1.4
		_fire_projectile("sonar", Vector3.ZERO, 12.0 * GameState.get_weapon_multiplier())
		AudioManager.play_sfx("sonar")

	if Input.is_action_pressed("shoot") and _shoot_cd <= 0.0:
		_shoot_cd = 0.32
		_fire_projectile("torpedo", Vector3(facing * 18.0, 0, 0), 28.0 * GameState.get_weapon_multiplier())
		AudioManager.play_sfx("torpedo")


func _process_aircraft(delta: float, mv: Vector2) -> void:
	facing = 1.0 # Side-scrolling forward flight
	if Input.is_action_just_pressed("dash") and _dash_cd <= 0.0:
		_dash_timer = 0.32
		_dash_cd = GameState.get_dash_cooldown()
		AudioManager.play_sfx("dash")

	var forward_spd := 22.0 if _dash_timer > 0.0 else 13.5
	if _dash_timer > 0.0:
		_dash_timer -= delta

	var vx := forward_spd + mv.x * 6.5
	var vy := -mv.y * 10.0
	velocity = velocity.move_toward(Vector3(vx, vy, 0), delta * 34.0)

	if Input.is_action_pressed("attack") and _shoot_cd <= 0.0:
		_shoot_cd = 0.14
		_fire_projectile("laser", Vector3(32.0, 0, 0), 16.0 * GameState.get_weapon_multiplier())
		AudioManager.play_sfx("shoot")

	if Input.is_action_just_pressed("shoot") and _sonar_cd <= 0.0:
		_sonar_cd = 0.65
		_fire_projectile("torpedo", Vector3(26.0, 0, 0), 34.0 * GameState.get_weapon_multiplier())
		AudioManager.play_sfx("torpedo")


func _trigger_melee() -> void:
	_attack_timer = 0.22
	_melee_area.position = Vector3(facing * 1.0, 0.1, 0)
	_melee_area.monitoring = true
	_set_blade_visible(true)
	AudioManager.play_sfx("slash")


func _set_blade_visible(vis: bool) -> void:
	if _active_rig == null:
		return
	var arm := _active_rig.get_node_or_null("WeaponArm")
	if arm:
		var blade := arm.get_node_or_null("EnergyBlade")
		if blade:
			blade.visible = vis


func _on_melee_hit(body: Node) -> void:
	if body.has_method("take_damage"):
		body.take_damage(26.0 * GameState.get_weapon_multiplier())
		AudioManager.play_sfx("hit")
		_shake_strength = 0.18


func _fire_projectile(kind: String, vel: Vector3, dmg: float) -> void:
	var proj := Projectile.new()
	proj.setup(kind, vel, dmg, true)
	get_parent().add_child(proj)
	proj.global_position = global_position + Vector3(facing * 0.95, 0.1, 0)


func _update_visuals(delta: float, mv: Vector2) -> void:
	_rig_container.rotation.y = lerpf(_rig_container.rotation.y, 0.0 if facing > 0 else PI, delta * 14.0)
	_headlamp.rotation_degrees.y = -90.0 if facing > 0 else 90.0
	_headlamp.position.x = facing * 0.45

	if _active_rig == null:
		return
	if mode == "aircraft":
		_active_rig.rotation_degrees.z = lerpf(_active_rig.rotation_degrees.z, clampf(velocity.y * 2.4, -28.0, 28.0), delta * 10.0)
		_active_rig.rotation_degrees.x = lerpf(_active_rig.rotation_degrees.x, 360.0 if _dash_timer > 0.0 else clampf(-velocity.y * 1.5, -20.0, 20.0), delta * 10.0)
	elif mode == "vehicle_land":
		var tilt := clampf(velocity.y * 1.6, -20.0, 24.0)
		_active_rig.rotation_degrees.z = lerpf(_active_rig.rotation_degrees.z, tilt, delta * 10.0)
	elif mode == "submarine":
		var prop := _active_rig.get_node_or_null("Propeller")
		if prop:
			prop.rotation.x += delta * 18.0
		_active_rig.rotation_degrees.z = lerpf(_active_rig.rotation_degrees.z, clampf(velocity.y * 2.0, -22.0, 22.0), delta * 8.0)
	else:
		var leg_l := _active_rig.get_node_or_null("LegL")
		var leg_r := _active_rig.get_node_or_null("LegR")
		if leg_l and leg_r:
			var swing := sin(_anim_t * 14.0) * 0.55 if absf(mv.x) > 0.2 and is_on_floor() else 0.0
			leg_l.rotation.z = swing
			leg_r.rotation.z = -swing


func _update_camera(delta: float) -> void:
	var target := _cam_target
	target.x = facing * absf(_cam_target.x)
	_camera.position = _camera.position.lerp(target, delta * 4.5)
	if _shake_strength > 0.01 and bool(GameState.settings.get("screen_shake", true)):
		_camera.h_offset = randf_range(-_shake_strength, _shake_strength)
		_camera.v_offset = randf_range(-_shake_strength, _shake_strength)
		_shake_strength = move_toward(_shake_strength, 0.0, delta * 1.8)
	else:
		_camera.h_offset = 0.0
		_camera.v_offset = 0.0


func _sync_telemetry() -> void:
	GameState.update_player_telemetry(hp, max_hp, oxygen, max_oxygen, energy, mode)
