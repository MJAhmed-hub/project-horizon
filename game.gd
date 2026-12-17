extends Node3D
## Project Horizon's complete asset-free playable campaign slice.

const CHAPTERS := [
	{"name":"THE GREEN FRONTIER", "subtitle":"Chapter 1 · The Signal in the Canopy", "sky":Color("#173d52"), "ground":Color("#426849"), "accent":Color("#f4c96b"), "mode":"explore"},
	{"name":"DUST RUNNER", "subtitle":"Chapter 2 · Across the Salt Flats", "sky":Color("#754c43"), "ground":Color("#b47b50"), "accent":Color("#f9d68b"), "mode":"vehicle"},
	{"name":"THE SUNKEN CITY", "subtitle":"Chapter 3 · Below the Blue", "sky":Color("#0b5269"), "ground":Color("#176c75"), "accent":Color("#69f0df"), "mode":"underwater"},
	{"name":"SKYFIRE", "subtitle":"Chapter 4 · The Last Flight", "sky":Color("#3d315e"), "ground":Color("#4e5478"), "accent":Color("#ffb35c"), "mode":"aircraft"},
]
const CHAPTER_GOALS := [3, 5, 6, 7]
const PLAYER_SPEED := 7.2

var chapter := 0
var progress := 0
var health := 5
var enemy_total := 0
var player: CharacterBody3D
var player_mesh: Node3D
var vehicle_mesh: Node3D
var camera: Camera3D
var world_root: Node3D
var enemies: Array[Node3D] = []
var pickups: Array[Node3D] = []
var gates: Array[Node3D] = []
var hud: CanvasLayer
var objective_label: Label
var status_label: Label
var health_label: Label
var chapter_label: Label
var toast_label: Label
var attack_button: Button
var jump_button: Button
var use_button: Button
var touch_left := false
var touch_right := false
var touch_up := false
var touch_down := false
var swing_timer := 0.0
var invulnerable := 0.0
var toast_timer := 0.0
var complete := false
var started := false
var gate_cooldown := 0.0
var hit_flash := 0.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	_build_hud()
	_build_world()
	_show_intro()

func _process(delta: float) -> void:
	if toast_timer > 0.0:
		toast_timer -= delta
		if toast_timer <= 0.0:
			toast_label.visible = false
	if gate_cooldown > 0.0:
		gate_cooldown -= delta
	if swing_timer > 0.0:
		swing_timer -= delta
		if swing_timer <= 0.0:
			attack_button.button_pressed = false
			if is_instance_valid(player) and player.has_meta("blade"):
				(player.get_meta("blade") as Node3D).visible = false
	_update_hud()
	_update_camera(delta)

