class_name WorldEntities
extends RefCounted
## Interactive 2.5D Metroidvania entities: Wak-Wak Shrines, Magnetized Relics/Cores, Chakram Switches, Pendulum Traps, Water, Docks, Portals.


class CheckpointBeacon extends Area3D:
	var activated: bool = false
	var _orb: MeshInstance3D

	func _init(pos: Vector3) -> void:
		position = pos
		collision_layer = 64
		collision_mask = 2
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.8, 2.8, 1.4)
		col.shape = box
		add_child(col)
		add_child(MeshFactory.make_cylinder(0.25, 0.45, 1.8, MeshFactory.get_textured_mat("temple_gold")))
		_orb = MeshFactory.make_sphere(0.40, MeshFactory.get_solid_mat(Color(0.3, 0.7, 1.0), 0.2, 0.2, Color(0.2, 0.7, 1.0), 1.6), Vector3(0, 1.35, 0))
		add_child(_orb)
		body_entered.connect(_on_enter)

	func _on_enter(body: Node) -> void:
		if body is PlayerController:
			var p := body as PlayerController
			p.refill_at_shrine()
			if not activated:
				activated = true
				GameState.set_checkpoint(global_position + Vector3(0, 0.6, 0))
				_orb.material_override = MeshFactory.get_solid_mat(Color(0.25, 1.0, 0.55), 0.2, 0.2, Color(0.25, 1.0, 0.55), 3.2)
				AudioManager.play_sfx("checkpoint")
				GameState.combat_callout.emit("SHRINE RESTORED • ELIXIRS FULL", global_position + Vector3(0, 2.0, 0), Color(0.35, 1.0, 0.6))


class CollectibleItem extends Area3D:
	var kind: String = "core"
	var stage_idx: int = 0
	var relic_id: int = 0
	var _mesh: MeshInstance3D
	var _t: float = 0.0
	var _player_ref: PlayerController = null

	func _init(p_kind: String, pos: Vector3, p_stage: int = 0, p_relic_id: int = 0) -> void:
		kind = p_kind
		stage_idx = p_stage
		relic_id = p_relic_id
		position = pos
		collision_layer = 64
		collision_mask = 2
		var col := CollisionShape3D.new()
		var sph := SphereShape3D.new()
		sph.radius = 0.70
		col.shape = sph
		add_child(col)

		match kind:
			"relic":
				_mesh = MeshFactory.make_box(Vector3(0.58, 0.58, 0.58), MeshFactory.get_solid_mat(Color(1.0, 0.85, 0.2), 0.5, 0.15, Color(1.0, 0.8, 0.15), 2.8), Vector3.ZERO, Vector3(45, 45, 0))
			"medkit":
				_mesh = MeshFactory.make_box(Vector3(0.58, 0.48, 0.35), MeshFactory.get_solid_mat(Color(0.2, 0.95, 0.4), 0.2, 0.3, Color(0.2, 0.95, 0.4), 2.0))
			"o2_tank":
				_mesh = MeshFactory.make_cylinder(0.24, 0.24, 0.68, MeshFactory.get_solid_mat(Color(0.35, 0.92, 1.0), 0.3, 0.2, Color(0.35, 0.92, 1.0), 2.2))
			_:
				_mesh = MeshFactory.make_sphere(0.26, MeshFactory.get_solid_mat(Color(0.25, 0.9, 1.0), 0.2, 0.2, Color(0.25, 0.9, 1.0), 2.6))
		add_child(_mesh)
		body_entered.connect(_on_enter)

	func _process(delta: float) -> void:
		_t += delta
		if _mesh:
			_mesh.rotation.y += delta * 2.6
			_mesh.position.y = sin(_t * 3.5) * 0.16

		if kind == "core" and GameState.has_amulet("core_magnet"):
			if _player_ref == null or not is_instance_valid(_player_ref):
				_player_ref = get_tree().get_first_node_in_group("player") as PlayerController
			if _player_ref and _player_ref.global_position.distance_to(global_position) < 8.0:
				global_position = global_position.move_toward(_player_ref.global_position, delta * 14.0)

	func _on_enter(body: Node) -> void:
		if not (body is PlayerController):
			return
		var p := body as PlayerController
		match kind:
			"relic":
				if GameState.collect_relic(stage_idx, relic_id):
					GameState.combat_callout.emit("RELIC FOUND! (+20 CORES)", global_position + Vector3(0, 1.2, 0), Color(1.0, 0.88, 0.25))
				AudioManager.play_sfx("pickup_relic")
			"medkit":
				p.heal(45.0)
				AudioManager.play_sfx("pickup_core")
			"o2_tank":
				p.refill_oxygen(65.0)
				AudioManager.play_sfx("pickup_o2")
			_:
				GameState.add_cores(5)
				AudioManager.play_sfx("pickup_core")
		queue_free()


