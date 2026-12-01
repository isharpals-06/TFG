extends SceneTree

var state: Node
var room: Node
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func interact(id: String, examine := false) -> void:
	for target in room._get_targets():
		if target.id == id:
			room.traveler.global_position = target.position
			if examine:
				room._examine_target()
			else:
				room._activate_target()
			await process_frame
			while room.transitioning:
				await process_frame
			return
	check(false, "Missing target: " + id)

func run() -> void:
	# The launcher must provide an isolated APPDATA directory.
	if not OS.get_environment("TFW_TEST_ISOLATED") == "1":
		push_error("Run through scripts/test_garden.ps1 to protect player saves.")
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"crossed_into_world": true, "reached_orchard": true, "orchard_water_restored": true, "quiet_garden_restored": true, "in_quiet_garden": true}
	state.update_checkpoint("quiet_garden", Vector2(320, 250))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	await interact("garden_chime_1")
	check(state.puzzle_progress.get("quiet_garden_sequence", 0) == 0, "Unread carving should not advance the song")
	await interact("garden_carving", true)
	await interact("garden_cup", true)
	await interact("garden_bench", true)
	await interact("garden_chime_0")
	check(state.puzzle_progress.get("quiet_garden_sequence", 0) == 0, "Moon cannot start the song")
	await interact("garden_chime_1")
	check(state.puzzle_progress.get("quiet_garden_sequence", 0) == 1, "Water must start the song")
	check(state.load_game(), "Partial garden save must load")
	check(state.puzzle_progress.get("quiet_garden_sequence", 0) == 1, "Partial song must survive reload")
	await interact("garden_chime_2")
	await interact("garden_chime_0")
	check(state.story_flags.get("quiet_garden_song_solved", false), "Water, seed, moon must solve song")
	check(state.journal_entries.has("quiet_garden_song"), "Solved song must enter journal")
	await interact("garden_return")
	check(room.phase == "orchard", "Garden exit must return to orchard")
	check(state.load_game(), "Orchard return save must load")
	check(state.checkpoint_phase == "orchard", "Return checkpoint must persist")
	check(state.story_flags.get("quiet_garden_song_solved", false), "Completed song must persist")
	await interact("garden_gate")
	check(room.phase == "quiet_garden", "Completed garden must remain accessible")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	# Let the audio thread retire playback objects in accelerated headless runs.
	OS.delay_msec(100)
	await process_frame
	print("GARDEN_REGRESSION: ", "PASS" if failures == 0 else "FAIL", " (", failures, " failures)")
	quit(0 if failures == 0 else 1)