func _physics_process(delta: float) -> void:
	if not started or complete or not is_instance_valid(player):
		return
	invulnerable = maxf(0.0, invulnerable - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	var horizontal := Input.get_axis("move_left", "move_right")
	var vertical := Input.get_axis("move_forward", "move_back")
	if touch_left: horizontal -= 1.0
	if touch_right: horizontal += 1.0
	if touch_up: vertical -= 1.0
	if touch_down: vertical += 1.0
	var move_dir := Vector3(horizontal, 0.0, vertical).normalized()
	var mode: String = CHAPTERS[chapter].mode
	var speed := PLAYER_SPEED
	if mode == "vehicle": speed = 11.5
	if mode == "underwater": speed = 5.2
	if mode == "aircraft": speed = 10.0
	player.velocity.x = move_dir.x * speed
	player.velocity.z = move_dir.z * speed
	if mode == "underwater":
		player.velocity.y = (float(jump_button.button_pressed or touch_up or Input.is_action_pressed("jump")) - float(touch_down or Input.is_key_pressed(KEY_SHIFT))) * speed * 0.8
	elif mode == "aircraft":
		player.velocity.y = (float(jump_button.button_pressed or Input.is_action_pressed("jump")) - float(touch_down or Input.is_key_pressed(KEY_SHIFT))) * speed * 0.8
	else:
		player.velocity.y -= 22.0 * delta
		if (Input.is_action_just_pressed("jump") or jump_button.button_pressed) and player.is_on_floor():
			player.velocity.y = 8.6
	player.move_and_slide()
	if move_dir.x > 0.1: player_mesh.rotation.y = PI / 2.0
	elif move_dir.x < -0.1: player_mesh.rotation.y = -PI / 2.0
	if Input.is_action_just_pressed("attack") or (attack_button.button_pressed and swing_timer <= 0.0):
		_attack()
	if Input.is_action_just_pressed("interact") or use_button.button_pressed:
		_interact()
		use_button.button_pressed = false
	_update_enemies(delta)
	_collect_nearby()
	_check_gates()

func _build_world() -> void:
	world_root = Node3D.new()
	world_root.name = "GeneratedWorld"
	add_child(world_root)
	_build_player()
	_build_camera()
	_build_stage()

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Explorer"
	player.position = Vector3(-13.0, 1.1, 0.0)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 1.8
	collision.shape = capsule
	player.add_child(collision)
	player_mesh = Node3D.new()
	player_mesh.name = "Hero"
	player.add_child(player_mesh)
	var body := _mesh("CapsuleMesh", Vector3(0.62, 1.1, 0.48), Color("#e3aa74"), Vector3(0, 0.82, 0))
	player_mesh.add_child(body)
	var coat := _mesh("BoxMesh", Vector3(0.78, 0.52, 0.56), Color("#244f72"), Vector3(0, 0.30, 0))
	player_mesh.add_child(coat)
	var scarf := _mesh("BoxMesh", Vector3(0.82, 0.12, 0.60), Color("#e7784f"), Vector3(0, 0.56, 0))
	player_mesh.add_child(scarf)
	var blade := _mesh("BoxMesh", Vector3(0.12, 0.8, 0.12), Color("#d8eff2"), Vector3(0.54, 0.0, 0))
	blade.name = "Sunblade"
	blade.visible = false
	player_mesh.add_child(blade)
	player.set_meta("blade", blade)
	vehicle_mesh = Node3D.new()
	vehicle_mesh.name = "ChapterVehicle"
	player.add_child(vehicle_mesh)
	world_root.add_child(player)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "AdventureCamera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 20.0
	camera.position = Vector3(-9.0, 11.0, 24.0)
	camera.rotation_degrees = Vector3(-19.0, 0.0, 0.0)
	add_child(camera)
	camera.current = true

func _update_camera(delta: float) -> void:
	if not is_instance_valid(player): return
	var desired := player.global_position + Vector3(0.0, 9.5, 24.0)
	camera.global_position = camera.global_position.lerp(desired, 1.0 - exp(-3.5 * delta))
	camera.look_at(player.global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)

func _build_stage() -> void:
	for child in world_root.get_children():
		if child != player: child.queue_free()
	enemies.clear(); pickups.clear(); gates.clear()
	var data: Dictionary = CHAPTERS[chapter]
	var env := WorldEnvironment.new()
	env.name = "StageEnvironment"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = data.sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#d9e6e8")
	environment.ambient_light_energy = 0.72
	env.environment = environment
	world_root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_color = data.accent
	sun.light_energy = 1.15
	world_root.add_child(sun)
	var floor_size := Vector3(42.0, 1.0, 18.0)
	if data.mode == "underwater": floor_size = Vector3(42, 1, 26)
	var floor := _mesh("BoxMesh", floor_size, data.ground, Vector3(0, -0.7, 0))
	floor.name = "Ground"
	world_root.add_child(floor)
	var floor_body := StaticBody3D.new()
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = floor_size
	floor_collision.shape = floor_shape
	floor_collision.position = Vector3(0, -0.7, 0)
	floor_body.add_child(floor_collision)
	world_root.add_child(floor_body)
	# Set dressing keeps the lane readable while giving each chapter its own silhouette.
	for i in range(15):
		var x := -18.0 + float(i) * 2.7
		var z := -7.0 if i % 2 == 0 else 7.0
		var h := rng.randf_range(2.2, 5.5)
		var trunk_color: Color = Color("#554638") if chapter == 0 else data.accent.darkened(0.52)
		var trunk := _mesh("CylinderMesh", Vector3(0.5, h, 0.5), trunk_color, Vector3(x, h / 2.0 - 0.4, z))
		world_root.add_child(trunk)
		var crown := _mesh("SphereMesh", Vector3(2.5, 2.5, 2.5), data.accent.darkened(0.25), Vector3(x, h + 0.1, z))
		if chapter == 1: crown.scale = Vector3(0.7, 0.55, 0.7)
		world_root.add_child(crown)
	if chapter == 0:
		_add_landmark(Vector3(12, 2.5, -1), Color("#dfb65d"), "Ancient Beacon")
	elif chapter == 1:
		_add_landmark(Vector3(13, 0.3, 0), Color("#e5aa60"), "Sand Skiff")
	elif chapter == 2:
		_add_landmark(Vector3(13, 2.4, -1), Color("#4ee3d2"), "Sunken Spire")
	else:
		_add_landmark(Vector3(13, 2.0, 0), Color("#ff975d"), "Storm Engine")
	_spawn_pickups(3)
	if data.mode == "explore": _spawn_enemies(3)
	elif data.mode == "vehicle": _spawn_enemies(2)
	elif data.mode == "underwater": _spawn_enemies(3)
	else: _spawn_gates(7)
	player.position = Vector3(-15, 1.1 if data.mode != "aircraft" else 4, 0)
	if data.mode == "underwater": player.position.y = 3.0
	if data.mode == "aircraft": player.position.y = 4.0
	enemy_total = enemies.size()
	_set_player_form(data.mode)

func _set_player_form(mode: String) -> void:
	player_mesh.visible = mode == "explore"
	for child in vehicle_mesh.get_children():
		child.queue_free()
	vehicle_mesh.visible = mode != "explore"
	match mode:
		"vehicle":
			vehicle_mesh.add_child(_mesh("BoxMesh", Vector3(2.2, 0.65, 1.25), Color("#da7e47"), Vector3.ZERO))
			vehicle_mesh.add_child(_mesh("BoxMesh", Vector3(1.2, 0.7, 1.0), Color("#eebd72"), Vector3(0.15, 0.55, 0)))
			vehicle_mesh.add_child(_mesh("CylinderMesh", Vector3(0.26, 1.35, 0.26), Color("#384b53"), Vector3(-0.4, -0.48, -0.62)))
			vehicle_mesh.add_child(_mesh("CylinderMesh", Vector3(0.26, 1.35, 0.26), Color("#384b53"), Vector3(-0.4, -0.48, 0.62)))
		"underwater":
			var hull := _mesh("CapsuleMesh", Vector3(1.15, 2.5, 0.9), Color("#e2aa55"), Vector3.ZERO)
			hull.rotation.z = PI / 2.0
			vehicle_mesh.add_child(hull)
			vehicle_mesh.add_child(_mesh("SphereMesh", Vector3(0.52, 0.52, 0.52), Color("#62e8ee"), Vector3(0.0, 0.0, -0.48)))
			vehicle_mesh.add_child(_mesh("BoxMesh", Vector3(0.9, 0.14, 0.18), Color("#dcebed"), Vector3(-0.5, 0, 0)))
		"aircraft":
			var fuselage := _mesh("CapsuleMesh", Vector3(0.8, 2.8, 0.8), Color("#f1b45a"), Vector3.ZERO)
			fuselage.rotation.z = PI / 2.0
			vehicle_mesh.add_child(fuselage)
			vehicle_mesh.add_child(_mesh("BoxMesh", Vector3(0.45, 0.18, 3.0), Color("#e27356"), Vector3(-0.15, 0.05, 0)))
			vehicle_mesh.add_child(_mesh("BoxMesh", Vector3(0.8, 0.14, 1.35), Color("#f2cf8b"), Vector3(-1.0, 0.08, 0)))

func _mesh(mesh_type: String, dimensions: Vector3, color: Color, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh: PrimitiveMesh
	match mesh_type:
		"BoxMesh":
			var box := BoxMesh.new()
			box.size = dimensions
			mesh = box
		"CylinderMesh":
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = dimensions.x * 0.5
			cylinder.bottom_radius = dimensions.x * 0.5
			cylinder.height = dimensions.y
			mesh = cylinder
		"SphereMesh":
			var sphere := SphereMesh.new()
			sphere.radius = dimensions.x * 0.5
			sphere.height = dimensions.y
			mesh = sphere
		_:
			var capsule_mesh := CapsuleMesh.new()
			capsule_mesh.radius = dimensions.x * 0.5
			capsule_mesh.height = dimensions.y
			mesh = capsule_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	if color.a < 1.0: material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	node.mesh = mesh
	node.material_override = material
	node.position = at
	return node

func _add_landmark(at: Vector3, color: Color, label: String) -> void:
	var base := _mesh("CylinderMesh", Vector3(3.5, 1.0, 3.5), color.darkened(0.45), at + Vector3(0, -0.25, 0))
	world_root.add_child(base)
	var pillar := _mesh("BoxMesh", Vector3(1.4, 4.2, 1.4), color, at + Vector3(0, 2.1, 0))
	world_root.add_child(pillar)
	var beacon := _mesh("SphereMesh", Vector3(1.4, 1.4, 1.4), Color.WHITE, at + Vector3(0, 4.7, 0))
	beacon.name = label
	world_root.add_child(beacon)

func _spawn_pickups(count: int) -> void:
	for i in count:
		var x := -7.0 + float(i) * (18.0 / maxf(1, count - 1))
		var pickup_y := 3.0 if chapter == 2 else 1.0
		var pickup := _mesh("SphereMesh", Vector3(0.7, 0.7, 0.7), CHAPTERS[chapter].accent, Vector3(x, pickup_y, rng.randf_range(-2.5, 2.5)))
		pickup.name = "Echo Shard"
		pickups.append(pickup)
		world_root.add_child(pickup)

func _spawn_enemies(count: int) -> void:
	for i in count:
		var foe := CharacterBody3D.new()
		foe.name = "Shade"
		foe.position = Vector3(0.0 + i * 7.0, 1.0, rng.randf_range(-2.5, 2.5))
		var shape := CollisionShape3D.new(); var capsule := CapsuleShape3D.new(); capsule.radius = 0.52; capsule.height = 1.7; shape.shape = capsule; foe.add_child(shape)
		var body := _mesh("CapsuleMesh", Vector3(0.85, 1.7, 0.85), Color("#b94756"), Vector3(0, 0.8, 0)); foe.add_child(body)
		var eye := _mesh("SphereMesh", Vector3(0.28, 0.28, 0.28), Color("#ffd36a"), Vector3(0.25, 1.05, -0.4)); foe.add_child(eye)
		foe.set_meta("hp", 2)
		foe.set_meta("phase", rng.randf_range(0.0, 5.0))
		enemies.append(foe); world_root.add_child(foe)

func _spawn_gates(count: int) -> void:
	for i in count:
		var gate := Node3D.new()
		gate.name = "Flight Gate"
		gate.position = Vector3(-9.0 + i * 3.5, 4.0 + sin(i * 1.4) * 1.0, rng.randf_range(-3.0, 3.0))
		var ring := _mesh("CylinderMesh", Vector3(2.1, 0.22, 2.1), Color("#ffb35c"), Vector3.ZERO)
		ring.rotation.x = PI / 2.0
		gate.add_child(ring)
		var center := _mesh("SphereMesh", Vector3(0.4, 0.4, 0.4), Color.WHITE, Vector3.ZERO)
		gate.add_child(center)
		gates.append(gate); world_root.add_child(gate)

func _update_enemies(delta: float) -> void:
	for foe in enemies.duplicate():
		if not is_instance_valid(foe): enemies.erase(foe); continue
		var phase: float = foe.get_meta("phase")
		var target := player.position
		var drift := Vector3(signf(target.x - foe.position.x), 0, signf(target.z - foe.position.z))
		foe.position.x += drift.x * delta * 1.15
		foe.position.z += drift.z * delta * 1.15
		foe.position.z += sin(Time.get_ticks_msec() / 420.0 + phase) * delta * 0.3
		if foe.position.distance_to(player.position) < 1.35 and invulnerable <= 0.0:
			health -= 1; invulnerable = 1.0; _show_toast("A Shade struck you")
			if health <= 0: _show_toast("Winded! Recover at the beacon"); health = 5; player.position = Vector3(-15, 1.1, 0)

func _attack() -> void:
	if swing_timer > 0.0: return
	swing_timer = 0.48
	var blade: Node3D = player.get_meta("blade")
	blade.visible = true
	for foe in enemies.duplicate():
		if is_instance_valid(foe) and foe.position.distance_to(player.position) < 3.2:
			var hp: int = int(foe.get_meta("hp")) - 1
			foe.set_meta("hp", hp)
			foe.position.x += signf(foe.position.x - player.position.x) * 1.1
			if hp <= 0:
				foe.queue_free(); enemies.erase(foe); progress += 1
				_show_toast("Shade dispersed · signal strengthened")
			else:
				_show_toast("Sunblade hit")

func _collect_nearby() -> void:
	for item in pickups.duplicate():
		if is_instance_valid(item) and player.position.distance_to(item.position) < 1.45:
			item.queue_free(); pickups.erase(item); progress += 1
			_show_toast("Echo shard recovered")
	if enemies.is_empty() and (chapter == 0 or chapter == 1 or chapter == 2) and progress >= CHAPTER_GOALS[chapter]:
		_show_toast("Signal restored — reach the beacon and press E")

func _check_gates() -> void:
	if chapter != 3 or gate_cooldown > 0.0: return
	for gate in gates.duplicate():
		if is_instance_valid(gate) and player.position.distance_to(gate.position) < 1.7:
			gate.queue_free(); gates.erase(gate); progress += 1; gate_cooldown = 0.25
			_show_toast("Flight ring cleared · %d remaining" % gates.size())
			return

func _interact() -> void:
	if not started:
		started = true; _show_toast("Move with WASD · J to strike · E to interact")
		return
	if progress >= CHAPTER_GOALS[chapter] and enemies.is_empty() and gates.is_empty() and player.position.distance_to(_beacon_position()) < 5.0:
		if chapter < CHAPTERS.size() - 1:
			chapter += 1; progress = 0; health = 5; _build_stage()
			_show_toast(CHAPTERS[chapter].subtitle)
		else:
			complete = true; _show_credits()
	elif progress >= CHAPTER_GOALS[chapter] and enemies.is_empty() and gates.is_empty():
		_show_toast("Signal restored — reach the beacon and press E")
	else:
		_show_toast("Explore the lane, gather Echo shards, and clear the Shades")

func _beacon_position() -> Vector3:
	match chapter:
		1: return Vector3(13, 0.3, 0)
		2: return Vector3(13, 2.4, -1)
		3: return Vector3(13, 2.0, 0)
		_: return Vector3(12, 2.5, -1)

func _build_hud() -> void:
	hud = CanvasLayer.new(); hud.name = "AdventureHUD"; add_child(hud)
	var panel := PanelContainer.new(); panel.position = Vector2(24, 20); panel.size = Vector2(370, 126); panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.07, 0.1, 0.78))); hud.add_child(panel)
	var stack := VBoxContainer.new(); stack.add_theme_constant_override("separation", 5); panel.add_child(stack)
	chapter_label = _label("THE GREEN FRONTIER", 18, Color("#f4c96b")); stack.add_child(chapter_label)
	objective_label = _label("Find the source of the signal", 16, Color.WHITE); stack.add_child(objective_label)
	health_label = _label("HEARTS  ♥ ♥ ♥ ♥ ♥", 14, Color("#ffb5a8")); stack.add_child(health_label)
	status_label = _label("WASD move   ·   J strike   ·   E interact", 13, Color("#c5d7dc")); stack.add_child(status_label)
	toast_label = _label("", 19, Color.WHITE); toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; toast_label.position = Vector2(280, 35); toast_label.size = Vector2(720, 50); toast_label.visible = false; hud.add_child(toast_label)
	var move_hint := _label("◀        ▲\nMove       Jump", 16, Color("#d5e8ef")); move_hint.position = Vector2(26, 555); move_hint.size = Vector2(165, 105); hud.add_child(move_hint)
	var left := _touch_button("◀", Vector2(15, 615), Vector2(64, 58)); hud.add_child(left); left.button_down.connect(func(): touch_left = true); left.button_up.connect(func(): touch_left = false)
	var right := _touch_button("▶", Vector2(151, 615), Vector2(64, 58)); hud.add_child(right); right.button_down.connect(func(): touch_right = true); right.button_up.connect(func(): touch_right = false)
	var up := _touch_button("▲", Vector2(83, 550), Vector2(64, 58)); hud.add_child(up); up.button_down.connect(func(): touch_up = true); up.button_up.connect(func(): touch_up = false)
	var down := _touch_button("▼", Vector2(83, 680), Vector2(64, 40)); hud.add_child(down); down.button_down.connect(func(): touch_down = true); down.button_up.connect(func(): touch_down = false)
	jump_button = _touch_button("JUMP", Vector2(1120, 650), Vector2(90, 58)); hud.add_child(jump_button)
	attack_button = _touch_button("STRIKE", Vector2(1015, 650), Vector2(96, 58)); hud.add_child(attack_button)
	use_button = _touch_button("USE", Vector2(1120, 580), Vector2(90, 54)); hud.add_child(use_button)
	var brand := _label("PROJECT  HORIZON", 12, Color(1, 1, 1, 0.45)); brand.position = Vector2(1050, 17); brand.size = Vector2(190, 25); brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; hud.add_child(brand)

