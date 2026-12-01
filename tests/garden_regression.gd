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

func walk_to(destination: Vector2) -> void:
	for frame in range(500):
		var delta: Vector2 = destination - room.traveler.position
		if delta.length() < 5.0:
			break
		var relative_delta := delta.rotated(-room.camera.rotation)
		var input_vector := Vector2(relative_delta.x + relative_delta.y * 2.0, relative_delta.y * 2.0 - relative_delta.x).normalized()
		Input.action_press("move_right", maxf(input_vector.x, 0.0))
		Input.action_press("move_left", maxf(-input_vector.x, 0.0))
		Input.action_press("move_down", maxf(input_vector.y, 0.0))
		Input.action_press("move_up", maxf(-input_vector.y, 0.0))
		await physics_frame
	for action in ["move_right", "move_left", "move_down", "move_up"]:
		Input.action_release(action)
	check(room.traveler.position.distance_to(destination) < 6.0, "Walkable route must reach " + str(destination))

func solve_channel_board() -> void:
	var board = preload("res://src/core/channel_board.gd")
	await interact("waterworks_board_note", true)
	for tile in range(9):
		for turn in range(4):
			if board.mask(int(state.puzzle_progress.get("waterworks_board", board.INITIAL)), tile) == board.TARGET[tile]:
				break
			await interact("waterworks_board_" + str(tile))
	check(state.story_flags.get("waterworks_board_solved", false), "Channel board must restore village outlet")

func solve_bridge_model() -> void:
	await interact("quarter_bridge_note", true)
	for party in [[0,1], [0], [2,3], [1], [0,1]]:
		for person in party:
			await interact("quarter_figure_" + str(person))
		await interact("quarter_bridge_cross")
	check(state.story_flags.get("quarter_bridge_solved", false), "Departure model must open well stair")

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
	state.update_checkpoint("quiet_garden", Vector2(320, 175))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.position.y >= 245.0, "Old raised-bed checkpoint must recover to floor")
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(100):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.position.y >= 212.0 and room.traveler.position.y < 225.0, "Raised bed must stop walking at its edge")
	for target in room._get_targets():
		for outline in room.ROOM_GEOMETRY.get_polygons("quiet_garden"):
			check(not Geometry2D.is_point_in_polygon(target.position, outline), "Garden target must stay on floor: " + target.id)
	var garden_flags: Dictionary = state.story_flags.duplicate(true)
	var clue_checks := [
		["ruins", "mosaic", "resonance_clue_seen"],
		["orchard", "orchard_mural", "orchard_mural_seen"],
		["waterworks", "waterworks_map", "waterworks_map_seen"],
		["cistern_vault", "cistern_mural", "cistern_mural_seen"],
		["reed_causeway", "causeway_marks", "causeway_marks_seen"],
		["empty_quarter", "quarter_mural", "quarter_mural_seen"],
		["reading_room", "reading_mural", "reading_mural_seen"],
		["archive", "archive_mural", "archive_mural_seen"],
		["gallery", "gallery_mural", "gallery_mural_seen"],
		["map_chamber", "map_chamber_mural", "map_chamber_mural_seen"],
		["bell_court", "bell_mural", "bell_mural_seen"],
		["high_steps", "high_steps_map", "high_steps_map_seen"],
		["observatory", "observatory_chart", "observatory_chart_seen"]
	]
	for clue in clue_checks:
		room.phase = clue[0]
		state.story_flags = {clue[2]: true}
		var found := false
		for target in room._get_targets():
			if target.id == clue[1]:
				found = true
		check(found, "Unsolved puzzle must retain read clue: " + clue[1])
	state.story_flags = garden_flags
	room.phase = "quiet_garden"
	await interact("garden_chime_1")
	check(state.puzzle_progress.get("quiet_garden_sequence", 0) == 0, "Unread carving should not advance the song")
	await interact("garden_carving", true)
	await interact("garden_cup", true)
	await interact("garden_bench", true)
	var entries_before: int = state.journal_entries.size()
	await interact("garden_carving", true)
	await interact("garden_cup", true)
	await interact("garden_bench", true)
	check(state.journal_entries.size() == entries_before, "Re-reading clues must not duplicate journal entries")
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
