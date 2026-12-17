class_name TouchHUD
extends CanvasLayer
## Adaptive Landscape HUD for Android Phones & Tablets, Desktop, and Controllers.

var player: PlayerController

var _hp_bar: ProgressBar
var _hp_label: Label
var _o2_row: HBoxContainer
var _o2_bar: ProgressBar
var _o2_label: Label
var _mode_label: Label
var _meta_label: Label
var _stage_label: Label
var _obj_label: Label

var _boss_panel: PanelContainer
var _boss_name_label: Label
var _boss_bar: ProgressBar

var _touch_root: Control
var _dpad_area: Control
var _dpad_knob: ColorRect
var _dpad_touch_idx: int = -1
var _dpad_center: Vector2 = Vector2.ZERO
var _action_btns: Dictionary = {}
var _action_touch_indices: Dictionary = {}

var _dialogue_panel: PanelContainer
var _dlg_speaker: Label
var _dlg_text: Label
var _dlg_queue: Array = []

var _pause_panel: PanelContainer
var _pause_content: VBoxContainer
var _upgrade_box: VBoxContainer
var _settings_box: VBoxContainer
var _pause_main_box: VBoxContainer

var _result_panel: PanelContainer
var _result_title: Label
var _result_desc: Label
var _result_primary_btn: Button
var _result_secondary_btn: Button
var _is_victory_state: bool = false


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()

	GameState.stats_changed.connect(_refresh_stats)
	GameState.settings_changed.connect(_refresh_touch_layout)
	GameState.objective_updated.connect(_on_objective_updated)
	GameState.mode_changed.connect(_on_mode_changed)
	GameState.boss_hud_updated.connect(_on_boss_hud)
	GameState.dialogue_requested.connect(_on_dialogue_requested)

	_refresh_stats()
	_refresh_touch_layout()