func _touch_button(text_value: String, at: Vector2, extent: Vector2) -> Button:
	var button := Button.new(); button.text = text_value; button.position = at; button.size = extent; button.add_theme_font_size_override("font_size", 16); button.add_theme_color_override("font_color", Color.WHITE); button.add_theme_stylebox_override("normal", _panel_style(Color(0.06, 0.17, 0.23, 0.76))); button.add_theme_stylebox_override("pressed", _panel_style(Color(0.7, 0.42, 0.2, 0.9))); return button

func _panel_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new(); style.bg_color = color; style.corner_radius_top_left = 15; style.corner_radius_top_right = 15; style.corner_radius_bottom_left = 15; style.corner_radius_bottom_right = 15; style.content_margin_left = 14; style.content_margin_right = 14; style.content_margin_top = 8; style.content_margin_bottom = 8; return style

func _label(value: String, size: int, color: Color) -> Label:
	var label := Label.new(); label.text = value; label.add_theme_font_size_override("font_size", size); label.add_theme_color_override("font_color", color); return label

func _show_intro() -> void:
	_show_toast("A signal is calling from beyond the canopy")

func _show_toast(message: String) -> void:
	toast_label.text = message; toast_label.visible = true; toast_timer = 2.8

func _update_hud() -> void:
	if not is_instance_valid(chapter_label): return
	var data: Dictionary = CHAPTERS[chapter]
	chapter_label.text = data.name + "   ·   CHAPTER %d/4" % (chapter + 1)
	health_label.text = "HEARTS  " + "♥ ".repeat(health).strip_edges()
	match data.mode:
		"explore": objective_label.text = "Clear Shades  %d/%d  ·  Echo shards %d" % [enemy_total - enemies.size(), enemy_total, 3 - pickups.size()]
		"vehicle": objective_label.text = "Skiff run  ·  Clear the raiders  %d/%d" % [enemy_total - enemies.size(), enemy_total]
		"underwater": objective_label.text = "Salvage the sunken city  ·  Echoes %d/6" % progress
		"aircraft": objective_label.text = "Fly through the storm rings  ·  %d/7" % progress
	status_label.text = "WASD move   ·   J strike   ·   E interact"

func _show_credits() -> void:
	chapter_label.text = "THE HORIZON IS YOURS"
	objective_label.text = "Campaign prototype complete — thank you for playing."
	status_label.text = "Project Horizon  ·  Four chapter adventure slice"
	_show_toast("THE SIGNAL LIVES ON")
