extends "res://tests/garden_regression.gd"

const SIGNALS := preload("res://src/core/signal_lanterns.gd")

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	for initial in range(32):
		var lights := initial
		for step in range(6):
			if lights == SIGNALS.GOAL:
				break
			var lamp := SIGNALS.next_switch(lights)
			check(lamp >= 0, "Every lantern state must have a hint-guided solution")
			var changed := SIGNALS.toggle(lights, lamp)
			check(SIGNALS.toggle(changed, lamp) == lights, "Turning the same shutter twice must undo safely")
			lights = changed
		check(lights == SIGNALS.GOAL, "Hints must recover all configurations")
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "reached_observatory": true, "observatory_orrery_solved": true}
	state.update_checkpoint("observatory", Vector2(320, 275))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	var inscription_available := false
	for target in room._get_targets():
		inscription_available = inscription_available or target.id == "final_inscription"
	check(not inscription_available, "Astrolabe alone must not bypass signal puzzle")
	await interact("observatory_signal_plate", true)
	await interact("observatory_signal_0")
	check(state.load_game(), "Partial signal save must load")
	check(state.puzzle_progress.get("observatory_signals", 0) == 19, "Linked lantern state must survive save validation")
	# Continue from the player's current state using the same explicit hints.
	for step in range(6):
		if state.story_flags.get("observatory_signals_solved", false):
			break
		var next := SIGNALS.next_switch(int(state.puzzle_progress.get("observatory_signals", 0)))
		await interact("observatory_signal_" + str(next))
	check(state.story_flags.get("observatory_signals_solved", false), "State-aware solution must open inscription")
	check(state.journal_entries.has("observatory_signal_restored"), "Signal history must enter journal")
	check(state.load_game(), "Signal completion save must load")
	check(state.story_flags.get("observatory_signals_solved", false), "Signal completion must persist")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("SIGNALS_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
