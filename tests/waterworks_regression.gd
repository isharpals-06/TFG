extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "reached_waterworks": true}
	state.update_checkpoint("waterworks", Vector2(320, 220))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.position.y >= 290.0, "Old basin checkpoint must recover to paving")
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(100):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.position.y >= 271.0 and room.traveler.position.y < 282.0, "Basin must block walking into water")
	for target in room._get_targets():
		check(not Geometry2D.is_point_in_polygon(target.position, room.ROOM_GEOMETRY.get_polygons("waterworks")[0]), "Waterworks target must remain dry: " + target.id)
	await walk_to(Vector2(80, 290))
	await interact("waterworks_bowls", true)
	await walk_to(Vector2(80, 165))
	for waypoint in [Vector2(173,151), Vector2(320,128), Vector2(463,151), Vector2(560,165), Vector2(560,290)]:
		await walk_to(waypoint)
	await interact("waterworks_map", true)
	await interact("waterwheel_center")
	check(state.puzzle_progress.get("waterworks_sequence", 0) == 0, "Wrong first wheel must reset safely")
	await interact("waterwheel_west")
	await interact("waterwheel_center")
	check(state.load_game(), "Partial waterworks save must load")
	check(state.puzzle_progress.get("waterworks_sequence", 0) == 2, "Partial wheel sequence must persist")
	await interact("waterwheel_east")
	await interact("waterwheel_center")
	check(state.story_flags.get("waterworks_solved", false), "Wheel sequence must restore channel")
	await solve_channel_board()
	await interact("waterworks_cistern_stair")
	check(room.phase == "cistern_vault", "Cistern stair must remain usable")
	await interact("cistern_return")
	await interact("waterworks_exit")
	check(room.phase == "empty_quarter", "Village gate must remain usable after cistern visit")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("WATERWORKS_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
