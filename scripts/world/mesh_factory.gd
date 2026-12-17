class_name MeshFactory
extends RefCounted
## Normal-mapped rim-lit PBR materials, painted 2.5D foliage/FX props, carved arches, and articulated sculpted characters/vehicles.

static var _materials: Dictionary = {}
static var _textures: Dictionary = {}
static var _shaders: Dictionary = {}


static func get_tex(tex_name: String) -> Texture2D:
	if _textures.has(tex_name):
		return _textures[tex_name]
	var path := "res://assets/textures/%s.png" % tex_name
	if ResourceLoader.exists(path):
		var t := load(path) as Texture2D
		_textures[tex_name] = t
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
		mat.normal_scale = 1.45
	mat.rim_enabled = true
	mat.rim = 0.35
	mat.rim_tint = 0.5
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


static func make_stone_arch(pos: Vector3, span: float, height: float, mat: Material) -> Node3D:
	var arch := Node3D.new()
	arch.position = pos
	var col_w := clampf(span * 0.18, 0.9, 1.8)
	arch.add_child(make_box(Vector3(col_w, height, 2.2), mat, Vector3(-span * 0.5, height * 0.5, 0)))
	arch.add_child(make_box(Vector3(col_w, height, 2.2), mat, Vector3(span * 0.5, height * 0.5, 0)))
	arch.add_child(make_box(Vector3(span + col_w * 1.4, col_w * 0.9, 2.4), mat, Vector3(0, height + col_w * 0.4, 0)))
	arch.add_child(make_box(Vector3(col_w * 1.35, col_w * 0.5, 2.45), mat, Vector3(-span * 0.5, height - 0.1, 0)))
	arch.add_child(make_box(Vector3(col_w * 1.35, col_w * 0.5, 2.45), mat, Vector3(span * 0.5, height - 0.1, 0)))
	return arch


