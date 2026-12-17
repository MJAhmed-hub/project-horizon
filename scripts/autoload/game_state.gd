extends Node
## Global persistent campaign state, upgrades, checkpoints, and graphics/control settings.

signal stats_changed
signal settings_changed
signal objective_updated(text: String)
signal mode_changed(mode_name: String)
signal boss_hud_updated(active: bool, boss_name: String, hp: float, max_hp: float)
signal dialogue_requested(entries: Array)

const SAVE_PATH := "user://savegame.json"
const SETTINGS_PATH := "user://settings.json"

const STAGES: Array[Dictionary] = [
	# Chapter 1: The Lost Island (Land Adventure)
	{
		"index": 0, "chapter": 1, "code": "1-1",
		"title": "Emerald Canopy",
		"chapter_title": "Chapter 1: The Lost Island",
		"subtitle": "Jungle ruins, ancient traps & the Horizon Beacon",
		"mode": "foot", "music": "theme_jungle", "relics": 3,
	},
	{
		"index": 1, "chapter": 1, "code": "1-2",
		"title": "Sunken Courtyard",
		"chapter_title": "Chapter 1: The Lost Island",
		"subtitle": "Temple mechanisms, darts & subterranean chambers",
		"mode": "foot", "music": "theme_jungle", "relics": 3,
	},
	{
		"index": 2, "chapter": 1, "code": "1-3",
		"title": "Canyon Run",
		"chapter_title": "Chapter 1: The Lost Island",
		"subtitle": "High-speed Horizon Trailbike escape through collapsing bridges",
		"mode": "vehicle_land", "music": "theme_jungle", "relics": 3,
	},
	{
		"index": 3, "chapter": 1, "code": "1-4",
		"title": "Temple of the Sun Guardian",
		"chapter_title": "Chapter 1: The Lost Island",
		"subtitle": "Ancient sanctum & Boss: Stone Colossus",
		"mode": "foot", "music": "theme_jungle", "relics": 3,
	},
	# Chapter 2: Beneath the Waves (Underwater Adventure)
	{
		"index": 4, "chapter": 2, "code": "2-1",
		"title": "Coral Trench",
		"chapter_title": "Chapter 2: Beneath the Waves",
		"subtitle": "Deep-sea diving, oxygen vents & Abyssal predators",
		"mode": "diving", "music": "theme_ocean", "relics": 3,
	},
	{
		"index": 5, "chapter": 2, "code": "2-2",
		"title": "Bioluminescent Caves",
		"chapter_title": "Chapter 2: Beneath the Waves",
		"subtitle": "Dark caverns, pressure gates & electric reefs",
		"mode": "diving", "music": "theme_ocean", "relics": 3,
	},
	{
		"index": 6, "chapter": 2, "code": "2-3",
		"title": "Deep Sea Patrol",
		"chapter_title": "Chapter 2: Beneath the Waves",
		"subtitle": "Pilot the Nautilus-IV submarine with sonar & torpedoes",
		"mode": "submarine", "music": "theme_ocean", "relics": 3,
	},
	{
		"index": 7, "chapter": 2, "code": "2-4",
		"title": "Abyssal Citadel",
		"chapter_title": "Chapter 2: Beneath the Waves",
		"subtitle": "Sunken fortress & Boss: Leviathan Kraken",
		"mode": "submarine", "music": "theme_ocean", "relics": 3,
	},
	# Chapter 3: Into the Sky (Flying Adventure)
	{
		"index": 8, "chapter": 3, "code": "3-1",
		"title": "Cloudbreak Ascent",
		"chapter_title": "Chapter 3: Into the Sky",
		"subtitle": "Launch the Horizon Striker into contested airspace",
		"mode": "aircraft", "music": "theme_sky", "relics": 3,
	},
	{
		"index": 9, "chapter": 3, "code": "3-2",
		"title": "Tempest Ridge",
		"chapter_title": "Chapter 3: Into the Sky",
		"subtitle": "Dangerous mountain passage, storm lightning & falling spires",
		"mode": "aircraft", "music": "theme_sky", "relics": 3,
	},
	{
		"index": 10, "chapter": 3, "code": "3-3",
		"title": "Floating Bastion",
		"chapter_title": "Chapter 3: Into the Sky",
		"subtitle": "Board the sky dreadnought deck & disable plasma reactors",
		"mode": "foot", "music": "theme_sky", "relics": 3,
	},
	{
		"index": 11, "chapter": 3, "code": "3-4",
		"title": "Eye of the Storm",
		"chapter_title": "Chapter 3: Into the Sky",
		"subtitle": "Aerial gauntlet & Boss: Sky Dreadnought",
		"mode": "aircraft", "music": "theme_sky", "relics": 3,
	},
	# Chapter 4: The Final Secret (Final Chapter)
	{
		"index": 12, "chapter": 4, "code": "4-1",
		"title": "Obsidian Gate",
		"chapter_title": "Chapter 4: The Final Secret",
		"subtitle": "Underground civilization, laser conduits & sentinel mechs",
		"mode": "foot", "music": "theme_underground", "relics": 3,
	},
	{
		"index": 13, "chapter": 4, "code": "4-2",
		"title": "Clockwork Core",
		"chapter_title": "Chapter 4: The Final Secret",
		"subtitle": "Ancient energy puzzles & hover-bike reactor escape",
		"mode": "vehicle_land", "music": "theme_underground", "relics": 3,
	},
	{
		"index": 14, "chapter": 4, "code": "4-3",
		"title": "Hall of Echoes",
		"chapter_title": "Chapter 4: The Final Secret",
		"subtitle": "Submerged sanctum & ascent through the prime vault",
		"mode": "diving", "music": "theme_underground", "relics": 3,
	},
	{
		"index": 15, "chapter": 4, "code": "4-4",
		"title": "Heart of the Horizon",
		"chapter_title": "Chapter 4: The Final Secret",
		"subtitle": "Final revelation & Boss: Archon of the Horizon Core",
		"mode": "foot", "music": "theme_underground", "relics": 3,
	},
]

