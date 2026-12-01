extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"crossed_into_world": true}
	state.update_checkpoint("ruins", Vector2(285, 248))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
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
