extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "reached_quarter": true}
	state.update_checkpoint("empty_quarter", Vector2(320, 185))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.position.y >= 240.0, "Old well checkpoint must recover onto paving")
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(100):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.position.y >= 218.0 and room.traveler.position.y < 230.0, "Well must stop walking through its base")
	await interact("quarter_mural", true)
	for side in ["west", "west", "north", "east", "east", "east", "south", "south"]:
		await interact("quarter_slot_" + side)
	check(state.story_flags.get("quarter_household_restored", false), "Households must remain solvable")
	var restored_slots: Dictionary = state.puzzle_progress["quarter_slots"].duplicate()
	for side in ["west", "north", "east", "south"]:
		await interact("quarter_slot_" + side, true)
		check(state.journal_entries.has("quarter_threshold_" + side), "Restored doorway must still reveal its household evidence")
		check(not room.prompt_label.text.contains("turn the niche"), "Completed household must offer inspection instead of turning")
		await interact("quarter_slot_" + side)
		check(state.puzzle_progress["quarter_slots"] == restored_slots, "Completed household must retain its restored objects")
	await interact("quarter_mural", true)
	state.save_game()
	change_scene_to_file("res://src/scenes/main_menu.tscn")
	await scene_changed
	current_scene._continue_journey()
	await scene_changed
	room = current_scene
	for side in ["west", "north", "east", "south"]:
		await interact("quarter_slot_" + side, true)
		check(state.journal_entries.has("quarter_threshold_" + side), "Household evidence must remain readable after Continue")
	# Seed the separately tested cross-area discoveries to exercise the well controls.
	for flag in ["waterworks_bowl_record_seen", "archive_last_entry_seen", "bell_keeper_names_seen"]:
		state.story_flags[flag] = true
	await interact("village_gathering_marks", true)
	for mark in ["bowl", "lamp", "bell"]:
		await interact("village_gathering_" + mark)
	check(state.story_flags.get("village_gathering_solved", false), "Well controls must remain accessible beside stair")
	await interact("village_gathering_record", true)
	for target in room._get_targets():
		check(not Geometry2D.is_point_in_polygon(target.position, room.ROOM_GEOMETRY.get_polygons("empty_quarter")[0]), "Village target must remain outside well: " + target.id)
	await solve_bridge_model()
	await interact("quarter_well_stair")
	check(room.phase == "archive", "Well stair must remain accessible from paving")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("VILLAGE_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
