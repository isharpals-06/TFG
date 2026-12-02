extends "res://tests/garden_regression.gd"

func approach(point: Vector2) -> void:
	room.traveler.global_position = point

func audit_journey() -> void:
	pass

func prepare_journey() -> void:
	pass

func take_current_target() -> void:
	room._pick_up_target()

func activate_current_target() -> void:
	room._activate_target()

func return_from_ending() -> void:
	for child in current_scene.get_children():
		if child is Button and child.text == "Return to title":
			child.pressed.emit()
			return

func continue_from_title() -> void:
	current_scene._continue_journey()

func steps(sequence: String) -> void:
	for token in sequence.split(" ", false):
		var parts := token.split("*")
		var action: String = parts[0]
		var repeats := int(parts[1]) if parts.size() > 1 else 1
		for repeat in range(repeats):
			await interact(action.trim_prefix("?"), action.begins_with("?"))
			if failures > 0:
				return

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey(1)
	prepare_journey()
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	for target in room._get_targets():
		if target.id == "medallion":
			await approach(target.position)
			take_current_target()
			await process_frame
			await process_frame
			check(state.inventory.has("medallion"), "Initial Take must collect the story item")
	await steps("arch ?beth ?inscription ?mosaic resonator_moon resonator_water resonator_seed gate")
	check(room.phase == "orchard", "Opening must reach orchard")
	await steps("?orchard_mural ?orchard_basin ?sluice_west ?sluice_north ?sluice_east sluice_west sluice_north*2 sluice_east*3 orchard_basin waterworks_gate")
	check(room.phase == "waterworks", "Orchard must reach waterworks")
	await steps("?waterworks_map waterwheel_west waterwheel_center waterwheel_east waterwheel_center")
	await solve_channel_board()
	await interact("waterworks_exit")
	await steps("?quarter_mural quarter_slot_west*2 quarter_slot_north quarter_slot_east*3 quarter_slot_south*2")
	await solve_bridge_model()
	await interact("quarter_well_stair")
	check(room.phase == "archive", "Village must reach Archive")
	await steps("?archive_mural lens_west lens_center*2 lens_east*3 archive_stair")
	await steps("?map_chamber_mural ?map_route_spring map_route_spring ?map_route_bridge map_route_bridge ?map_route_village map_route_village map_chamber_exit")
	await steps("?gallery_mural gallery_mirror_center*2 gallery_mirror_east*3 gallery_stair")
	check(room.phase == "bell_court", "Reflections must reach bell court")
	await steps("?bell_mural court_bell_0 court_bell_1 court_bell_2 court_bell_3 bell_door refuge_exit")
	await steps("?high_steps_map steps_vane_west*3 steps_vane_east steps_door")
	await steps("?observatory_chart observatory_arm_west*3 observatory_arm_east")
	check(room.phase == "observatory", "High path must reach observatory")
	check(state.story_flags.get("observatory_orrery_solved", false), "Astrolabe must open inscription")
	if failures > 0:
		quit(1)
		return
	await interact("observatory_signal_plate", true)
	for lamp in [1, 2, 3]:
		await interact("observatory_signal_" + str(lamp))
	check(state.story_flags.get("observatory_signals_solved", false), "Signal lanterns must restore inscription access")
	state.select_item("medallion")
	for target in room._get_targets():
		if target.id == "final_inscription":
			await approach(target.position)
			activate_current_target()
	await scene_changed
	check(current_scene.scene_file_path.ends_with("ending.tscn"), "Journey must reach ending scene")
	check(state.load_game(), "Ending save must load")
	check(state.story_flags.get("ending_revealed", false), "Ending flag must persist")
	check(state.journal_entries.has("message_from_past"), "Past message must persist")
	return_from_ending()
	await scene_changed
	for frame in range(120):
		await process_frame
	await continue_from_title()
	await scene_changed
	check(current_scene.scene_file_path.ends_with("ending.tscn"), "Continue must restore ending")
	audit_journey()
	# Let the restored ending finish its deferred focus setup before teardown.
	await process_frame
	await process_frame
	root.get_node("Soundscape").leave_journey()
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("JOURNEY_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