class HazardVolume extends Area3D:
	var damage: float = 22.0
	var hazard_kind: String = "spikes"
	var _t: float = 0.0
	var _mesh: MeshInstance3D

	func _init(p_kind: String, pos: Vector3, size: Vector3, p_dmg: float = 22.0) -> void:
		hazard_kind = p_kind
		damage = p_dmg
		position = pos
		collision_layer = 32
		collision_mask = 2
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		col.shape = box
		add_child(col)

		var mat: Material
		match hazard_kind:
			"laser":
				mat = MeshFactory.get_solid_mat(Color(1.0, 0.18, 0.25), 0.1, 0.2, Color(1.0, 0.15, 0.2), 3.4)
			"mine":
				mat = MeshFactory.get_solid_mat(Color(0.85, 0.25, 0.18), 0.6, 0.4, Color(1.0, 0.3, 0.1), 1.8)
			"electric":
				mat = MeshFactory.get_solid_mat(Color(0.35, 0.9, 1.0), 0.1, 0.2, Color(0.3, 0.9, 1.0), 2.8)
			_:
				mat = MeshFactory.get_solid_mat(Color(0.75, 0.22, 0.18), 0.5, 0.35, Color(0.8, 0.15, 0.1), 1.0)
		_mesh = MeshFactory.make_box(size, mat)
		add_child(_mesh)
		body_entered.connect(_on_enter)

	func _process(delta: float) -> void:
		_t += delta
		if hazard_kind == "mine":
			position.y += sin(_t * 2.2) * delta * 0.45

	func reveal_by_sonar() -> void:
		if hazard_kind == "mine":
			AudioManager.play_sfx("explosion", 0.15)
			queue_free()

	func _on_enter(body: Node) -> void:
		if body is PlayerController:
			(body as PlayerController).take_damage(damage, true, global_position)


class PendulumTrap extends Node3D:
	var _pivot: Node3D
	var _speed: float
	var _max_angle: float
	var _t: float = 0.0

	func _init(pos: Vector3, length: float = 5.0, spd: float = 2.2, max_ang_deg: float = 52.0) -> void:
		position = pos
		_speed = spd
		_max_angle = deg_to_rad(max_ang_deg)

		_pivot = Node3D.new()
		add_child(_pivot)

		var rod_mat := MeshFactory.get_textured_mat("sky_metal")
		_pivot.add_child(MeshFactory.make_cylinder(0.12, 0.12, length, rod_mat, Vector3(0, -length * 0.5, 0)))

		var blade := Area3D.new()
		blade.position = Vector3(0, -length, 0)
		blade.collision_layer = 32
		blade.collision_mask = 2
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.8, 1.0, 1.2)
		col.shape = box
		blade.add_child(col)
		blade.add_child(MeshFactory.make_box(Vector3(1.8, 0.9, 0.4), MeshFactory.get_solid_mat(Color(0.95, 0.25, 0.25), 0.7, 0.2, Color(0.95, 0.2, 0.2), 1.8)))
		blade.body_entered.connect(func(b: Node):
			if b is PlayerController:
				(b as PlayerController).take_damage(26.0, true, blade.global_position)
		)
		_pivot.add_child(blade)

	func _process(delta: float) -> void:
		_t += delta * _speed
		_pivot.rotation.z = sin(_t) * _max_angle


class MovingPlatform extends AnimatableBody3D:
	var _start: Vector3
	var _offset: Vector3
	var _speed: float
	var _t: float = 0.0

	func _init(pos: Vector3, size: Vector3, offset: Vector3, spd: float, mat: Material) -> void:
		position = pos
		_start = pos
		_offset = offset
		_speed = spd
		collision_layer = 1
		collision_mask = 2
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		col.shape = box
		add_child(col)
		add_child(MeshFactory.make_box(size, mat))

	func _physics_process(delta: float) -> void:
		_t += delta * _speed
		position = _start + _offset * ((sin(_t) + 1.0) * 0.5)


class EnergyGate extends StaticBody3D:
	var gate_id: String = ""
	var is_open: bool = false
	var _mesh: MeshInstance3D
	var _col: CollisionShape3D

	func _init(p_id: String, pos: Vector3, size: Vector3) -> void:
		gate_id = p_id
		position = pos
		collision_layer = 1
		collision_mask = 2 | 8
		_col = CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		_col.shape = box
		add_child(_col)
		_mesh = MeshFactory.make_box(size, MeshFactory.get_solid_mat(Color(1.0, 0.25, 0.35, 0.72), 0.1, 0.2, Color(1.0, 0.2, 0.3), 2.5, true))
		add_child(_mesh)

	func open_gate() -> void:
		if is_open:
			return
		is_open = true
		_col.disabled = true
		_mesh.visible = false
		AudioManager.play_sfx("switch")
		GameState.combat_callout.emit("GATE UNLOCKED!", global_position, Color(0.3, 1.0, 0.6))


