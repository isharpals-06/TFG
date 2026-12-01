extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "reached_observatory": true}
	state.update_checkpoint("observatory", Vector2(320, 120))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.position.y >= 245.0, "Old altar checkpoint must recover onto terrace")
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(100):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.position.y >= 203.0 and room.traveler.position.y < 215.0, "Altar must block walking through stone")
	for target in room._get_targets():
		for outline in room.ROOM_GEOMETRY.get_polygons("observatory"):
			check(not Geometry2D.is_point_in_polygon(target.position, outline), "Observatory target must stay on terrace: " + target.id)
	for sight in ["sunset", "storm", "dawn"]:
		await interact("observatory_" + sight, true)
	await interact("observatory_chart", true)
	for turn in range(3):
		await interact("observatory_arm_west")
	await interact("observatory_arm_east")
	check(state.story_flags.get("observatory_orrery_solved", false), "Astrolabe must remain solvable from terrace")
	await interact("observatory_weather_drawer", true)
	await interact("observatory_signal_plate", true)
	for lamp in [1, 2, 3]:
		await interact("observatory_signal_" + str(lamp))
	check(state.story_flags.get("observatory_signals_solved", false), "Signal lanterns must restore inscription access")
	room.traveler.position = Vector2(320, 260)
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(45):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room._nearest_target().get("id", "") == "final_inscription", "Final inscription must be approachable by walking")
	state.save_game()
	check(state.load_game(), "Observatory save must load")
	check(state.story_flags.get("observatory_orrery_solved", false), "Astrolabe alignment must persist")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("OBSERVATORY_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
