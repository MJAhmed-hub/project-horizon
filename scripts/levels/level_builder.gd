class_name LevelBuilder
extends RefCounted
## Procedural 2.5D stage construction helpers: terrain, 3D parallax scenery, lighting, enemies, puzzles, and bosses.

var root: Node3D
var stage_idx: int = 0
var chapter: int = 1
var terrain_mat: Material
var accent_mat: Material
var exit_portal: WorldEntities.StageExitPortal


func _init(p_root: Node3D, p_stage_idx: int, p_chapter: int) -> void:
	root = p_root
	stage_idx = p_stage_idx
	chapter = p_chapter
	GameState.reset_stage_map(-12.0, 290.0)
	match chapter:
		1:
			terrain_mat = MeshFactory.get_textured_mat("moss_ground", Color.WHITE, Vector3(0.35, 0.35, 0.35))
			accent_mat = MeshFactory.get_textured_mat("jungle_stone", Color.WHITE, Vector3(0.4, 0.4, 0.4))
		2:
			terrain_mat = MeshFactory.get_textured_mat("abyss_rock", Color.WHITE, Vector3(0.35, 0.35, 0.35))
			accent_mat = MeshFactory.get_textured_mat("ocean_coral", Color.WHITE, Vector3(0.4, 0.4, 0.4))
		3:
			terrain_mat = MeshFactory.get_textured_mat("sky_metal", Color.WHITE, Vector3(0.4, 0.4, 0.4), 0.45, 0.55)
			accent_mat = MeshFactory.get_textured_mat("temple_gold", Color.WHITE, Vector3(0.4, 0.4, 0.4), 0.4, 0.6)
		_:
			terrain_mat = MeshFactory.get_textured_mat("obsidian_tech", Color.WHITE, Vector3(0.4, 0.4, 0.4), 0.35, 0.65)
			accent_mat = MeshFactory.get_textured_mat("temple_gold", Color(0.85, 0.78, 1.0), Vector3(0.4, 0.4, 0.4), 0.3, 0.7)


func setup_atmosphere(bg_top: Color, bg_bot: Color, fog_color: Color, fog_density: float, sun_color: Color, sun_energy: float) -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = bg_bot
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = bg_top.lerp(Color.WHITE, 0.25)
	env.ambient_light_energy = 0.75
	env.fog_enabled = true
	env.fog_light_color = fog_color
	env.fog_density = fog_density
	env.glow_enabled = bool(GameState.settings.get("glow_enabled", true))
	env.glow_intensity = 0.55
	env.glow_bloom = 0.2
	world_env.environment = env
	root.add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.light_color = sun_color
	sun.light_energy = sun_energy
	sun.rotation_degrees = Vector3(-38, -28, 0)
	var shad := int(GameState.settings.get("shadows_quality", 1))
	sun.shadow_enabled = shad > 0
	root.add_child(sun)


func add_parallax_backdrop(length_x: float) -> void:
	var bg_group := Node3D.new()
	bg_group.name = "ParallaxBackdrop"
	root.add_child(bg_group)

	var count := int(length_x / 10.0) + 4
	for i in range(count):
		var x := -12.0 + float(i) * 10.0
		var h := 9.0 + fmod(float(i * 37), 12.0)
		var z := -7.5 - fmod(float(i * 19), 11.0)
		var pillar := MeshFactory.make_box(Vector3(4.2, h, 3.6), accent_mat, Vector3(x, h * 0.25 - 4.0, z))
		bg_group.add_child(pillar)

		# Midground atmospheric accent (trees / coral / clouds / plasma towers)
		if i % 2 == 0:
			var glow_col := Color(0.25, 0.9, 0.45)
			if chapter == 2:
				glow_col = Color(0.15, 0.85, 1.0)
			elif chapter == 3:
				glow_col = Color(0.95, 0.95, 1.0)
			elif chapter == 4:
				glow_col = Color(0.9, 0.25, 0.85)
			var orb := MeshFactory.make_sphere(0.65, MeshFactory.get_solid_mat(glow_col, 0.1, 0.3, glow_col, 1.4), Vector3(x + 2.2, 4.5 + fmod(float(i * 13), 5.0), z + 2.0))
			bg_group.add_child(orb)


func add_block(center: Vector3, size: Vector3, use_accent: bool = false) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = center
	sb.collision_layer = 1
	sb.collision_mask = 2 | 4 | 8 | 16
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	sb.add_child(col)
	sb.add_child(MeshFactory.make_box(size, accent_mat if use_accent else terrain_mat))
	root.add_child(sb)
	return sb


