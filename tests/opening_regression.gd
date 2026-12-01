extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.update_checkpoint("crossing", Vector2(278, 180))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.position.y >= 300.0, "Old altar checkpoint must recover onto ground")
	room.traveler.position = Vector2(278, 240)
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(100):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.position.y >= 201.0 and room.traveler.position.y < 215.0, "Altar must stop walking through stone")
	for target in room._get_targets():
		for outline in room.ROOM_GEOMETRY.get_polygons("crossing"):
			check(not Geometry2D.is_point_in_polygon(target.position, outline), "Crossing interaction must stay outside obstacles: " + target.id)
	await walk_to(Vector2(278, 216))
	room._pick_up_target()
	await walk_to(Vector2(360, 230))
	await walk_to(Vector2(490, 180))
	await interact("arch")
	check(room.phase == "ruins", "Crossing arch must remain usable")
	room.traveler.position = Vector2(320, 290)
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(100):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.position.y >= 249.0 and room.traveler.position.y < 260.0, "Middle resonator must stop walking through its base")
	for target in room._get_targets():
		for outline in room.ROOM_GEOMETRY.get_polygons("ruins"):
			check(not Geometry2D.is_point_in_polygon(target.position, outline), "Ruin interaction must stay outside obstacles: " + target.id)
	await interact("resonator_moon")
	check(state.puzzle_progress.get("first_gate", 0) == 0, "Sleeping Beth must gate attunement")
	await interact("beth", true)
	await interact("inscription", true)
	await interact("mosaic", true)
	await interact("resonator_seed")
	check(state.puzzle_progress.get("first_gate", 0) == 0, "Physical left-to-right order must not solve puzzle")
	await interact("resonator_moon")
	check(state.puzzle_progress.get("first_gate", 0) == 1, "Crescent starts sequence")
	check(not room.status_text.contains("rain-line"), "Success feedback must preserve next-step discovery")
	check(state.load_game(), "Opening partial save must load")
	check(state.puzzle_progress.get("first_gate", 0) == 1, "Partial attunement must persist")
	await interact("resonator_water")
	await interact("resonator_seed")
	check(state.story_flags.get("first_gate_open", false), "Mosaic sequence must open gate")
	room._activate_resonator("moon")
	await interact("gate")
	check(room.phase == "orchard", "Gate must lead onward to orchard")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("OPENING_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
