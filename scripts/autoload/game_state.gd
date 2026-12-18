extends Node
## Global persistent campaign state, Amulets, Elixirs, Athra Surge, Map telemetry, and settings.

signal stats_changed
signal settings_changed
signal objective_updated(text: String)
signal mode_changed(mode_name: String)
signal boss_hud_updated(active: bool, boss_name: String, hp: float, max_hp: float)
signal dialogue_requested(entries: Array)
signal combat_callout(text: String, world_pos: Vector3, color: Color)

const SAVE_PATH := "user://savegame.json"
const SETTINGS_PATH := "user://settings.json"

const AMULETS: Dictionary = {
	"vipers_edge": {"name": "Viper's Edge", "desc": "+25% melee combo & plunge damage", "slots": 1},
	"core_magnet": {"name": "Core Magnet", "desc": "Pulls nearby Energy Cores automatically", "slots": 1},
	"chrono_mirror": {"name": "Chrono Mirror", "desc": "Wider Parry window & +45% Reckoning counter damage", "slots": 1},
	"surge_dynamo": {"name": "Surge Dynamo", "desc": "+50% faster Athra Surge charge on hits & parries", "slots": 1},
	"skyward_wing": {"name": "Skyward Wing", "desc": "+1 extra mid-air jump", "slots": 2},
	"tide_walker": {"name": "Tide Walker", "desc": "+30% swim speed & 40% slower Oxygen drain", "slots": 1},
	"phoenix_ember": {"name": "Phoenix Ember", "desc": "Survive one fatal blow per Shrine rest with 35% HP", "slots": 2},
	"blast_amp": {"name": "Blast Amplifier", "desc": "+35% Chakram, Torpedo, and Laser damage", "slots": 1},
}