class SwitchLever extends Area3D:
	var target_gate: EnergyGate
	var activated: bool = false
	var _handle: MeshInstance3D

	func _init(pos: Vector3, p_gate: EnergyGate) -> void:
		position = pos
		target_gate = p_gate
		collision_layer = 64
		collision_mask = 2 | 8
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.6, 1.8, 1.4)
		col.shape = box
		add_child(col)
		add_child(MeshFactory.make_box(Vector3(0.65, 0.35, 0.55), MeshFactory.get_textured_mat("obsidian_tech")))
		_handle = MeshFactory.make_sphere(0.38, MeshFactory.get_solid_mat(Color(1.0, 0.45, 0.15), 0.3, 0.2, Color(1.0, 0.35, 0.15), 2.6), Vector3(0, 0.55, 0))
		add_child(_handle)
		body_entered.connect(_on_enter)

	func trigger_by_projectile() -> void:
		_activate()

	func _on_enter(body: Node) -> void:
		if body is PlayerController:
			_activate()

	func _activate() -> void:
		if activated:
			return
		activated = true
		_handle.material_override = MeshFactory.get_solid_mat(Color(0.25, 1.0, 0.55), 0.3, 0.2, Color(0.25, 1.0, 0.55), 3.0)
		if target_gate:
			target_gate.open_gate()


class WaterVolume extends Area3D:
	func _init(pos: Vector3, size: Vector3) -> void:
		position = pos
		collision_layer = 64
		collision_mask = 2
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		col.shape = box
		add_child(col)
		var mat := MeshFactory.get_solid_mat(Color(0.08, 0.45, 0.72, 0.34), 0.1, 0.15, Color(0.05, 0.25, 0.45), 0.4, true)
		add_child(MeshFactory.make_box(size, mat))
		body_entered.connect(_on_enter)
		body_exited.connect(_on_exit)

	func _on_enter(body: Node) -> void:
		if body is PlayerController:
			(body as PlayerController).enter_water()

	func _on_exit(body: Node) -> void:
		if body is PlayerController:
			(body as PlayerController).exit_water()


class VehicleDock extends Area3D:
	var target_mode: String = "vehicle_land"
	var _used: bool = false

	func _init(p_mode: String, pos: Vector3) -> void:
		target_mode = p_mode
		position = pos
		collision_layer = 64
		collision_mask = 2
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(2.4, 2.2, 1.5)
		col.shape = box
		add_child(col)

		var preview: Node3D
		if target_mode == "submarine":
			preview = MeshFactory.build_submarine_rig()
		elif target_mode == "aircraft":
			preview = MeshFactory.build_aircraft_rig()
		else:
			preview = MeshFactory.build_trailbike_rig()
		add_child(preview)
		body_entered.connect(_on_enter)

	func _on_enter(body: Node) -> void:
		if not _used and body is PlayerController:
			_used = true
			(body as PlayerController).set_mode(target_mode)
			AudioManager.play_sfx("checkpoint")
			queue_free()


class StageExitPortal extends Area3D:
	signal reached
	var _locked: bool = false
	var _ring: MeshInstance3D

	func _init(pos: Vector3, locked: bool = false) -> void:
		position = pos
		_locked = locked
		collision_layer = 64
		collision_mask = 2
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(2.2, 3.2, 1.6)
		col.shape = box
		add_child(col)
		var color := Color(0.95, 0.3, 0.3) if _locked else Color(0.25, 1.0, 0.85)
		_ring = MeshFactory.make_sphere(1.0, MeshFactory.get_solid_mat(Color(color.r, color.g, color.b, 0.65), 0.2, 0.1, color, 2.8, true), Vector3(0, 1.2, 0), Vector3(0.45, 1.4, 0.45))
		add_child(_ring)
		body_entered.connect(_on_enter)

	func unlock() -> void:
		_locked = false
		var c := Color(0.25, 1.0, 0.85)
		_ring.material_override = MeshFactory.get_solid_mat(Color(c.r, c.g, c.b, 0.72), 0.2, 0.1, c, 3.0, true)

	func _on_enter(body: Node) -> void:
		if not _locked and body is PlayerController:
			reached.emit()


class StoryTrigger extends Area3D:
	var entries: Array = []
	var objective: String = ""
	var _triggered: bool = false

	func _init(pos: Vector3, size: Vector3, p_entries: Array, p_obj: String = "") -> void:
		position = pos
		entries = p_entries
		objective = p_obj
		collision_layer = 64
		collision_mask = 2
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		col.shape = box
		add_child(col)
		body_entered.connect(_on_enter)

	func _on_enter(body: Node) -> void:
		if not _triggered and body is PlayerController:
			_triggered = true
			if objective != "":
				GameState.objective_updated.emit(objective)
			if entries.size() > 0:
				GameState.dialogue_requested.emit(entries)
