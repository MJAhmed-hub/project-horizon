class_name LevelBuilder
extends RefCounted
## Console-level 2.5D stage builder: ACES Filmic lighting, triplanar PBR organic cliffs, sculpted arches, 3D crystals, individual foliage, statues & VFX.

var root: Node3D
var stage_idx: int = 0
var chapter: int = 1
var terrain_mat: Material
var accent_mat: Material
var exit_portal: WorldEntities.StageExitPortal
var _block_seed: int = 1


func _init(p_root: Node3D, p_stage_idx: int, p_chapter: int) -> void:
	root = p_root
	stage_idx = p_stage_idx
	chapter = p_chapter
	GameState.reset_stage_map(-12.0, 290.0)
	match chapter:
		1:
			terrain_mat = MeshFactory.get_terrain_pbr_mat("jungle_stone", "moss_ground", Color(0.68, 0.94, 0.56), Color(0.92, 0.94, 0.90), 0.08)
			accent_mat = MeshFactory.get_terrain_pbr_mat("jungle_stone", "jungle_stone", Color(0.84, 0.94, 0.72), Color(0.95, 0.92, 0.86), 0.12)
		2:
			terrain_mat = MeshFactory.get_terrain_pbr_mat("abyss_rock", "ocean_coral", Color(0.65, 0.92, 1.0), Color(0.80, 0.88, 0.98), 0.16)
			accent_mat = MeshFactory.get_terrain_pbr_mat("ocean_coral", "ocean_coral", Color(0.75, 0.95, 1.0), Color(0.86, 0.92, 1.0), 0.14)
		3:
			terrain_mat = MeshFactory.get_terrain_pbr_mat("sky_metal", "sky_metal", Color(0.94, 0.97, 1.0), Color(0.86, 0.90, 0.96), 0.58)
			accent_mat = MeshFactory.get_terrain_pbr_mat("temple_gold", "sky_metal", Color(0.96, 0.92, 0.84), Color(0.98, 0.88, 0.68), 0.62)
		_:
			terrain_mat = MeshFactory.get_terrain_pbr_mat("obsidian_tech", "obsidian_tech", Color(0.82, 0.74, 1.0), Color(0.86, 0.84, 0.96), 0.55)
			accent_mat = MeshFactory.get_terrain_pbr_mat("obsidian_tech", "temple_gold", Color(0.95, 0.82, 0.55), Color(0.85, 0.80, 0.95), 0.65)


func setup_atmosphere(bg_top: Color, bg_bot: Color, fog_color: Color, fog_density: float, sun_color: Color, sun_energy: float) -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = bg_bot
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.14
	env.tonemap_white = 6.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = bg_top.lerp(Color.WHITE, 0.25)
	env.ambient_light_energy = 0.76
	env.fog_enabled = true
	env.fog_light_color = fog_color
	env.fog_density = fog_density * 0.45
	env.glow_enabled = bool(GameState.settings.get("glow_enabled", true))
	env.glow_intensity = 0.88
	env.glow_bloom = 0.34
	env.glow_hdr_threshold = 0.90
	world_env.environment = env
	root.add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.light_color = sun_color
	sun.light_energy = sun_energy * 1.15
	sun.rotation_degrees = Vector3(-42, -26, 0)
	var shad := int(GameState.settings.get("shadows_quality", 1))
	sun.shadow_enabled = shad > 0
	root.add_child(sun)

	var rim_light := DirectionalLight3D.new()
	rim_light.light_color = bg_top.lerp(Color(0.55, 0.90, 1.0), 0.55)
	rim_light.light_energy = 0.72
	rim_light.rotation_degrees = Vector3(22, 148, 0)
	root.add_child(rim_light)


