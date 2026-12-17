extends Node3D
## Builds the active campaign stage, spawns the player & HUD, and manages victory/defeat flow.

var _player: PlayerController
var _hud: TouchHUD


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


func _on_player_died() -> void:
	GameState.is_gameplay_active = false
	_hud.show_defeat()


func _on_stage_cleared() -> void:
	GameState.is_gameplay_active = false
	_hud.show_stage_complete()
