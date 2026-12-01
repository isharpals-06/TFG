extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	for hints in [0, 12]:
		state.start_new_journey()
		state.hint_uses = hints
		state.story_flags = {"beth_awake": true, "in_highland_refuge": true}
		state.update_checkpoint("highland_refuge", Vector2(320, 284))
		change_scene_to_file("res://src/scenes/prologue.tscn")
		await scene_changed
		room = current_scene
		await room._enter_high_steps()
		check(state.story_flags.get("high_steps_echo_variant", false) == (hints >= 12), "Prior hints must choose correct vane variant")
		state.update_checkpoint("high_steps", Vector2(268, 180))
		reload_current_scene()
		await scene_changed
		room = current_scene
		check(room.traveler.position.y >= 280.0, "Old pedestal checkpoint must recover onto trail")
		room.traveler.position = Vector2(118, 260)
		Input.action_press("move_left")
		Input.action_press("move_up")
		for frame in range(100):
			await physics_frame
		Input.action_release("move_left")
		Input.action_release("move_up")
		await physics_frame
		check(room.traveler.position.y >= 221.0 and room.traveler.position.y < 230.0, "Vane pedestal must block walking")
		for target in room._get_targets():
			for outline in room.ROOM_GEOMETRY.get_polygons("high_steps"):
				check(not Geometry2D.is_point_in_polygon(target.position, outline), "Steps target must remain outside stone: " + target.id)
		await interact("high_steps_map", true)
		await interact("high_steps_lantern", true)
		await interact("high_steps_cairn", true)
		for turn in range(3):
			await interact("steps_vane_west")
		check(state.load_game(), "Partial vane save must load")
		check(state.puzzle_progress.get("high_steps_vanes", {}).get("west", 0) == 3, "Partial vane alignment must persist")
		if hints >= 12:
			await interact("steps_vane_center")
			await interact("steps_vane_center")
		await interact("steps_vane_east")
		check(state.story_flags.get("high_steps_aligned", false), "Both vane variants must remain solvable")
		await walk_to(Vector2(450, 240))
		await walk_to(Vector2(560, 184))
		check(room._nearest_target().get("id", "") == "steps_door", "Observatory door must be reachable by walking")
		await interact("steps_door")
		check(room.phase == "observatory", "High path must reach observatory")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("STEPS_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
