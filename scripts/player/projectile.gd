class_name Projectile
extends Area3D
## Universal 2.5D projectile supporting player blasts, harpoons, torpedoes, enemy bolts, and sonar waves.

var velocity: Vector3 = Vector3(18, 0, 0)
var damage: float = 15.0
var is_player_owned: bool = true
var kind: String = "pulse"
var lifetime: float = 2.0
var _mesh: MeshInstance3D


func setup(p_kind: String, p_vel: Vector3, p_damage: float, p_player_owned: bool) -> void:
	kind = p_kind
	velocity = p_vel
	damage = p_damage
	is_player_owned = p_player_owned

	if is_player_owned:
		collision_layer = 8 # Layer 4: PlayerProjectile
		collision_mask = 1 | 4 # World + Enemy
	else:
		collision_layer = 16 # Layer 5: EnemyProjectile
		collision_mask = 1 | 2 # World + Player

	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()

	match kind:
		"sonar":
			sphere.radius = 0.6
			lifetime = 0.9
			collision_mask = 4 | 32 | 64 # Enemy + Hazards + Interactables
			var mat := MeshFactory.get_solid_mat(Color(0.2, 0.95, 1.0, 0.45), 0.1, 0.2, Color(0.2, 0.95, 1.0), 2.5, true)
			_mesh = MeshFactory.make_sphere(0.55, mat)
		"torpedo":
			sphere.radius = 0.28
			lifetime = 2.8
			var mat := MeshFactory.get_solid_mat(Color(1.0, 0.6, 0.15), 0.5, 0.2, Color(1.0, 0.45, 0.1), 2.2)
			_mesh = MeshFactory.make_box(Vector3(0.65, 0.22, 0.22), mat)
		"harpoon":
			sphere.radius = 0.22
			lifetime = 1.6
			var mat := MeshFactory.get_solid_mat(Color(0.4, 0.95, 0.9), 0.4, 0.2, Color(0.3, 0.9, 0.9), 1.8)
			_mesh = MeshFactory.make_box(Vector3(0.70, 0.10, 0.10), mat)
		"laser":
			sphere.radius = 0.24
			lifetime = 1.8
			var mat := MeshFactory.get_solid_mat(Color(0.35, 0.95, 1.0), 0.2, 0.1, Color(0.3, 0.95, 1.0), 3.0)
			_mesh = MeshFactory.make_box(Vector3(0.95, 0.14, 0.14), mat)
		"enemy_bolt":
			sphere.radius = 0.26
			lifetime = 3.2
			var mat := MeshFactory.get_solid_mat(Color(1.0, 0.25, 0.2), 0.1, 0.2, Color(1.0, 0.2, 0.15), 2.8)
			_mesh = MeshFactory.make_sphere(0.24, mat)
		"boss_orb":
			sphere.radius = 0.42
			lifetime = 4.0
			var mat := MeshFactory.get_solid_mat(Color(0.95, 0.2, 0.85), 0.1, 0.2, Color(0.95, 0.2, 0.85), 3.2)
			_mesh = MeshFactory.make_sphere(0.38, mat)
		_:
			sphere.radius = 0.22
			lifetime = 1.7
			var mat := MeshFactory.get_solid_mat(Color(0.3, 0.95, 1.0), 0.2, 0.2, Color(0.2, 0.9, 1.0), 2.6)
			_mesh = MeshFactory.make_sphere(0.20, mat)

	shape.shape = sphere
	add_child(shape)
	if _mesh:
		add_child(_mesh)


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	if kind == "sonar":
		var grow := 1.0 + (1.0 - lifetime / 0.9) * 14.0
		scale = Vector3(grow, grow, 1.0)
		return
	position += velocity * delta
	position.z = 0.0


func _on_body_entered(body: Node) -> void:
	if kind == "sonar":
		if body.has_method("reveal_by_sonar"):
			body.reveal_by_sonar()
		if body.has_method("take_damage") and is_player_owned:
			body.take_damage(damage)
		return

	if body.has_method("take_damage"):
		body.take_damage(damage)
	if kind == "torpedo":
		AudioManager.play_sfx("explosion", 0.12)
	queue_free()


func _on_area_entered(area: Area3D) -> void:
	if kind == "sonar":
		if area.has_method("reveal_by_sonar"):
			area.reveal_by_sonar()
		return
	if area.has_method("take_damage"):
		area.take_damage(damage)
		queue_free()
