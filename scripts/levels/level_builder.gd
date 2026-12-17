class_name LevelBuilder
extends RefCounted
## Multi-plane 2.5D stage builder: beveled terrain + trim caps, carved arches, foliage, god-rays, waterfalls, foreground silhouettes & ambient particles.

var root: Node3D
var stage_idx: int = 0
var chapter: int = 1
var terrain_mat: Material
var accent_mat: Material
var trim_mat: Material
var exit_portal: WorldEntities.StageExitPortal


func _init(p_root: Node3D, p_stage_idx: int, p_chapter: int) -> void:
	root = p_root
	stage_idx = p_stage_idx
	chapter = p_chapter
	GameState.reset_stage_map(-12.0, 290.0)
	match chapter:
		1:
			terrain_mat = MeshFactory.get_textured_mat("moss_ground", Color.WHITE, Vector3(0.32, 0.32, 0.32), 0.82, 0.08)
			accent_mat = MeshFactory.get_textured_mat("jungle_stone", Color.WHITE, Vector3(0.38, 0.38, 0.38), 0.75, 0.12)
			trim_mat = MeshFactory.get_solid_mat(Color(0.18, 0.42, 0.16), 0.05, 0.88)
		2:
			terrain_mat = MeshFactory.get_textured_mat("abyss_rock", Color.WHITE, Vector3(0.34, 0.34, 0.34), 0.72, 0.15)
			accent_mat = MeshFactory.get_textured_mat("ocean_coral", Color.WHITE, Vector3(0.38, 0.38, 0.38), 0.65, 0.12)
			trim_mat = MeshFactory.get_solid_mat(Color(0.12, 0.52, 0.68), 0.15, 0.65)
		3:
			terrain_mat = MeshFactory.get_textured_mat("sky_metal", Color.WHITE, Vector3(0.38, 0.38, 0.38), 0.42, 0.62)
			accent_mat = MeshFactory.get_textured_mat("temple_gold", Color.WHITE, Vector3(0.38, 0.38, 0.38), 0.38, 0.68)
			trim_mat = MeshFactory.get_solid_mat(Color(0.75, 0.82, 0.90), 0.72, 0.28)
		_:
			terrain_mat = MeshFactory.get_textured_mat("obsidian_tech", Color.WHITE, Vector3(0.36, 0.36, 0.36), 0.35, 0.65)
			accent_mat = MeshFactory.get_textured_mat("temple_gold", Color(0.85, 0.78, 1.0), Vector3(0.38, 0.38, 0.38), 0.30, 0.72)
			trim_mat = MeshFactory.get_solid_mat(Color(0.35, 0.18, 0.55), 0.45, 0.35, Color(0.45, 0.2, 0.8), 0.8)


func setup_atmosphere(bg_top: Color, bg_bot: Color, fog_color: Color, fog_density: float, sun_color: Color, sun_energy: float) -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = bg_bot
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = bg_top.lerp(Color.WHITE, 0.22)
	env.ambient_light_energy = 0.85
	env.fog_enabled = true
	env.fog_light_color = fog_color
	env.fog_density = fog_density
	env.glow_enabled = bool(GameState.settings.get("glow_enabled", true))
	env.glow_intensity = 0.72
	env.glow_bloom = 0.28
	world_env.environment = env
	root.add_child(world_env)

	# Primary directional sunlight / skylight
	var sun := DirectionalLight3D.new()
	sun.light_color = sun_color
	sun.light_energy = sun_energy
	sun.rotation_degrees = Vector3(-42, -26, 0)
	var shad := int(GameState.settings.get("shadows_quality", 1))
	sun.shadow_enabled = shad > 0
	root.add_child(sun)

	# Cool fill/rim directional light from opposite side for Grimvalor/Ori silhouette pop
	var rim_light := DirectionalLight3D.new()
	rim_light.light_color = bg_top.lerp(Color(0.55, 0.88, 1.0), 0.5)
	rim_light.light_energy = 0.55
	rim_light.rotation_degrees = Vector3(25, 145, 0)
	root.add_child(rim_light)


