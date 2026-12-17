class_name Chapter1Levels
extends RefCounted
## Chapter 1: The Lost Island (Land Adventure — Jungle, Ruins, Traps, Motorcycle Escape, Stone Colossus Boss).


static func build_stage(lb: LevelBuilder, stage_idx: int) -> Dictionary:
	lb.setup_atmosphere(
		Color(0.28, 0.56, 0.42),
		Color(0.08, 0.16, 0.14),
		Color(0.16, 0.30, 0.24),
		0.012,
		Color(1.0, 0.94, 0.78),
		1.45
	)

	match stage_idx:
		0:
			return _build_1_1(lb)
		1:
			return _build_1_2(lb)
		2:
			return _build_1_3(lb)
		_:
			return _build_1_4(lb)


static func _build_1_1(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(210.0)
	# Zone 1: Crash landing & Jungle Canopy
	lb.add_floor_segment(-10, 42, 0.0)
	lb.add_wall(-9, -2, 16)
	lb.add_story_trigger(Vector3(3, 2, 0), Vector3(4, 6, 2), [
		{"speaker": "KAI (EXPLORER)", "text": "Signal traced to this uncharted island. These ruins predate every known civilization."},
		{"speaker": "ARIA (COMMS)", "text": "Watch for Golden Glints! Tap PARRY right before an enemy strikes to trigger a Reckoning Counter & build Horizon Surge. Throw your Chakram to hit distant switches!"}
	], "Master Parry, Chakram & Shadow Anchor through the Lost Island")

	lb.add_core_arc(12, 1.8, 4)
	lb.add_platform(18, 3.0, 5.0)
	lb.add_collectible("relic", Vector3(18, 4.4, 0), 0)
	lb.add_enemy("temple_guard", Vector3(28, 1.2, 0), 5.0)
	lb.add_enemy("jungle_drone", Vector3(36, 4.5, 0), 4.0)

	# Zone 2: Ravine crossings & Pendulum Blade Corridor
	lb.add_moving_platform(Vector3(46, 1.2, 0), Vector3(4.2, 0.7, 2.6), Vector3(6.5, 0, 0), 1.4)
	lb.add_floor_segment(56, 98, 1.0)
	lb.add_checkpoint(Vector3(58, 2.0, 0))
	lb.add_pendulum(Vector3(70, 8.5, 0), 6.0, 2.4, 54.0)
	lb.add_hazard("spikes", Vector3(68, 1.35, 0), Vector3(4.0, 0.7, 2.0), 20.0)
	lb.add_platform(68, 4.0, 4.5)
	lb.add_core_arc(66, 5.2, 3)
	lb.add_enemy("temple_guard", Vector3(82, 2.2, 0), 6.0)
	lb.add_enemy("jungle_drone", Vector3(90, 5.2, 0), 5.0)
	lb.add_collectible("medkit", Vector3(95, 2.2, 0))

	# Zone 3: Vertical Wall-Jump Chimney & Chakram Switch Gate
	lb.add_floor_segment(102, 152, 0.0)
	lb.add_wall(105, 3.5, 13.5, 1.6)
	lb.add_wall(113, 0.0, 12.0, 1.6)
	lb.add_platform(109, 11.2, 4.5)
	lb.add_collectible("relic", Vector3(109, 12.5, 0), 1)
	lb.add_puzzle_gate("gate_1_1", Vector3(144, 3.0, 0), Vector3(1.2, 6.0, 3.0), Vector3(132, 7.6, 0))
	lb.add_platform(128, 5.4, 5.0)
	lb.add_enemy("temple_guard", Vector3(132, 1.2, 0), 5.0)
	lb.add_checkpoint(Vector3(148, 1.0, 0))

	# Zone 4: Cliffside Bridge & Relic Chamber
	lb.add_floor_segment(156, 206, 2.0)
	lb.add_hazard("spikes", Vector3(166, 2.35, 0), Vector3(3.5, 0.7, 2.0))
	lb.add_platform(166, 5.2, 4.5)
	lb.add_enemy("temple_guard", Vector3(178, 3.2, 0), 5.5)
	lb.add_enemy("jungle_drone", Vector3(186, 6.2, 0), 4.5)
	lb.add_platform(190, 6.5, 4.5)
	lb.add_collectible("relic", Vector3(190, 8.0, 0), 2)
	lb.add_exit_portal(Vector3(201, 2.0, 0))
	return {"spawn": Vector3(0, 1.5, 0), "mode": "foot", "objective": "Reach the Sunken Courtyard entrance"}


static func _build_1_2(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(220.0)
	lb.add_floor_segment(-8, 48, 0.0, 6.0, true)
	lb.add_wall(-7, -2, 18)
	lb.add_story_trigger(Vector3(3, 2, 0), Vector3(4, 6, 2), [
		{"speaker": "ARIA (COMMS)", "text": "You're inside the Sunken Courtyard. Watch for ancient laser grids and submerged basins!"}
	], "Unlock the courtyard gates and find the Trailbike")

	lb.add_hazard("laser", Vector3(16, 2.5, 0), Vector3(0.5, 4.6, 1.8), 24.0)
	lb.add_platform(16, 5.8, 4.5)
	lb.add_core_arc(14, 7.0, 3)
	lb.add_enemy("temple_guard", Vector3(28, 1.2, 0), 6.0)
	lb.add_puzzle_gate("gate_1_2a", Vector3(44, 3.0, 0), Vector3(1.2, 6.0, 3.0), Vector3(36, 4.2, 0))
	lb.add_platform(36, 3.2, 4.8)

	# Submerged Courtyard Basin (Foot -> Diving -> Foot)
	lb.add_floor_segment(48, 92, -6.5, 4.0, true)
	lb.add_water(Vector3(70, -2.5, 0), Vector3(44, 7.5, 3.8))
	lb.add_collectible("o2_tank", Vector3(64, -3.5, 0))
	lb.add_collectible("relic", Vector3(72, -5.2, 0), 0)
	lb.add_enemy("sea_jelly", Vector3(78, -2.5, 0), 4.0)
	lb.add_floor_segment(92, 145, 0.0, 6.0, true)
	lb.add_checkpoint(Vector3(96, 1.0, 0))

	# Mid Temple Traps & Upper Relic Vault
	lb.add_moving_platform(Vector3(108, 3.5, 0), Vector3(4.5, 0.7, 2.6), Vector3(0, 4.8, 0), 1.5)
	lb.add_platform(118, 8.2, 5.5)
	lb.add_collectible("relic", Vector3(118, 9.6, 0), 1)
	lb.add_enemy("temple_guard", Vector3(122, 1.2, 0), 6.0)
	lb.add_enemy("jungle_drone", Vector3(134, 4.8, 0), 5.0)
	lb.add_collectible("medkit", Vector3(140, 1.2, 0))

	# Final Courtyard Stretch
	lb.add_checkpoint(Vector3(148, 1.0, 0))
	lb.add_floor_segment(145, 210, 0.0, 6.0, true)
	lb.add_pendulum(Vector3(160, 8.0, 0), 6.2, 2.6, 52.0)
	lb.add_hazard("spikes", Vector3(160, 0.35, 0), Vector3(4.5, 0.7, 2.0))
	lb.add_platform(160, 3.5, 4.5)
	lb.add_puzzle_gate("gate_1_2b", Vector3(194, 3.0, 0), Vector3(1.2, 6.0, 3.0), Vector3(176, 6.5, 0))
	lb.add_platform(176, 5.5, 5.0)
	lb.add_collectible("relic", Vector3(186, 7.5, 0), 2)
	lb.add_platform(186, 6.2, 4.5)
	lb.add_enemy("temple_guard", Vector3(180, 1.2, 0), 5.0)
	lb.add_exit_portal(Vector3(204, 0.0, 0))
	return {"spawn": Vector3(0, 1.5, 0), "mode": "foot", "objective": "Cross the Sunken Courtyard"}


static func _build_1_3(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(270.0)
	lb.add_wall(-10, -2, 18)
	lb.add_story_trigger(Vector3(4, 2, 0), Vector3(5, 6, 2), [
		{"speaker": "KAI (EXPLORER)", "text": "Horizon Trailbike online! The canyon bridge is collapsing behind us — full throttle!"},
		{"speaker": "ARIA (COMMS)", "text": "Use Dash to Nitro-Ram through drones and Jump off canyon ramps!"}
	], "Race the Trailbike across the collapsing canyon")

	# Long high-speed vehicle track with jumps, ramps, enemies, and boosts
	lb.add_floor_segment(-10, 64, 0.0)
	lb.add_core_arc(22, 1.6, 5, 2.5, 2.0)
	lb.add_enemy("temple_guard", Vector3(44, 1.2, 0), 3.0)
	lb.add_hazard("spikes", Vector3(52, 0.35, 0), Vector3(3.5, 0.7, 2.0))
	# Ramp jump 1
	lb.add_floor_segment(72, 124, 1.5)
	lb.add_collectible("relic", Vector3(68, 5.2, 0), 0)
	lb.add_checkpoint(Vector3(76, 2.5, 0))
	lb.add_enemy("jungle_drone", Vector3(95, 4.5, 0), 4.0)
	lb.add_core_arc(104, 3.0, 5, 2.5, 2.2)

	# Ramp jump 2 + upper route
	lb.add_floor_segment(132, 186, 0.0)
	lb.add_platform(142, 4.5, 16.0)
	lb.add_collectible("relic", Vector3(150, 6.2, 0), 1)
	lb.add_hazard("laser", Vector3(166, 2.2, 0), Vector3(0.6, 4.2, 2.0))
	lb.add_collectible("medkit", Vector3(178, 1.2, 0))
	lb.add_checkpoint(Vector3(182, 1.0, 0))

	# Final turbo sprint
	lb.add_floor_segment(194, 260, 2.0)
	lb.add_collectible("relic", Vector3(190, 6.0, 0), 2)
	lb.add_enemy("jungle_drone", Vector3(212, 5.0, 0), 5.0)
	lb.add_enemy("temple_guard", Vector3(228, 3.2, 0), 4.0)
	lb.add_core_arc(234, 3.6, 5, 2.2, 1.8)
	lb.add_exit_portal(Vector3(254, 2.0, 0))
	return {"spawn": Vector3(0, 1.8, 0), "mode": "vehicle_land", "objective": "Escape the Canyon on the Horizon Trailbike"}


static func _build_1_4(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(170.0)
	lb.add_floor_segment(-8, 86, 0.0, 6.0, true)
	lb.add_wall(-7, -2, 18)
	lb.add_story_trigger(Vector3(4, 2, 0), Vector3(5, 6, 2), [
		{"speaker": "KAI (EXPLORER)", "text": "The Temple of the Sun Guardian. The ancient energy signature is radiating right ahead."}
	], "Infiltrate the Sun Temple and defeat the Stone Colossus")

	lb.add_enemy("temple_guard", Vector3(22, 1.2, 0), 4.0)
	lb.add_platform(32, 3.5, 5.0)
	lb.add_collectible("relic", Vector3(32, 4.9, 0), 0)
	lb.add_enemy("jungle_drone", Vector3(48, 4.8, 0), 4.0)
	lb.add_platform(62, 4.2, 5.0)
	lb.add_collectible("relic", Vector3(62, 5.6, 0), 1)
	lb.add_collectible("medkit", Vector3(76, 1.2, 0))
	lb.add_checkpoint(Vector3(82, 1.0, 0))

	# Boss Arena (x = 90..146)
	lb.add_floor_segment(86, 150, 0.0, 6.0, true)
	lb.add_wall(151, -2, 20)
	lb.add_platform(98, 4.2, 5.0)
	lb.add_platform(134, 4.2, 5.0)
	lb.add_collectible("relic", Vector3(116, 8.2, 0), 2)
	lb.add_platform(116, 6.8, 5.5)

	var portal := lb.add_exit_portal(Vector3(144, 0.0, 0), true)
	var boss := lb.add_boss("stone_colossus", Vector3(128, 2.8, 0), Vector3(116, 2.0, 0))
	boss.boss_defeated.connect(func():
		portal.unlock()
		GameState.objective_updated.emit("Stone Colossus defeated! Enter the coastal Diving Bell portal")
		GameState.dialogue_requested.emit([
			{"speaker": "ARIA (COMMS)", "text": "The energy beam points straight down into the ocean trench! Preparing diving gear for Chapter 2."}
		])
	)
	lb.add_story_trigger(Vector3(96, 2, 0), Vector3(4, 8, 2), [
		{"speaker": "STONE COLOSSUS", "text": "INTRUDER... NONE SHALL CLAIM THE SUN CONDUIT!"}
	], "Defeat the Stone Colossus!")
	return {"spawn": Vector3(0, 1.5, 0), "mode": "foot", "objective": "Confront the Stone Colossus"}