var current_stage_index: int = 0
var unlocked_stage_index: int = 0
var campaign_completed: bool = false
var has_checkpoint: bool = false
var checkpoint_pos: Vector3 = Vector3.ZERO
var energy_cores: int = 0
var relics_collected: Dictionary = {}
var play_time_seconds: float = 0.0
var is_gameplay_active: bool = false

var upgrades: Dictionary = {
	"max_hp_level": 0,
	"weapon_level": 0,
	"oxygen_level": 0,
	"vehicle_armor_level": 0,
	"dash_level": 0,
}

var settings: Dictionary = {
	"master_volume": 0.85,
	"music_volume": 0.70,
	"sfx_volume": 0.85,
	"resolution_scale": 1.0,
	"shadows_quality": 1,
	"particles_quality": 1,
	"glow_enabled": true,
	"target_fps": 60,
	"touch_controls_mode": 0, # 0 = Auto, 1 = Always On, 2 = Off
	"touch_hud_scale": 1.0,
	"touch_hud_opacity": 0.82,
	"screen_shake": true,
}

# Live HUD telemetry updated by active player/vehicle
var player_hp: float = 100.0
var player_max_hp: float = 100.0
var player_oxygen: float = 100.0
var player_max_oxygen: float = 100.0
var player_energy: float = 100.0
var active_mode: String = "foot"


func _ready() -> void:
	load_settings()
	load_save()
	apply_graphics_settings()


func _process(delta: float) -> void:
	if is_gameplay_active and not get_tree().paused:
		play_time_seconds += delta


func get_stage_info(idx: int) -> Dictionary:
	return STAGES[clampi(idx, 0, STAGES.size() - 1)]


func get_max_hp() -> float:
	return 100.0 + float(upgrades.get("max_hp_level", 0)) * 25.0


func get_weapon_multiplier() -> float:
	return 1.0 + float(upgrades.get("weapon_level", 0)) * 0.22


func get_max_oxygen() -> float:
	return 100.0 + float(upgrades.get("oxygen_level", 0)) * 30.0


func get_vehicle_max_hp() -> float:
	return 130.0 + float(upgrades.get("vehicle_armor_level", 0)) * 30.0


func get_dash_cooldown() -> float:
	return maxf(0.32, 0.78 - float(upgrades.get("dash_level", 0)) * 0.10)


func get_upgrade_cost(key: String) -> int:
	var lvl: int = int(upgrades.get(key, 0))
	return 25 + lvl * 30


func get_upgrade_max_level(key: String) -> int:
	if key == "dash_level":
		return 4
	return 5


func purchase_upgrade(key: String) -> bool:
	var lvl: int = int(upgrades.get(key, 0))
	if lvl >= get_upgrade_max_level(key):
		return false
	var cost := get_upgrade_cost(key)
	if energy_cores < cost:
		return false
	energy_cores -= cost
	upgrades[key] = lvl + 1
	save_game()
	stats_changed.emit()
	return true


func add_cores(amount: int) -> void:
	energy_cores += amount
	stats_changed.emit()


