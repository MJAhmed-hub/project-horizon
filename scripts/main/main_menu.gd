extends Node3D
## Cinematic 2.5D Main Menu with live 3D Horizon Core backdrop, Chapter Select, Upgrades, and Settings.

var _showcase: Node3D
var _core_orb: MeshInstance3D
var _keyart_rect: TextureRect
var _main_panel: VBoxContainer
var _chapters_panel: VBoxContainer
var _amulets_panel: VBoxContainer
var _upgrades_panel: VBoxContainer
var _settings_panel: VBoxContainer
var _t: float = 0.0


func _ready() -> void:
	GameState.is_gameplay_active = false
	AudioManager.play_music("theme_menu")
	_build_menu_ui()


func _process(delta: float) -> void:
	_t += delta
	if _keyart_rect:
		var s := 1.03 + sin(_t * 0.25) * 0.025
		_keyart_rect.scale = Vector2(s, s)


func _build_3d_backdrop() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.03, 0.05, 0.10)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.25, 0.45, 0.65)
	env.ambient_light_energy = 0.8
	env.fog_enabled = true
	env.fog_light_color = Color(0.05, 0.12, 0.22)
	env.fog_density = 0.018
	env.glow_enabled = bool(GameState.settings.get("glow_enabled", true))
	env.glow_intensity = 0.7
	world_env.environment = env
	add_child(world_env)

	var cam := Camera3D.new()
	cam.position = Vector3(-1.8, 2.2, 11.5)
	cam.fov = 48.0
	cam.current = true
	add_child(cam)

	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.85, 0.65)
	sun.light_energy = 1.4
	sun.rotation_degrees = Vector3(-30, -35, 0)
	add_child(sun)

	_showcase = Node3D.new()
	_showcase.position = Vector3(3.2, 0.0, 0.0)
	add_child(_showcase)

	var stone := MeshFactory.get_textured_mat("jungle_stone")
	var moss := MeshFactory.get_textured_mat("moss_ground")
	var tech := MeshFactory.get_textured_mat("obsidian_tech")
	var glow := MeshFactory.get_solid_mat(Color(0.25, 0.92, 1.0), 0.2, 0.15, Color(0.25, 0.92, 1.0), 3.0)
	var gold := MeshFactory.get_solid_mat(Color(1.0, 0.78, 0.25), 0.4, 0.2, Color(1.0, 0.72, 0.2), 2.4)

	# Carved mossy ruin pedestal + stone arch + Explorer hero silhouette
	_showcase.add_child(MeshFactory.make_cylinder(2.6, 3.2, 1.2, moss, Vector3(0, -0.8, 0)))
	_showcase.add_child(MeshFactory.make_stone_arch(Vector3(0, -0.2, -1.8), 4.2, 4.6, stone))
	_showcase.add_child(MeshFactory.make_cylinder(1.3, 1.6, 0.55, tech, Vector3(0, 0.15, 0)))
	_core_orb = MeshFactory.make_sphere(0.76, glow, Vector3(0, 1.8, 0))
	_showcase.add_child(_core_orb)
	_showcase.add_child(MeshFactory.make_box(Vector3(2.8, 0.14, 2.8), gold, Vector3(0, 1.8, 0), Vector3(28, 0, 28)))

	var hero := MeshFactory.build_explorer_rig()
	hero.position = Vector3(-0.2, 5.4, -1.6)
	hero.scale = Vector3(1.15, 1.15, 1.15)
	_showcase.add_child(hero)

	# Volumetric god-rays & monstera leaves framing the diorama (Image 1)
	add_child(MeshFactory.make_godray_quad(Vector2(6.5, 16.0), Vector3(2.6, 4.2, -1.5), -24.0, Color(1.0, 0.92, 0.62, 0.24)))
	add_child(MeshFactory.make_foliage_quad("foliage_monstera", Vector2(4.4, 4.4), Vector3(6.0, 4.8, 1.8), Vector3(0, 0, 18), Color(0.72, 0.92, 0.48), 0.18))
	add_child(MeshFactory.make_foliage_quad("prop_crystals", Vector2(2.2, 2.2), Vector3(1.8, 0.2, 1.2), Vector3.ZERO, Color(0.35, 1.0, 0.78), 0.0, 2.0))

	# Vehicles orbiting the pedestal
	var bike := MeshFactory.build_trailbike_rig()
	bike.position = Vector3(-2.9, 0.1, 2.0)
	bike.scale = Vector3(0.75, 0.75, 0.75)
	_showcase.add_child(bike)

	var sub := MeshFactory.build_submarine_rig()
	sub.position = Vector3(3.1, 1.2, -1.4)
	sub.scale = Vector3(0.78, 0.78, 0.78)
	_showcase.add_child(sub)

	var jet := MeshFactory.build_aircraft_rig()
	jet.position = Vector3(0.6, 3.9, -2.5)
	jet.scale = Vector3(0.76, 0.76, 0.76)
	_showcase.add_child(jet)


