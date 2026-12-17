class_name EnemyBase
extends CharacterBody3D
## Multi-archetype 2.5D enemy AI covering land, underwater, aerial, and underground chapters.

var enemy_type: String = "temple_guard"
var hp: float = 45.0
var max_hp: float = 45.0
var speed: float = 3.8
var contact_damage: float = 16.0
var core_reward: int = 8

var _origin: Vector3 = Vector3.ZERO
var _dir: float = -1.0
var _patrol_range: float = 5.5
var _shoot_cd: float = 1.6
var _flash_timer: float = 0.0
var _anim_t: float = 0.0
var _visual: Node3D
var _player_ref: PlayerController = null


func setup(p_type: String, p_patrol: float = 5.5) -> void:
	enemy_type = p_type
	_patrol_range = p_patrol

	collision_layer = 4 # Layer 3: Enemy
	collision_mask = 1 | 2 # World + Player

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	_visual = Node3D.new()

	match enemy_type:
		"temple_guard":
			hp = 52.0
			speed = 4.0
			contact_damage = 16.0
			core_reward = 10
			box.size = Vector3(0.9, 1.6, 0.9)
			var body_mat := MeshFactory.get_solid_mat(Color(0.45, 0.25, 0.16), 0.35, 0.6)
			var eye_mat := MeshFactory.get_solid_mat(Color(1.0, 0.35, 0.1), 0.1, 0.2, Color(1.0, 0.35, 0.1), 2.5)
			_visual.add_child(MeshFactory.make_box(Vector3(0.7, 1.2, 0.55), body_mat))
			_visual.add_child(MeshFactory.make_box(Vector3(0.45, 0.38, 0.45), body_mat, Vector3(0, 0.78, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.32, 0.10, 0.32), eye_mat, Vector3(-0.14, 0.80, 0)))
		"jungle_drone":
			hp = 38.0
			speed = 4.6
			contact_damage = 14.0
			core_reward = 10
			box.size = Vector3(1.0, 0.9, 0.9)
			var hull := MeshFactory.get_solid_mat(Color(0.24, 0.34, 0.28), 0.65, 0.35)
			var eye := MeshFactory.get_solid_mat(Color(1.0, 0.25, 0.2), 0.1, 0.2, Color(1.0, 0.2, 0.15), 2.8)
			_visual.add_child(MeshFactory.make_sphere(0.48, hull))
			_visual.add_child(MeshFactory.make_sphere(0.18, eye, Vector3(-0.38, 0, 0)))
		"sea_jelly":
			hp = 36.0
			speed = 2.4
			contact_damage = 18.0
			core_reward = 9
			box.size = Vector3(1.0, 1.2, 0.9)
			var cap_mat := MeshFactory.get_solid_mat(Color(0.3, 0.85, 1.0, 0.85), 0.1, 0.2, Color(0.3, 0.85, 1.0), 2.2, true)
			_visual.add_child(MeshFactory.make_sphere(0.52, cap_mat, Vector3(0, 0.2, 0), Vector3(1.0, 0.75, 1.0)))
			_visual.add_child(MeshFactory.make_cylinder(0.06, 0.06, 0.75, cap_mat, Vector3(-0.18, -0.35, 0)))
			_visual.add_child(MeshFactory.make_cylinder(0.06, 0.06, 0.75, cap_mat, Vector3(0.18, -0.35, 0)))
		"abyss_shark":
			hp = 68.0
			speed = 6.2
			contact_damage = 22.0
			core_reward = 14
			box.size = Vector3(1.8, 0.85, 0.9)
			var skin := MeshFactory.get_solid_mat(Color(0.16, 0.24, 0.36), 0.3, 0.5)
			var fin := MeshFactory.get_solid_mat(Color(0.95, 0.3, 0.2), 0.1, 0.2, Color(0.95, 0.25, 0.2), 2.2)
			_visual.add_child(MeshFactory.make_sphere(0.52, skin, Vector3.ZERO, Vector3(1.9, 0.75, 0.75)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.45, 0.45, 0.12), skin, Vector3(0, 0.5, 0), Vector3(0, 0, -25)))
			_visual.add_child(MeshFactory.make_sphere(0.14, fin, Vector3(-0.7, 0.1, 0)))
		"sky_interceptor":
			hp = 48.0
			speed = 6.5
			contact_damage = 18.0
			core_reward = 12
			box.size = Vector3(1.5, 0.8, 0.9)
			var jet := MeshFactory.get_solid_mat(Color(0.35, 0.22, 0.38), 0.7, 0.3)
			var core := MeshFactory.get_solid_mat(Color(1.0, 0.35, 0.2), 0.1, 0.2, Color(1.0, 0.35, 0.2), 2.8)
			_visual.add_child(MeshFactory.make_box(Vector3(1.4, 0.36, 0.45), jet))
			_visual.add_child(MeshFactory.make_box(Vector3(0.5, 0.10, 1.5), jet))
			_visual.add_child(MeshFactory.make_sphere(0.18, core, Vector3(-0.68, 0, 0)))
		"sky_turret":
			hp = 64.0
			speed = 0.0
			contact_damage = 14.0
			core_reward = 14
			box.size = Vector3(1.2, 1.2, 1.0)
			var metal := MeshFactory.get_solid_mat(Color(0.42, 0.46, 0.52), 0.75, 0.35)
			var glow := MeshFactory.get_solid_mat(Color(1.0, 0.2, 0.2), 0.1, 0.2, Color(1.0, 0.2, 0.2), 2.5)
			_visual.add_child(MeshFactory.make_box(Vector3(1.1, 0.9, 0.9), metal))
			_visual.add_child(MeshFactory.make_box(Vector3(0.8, 0.22, 0.22), metal, Vector3(-0.6, 0.22, 0)))
			_visual.add_child(MeshFactory.make_sphere(0.20, glow, Vector3(0, 0.55, 0)))
		"sentinel_mech":
			hp = 115.0
			speed = 3.2
			contact_damage = 24.0
			core_reward = 20
			box.size = Vector3(1.3, 2.0, 1.1)
			var obs := MeshFactory.get_solid_mat(Color(0.18, 0.20, 0.30), 0.8, 0.28)
			var neon := MeshFactory.get_solid_mat(Color(0.95, 0.25, 0.75), 0.1, 0.2, Color(0.95, 0.25, 0.75), 3.0)
			_visual.add_child(MeshFactory.make_box(Vector3(1.1, 1.5, 0.85), obs, Vector3(0, 0.2, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.6, 0.22, 0.65), neon, Vector3(-0.25, 0.65, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.32, 0.65, 0.32), obs, Vector3(-0.32, -0.7, 0.25)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.32, 0.65, 0.32), obs, Vector3(0.32, -0.7, -0.25)))

	max_hp = hp
	col.shape = box
	add_child(col)
	add_child(_visual)


