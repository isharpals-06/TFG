extends "res://tests/garden_regression.gd"

func choose_stone(index: int) -> void:
	var destination: Vector2 = room.CAUSEWAY_STONE_POSITIONS[index]
	var direction: Vector2 = room.traveler.position.direction_to(destination)
	if room.traveler.position.y >= 290.0:
		await walk_to(Vector2(320, 291))
		Input.action_press("move_left")
		Input.action_press("move_up")
		for frame in range(30):
			await physics_frame
		Input.action_release("move_left")
		Input.action_release("move_up")
		await physics_frame
	else:
		room.traveler.position += direction * 8.0
	check(room._nearest_target().get("id", "") == "causeway_step_" + str(index), "Approaching stone %d at %s selected %s" % [index, room.traveler.position, room._nearest_target().get("id", "none")])
	room._activate_target()
	await process_frame
	while room.transitioning:
		await process_frame

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	for reduced in [false, true]:
		state.start_new_journey()
		state.settings["reduced_motion"] = reduced
		state.story_flags = {"beth_awake": true, "in_causeway": true, "reached_orchard": true, "orchard_water_restored": true}
		state.update_checkpoint("reed_causeway", Vector2(200, 200))
		change_scene_to_file("res://src/scenes/prologue.tscn")
		await scene_changed
		room = current_scene
		check(room.traveler.position == Vector2(320,310), "Water checkpoint must recover to shore")
		await interact("causeway_marks", true)
		room.traveler.position = Vector2(320,310)
		Input.action_press("move_left")
		Input.action_press("move_up")
		for frame in range(100):
			await physics_frame
		Input.action_release("move_left")
		Input.action_release("move_up")
		await physics_frame
		check(room.traveler.position.y >= 290.0, "Walking must stop at shore")
		await choose_stone(0)
		check(room.traveler.position == Vector2(320,258), "First hop must land on selected near stone")
		await choose_stone(1)
		check(state.load_game(), "Partial causeway save must load")
		check(state.checkpoint_position == Vector2(320,218), "Checkpoint must match selected stone")
		await choose_stone(0)
		check(state.puzzle_progress.get("causeway_sequence", 0) == 0, "Wrong stone must reset pattern")
		check(room.traveler.position == Vector2(320,310), "Wrong stone must return to shore")
		for stone in [0,1,2,3,2,1,0]:
			await choose_stone(stone)
		check(state.story_flags.get("causeway_solved", false), "Seven hops must restore crossing")
		await process_frame
		await walk_to(Vector2(320,116))
		await interact("causeway_village_gate")
		check(room.phase == "waterworks", "Restored path must reach waterworks")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("CAUSEWAY_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
