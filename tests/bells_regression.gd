extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	for hints in [0, 8]:
		state.start_new_journey()
		state.hint_uses = hints
		state.story_flags = {"beth_awake": true, "reached_gallery": true}
		state.update_checkpoint("gallery", Vector2(320, 248))
		change_scene_to_file("res://src/scenes/prologue.tscn")
		await scene_changed
		room = current_scene
		await room._enter_bell_court()
		check(state.story_flags.get("bell_echo_variant", false) == (hints >= 8), "Prior hints must select the correct bell variant")
		state.update_checkpoint("bell_court", Vector2(320, 100))
		state.save_game()
		reload_current_scene()
		await scene_changed
		room = current_scene
		check(room.traveler.position.y >= 310.0, "Old bell-wall checkpoint must recover onto paving")
		room.traveler.position = Vector2(320, 240)
		Input.action_press("move_left")
		Input.action_press("move_up")
		for frame in range(100):
			await physics_frame
		Input.action_release("move_left")
		Input.action_release("move_up")
		await physics_frame
		check(room.traveler.position.y >= 193.0 and room.traveler.position.y < 205.0, "Rear wall must stop walking")
		for target in room._get_targets():
			for outline in room.ROOM_GEOMETRY.get_polygons("bell_court"):
				check(not Geometry2D.is_point_in_polygon(target.position, outline), "Bell target must be on paving: " + target.id)
		await interact("bell_mural", true)
		await interact("bell_bench", true)
		await interact("bell_keeper_names", true)
		await interact("court_bell_2")
		check(room._bell_pull_time > 0.0, "Normal motion must give a brief visible rope-pull response")
		for frame in range(40):
			await process_frame
		check(room._bell_pull_time == 0.0, "Bell pull response must settle without a continuing animation")
		state.settings["reduced_motion"] = true
		await interact("court_bell_2")
		check(room._bell_pull_time == 0.0, "Reduced motion must keep bell pulls still")
		state.settings["reduced_motion"] = false
		check(state.puzzle_progress.get("bell_sequence", 0) == 0, "Wrong first bell must reset safely")
		await interact("court_bell_0")
		await interact("court_bell_1")
		check(state.load_game(), "Partial bell save must load")
		check(state.puzzle_progress.get("bell_sequence", 0) == 2, "Partial bell sequence must persist")
		await interact("court_bell_2")
		await interact("court_bell_3")
		check(state.story_flags.get("bell_court_solved", false) == (hints < 8), "Echo variant must require its fifth note")
		if hints >= 8:
			await interact("court_bell_1")
		check(state.story_flags.get("bell_court_solved", false), "Both bell variants must be completable")
		await interact("bell_door")
		check(room.phase == "highland_refuge", "Bell door must lead to refuge")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("BELLS_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
