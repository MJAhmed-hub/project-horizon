class_name WorldEntities
extends RefCounted
## Factory methods for interactive 2.5D world elements: checkpoints, relics, traps, puzzles, water, docks, exits.


class CheckpointBeacon extends Area3D:
	var activated: bool = false
	var _orb: MeshInstance3D

	func _init(pos: Vector3) -> void:
		position = pos
		collision_layer = 64
		collision_mask = 2
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.4, 2.4, 1.2)
		col.shape = box
		add_child(col)
		add_child(MeshFactory.make_cylinder(0.25, 0.4, 1.6, MeshFactory.get_textured_mat("temple_gold")))
		_orb = MeshFactory.make_sphere(0.35, MeshFactory.get_solid_mat(Color(0.3, 0.6, 0.9), 0.2, 0.2, Color(0.2, 0.6, 1.0), 1.2), Vector3(0, 1.15, 0))
		add_child(_orb)
		body_entered.connect(_on_enter)

	func _on_enter(body: Node) -> void:
		if not activated and body is PlayerController:
			activated = true
			GameState.set_checkpoint(global_position + Vector3(0, 0.6, 0))
			_orb.material_override = MeshFactory.get_solid_mat(Color(0.25, 1.0, 0.55), 0.2, 0.2, Color(0.25, 1.0, 0.55), 3.0)
			AudioManager.play_sfx("checkpoint")


class CollectibleItem extends Area3D:
	var kind: String = "core" # core, relic, medkit, o2_tank
	var stage_idx: int = 0
	var relic_id: int = 0
	var _mesh: MeshInstance3D
	var _t: float = 0.0

	func _init(p_kind: String, pos: Vector3, p_stage: int = 0, p_relic_id: int = 0) -> void:
		kind = p_kind
		stage_idx = p_stage
		relic_id = p_relic_id
		position = pos
		collision_layer = 64
		collision_mask = 2
		var col := CollisionShape3D.new()
		var sph := SphereShape3D.new()
		sph.radius = 0.65
		col.shape = sph
		add_child(col)

		match kind:
			"relic":
				if GameState.relics_collected.has("%d_%d" % [stage_idx, relic_id]):
					queue_free()
					return
				_mesh = MeshFactory.make_box(Vector3(0.55, 0.55, 0.55), MeshFactory.get_solid_mat(Color(1.0, 0.85, 0.2), 0.5, 0.15, Color(1.0, 0.8, 0.15), 2.8), Vector3.ZERO, Vector3(45, 45, 0))
			"medkit":
				_mesh = MeshFactory.make_box(Vector3(0.55, 0.45, 0.35), MeshFactory.get_solid_mat(Color(0.2, 0.95, 0.4), 0.2, 0.3, Color(0.2, 0.95, 0.4), 1.8))
			"o2_tank":
				_mesh = MeshFactory.make_cylinder(0.22, 0.22, 0.65, MeshFactory.get_solid_mat(Color(0.35, 0.92, 1.0), 0.3, 0.2, Color(0.35, 0.92, 1.0), 2.0))
			_:
				_mesh = MeshFactory.make_sphere(0.26, MeshFactory.get_solid_mat(Color(0.25, 0.9, 1.0), 0.2, 0.2, Color(0.25, 0.9, 1.0), 2.6))
		add_child(_mesh)
		body_entered.connect(_on_enter)

	func _process(delta: float) -> void:
		_t += delta
		if _mesh:
			_mesh.rotation.y += delta * 2.4
			_mesh.position.y = sin(_t * 3.5) * 0.16

	func _on_enter(body: Node) -> void:
		if not (body is PlayerController):
			return
		var p := body as PlayerController
		match kind:
			"relic":
				GameState.collect_relic(stage_idx, relic_id)
				AudioManager.play_sfx("pickup_relic")
			"medkit":
				p.heal(45.0)
				AudioManager.play_sfx("pickup_core")
			"o2_tank":
				p.refill_oxygen(60.0)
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
			(body as PlayerController).take_damage(damage)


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


class SwitchLever extends Area3D:
	var target_gate: EnergyGate
	var activated: bool = false
	var _handle: MeshInstance3D

	func _init(pos: Vector3, p_gate: EnergyGate) -> void:
		position = pos
		target_gate = p_gate
		collision_layer = 64
		collision_mask = 2
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.4, 1.6, 1.2)
		col.shape = box
		add_child(col)
		add_child(MeshFactory.make_box(Vector3(0.6, 0.3, 0.5), MeshFactory.get_textured_mat("obsidian_tech")))
		_handle = MeshFactory.make_box(Vector3(0.18, 0.85, 0.18), MeshFactory.get_solid_mat(Color(1.0, 0.4, 0.2), 0.3, 0.2, Color(1.0, 0.35, 0.15), 2.2), Vector3(0, 0.45, 0), Vector3(0, 0, -25))
		add_child(_handle)
		body_entered.connect(_on_enter)

	func _on_enter(body: Node) -> void:
		if not activated and body is PlayerController:
			activated = true
			_handle.rotation_degrees.z = 25
			_handle.material_override = MeshFactory.get_solid_mat(Color(0.25, 1.0, 0.55), 0.3, 0.2, Color(0.25, 1.0, 0.55), 2.6)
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