func collect_relic(stage_idx: int, relic_id: int) -> bool:
	var key := "%d_%d" % [stage_idx, relic_id]
	if relics_collected.has(key):
		return false
	relics_collected[key] = true
	energy_cores += 15
	save_game()
	stats_changed.emit()
	return true


func get_total_relics() -> int:
	return relics_collected.size()


func get_stage_relic_count(stage_idx: int) -> int:
	var count := 0
	for i in range(3):
		if relics_collected.has("%d_%d" % [stage_idx, i]):
			count += 1
	return count


func start_new_campaign() -> void:
	current_stage_index = 0
	unlocked_stage_index = 0
	campaign_completed = false
	has_checkpoint = false
	checkpoint_pos = Vector3.ZERO
	energy_cores = 0
	relics_collected = {}
	play_time_seconds = 0.0
	upgrades = {
		"max_hp_level": 0,
		"weapon_level": 0,
		"oxygen_level": 0,
		"vehicle_armor_level": 0,
		"dash_level": 0,
	}
	save_game()


func complete_current_stage() -> void:
	has_checkpoint = false
	checkpoint_pos = Vector3.ZERO
	if current_stage_index + 1 < STAGES.size():
		current_stage_index += 1
		unlocked_stage_index = maxi(unlocked_stage_index, current_stage_index)
	else:
		campaign_completed = true
		unlocked_stage_index = STAGES.size() - 1
	save_game()


func set_checkpoint(pos: Vector3) -> void:
	has_checkpoint = true
	checkpoint_pos = pos
	save_game()


func update_player_telemetry(hp: float, max_hp: float, o2: float, max_o2: float, energy: float, mode: String) -> void:
	player_hp = hp
	player_max_hp = max_hp
	player_oxygen = o2
	player_max_oxygen = max_o2
	player_energy = energy
	if active_mode != mode:
		active_mode = mode
		mode_changed.emit(mode)
	stats_changed.emit()


func save_game() -> void:
	var data := {
		"current_stage_index": current_stage_index,
		"unlocked_stage_index": unlocked_stage_index,
		"campaign_completed": campaign_completed,
		"has_checkpoint": has_checkpoint,
		"checkpoint_pos": [checkpoint_pos.x, checkpoint_pos.y, checkpoint_pos.z],
		"energy_cores": energy_cores,
		"relics_collected": relics_collected,
		"play_time_seconds": play_time_seconds,
		"upgrades": upgrades,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))


func load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var d: Dictionary = parsed
	current_stage_index = clampi(int(d.get("current_stage_index", 0)), 0, STAGES.size() - 1)
	unlocked_stage_index = clampi(int(d.get("unlocked_stage_index", 0)), 0, STAGES.size() - 1)
	campaign_completed = bool(d.get("campaign_completed", false))
	has_checkpoint = bool(d.get("has_checkpoint", false))
	var cp: Variant = d.get("checkpoint_pos", [0.0, 0.0, 0.0])
	if typeof(cp) == TYPE_ARRAY and cp.size() == 3:
		checkpoint_pos = Vector3(float(cp[0]), float(cp[1]), float(cp[2]))
	energy_cores = int(d.get("energy_cores", 0))
	var rel: Variant = d.get("relics_collected", {})
	if typeof(rel) == TYPE_DICTIONARY:
		relics_collected = rel
	play_time_seconds = float(d.get("play_time_seconds", 0.0))
	var upg: Variant = d.get("upgrades", {})
	if typeof(upg) == TYPE_DICTIONARY:
		for k in upgrades.keys():
			if upg.has(k):
				upgrades[k] = int(upg[k])


func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_PATH) and (unlocked_stage_index > 0 or energy_cores > 0 or has_checkpoint or play_time_seconds > 5.0)


func save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(settings, "\t"))
	apply_graphics_settings()
	settings_changed.emit()


func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if not f:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var d: Dictionary = parsed
	for k in settings.keys():
		if d.has(k):
			settings[k] = d[k]


func apply_graphics_settings() -> void:
	var vp := get_viewport()
	if vp:
		vp.scaling_3d_scale = clampf(float(settings.get("resolution_scale", 1.0)), 0.5, 1.0)
	Engine.max_fps = int(settings.get("target_fps", 60))


func should_show_touch_controls() -> bool:
	var mode := int(settings.get("touch_controls_mode", 0))
	if mode == 1:
		return true
	if mode == 2:
		return false
	return OS.has_feature("mobile") or OS.has_feature("android") or DisplayServer.is_touchscreen_available()


func format_play_time() -> String:
	var total := int(play_time_seconds)
	var hrs := total / 3600
	var mins := (total % 3600) / 60
	var secs := total % 60
	return "%02d:%02d:%02d" % [hrs, mins, secs]
