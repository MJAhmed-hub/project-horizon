extends Node
## Handles smooth fade transitions between Main Menu, Stage Gameplay, and Ending.

var _layer: CanvasLayer
var _fade_rect: ColorRect
var _busy: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_layer = CanvasLayer.new()
	_layer.layer = 120
	add_child(_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.02, 0.03, 0.06, 0.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_fade_rect)


func goto_main_menu() -> void:
	GameState.is_gameplay_active = false
	get_tree().paused = false
	_transition_to("res://scenes/main/main_menu.tscn")


func goto_stage(stage_index: int, from_checkpoint: bool = false) -> void:
	GameState.current_stage_index = clampi(stage_index, 0, GameState.STAGES.size() - 1)
	if not from_checkpoint:
		GameState.has_checkpoint = false
	get_tree().paused = false
	_transition_to("res://scenes/main/game_world.tscn")


func restart_current_stage(from_checkpoint: bool = true) -> void:
	get_tree().paused = false
	if not from_checkpoint:
		GameState.has_checkpoint = false
	_transition_to("res://scenes/main/game_world.tscn")


func _transition_to(scene_path: String) -> void:
	if _busy:
		return
	_busy = true
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_fade_rect, "color:a", 1.0, 0.25)
	await tw.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame

	var tw2 := create_tween()
	tw2.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw2.tween_property(_fade_rect, "color:a", 0.0, 0.28)
	await tw2.finished
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
