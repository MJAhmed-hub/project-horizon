class_name BossController
extends CharacterBody3D
## Multi-phase Chapter Boss AI with Lost Crown Golden/Crimson Glint telegraphs, Parry Stagger, and Phase 2 Awakening.

signal boss_defeated

var boss_type: String = "stone_colossus"
var boss_title: String = "Stone Colossus"
var hp: float = 480.0
var max_hp: float = 480.0
var active: bool = false

var _arena_center: Vector3 = Vector3.ZERO
var _state_timer: float = 1.6
var _windup_timer: float = 0.0
var _stagger_timer: float = 0.0
var _pending_attack: int = 0
var _pending_unblockable: bool = false
var _attack_idx: int = 0
var _phase_two: bool = false
var _flash_timer: float = 0.0
var _anim_t: float = 0.0
var _visual: Node3D
var _glint_mesh: MeshInstance3D
var _player_ref: PlayerController


func setup(p_type: String, center: Vector3) -> void:
	boss_type = p_type
	_arena_center = center

	collision_layer = 4 # Enemy
	collision_mask = 1 | 2 # World + Player

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	_visual = Node3D.new()

	match boss_type:
		"stone_colossus":
			boss_title = "STONE COLOSSUS — Sun Temple Guardian"
			max_hp = 540.0
			box.size = Vector3(2.8, 3.8, 2.0)
			var stone := MeshFactory.get_textured_mat("jungle_stone", Color(0.88, 0.88, 0.82))
			var gold := MeshFactory.get_textured_mat("temple_gold")
			var core := MeshFactory.get_solid_mat(Color(1.0, 0.45, 0.1), 0.2, 0.2, Color(1.0, 0.4, 0.1), 3.4)
			_visual.add_child(MeshFactory.make_cylinder(1.25, 0.95, 2.6, stone, Vector3(0, 0.3, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(3.4, 0.85, 1.4), gold, Vector3(0, 1.2, 0)))
			_visual.add_child(MeshFactory.make_sphere(0.65, gold, Vector3(0, 2.25, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.75, 0.16, 0.65), core, Vector3(-0.45, 2.28, 0)))
			_visual.add_child(MeshFactory.make_sphere(0.55, core, Vector3(-0.92, 0.55, 0)))
			_visual.add_child(MeshFactory.make_capsule(0.45, 1.85, stone, Vector3(-1.85, 0.2, 0.4)))
			_visual.add_child(MeshFactory.make_capsule(0.45, 1.85, stone, Vector3(1.85, 0.2, -0.4)))
		"leviathan_kraken":
			boss_title = "LEVIATHAN KRAKEN — Abyssal Sovereign"
			max_hp = 640.0
			box.size = Vector3(3.4, 3.2, 2.0)
			var hull := MeshFactory.get_solid_mat(Color(0.20, 0.10, 0.36), 0.35, 0.42)
			var crest := MeshFactory.get_textured_mat("ocean_coral", Color(0.8, 0.4, 0.9))
			var bio := MeshFactory.get_solid_mat(Color(0.2, 0.95, 0.85), 0.1, 0.2, Color(0.2, 0.95, 0.85), 3.2)
			_visual.add_child(MeshFactory.make_sphere(1.5, hull, Vector3(0, 0.55, 0), Vector3(1.25, 1.05, 0.92)))
			_visual.add_child(MeshFactory.make_cylinder(0.2, 1.1, 1.6, crest, Vector3(0.3, 1.75, 0), Vector3(0, 0, -18)))
			_visual.add_child(MeshFactory.make_sphere(0.38, bio, Vector3(-1.15, 0.45, 0.42)))
			_visual.add_child(MeshFactory.make_sphere(0.38, bio, Vector3(-1.15, 0.45, -0.42)))
			for t_i in range(6):
				var off_x := -1.1 + float(t_i) * 0.44
				_visual.add_child(MeshFactory.make_capsule(0.18, 2.4, hull, Vector3(off_x, -1.25, sin(t_i) * 0.35), Vector3(0, 0, -22 + t_i * 9)))
		"sky_dreadnought":
			boss_title = "SKY DREADNOUGHT — Storm Armada Flagship"
			max_hp = 740.0
			box.size = Vector3(4.6, 2.4, 2.2)
			var steel := MeshFactory.get_textured_mat("sky_metal", Color(0.68, 0.75, 0.85), Vector3(2, 2, 2), 0.38, 0.72)
			var crimson := MeshFactory.get_solid_mat(Color(0.75, 0.16, 0.16), 0.55, 0.3)
			var reactor := MeshFactory.get_solid_mat(Color(1.0, 0.25, 0.25), 0.1, 0.2, Color(1.0, 0.25, 0.25), 3.6)
			_visual.add_child(MeshFactory.make_capsule(0.85, 3.8, steel, Vector3.ZERO, Vector3(0, 0, 90)))
			_visual.add_child(MeshFactory.make_box(Vector3(1.8, 0.95, 1.3), crimson, Vector3(0.4, 1.05, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(1.6, 0.12, 3.2), steel, Vector3(-0.4, 0.1, 0)))
			_visual.add_child(MeshFactory.make_sphere(0.55, reactor, Vector3(-1.9, 0, 0)))
		"archon_core":
			boss_title = "ARCHON WARDEN — Heart of the Horizon"
			max_hp = 920.0
			box.size = Vector3(2.8, 3.6, 2.0)
			var obs := MeshFactory.get_textured_mat("obsidian_tech")
			var gold_a := MeshFactory.get_textured_mat("temple_gold")
			var plasma := MeshFactory.get_solid_mat(Color(0.95, 0.25, 0.85), 0.2, 0.15, Color(0.95, 0.25, 0.85), 3.8)
			_visual.add_child(MeshFactory.make_capsule(0.62, 1.8, obs, Vector3(0, 0.2, 0)))
			_visual.add_child(MeshFactory.make_sphere(0.45, gold_a, Vector3(0, 1.45, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(3.2, 0.22, 3.2), plasma, Vector3(0, 0.2, 0), Vector3(28, 0, 28)))
			_visual.add_child(MeshFactory.make_box(Vector3(2.6, 0.22, 2.6), gold_a, Vector3(0, 0.2, 0), Vector3(-28, 35, 0)))
			_visual.add_child(MeshFactory.make_sphere(0.52, plasma, Vector3(0, 0.2, 0)))

	hp = max_hp
	col.shape = box
	add_child(col)
	add_child(_visual)

	_glint_mesh = MeshFactory.make_sphere(
		0.55,
		MeshFactory.get_solid_mat(Color(1.0, 0.85, 0.2), 0.1, 0.1, Color(1.0, 0.85, 0.2), 4.0),
		Vector3(0, 2.6, 0)
	)
	_glint_mesh.visible = false
	add_child(_glint_mesh)


func _ready() -> void:
	add_to_group("enemies")


func activate_boss() -> void:
	if active:
		return
	active = true
	AudioManager.play_sfx("boss_roar")
	AudioManager.play_music("theme_boss")
	GameState.boss_hud_updated.emit(true, boss_title, hp, max_hp)


func _physics_process(delta: float) -> void:
	_anim_t += delta
	if _flash_timer > 0.0:
		_flash_timer -= delta
		_visual.visible = int(_flash_timer * 25.0) % 2 == 0
	else:
		_visual.visible = true

	if not active:
		return

	if _player_ref == null or not is_instance_valid(_player_ref):
		_player_ref = get_tree().get_first_node_in_group("player") as PlayerController

	if not _phase_two and hp <= max_hp * 0.5:
		_phase_two = true
		AudioManager.play_sfx("boss_roar")
		MeshFactory.spawn_shock_ring(get_parent(), global_position, Color(1.0, 0.35, 0.2), 7.5, 0.45)
		GameState.combat_callout.emit("PHASE 2 AWAKENING!", global_position + Vector3(0, 2.5, 0), Color(1.0, 0.35, 0.2))
		if boss_type == "archon_core":
			boss_title = "THE HORIZON CORE — True Awakening"
			GameState.boss_hud_updated.emit(true, boss_title, hp, max_hp)

	if _stagger_timer > 0.0:
		_stagger_timer -= delta
		_glint_mesh.visible = false
		velocity = velocity.lerp(Vector3.ZERO, delta * 8.0)
		move_and_slide()
		position.z = 0.0
		return

	var float_y := sin(_anim_t * 2.2) * 1.4
	if boss_type == "stone_colossus":
		velocity.y -= 28.0 * delta
		velocity.x = lerpf(velocity.x, 0.0, delta * 3.0)
	else:
		var target_pos := _arena_center + Vector3(6.5, float_y + 1.5, 0)
		if boss_type == "archon_core":
			target_pos.x = _arena_center.x + cos(_anim_t * 1.1) * 5.5
		velocity = (target_pos - global_position) * 2.5

	if _windup_timer > 0.0:
		_windup_timer -= delta
		_glint_mesh.visible = true
		_glint_mesh.scale = Vector3.ONE * (1.0 + sin(_anim_t * 28.0) * 0.28)
		if _windup_timer <= 0.0:
			_glint_mesh.visible = false
			_execute_boss_attack(_pending_attack, _pending_unblockable)
	else:
		_state_timer -= delta
		if _state_timer <= 0.0:
			_begin_boss_windup()
			_state_timer = 1.25 if _phase_two else 1.85

	move_and_slide()
	position.z = 0.0

	for i in range(get_slide_collision_count()):
		var b := get_slide_collision(i).get_collider()
		if b is PlayerController:
			var p := b as PlayerController
			if not p.try_parry_incoming(global_position, _pending_unblockable, self):
				p.take_damage(24.0, _pending_unblockable, global_position)


func _begin_boss_windup() -> void:
	_attack_idx = (_attack_idx + 1) % 3
	_pending_attack = _attack_idx
	_pending_unblockable = (_attack_idx == 2 and _phase_two)
	var col := Color(1.0, 0.15, 0.2) if _pending_unblockable else Color(1.0, 0.85, 0.2)
	_glint_mesh.material_override = MeshFactory.get_solid_mat(col, 0.1, 0.1, col, 4.0)
	_windup_timer = 0.52
	AudioManager.play_sfx("enemy_glint")


func _execute_boss_attack(idx: int, unblockable: bool) -> void:
	if _player_ref == null:
		return
	var to_p := (_player_ref.global_position - global_position)
	to_p.z = 0.0
	var dir := to_p.normalized() if to_p.length() > 0.1 else Vector3.LEFT

	match idx:
		0:
			var count := 5 if _phase_two else 3
			for i in range(count):
				var angle := (float(i) - float(count - 1) * 0.5) * 0.24
				var v := Vector3(dir.x * cos(angle) - dir.y * sin(angle), dir.x * sin(angle) + dir.y * cos(angle), 0) * 12.5
				_spawn_orb(v, false)
		1:
			if boss_type == "stone_colossus":
				velocity.x = signf(dir.x) * 15.5
				velocity.y = 10.5
			else:
				_spawn_orb(dir * 16.5, false)
				_spawn_orb((dir + Vector3(0, 0.25, 0)).normalized() * 14.5, false)
		2:
			var burst := 8 if _phase_two else 5
			for i in range(burst):
				var a := float(i) * TAU / float(burst) + _anim_t
				_spawn_orb(Vector3(cos(a), sin(a), 0) * 11.0, unblockable)


func _spawn_orb(vel: Vector3, unblockable: bool) -> void:
	var orb := Projectile.new()
	orb.setup("boss_orb", vel, 22.0, false, unblockable)
	get_parent().add_child(orb)
	orb.global_position = global_position + vel.normalized() * 1.6


func on_parried(counter_damage: float) -> void:
	_windup_timer = 0.0
	_glint_mesh.visible = false
	_stagger_timer = 1.4
	take_damage(counter_damage, true, _player_ref.global_position if _player_ref else global_position)


func take_damage(amount: float, _heavy: bool = false, _from_pos: Vector3 = Vector3.ZERO) -> void:
	if not active:
		activate_boss()
	hp = maxf(0.0, hp - amount)
	_flash_timer = 0.16
	GameState.boss_hud_updated.emit(true, boss_title, hp, max_hp)
	AudioManager.play_sfx("hit")
	if hp <= 0.0:
		_on_defeated()


func _on_defeated() -> void:
	active = false
	GameState.boss_hud_updated.emit(false, "", 0.0, 1.0)
	GameState.add_cores(100)
	AudioManager.play_sfx("victory")
	MeshFactory.spawn_shock_ring(get_parent(), global_position, Color(1.0, 0.85, 0.25), 9.0, 0.6)
	boss_defeated.emit()
	queue_free()