func add_parallax_backdrop(length_x: float) -> void:
	var bg_group := Node3D.new()
	bg_group.name = "ParallaxBackdrop"
	root.add_child(bg_group)

	var ray_col := Color(1.0, 0.92, 0.62, 0.22)
	var crystal_tint := Color(0.35, 1.0, 0.78)
	if chapter == 2:
		ray_col = Color(0.35, 0.88, 1.0, 0.24)
		crystal_tint = Color(0.35, 0.88, 1.0)
	elif chapter == 3:
		ray_col = Color(1.0, 0.96, 0.84, 0.16)
		crystal_tint = Color(0.85, 0.95, 1.0)
	elif chapter == 4:
		ray_col = Color(0.85, 0.35, 1.0, 0.20)
		crystal_tint = Color(0.95, 0.35, 0.90)

	# Distant Atmospheric Horizon Silhouettes (Z = -24 to -14)
	var far_count := int(length_x / 18.0) + 4
	for j in range(far_count):
		var fx := -16.0 + float(j) * 18.0
		var fh := 16.0 + fmod(float(j * 41), 14.0)
		var fz := -18.0 - fmod(float(j * 17), 9.0)
		bg_group.add_child(MeshFactory.make_box(Vector3(9.5, fh, 5.0), accent_mat, Vector3(fx, fh * 0.25 - 6.0, fz)))
		if chapter == 2 and j % 2 == 0:
			# Sunken domed ocean temple silhouettes (Image 2)
			bg_group.add_child(MeshFactory.make_sphere(3.6, accent_mat, Vector3(fx, fh * 0.5 - 3.0, fz)))
			bg_group.add_child(MeshFactory.make_cylinder(0.45, 0.65, 5.5, accent_mat, Vector3(fx, fh * 0.5 + 1.5, fz)))

	# Midground Ruin Arches, Foliage, Waterfalls, God-Rays, Crystals & Foreground Framing
	var count := int(length_x / 11.0) + 4
	for i in range(count):
		var x := -10.0 + float(i) * 11.0
		var z := -4.8 - fmod(float(i * 13), 4.5)

		# Carved stone archways & pillars
		if i % 2 == 0:
			bg_group.add_child(MeshFactory.make_stone_arch(Vector3(x, -2.5, z), 5.6, 8.2, accent_mat))
		else:
			var h := 11.0 + fmod(float(i * 29), 8.0)
			bg_group.add_child(MeshFactory.make_cylinder(0.85, 1.15, h, accent_mat, Vector3(x, h * 0.2 - 3.0, z)))

		# Volumetric God-Ray light shafts slicing diagonally
		if i % 2 == 0:
			bg_group.add_child(MeshFactory.make_godray_quad(Vector2(7.5, 22.0), Vector3(x + 2.0, 6.5, -2.8), -22.0, ray_col))

		# Chapter-specific rich organic props
		if chapter == 1:
			bg_group.add_child(MeshFactory.make_foliage_quad("foliage_monstera", Vector2(5.2, 5.2), Vector3(x + 1.5, 5.8, -2.2), Vector3(0, 0, -16 + (i % 3) * 14), Color(0.75, 0.92, 0.52), 0.22))
			bg_group.add_child(MeshFactory.make_foliage_quad("foliage_vines", Vector2(3.6, 7.2), Vector3(x - 1.2, 7.4, -1.8), Vector3.ZERO, Color(0.65, 0.88, 0.45), 0.24))
			if i % 3 == 1:
				bg_group.add_child(MeshFactory.make_foliage_quad("prop_crystals", Vector2(2.4, 2.4), Vector3(x + 3.0, 0.8, -1.8), Vector3.ZERO, crystal_tint, 0.0, 1.8))
			if i % 4 == 2:
				bg_group.add_child(MeshFactory.make_waterfall_quad(Vector2(2.6, 13.5), Vector3(x + 4.5, 4.0, -5.5)))
		elif chapter == 2:
			bg_group.add_child(MeshFactory.make_foliage_quad("prop_coral_fan", Vector2(3.4, 3.4), Vector3(x + 1.2, -5.8, -1.8), Vector3.ZERO, Color(1.0, 0.65, 0.85), 0.24, 0.7))
			if i % 2 == 1:
				bg_group.add_child(MeshFactory.make_foliage_quad("prop_crystals", Vector2(2.8, 2.8), Vector3(x - 2.0, -5.4, -2.2), Vector3.ZERO, crystal_tint, 0.0, 2.0))
		elif chapter == 3:
			if i % 3 == 0:
				bg_group.add_child(MeshFactory.make_waterfall_quad(Vector2(3.2, 16.0), Vector3(x + 2.5, 2.0, -6.5)))
			bg_group.add_child(MeshFactory.make_foliage_quad("foliage_vines", Vector2(3.8, 7.5), Vector3(x, 8.2, -2.4), Vector3.ZERO, Color(0.68, 0.90, 0.48), 0.26))
		else:
			bg_group.add_child(MeshFactory.make_foliage_quad("prop_crystals", Vector2(3.2, 3.2), Vector3(x + 1.5, 1.0, -2.0), Vector3.ZERO, crystal_tint, 0.0, 2.4))

		# Dark Foreground Silhouette Framing (Z = +4.4, like Image 1 & Image 4!)
		if i % 3 == 0:
			var fg_tex := "foliage_monstera" if chapter in [1, 3] else ("prop_coral_fan" if chapter == 2 else "prop_crystals")
			var fg_y := 5.2 if chapter in [1, 3] else -3.8
			bg_group.add_child(MeshFactory.make_foliage_quad(fg_tex, Vector2(4.6, 4.6), Vector3(x + 3.2, fg_y, 4.3), Vector3(0, 0, 12), Color(0.05, 0.08, 0.09), 0.20))

		# Subtle warm/bio local point lights along the path
		if i % 3 == 0:
			var pl := OmniLight3D.new()
			pl.light_color = crystal_tint if chapter != 1 else Color(0.45, 1.0, 0.72)
			pl.light_energy = 1.6
			pl.omni_range = 10.5
			pl.position = Vector3(x + 2.5, 2.5, 0.8)
			bg_group.add_child(pl)

	# Ambient floating motes / bubbles / embers particles
	_add_ambient_particles(bg_group, length_x, crystal_tint)


