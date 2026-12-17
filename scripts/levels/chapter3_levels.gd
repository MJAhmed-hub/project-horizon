class_name Chapter3Levels
extends RefCounted
## Chapter 3: Into the Sky (Flying Adventure — Horizon Striker Aircraft, Mountain Passage, Floating Bastion, Sky Dreadnought).


static func build_stage(lb: LevelBuilder, stage_idx: int) -> Dictionary:
	lb.setup_atmosphere(
		Color(0.45, 0.72, 0.98),
		Color(0.16, 0.34, 0.62),
		Color(0.55, 0.74, 0.92),
		0.008,
		Color(1.0, 0.96, 0.88),
		1.55
	)

	match stage_idx:
		8:
			return _build_3_1(lb)
		9:
			return _build_3_2(lb)
		10:
			return _build_3_3(lb)
		_:
			return _build_3_4(lb)


static func _build_3_1(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(280.0)
	lb.add_floor_segment(-10, 290, -12.0, 3.0)
	lb.add_floor_segment(-10, 290, 14.0, 3.0)
	lb.add_wall(-9, -12, 14)

	lb.add_story_trigger(Vector3(4, 0, 0), Vector3(6, 14, 2), [
		{"speaker": "KAI (EXPLORER)", "text": "Horizon Striker airborne! Entering the upper cloud layer."},
		{"speaker": "ARIA (COMMS)", "text": "Hold Attack for Twin Lasers, Shoot for Heavy Missiles, and Dash to Barrel-Roll through enemy fire!"}
	], "Break through the aerial defense perimeter")

	lb.add_core_arc(28, 2.0, 5, 2.5, 1.5)
	lb.add_enemy("sky_interceptor", Vector3(54, 3.0, 0), 6.0)
	lb.add_enemy("sky_interceptor", Vector3(72, -3.0, 0), 6.0)
	lb.add_collectible("relic", Vector3(84, 7.5, 0), 0)

	lb.add_checkpoint(Vector3(98, 0.0, 0))
	lb.add_block(Vector3(122, -6.5, 0), Vector3(8.0, 9.0, 3.4), true)
	lb.add_enemy("sky_turret", Vector3(122, -1.2, 0), 0.0)
	lb.add_block(Vector3(148, 7.5, 0), Vector3(8.0, 9.0, 3.4), true)
	lb.add_collectible("relic", Vector3(148, 0.5, 0), 1)
	lb.add_collectible("medkit", Vector3(168, 2.0, 0))

	lb.add_checkpoint(Vector3(180, 0.0, 0))
	lb.add_enemy("sky_interceptor", Vector3(204, 4.0, 0), 6.0)
	lb.add_enemy("sky_interceptor", Vector3(224, -2.0, 0), 6.0)
	lb.add_hazard("laser", Vector3(242, 0.0, 0), Vector3(0.7, 9.0, 2.0))
	lb.add_collectible("relic", Vector3(256, 8.0, 0), 2)
	lb.add_exit_portal(Vector3(276, 0.0, 0))
	return {"spawn": Vector3(0, 1.0, 0), "mode": "aircraft", "objective": "Fly through Cloudbreak Ascent"}


static func _build_3_2(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(290.0)
	lb.add_floor_segment(-10, 300, -12.5, 3.0, true)
	lb.add_floor_segment(-10, 300, 14.5, 3.0, true)
	lb.add_wall(-9, -12.5, 14.5)

	lb.add_story_trigger(Vector3(4, 0, 0), Vector3(6, 14, 2), [
		{"speaker": "ARIA (COMMS)", "text": "Entering Tempest Ridge — a treacherous mountain passage! Watch for rock spires and storm lightning!"}
	], "Thread the Tempest Ridge mountain passage")

	# Mountain spire slalom
	lb.add_block(Vector3(38, -7.5, 0), Vector3(6.0, 9.0, 3.4), true)
	lb.add_block(Vector3(62, 8.5, 0), Vector3(6.0, 10.0, 3.4), true)
	lb.add_collectible("relic", Vector3(62, -4.5, 0), 0)
	lb.add_enemy("sky_interceptor", Vector3(84, 2.0, 0), 5.0)
	lb.add_hazard("electric", Vector3(104, 0.0, 0), Vector3(2.2, 8.5, 2.0))

	lb.add_checkpoint(Vector3(118, 0.0, 0))
	lb.add_block(Vector3(142, -7.0, 0), Vector3(7.0, 10.0, 3.4), true)
	lb.add_enemy("sky_turret", Vector3(142, -1.2, 0), 0.0)
	lb.add_collectible("medkit", Vector3(162, 3.0, 0))
	lb.add_block(Vector3(178, 8.0, 0), Vector3(7.0, 10.0, 3.4), true)
	lb.add_collectible("relic", Vector3(178, -4.5, 0), 1)

	lb.add_checkpoint(Vector3(198, 0.0, 0))
	lb.add_enemy("sky_interceptor", Vector3(218, 4.0, 0), 6.0)
	lb.add_enemy("sky_interceptor", Vector3(238, -3.5, 0), 6.0)
	lb.add_hazard("electric", Vector3(256, 3.5, 0), Vector3(2.2, 7.5, 2.0))
	lb.add_collectible("relic", Vector3(268, 7.5, 0), 2)
	lb.add_exit_portal(Vector3(284, 0.0, 0))
	return {"spawn": Vector3(0, 0.5, 0), "mode": "aircraft", "objective": "Survive Tempest Ridge"}


static func _build_3_3(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(220.0)
	lb.add_floor_segment(-8, 52, 0.0)
	lb.add_wall(-7, -2, 18)

	lb.add_story_trigger(Vector3(3, 2, 0), Vector3(4, 6, 2), [
		{"speaker": "KAI (EXPLORER)", "text": "Touchdown on the Floating Bastion deck! Time to sabotage the Sky Armada's shield generators."}
	], "Disable the Bastion shield gates on foot")

	lb.add_enemy("sky_turret", Vector3(22, 0.7, 0), 0.0)
	lb.add_platform(30, 3.8, 5.5)
	lb.add_collectible("relic", Vector3(30, 5.2, 0), 0)
	lb.add_puzzle_gate("gate_3_3a", Vector3(48, 3.0, 0), Vector3(1.2, 6.0, 3.0), Vector3(38, 6.8, 0))
	lb.add_platform(38, 5.8, 5.0)

	# Airship Gap Crossing
	lb.add_moving_platform(Vector3(58, 1.5, 0), Vector3(4.5, 0.7, 2.8), Vector3(8.5, 1.5, 0), 1.5)
	lb.add_floor_segment(74, 134, 1.0)
	lb.add_checkpoint(Vector3(78, 2.0, 0))
	lb.add_enemy("temple_guard", Vector3(92, 2.2, 0), 5.0)
	lb.add_enemy("sky_interceptor", Vector3(106, 6.2, 0), 5.0)
	lb.add_hazard("laser", Vector3(114, 3.5, 0), Vector3(0.5, 4.5, 2.0))
	lb.add_platform(114, 6.8, 4.5)
	lb.add_collectible("relic", Vector3(114, 8.2, 0), 1)
	lb.add_collectible("medkit", Vector3(128, 2.2, 0))

	lb.add_checkpoint(Vector3(140, 2.0, 0))
	lb.add_floor_segment(138, 208, 1.0)
	lb.add_enemy("sky_turret", Vector3(156, 1.7, 0), 0.0)
	lb.add_puzzle_gate("gate_3_3b", Vector3(192, 4.0, 0), Vector3(1.2, 6.0, 3.0), Vector3(174, 7.2, 0))
	lb.add_platform(174, 6.2, 5.0)
	lb.add_collectible("relic", Vector3(184, 7.8, 0), 2)
	lb.add_platform(184, 6.4, 4.5)
	lb.add_exit_portal(Vector3(202, 1.0, 0))
	return {"spawn": Vector3(0, 1.5, 0), "mode": "foot", "objective": "Sabotage the Floating Bastion"}


static func _build_3_4(lb: LevelBuilder) -> Dictionary:
	lb.add_parallax_backdrop(200.0)
	lb.add_floor_segment(-10, 195, -11.5, 3.0)
	lb.add_floor_segment(-10, 195, 14.5, 3.0)
	lb.add_wall(-9, -11.5, 14.5)
	lb.add_wall(190, -11.5, 14.5)

	lb.add_story_trigger(Vector3(4, 0, 0), Vector3(6, 14, 2), [
		{"speaker": "ARIA (COMMS)", "text": "Approaching the Eye of the Storm! The Sky Dreadnought flagship is dead ahead!"}
	], "Destroy the Sky Dreadnought")

	lb.add_enemy("sky_interceptor", Vector3(38, 3.0, 0), 5.0)
	lb.add_collectible("relic", Vector3(54, 8.0, 0), 0)
	lb.add_collectible("medkit", Vector3(72, 0.0, 0))
	lb.add_checkpoint(Vector3(88, 0.0, 0))
	lb.add_collectible("relic", Vector3(110, 8.5, 0), 1)
	lb.add_collectible("relic", Vector3(154, -6.5, 0), 2)

	var portal := lb.add_exit_portal(Vector3(180, 0.0, 0), true)
	var boss := lb.add_boss("sky_dreadnought", Vector3(150, 2.0, 0), Vector3(136, 1.0, 0))
	boss.boss_defeated.connect(func():
		portal.unlock()
		GameState.objective_updated.emit("Sky Dreadnought destroyed! Descend into the Volcanic Caldera Gate!")
		GameState.dialogue_requested.emit([
			{"speaker": "KAI (EXPLORER)", "text": "The flagship is going down! Look below the clouds — an ancient underground city beneath the caldera!"}
		])
	)
	lb.add_story_trigger(Vector3(106, 0, 0), Vector3(4, 14, 2), [
		{"speaker": "SKY DREADNOUGHT AI", "text": "AIRSPACE VIOLATION DETECTED. INITIATING FULL PLASMA BROADSIDE."}
	], "Defeat the Sky Dreadnought!")
	return {"spawn": Vector3(0, 0.5, 0), "mode": "aircraft", "objective": "Confront the Sky Dreadnought"}
