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
	for reduced in [false, true]:
		state.settings["reduced_motion"] = reduced
		for angle in range(4):
			room.camera_snap = true
			room.camera_target_rotation = angle * PI / 2
			room.traveler.position = room.SIGNAL_LANTERN_ART.anchor(2)
			for frame in range(120):
				await process_frame
			check(room.focused_signal_lantern == 2 and not room.target_icon.visible, "Selected lantern must use clear focus corners instead of an overlapping marker")
			check(room.beth.position.distance_to(room.beth.observation_point) < 0.5, "Beth must settle beside the selected signal control")
			var beth_bounds: Rect2 = room.beth.get_global_transform_with_canvas() * Rect2(-11,-11,22,22)
			var lamp_bounds: Rect2 = room.get_viewport().get_canvas_transform() * Rect2(room.SIGNAL_LANTERN_ART.anchor(2) + Vector2(-8,-52), Vector2(16,22))
			check(not beth_bounds.intersects(lamp_bounds), "Beth must leave the signal shutter readable at every camera orientation")
	room._open_hint_panel()
	await process_frame
	check(room.focused_signal_lantern == -1 and not room.beth.observation_point.is_finite(), "Opening a panel must release signal focus and Beth's observation point")
	room._close_hint_panel()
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
	await process_frame
	await process_frame
	check(room.focused_signal_lantern == -1 and not room.beth.observation_point.is_finite(), "Beth must resume following after the signals are complete")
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