func _build_menu_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	# Full-bleed Nano Banana Key Art behind translucent left menu card
	_keyart_rect = TextureRect.new()
	_keyart_rect.texture = MeshFactory.get_art_tex("menu_keyart")
	_keyart_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_keyart_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_keyart_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_keyart_rect.pivot_offset = Vector2(640, 360)
	_keyart_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_keyart_rect)

	var scrim := ColorRect.new()
	scrim.color = Color(0.02, 0.04, 0.08, 0.42)
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(scrim)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.theme = SettingsUI.create_gold_theme()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 34)
	margin.add_theme_constant_override("margin_right", 34)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 26)
	layer.add_child(margin)

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(540, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.05, 0.09, 0.84)
	sb.border_color = Color(0.86, 0.68, 0.30, 0.72)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(22)
	card.add_theme_stylebox_override("panel", sb)
	margin.add_child(card)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_child(scroll)

	var root_v := VBoxContainer.new()
	root_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_v.add_theme_constant_override("separation", 12)
	scroll.add_child(root_v)

	var title := Label.new()
	title.text = "PROJECT HORIZON"
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.38))
	root_v.add_child(title)

	var sub := Label.new()
	sub.text = "Beyond the Unknown  •  Cinematic 2.5D Action-Adventure"
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", Color(0.55, 0.88, 1.0))
	root_v.add_child(sub)

	var stats := Label.new()
	stats.text = "Relics: %d / 48   |   Energy Cores: %d   |   Time: %s" % [
		GameState.get_total_relics(), GameState.energy_cores, GameState.format_play_time()
	]
	stats.add_theme_font_size_override("font_size", 13)
	stats.add_theme_color_override("font_color", Color(0.8, 0.86, 0.94))
	root_v.add_child(stats)

	_main_panel = VBoxContainer.new()
	_main_panel.add_theme_constant_override("separation", 10)
	root_v.add_child(_main_panel)

	if GameState.has_save_file():
		var cur_info := GameState.get_stage_info(GameState.current_stage_index)
		_add_btn(_main_panel, "Continue Adventure  (%s: %s)" % [cur_info["code"], cur_info["title"]], func():
			SceneFlow.goto_stage(GameState.current_stage_index, GameState.has_checkpoint)
		)

	_add_btn(_main_panel, "New Campaign  (Chapter 1 — The Lost Island)", func():
		GameState.start_new_campaign()
		SceneFlow.goto_stage(0, false)
	)
	_add_btn(_main_panel, "Chapters & Stages  (16 Missions • 4 Chapters)", func():
		_show_sub("chapters")
	)
	_add_btn(_main_panel, "Horizon Amulets Loadout  (%d/%d Slots)" % [GameState.get_used_amulet_slots(), GameState.get_max_amulet_slots()], func():
		_show_sub("amulets")
	)
	_add_btn(_main_panel, "Field Upgrades Workshop", func():
		_show_sub("upgrades")
	)
	_add_btn(_main_panel, "Graphics, Touch & Audio Settings", func():
		_show_sub("settings")
	)

	var controls_hint := Label.new()
	controls_hint.text = "Lost Crown Controls: Touch Arc / Gamepad / Keyboard (WASD, Space Jump, J/X Blade, Q Parry, Shift Dodge, K/C Chakram, H Elixir, V Surge, T Shadow)"
	controls_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls_hint.add_theme_font_size_override("font_size", 12)
	controls_hint.add_theme_color_override("font_color", Color(0.65, 0.72, 0.82))
	_main_panel.add_child(controls_hint)

	_chapters_panel = VBoxContainer.new()
	_chapters_panel.visible = false
	_chapters_panel.add_theme_constant_override("separation", 8)
	root_v.add_child(_chapters_panel)

	_amulets_panel = VBoxContainer.new()
	_amulets_panel.visible = false
	_amulets_panel.add_theme_constant_override("separation", 8)
	root_v.add_child(_amulets_panel)

	_upgrades_panel = VBoxContainer.new()
	_upgrades_panel.visible = false
	_upgrades_panel.add_theme_constant_override("separation", 8)
	root_v.add_child(_upgrades_panel)

	_settings_panel = VBoxContainer.new()
	_settings_panel.visible = false
	_settings_panel.add_theme_constant_override("separation", 8)
	root_v.add_child(_settings_panel)


