class_name MeshFactory
extends RefCounted
## Cached PBR materials and detailed 2.5D composite mesh builders.

static var _materials: Dictionary = {}
static var _textures: Dictionary = {}


static func get_tex(tex_name: String) -> Texture2D:
	if _textures.has(tex_name):
		return _textures[tex_name]
	var path := "res://assets/textures/%s.png" % tex_name
	if ResourceLoader.exists(path):
		var t := load(path) as Texture2D
		_textures[tex_name] = t
		return t
	return null


static func get_textured_mat(tex_name: String, tint: Color = Color.WHITE, uv_scale: Vector3 = Vector3(1, 1, 1), roughness: float = 0.85, metallic: float = 0.1) -> StandardMaterial3D:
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
	_materials[key] = mat
	return mat


static func get_solid_mat(color: Color, metallic: float = 0.2, roughness: float = 0.6, emission: Color = Color.BLACK, emission_energy: float = 0.0, transparent: bool = false) -> StandardMaterial3D:
	var key := "solid_%s_%.2f_%.2f_%s_%.2f_%s" % [color.to_html(), metallic, roughness, emission.to_html(), emission_energy, str(transparent)]
	if _materials.has(key):
		return _materials[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metallic
	mat.roughness = roughness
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
	m.radial_segments = 14
	m.rings = 8
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.scale = scale_v
	return mi


static func make_cylinder(radius_top: float, radius_bot: float, height: float, mat: Material, pos: Vector3 = Vector3.ZERO, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = radius_top
	m.bottom_radius = radius_bot
	m.height = height
	m.radial_segments = 12
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	return mi


static func build_explorer_rig() -> Node3D:
	var root := Node3D.new()
	root.name = "ExplorerRig"
	var cloak := get_solid_mat(Color(0.14, 0.28, 0.34), 0.15, 0.7)
	var armor := get_solid_mat(Color(0.24, 0.28, 0.35), 0.65, 0.35)
	var visor := get_solid_mat(Color(0.25, 0.92, 1.0), 0.2, 0.2, Color(0.2, 0.9, 1.0), 2.4)
	var scarf := get_solid_mat(Color(0.82, 0.42, 0.14), 0.1, 0.75)

	# Torso & backpack
	root.add_child(make_box(Vector3(0.55, 0.75, 0.38), armor, Vector3(0, 0.1, 0)))
	root.add_child(make_box(Vector3(0.32, 0.52, 0.24), cloak, Vector3(-0.26, 0.15, 0), Vector3(0, 0, 10)))
	# Cape tail
	var cape := make_box(Vector3(0.12, 0.75, 0.36), scarf, Vector3(-0.34, -0.15, 0), Vector3(0, 0, 18))
	cape.name = "Cape"
	root.add_child(cape)
	# Head + hood + glowing visor
	root.add_child(make_sphere(0.24, cloak, Vector3(0.02, 0.66, 0)))
	root.add_child(make_box(Vector3(0.26, 0.10, 0.28), visor, Vector3(0.14, 0.67, 0)))
	# Legs
	var leg_l := make_box(Vector3(0.20, 0.55, 0.20), armor, Vector3(-0.10, -0.52, 0.10))
	leg_l.name = "LegL"
	var leg_r := make_box(Vector3(0.20, 0.55, 0.20), armor, Vector3(0.10, -0.52, -0.10))
	leg_r.name = "LegR"
	root.add_child(leg_l)
	root.add_child(leg_r)
	# Energy blade arm
	var arm := make_box(Vector3(0.45, 0.16, 0.16), armor, Vector3(0.28, 0.18, 0.18))
	arm.name = "WeaponArm"
	var blade := make_box(Vector3(0.85, 0.08, 0.05), visor, Vector3(0.55, 0, 0))
	blade.name = "EnergyBlade"
	blade.visible = false
	arm.add_child(blade)
	root.add_child(arm)
	return root


static func build_trailbike_rig() -> Node3D:
	var root := Node3D.new()
	root.name = "TrailbikeRig"
	var body_mat := get_solid_mat(Color(0.86, 0.34, 0.12), 0.55, 0.32)
	var frame_mat := get_solid_mat(Color(0.16, 0.18, 0.22), 0.75, 0.35)
	var tire_mat := get_solid_mat(Color(0.08, 0.08, 0.10), 0.1, 0.9)
	var glow_mat := get_solid_mat(Color(0.3, 0.95, 1.0), 0.2, 0.2, Color(0.3, 0.95, 1.0), 2.8)

	# Chassis & canopy
	root.add_child(make_box(Vector3(1.85, 0.42, 0.56), body_mat, Vector3(0, -0.05, 0)))
	root.add_child(make_box(Vector3(0.95, 0.34, 0.48), frame_mat, Vector3(0.35, 0.22, 0), Vector3(0, 0, -18)))
	# Wheels
	root.add_child(make_cylinder(0.42, 0.42, 0.32, tire_mat, Vector3(-0.72, -0.42, 0), Vector3(90, 0, 0)))
	root.add_child(make_cylinder(0.42, 0.42, 0.32, tire_mat, Vector3(0.76, -0.42, 0), Vector3(90, 0, 0)))
	root.add_child(make_cylinder(0.20, 0.20, 0.35, glow_mat, Vector3(-0.72, -0.42, 0), Vector3(90, 0, 0)))
	root.add_child(make_cylinder(0.20, 0.20, 0.35, glow_mat, Vector3(0.76, -0.42, 0), Vector3(90, 0, 0)))
	# Headlight & rider silhouette
	root.add_child(make_box(Vector3(0.18, 0.16, 0.32), glow_mat, Vector3(0.96, 0.16, 0)))
	root.add_child(make_box(Vector3(0.42, 0.58, 0.34), frame_mat, Vector3(-0.12, 0.42, 0), Vector3(0, 0, -14)))
	root.add_child(make_sphere(0.20, body_mat, Vector3(0.02, 0.82, 0)))
	return root


static func build_submarine_rig() -> Node3D:
	var root := Node3D.new()
	root.name = "SubmarineRig"
	var hull_mat := get_solid_mat(Color(0.92, 0.68, 0.16), 0.55, 0.35)
	var trim_mat := get_solid_mat(Color(0.16, 0.22, 0.30), 0.7, 0.3)
	var glass_mat := get_solid_mat(Color(0.35, 0.92, 1.0), 0.2, 0.1, Color(0.25, 0.85, 1.0), 1.8)

	root.add_child(make_sphere(0.65, hull_mat, Vector3.ZERO, Vector3(1.85, 0.95, 0.95)))
	root.add_child(make_box(Vector3(0.55, 0.45, 0.42), trim_mat, Vector3(-0.1, 0.62, 0)))
	root.add_child(make_sphere(0.38, glass_mat, Vector3(0.88, 0.04, 0), Vector3(0.95, 0.85, 0.85)))
	# Propeller & fins
	var prop := make_box(Vector3(0.12, 0.78, 0.18), trim_mat, Vector3(-1.32, 0, 0))
	prop.name = "Propeller"
	root.add_child(prop)
	root.add_child(make_box(Vector3(0.45, 0.08, 0.95), trim_mat, Vector3(-0.65, -0.1, 0)))
	return root


static func build_aircraft_rig() -> Node3D:
	var root := Node3D.new()
	root.name = "AircraftRig"
	var body_mat := get_solid_mat(Color(0.84, 0.88, 0.95), 0.65, 0.25)
	var wing_mat := get_solid_mat(Color(0.18, 0.38, 0.72), 0.55, 0.3)
	var canopy_mat := get_solid_mat(Color(0.28, 0.92, 1.0), 0.2, 0.1, Color(0.2, 0.8, 1.0), 1.6)
	var engine_mat := get_solid_mat(Color(1.0, 0.55, 0.15), 0.1, 0.2, Color(1.0, 0.5, 0.1), 3.0)

	# Fuselage
	root.add_child(make_box(Vector3(2.2, 0.42, 0.52), body_mat, Vector3.ZERO))
	root.add_child(make_cylinder(0.05, 0.24, 0.7, body_mat, Vector3(1.38, -0.02, 0), Vector3(0, 0, -90)))
	# Cockpit
	root.add_child(make_sphere(0.30, canopy_mat, Vector3(0.45, 0.24, 0), Vector3(1.6, 0.65, 0.75)))
	# Swept wings & tail
	root.add_child(make_box(Vector3(0.85, 0.08, 2.3), wing_mat, Vector3(-0.15, 0.0, 0)))
	root.add_child(make_box(Vector3(0.45, 0.55, 0.10), wing_mat, Vector3(-0.92, 0.36, 0), Vector3(0, 0, 22)))
	# Thruster glow
	root.add_child(make_sphere(0.24, engine_mat, Vector3(-1.18, 0, 0), Vector3(1.2, 0.85, 0.85)))
	return root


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