func bind_player(p: PlayerController) -> void:
	player = p
	_on_mode_changed(player.mode)


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# TOP BAR
	var top_margin := MarginContainer.new()
	top_margin.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_margin.add_theme_constant_override("margin_left", 18)
	top_margin.add_theme_constant_override("margin_right", 18)
	top_margin.add_theme_constant_override("margin_top", 12)
	top_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_margin)

	var top_hbox := HBoxContainer.new()
	top_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_margin.add_child(top_hbox)

	# Left Status Card
	var status_panel := _make_card(Color(0.05, 0.08, 0.14, 0.78))
	status_panel.custom_minimum_size = Vector2(290, 0)
	top_hbox.add_child(status_panel)

	var st_vbox := VBoxContainer.new()
	st_vbox.add_theme_constant_override("separation", 5)
	status_panel.add_child(st_vbox)

	var top_meta := HBoxContainer.new()
	st_vbox.add_child(top_meta)
	_mode_label = Label.new()
	_mode_label.text = "ON FOOT"
	_mode_label.add_theme_color_override("font_color", Color(0.35, 0.92, 1.0))
	_mode_label.add_theme_font_size_override("font_size", 13)
	top_meta.add_child(_mode_label)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_meta.add_child(sp)
	_meta_label = Label.new()
	_meta_label.text = "CORES: 0 | RELICS: 0/3"
	_meta_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	_meta_label.add_theme_font_size_override("font_size", 13)
	top_meta.add_child(_meta_label)

	var hp_row := HBoxContainer.new()
	st_vbox.add_child(hp_row)
	_hp_label = Label.new()
	_hp_label.text = "HP"
	_hp_label.custom_minimum_size = Vector2(68, 0)
	_hp_label.add_theme_font_size_override("font_size", 13)
	hp_row.add_child(_hp_label)
	_hp_bar = _make_bar(Color(0.18, 0.88, 0.45))
	hp_row.add_child(_hp_bar)

	_o2_row = HBoxContainer.new()
	_o2_row.visible = false
	st_vbox.add_child(_o2_row)
	_o2_label = Label.new()
	_o2_label.text = "O2"
	_o2_label.custom_minimum_size = Vector2(68, 0)
	_o2_label.add_theme_font_size_override("font_size", 13)
	_o2_row.add_child(_o2_label)
	_o2_bar = _make_bar(Color(0.25, 0.85, 1.0))
	_o2_row.add_child(_o2_bar)

	# Center Stage / Objective / Boss
	var center_vbox := VBoxContainer.new()
	center_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	center_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hbox.add_child(center_vbox)

	var info := GameState.get_stage_info(GameState.current_stage_index)
	_stage_label = Label.new()
	_stage_label.text = "%s — %s" % [info["code"], info["title"]]
	_stage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stage_label.add_theme_font_size_override("font_size", 16)
	_stage_label.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
	center_vbox.add_child(_stage_label)

	_obj_label = Label.new()
	_obj_label.text = info["subtitle"]
	_obj_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_obj_label.add_theme_font_size_override("font_size", 13)
	_obj_label.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0))
	center_vbox.add_child(_obj_label)

	_boss_panel = _make_card(Color(0.16, 0.04, 0.08, 0.86))
	_boss_panel.visible = false
	_boss_panel.custom_minimum_size = Vector2(440, 0)
	_boss_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	center_vbox.add_child(_boss_panel)
	var bv := VBoxContainer.new()
	_boss_panel.add_child(bv)
	_boss_name_label = Label.new()
	_boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_name_label.add_theme_font_size_override("font_size", 14)
	_boss_name_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.35))
	bv.add_child(_boss_name_label)
	_boss_bar = _make_bar(Color(0.95, 0.22, 0.28))
	_boss_bar.custom_minimum_size = Vector2(400, 14)
	bv.add_child(_boss_bar)

	# Right Pause Button
	var pause_btn := Button.new()
	pause_btn.text = "II  MENU"
	pause_btn.custom_minimum_size = Vector2(104, 48)
	pause_btn.pressed.connect(_toggle_pause)
	top_hbox.add_child(pause_btn)

	# TOUCH CONTROLS OVERLAY
	_touch_root = Control.new()
	_touch_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_touch_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_touch_root)

	# Bottom-Left Analog D-Pad
	_dpad_area = Control.new()
	_dpad_area.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_dpad_area.offset_left = 26
	_dpad_area.offset_bottom = -26
	_dpad_area.offset_right = 246
	_dpad_area.offset_top = -246
	_dpad_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_touch_root.add_child(_dpad_area)

	var dpad_tex := TextureRect.new()
	dpad_tex.texture = MeshFactory.get_tex("touch_dpad_bg")
	dpad_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	dpad_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dpad_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dpad_area.add_child(dpad_tex)

	_dpad_knob = ColorRect.new()
	_dpad_knob.color = Color(0.45, 0.90, 1.0, 0.65)
	_dpad_knob.size = Vector2(56, 56)
	_dpad_knob.position = Vector2(82, 82)
	_dpad_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dpad_area.add_child(_dpad_knob)

	# Bottom-Right Action Buttons Cluster
	var btn_cluster := Control.new()
	btn_cluster.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	btn_cluster.offset_left = -330
	btn_cluster.offset_top = -270
	btn_cluster.offset_right = -18
	btn_cluster.offset_bottom = -18
	btn_cluster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_touch_root.add_child(btn_cluster)

	_create_touch_btn(btn_cluster, "jump", "JUMP", Vector2(180, 130), Color(0.35, 0.95, 0.55))
	_create_touch_btn(btn_cluster, "attack", "BLADE", Vector2(60, 145), Color(1.0, 0.65, 0.25))
	_create_touch_btn(btn_cluster, "shoot", "BLAST", Vector2(75, 25), Color(0.35, 0.85, 1.0))
	_create_touch_btn(btn_cluster, "dash", "DASH", Vector2(195, 15), Color(0.95, 0.45, 0.90))

	# DIALOGUE OVERLAY
	_dialogue_panel = _make_card(Color(0.04, 0.07, 0.13, 0.92))
	_dialogue_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_dialogue_panel.offset_left = 120
	_dialogue_panel.offset_right = -120
	_dialogue_panel.offset_top = -175
	_dialogue_panel.offset_bottom = -24
	_dialogue_panel.visible = false
	root.add_child(_dialogue_panel)

	var dv := VBoxContainer.new()
	_dialogue_panel.add_child(dv)
	_dlg_speaker = Label.new()
	_dlg_speaker.add_theme_font_size_override("font_size", 15)
	_dlg_speaker.add_theme_color_override("font_color", Color(1.0, 0.82, 0.3))
	dv.add_child(_dlg_speaker)
	_dlg_text = Label.new()
	_dlg_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dlg_text.add_theme_font_size_override("font_size", 16)
	_dlg_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dv.add_child(_dlg_text)
	var d_btns := HBoxContainer.new()
	d_btns.alignment = BoxContainer.ALIGNMENT_END
	dv.add_child(d_btns)
	var skip_btn := Button.new()
	skip_btn.text = "Skip"
	skip_btn.pressed.connect(_close_dialogue)
	d_btns.add_child(skip_btn)
	var next_btn := Button.new()
	next_btn.text = "Continue >"
	next_btn.pressed.connect(_advance_dialogue)
	d_btns.add_child(next_btn)

	# PAUSE / UPGRADES / SETTINGS OVERLAY
	_build_pause_panel(root)

	# RESULT PANEL (VICTORY / DEFEAT)
	_build_result_panel(root)