func add_floor_segment(x_start: float, x_end: float, top_y: float = 0.0, thickness: float = 6.0, use_accent: bool = false) -> void:
	var w := x_end - x_start
	add_block(Vector3((x_start + x_end) * 0.5, top_y - thickness * 0.5, 0.0), Vector3(w, thickness, 3.6), use_accent)
	GameState.add_map_marker("floor", Vector3(x_start, top_y, x_end))


func add_platform(x: float, y: float, width: float = 4.5, use_accent: bool = true) -> void:
	add_block(Vector3(x, y, 0.0), Vector3(width, 0.65, 2.8), use_accent)


func add_moving_platform(pos: Vector3, size: Vector3, offset: Vector3, speed: float = 1.6) -> void:
	root.add_child(WorldEntities.MovingPlatform.new(pos, size, offset, speed, accent_mat))


func add_pendulum(pos: Vector3, length: float = 5.0, spd: float = 2.2, max_ang_deg: float = 50.0) -> void:
	root.add_child(WorldEntities.PendulumTrap.new(pos, length, spd, max_ang_deg))


func add_wall(x: float, y_bot: float, y_top: float, width: float = 2.0) -> void:
	var h := y_top - y_bot
	add_block(Vector3(x, (y_bot + y_top) * 0.5, 0.0), Vector3(width, h, 3.6), true)


func add_hazard(kind: String, pos: Vector3, size: Vector3, dmg: float = 22.0) -> void:
	root.add_child(WorldEntities.HazardVolume.new(kind, pos, size, dmg))


func add_checkpoint(pos: Vector3) -> void:
	root.add_child(WorldEntities.CheckpointBeacon.new(pos))
	GameState.add_map_marker("shrine", pos, "Shrine")


func add_collectible(kind: String, pos: Vector3, relic_id: int = 0) -> void:
	if kind == "relic" and GameState.relics_collected.has("%d_%d" % [stage_idx, relic_id]):
		return
	root.add_child(WorldEntities.CollectibleItem.new(kind, pos, stage_idx, relic_id))
	if kind == "relic":
		GameState.add_map_marker("relic", pos, "Relic")


func add_core_arc(x_start: float, y_base: float, count: int = 4, step_x: float = 1.6, arc_h: float = 1.4) -> void:
	for i in range(count):
		var t := float(i) / maxf(1.0, float(count - 1))
		var y := y_base + sin(t * PI) * arc_h
		add_collectible("core", Vector3(x_start + float(i) * step_x, y, 0))


func add_enemy(enemy_type: String, pos: Vector3, patrol: float = 5.5) -> EnemyBase:
	var e := EnemyBase.new()
	e.setup(enemy_type, patrol)
	root.add_child(e)
	e.global_position = pos
	return e


func add_puzzle_gate(gate_id: String, gate_pos: Vector3, gate_size: Vector3, switch_pos: Vector3) -> WorldEntities.EnergyGate:
	var gate := WorldEntities.EnergyGate.new(gate_id, gate_pos, gate_size)
	root.add_child(gate)
	var sw := WorldEntities.SwitchLever.new(switch_pos, gate)
	root.add_child(sw)
	GameState.add_map_marker("gate", gate_pos, gate_id)
	return gate


func add_water(pos: Vector3, size: Vector3) -> void:
	root.add_child(WorldEntities.WaterVolume.new(pos, size))


func add_vehicle_dock(mode: String, pos: Vector3) -> void:
	root.add_child(WorldEntities.VehicleDock.new(mode, pos))


func add_story_trigger(pos: Vector3, size: Vector3, entries: Array, objective: String = "") -> void:
	root.add_child(WorldEntities.StoryTrigger.new(pos, size, entries, objective))


func add_exit_portal(pos: Vector3, locked: bool = false) -> WorldEntities.StageExitPortal:
	exit_portal = WorldEntities.StageExitPortal.new(pos, locked)
	root.add_child(exit_portal)
	GameState.add_map_marker("exit", pos, "Exit")
	return exit_portal


func add_boss(boss_type: String, pos: Vector3, arena_center: Vector3) -> BossController:
	var b := BossController.new()
	b.setup(boss_type, arena_center)
	root.add_child(b)
	b.global_position = pos
	GameState.add_map_marker("boss", pos, boss_type)
	return b
