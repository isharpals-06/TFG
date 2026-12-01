extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	# Load after autoload registration; RunState references the Soundscape singleton.
	state.set_script(load("res://tests/support/save_trace_state.gd"))
	var cases := [
		["crossing", "ruins", "_cross_into_world", {"medallion_found":true}, ""],
		["ruins", "orchard", "_enter_orchard", {"crossed_into_world":true,"first_gate_open":true}, ""],
		["orchard", "quiet_garden", "_enter_quiet_garden", {"reached_orchard":true,"orchard_water_restored":true,"quiet_garden_restored":true}, ""],
		["quiet_garden", "orchard", "_return_to_orchard", {"reached_orchard":true,"in_quiet_garden":true,"quiet_garden_restored":true}, ""],
		["orchard", "reed_causeway", "_enter_causeway", {"reached_orchard":true,"orchard_water_restored":true}, ""],
		["reed_causeway", "orchard", "_return_to_orchard", {"reached_orchard":true,"in_causeway":true}, ""],
		["orchard", "waterworks", "_enter_waterworks", {"reached_orchard":true,"orchard_water_restored":true}, ""],
		["reed_causeway", "waterworks", "_enter_waterworks", {"reached_orchard":true,"in_causeway":true,"causeway_solved":true}, "", [true]],
		["empty_quarter", "waterworks", "_enter_waterworks", {"reached_quarter":true,"reached_waterworks":true,"waterworks_board_solved":true}, "", [false,true]],
		["waterworks", "cistern_vault", "_enter_cistern_vault", {"reached_waterworks":true,"waterworks_solved":true}, ""],
		["cistern_vault", "waterworks", "_return_to_waterworks", {"reached_waterworks":true,"in_cistern_vault":true}, ""],
		["waterworks", "empty_quarter", "_enter_empty_quarter", {"reached_waterworks":true,"waterworks_board_solved":true}, ""],
		["empty_quarter", "reading_room", "_enter_reading_room", {"reached_quarter":true,"quarter_household_restored":true}, ""],
		["reading_room", "empty_quarter", "_enter_empty_quarter", {"reached_quarter":true,"in_reading_room":true}, ""],
		["empty_quarter", "archive", "_enter_archive", {"reached_quarter":true,"quarter_household_restored":true,"quarter_bridge_solved":true}, ""],
		["archive", "empty_quarter", "_enter_empty_quarter", {"reached_archive":true,"reached_quarter":true,"archive_puzzle_solved":true}, ""],
		["archive", "map_chamber", "_enter_map_chamber", {"reached_archive":true,"archive_puzzle_solved":true}, ""],
		["map_chamber", "archive", "_return_to_archive", {"reached_archive":true,"in_map_chamber":true}, ""],
		["map_chamber", "gallery", "_enter_gallery", {"reached_archive":true,"in_map_chamber":true,"map_route_solved":true}, ""],
		["gallery", "bell_court", "_enter_bell_court", {"reached_gallery":true,"gallery_lights_solved":true}, "bell_echo_variant"],
		["gallery", "bell_court", "_enter_bell_court", {"reached_gallery":true,"reached_bell_court":true,"bell_echo_variant":false}, "bell_echo_variant", [], false],
		["bell_court", "highland_refuge", "_enter_highland_refuge", {"reached_bell_court":true,"bell_court_solved":true}, ""],
		["highland_refuge", "high_steps", "_enter_high_steps", {"reached_bell_court":true,"in_highland_refuge":true,"bell_court_solved":true}, "high_steps_echo_variant"],
		["highland_refuge", "bell_court", "_return_to_bell_court", {"reached_bell_court":true,"in_highland_refuge":true,"bell_court_solved":true}, ""],
		["high_steps", "observatory", "_enter_observatory", {"reached_high_steps":true,"high_steps_aligned":true}, ""]
	]
	var checked := 0
	var committed_arrivals := 0
	for pass_index in range(cases.size() * 2):
		var entry: Array = cases[pass_index % cases.size()]
		var reduced := pass_index >= cases.size()
		state.start_new_journey()
		state.settings["reduced_motion"] = reduced
		state.story_flags = entry[3].duplicate(true)
		state.story_flags["beth_awake"] = entry[0] != "crossing"
		state.inventory.assign(["medallion","moss_button"])
		state.selected_item_id = "moss_button"
		state.journal_entries.assign(["gibberish_inscription"])
		state.hint_uses = 16
		state.total_hint_points = 80
		var retained_board := 3168 if state.story_flags.get("waterworks_board_solved",false) else 24834
		state.puzzle_progress["waterworks_board"] = retained_board
		state.update_checkpoint(entry[0], Vector2(320,300))
		state.save_game()
		change_scene_to_file("res://src/scenes/prologue.tscn")
		await scene_changed
		room = current_scene
		check(room.phase == entry[0], "Fixture must begin in " + entry[0])
		state.committed_snapshots.clear()
		state.save_game() # The committed source state covers the fade-out interval.
		room.callv(entry[2], entry[5] if entry.size() > 5 else [])
		for frame in range(180):
			await process_frame
			if not room.transitioning:
				break
		check(room.phase == entry[1] and not room.transitioning, "Transition must finish in " + entry[1])
		var snapshots: Array[String] = state.committed_snapshots.duplicate()
		check(snapshots.size() >= 2, "Transition must commit a destination state")
		var restored_destination := false
		for snapshot in snapshots:
			var file := FileAccess.open(state.SAVE_PATH, FileAccess.WRITE)
			file.store_string(snapshot)
			file.close()
			check(state.load_game(), "Every committed transition snapshot must load")
			change_scene_to_file("res://src/scenes/prologue.tscn")
			await scene_changed
			room = current_scene
			await process_frame
			check(room.phase in [entry[0],entry[1]], "Interrupted transition must restore source or destination, got " + room.phase)
			restored_destination = restored_destination or room.phase == entry[1]
			check(room.traveler.movement_enabled and not room.transitioning, "Restored transition must return control")
			check(state.inventory.has("medallion") and state.inventory.has("moss_button") and state.selected_item_id == "moss_button", "Transition snapshots must retain inventory and selected keepsake")
			check(state.puzzle_progress.get("waterworks_board",0) == retained_board and state.journal_entries.has("gibberish_inscription"), "Transition snapshots must retain puzzle and journal state")
			check(state.hint_uses == 16 and state.total_hint_points == 80, "Transition snapshots must retain hint decisions and trace")
			for polygon in room.ROOM_GEOMETRY.get_polygons(room.phase):
				check(not Geometry2D.is_point_in_polygon(room.traveler.position, polygon), "Restored arrival must be outside solid room geometry")
			if room.phase == entry[1] and not entry[4].is_empty():
				check(state.story_flags.get(entry[4],false) == (entry[6] if entry.size() > 6 else true), "Destination must retain its committed hint variant: " + entry[4])
			checked += 1
		check(restored_destination, "At least one committed snapshot must restore the actual destination")
		committed_arrivals += int(restored_destination)
		print("TRANSITION_SNAPSHOTS: ", entry[0], " -> ", entry[1], " reduced=", reduced, " (", snapshots.size(), ")")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("TRANSITION_SAVE_REGRESSION: ", "PASS" if failures == 0 else "FAIL", " (", checked, " snapshots, ", committed_arrivals, " arrivals)")
	quit(0 if failures == 0 else 1)