func add_parallax_backdrop(length_x: float) -> void:
	var bg_group := Node3D.new()
	bg_group.name = "ParallaxBackdrop"
	root.add_child(bg_group)

	var ray_col := Color(1.0, 0.92, 0.62, 0.22)
	var crystal_tint := Color(0.30, 1.0, 0.82)
	if chapter == 2:
		ray_col = Color(0.35, 0.88, 1.0, 0.24)
		crystal_tint = Color(0.30, 0.90, 1.0)
	elif chapter == 3:
		ray_col = Color(1.0, 0.96, 0.84, 0.14)
		crystal_tint = Color(0.85, 0.95, 1.0)
	elif chapter == 4:
		ray_col = Color(0.85, 0.35, 1.0, 0.20)
		crystal_tint = Color(0.95, 0.35, 0.90)

	# Midground sculpted stone arches, guardian monoliths, 3D glowing crystals, foliage, waterfalls & foreground silhouettes
	var count := int(length_x / 11.0) + 4
	for i in range(count):
		var x := -10.0 + float(i) * 11.0
		var z := -5.2 - fmod(float(i * 13), 4.2)

		if i % 2 == 0:
			bg_group.add_child(MeshFactory.make_stone_arch(Vector3(x, -3.5, z), 5.6, 8.2, accent_mat))
		elif i % 3 == 1:
			bg_group.add_child(MeshFactory.make_foliage_quad("prop_ruin_statue", Vector2(4.8, 4.8), Vector3(x, 1.8, z), Vector3.ZERO, Color(0.88, 0.92, 0.86), 0.0))

		if i % 2 == 0:
			bg_group.add_child(MeshFactory.make_godray_quad(Vector2(7.5, 22.0), Vector3(x + 2.0, 6.5, -3.0), -22.0, ray_col))

		if chapter == 1:
			var leaf_tex := "foliage_monstera" if i % 2 == 0 else ("foliage_fern_l" if i % 4 == 1 else "foliage_fern_r")
			bg_group.add_child(MeshFactory.make_foliage_quad(leaf_tex, Vector2(4.4, 4.4), Vector3(x + 1.5, 5.6, -2.0), Vector3(0, 0, -14 + (i % 3) * 12), Color(0.88, 0.98, 0.78), 0.22))
			bg_group.add_child(MeshFactory.make_foliage_quad("foliage_vines", Vector2(3.6, 7.2), Vector3(x - 1.2, 7.4, -1.8), Vector3.ZERO, Color(0.65, 0.88, 0.45), 0.24))
			if i % 3 == 1:
				var crys := MeshFactory.load_model("crystal_cluster")
				crys.position = Vector3(x + 2.6, 0.05, -1.6)
				crys.scale = Vector3(1.1, 1.1, 1.1)
				bg_group.add_child(crys)
			if i % 4 == 2:
				bg_group.add_child(MeshFactory.make_waterfall_quad(Vector2(2.8, 14.0), Vector3(x + 4.5, 4.0, -6.5)))
		elif chapter == 2:
			bg_group.add_child(MeshFactory.make_foliage_quad("prop_coral_fan", Vector2(3.6, 3.6), Vector3(x + 1.2, -5.8, -1.8), Vector3.ZERO, Color(1.0, 0.78, 0.92), 0.24, 0.65))
			if i % 2 == 1:
				var crys2 := MeshFactory.load_model("crystal_cluster")
				crys2.position = Vector3(x - 1.8, -7.8, -1.8)
				crys2.scale = Vector3(1.25, 1.25, 1.25)
				bg_group.add_child(crys2)
		elif chapter == 3:
			if i % 3 == 0:
				bg_group.add_child(MeshFactory.make_waterfall_quad(Vector2(3.4, 16.0), Vector3(x + 2.5, 2.0, -7.5)))
			var f_tex := "foliage_fern_l" if i % 2 == 0 else "foliage_fern_r"
			bg_group.add_child(MeshFactory.make_foliage_quad(f_tex, Vector2(4.2, 4.2), Vector3(x, 7.6, -2.4), Vector3.ZERO, Color(0.84, 0.96, 0.74), 0.24))
		else:
			var crys4 := MeshFactory.load_model("crystal_cluster")
			crys4.position = Vector3(x + 1.5, 0.05, -1.8)
			crys4.scale = Vector3(1.3, 1.3, 1.3)
			bg_group.add_child(crys4)

		# Dark Foreground Silhouette Framing (Z = +4.4)
		if i % 3 == 0:
			var fg_tex: String = "foliage_monstera" if chapter in [1, 3] else ("prop_coral_fan" if chapter == 2 else "prop_ruin_statue")
			var fg_y: float = 5.4 if chapter in [1, 3] else -3.6
			bg_group.add_child(MeshFactory.make_foliage_quad(fg_tex, Vector2(4.6, 4.6), Vector3(x + 3.2, fg_y, 4.4), Vector3(0, 0, 10), Color(0.03, 0.05, 0.06), 0.20))

		if i % 3 == 0:
			var pl := OmniLight3D.new()
			pl.light_color = crystal_tint if chapter != 1 else Color(0.45, 1.0, 0.72)
			pl.light_energy = 1.8
			pl.omni_range = 11.5
			pl.position = Vector3(x + 2.5, 2.5, 1.0)
			bg_group.add_child(pl)

	_add_ambient_particles(bg_group, length_x, crystal_tint)


func _add_ambient_particles(parent: Node3D, length_x: float, tint: Color) -> void:
	if int(GameState.settings.get("particles_quality", 1)) == 0:
		return
	var p := GPUParticles3D.new()
	p.amount = 80
	p.lifetime = 4.5
	p.preprocess = 2.0
	p.position = Vector3(length_x * 0.45, 3.0, 0.5)
	p.visibility_aabb = AABB(Vector3(-length_x * 0.6, -15, -6), Vector3(length_x * 1.2, 30, 12))

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(length_x * 0.5, 8.0, 2.5)
	pm.gravity = Vector3(0.15, 0.55 if chapter in [2, 4] else 0.12, 0.0)
	pm.initial_velocity_min = 0.25
	pm.initial_velocity_max = 0.85
	pm.scale_min = 0.6
	pm.scale_max = 1.6
	pm.color = Color(tint.r, tint.g, tint.b, 0.78)
	p.process_material = pm

	var q := QuadMesh.new()
	q.size = Vector2(0.16, 0.16)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_color = tint
	mat.emission_enabled = true
	mat.emission = tint
	mat.emission_energy_multiplier = 2.8
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.material = mat
	p.draw_pass_1 = q
	parent.add_child(p)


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

	_block_seed += 1
	var mat := accent_mat if use_accent else terrain_mat
	sb.add_child(MeshFactory.make_organic_cliff(size, mat, _block_seed))
	root.add_child(sb)
	return sb


func add_floor_segment(x_start: float, x_end: float, top_y: float = 0.0, thickness: float = 6.0, use_accent: bool = false) -> void:
	# Chunk wide floor segments into ~18-unit sculpted cliff modules for richer organic silhouette!
	var cur := x_start
	while cur < x_end:
		var seg_end := minf(cur + 18.0, x_end)
		var w := seg_end - cur
		add_block(Vector3((cur + seg_end) * 0.5, top_y - thickness * 0.5, 0.0), Vector3(w, thickness, 3.8), use_accent)
		cur = seg_end
	GameState.add_map_marker("floor", Vector3(x_start, top_y, x_end))


func add_platform(x: float, y: float, width: float = 4.5, use_accent: bool = true) -> void:
	add_block(Vector3(x, y, 0.0), Vector3(width, 0.85, 2.9), use_accent)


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
