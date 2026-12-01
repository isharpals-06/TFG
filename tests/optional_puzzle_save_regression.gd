extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.set_script(load("res://tests/support/save_trace_state.gd"))
	var cases := [
		["quiet_garden", {"reached_orchard":true,"in_quiet_garden":true,"quiet_garden_restored":true,"garden_carving_seen":true}, {"quiet_garden_sequence":2}, "garden_chime_0", "quiet_garden_song_solved", "quiet_garden_song"],
		["reed_causeway", {"reached_orchard":true,"in_causeway":true,"causeway_marks_seen":true}, {"causeway_sequence":6}, "", "causeway_solved", "causeway_crossing_open"],
		["reading_room", {"reached_quarter":true,"in_reading_room":true,"reading_mural_seen":true}, {"reading_tiles":{"west":0,"center":1,"east":1}}, "reading_tile_east", "reading_puzzle_solved", "reading_markers_aligned"],
		["cistern_vault", {"reached_waterworks":true,"in_cistern_vault":true,"cistern_mural_seen":true}, {"cistern_sequence":3}, "cistern_valve_west", "cistern_solved", "cistern_basin_balanced"],
		["cistern_vault", {"reached_waterworks":true,"in_cistern_vault":true,"cistern_record_seen":true,"cistern_measure_seen":true}, {"cistern_measure_state":22}, "cistern_jug_2", "cistern_measure_solved", ""],
		["archive", {"reached_archive":true,"archive_puzzle_solved":true,"archive_mural_seen":true}, {"archive_lenses":{"west":0,"center":1,"east":1}}, "lens_east", "archive_fourth_path_solved", "archive_fourth_path"],
		["empty_quarter", {"reached_quarter":true,"waterworks_bowl_record_seen":true,"archive_last_entry_seen":true,"bell_keeper_names_seen":true,"village_gathering_marks_seen":true}, {"village_gathering_sequence":2}, "village_gathering_bell", "village_gathering_solved", "village_gathering_restored"]
	]
	var completed := 0
	for pass_index in range(cases.size() * 2):
		var entry: Array = cases[pass_index % cases.size()]
		var reduced := pass_index >= cases.size()
		state.start_new_journey()
		state.settings["reduced_motion"] = reduced
		state.story_flags = entry[1].duplicate(true)
		state.story_flags["beth_awake"] = true
		state.puzzle_progress = entry[2].duplicate(true)
		state.journal_entries.assign(["archive_second_image"] if entry[0] == "archive" else [])
		state.local_hint_points = 6
		state.total_hint_points = 20
		state.hint_uses = 4
		state.update_checkpoint(entry[0], Vector2(320,218) if entry[0] == "reed_causeway" else Vector2(320,300))
		state.save_game()
		change_scene_to_file("res://src/scenes/prologue.tscn")
		await scene_changed
		room = current_scene
		check(room.phase == entry[0], "Optional fixture must restore the intended area")
		state.committed_snapshots.clear()
		if entry[0] == "reed_causeway":
			room.traveler.position = Vector2(320,226)
			room._activate_target()
			if not reduced:
				for frame in range(8):
					await process_frame
				check(state.committed_snapshots.is_empty(), "An unfinished hop must leave the old committed landing intact")
			while room.transitioning:
				await process_frame
		else:
			if entry[4] == "cistern_measure_solved":
				room.cistern_pour_source = 0
			await interact(entry[3])
		check(state.story_flags.get(entry[4],false), "Optional final action must solve " + entry[4])
		check(not state.committed_snapshots.is_empty(), "Optional completion must persist")
		for snapshot in state.committed_snapshots:
			var data: Dictionary = JSON.parse_string(snapshot)
			check(data.get("story_flags",{}).get(entry[4],false), "No partial optional completion may be committed")
			check(data.get("local_hint_points",-1) == 0, "Optional completion must commit its local echo reset: " + entry[4])
			check(entry[5].is_empty() or data.get("journal_entries",[]).has(entry[5]), "Optional completion must retain its automatic history: " + entry[4])
			if entry[4] == "cistern_measure_solved":
				check(not data.get("journal_entries",[]).has("cistern_last_water"), "Measuring completion must leave the drawer record for discovery")
		completed += 1
		print("OPTIONAL_SAVE: ", entry[4], " reduced=", reduced, " (", state.committed_snapshots.size(), " snapshots)")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("OPTIONAL_PUZZLE_SAVE_REGRESSION: ", "PASS" if failures == 0 else "FAIL", " (", completed, " completions)")
	quit(0 if failures == 0 else 1)
