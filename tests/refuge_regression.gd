extends "res://tests/garden_regression.gd"

func walk_to(destination: Vector2) -> void:
	for frame in range(500):
		var delta: Vector2 = destination - room.traveler.position
		if delta.length() < 5.0:
			break
		var input_vector := Vector2(delta.x + delta.y * 2.0, delta.y * 2.0 - delta.x).normalized()
		Input.action_press("move_right", maxf(input_vector.x, 0.0))
		Input.action_press("move_left", maxf(-input_vector.x, 0.0))
		Input.action_press("move_down", maxf(input_vector.y, 0.0))
		Input.action_press("move_up", maxf(-input_vector.y, 0.0))
		await physics_frame
	for action in ["move_right", "move_left", "move_down", "move_up"]:
		Input.action_release(action)
	check(room.traveler.position.distance_to(destination) < 6.0, "Walkable route around table must reach " + str(destination))

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "in_highland_refuge": true}
	state.update_checkpoint("highland_refuge", Vector2(320, 230))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.position.y >= 280.0, "Old table checkpoint must recover onto floor")
	room.traveler.position = Vector2(304, 290)
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(120):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.position.y >= 250.0 and room.traveler.position.y < 265.0, "Table must stop walking while remaining approachable")
	check(room._nearest_target().get("id", "") == "refuge_guest_book", "Guest book must be reachable from table edge")
	for waypoint in [Vector2(220, 275), Vector2(220, 185), Vector2(415, 185), Vector2(415, 280)]:
		await walk_to(waypoint)
	await interact("refuge_guest_book", true)
	for target in room._get_targets():
		check(not Geometry2D.is_point_in_polygon(target.position, room.ROOM_GEOMETRY.get_polygons("highland_refuge")[0]), "Refuge target must stay outside table: " + target.id)
	for supply in ["bowl", "blanket", "stool"]:
		await interact("refuge_supply_" + supply)
		await interact("refuge_place")
	check(state.journal_entries.has("refuge_place_set"), "Preparing hearth must record its memory")
	check(room.beth._rest_time > 0.0, "Beth must rest after preparing hearth")
	for frame in range(75):
		await process_frame
	check(room.beth.global_position.distance_to(Vector2(154, 229)) < 2.0, "Beth must settle at bowl")
	for frame in range(180):
		await process_frame
	check(room.beth._rest_time == 0.0, "Beth must resume following after rest")
	state.settings["reduced_motion"] = true
	room.beth.rest_at(Vector2(154, 229))
	check(room.beth.global_position == Vector2(154, 229), "Reduced motion must use immediate still pose")
	room.traveler.global_position = Vector2(450, 235)
	await process_frame
	await process_frame
	check(room.beth._rest_time == 0.0, "Walking away must release rest")
	state.save_game()
	check(state.load_game(), "Refuge save must load")
	check(state.journal_entries.has("refuge_place_set"), "Hearth completion must survive reload")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("REFUGE_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
