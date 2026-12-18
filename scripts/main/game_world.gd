extends Node3D
## Builds the active campaign stage, mounts camera-tracked seamless panoramic backdrop, cinematic post-FX grade, Player & HUD.

var _player: PlayerController
var _hud: TouchHUD
var _backdrop_rig: Node3D
var _grade_mat: ShaderMaterial


func _ready() -> void:
	GameState.is_gameplay_active = true
	var idx := GameState.current_stage_index
	var info := GameState.get_stage_info(idx)
	var chapter := int(info["chapter"])

	AudioManager.play_music(str(info["music"]))

	var lb := LevelBuilder.new(self, idx, chapter)
	var meta: Dictionary
	match chapter:
		1:
			meta = Chapter1Levels.build_stage(lb, idx)
		2:
			meta = Chapter2Levels.build_stage(lb, idx)
		3:
			meta = Chapter3Levels.build_stage(lb, idx)
		_:
			meta = Chapter4Levels.build_stage(lb, idx)

	_setup_camera_backdrop(chapter)
	_setup_post_process(chapter)

	_player = PlayerController.new()
	_player.add_to_group("player")
	add_child(_player)

	var spawn_pos: Vector3 = meta.get("spawn", Vector3(0, 1.5, 0))
	if GameState.has_checkpoint:
		spawn_pos = GameState.checkpoint_pos
	_player.global_position = spawn_pos
	_player.set_mode(str(meta.get("mode", "foot")))

	_hud = TouchHUD.new()
	add_child(_hud)
	_hud.bind_player(_player)

	_player.died.connect(_on_player_died)
	if lb.exit_portal:
		lb.exit_portal.reached.connect(_on_stage_cleared)

	GameState.objective_updated.emit(str(meta.get("objective", info["subtitle"])))


func _setup_camera_backdrop(chapter: int) -> void:
	var art_name := "backdrop_ch1_jungle"
	if chapter == 2:
		art_name = "backdrop_ch2_ocean"
	elif chapter == 3:
		art_name = "backdrop_ch3_sky"
	elif chapter == 4:
		art_name = "backdrop_ch4_obsidian"

	# Seamless infinite scrolling backdrop rig following camera X with 0.16x parallax (zero harsh tiling seams!)
	_backdrop_rig = Node3D.new()
	_backdrop_rig.name = "CameraBackdropRig"
	add_child(_backdrop_rig)
	var w := 64.0
	var h := 36.0
	for k in range(-1, 2):
		var mirror := (absi(k) % 2 == 1)
		_backdrop_rig.add_child(MeshFactory.make_backdrop_quad(art_name, Vector2(w + 0.4, h), Vector3(float(k) * w, 2.5, -28.0), mirror, Color(0.95, 0.97, 1.0)))


func _setup_post_process(chapter: int) -> void:
	var pp_layer := CanvasLayer.new()
	pp_layer.layer = 5
	add_child(pp_layer)

	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grade_mat = ShaderMaterial.new()
	_grade_mat.shader = MeshFactory.get_shader("cinematic_grade")
	_grade_mat.set_shader_parameter("vignette_strength", 0.32)
	_grade_mat.set_shader_parameter("warmth", 0.06 if chapter == 1 else (0.04 if chapter == 3 else -0.02))
	_grade_mat.set_shader_parameter("underwater_strength", 0.75 if chapter == 2 else 0.0)
	rect.material = _grade_mat
	pp_layer.add_child(rect)


func _process(_delta: float) -> void:
	if _player and _backdrop_rig:
		# Smooth parallax tracking: camera sees infinite seamless backdrop without hard edges
		var cam_x := _player.global_position.x
		var scroll := fmod(cam_x * 0.14, 128.0)
		_backdrop_rig.position.x = cam_x - scroll
		_backdrop_rig.position.y = lerpf(_backdrop_rig.position.y, _player.global_position.y * 0.12, 0.08)
	if _grade_mat and _player:
		var target_uw: float = 0.85 if _player.mode in ["diving", "submarine"] else 0.0
		var cur_uw: float = float(_grade_mat.get_shader_parameter("underwater_strength"))
		_grade_mat.set_shader_parameter("underwater_strength", lerpf(cur_uw, target_uw, 0.08))


func _on_player_died() -> void:
	GameState.is_gameplay_active = false
	_hud.show_defeat()


func _on_stage_cleared() -> void:
	GameState.is_gameplay_active = false
	_hud.show_stage_complete()
