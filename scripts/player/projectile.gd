class_name Projectile
extends Area3D
## Universal 2.5D projectile supporting spinning Chakrams, Harpoons, Torpedoes, Lasers, Enemy Bolts (parry-reflectable), and Sonar.

var velocity: Vector3 = Vector3(18, 0, 0)
var damage: float = 15.0
var is_player_owned: bool = true
var is_unblockable: bool = false
var kind: String = "chakram"
var lifetime: float = 2.0
var _mesh: MeshInstance3D


func setup(p_kind: String, p_vel: Vector3, p_damage: float, p_player_owned: bool, p_unblockable: bool = false) -> void:
	kind = p_kind
	velocity = p_vel
	damage = p_damage
	is_player_owned = p_player_owned
	is_unblockable = p_unblockable

	if is_player_owned:
		collision_layer = 8 # Layer 4: PlayerProjectile
		collision_mask = 1 | 4 | 64 # World + Enemy + Switches
	else:
		collision_layer = 16 # Layer 5: EnemyProjectile
		collision_mask = 1 | 2 # World + Player

	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()

	match kind:
		"sonar":
			sphere.radius = 0.65
			lifetime = 0.9
			collision_mask = 4 | 32 | 64
			var mat := MeshFactory.get_solid_mat(Color(0.2, 0.95, 1.0, 0.45), 0.1, 0.2, Color(0.2, 0.95, 1.0), 2.5, true)
			_mesh = MeshFactory.make_sphere(0.55, mat)
		"chakram":
			sphere.radius = 0.34
			lifetime = 1.65
			var mat := MeshFactory.get_solid_mat(Color(0.35, 0.95, 1.0), 0.6, 0.15, Color(0.3, 0.95, 1.0), 3.0)
			_mesh = MeshFactory.make_cylinder(0.38, 0.38, 0.10, mat, Vector3.ZERO, Vector3(90, 0, 0))
		"torpedo":
			sphere.radius = 0.30
			lifetime = 2.8
			var mat := MeshFactory.get_solid_mat(Color(1.0, 0.6, 0.15), 0.5, 0.2, Color(1.0, 0.45, 0.1), 2.4)
			_mesh = MeshFactory.make_box(Vector3(0.68, 0.24, 0.24), mat)
		"harpoon":
			sphere.radius = 0.24
			lifetime = 1.6
			var mat := MeshFactory.get_solid_mat(Color(0.4, 0.95, 0.9), 0.4, 0.2, Color(0.3, 0.9, 0.9), 2.0)
			_mesh = MeshFactory.make_box(Vector3(0.75, 0.12, 0.12), mat)
		"laser":
			sphere.radius = 0.26
			lifetime = 1.8
			var mat := MeshFactory.get_solid_mat(Color(0.35, 0.95, 1.0), 0.2, 0.1, Color(0.3, 0.95, 1.0), 3.2)
			_mesh = MeshFactory.make_box(Vector3(0.95, 0.14, 0.14), mat)
		"enemy_bolt":
			sphere.radius = 0.28
			lifetime = 3.2
			var col_b := Color(1.0, 0.15, 0.15) if is_unblockable else Color(1.0, 0.65, 0.15)
			var mat := MeshFactory.get_solid_mat(col_b, 0.1, 0.2, col_b, 2.8)
			_mesh = MeshFactory.make_sphere(0.26, mat)
		"boss_orb":
			sphere.radius = 0.44
			lifetime = 4.0
			var col_o := Color(1.0, 0.12, 0.22) if is_unblockable else Color(0.95, 0.45, 0.92)
			var mat := MeshFactory.get_solid_mat(col_o, 0.1, 0.2, col_o, 3.2)
			_mesh = MeshFactory.make_sphere(0.40, mat)
		_:
			sphere.radius = 0.24
			lifetime = 1.7
			var mat := MeshFactory.get_solid_mat(Color(0.3, 0.95, 1.0), 0.2, 0.2, Color(0.2, 0.9, 1.0), 2.8)
			_mesh = MeshFactory.make_sphere(0.22, mat)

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
	if kind == "chakram" and _mesh:
		_mesh.rotation.z += delta * 24.0
	position += velocity * delta
	position.z = 0.0


func reflect_by_parry(mult: float = 2.0) -> void:
	is_player_owned = true
	collision_layer = 8
	collision_mask = 1 | 4 | 64
	velocity = -velocity * 1.45
	damage *= mult
	lifetime = 2.5
	if _mesh:
		_mesh.material_override = MeshFactory.get_solid_mat(Color(1.0, 0.88, 0.25), 0.2, 0.15, Color(1.0, 0.85, 0.2), 3.6)


func _on_body_entered(body: Node) -> void:
	if kind == "sonar":
		if body.has_method("reveal_by_sonar"):
			body.reveal_by_sonar()
		if body.has_method("take_damage") and is_player_owned:
			body.take_damage(damage)
		return

	if not is_player_owned and body is PlayerController:
		var p := body as PlayerController
		if p.try_parry_incoming(global_position, is_unblockable, self):
			return
		p.take_damage(damage, is_unblockable, global_position)
		queue_free()
		return

	if body.has_method("take_damage"):
		body.take_damage(damage, false, global_position)
	if kind == "torpedo":
		AudioManager.play_sfx("explosion", 0.12)
	queue_free()


func _on_area_entered(area: Area3D) -> void:
	if kind == "sonar":
		if area.has_method("reveal_by_sonar"):
			area.reveal_by_sonar()
		return
	if is_player_owned and area.has_method("trigger_by_projectile"):
		area.trigger_by_projectile()
		queue_free()
		return
	if area.has_method("take_damage"):
		area.take_damage(damage)
		queue_free()