static func build_explorer_rig() -> Node3D:
	## Sculpted, articulated humanoid explorer (hooded cloak, backpack + bedroll, flowing cape, armored boots, runic scimitar).
	var root := Node3D.new()
	root.name = "ExplorerRig"

	var cloak_mat := get_solid_mat(Color(0.16, 0.24, 0.22), 0.12, 0.72, Color.BLACK, 0.0, false, 0.55)
	var tunic_mat := get_solid_mat(Color(0.19, 0.22, 0.28), 0.42, 0.45, Color.BLACK, 0.0, false, 0.50)
	var leather_mat := get_solid_mat(Color(0.32, 0.20, 0.12), 0.15, 0.65)
	var gold_mat := get_solid_mat(Color(0.85, 0.65, 0.24), 0.78, 0.28)
	var scarf_mat := get_solid_mat(Color(0.78, 0.28, 0.14), 0.10, 0.75, Color.BLACK, 0.0, false, 0.60)
	var visor_mat := get_solid_mat(Color(0.28, 0.94, 1.0), 0.1, 0.15, Color(0.25, 0.94, 1.0), 3.2)
	var skin_mat := get_solid_mat(Color(0.12, 0.14, 0.18), 0.1, 0.8)

	var body := Node3D.new()
	body.name = "BodyPivot"
	root.add_child(body)

	# Sculpted torso, chest armor, belt, backpack & bedroll
	body.add_child(make_capsule(0.24, 0.72, tunic_mat, Vector3(0, 0.14, 0)))
	body.add_child(make_cylinder(0.27, 0.21, 0.46, cloak_mat, Vector3(0, 0.24, 0)))
	body.add_child(make_cylinder(0.23, 0.23, 0.10, leather_mat, Vector3(0, -0.14, 0)))
	body.add_child(make_sphere(0.08, visor_mat, Vector3(0.20, 0.24, 0), Vector3(0.5, 1.0, 1.0))) # Horizon chest core

	# Backpack + sleeping mat roll (like Image 1)
	body.add_child(make_box(Vector3(0.28, 0.46, 0.34), leather_mat, Vector3(-0.26, 0.22, 0), Vector3(0, 0, 8)))
	body.add_child(make_cylinder(0.10, 0.10, 0.40, cloak_mat, Vector3(-0.29, 0.48, 0), Vector3(90, 0, 0)))

	# Multi-segment articulated scarf/cape
	var cape_top := Node3D.new()
	cape_top.name = "CapeTop"
	cape_top.position = Vector3(-0.20, 0.46, 0)
	cape_top.add_child(make_box(Vector3(0.10, 0.48, 0.38), scarf_mat, Vector3(-0.12, -0.22, 0), Vector3(0, 0, 18)))
	var cape_tip := Node3D.new()
	cape_tip.name = "CapeTip"
	cape_tip.position = Vector3(-0.20, -0.42, 0)
	cape_tip.add_child(make_box(Vector3(0.07, 0.48, 0.32), scarf_mat, Vector3(-0.12, -0.22, 0), Vector3(0, 0, 26)))
	cape_top.add_child(cape_tip)
	body.add_child(cape_top)

	# Hooded Head with pointed cowl & glowing eyes
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.02, 0.66, 0)
	head.add_child(make_sphere(0.20, skin_mat))
	head.add_child(make_sphere(0.24, cloak_mat, Vector3(-0.04, 0.03, 0), Vector3(1.15, 1.12, 1.05)))
	head.add_child(make_cylinder(0.03, 0.18, 0.28, cloak_mat, Vector3(-0.20, 0.06, 0), Vector3(0, 0, 70)))
	head.add_child(make_box(Vector3(0.12, 0.05, 0.20), visor_mat, Vector3(0.16, 0.02, 0)))
	body.add_child(head)

	# Articulated Legs (Hip -> Thigh -> Shin -> Armored Boot)
	for side in ["L", "R"]:
		var z_off := 0.12 if side == "L" else -0.12
		var hip := Node3D.new()
		hip.name = "Hip" + side
		hip.position = Vector3(0, -0.22, z_off)
		hip.add_child(make_capsule(0.10, 0.36, tunic_mat, Vector3(0, -0.18, 0)))
		var knee := Node3D.new()
		knee.name = "Knee" + side
		knee.position = Vector3(0, -0.36, 0)
		knee.add_child(make_capsule(0.085, 0.34, leather_mat, Vector3(0, -0.16, 0)))
		knee.add_child(make_box(Vector3(0.22, 0.12, 0.14), gold_mat, Vector3(0.05, -0.34, 0)))
		hip.add_child(knee)
		body.add_child(hip)

	# Left Arm (off-hand / balance)
	var arm_l := Node3D.new()
	arm_l.name = "ArmL"
	arm_l.position = Vector3(0.0, 0.42, 0.28)
	arm_l.add_child(make_capsule(0.075, 0.34, cloak_mat, Vector3(0, -0.16, 0)))
	arm_l.add_child(make_capsule(0.070, 0.28, leather_mat, Vector3(0.06, -0.36, 0), Vector3(0, 0, 20)))
	body.add_child(arm_l)

	# Right Weapon Arm + Runic Scimitar / Horizon Blade
	var arm_r := Node3D.new()
	arm_r.name = "WeaponArm"
	arm_r.position = Vector3(0.05, 0.42, -0.28)
	arm_r.add_child(make_capsule(0.08, 0.34, cloak_mat, Vector3(0, -0.16, 0)))
	arm_r.add_child(make_capsule(0.075, 0.30, gold_mat, Vector3(0.12, -0.32, 0), Vector3(0, 0, 55)))

	# Sculpted Scimitar held in hand (always visible, lights up on swing!)
	var hilt := make_box(Vector3(0.18, 0.22, 0.06), gold_mat, Vector3(0.28, -0.34, 0))
	var steel_blade := make_box(Vector3(0.76, 0.09, 0.03), get_solid_mat(Color(0.82, 0.90, 0.96), 0.9, 0.18), Vector3(0.68, -0.32, 0), Vector3(0, 0, 6))
	var glow_edge := make_box(Vector3(0.88, 0.11, 0.045), visor_mat, Vector3(0.72, -0.32, 0), Vector3(0, 0, 6))
	glow_edge.name = "EnergyBlade"
	glow_edge.visible = false
	arm_r.add_child(hilt)
	arm_r.add_child(steel_blade)
	arm_r.add_child(glow_edge)
	body.add_child(arm_r)

	return root


