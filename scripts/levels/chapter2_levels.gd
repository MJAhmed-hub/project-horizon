class_name Chapter2Levels
extends RefCounted
## Chapter 2: Beneath the Waves (Underwater Diving, Oxygen Management, Nautilus-IV Submarine, Leviathan Kraken).


static func build_stage(lb: LevelBuilder, stage_idx: int) -> Dictionary:
	lb.setup_atmosphere(
		Color(0.10, 0.36, 0.56),
		Color(0.03, 0.11, 0.22),
		Color(0.05, 0.20, 0.34),
		0.018,
		Color(0.55, 0.85, 1.0),
		1.1
	)

	match stage_idx:
		4:
			return _build_2_1(lb)
		5:
			return _build_2_2(lb)
		6:
			return _build_2_3(lb)
		_:
			return _build_2_4(lb)


static func _build_2_1(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(210.0)
	lb.add_floor_segment(-10, 215, -8.0, 4.0)
	lb.add_floor_segment(-10, 215, 14.0, 4.0) # Ceiling rock
	lb.add_wall(-9, -8, 14)

	lb.add_story_trigger(Vector3(4, 0, 0), Vector3(5, 10, 2), [
		{"speaker": "ARIA (COMMS)", "text": "Welcome to the Coral Trench. Monitor your Oxygen meter — collect O2 canisters to refill!"},
		{"speaker": "KAI (EXPLORER)", "text": "Harpoon launcher and dive-blade ready. Let's trace the submerged beacon."}
	], "Navigate the Coral Trench and watch your Oxygen")

	lb.add_core_arc(18, 0.5, 4)
	lb.add_collectible("o2_tank", Vector3(32, -2.0, 0))
	lb.add_enemy("sea_jelly", Vector3(44, 0.0, 0), 4.5)
	lb.add_hazard("mine", Vector3(58, -1.5, 0), Vector3(1.6, 1.6, 1.6))
	lb.add_collectible("relic", Vector3(62, 6.5, 0), 0)

	lb.add_checkpoint(Vector3(80, -4.0, 0))
	lb.add_collectible("o2_tank", Vector3(84, -2.0, 0))
	lb.add_enemy("abyss_shark", Vector3(105, -1.0, 0), 7.0)
	lb.add_hazard("electric", Vector3(122, -4.5, 0), Vector3(4.5, 2.2, 2.2))
	lb.add_collectible("relic", Vector3(122, 4.5, 0), 1)

	lb.add_checkpoint(Vector3(145, -4.0, 0))
	lb.add_collectible("o2_tank", Vector3(148, -1.0, 0))
	lb.add_collectible("medkit", Vector3(154, -4.0, 0))
	lb.add_enemy("sea_jelly", Vector3(168, 2.0, 0), 4.0)
	lb.add_enemy("abyss_shark", Vector3(182, -2.0, 0), 6.0)
	lb.add_collectible("relic", Vector3(190, 5.5, 0), 2)
	lb.add_exit_portal(Vector3(204, -5.5, 0))
	return {"spawn": Vector3(0, 0.0, 0), "mode": "diving", "objective": "Swim through the Coral Trench"}


static func _build_2_2(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(220.0)
	lb.add_floor_segment(-10, 225, -9.0, 4.0, true)
	lb.add_floor_segment(-10, 225, 13.0, 4.0, true)
	lb.add_wall(-9, -9, 13)
	lb.add_story_trigger(Vector3(4, 0, 0), Vector3(5, 10, 2), [
		{"speaker": "KAI (EXPLORER)", "text": "It's pitch dark in these bioluminescent caves. Good thing the suit headlamp is active."}
	], "Unlock the pressure gates in the Bioluminescent Caves")

	lb.add_collectible("o2_tank", Vector3(24, 1.0, 0))
	lb.add_enemy("sea_jelly", Vector3(36, 2.0, 0), 5.0)
	lb.add_puzzle_gate("gate_2_2a", Vector3(68, 2.0, 0), Vector3(1.5, 20.0, 3.0), Vector3(52, 6.2, 0))
	lb.add_platform(52, 5.0, 5.0)
	lb.add_collectible("relic", Vector3(58, -5.5, 0), 0)

	lb.add_checkpoint(Vector3(82, -5.0, 0))
	lb.add_collectible("o2_tank", Vector3(86, -1.0, 0))
	lb.add_hazard("mine", Vector3(104, 2.5, 0), Vector3(1.8, 1.8, 1.8))
	lb.add_hazard("mine", Vector3(114, -2.5, 0), Vector3(1.8, 1.8, 1.8))
	lb.add_enemy("abyss_shark", Vector3(128, 0.0, 0), 7.5)
	lb.add_collectible("relic", Vector3(134, 7.0, 0), 1)

	lb.add_checkpoint(Vector3(152, -5.0, 0))
	lb.add_collectible("o2_tank", Vector3(156, 0.0, 0))
	lb.add_collectible("medkit", Vector3(162, -4.5, 0))
	lb.add_puzzle_gate("gate_2_2b", Vector3(198, 2.0, 0), Vector3(1.5, 20.0, 3.0), Vector3(182, -5.8, 0))
	lb.add_enemy("abyss_shark", Vector3(186, 3.0, 0), 6.0)
	lb.add_collectible("relic", Vector3(192, 6.5, 0), 2)
	lb.add_exit_portal(Vector3(212, -5.5, 0))
	return {"spawn": Vector3(0, 0.0, 0), "mode": "diving", "objective": "Reach the Submarine Dock"}


static func _build_2_3(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(260.0)
	lb.add_floor_segment(-10, 265, -9.5, 4.0)
	lb.add_floor_segment(-10, 265, 14.5, 4.0)
	lb.add_wall(-9, -9.5, 14.5)
	lb.add_story_trigger(Vector3(4, 0, 0), Vector3(5, 10, 2), [
		{"speaker": "ARIA (COMMS)", "text": "Nautilus-IV Submarine online! Fire Torpedoes with Shoot and trigger Sonar Pulse with Attack to detonate hidden mines!"}
	], "Pilot the Nautilus-IV through the Deep Sea Patrol")

	lb.add_core_arc(24, 2.0, 5, 2.5, 1.5)
	lb.add_hazard("mine", Vector3(44, 2.0, 0), Vector3(2.0, 2.0, 2.0))
	lb.add_hazard("mine", Vector3(52, -2.0, 0), Vector3(2.0, 2.0, 2.0))
	lb.add_enemy("abyss_shark", Vector3(72, 1.0, 0), 8.0)
	lb.add_collectible("relic", Vector3(84, 8.0, 0), 0)

	lb.add_checkpoint(Vector3(98, -4.0, 0))
	lb.add_enemy("sea_jelly", Vector3(118, 3.0, 0), 5.0)
	lb.add_enemy("sea_jelly", Vector3(128, -3.0, 0), 5.0)
	lb.add_hazard("electric", Vector3(148, 5.0, 0), Vector3(5.0, 3.0, 2.2))
	lb.add_collectible("relic", Vector3(150, -5.5, 0), 1)
	lb.add_collectible("medkit", Vector3(166, 0.0, 0))

	lb.add_checkpoint(Vector3(178, -4.0, 0))
	lb.add_enemy("abyss_shark", Vector3(198, 2.5, 0), 7.5)
	lb.add_enemy("abyss_shark", Vector3(218, -2.5, 0), 7.5)
	lb.add_hazard("mine", Vector3(234, 0.0, 0), Vector3(2.2, 2.2, 2.2))
	lb.add_collectible("relic", Vector3(240, 7.5, 0), 2)
	lb.add_exit_portal(Vector3(254, -4.0, 0))
	return {"spawn": Vector3(0, 0.0, 0), "mode": "submarine", "objective": "Navigate the Abyssal Trench in the Nautilus-IV"}


static func _build_2_4(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(180.0)
	lb.add_floor_segment(-10, 180, -9.0, 4.0, true)
	lb.add_floor_segment(-10, 180, 15.0, 4.0, true)
	lb.add_wall(-9, -9, 15)
	lb.add_wall(176, -9, 15)
	lb.add_story_trigger(Vector3(4, 0, 0), Vector3(5, 10, 2), [
		{"speaker": "KAI (EXPLORER)", "text": "The Abyssal Citadel! Something massive is coiled around the Skyward Conduit."}
	], "Breach the Abyssal Citadel and defeat the Leviathan Kraken")

	lb.add_enemy("abyss_shark", Vector3(30, 1.0, 0), 6.0)
	lb.add_hazard("mine", Vector3(48, 3.0, 0), Vector3(2.0, 2.0, 2.0))
	lb.add_collectible("relic", Vector3(54, 8.0, 0), 0)
	lb.add_enemy("sea_jelly", Vector3(70, -2.0, 0), 5.0)
	lb.add_collectible("medkit", Vector3(84, 0.0, 0))
	lb.add_checkpoint(Vector3(90, -4.0, 0))
	lb.add_collectible("relic", Vector3(102, 8.5, 0), 1)
	lb.add_collectible("relic", Vector3(144, 8.5, 0), 2)

	var portal := lb.add_exit_portal(Vector3(168, -4.0, 0), true)
	var boss := lb.add_boss("leviathan_kraken", Vector3(142, 2.0, 0), Vector3(128, 1.5, 0))
	boss.boss_defeated.connect(func():
		portal.unlock()
		GameState.objective_updated.emit("Leviathan Kraken defeated! Surface via the Skyward Launch Tube!")
		GameState.dialogue_requested.emit([
			{"speaker": "ARIA (COMMS)", "text": "The underwater conduit just launched an atmospheric beacon skyward! Prepping Horizon Striker aircraft for Chapter 3."}
		])
	)
	lb.add_story_trigger(Vector3(104, 1, 0), Vector3(4, 12, 2), [
		{"speaker": "ARIA (COMMS)", "text": "Massive bio-signature ahead — it's the Leviathan Kraken! Torpedoes and Sonar ready!"}
	], "Defeat the Leviathan Kraken!")
	return {"spawn": Vector3(0, 0.0, 0), "mode": "submarine", "objective": "Defeat the Leviathan Kraken"}
