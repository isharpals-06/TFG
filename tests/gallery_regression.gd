extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "reached_gallery": true}
	state.update_checkpoint("gallery", Vector2(320, 150))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.position.y >= 235.0, "Old pool checkpoint must recover onto shore")
	room.traveler.position = Vector2(320, 250)
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(100):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.position.y >= 220.0, "Pool must block walking into water")
	check(room.traveler.position.y < 230.0, "Pool rim must remain approachable")
	check(room._nearest_target().get("id", "") == "gallery_mirror_center", "Center mirror must be reachable from shore")
	for target in room._get_targets():
		check(not Geometry2D.is_point_in_polygon(target.position, room.ROOM_GEOMETRY.get_polygons("gallery")[0]), "Gallery target must be on shore: " + target.id)
	await interact("gallery_mural", true)
	await interact("gallery_pool", true)
	await interact("gallery_mirror_center")
	await interact("gallery_mirror_center")
	for turn in range(3):
		await interact("gallery_mirror_east")
	check(state.story_flags.get("gallery_lights_solved", false), "Shore controls must solve reflections")
	await interact("gallery_stair")
	check(room.phase == "bell_court", "Shore stair must reach bell court")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("GALLERY_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