static func build_trailbike_rig() -> Node3D:
	var root := Node3D.new()
	root.name = "TrailbikeRig"
	var fairing := get_solid_mat(Color(0.86, 0.28, 0.10), 0.62, 0.28)
	var frame := get_solid_mat(Color(0.14, 0.17, 0.22), 0.78, 0.32)
	var tire := get_solid_mat(Color(0.06, 0.06, 0.08), 0.1, 0.9)
	var glow := get_solid_mat(Color(0.28, 0.95, 1.0), 0.2, 0.15, Color(0.25, 0.95, 1.0), 3.0)

	root.add_child(make_capsule(0.26, 1.55, fairing, Vector3(0.05, 0.02, 0), Vector3(0, 0, 82)))
	root.add_child(make_box(Vector3(0.95, 0.32, 0.44), frame, Vector3(0.32, 0.24, 0), Vector3(0, 0, -22)))
	root.add_child(make_cylinder(0.08, 0.06, 0.95, frame, Vector3(0.60, 0.05, 0), Vector3(0, 0, -28))) # Front fork
	root.add_child(make_cylinder(0.44, 0.44, 0.34, tire, Vector3(-0.74, -0.42, 0), Vector3(90, 0, 0)))
	root.add_child(make_cylinder(0.44, 0.44, 0.34, tire, Vector3(0.78, -0.42, 0), Vector3(90, 0, 0)))
	root.add_child(make_cylinder(0.20, 0.20, 0.37, glow, Vector3(-0.74, -0.42, 0), Vector3(90, 0, 0)))
	root.add_child(make_cylinder(0.20, 0.20, 0.37, glow, Vector3(0.78, -0.42, 0), Vector3(90, 0, 0)))
	root.add_child(make_sphere(0.16, glow, Vector3(0.98, 0.20, 0)))
	# Leaning hooded rider
	var rider := build_explorer_rig()
	rider.position = Vector3(-0.18, 0.48, 0)
	rider.rotation_degrees = Vector3(0, 0, -24)
	rider.scale = Vector3(0.78, 0.78, 0.78)
	root.add_child(rider)
	return root


