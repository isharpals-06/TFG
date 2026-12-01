extends "res://tests/garden_regression.gd"

func settle() -> void:
	for frame in range(24):
		await process_frame

func joy(button: int) -> void:
	for pressed in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
	await settle()

func key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
	await settle()

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "crossed_into_world": true}
	state.add_item("medallion")
	state.record_clue("crossing_floodlines")
	state.record_clue("gibberish_inscription")
	state.update_checkpoint("ruins", Vector2(285, 275))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	for large in [false, true]:
		state.settings["large_text"] = large
		await key(KEY_J)
		check(room.journal_panel != null, "J must open journal")
		check(not room.traveler.movement_enabled, "Journal must pause movement")
		await key(KEY_ESCAPE)
		check(room.journal_panel == null, "Escape must close journal")
		await joy(JOY_BUTTON_BACK)
		check(room.journal_panel != null, "Controller Back must open journal")
		await joy(JOY_BUTTON_A)
		check(room.journal_place_picker.get_popup().visible, "Controller South must open place picker")
		await joy(JOY_BUTTON_B)
		check(room.journal_panel != null and not room.journal_place_picker.get_popup().visible, "First cancel must close picker while retaining journal")
		await joy(JOY_BUTTON_B)
		check(room.journal_panel == null, "Controller East must cancel journal")
		if room.journal_panel != null:
			room._close_journal()
			await settle()
		await joy(JOY_BUTTON_DPAD_RIGHT)
		check(room.inventory_panel != null, "D-pad Right must open inventory")
		await joy(JOY_BUTTON_B)
		check(room.inventory_panel == null, "Controller East must cancel inventory")
		if room.inventory_panel != null:
			room._close_inventory()
			await settle()
		await joy(JOY_BUTTON_START)
		check(room.pause_panel != null, "Controller Start must open pause")
		await joy(JOY_BUTTON_B)
		check(room.pause_panel == null, "Controller East must cancel pause")
		if room.pause_panel != null:
			room._close_pause_menu()
			await settle()
		await joy(JOY_BUTTON_B)
		check(room.hint_panel != null, "Controller East must open hints during play")
		await joy(JOY_BUTTON_B)
		check(room.hint_panel == null, "Controller East must close hints without taking one")
		check(state.hint_uses == 0, "Panel cancellation must not charge hint cost")
		check(room.traveler.movement_enabled, "Closing panels must restore movement")
		check(state.journey_active, "Closing panels must restore journey clock")
	await joy(JOY_BUTTON_B)
	await joy(JOY_BUTTON_DPAD_DOWN)
	var focused := root.gui_get_focus_owner() as Button
	check(focused != null and focused.text.begins_with("2"), "D-pad Down must focus second hint")
	await joy(JOY_BUTTON_A)
	check(room.hint_panel == null, "Controller South must activate focused hint")
	check(state.hint_uses == 1, "Focused hint activation must charge exactly once")
	room._save_and_return_to_title()
	await scene_changed
	for frame in range(120):
		await process_frame
	await joy(JOY_BUTTON_DPAD_DOWN)
	var continue_button := root.gui_get_focus_owner() as Button
	check(continue_button != null and continue_button.text == "Continue", "D-pad must navigate from Begin to Continue")
	await joy(JOY_BUTTON_A)
	check(current_scene.scene_file_path.ends_with("prologue.tscn"), "Controller South must activate Continue from title")
	room = current_scene
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("PANELS_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
