extends "res://tests/garden_regression.gd"

func vertical_walk(up: bool, frames: int) -> void:
	Input.action_press("move_left" if up else "move_right")
	Input.action_press("move_up" if up else "move_down")
	for frame in range(frames):
		await physics_frame
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)
	await physics_frame

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "reached_waterworks": true, "waterworks_solved": true, "waterworks_board_solved": true, "in_cistern_vault": true}
	state.update_checkpoint("cistern_vault", Vector2(260, 220))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.position.y >= 282.0, "Old water checkpoint must recover onto floor")
	await vertical_walk(true, 100)
	check(room.traveler.position.y >= 255.0 and room.traveler.position.y < 265.0, "Water between walks must block movement")
	for walkway in [188, 320, 452]:
		room.traveler.position = Vector2(walkway, 282)
		await vertical_walk(true, 185)
		check(room.traveler.position.y < 185.0, "Maintenance walk must reach valve landing")
		await vertical_walk(false, 185)
		check(room.traveler.position.y > 275.0, "Maintenance walk must permit return")
	await interact("cistern_mural", true)
	await interact("cistern_valve_west")
	check(state.puzzle_progress.get("cistern_sequence", 0) == 0, "Wrong first valve must recover safely")
	await interact("cistern_valve_east")
	await interact("cistern_valve_west")
	check(state.load_game(), "Partial cistern save must load")
	check(state.puzzle_progress.get("cistern_sequence", 0) == 2, "Partial valve sequence must persist")
	await interact("cistern_valve_center")
	await interact("cistern_valve_west")
	check(state.story_flags.get("cistern_solved", false), "Valve sequence must solve cistern")
	await interact("cistern_record", true)
	await interact("cistern_return")
	check(room.phase == "waterworks", "Cistern must return to waterworks")
	await interact("waterworks_exit")
	check(room.phase == "empty_quarter", "Optional cistern must preserve village route")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("CISTERN_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
