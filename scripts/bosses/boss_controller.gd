class_name BossController
extends CharacterBody3D
## Multi-phase Chapter Boss AI for Stone Colossus, Leviathan Kraken, Sky Dreadnought, and Archon Core.

signal boss_defeated

var boss_type: String = "stone_colossus"
var boss_title: String = "Stone Colossus"
var hp: float = 450.0
var max_hp: float = 450.0
var active: bool = false

var _arena_center: Vector3 = Vector3.ZERO
var _state_timer: float = 1.6
var _attack_idx: int = 0
var _phase_two: bool = false
var _flash_timer: float = 0.0
var _anim_t: float = 0.0
var _visual: Node3D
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
			max_hp = 480.0
			box.size = Vector3(2.8, 3.8, 2.0)
			var stone := MeshFactory.get_textured_mat("jungle_stone", Color(0.85, 0.85, 0.8))
			var gold := MeshFactory.get_textured_mat("temple_gold")
			var core := MeshFactory.get_solid_mat(Color(1.0, 0.45, 0.1), 0.2, 0.2, Color(1.0, 0.4, 0.1), 3.0)
			_visual.add_child(MeshFactory.make_box(Vector3(2.4, 2.8, 1.6), stone, Vector3(0, 0.2, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(1.4, 1.1, 1.2), gold, Vector3(0, 2.0, 0)))
			_visual.add_child(MeshFactory.make_sphere(0.55, core, Vector3(-0.9, 0.5, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.9, 2.2, 0.8), stone, Vector3(-1.6, 0.1, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(0.9, 2.2, 0.8), stone, Vector3(1.6, 0.1, 0)))
		"leviathan_kraken":
			boss_title = "LEVIATHAN KRAKEN — Abyssal Sovereign"
			max_hp = 580.0
			box.size = Vector3(3.4, 3.2, 2.0)
			var hull := MeshFactory.get_solid_mat(Color(0.22, 0.10, 0.34), 0.35, 0.45)
			var bio := MeshFactory.get_solid_mat(Color(0.2, 0.95, 0.85), 0.1, 0.2, Color(0.2, 0.95, 0.85), 2.8)
			_visual.add_child(MeshFactory.make_sphere(1.5, hull, Vector3(0, 0.4, 0), Vector3(1.2, 1.0, 0.9)))
			_visual.add_child(MeshFactory.make_sphere(0.45, bio, Vector3(-1.1, 0.3, 0.4)))
			for t_i in range(4):
				_visual.add_child(MeshFactory.make_cylinder(0.24, 0.10, 2.4, hull, Vector3(-0.8 + t_i * 0.55, -1.3, 0), Vector3(0, 0, -15 + t_i * 10)))
		"sky_dreadnought":
			boss_title = "SKY DREADNOUGHT — Storm Armada Flagship"
			max_hp = 680.0
			box.size = Vector3(4.6, 2.4, 2.2)
			var steel := MeshFactory.get_textured_mat("sky_metal", Color(0.65, 0.72, 0.82), Vector3(2, 2, 2), 0.4, 0.7)
			var reactor := MeshFactory.get_solid_mat(Color(1.0, 0.25, 0.25), 0.1, 0.2, Color(1.0, 0.25, 0.25), 3.2)
			_visual.add_child(MeshFactory.make_box(Vector3(4.4, 1.5, 1.8), steel))
			_visual.add_child(MeshFactory.make_box(Vector3(1.8, 0.9, 1.2), steel, Vector3(0.4, 1.1, 0)))
			_visual.add_child(MeshFactory.make_sphere(0.55, reactor, Vector3(-1.8, 0, 0)))
		"archon_core":
			boss_title = "ARCHON WARDEN — Heart of the Horizon"
			max_hp = 850.0
			box.size = Vector3(2.8, 3.6, 2.0)
			var obs := MeshFactory.get_textured_mat("obsidian_tech")
			var plasma := MeshFactory.get_solid_mat(Color(0.95, 0.25, 0.85), 0.2, 0.15, Color(0.95, 0.25, 0.85), 3.5)
			_visual.add_child(MeshFactory.make_sphere(1.25, obs, Vector3(0, 0.2, 0)))
			_visual.add_child(MeshFactory.make_box(Vector3(2.8, 0.35, 2.8), plasma, Vector3(0, 0.2, 0), Vector3(25, 0, 25)))
			_visual.add_child(MeshFactory.make_sphere(0.55, plasma, Vector3(0, 0.2, 0)))

	hp = max_hp
	col.shape = box
	add_child(col)
	add_child(_visual)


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
		if boss_type == "archon_core":
			boss_title = "THE HORIZON CORE — True Awakening"
			GameState.boss_hud_updated.emit(true, boss_title, hp, max_hp)

	# Hover / positioning
	var float_y := sin(_anim_t * 2.2) * 1.4
	if boss_type == "stone_colossus":
		velocity.y -= 28.0 * delta
		velocity.x = lerpf(velocity.x, 0.0, delta * 3.0)
	else:
		var target_pos := _arena_center + Vector3(6.5, float_y + 1.5, 0)
		if boss_type == "archon_core":
			target_pos.x = _arena_center.x + cos(_anim_t * 1.1) * 5.5
		velocity = (target_pos - global_position) * 2.5

	_state_timer -= delta
	if _state_timer <= 0.0:
		_perform_boss_attack()
		_state_timer = 1.15 if _phase_two else 1.75

	move_and_slide()
	position.z = 0.0

	for i in range(get_slide_collision_count()):
		var b := get_slide_collision(i).get_collider()
		if b is PlayerController:
			(b as PlayerController).take_damage(24.0)


func _perform_boss_attack() -> void:
	if _player_ref == null:
		return
	_attack_idx = (_attack_idx + 1) % 3
	var to_p := (_player_ref.global_position - global_position)
	to_p.z = 0.0
	var dir := to_p.normalized() if to_p.length() > 0.1 else Vector3.LEFT

	match _attack_idx:
		0:
			# Fan volley of boss orbs
			var count := 5 if _phase_two else 3
			for i in range(count):
				var angle := (float(i) - float(count - 1) * 0.5) * 0.24
				var v := Vector3(dir.x * cos(angle) - dir.y * sin(angle), dir.x * sin(angle) + dir.y * cos(angle), 0) * 12.0
				_spawn_orb(v)
		1:
			# Dash / Slam
			if boss_type == "stone_colossus":
				velocity.x = signf(dir.x) * 14.0
				velocity.y = 10.5
			else:
				_spawn_orb(dir * 16.5)
				_spawn_orb((dir + Vector3(0, 0.25, 0)).normalized() * 14.5)
		2:
			# Radial burst in phase 2 or targeted barrage
			var burst := 8 if _phase_two else 4
			for i in range(burst):
				var a := float(i) * TAU / float(burst) + _anim_t
				_spawn_orb(Vector3(cos(a), sin(a), 0) * 10.5)


func _spawn_orb(vel: Vector3) -> void:
	var orb := Projectile.new()
	orb.setup("boss_orb", vel, 20.0, false)
	get_parent().add_child(orb)
	orb.global_position = global_position + vel.normalized() * 1.6


func take_damage(amount: float) -> void:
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
	GameState.add_cores(80)
	AudioManager.play_sfx("victory")
	boss_defeated.emit()
	queue_free()
