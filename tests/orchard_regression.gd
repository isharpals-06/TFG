extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "reached_orchard": true}
	state.update_checkpoint("orchard", Vector2(232, 60))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.position.y >= 280.0, "Old trunk checkpoint must recover onto ground")
	room.traveler.position = Vector2(250, 260)
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(100):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.position.y >= 232.0, "Basin wall must block walking through stone")
	await walk_to(Vector2(320, 255))
	await walk_to(Vector2(320, 193))
	check(room._nearest_target().get("id", "") == "orchard_basin", "Basin opening must be walkable")
	for target in room._get_targets():
		for outline in room.ROOM_GEOMETRY.get_polygons("orchard"):
			check(not Geometry2D.is_point_in_polygon(target.position, outline), "Orchard target must remain outside obstacles: " + target.id)
	await interact("orchard_mural", true)
	await interact("orchard_basin")
	check(not state.story_flags.get("orchard_water_restored", false), "Closed inlets must hold drawgate")
	await interact("sluice_west")
	for turn in range(2):
		await interact("sluice_north")
	for turn in range(3):
		await interact("sluice_east")
	check(state.load_game(), "Orchard valve save must load")
	await interact("orchard_basin")
	check(state.story_flags.get("orchard_water_restored", false), "Aligned inlets must release water")
	await interact("memory_bloom", true)
	for target in room._get_targets():
		if target.id == "seed_pod":
			room.traveler.position = target.position
			room._pick_up_target()
	state.select_item("seed_pod")
	room.traveler.position = Vector2(182, 271)
	room._use_selected_item()
	check(state.story_flags.get("quiet_garden_restored", false), "Planting must open garden")
	await interact("garden_gate")
	check(room.phase == "quiet_garden", "Garden branch must open")
	await interact("garden_return")
	await interact("causeway_gate")
	check(room.phase == "reed_causeway", "Causeway branch must open")
	await interact("causeway_return")
	await interact("waterworks_gate")
	check(room.phase == "waterworks", "Waterworks route must remain open after both branches")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("ORCHARD_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
