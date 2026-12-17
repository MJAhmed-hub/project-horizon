class_name Chapter4Levels
extends RefCounted
## Chapter 4: The Final Secret (Underground Civilization, Difficult Puzzles, Hover-Bike Escape, Archon Core Boss).


static func build_stage(lb: LevelBuilder, stage_idx: int) -> Dictionary:
	lb.setup_atmosphere(
		Color(0.24, 0.14, 0.36),
		Color(0.05, 0.04, 0.09),
		Color(0.14, 0.08, 0.22),
		0.015,
		Color(0.85, 0.65, 1.0),
		1.25
	)

	match stage_idx:
		12:
			return _build_4_1(lb)
		13:
			return _build_4_2(lb)
		14:
			return _build_4_3(lb)
		_:
			return _build_4_4(lb)


static func _build_4_1(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(230.0)
	lb.add_floor_segment(-8, 56, 0.0)
	lb.add_wall(-7, -2, 18)

	lb.add_story_trigger(Vector3(4, 2, 0), Vector3(4, 6, 2), [
		{"speaker": "KAI (EXPLORER)", "text": "This underground metropolis is powered by pure Horizon Energy... and Sentinel Mechs guard every gate."},
		{"speaker": "ARIA (COMMS)", "text": "Crimson Glints are UNBLOCKABLE — Dodge through them! Drop a Shadow Anchor before dropping down to warp back instantly!"}
	], "Breach the Obsidian Gate with Shadow Anchor & Chakram")

	lb.add_enemy("sentinel_mech", Vector3(26, 1.5, 0), 5.0)
	lb.add_pendulum(Vector3(38, 9.0, 0), 6.5, 2.5, 55.0)
	lb.add_platform(36, 3.8, 5.0)
	lb.add_collectible("relic", Vector3(36, 5.2, 0), 0)
	lb.add_puzzle_gate("gate_4_1a", Vector3(52, 3.0, 0), Vector3(1.2, 6.0, 3.0), Vector3(42, 7.8, 0))
	lb.add_platform(42, 6.2, 5.0)

	# Multi-level puzzle chamber
	lb.add_floor_segment(62, 134, 0.0)
	lb.add_checkpoint(Vector3(65, 1.0, 0))
	lb.add_moving_platform(Vector3(76, 3.2, 0), Vector3(4.5, 0.7, 2.6), Vector3(0, 5.2, 0), 1.6)
	lb.add_hazard("laser", Vector3(88, 2.8, 0), Vector3(0.5, 5.2, 2.0), 26.0)
	lb.add_platform(92, 7.8, 6.0)
	lb.add_collectible("relic", Vector3(92, 9.2, 0), 1)
	lb.add_enemy("sentinel_mech", Vector3(106, 1.5, 0), 6.0)
	lb.add_puzzle_gate("gate_4_1b", Vector3(128, 3.0, 0), Vector3(1.2, 6.0, 3.0), Vector3(114, 7.5, 0))
	lb.add_platform(114, 6.5, 5.0)

	lb.add_checkpoint(Vector3(140, 1.0, 0))
	lb.add_floor_segment(138, 215, 0.0)
	lb.add_hazard("laser", Vector3(156, 2.8, 0), Vector3(0.5, 5.0, 2.0))
	lb.add_platform(156, 6.0, 4.5)
	lb.add_enemy("sentinel_mech", Vector3(174, 1.5, 0), 5.0)
	lb.add_collectible("medkit", Vector3(186, 1.2, 0))
	lb.add_platform(192, 6.8, 4.5)
	lb.add_collectible("relic", Vector3(192, 8.2, 0), 2)
	lb.add_exit_portal(Vector3(208, 0.0, 0))
	return {"spawn": Vector3(0, 1.5, 0), "mode": "foot", "objective": "Solve the Obsidian Gate locks"}


static func _build_4_2(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(270.0)
	lb.add_floor_segment(-8, 86, 0.0)
	lb.add_wall(-7, -2, 18)

	lb.add_story_trigger(Vector3(4, 2, 0), Vector3(4, 6, 2), [
		{"speaker": "ARIA (COMMS)", "text": "The Clockwork Core is destabilizing! Open the inner vault and grab the Hover-Bike!"}
	], "Unlock the Core Vault and escape by Hover-Bike")

	lb.add_moving_platform(Vector3(24, 3.0, 0), Vector3(4.2, 0.7, 2.6), Vector3(6.0, 2.5, 0), 1.8)
	lb.add_platform(40, 6.5, 5.5)
	lb.add_collectible("relic", Vector3(40, 7.9, 0), 0)
	lb.add_enemy("sentinel_mech", Vector3(52, 1.5, 0), 5.0)
	lb.add_puzzle_gate("gate_4_2", Vector3(72, 3.0, 0), Vector3(1.2, 6.0, 3.0), Vector3(60, 7.2, 0))
	lb.add_platform(60, 6.2, 5.0)

	# Mount Hover-Bike (Land Vehicle Mode) for high-speed core escape
	lb.add_checkpoint(Vector3(78, 1.0, 0))
	lb.add_vehicle_dock("vehicle_land", Vector3(82, 1.2, 0))

	lb.add_floor_segment(86, 152, 0.0)
	lb.add_hazard("laser", Vector3(106, 2.4, 0), Vector3(0.6, 4.5, 2.0))
	lb.add_core_arc(114, 2.0, 5, 2.5, 2.2)
	lb.add_enemy("sentinel_mech", Vector3(134, 1.5, 0), 4.0)
	lb.add_collectible("relic", Vector3(158, 5.5, 0), 1)

	lb.add_floor_segment(162, 248, 1.5)
	lb.add_checkpoint(Vector3(166, 2.5, 0))
	lb.add_collectible("medkit", Vector3(174, 2.5, 0))
	lb.add_hazard("spikes", Vector3(190, 1.85, 0), Vector3(4.5, 0.7, 2.0))
	lb.add_enemy("jungle_drone", Vector3(208, 5.2, 0), 5.0)
	lb.add_collectible("relic", Vector3(222, 6.5, 0), 2)
	lb.add_platform(222, 5.0, 6.0)
	lb.add_exit_portal(Vector3(242, 1.5, 0))
	return {"spawn": Vector3(0, 1.5, 0), "mode": "foot", "objective": "Reach the Hover-Bike and escape the Clockwork Core"}


static func _build_4_3(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(220.0)
	lb.add_floor_segment(-10, 130, -8.5, 4.0)
	lb.add_floor_segment(-10, 130, 13.5, 4.0)
	lb.add_water(Vector3(60, 2.5, 0), Vector3(140, 22.0, 4.0))
	lb.add_wall(-9, -8.5, 13.5)

	lb.add_story_trigger(Vector3(4, 0, 0), Vector3(5, 10, 2), [
		{"speaker": "KAI (EXPLORER)", "text": "A flooded prime conduit beneath the city. Diving through to the Hall of Echoes!"}
	], "Swim the flooded conduit and ascend the Prime Vault")

	lb.add_collectible("o2_tank", Vector3(26, 0.0, 0))
	lb.add_enemy("abyss_shark", Vector3(44, 0.0, 0), 6.0)
	lb.add_hazard("electric", Vector3(64, -3.0, 0), Vector3(4.0, 4.0, 2.0))
	lb.add_collectible("relic", Vector3(64, 6.0, 0), 0)
	lb.add_collectible("o2_tank", Vector3(84, -1.0, 0))
	lb.add_puzzle_gate("gate_4_3", Vector3(114, 2.0, 0), Vector3(1.5, 20.0, 3.0), Vector3(98, 6.5, 0))
	lb.add_collectible("relic", Vector3(104, -5.0, 0), 1)

	# Surface onto Foot Ascent Gauntlet
	lb.add_floor_segment(130, 212, 0.0)
	lb.add_checkpoint(Vector3(136, 1.0, 0))
	lb.add_collectible("medkit", Vector3(142, 1.2, 0))
	lb.add_enemy("sentinel_mech", Vector3(158, 1.5, 0), 5.0)
	lb.add_moving_platform(Vector3(174, 3.2, 0), Vector3(4.5, 0.7, 2.6), Vector3(0, 5.5, 0), 1.7)
	lb.add_collectible("relic", Vector3(184, 8.8, 0), 2)
	lb.add_platform(184, 7.4, 5.0)
	lb.add_enemy("sentinel_mech", Vector3(196, 1.5, 0), 4.0)
	lb.add_exit_portal(Vector3(206, 0.0, 0))
	return {"spawn": Vector3(0, 0.0, 0), "mode": "foot", "objective": "Cross the Hall of Echoes"}


static func _build_4_4(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(180.0)
	lb.add_floor_segment(-8, 160, 0.0)
	lb.add_wall(-7, -2, 20)
	lb.add_wall(156, -2, 20)

	lb.add_story_trigger(Vector3(4, 2, 0), Vector3(5, 6, 2), [
		{"speaker": "ARIA (COMMS)", "text": "The Heart of the Horizon! The truth behind the island, the ocean ruins, and the sky armada lies inside!"}
	], "Enter the Heart of the Horizon and confront the Archon")

	lb.add_enemy("sentinel_mech", Vector3(28, 1.5, 0), 5.0)
	lb.add_collectible("relic", Vector3(42, 5.5, 0), 0)
	lb.add_platform(42, 4.2, 5.0)
	lb.add_collectible("medkit", Vector3(68, 1.2, 0))
	lb.add_checkpoint(Vector3(78, 1.0, 0))

	# Final Boss Arena (x = 82..152)
	lb.add_platform(94, 4.2, 5.0)
	lb.add_platform(138, 4.2, 5.0)
	lb.add_platform(116, 7.4, 5.5)
	lb.add_collectible("relic", Vector3(94, 5.6, 0), 1)
	lb.add_collectible("relic", Vector3(116, 8.8, 0), 2)

	var portal := lb.add_exit_portal(Vector3(148, 0.0, 0), true)
	var boss := lb.add_boss("archon_core", Vector3(128, 3.0, 0), Vector3(116, 2.5, 0))
	boss.boss_defeated.connect(func():
		portal.unlock()
		GameState.objective_updated.emit("The Horizon Core is harmonized! Step into the Revelation Portal!")
		GameState.dialogue_requested.emit([
			{"speaker": "ARCHON ECHO", "text": "You have proven worthy, Explorer. The Horizon Core was built to unite land, sea, and sky — not divide them."},
			{"speaker": "KAI (EXPLORER)", "text": "The ancient beacon is stabilized. Time to bring this discovery home!"}
		])
	)
	lb.add_story_trigger(Vector3(90, 2, 0), Vector3(4, 10, 2), [
		{"speaker": "ARCHON WARDEN", "text": "AT LAST, AN EXPLORER REACHES THE PRIME NEXUS. PROVE YOUR RESOLVE AGAINST THE HORIZON CORE!"}
	], "Defeat the Archon Warden & Horizon Core!")
	return {"spawn": Vector3(0, 1.5, 0), "mode": "foot", "objective": "Confront the Archon of the Horizon Core"}
