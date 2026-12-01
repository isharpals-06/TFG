extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "reached_archive": true}
	state.update_checkpoint("archive", Vector2(320, 220))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.position.y >= 280.0, "Older pool checkpoint must recover to floor")
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(100):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.position.y >= 251.0 and room.traveler.position.y < 260.0, "Archive pool must stop walking at its rim")
	for target in room._get_targets():
		check(not Geometry2D.is_point_in_polygon(target.position, room.ROOM_GEOMETRY.get_polygons("archive")[0]), "Archive target must remain on shore: " + target.id)
	await interact("archive_mural", true)
	for record in ["morning", "water", "evening"]:
		await interact("archive_record_" + record, true)
		check(state.journal_entries.has("archive_bearing_" + record), "Record must enter journal: " + record)
	await interact("lens_west")
	await interact("lens_center")
	check(state.load_game(), "Partial Archive save must load")
	check(state.puzzle_progress.get("archive_lenses", {}).get("center", 0) == 1, "Partial lens orientation must persist")
	await interact("lens_center")
	for turn in range(3):
		await interact("lens_east")
	check(state.story_flags.get("archive_puzzle_solved", false), "Daily duties must align main lenses")
	# The second image unlocks the older alignment after the main stair opens.
	state.record_clue("archive_second_image")
	for side in ["west", "center", "east"]:
		for turn in range(3):
			await interact("lens_" + side)
	check(state.story_flags.get("archive_fourth_path_solved", false), "Older quarter-turn path must remain solvable")
	await interact("archive_hidden_ledger", true)
	await interact("archive_stair")
	check(room.phase == "map_chamber", "Optional alignment must preserve onward stair")
	check(state.load_game(), "Completed Archive save must load")
	check(state.journal_entries.has("archive_hidden_register"), "Optional keeper record must persist")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("ARCHIVE_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
