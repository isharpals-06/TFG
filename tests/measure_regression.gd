extends "res://tests/garden_regression.gd"

const MEASURE := preload("res://src/core/water_measure.gd")

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	for initial in range(24):
		var distribution := initial
		for step in range(25):
			var water := MEASURE.amounts(distribution)
			check(water[0] + water[1] + water[2] == 8, "Water must be conserved")
			for jug in range(3):
				check(water[jug] >= 0 and water[jug] <= MEASURE.CAPACITIES[jug], "Vessel capacity must hold")
			if distribution == MEASURE.GOAL:
				break
			var move := MEASURE.next_pour(distribution)
			check(move.x >= 0, "Every valid distribution must have a recovery route")
			distribution = MEASURE.pour(distribution, move.x, move.y)
		check(distribution == MEASURE.GOAL, "State-aware hints must reach goal")
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "in_cistern_vault": true, "reached_waterworks": true, "waterworks_solved": true, "cistern_solved": true, "cistern_record_seen": true}
	state.update_checkpoint("cistern_vault", Vector2(550, 310))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	await interact("cistern_measure_notice", true)
	for reduced in [false,true]:
		state.settings["reduced_motion"] = reduced
		for angle in range(4):
			room.camera_snap = true
			room.camera_target_rotation = angle*PI/2
			for jug in range(3):
				room.traveler.position = room.MEASURING_VESSELS_ART.anchor(jug)
				for frame in range(120):
					await process_frame
				check(room.focused_measure_vessel == jug and not room.target_icon.visible,"Vessel focus must use corners without the old overlapping marker")
				check(room.objective_label.text == "Water 0/3  0/5  8/8","Live vessel readings must stay available in an upright header at every orientation")
				check(room.prompt_label.text.contains("select %d" % MEASURE.CAPACITIES[jug]),"The prompt must identify the focused vessel by capacity")
				check(room.beth.position.distance_to(room.beth.observation_point) < 0.5,"Beth must settle beside the measuring station")
				var beth_bounds: Rect2 = room.beth.get_global_transform_with_canvas()*Rect2(-11,-11,22,22)
				check(beth_bounds.position.y >= 35 and beth_bounds.end.y < room.hud_messages.get_global_rect().position.y,"Beth must stay between the header and message strip while observing")
				check(beth_bounds.position.x >= 0 and beth_bounds.end.x <= 320,"Beth must choose a visible side of the measuring station")
				var feet: Vector2 = room.get_viewport().get_canvas_transform()*room.traveler.position
				check(feet.y >= 69 and feet.y <= room.hud_messages.get_global_rect().position.y-4,"Traveler must remain above the action/message strip")
				for other in range(3):
					var vessel: Rect2 = room.get_viewport().get_canvas_transform()*room.MEASURING_VESSELS_ART.vessel_bounds(other)
					check(not beth_bounds.intersects(vessel),"Beth must leave all vessel readings clear at every orientation")
	room._open_hint_panel()
	await process_frame
	check(room.focused_measure_vessel == -1 and not room.beth.observation_point.is_finite(),"Opening a panel must release vessel focus and Beth")
	room._close_hint_panel()
	await interact("cistern_jug_2")
	await process_frame
	check(room.objective_label.text.ends_with("from 8"),"Live readings must identify the selected source")
	for large in [false,true]:
		state.settings["large_text"] = large
		room.hud.free()
		room._create_hud()
		for frame in range(3):
			await process_frame
		var font: Font = room.objective_label.get_theme_font("font")
		var size: int = room.objective_label.get_theme_font_size("font_size")
		check(font.get_string_size(room.objective_label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x <= room.objective_label.size.x,"Live readings and source must fit the header in either text size")
	await interact("cistern_jug_1")
	check(state.puzzle_progress.get("cistern_measure_state", -1) == 5, "First pour must fill five-measure vessel")
	check(state.load_game(), "Partial measure save must load")
	check(state.puzzle_progress.get("cistern_measure_state", -1) == 5, "Partial distribution must survive save sanitization")
	await interact("cistern_measure_reset")
	check(state.puzzle_progress.get("cistern_measure_state", -1) == 0, "Refill must restore eight in largest vessel")
	for pair in [Vector2i(2,1), Vector2i(1,0), Vector2i(0,2), Vector2i(1,0), Vector2i(2,1), Vector2i(1,0), Vector2i(0,2)]:
		await interact("cistern_jug_" + str(pair.x))
		await interact("cistern_jug_" + str(pair.y))
	check(state.story_flags.get("cistern_measure_solved", false), "Seven pours must split water equally")
	await process_frame
	await process_frame
	check(room.focused_measure_vessel == -1 and not room.beth.observation_point.is_finite(),"Completing the lesson must release Beth to follow")
	await interact("cistern_measure_reward", true)
	check(state.journal_entries.has("cistern_last_water"), "Water-sharing history reward must enter journal")
	await interact("cistern_return")
	check(room.phase == "waterworks", "Optional measuring must preserve return")
	check(state.load_game(), "Measure completion save must load")
	check(state.story_flags.get("cistern_measure_solved", false), "Measuring completion must persist")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("MEASURE_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