func _show_sub(sub: String) -> void:
	_main_panel.visible = (sub == "main")
	_chapters_panel.visible = (sub == "chapters")
	_amulets_panel.visible = (sub == "amulets")
	_upgrades_panel.visible = (sub == "upgrades")
	_settings_panel.visible = (sub == "settings")

	if sub == "chapters":
		_populate_chapters()
	elif sub == "amulets":
		SettingsUI.populate_amulets(_amulets_panel, func(): _show_sub("main"))
	elif sub == "upgrades":
		SettingsUI.populate_upgrades(_upgrades_panel, func(): _show_sub("main"))
	elif sub == "settings":
		SettingsUI.populate_settings(_settings_panel, func(): _show_sub("main"))


func _populate_chapters() -> void:
	for c in _chapters_panel.get_children():
		c.queue_free()

	var back := Button.new()
	back.text = "< Back to Main Menu"
	back.custom_minimum_size = Vector2(0, 38)
	back.pressed.connect(func():
		AudioManager.play_sfx("ui_click")
		_show_sub("main")
	)
	_chapters_panel.add_child(back)

	var last_ch := -1
	for s in GameState.STAGES:
		var ch: int = int(s["chapter"])
		if ch != last_ch:
			last_ch = ch
			var ch_lbl := Label.new()
			ch_lbl.text = str(s["chapter_title"])
			ch_lbl.add_theme_font_size_override("font_size", 16)
			ch_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
			_chapters_panel.add_child(ch_lbl)

		var idx: int = int(s["index"])
		var unlocked := idx <= GameState.unlocked_stage_index or GameState.campaign_completed
		var relics := GameState.get_stage_relic_count(idx)
		var b := Button.new()
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(0, 38)
		var lock_txt := "" if unlocked else " [LOCKED]"
		b.text = "%s  %s  (%s)  •  Relics %d/3%s" % [
			s["code"], s["title"], str(s["mode"]).to_upper(), relics, lock_txt
		]
		b.disabled = not unlocked
		b.pressed.connect(func():
			AudioManager.play_sfx("ui_click")
			SceneFlow.goto_stage(idx, false)
		)
		_chapters_panel.add_child(b)


func _add_btn(parent: Control, title: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = title
	b.custom_minimum_size = Vector2(0, 44)
	b.pressed.connect(func():
		AudioManager.play_sfx("ui_click")
		cb.call()
	)
	parent.add_child(b)
