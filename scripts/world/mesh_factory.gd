class_name MeshFactory
extends RefCounted
## Loads sculpted .glb 3D models, high-res Nano Banana backdrops, normal-mapped PBR materials, and 2.5D foliage/FX props.

static var _materials: Dictionary = {}
static var _textures: Dictionary = {}
static var _shaders: Dictionary = {}
static var _models: Dictionary = {}


static func get_tex(tex_name: String) -> Texture2D:
	if _textures.has(tex_name):
		return _textures[tex_name]
	var path := "res://assets/textures/%s.png" % tex_name
	if ResourceLoader.exists(path):
		var t := load(path) as Texture2D
		_textures[tex_name] = t
		return t
	return null


static func get_art_tex(art_name: String) -> Texture2D:
	var key := "art_" + art_name
	if _textures.has(key):
		return _textures[key]
	var path := "res://assets/art/%s.png" % art_name
	if ResourceLoader.exists(path):
		var t := load(path) as Texture2D
		_textures[key] = t
		return t
	return null


static func get_shader(shader_name: String) -> Shader:
	if _shaders.has(shader_name):
		return _shaders[shader_name]
	var path := "res://assets/shaders/%s.gdshader" % shader_name
	if ResourceLoader.exists(path):
		var s := load(path) as Shader
		_shaders[shader_name] = s
		return s
	return null


static func load_model(model_name: String) -> Node3D:
	if not _models.has(model_name):
		var path := "res://assets/models/%s.glb" % model_name
		if ResourceLoader.exists(path):
			_models[model_name] = load(path)
	var packed: PackedScene = _models.get(model_name, null) as PackedScene
	if packed:
		return packed.instantiate() as Node3D
	return Node3D.new()


static func get_terrain_pbr_mat(side_tex: String, top_tex: String, top_tint: Color = Color.WHITE, side_tint: Color = Color.WHITE, metallic: float = 0.10) -> ShaderMaterial:
	var key := "tpbr_%s_%s_%s_%s_%.2f" % [side_tex, top_tex, top_tint.to_html(), side_tint.to_html(), metallic]
	if _materials.has(key):
		return _materials[key]
	var mat := ShaderMaterial.new()
	mat.shader = get_shader("terrain_pbr")
	mat.set_shader_parameter("side_albedo", get_tex(side_tex))
	mat.set_shader_parameter("side_normal", get_tex("%s_n" % side_tex))
	mat.set_shader_parameter("top_albedo", get_tex(top_tex))
	mat.set_shader_parameter("top_normal", get_tex("%s_n" % top_tex))
	mat.set_shader_parameter("top_tint", top_tint)
	mat.set_shader_parameter("side_tint", side_tint)
	mat.set_shader_parameter("metallic_amt", metallic)
	_materials[key] = mat
	return mat


static func make_organic_cliff(size: Vector3, mat: Material, seed_val: int = 1) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = TerrainMesher.build_cliff_mesh(size, seed_val)
	mi.material_override = mat
	return mi


