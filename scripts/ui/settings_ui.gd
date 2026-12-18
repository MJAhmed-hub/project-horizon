class_name SettingsUI
extends RefCounted
## Shared dynamic UI builder + Dark-Obsidian & Brushed-Gold Grimvalor/Lost Crown UI Theme.


static func create_gold_theme() -> Theme:
	var th := Theme.new()
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.06, 0.09, 0.15, 0.88)
	normal.border_color = Color(0.82, 0.64, 0.28, 0.68)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)
	normal.set_content_margin_all(10)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.11, 0.17, 0.26, 0.94)
	hover.border_color = Color(0.35, 0.92, 1.0, 0.92)
	hover.set_border_width_all(2)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.18, 0.24, 0.34, 0.98)
	pressed.border_color = Color(1.0, 0.85, 0.35, 1.0)

	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(0.05, 0.06, 0.09, 0.55)
	disabled.border_color = Color(0.3, 0.32, 0.38, 0.35)

	th.set_stylebox("normal", "Button", normal)
	th.set_stylebox("hover", "Button", hover)
	th.set_stylebox("focus", "Button", hover)
	th.set_stylebox("pressed", "Button", pressed)
	th.set_stylebox("disabled", "Button", disabled)
	th.set_color("font_color", "Button", Color(0.95, 0.93, 0.88))
	th.set_color("font_hover_color", "Button", Color(1.0, 0.92, 0.65))
	return th


static func populate_upgrades(container: VBoxContainer, on_back: Callable) -> void:
	for c in container.get_children():
		c.queue_free()

	var header := Label.new()
	header.text = "FIELD UPGRADES WORKSHOP  —  Available Cores: %d" % GameState.energy_cores
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	header.add_theme_font_size_override("font_size", 16)
	container.add_child(header)

	var defs := [
		["max_hp_level", "Exo-Suit Armor (+25 Max HP)"],
		["weapon_level", "Blade & Chakram Core (+22% Damage)"],
		["elixir_level", "Elixir Flask (+1 Max Healing Charge)"],
		["amulet_slots_level", "Amulet Talisman (+1 Charm Slot)"],
		["oxygen_level", "Deep-Sea Rebreather (+30 Max O2)"],
		["vehicle_armor_level", "Vehicle Hull Plating (+30 Vehicle HP)"],
		["dash_level", "Thruster Capacitor (-0.09s Dodge/Boost CD)"],
	]
	for d in defs:
		var key: String = d[0]
		var label_txt: String = d[1]
		var lvl: int = int(GameState.upgrades.get(key, 0))
		var max_lvl: int = GameState.get_upgrade_max_level(key)
		var cost: int = GameState.get_upgrade_cost(key)

		var row := HBoxContainer.new()
		container.add_child(row)
		var lbl := Label.new()
		lbl.text = "%s  [Lv %d/%d]" % [label_txt, lvl, max_lvl]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(140, 36)
		if lvl >= max_lvl:
			btn.text = "MAXED"
			btn.disabled = true
		else:
			btn.text = "Upgrade (%d)" % cost
			btn.disabled = GameState.energy_cores < cost
			btn.pressed.connect(func():
				if GameState.purchase_upgrade(key):
					AudioManager.play_sfx("checkpoint")
					populate_upgrades(container, on_back)
			)
		row.add_child(btn)

	var back := Button.new()
	back.text = "< Back"
	back.custom_minimum_size = Vector2(0, 40)
	back.pressed.connect(func():
		AudioManager.play_sfx("ui_click")
		on_back.call()
	)
	container.add_child(back)


