extends "res://tests/garden_regression.gd"

func send_key(code: Key, pressed: bool, echo: bool = false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	event.echo = echo
	Input.parse_input_event(event)

func motion_noise() -> void:
	for strength in [0.75, 0.0]:
		var motion := InputEventJoypadMotion.new()
		motion.axis = JOY_AXIS_LEFT_X
		motion.axis_value = strength
		Input.parse_input_event(motion)

func burst(code: Key) -> void:
	# A controller or another held key can deliver more than one event in a frame.
	send_key(code, true)
	send_key(code, true, true)
	motion_noise()
	send_key(KEY_F20, true)
	send_key(KEY_F20, false)
	send_key(code, false)
	await process_frame
	await process_frame

func pad_burst(button: int) -> void:
	for pressed in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		motion_noise()
	await process_frame
	await process_frame

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "reached_orchard": true, "orchard_mural_seen": true}
	state.update_checkpoint("orchard", Vector2(235, 210))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	for target in room._get_targets():
		if target.id == "sluice_west":
			room.traveler.position = target.position
	var before: int = room._get_valve_orientation("west")
	await burst(KEY_SPACE)
	check(room._get_valve_orientation("west") == (before + 1) % 4, "One activation plus unrelated same-frame events must turn a sluice exactly once")
	var angle_before: float = room.camera_target_rotation
	await burst(KEY_C)
	check(is_equal_approx(room.camera_target_rotation, angle_before + PI / 2), "One camera press must turn exactly once within a multi-event frame")
	var snap_before: bool = room.camera_snap
	await burst(KEY_V)
	check(room.camera_snap != snap_before, "Camera snap must toggle once despite echo and motion events")
	var zoom_before: float = room.camera_zoom
	await burst(KEY_EQUAL)
	check(is_equal_approx(room.camera_zoom, zoom_before + 0.05), "Zoom must advance exactly one step per press")
	await burst(KEY_MINUS)
	check(is_equal_approx(room.camera_zoom, zoom_before), "Zoom out must also advance exactly one step")
	before = room._get_valve_orientation("west")
	await pad_burst(JOY_BUTTON_X)
	check(room._get_valve_orientation("west") == (before + 1) % 4, "Controller activation must ignore concurrent stick events")
	for entry in [[KEY_H, "hint_panel"], [KEY_J, "journal_panel"], [KEY_I, "inventory_panel"], [KEY_ESCAPE, "pause_panel"]]:
		await burst(entry[0])
		check(room.get(entry[1]) != null, "Unrelated same-frame events must not close a newly opened " + entry[1])
		if room.get(entry[1]) != null:
			await burst(entry[0])
			check(room.get(entry[1]) == null, "A second deliberate press must close " + entry[1])
		for frame in range(25):
			await process_frame
	check(state.hint_uses == 0, "Input bursts must not accidentally buy hints")
	for level in range(1, 4):
		await burst(KEY_H)
		var uses_before: int = state.hint_uses
		var points_before: int = state.total_hint_points
		var cost: int = state.hint_cost(level)
		await burst(KEY_1 + level - 1)
		check(state.hint_uses == uses_before + 1 and state.total_hint_points == points_before + cost, "Hint shortcut must charge its displayed cost exactly once")
		check(room.hint_panel == null, "Hint shortcut must close its panel")
		for frame in range(25):
			await process_frame
	var custom := InputEventKey.new()
	custom.physical_keycode = KEY_F10
	check(state.rebind_action("activate", custom), "Custom activation setup must succeed")
	before = room._get_valve_orientation("west")
	await burst(KEY_F10)
	check(room._get_valve_orientation("west") == (before + 1) % 4, "Remapped activation must retain one-event dispatch")
	state.reset_input_bindings()
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("INPUT_DISPATCH_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
