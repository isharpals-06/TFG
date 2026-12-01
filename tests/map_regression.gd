extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "reached_archive": true, "archive_puzzle_solved": true, "in_map_chamber": true}
	state.update_checkpoint("map_chamber", Vector2(200, 180))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.position.y >= 285.0, "Old map-wall checkpoint must recover onto paving")
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(100):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.position.y >= 273.0 and room.traveler.position.y < 282.0, "Side pool must stop walking into water")
	for target in room._get_targets():
		for outline in room.ROOM_GEOMETRY.get_polygons("map_chamber"):
			check(not Geometry2D.is_point_in_polygon(target.position, outline), "Map target must stay on paving: " + target.id)
	await interact("map_chamber_mural", true)
	for place in ["spring", "ford", "ferry", "bridge", "village"]:
		await interact("map_route_" + place, true)
	await interact("map_route_spring")
	await interact("map_route_ford")
	await interact("map_route_ferry")
	check(state.puzzle_progress.get("map_route_sequence", 0) == 1, "Unavailable crossings must preserve spring progress")
	check(state.load_game(), "Partial map save must load")
	await interact("map_route_bridge")
	await interact("map_route_village")
	check(state.story_flags.get("map_route_solved", false), "Floor route must open gallery")
	await interact("map_chamber_record", true)
	await interact("map_chamber_return")
	check(room.phase == "archive", "Solved map must preserve Archive return")
	await interact("archive_stair")
	check(room.phase == "map_chamber", "Archive must allow map re-entry")
	await interact("map_chamber_exit")
	check(room.phase == "gallery", "Map exit must reach gallery")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("MAP_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