static func populate_amulets(container: VBoxContainer, on_back: Callable) -> void:
	for c in container.get_children():
		c.queue_free()

	var used := GameState.get_used_amulet_slots()
	var total := GameState.get_max_amulet_slots()
	var header := Label.new()
	header.text = "HORIZON AMULETS  —  Slots Used: %d / %d  (Find Relics & defeat Bosses to unlock more)" % [used, total]
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_theme_color_override("font_color", Color(0.45, 0.92, 1.0))
	header.add_theme_font_size_override("font_size", 15)
	container.add_child(header)

	for id in GameState.AMULETS.keys():
		var info: Dictionary = GameState.AMULETS[id]
		var unlocked: bool = id in GameState.unlocked_amulets
		var equipped: bool = id in GameState.equipped_amulets
		var slots: int = int(info["slots"])

		var row := HBoxContainer.new()
		container.add_child(row)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if unlocked:
			lbl.text = "%s [%d Slot] — %s" % [info["name"], slots, info["desc"]]
		else:
			lbl.text = "%s [%d Slot] — [LOCKED: Collect Relics / Clear Chapters]" % [info["name"], slots]
			lbl.add_theme_color_override("font_color", Color(0.55, 0.58, 0.65))
		row.add_child(lbl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(125, 36)
		if not unlocked:
			btn.text = "Locked"
			btn.disabled = true
		elif equipped:
			btn.text = "EQUIPPED"
		else:
			btn.text = "Equip"
			btn.disabled = (used + slots > total)
		btn.pressed.connect(func():
			if GameState.toggle_amulet(id):
				AudioManager.play_sfx("switch")
				populate_amulets(container, on_back)
		)
		row.add_child(btn)

	var back := Button.new()
	back.text = "< Back"
	back.custom_minimum_size = Vector2(0, 40)
	back.pressed.connect(func():
		AudioManager.play_sfx("ui_click")
		on_back.call()
	)
	container.add_child(back)


static func populate_settings(container: VBoxContainer, on_back: Callable) -> void:
	for c in container.get_children():
		c.queue_free()

	var header := Label.new()
	header.text = "GRAPHICS, TOUCH CONTROLS & AUDIO"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 16)
	container.add_child(header)

	_add_cycle_btn(container, "Graphics Preset", "graphics_preset", ["Performance (Battery)", "Balanced (60 FPS)", "Console Ultra"], on_back)
	_add_slider(container, "Master Volume", "master_volume", 0.0, 1.0, 0.05)
	_add_slider(container, "Music Volume", "music_volume", 0.0, 1.0, 0.05)
	_add_slider(container, "SFX Volume", "sfx_volume", 0.0, 1.0, 0.05)
	_add_slider(container, "3D Resolution Scale", "resolution_scale", 0.6, 1.0, 0.05)
	_add_slider(container, "Touch HUD Scale", "touch_hud_scale", 0.75, 1.35, 0.05)
	_add_slider(container, "Touch HUD Opacity", "touch_hud_opacity", 0.35, 1.0, 0.05)

	_add_cycle_btn(container, "Touch Controls", "touch_controls_mode", ["Auto (Mobile/Touch)", "Always On", "Hidden"])
	_add_toggle_btn(container, "Floating Analog Stick", "floating_joystick")
	_add_toggle_btn(container, "Haptic Vibration", "haptics_enabled")
	_add_cycle_btn(container, "Shadows", "shadows_quality", ["Off (Fastest)", "Medium", "High"])
	_add_toggle_btn(container, "Bloom / Glow", "glow_enabled")
	_add_toggle_btn(container, "Camera Screen Shake", "screen_shake")

	var fps_btn := Button.new()
	var cur_fps := int(GameState.settings.get("target_fps", 60))
	fps_btn.text = "Target FPS: %d" % cur_fps
	fps_btn.pressed.connect(func():
		GameState.settings["target_fps"] = 30 if int(GameState.settings.get("target_fps", 60)) == 60 else 60
		GameState.save_settings()
		populate_settings(container, on_back)
	)
	container.add_child(fps_btn)

	var back := Button.new()
	back.text = "< Save & Back"
	back.custom_minimum_size = Vector2(0, 40)
	back.pressed.connect(func():
		AudioManager.play_sfx("ui_click")
		GameState.save_settings()
		on_back.call()
	)
	container.add_child(back)


static func _add_slider(parent: Control, label_txt: String, key: String, min_v: float, max_v: float, step_v: float) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var lbl := Label.new()
	lbl.text = "%s: %.2f" % [label_txt, float(GameState.settings.get(key, 1.0))]
	lbl.custom_minimum_size = Vector2(210, 0)
	row.add_child(lbl)
	var sl := HSlider.new()
	sl.min_value = min_v
	sl.max_value = max_v
	sl.step = step_v
	sl.value = float(GameState.settings.get(key, 1.0))
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.value_changed.connect(func(v: float):
		GameState.settings[key] = v
		lbl.text = "%s: %.2f" % [label_txt, v]
		GameState.save_settings()
	)
	row.add_child(sl)


static func _add_cycle_btn(parent: Control, title: String, key: String, labels: Array, on_back: Callable = Callable()) -> void:
	var b := Button.new()
	var idx := clampi(int(GameState.settings.get(key, 0)), 0, labels.size() - 1)
	b.text = "%s: %s" % [title, labels[idx]]
	b.pressed.connect(func():
		var nxt := (int(GameState.settings.get(key, 0)) + 1) % labels.size()
		GameState.settings[key] = nxt
		if key == "graphics_preset":
			if nxt == 0:
				GameState.settings["resolution_scale"] = 0.75
				GameState.settings["shadows_quality"] = 0
				GameState.settings["particles_quality"] = 0
				GameState.settings["glow_enabled"] = false
			elif nxt == 1:
				GameState.settings["resolution_scale"] = 0.90
				GameState.settings["shadows_quality"] = 1
				GameState.settings["particles_quality"] = 1
				GameState.settings["glow_enabled"] = true
			else:
				GameState.settings["resolution_scale"] = 1.0
				GameState.settings["shadows_quality"] = 2
				GameState.settings["particles_quality"] = 1
				GameState.settings["glow_enabled"] = true
			GameState.save_settings()
			if on_back.is_valid():
				populate_settings(parent as VBoxContainer, on_back)
			return
		b.text = "%s: %s" % [title, labels[nxt]]
		GameState.save_settings()
	)
	parent.add_child(b)


static func _add_toggle_btn(parent: Control, title: String, key: String) -> void:
	var b := Button.new()
	var cur := bool(GameState.settings.get(key, true))
	b.text = "%s: %s" % [title, "ON" if cur else "OFF"]
	b.pressed.connect(func():
		var nxt := not bool(GameState.settings.get(key, true))
		GameState.settings[key] = nxt
		b.text = "%s: %s" % [title, "ON" if nxt else "OFF"]
		GameState.save_settings()
	)
	parent.add_child(b)
