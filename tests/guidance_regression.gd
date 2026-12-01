extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	var cases := [
		["empty_quarter", {"quarter_household_restored":true,"quarter_bridge_solved":true}, "quarter_well_stair", "well stair"],
		["reed_causeway", {"causeway_solved":true}, "causeway_village_gate", "waterworks"],
		["reading_room", {"reading_puzzle_solved":true}, "reading_ledger", "lesson book"],
		["reading_room", {"reading_puzzle_solved":true,"reading_lesson_seen":true}, "reading_return", "village"],
		["waterworks", {"waterworks_solved":true,"waterworks_board_solved":true}, "waterworks_exit", "village gate"],
		["cistern_vault", {"cistern_solved":true}, "cistern_record", "ledger"],
		["cistern_vault", {"cistern_solved":true,"cistern_record_seen":true,"cistern_measure_seen":true,"cistern_measure_solved":true}, "cistern_measure_reward", "drawer"],
		["cistern_vault", {"cistern_measure_reward_seen":true}, "cistern_return", "waterworks"],
		["map_chamber", {"map_route_solved":true}, "map_chamber_exit", "gallery arch"],
		["map_chamber", {"map_route_solved":true,"map_chamber_record_seen":true}, "map_chamber_exit", "gallery arch"],
		["archive", {"archive_puzzle_solved":true,"archive_hidden_ledger_seen":true}, "archive_stair", "map chamber"],
		["highland_refuge", {"refuge_guest_book_seen":true,"refuge_carry_bowl":true}, "refuge_place", "set down"],
		["highland_refuge", {"refuge_guest_book_seen":true,"refuge_set_bowl":true}, "refuge_supply_blanket", "blanket"],
		["gallery", {"gallery_lights_solved":true}, "gallery_stair", "stair"],
		["bell_court", {"bell_court_solved":true}, "bell_door", "refuge"],
		["quiet_garden", {"quiet_garden_song_solved":true}, "garden_return", "orchard"],
		["observatory", {"observatory_orrery_solved":true}, "observatory_signal_plate", "signal plate"],
		["observatory", {"observatory_signals_solved":true,"observatory_orrery_solved":true}, "final_inscription", "medallion"]
	]
	for entry in cases:
		room.phase = entry[0]
		state.story_flags = entry[1].duplicate()
		var hint: String = room.HINT_CATALOG.get_hint(room.phase, 3, state.story_flags, state.journal_entries, state.puzzle_progress)
		check(hint.to_lower().contains(entry[3]), "Completed-stage hint must identify next step: " + room.phase)
		var available := false
		for target in room._get_targets():
			available = available or target.id == entry[2]
		check(available, "Hinted interaction must actually exist: " + entry[2])
	room.phase = "empty_quarter"
	state.story_flags = {"quarter_household_restored":true}
	check(room._initial_status_for_phase().contains("model"), "Resumed village must describe new model stage")
	room.phase = "observatory"
	state.story_flags = {"observatory_chart_seen":true,"observatory_orrery_solved":true}
	check(room._initial_status_for_phase().contains("signal"), "Resumed observatory must describe signals before inscription")
	room.phase = "cistern_vault"
	state.story_flags = {"cistern_measure_seen":true}
	check(room._initial_status_for_phase().contains("vessels"), "Resumed measuring lesson must describe vessels")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("GUIDANCE_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
