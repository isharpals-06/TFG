extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "in_reading_room": true, "reached_quarter": true, "quarter_household_restored": true}
	state.update_checkpoint("reading_room", Vector2(320, 284))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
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
