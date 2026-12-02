extends "res://tests/garden_regression.gd"

const BOARD := preload("res://src/core/channel_board.gd")

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	check(not BOARD.flow(BOARD.INITIAL).solved, "Initial channels must require investigation")
	check(BOARD.flow(3168).solved, "Unbroken nine-piece route must reach outlet")
	for tile in range(9):
		var turned := 3168
		for turn in range(4):
			turned = BOARD.rotate(turned, tile)
		check(turned == 3168, "Four clockwise turns must restore a piece")
		check(not BOARD.flow(BOARD.rotate(3168, tile)).solved, "Breaking a route segment must stop completion")
	state = root.get_node("RunState")
	state.start_new_journey()
	state.settings["large_text"] = true
	state.story_flags = {"beth_awake": true, "reached_waterworks": true, "waterworks_solved": true}
	state.update_checkpoint("waterworks", Vector2(320, 290))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	var gate_available := false
	for target in room._get_targets():
		gate_available = gate_available or target.id == "waterworks_exit"
	check(not gate_available, "Wheel sequence must not bypass channel board")
	await interact("waterworks_board_note", true)
	await interact("waterworks_board_8")
	for frame in range(60):
		await process_frame
	check(not Rect2(237,264,148,64).grow(10).has_point(room.beth.position), "Beth must wait clear of channel tiles during inspection")
	check(not room.target_icon.visible, "Overhead interaction marker must not obscure another channel tile")
	for angle in [0.0,PI]:
		for zoom in [0.9,1.1]:
			room.camera_snap = true
			room.camera_target_rotation = angle
			room.camera_zoom = zoom
			room.camera.zoom = Vector2.ONE*zoom
			for tile in range(9):
				room.traveler.position = room._channel_piece_position(tile)
				for frame in range(15):
					await process_frame
				var bounds: Rect2 = room.get_viewport().get_canvas_transform() * Rect2(225,264,175,64)
				check(Rect2(10,33,300,room.hud_messages.get_global_rect().position.y-33).encloses(bounds),"Channel view angle=" + str(angle) + " zoom=" + str(zoom) + " tile=" + str(tile) + " bounds=" + str(bounds) + " messages=" + str(room.hud_messages.get_global_rect().position.y))
	var saved: int = state.puzzle_progress.get("waterworks_board", 0)
	check(state.load_game(), "Partial channel-board save must load")
	check(state.puzzle_progress.get("waterworks_board", 0) == saved, "High-bit tile rotations must survive save validation")
	await solve_channel_board()
	await process_frame
	await process_frame
	check(not room.beth.observation_point.is_finite(), "Beth must resume following after board completion")
	check(state.journal_entries.has("waterworks_board_restored"), "Channel restoration must record keeper history")
	await interact("waterworks_exit")
	check(room.phase == "empty_quarter", "Restored outlet must open village route")
	check(state.load_game(), "Channel completion save must load")
	check(state.story_flags.get("waterworks_board_solved", false), "Channel completion must persist")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("CHANNELS_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
