extends Node
## Manages pooled SFX playback and looping music tracks with volume settings.

const SFX_NAMES := [
	"jump", "double_jump", "dash", "slash", "shoot", "torpedo", "sonar",
	"hit", "hurt", "explosion", "pickup_core", "pickup_relic", "pickup_o2",
	"checkpoint", "switch", "boss_roar", "ui_click", "victory",
	"parry_clang", "enemy_glint", "surge_burst", "heal_chime", "shadow_warp",
	"combo_finisher", "heavy_slam"
]

var _sfx_cache: Dictionary = {}
var _music_cache: Dictionary = {}
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_idx: int = 0
var _music_player: AudioStreamPlayer
var _current_music: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(12):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx_players.append(p)

	_music_player = AudioStreamPlayer.new()
	_music_player.finished.connect(_on_music_finished)
	add_child(_music_player)

	GameState.settings_changed.connect(_apply_volumes)
	_apply_volumes()


func _apply_volumes() -> void:
	var master := float(GameState.settings.get("master_volume", 0.85))
	var music := float(GameState.settings.get("music_volume", 0.70))
	var sfx := float(GameState.settings.get("sfx_volume", 0.85))

	_music_player.volume_db = linear_to_db(maxf(0.0001, master * music))
	var sfx_db := linear_to_db(maxf(0.0001, master * sfx))
	for p in _sfx_players:
		p.volume_db = sfx_db


func play_sfx(sfx_name: String, pitch_variance: float = 0.06) -> void:
	if float(GameState.settings.get("sfx_volume", 0.85)) <= 0.01:
		return
	var stream := _get_sfx_stream(sfx_name)
	if stream == null:
		return
	var p := _sfx_players[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx_players.size()
	p.stream = stream
	p.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
	p.play()


func play_music(track_name: String) -> void:
	if _current_music == track_name and _music_player.playing:
		return
	_current_music = track_name
	var stream := _get_music_stream(track_name)
	if stream == null:
		return
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.data.size() / 2)
	_music_player.stream = stream
	_apply_volumes()
	_music_player.play()


func stop_music() -> void:
	_current_music = ""
	_music_player.stop()


func _on_music_finished() -> void:
	if _current_music != "":
		_music_player.play()


func _get_sfx_stream(sfx_name: String) -> AudioStream:
	if _sfx_cache.has(sfx_name):
		return _sfx_cache[sfx_name]
	var path := "res://assets/audio/sfx/%s.wav" % sfx_name
	if ResourceLoader.exists(path):
		var s := load(path) as AudioStream
		_sfx_cache[sfx_name] = s
		return s
	return null


func _get_music_stream(track_name: String) -> AudioStream:
	if _music_cache.has(track_name):
		return _music_cache[track_name]
	var path := "res://assets/audio/music/%s.wav" % track_name
	if ResourceLoader.exists(path):
		var s := load(path) as AudioStream
		_music_cache[track_name] = s
		return s
	return null