static func build_submarine_rig() -> Node3D:
	## Detailed Nautilus-IV deep-sea explorer matching Image 2 & 4 (brass ribs, glass dome, cockpit pilot, searchlight, propeller).
	var root := Node3D.new()
	root.name = "SubmarineRig"
	var hull := get_solid_mat(Color(0.84, 0.58, 0.14), 0.65, 0.32)
	var bronze := get_solid_mat(Color(0.42, 0.28, 0.12), 0.78, 0.35)
	var dark := get_solid_mat(Color(0.14, 0.18, 0.24), 0.7, 0.35)
	var glass := get_solid_mat(Color(0.35, 0.92, 1.0, 0.58), 0.2, 0.08, Color(0.25, 0.85, 1.0), 1.4, true)
	var amber := get_solid_mat(Color(1.0, 0.72, 0.22), 0.1, 0.2, Color(1.0, 0.68, 0.18), 3.2)

	root.add_child(make_sphere(0.68, hull, Vector3(-0.08, 0, 0), Vector3(1.85, 0.95, 0.95)))
	root.add_child(make_cylinder(0.64, 0.64, 0.16, bronze, Vector3(0.32, 0, 0), Vector3(0, 0, 90)))
	root.add_child(make_cylinder(0.62, 0.62, 0.16, bronze, Vector3(-0.52, 0, 0), Vector3(0, 0, 90)))
	# Conning tower & periscope
	root.add_child(make_cylinder(0.26, 0.34, 0.52, bronze, Vector3(-0.12, 0.68, 0)))
	root.add_child(make_cylinder(0.04, 0.04, 0.45, dark, Vector3(-0.06, 1.02, 0)))
	# Glass cockpit bubble + glowing warm pilot interior
	root.add_child(make_sphere(0.22, amber, Vector3(0.75, 0.02, 0)))
	root.add_child(make_sphere(0.42, glass, Vector3(0.92, 0.04, 0), Vector3(0.95, 0.88, 0.88)))
	# Side thrusters & propeller
	root.add_child(make_cylinder(0.14, 0.18, 0.65, dark, Vector3(-0.35, -0.35, 0.62), Vector3(0, 0, 90)))
	root.add_child(make_cylinder(0.14, 0.18, 0.65, dark, Vector3(-0.35, -0.35, -0.62), Vector3(0, 0, 90)))
	var prop := Node3D.new()
	prop.name = "Propeller"
	prop.position = Vector3(-1.38, 0, 0)
	prop.add_child(make_box(Vector3(0.08, 0.82, 0.16), bronze))
	prop.add_child(make_box(Vector3(0.08, 0.16, 0.82), bronze))
	root.add_child(prop)
	return root


static func build_aircraft_rig() -> Node3D:
	## Sleek red-and-silver twin-pod Horizon Striker starfighter matching Image 3.
	var root := Node3D.new()
	root.name = "AircraftRig"
	var red_hull := get_solid_mat(Color(0.86, 0.14, 0.14), 0.68, 0.22)
	var silver := get_solid_mat(Color(0.82, 0.86, 0.92), 0.82, 0.20)
	var canopy := get_solid_mat(Color(0.25, 0.90, 1.0, 0.82), 0.3, 0.08, Color(0.2, 0.8, 1.0), 1.4, true)
	var engine := get_solid_mat(Color(1.0, 0.58, 0.15), 0.1, 0.15, Color(1.0, 0.52, 0.1), 3.6)

	root.add_child(make_capsule(0.26, 2.0, red_hull, Vector3.ZERO, Vector3(0, 0, 90)))
	root.add_child(make_cylinder(0.04, 0.24, 0.85, silver, Vector3(1.38, -0.02, 0), Vector3(0, 0, -90)))
	root.add_child(make_sphere(0.32, canopy, Vector3(0.45, 0.24, 0), Vector3(1.65, 0.65, 0.72)))
	# Swept wings + twin engine pods
	root.add_child(make_box(Vector3(0.75, 0.07, 2.6), red_hull, Vector3(-0.20, 0.0, 0)))
	root.add_child(make_cylinder(0.18, 0.22, 1.25, red_hull, Vector3(-0.15, -0.05, 1.15), Vector3(0, 0, 90)))
	root.add_child(make_cylinder(0.18, 0.22, 1.25, red_hull, Vector3(-0.15, -0.05, -1.15), Vector3(0, 0, 90)))
	root.add_child(make_box(Vector3(0.50, 0.65, 0.09), silver, Vector3(-0.96, 0.38, 0), Vector3(0, 0, 24)))
	root.add_child(make_sphere(0.22, engine, Vector3(-1.22, 0, 0), Vector3(1.4, 0.85, 0.85)))
	root.add_child(make_sphere(0.15, engine, Vector3(-0.82, -0.05, 1.15), Vector3(1.3, 0.85, 0.85)))
	root.add_child(make_sphere(0.15, engine, Vector3(-0.82, -0.05, -1.15), Vector3(1.3, 0.85, 0.85)))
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