func _create_touch_btn(parent: Control, action: String, title: String, pos: Vector2, tint: Color) -> void:
	var btn := Control.new()
	btn.position = pos
	btn.size = Vector2(96, 96)
	btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(btn)

	var tex := TextureRect.new()
	tex.texture = MeshFactory.get_tex("touch_btn")
	tex.modulate = tint
	tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(tex)

	var lbl := Label.new()
	lbl.text = title
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(lbl)

	_action_btns[action] = {"root": btn, "label": lbl, "tex": tex}


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not _result_panel.visible:
		_toggle_pause()
		get_viewport().set_input_as_handled()
		return

	if _dialogue_panel.visible and (event.is_action_pressed("jump") or event.is_action_pressed("interact")):
		_advance_dialogue()
		get_viewport().set_input_as_handled()
		return

	if not _touch_root.visible or get_tree().paused:
		return

	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			var dpad_rect := _dpad_area.get_global_rect()
			if dpad_rect.grow(30.0).has_point(st.position) and _dpad_touch_idx == -1:
				_dpad_touch_idx = st.index
				_dpad_center = dpad_rect.get_center()
				_update_dpad(st.position)
				return
			for action in _action_btns.keys():
				var b_ctrl: Control = _action_btns[action]["root"]
				if b_ctrl.get_global_rect().grow(14.0).has_point(st.position):
					_action_touch_indices[st.index] = action
					Input.action_press(action)
					(_action_btns[action]["tex"] as Control).scale = Vector2(0.9, 0.9)
					return
		else:
			if st.index == _dpad_touch_idx:
				_dpad_touch_idx = -1
				_dpad_knob.position = Vector2(82, 82)
				if player:
					player.virtual_move = Vector2.ZERO
			elif _action_touch_indices.has(st.index):
				var act: String = _action_touch_indices[st.index]
				_action_touch_indices.erase(st.index)
				Input.action_release(act)
				if _action_btns.has(act):
					(_action_btns[act]["tex"] as Control).scale = Vector2.ONE

	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _dpad_touch_idx:
			_update_dpad(sd.position)


func _update_dpad(touch_pos: Vector2) -> void:
	var delta_v := touch_pos - _dpad_center
	var max_r := 76.0
	if delta_v.length() > max_r:
		delta_v = delta_v.normalized() * max_r
	_dpad_knob.position = Vector2(82, 82) + delta_v
	if player:
		player.virtual_move = delta_v / max_r


func _refresh_stats() -> void:
	if _hp_bar:
		_hp_bar.max_value = maxf(1.0, GameState.player_max_hp)
		_hp_bar.value = GameState.player_hp
		_hp_label.text = "HP %d" % int(ceilf(GameState.player_hp))
	if _o2_bar:
		_o2_row.visible = (GameState.active_mode == "diving")
		_o2_bar.max_value = maxf(1.0, GameState.player_max_oxygen)
		_o2_bar.value = GameState.player_oxygen
		_o2_label.text = "O2 %d" % int(ceilf(GameState.player_oxygen))
	if _meta_label:
		var rel := GameState.get_stage_relic_count(GameState.current_stage_index)
		_meta_label.text = "CORES: %d | RELICS: %d/3" % [GameState.energy_cores, rel]


func _refresh_touch_layout() -> void:
	if _touch_root == null:
		return
	_touch_root.visible = GameState.should_show_touch_controls()
	var sc := float(GameState.settings.get("touch_hud_scale", 1.0))
	var op := float(GameState.settings.get("touch_hud_opacity", 0.82))
	_touch_root.modulate.a = op
	_dpad_area.scale = Vector2(sc, sc)
	_dpad_area.pivot_offset = Vector2(0, 220)
	var cluster := _action_btns["jump"]["root"].get_parent() as Control
	if cluster:
		cluster.scale = Vector2(sc, sc)
		cluster.pivot_offset = cluster.size


