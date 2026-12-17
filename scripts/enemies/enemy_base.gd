class_name EnemyBase
extends CharacterBody3D
## 2.5D Enemy AI with Lost Crown attack windups, Golden/Crimson parry telegraphs, stagger, and knockback.

var enemy_type: String = "temple_guard"
var hp: float = 55.0
var max_hp: float = 55.0
var speed: float = 3.8
var contact_damage: float = 16.0
var core_reward: int = 10

var _origin: Vector3 = Vector3.ZERO
var _dir: float = -1.0
var _patrol_range: float = 5.5
var _shoot_cd: float = 1.6
var _attack_cd: float = 1.2
var _windup_timer: float = 0.0
var _strike_timer: float = 0.0
var _stagger_timer: float = 0.0
var _unblockable_next: bool = false
var _flash_timer: float = 0.0
var _anim_t: float = 0.0

var _visual: Node3D
var _glint_mesh: MeshInstance3D
var _hp_bar_mesh: MeshInstance3D
var _player_ref: PlayerController = null


func setup(p_type: String, p_patrol: float = 5.5) -> void:
	enemy_type = p_type
	_patrol_range = p_patrol

	collision_layer = 4 # Enemy
	collision_mask = 1 | 2 # World + Player

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	_visual = Node3D.new()

	match enemy_type:
		"temple_guard":
			hp = 64.0
			speed = 4.2
			contact_damage = 18.0
			core_reward = 12
			box.size = Vector3(0.95, 1.65, 0.9)
			var armor_mat := MeshFactory.get_solid_mat(Color(0.38, 0.22, 0.14), 0.55, 0.42)
			var gold_mat := MeshFactory.get_solid_mat(Color(0.84, 0.62, 0.20), 0.8, 0.28)
			var crimson := MeshFactory.get_solid_mat(Color(0.75, 0.15, 0.14), 0.15, 0.65)
			var eye_mat := MeshFactory.get_solid_mat(Color(1.0, 0.35, 0.1), 0.1, 0.2, Color(1.0, 0.35, 0.1), 2.8)
			_visual.add_child(MeshFactory.make_capsule(0.28, 0.82, armor_mat, Vector3(0, 0.1, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.30, 0.42, 0.42), crimson, Vector3(0, -0.25, 0)))
			_visual.add_child(MeshFactory.make_sphere(0.22, gold_mat, Vector3(0, 0.72, 0)))
			_visual.add_child(MeshFactory.make_cylinder(0.03, 0.08, 0.32, gold_mat, Vector3(0, 0.92, 0.18), Vector3(18, 0, 0)))
			_visual.add_child(MeshFactory.make_cylinder(0.03, 0.08, 0.32, gold_mat, Vector3(0, 0.92, -0.18), Vector3(-18, 0, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.18, 0.07, 0.26), eye_mat, Vector3(-0.18, 0.74, 0)))
			_visual.add_child(MeshFactory.make_capsule(0.11, 0.48, armor_mat, Vector3(-0.08, -0.52, 0.14)))
			_visual.add_child(MeshFactory.make_capsule(0.11, 0.48, armor_mat, Vector3(0.08, -0.52, -0.14)))
			_visual.add_child(MeshFactory.make_cylinder(0.04, 0.04, 1.55, gold_mat, Vector3(-0.35, 0.18, 0.28), Vector3(0, 0, 52)))
			_visual.add_child(MeshFactory.make_sphere(0.12, eye_mat, Vector3(-0.92, 0.62, 0.28)))
		"jungle_drone":
			hp = 42.0
			speed = 4.6
			contact_damage = 14.0
			core_reward = 11
			box.size = Vector3(1.0, 0.9, 0.9)
			var hull := MeshFactory.get_textured_mat("jungle_stone")
			var gold := MeshFactory.get_solid_mat(Color(0.86, 0.66, 0.24), 0.75, 0.3)
			var eye := MeshFactory.get_solid_mat(Color(1.0, 0.25, 0.2), 0.1, 0.2, Color(1.0, 0.2, 0.15), 3.0)
			_visual.add_child(MeshFactory.make_sphere(0.42, hull))
			_visual.add_child(MeshFactory.make_box(Vector3(1.05, 0.12, 0.26), gold, Vector3(0, 0.38, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.26, 0.12, 1.05), gold, Vector3(0, 0.38, 0)))
			_visual.add_child(MeshFactory.make_sphere(0.18, eye, Vector3(-0.38, 0, 0)))
		"sea_jelly":
			hp = 38.0
			speed = 2.4
			contact_damage = 18.0
			core_reward = 10
			box.size = Vector3(1.0, 1.2, 0.9)
			var cap_mat := MeshFactory.get_solid_mat(Color(0.32, 0.85, 1.0, 0.72), 0.1, 0.15, Color(0.25, 0.88, 1.0), 2.4, true)
			var core_j := MeshFactory.get_solid_mat(Color(0.95, 0.45, 0.95), 0.1, 0.2, Color(0.95, 0.45, 0.95), 3.2)
			_visual.add_child(MeshFactory.make_sphere(0.54, cap_mat, Vector3(0, 0.25, 0), Vector3(1.05, 0.72, 1.05)))
			_visual.add_child(MeshFactory.make_sphere(0.22, core_j, Vector3(0, 0.22, 0)))
			for ti in range(4):
				var ox := -0.24 + float(ti) * 0.16
				_visual.add_child(MeshFactory.make_capsule(0.045, 0.78, cap_mat, Vector3(ox, -0.35, 0)))
		"abyss_shark":
			hp = 74.0
			speed = 6.2
			contact_damage = 22.0
			core_reward = 15
			box.size = Vector3(1.8, 0.85, 0.9)
			var skin := MeshFactory.get_solid_mat(Color(0.14, 0.22, 0.34), 0.35, 0.42)
			var belly := MeshFactory.get_solid_mat(Color(0.45, 0.60, 0.72), 0.2, 0.5)
			var fin := MeshFactory.get_solid_mat(Color(0.25, 0.92, 1.0), 0.1, 0.2, Color(0.25, 0.92, 1.0), 2.6)
			_visual.add_child(MeshFactory.make_capsule(0.36, 1.35, skin, Vector3.ZERO, Vector3(0, 0, 90)))
			_visual.add_child(MeshFactory.make_capsule(0.28, 1.10, belly, Vector3(0, -0.10, 0), Vector3(0, 0, 90)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.42, 0.52, 0.10), skin, Vector3(0.08, 0.48, 0), Vector3(0, 0, -28)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.45, 0.65, 0.10), skin, Vector3(0.95, 0.05, 0), Vector3(0, 0, 22)))
			_visual.add_child(MeshFactory.make_sphere(0.10, fin, Vector3(-0.65, 0.12, 0.22)))
		"sky_interceptor":
			hp = 50.0
			speed = 6.6
			contact_damage = 18.0
			core_reward = 14
			box.size = Vector3(1.5, 0.8, 0.9)
			var jet := MeshFactory.get_solid_mat(Color(0.28, 0.18, 0.34), 0.72, 0.25)
			var core := MeshFactory.get_solid_mat(Color(1.0, 0.35, 0.2), 0.1, 0.2, Color(1.0, 0.35, 0.2), 3.0)
			_visual.add_child(MeshFactory.make_capsule(0.22, 1.35, jet, Vector3.ZERO, Vector3(0, 0, 90)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.55, 0.08, 1.75), jet))
			_visual.add_child(MeshFactory.make_sphere(0.18, core, Vector3(0.68, 0, 0)))
		"sky_turret":
			hp = 68.0
			speed = 0.0
			contact_damage = 14.0
			core_reward = 15
			box.size = Vector3(1.2, 1.2, 1.0)
			var metal := MeshFactory.get_textured_mat("sky_metal")
			var glow := MeshFactory.get_solid_mat(Color(1.0, 0.2, 0.2), 0.1, 0.2, Color(1.0, 0.2, 0.2), 2.8)
			_visual.add_child(MeshFactory.make_cylinder(0.45, 0.62, 0.85, metal))
			_visual.add_child(MeshFactory.make_cylinder(0.10, 0.12, 0.95, metal, Vector3(-0.58, 0.22, 0), Vector3(0, 0, 90)))
			_visual.add_child(MeshFactory.make_sphere(0.22, glow, Vector3(0, 0.55, 0)))
		"sentinel_mech":
			hp = 135.0
			speed = 3.4
			contact_damage = 26.0
			core_reward = 24
			box.size = Vector3(1.3, 2.0, 1.1)
			var obs := MeshFactory.get_textured_mat("obsidian_tech")
			var neon := MeshFactory.get_solid_mat(Color(0.95, 0.25, 0.75), 0.1, 0.2, Color(0.95, 0.25, 0.75), 3.4)
			_visual.add_child(MeshFactory.make_capsule(0.42, 0.95, obs, Vector3(0, 0.25, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.45, 0.42, 1.15), obs, Vector3(0, 0.65, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.28, 0.18, 0.45), neon, Vector3(-0.34, 0.68, 0)))
			_visual.add_child(MeshFactory.make_capsule(0.16, 0.62, obs, Vector3(-0.12, -0.65, 0.26)))
			_visual.add_child(MeshFactory.make_capsule(0.16, 0.62, obs, Vector3(0.12, -0.65, -0.26)))

	max_hp = hp
	col.shape = box
	add_child(col)
	add_child(_visual)

	_glint_mesh = MeshFactory.make_sphere(
		0.28,
		MeshFactory.get_solid_mat(Color(1.0, 0.85, 0.2), 0.1, 0.1, Color(1.0, 0.85, 0.2), 3.8),
		Vector3(0, 1.35, 0)
	)
	_glint_mesh.visible = false
	add_child(_glint_mesh)

	_hp_bar_mesh = MeshFactory.make_box(
		Vector3(1.2, 0.12, 0.12),
		MeshFactory.get_solid_mat(Color(0.95, 0.25, 0.25), 0.1, 0.4, Color(0.95, 0.2, 0.2), 1.4),
		Vector3(0, 1.15, 0)
	)
	_hp_bar_mesh.visible = false
	add_child(_hp_bar_mesh)