static func get_textured_mat(tex_name: String, tint: Color = Color.WHITE, uv_scale: Vector3 = Vector3(1, 1, 1), roughness: float = 0.78, metallic: float = 0.12) -> StandardMaterial3D:
	var key := "tex_%s_%s_%s_%.2f_%.2f" % [tex_name, tint.to_html(), str(uv_scale), roughness, metallic]
	if _materials.has(key):
		return _materials[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = get_tex(tex_name)
	mat.albedo_color = tint
	mat.uv1_scale = uv_scale
	mat.uv1_triplanar = true
	mat.roughness = roughness
	mat.metallic = metallic
	var n_tex := get_tex("%s_n" % tex_name)
	if n_tex:
		mat.normal_enabled = true
		mat.normal_texture = n_tex
		mat.normal_scale = 1.65
	mat.rim_enabled = true
	mat.rim = 0.40
	mat.rim_tint = 0.55
	_materials[key] = mat
	return mat


static func get_solid_mat(color: Color, metallic: float = 0.2, roughness: float = 0.55, emission: Color = Color.BLACK, emission_energy: float = 0.0, transparent: bool = false, rim: float = 0.45) -> StandardMaterial3D:
	var key := "solid_%s_%.2f_%.2f_%s_%.2f_%s_%.2f" % [color.to_html(), metallic, roughness, emission.to_html(), emission_energy, str(transparent), rim]
	if _materials.has(key):
		return _materials[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metallic
	mat.roughness = roughness
	if rim > 0.0:
		mat.rim_enabled = true
		mat.rim = rim
		mat.rim_tint = 0.55
	if emission_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = emission_energy
	if transparent:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_materials[key] = mat
	return mat


static func make_box(size: Vector3, mat: Material, pos: Vector3 = Vector3.ZERO, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = size
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	return mi


static func make_sphere(radius: float, mat: Material, pos: Vector3 = Vector3.ZERO, scale_v: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	m.radial_segments = 16
	m.rings = 10
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.scale = scale_v
	return mi


static func make_capsule(radius: float, height: float, mat: Material, pos: Vector3 = Vector3.ZERO, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = height
	m.radial_segments = 12
	m.rings = 4
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	return mi


static func make_cylinder(radius_top: float, radius_bot: float, height: float, mat: Material, pos: Vector3 = Vector3.ZERO, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = radius_top
	m.bottom_radius = radius_bot
	m.height = height
	m.radial_segments = 14
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	return mi


static func make_backdrop_quad(art_name: String, size: Vector2, pos: Vector3, mirror_x: bool = false, tint: Color = Color.WHITE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = get_art_tex(art_name)
	mat.albedo_color = tint
	if mirror_x:
		mat.uv1_scale = Vector3(-1, 1, 1)
		mat.uv1_offset = Vector3(1, 0, 0)
	mi.material_override = mat
	mi.position = pos
	return mi


static func make_foliage_quad(tex_name: String, size: Vector2, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, tint: Color = Color.WHITE, sway_amt: float = 0.16, emission: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	q.subdivide_height = 4
	mi.mesh = q
	var mat := ShaderMaterial.new()
	mat.shader = get_shader("foliage_sway")
	mat.set_shader_parameter("leaf_tex", get_tex(tex_name))
	mat.set_shader_parameter("tint", tint)
	mat.set_shader_parameter("sway_amount", sway_amt)
	mat.set_shader_parameter("emission_strength", emission)
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	return mi


static func make_godray_quad(size: Vector2, pos: Vector3, rot_z_deg: float, tint: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	var mat := ShaderMaterial.new()
	mat.shader = get_shader("godray")
	mat.set_shader_parameter("ray_tex", get_tex("fx_godray"))
	mat.set_shader_parameter("ray_color", tint)
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = Vector3(0, 0, rot_z_deg)
	return mi


static func make_waterfall_quad(size: Vector2, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	var mat := ShaderMaterial.new()
	mat.shader = get_shader("waterfall")
	mat.set_shader_parameter("flow_tex", get_tex("fx_waterfall"))
	mi.material_override = mat
	mi.position = pos
	return mi


static func make_stone_arch(pos: Vector3, span: float, _height: float, _mat: Material) -> Node3D:
	var arch := load_model("arch_temple")
	arch.position = pos
	var s := clampf(span / 4.8, 0.85, 1.55)
	arch.scale = Vector3(s, s, s)
	return arch


static func build_explorer_rig() -> Node3D:
	var hero := load_model("hero")
	hero.name = "ExplorerRig"
	hero.scale = Vector3(1.08, 1.08, 1.08)
	return hero


static func build_trailbike_rig() -> Node3D:
	var root := Node3D.new()
	root.name = "TrailbikeRig"
	var fairing := get_solid_mat(Color(0.86, 0.28, 0.10), 0.62, 0.28)
	var frame := get_solid_mat(Color(0.14, 0.17, 0.22), 0.78, 0.32)
	var tire := get_solid_mat(Color(0.06, 0.06, 0.08), 0.1, 0.9)
	var glow := get_solid_mat(Color(0.28, 0.95, 1.0), 0.2, 0.15, Color(0.25, 0.95, 1.0), 3.0)

	root.add_child(make_capsule(0.26, 1.55, fairing, Vector3(0.05, 0.02, 0), Vector3(0, 0, 82)))
	root.add_child(make_box(Vector3(0.95, 0.32, 0.44), frame, Vector3(0.32, 0.24, 0), Vector3(0, 0, -22)))
	root.add_child(make_cylinder(0.08, 0.06, 0.95, frame, Vector3(0.60, 0.05, 0), Vector3(0, 0, -28)))
	root.add_child(make_cylinder(0.44, 0.44, 0.34, tire, Vector3(-0.74, -0.42, 0), Vector3(90, 0, 0)))
	root.add_child(make_cylinder(0.44, 0.44, 0.34, tire, Vector3(0.78, -0.42, 0), Vector3(90, 0, 0)))
	root.add_child(make_cylinder(0.20, 0.20, 0.37, glow, Vector3(-0.74, -0.42, 0), Vector3(90, 0, 0)))
	root.add_child(make_cylinder(0.20, 0.20, 0.37, glow, Vector3(0.78, -0.42, 0), Vector3(90, 0, 0)))
	root.add_child(make_sphere(0.16, glow, Vector3(0.98, 0.20, 0)))
	var rider := build_explorer_rig()
	rider.position = Vector3(-0.18, 0.48, 0)
	rider.rotation_degrees = Vector3(0, 0, -24)
	rider.scale = Vector3(0.78, 0.78, 0.78)
	root.add_child(rider)
	return root


static func build_submarine_rig() -> Node3D:
	var sub := load_model("submarine")
	sub.name = "SubmarineRig"
	sub.scale = Vector3(1.12, 1.12, 1.12)
	return sub


static func build_aircraft_rig() -> Node3D:
	var jet := load_model("aircraft")
	jet.name = "AircraftRig"
	jet.scale = Vector3(1.12, 1.12, 1.12)
	return jet


static func spawn_slash_arc(parent: Node, pos: Vector3, facing: float, color: Color = Color(0.3, 0.95, 1.0), scale_mult: float = 1.0) -> void:
	var arc := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.72 * scale_mult
	torus.outer_radius = 1.08 * scale_mult
	torus.rings = 16
	torus.ring_segments = 8
	arc.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color.r, color.g, color.b, 0.88)
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 3.2
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	arc.material_override = mat
	arc.position = pos + Vector3(facing * 0.65, 0.1, 0)
	arc.rotation_degrees = Vector3(90, 0, 0 if facing > 0 else 180)
	parent.add_child(arc)
	var tw := arc.create_tween()
	tw.set_parallel(true)
	tw.tween_property(arc, "scale", Vector3(1.35, 1.35, 1.35), 0.14)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.14)
	tw.chain().tween_callback(arc.queue_free)


static func spawn_shock_ring(parent: Node, pos: Vector3, color: Color, target_scale: float = 6.0, duration: float = 0.35) -> void:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.75
	torus.outer_radius = 1.0
	ring.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color.r, color.g, color.b, 0.85)
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 3.5
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = mat
	ring.position = pos
	ring.rotation_degrees = Vector3(90, 0, 0)
	parent.add_child(ring)
	var tw := ring.create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring, "scale", Vector3(target_scale, target_scale, target_scale), duration)
	tw.tween_property(mat, "albedo_color:a", 0.0, duration)
	tw.chain().tween_callback(ring.queue_free)