func _on_mode_changed(mode_name: String) -> void:
	if _mode_label == null:
		return
	match mode_name:
		"vehicle_land":
			_mode_label.text = "TRAILBIKE"
			_set_btn_labels("JUMP", "TURRET", "BLASTER", "NITRO")
		"diving":
			_mode_label.text = "DIVING SUIT"
			_set_btn_labels("SWIM UP", "KNIFE", "HARPOON", "DASH")
		"submarine":
			_mode_label.text = "NAUTILUS-IV"
			_set_btn_labels("SURFACE", "SONAR", "TORPEDO", "BOOST")
		"aircraft":
			_mode_label.text = "HORIZON JET"
			_set_btn_labels("CLIMB", "LASERS", "MISSILE", "ROLL")
		_:
			_mode_label.text = "ON FOOT"
			_set_btn_labels("JUMP", "BLADE", "BLAST", "DASH")


func _set_btn_labels(j: String, a: String, s: String, d: String) -> void:
	if _action_btns.is_empty():
		return
	(_action_btns["jump"]["label"] as Label).text = j
	(_action_btns["attack"]["label"] as Label).text = a
	(_action_btns["shoot"]["label"] as Label).text = s
	(_action_btns["dash"]["label"] as Label).text = d


func _on_objective_updated(text: String) -> void:
	if _obj_label:
		_obj_label.text = text


func _on_boss_hud(active: bool, b_name: String, hp: float, max_hp: float) -> void:
	if _boss_panel == null:
		return
	_boss_panel.visible = active
	if active:
		_boss_name_label.text = b_name
		_boss_bar.max_value = maxf(1.0, max_hp)
		_boss_bar.value = hp


func _on_dialogue_requested(entries: Array) -> void:
	_dlg_queue = entries.duplicate()
	if _dlg_queue.size() > 0:
		_dialogue_panel.visible = true
		_show_current_dialogue()


func _show_current_dialogue() -> void:
	if _dlg_queue.is_empty():
		_close_dialogue()
		return
	var item: Dictionary = _dlg_queue[0]
	_dlg_speaker.text = str(item.get("speaker", "COMMS"))
	_dlg_text.text = str(item.get("text", ""))


func _advance_dialogue() -> void:
	AudioManager.play_sfx("ui_click")
	if _dlg_queue.size() > 0:
		_dlg_queue.pop_front()
	_show_current_dialogue()


func _close_dialogue() -> void:
	_dlg_queue.clear()
	_dialogue_panel.visible = false


func _build_pause_panel(root: Control) -> void:
	_pause_panel = _make_card(Color(0.04, 0.06, 0.12, 0.94))
	_pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	_pause_panel.custom_minimum_size = Vector2(540, 440)
	_pause_panel.offset_left = -270
	_pause_panel.offset_right = 270
	_pause_panel.offset_top = -220
	_pause_panel.offset_bottom = 220
	_pause_panel.visible = false
	root.add_child(_pause_panel)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_panel.add_child(scroll)

	_pause_content = VBoxContainer.new()
	_pause_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pause_content.add_theme_constant_override("separation", 10)
	scroll.add_child(_pause_content)

	var title := Label.new()
	title.text = "PAUSED — PROJECT HORIZON"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	_pause_content.add_child(title)

	_pause_main_box = VBoxContainer.new()
	_pause_main_box.add_theme_constant_override("separation", 8)
	_pause_content.add_child(_pause_main_box)
	_add_menu_btn(_pause_main_box, "Resume Mission", _toggle_pause)
	_add_menu_btn(_pause_main_box, "Field Upgrades Workshop", func(): _show_pause_sub("upgrades"))
	_add_menu_btn(_pause_main_box, "Graphics, Controls & Audio", func(): _show_pause_sub("settings"))
	_add_menu_btn(_pause_main_box, "Reload Checkpoint", func(): SceneFlow.restart_current_stage(true))
	_add_menu_btn(_pause_main_box, "Restart Stage", func(): SceneFlow.restart_current_stage(false))
	_add_menu_btn(_pause_main_box, "Return to Main Menu", func(): SceneFlow.goto_main_menu())

	_upgrade_box = VBoxContainer.new()
	_upgrade_box.visible = false
	_pause_content.add_child(_upgrade_box)

	_settings_box = VBoxContainer.new()
	_settings_box.visible = false
	_pause_content.add_child(_settings_box)


