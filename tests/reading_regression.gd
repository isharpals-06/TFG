extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "in_reading_room": true, "reached_quarter": true, "quarter_household_restored": true}
	state.update_checkpoint("reading_room", Vector2(320, 120))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.global_position.y >= 206.0, "Older checkpoint inside furniture must recover to floor")
	room.traveler.global_position = Vector2(503, 240)
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(120):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.global_position.y >= 201.0, "Feet must stop at furniture boundary")
	check(room.traveler.global_position.y < 210.0, "Traveler must approach furniture closely")
	check(room._nearest_target().get("id", "") == "reading_tile_center", "Study marker must be reachable from floor")
	Input.action_press("move_right")
	Input.action_press("move_down")
	for frame in range(45):
		await physics_frame
	Input.action_release("move_right")
	Input.action_release("move_down")
	check(room.traveler.global_position.y > 220.0, "Traveler must walk away from furniture freely")
	await interact("reading_mural", true)
	for picture in ["crossing", "passage", "bank"]:
		await interact("reading_picture_" + picture, true)
		check(state.journal_entries.has("reading_" + picture), "Drawing must enter journal: " + picture)
	await interact("reading_tile_west")
	check(not state.story_flags.get("reading_puzzle_solved", false), "Partial lesson must remain unsolved")
	check(state.load_game(), "Partial reading-room save must load")
	check(state.puzzle_progress.get("reading_tiles", {}).get("west", -1) == 0, "Partial marker alignment must persist")
	await interact("reading_tile_center")
	await interact("reading_tile_center")
	await interact("reading_tile_east")
	await interact("reading_tile_east")
	check(state.story_flags.get("reading_puzzle_solved", false), "Boat, lantern, reeds must solve lesson")
	await interact("reading_ledger", true)
	check(state.journal_entries.has("reading_lesson"), "Completed lesson must reveal final page")
	await interact("reading_return")
	check(room.phase == "empty_quarter", "Reading-room door must return to village")
	check(state.load_game(), "Completed lesson save must load")
	check(state.journal_entries.has("reading_lesson"), "Final page must survive reload")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("READING_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