func _add_ambient_particles(parent: Node3D, length_x: float, tint: Color) -> void:
	if int(GameState.settings.get("particles_quality", 1)) == 0:
		return
	var p := GPUParticles3D.new()
	p.amount = 64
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
	pm.color = Color(tint.r, tint.g, tint.b, 0.75)
	p.process_material = pm

	var q := QuadMesh.new()
	q.size = Vector2(0.16, 0.16)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_color = tint
	mat.emission_enabled = true
	mat.emission = tint
	mat.emission_energy_multiplier = 2.6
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
	sb.add_child(MeshFactory.make_box(size, accent_mat if use_accent else terrain_mat))
	# Overhanging carved stone/moss ledge cap for 2.5D depth
	if size.x >= 2.0 and size.y >= 0.4:
		var cap_h := minf(0.28, size.y * 0.35)
		sb.add_child(MeshFactory.make_box(Vector3(size.x + 0.18, cap_h, size.z + 0.22), trim_mat, Vector3(0, size.y * 0.5 - cap_h * 0.35, 0)))
	root.add_child(sb)
	return sb


func add_floor_segment(x_start: float, x_end: float, top_y: float = 0.0, thickness: float = 6.0, use_accent: bool = false) -> void:
	var w := x_end - x_start
	add_block(Vector3((x_start + x_end) * 0.5, top_y - thickness * 0.5, 0.0), Vector3(w, thickness, 3.6), use_accent)
	GameState.add_map_marker("floor", Vector3(x_start, top_y, x_end))


func add_platform(x: float, y: float, width: float = 4.5, use_accent: bool = true) -> void:
	add_block(Vector3(x, y, 0.0), Vector3(width, 0.72, 2.8), use_accent)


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