func _show_pause_sub(sub: String) -> void:
	_pause_main_box.visible = (sub == "main")
	_upgrade_box.visible = (sub == "upgrades")
	_settings_box.visible = (sub == "settings")
	if sub == "upgrades":
		SettingsUI.populate_upgrades(_upgrade_box, func(): _show_pause_sub("main"))
	elif sub == "settings":
		SettingsUI.populate_settings(_settings_box, func(): _show_pause_sub("main"))


func _toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	_pause_panel.visible = paused
	if paused:
		_show_pause_sub("main")
	AudioManager.play_sfx("ui_click")


func _build_result_panel(root: Control) -> void:
	_result_panel = _make_card(Color(0.04, 0.07, 0.14, 0.95))
	_result_panel.set_anchors_preset(Control.PRESET_CENTER)
	_result_panel.custom_minimum_size = Vector2(480, 300)
	_result_panel.offset_left = -240
	_result_panel.offset_right = 240
	_result_panel.offset_top = -150
	_result_panel.offset_bottom = 150
	_result_panel.visible = false
	root.add_child(_result_panel)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 12)
	_result_panel.add_child(v)

	_result_title = Label.new()
	_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_title.add_theme_font_size_override("font_size", 24)
	v.add_child(_result_title)

	_result_desc = Label.new()
	_result_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_result_desc)

	_result_primary_btn = Button.new()
	_result_primary_btn.custom_minimum_size = Vector2(240, 44)
	_result_primary_btn.pressed.connect(_on_result_primary)
	v.add_child(_result_primary_btn)

	_result_secondary_btn = Button.new()
	_result_secondary_btn.text = "Main Menu"
	_result_secondary_btn.custom_minimum_size = Vector2(240, 40)
	_result_secondary_btn.pressed.connect(func(): SceneFlow.goto_main_menu())
	v.add_child(_result_secondary_btn)


func show_stage_complete() -> void:
	_is_victory_state = true
	get_tree().paused = true
	var idx := GameState.current_stage_index
	var info := GameState.get_stage_info(idx)
	var relics := GameState.get_stage_relic_count(idx)
	var is_final := (idx == GameState.STAGES.size() - 1)
	GameState.complete_current_stage()

	_result_title.text = "CAMPAIGN COMPLETE!" if is_final else "STAGE %s CLEARED!" % info["code"]
	_result_desc.text = "%s\nRelics Collected: %d / 3   |   Total Relics: %d / 48\nEnergy Cores: %d   |   Play Time: %s" % [
		info["title"], relics, GameState.get_total_relics(), GameState.energy_cores, GameState.format_play_time()
	]
	_result_primary_btn.text = "Play Again (Chapter Select)" if is_final else "Continue to Next Stage >"
	_result_panel.visible = true
	AudioManager.play_sfx("victory")


func show_defeat() -> void:
	_is_victory_state = false
	get_tree().paused = true
	_result_title.text = "SIGNAL LOST"
	_result_desc.text = "Your suit or vehicle sustained critical damage.\nRestore from last Beacon or restart the stage."
	_result_primary_btn.text = "Respawn at Checkpoint" if GameState.has_checkpoint else "Retry Stage"
	_result_panel.visible = true


func _on_result_primary() -> void:
	if _is_victory_state:
		if GameState.campaign_completed and GameState.current_stage_index == GameState.STAGES.size() - 1:
			SceneFlow.goto_main_menu()
		else:
			SceneFlow.goto_stage(GameState.current_stage_index, false)
	else:
		SceneFlow.restart_current_stage(GameState.has_checkpoint)


func _make_card(bg_col: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = Color(0.28, 0.72, 0.92, 0.55)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(12)
	pc.add_theme_stylebox_override("panel", sb)
	return pc


func _make_bar(fill_col: Color) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.show_percentage = false
	pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb.custom_minimum_size = Vector2(160, 14)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.10, 0.15, 0.9)
	bg.set_corner_radius_all(4)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill_col
	fg.set_corner_radius_all(4)
	pb.add_theme_stylebox_override("background", bg)
	pb.add_theme_stylebox_override("fill", fg)
	return pb


func _add_menu_btn(parent: Control, text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 42)
	b.pressed.connect(func():
		AudioManager.play_sfx("ui_click")
		cb.call()
	)
	parent.add_child(b)
