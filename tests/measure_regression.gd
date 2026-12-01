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
	await interact("cistern_jug_2")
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