func _ready() -> void:
	add_to_group("enemies")
	_origin = global_position
	_shoot_cd = randf_range(0.8, 2.0)


func _physics_process(delta: float) -> void:
	_anim_t += delta
	if _flash_timer > 0.0:
		_flash_timer -= delta
		_visual.visible = int(_flash_timer * 25.0) % 2 == 0
	else:
		_visual.visible = true

	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("player") as PlayerController

	var is_ground := enemy_type in ["temple_guard", "sentinel_mech"]
	if is_ground:
		velocity.y -= 28.0 * delta

	if _stagger_timer > 0.0:
		_stagger_timer -= delta
		_glint_mesh.visible = false
		velocity.x = lerpf(velocity.x, 0.0, delta * 8.0)
		move_and_slide()
		position.z = 0.0
		return

	var dist_to_player := 999.0
	var to_player := Vector3.LEFT
	if _player_ref:
		to_player = _player_ref.global_position - global_position
		dist_to_player = to_player.length()

	if _attack_cd > 0.0:
		_attack_cd -= delta

	if _windup_timer > 0.0:
		_windup_timer -= delta
		velocity.x = lerpf(velocity.x, 0.0, delta * 10.0)
		_glint_mesh.visible = true
		_glint_mesh.scale = Vector3.ONE * (1.0 + sin(_anim_t * 25.0) * 0.25)
		if _windup_timer <= 0.0:
			_glint_mesh.visible = false
			_strike_timer = 0.26
			velocity.x = _dir * speed * 2.9
			if enemy_type == "abyss_shark":
				velocity.y = clampf(to_player.y * 2.5, -5.0, 5.0)
	elif _strike_timer > 0.0:
		_strike_timer -= delta
		if dist_to_player < 1.85 and _player_ref:
			_strike_timer = 0.0
			if not _player_ref.try_parry_incoming(global_position, _unblockable_next, self):
				_player_ref.take_damage(contact_damage * (1.35 if _unblockable_next else 1.0), _unblockable_next, global_position)
	elif speed > 0.0:
		if dist_to_player < 4.0 and _attack_cd <= 0.0 and enemy_type in ["temple_guard", "abyss_shark", "sentinel_mech"]:
			_dir = signf(to_player.x) if absf(to_player.x) > 0.2 else _dir
			_unblockable_next = (enemy_type == "sentinel_mech" and randf() < 0.4)
			var glint_col := Color(1.0, 0.15, 0.2) if _unblockable_next else Color(1.0, 0.85, 0.2)
			_glint_mesh.material_override = MeshFactory.get_solid_mat(glint_col, 0.1, 0.1, glint_col, 3.8)
			_windup_timer = 0.46
			_attack_cd = 1.65
			AudioManager.play_sfx("enemy_glint")
		elif dist_to_player < 13.0 and enemy_type in ["temple_guard", "abyss_shark", "sentinel_mech"]:
			_dir = signf(to_player.x) if absf(to_player.x) > 0.3 else _dir
			velocity.x = _dir * speed * 1.25
			if enemy_type == "abyss_shark":
				velocity.y = clampf(to_player.y * 2.0, -4.5, 4.5)
		else:
			if absf(global_position.x - _origin.x) > _patrol_range:
				_dir = signf(_origin.x - global_position.x)
			velocity.x = _dir * speed
			if enemy_type in ["jungle_drone", "sea_jelly", "sky_interceptor"]:
				velocity.y = sin(_anim_t * 3.0) * 1.6
	else:
		velocity = Vector3.ZERO

	_visual.rotation.y = 0.0 if _dir < 0 else PI
	move_and_slide()
	position.z = 0.0

	if is_on_wall() and speed > 0.0:
		_dir = -_dir

	if enemy_type in ["jungle_drone", "sky_interceptor", "sky_turret", "sentinel_mech"] and dist_to_player < 18.0:
		_shoot_cd -= delta
		if _shoot_cd <= 0.0 and _player_ref:
			_shoot_cd = 1.5 if enemy_type == "sentinel_mech" else 1.85
			var aim := (_player_ref.global_position - global_position)
			aim.z = 0.0
			if aim.length() > 0.1:
				var bolt := Projectile.new()
				bolt.setup("enemy_bolt", aim.normalized() * 12.5, contact_damage * 0.85, false, false)
				get_parent().add_child(bolt)
				bolt.global_position = global_position + aim.normalized() * 0.9

	for i in range(get_slide_collision_count()):
		var c := get_slide_collision(i)
		var b := c.get_collider()
		if b is PlayerController:
			var p := b as PlayerController
			if p.mode == "vehicle_land" and p._dash_timer > 0.0:
				take_damage(55.0, true, p.global_position)
			elif not p.try_parry_incoming(global_position, _unblockable_next, self):
				p.take_damage(contact_damage, _unblockable_next, global_position)


func on_parried(counter_damage: float) -> void:
	_windup_timer = 0.0
	_strike_timer = 0.0
	_glint_mesh.visible = false
	_stagger_timer = 1.75
	take_damage(counter_damage, true, _player_ref.global_position if _player_ref else global_position)


func take_damage(amount: float, heavy: bool = false, from_pos: Vector3 = Vector3.ZERO) -> void:
	hp -= amount
	_flash_timer = 0.22
	_hp_bar_mesh.visible = true
	_hp_bar_mesh.scale.x = maxf(0.05, hp / max_hp)
	if heavy and from_pos != Vector3.ZERO:
		velocity.x = signf(global_position.x - from_pos.x) * 8.5
		if enemy_type in ["temple_guard", "sentinel_mech"]:
			velocity.y = 5.5
	AudioManager.play_sfx("hit")
	if hp <= 0.0:
		_die()


func _die() -> void:
	AudioManager.play_sfx("explosion", 0.12)
	MeshFactory.spawn_shock_ring(get_parent(), global_position, Color(1.0, 0.5, 0.2), 2.4, 0.22)
	GameState.add_cores(core_reward)
	queue_free()