const STAGES: Array[Dictionary] = [
	# Chapter 1: The Lost Island (Land Adventure)
	{
		"index": 0, "chapter": 1, "code": "1-1",
		"title": "Emerald Canopy",
		"chapter_title": "Chapter 1: The Lost Island",
		"subtitle": "Multi-tiered jungle ruins, Wak-Wak shrine, parrying & Shadow Anchor",
		"mode": "foot", "music": "theme_jungle", "relics": 3,
	},
	{
		"index": 1, "chapter": 1, "code": "1-2",
		"title": "Sunken Courtyard",
		"chapter_title": "Chapter 1: The Lost Island",
		"subtitle": "Vertical temple shafts, pendulum traps, Chakram switches & shortcuts",
		"mode": "foot", "music": "theme_jungle", "relics": 3,
	},
	{
		"index": 2, "chapter": 1, "code": "1-3",
		"title": "Canyon Run",
		"chapter_title": "Chapter 1: The Lost Island",
		"subtitle": "High-speed Horizon Trailbike escape across collapsing bridges",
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
		"subtitle": "Underground civilization, Shadow-Anchor puzzles & sentinel mechs",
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
		"subtitle": "Submerged sanctum & vertical prime vault ascent",
		"mode": "foot", "music": "theme_underground", "relics": 3,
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

var unlocked_amulets: Array = ["vipers_edge", "core_magnet"]
var equipped_amulets: Array = ["vipers_edge", "core_magnet"]

var upgrades: Dictionary = {
	"max_hp_level": 0,
	"weapon_level": 0,
	"oxygen_level": 0,
	"vehicle_armor_level": 0,
	"dash_level": 0,
	"elixir_level": 0,
	"amulet_slots_level": 0,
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
	"touch_controls_mode": 0,
	"touch_hud_scale": 1.0,
	"touch_hud_opacity": 0.85,
	"screen_shake": true,
	"haptics_enabled": true,
	"floating_joystick": true,
	"graphics_preset": 1,
}

# Live HUD & Map telemetry
var player_hp: float = 100.0
var player_max_hp: float = 100.0
var player_oxygen: float = 100.0
var player_max_oxygen: float = 100.0
var player_surge: float = 0.0
var player_elixirs: int = 2
var player_max_elixirs: int = 2
var player_has_shadow: bool = false
var player_world_pos: Vector3 = Vector3.ZERO
var active_mode: String = "foot"

var map_markers: Array[Dictionary] = []
var map_bounds: Vector2 = Vector2(-12.0, 220.0)
var _hitstop_active: bool = false


func _ready() -> void:
	load_settings()
	load_save()
	apply_graphics_settings()


func _process(delta: float) -> void:
	if is_gameplay_active and not get_tree().paused:
		play_time_seconds += delta


func trigger_hitstop(duration: float = 0.055) -> void:
	if _hitstop_active:
		return
	_hitstop_active = true
	Engine.time_scale = 0.05
	var t := get_tree().create_timer(duration, true, false, true)
	await t.timeout
	Engine.time_scale = 1.0
	_hitstop_active = false


func reset_stage_map(min_x: float, max_x: float) -> void:
	map_markers.clear()
	map_bounds = Vector2(min_x, max_x)


func add_map_marker(kind: String, pos: Vector3, label: String = "") -> void:
	map_markers.append({"kind": kind, "pos": pos, "label": label})


func has_amulet(id: String) -> bool:
	return id in equipped_amulets


func unlock_amulet(id: String) -> bool:
	if not AMULETS.has(id) or id in unlocked_amulets:
		return false
	unlocked_amulets.append(id)
	if get_used_amulet_slots() + int(AMULETS[id]["slots"]) <= get_max_amulet_slots():
		equipped_amulets.append(id)
	save_game()
	stats_changed.emit()
	return true


func toggle_amulet(id: String) -> bool:
	if not (id in unlocked_amulets):
		return false
	if id in equipped_amulets:
		equipped_amulets.erase(id)
		save_game()
		stats_changed.emit()
		return true
	var need: int = int(AMULETS[id]["slots"])
	if get_used_amulet_slots() + need > get_max_amulet_slots():
		return false
	equipped_amulets.append(id)
	save_game()
	stats_changed.emit()
	return true


func get_max_amulet_slots() -> int:
	return 3 + int(upgrades.get("amulet_slots_level", 0))


func get_used_amulet_slots() -> int:
	var s := 0
	for id in equipped_amulets:
		if AMULETS.has(id):
			s += int(AMULETS[id]["slots"])
	return s


func get_stage_info(idx: int) -> Dictionary:
	return STAGES[clampi(idx, 0, STAGES.size() - 1)]


func get_max_hp() -> float:
	return 100.0 + float(upgrades.get("max_hp_level", 0)) * 25.0


func get_weapon_multiplier() -> float:
	var base := 1.0 + float(upgrades.get("weapon_level", 0)) * 0.22
	if has_amulet("vipers_edge"):
		base *= 1.25
	return base


func get_ranged_multiplier() -> float:
	var base := 1.0 + float(upgrades.get("weapon_level", 0)) * 0.22
	if has_amulet("blast_amp"):
		base *= 1.35
	return base


func get_max_oxygen() -> float:
	return 100.0 + float(upgrades.get("oxygen_level", 0)) * 30.0


func get_vehicle_max_hp() -> float:
	return 140.0 + float(upgrades.get("vehicle_armor_level", 0)) * 30.0


func get_max_elixirs() -> int:
	return 2 + int(upgrades.get("elixir_level", 0))


func get_dash_cooldown() -> float:
	return maxf(0.26, 0.65 - float(upgrades.get("dash_level", 0)) * 0.09)


func get_upgrade_cost(key: String) -> int:
	var lvl: int = int(upgrades.get(key, 0))
	return 25 + lvl * 35


func get_upgrade_max_level(key: String) -> int:
	if key in ["elixir_level", "amulet_slots_level"]:
		return 2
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
	energy_cores += 20
	var total := relics_collected.size()
	if total == 2:
		unlock_amulet("chrono_mirror")
	elif total == 5:
		unlock_amulet("surge_dynamo")
	elif total == 8:
		unlock_amulet("tide_walker")
	elif total == 12:
		unlock_amulet("skyward_wing")
	elif total == 16:
		unlock_amulet("blast_amp")
	elif total == 20:
		unlock_amulet("phoenix_ember")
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
	unlocked_amulets = ["vipers_edge", "core_magnet"]
	equipped_amulets = ["vipers_edge", "core_magnet"]
	upgrades = {
		"max_hp_level": 0,
		"weapon_level": 0,
		"oxygen_level": 0,
		"vehicle_armor_level": 0,
		"dash_level": 0,
		"elixir_level": 0,
		"amulet_slots_level": 0,
	}
	save_game()


func complete_current_stage() -> void:
	has_checkpoint = false
	checkpoint_pos = Vector3.ZERO
	if current_stage_index == 3:
		unlock_amulet("tide_walker")
	elif current_stage_index == 7:
		unlock_amulet("skyward_wing")
	elif current_stage_index == 11:
		unlock_amulet("phoenix_ember")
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


func update_player_telemetry(hp: float, max_hp: float, o2: float, max_o2: float, surge: float, elixirs: int, max_elixirs: int, shadow_active: bool, pos: Vector3, mode: String) -> void:
	player_hp = hp
	player_max_hp = max_hp
	player_oxygen = o2
	player_max_oxygen = max_o2
	player_surge = surge
	player_elixirs = elixirs
	player_max_elixirs = max_elixirs
	player_has_shadow = shadow_active
	player_world_pos = pos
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
		"unlocked_amulets": unlocked_amulets,
		"equipped_amulets": equipped_amulets,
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
	var ua: Variant = d.get("unlocked_amulets", unlocked_amulets)
	if typeof(ua) == TYPE_ARRAY:
		unlocked_amulets = ua
	var ea: Variant = d.get("equipped_amulets", equipped_amulets)
	if typeof(ea) == TYPE_ARRAY:
		equipped_amulets = ea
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