func _ready() -> void:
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

	var dist_to_player := 999.0
	var to_player := Vector3.LEFT
	if _player_ref:
		to_player = _player_ref.global_position - global_position
		dist_to_player = to_player.length()

	var is_ground := enemy_type in ["temple_guard", "sentinel_mech"]
	if is_ground:
		velocity.y -= 28.0 * delta

	if speed > 0.0:
		if dist_to_player < 13.0 and enemy_type in ["temple_guard", "abyss_shark", "sentinel_mech"]:
			_dir = signf(to_player.x) if absf(to_player.x) > 0.3 else _dir
			velocity.x = _dir * speed * 1.35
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

	# Ranged attacks
	if enemy_type in ["jungle_drone", "sky_interceptor", "sky_turret", "sentinel_mech"] and dist_to_player < 18.0:
		_shoot_cd -= delta
		if _shoot_cd <= 0.0 and _player_ref:
			_shoot_cd = 1.45 if enemy_type == "sentinel_mech" else 1.85
			var aim := (_player_ref.global_position - global_position)
			aim.z = 0.0
			if aim.length() > 0.1:
				var bolt := Projectile.new()
				bolt.setup("enemy_bolt", aim.normalized() * 12.5, contact_damage * 0.85, false)
				get_parent().add_child(bolt)
				bolt.global_position = global_position + aim.normalized() * 0.9

	# Contact damage with player
	for i in range(get_slide_collision_count()):
		var c := get_slide_collision(i)
		var b := c.get_collider()
		if b is PlayerController:
			var p := b as PlayerController
			if p.mode == "vehicle_land" and p._dash_timer > 0.0:
				take_damage(50.0)
			else:
				p.take_damage(contact_damage)


func take_damage(amount: float) -> void:
	hp -= amount
	_flash_timer = 0.22
	AudioManager.play_sfx("hit")
	if hp <= 0.0:
		_die()


func _die() -> void:
	AudioManager.play_sfx("explosion", 0.12)
	GameState.add_cores(core_reward)
	queue_free()
