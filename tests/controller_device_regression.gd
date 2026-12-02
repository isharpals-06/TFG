extends "res://tests/panels_regression.gd"

func mappings_accept_device(device: int) -> void:
	for action in state.REBINDABLE_ACTIONS + ["ui_accept","ui_cancel","ui_up","ui_down","ui_left","ui_right"]:
		var checked := false
		for binding in InputMap.action_get_events(action):
			if binding is InputEventJoypadButton or binding is InputEventJoypadMotion:
				var event: InputEvent = binding.duplicate()
				event.device = device
				if event is InputEventJoypadButton:
					event.pressed = true
				check(event.is_action_pressed(action),"Controller device %d must match %s" % [device,action])
				checked = true
				break
		check(checked,"Every remappable/menu action must retain a controller binding: " + action)

func joy_at(button: int, device: int) -> void:
	for pressed in [true,false]:
		var event := InputEventJoypadButton.new()
		event.device = device
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
	await settle()

func axis_at(value: float, device: int) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = device
	event.axis = JOY_AXIS_LEFT_X
	event.axis_value = value
	Input.parse_input_event(event)

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	for device in [0,1,3]:
		mappings_accept_device(device)
	for large in [false,true]:
		state.settings["large_text"] = large
		state.story_flags = {"crossed_into_world":true,"beth_awake":true}
		state.inventory.assign(["medallion"])
		state.record_clue("crossing_floodlines")
		state.update_checkpoint("ruins",Vector2(305,275))
		change_scene_to_file("res://src/scenes/prologue.tscn")
		await scene_changed
		room = current_scene
		for device in [1,3]:
			var before: Vector2 = room.traveler.position
			axis_at(1.0,device)
			for frame in range(15):
				await physics_frame
			axis_at(0.0,device)
			await physics_frame
			check(room.traveler.position.distance_to(before) > 3,"A nonzero-device stick must move the traveler")
			check(state.last_input_device == "controller" and room._action_mark("pause") == "Start","Nonzero-device input must update controller prompts")
			var footer_width: float = room.controls_label.get_theme_font("font").get_string_size(room.controls_label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,room.controls_label.get_theme_font_size("font_size")).x
			check(footer_width <= room.controls_label.size.x,"Controller movement/run/look/pause reminders must fit in both text sizes; width=" + str(footer_width))
			await joy_at(JOY_BUTTON_BACK,device)
			check(room.journal_panel != null,"Nonzero-device Back must open the journal")
			await joy_at(JOY_BUTTON_A,device)
			check(room.journal_place_picker.get_popup().visible,"Nonzero-device South must activate menu controls")
			await joy_at(JOY_BUTTON_B,device)
			await joy_at(JOY_BUTTON_B,device)
			check(room.journal_panel == null,"Nonzero-device East must close picker then journal")
			await joy_at(JOY_BUTTON_START,device)
			check(room.pause_panel != null,"Nonzero-device Start must pause")
			await joy_at(JOY_BUTTON_B,device)
			check(room.pause_panel == null and room.traveler.movement_enabled,"Nonzero-device cancel must resume play")
	var remap := InputEventJoypadButton.new()
	remap.device = 3
	remap.button_index = JOY_BUTTON_PADDLE1
	check(state.rebind_action("examine",remap),"Capture a button from controller device three")
	check(state.load_game(),"Controller remap must reload")
	for device in [0,1,3]:
		mappings_accept_device(device)
		remap.device = device
		remap.pressed = true
		check(remap.is_action_pressed("examine"),"Saved remap must work after controller device numbers change")
		state.story_flags["inscription_seen"] = false
		state.journal_entries.erase("gibberish_inscription")
		room.traveler.position = Vector2(78,231)
		await joy_at(JOY_BUTTON_A,device)
		check(not state.story_flags.get("inscription_seen",false),"Replaced controller button must stop examining the world")
		await joy_at(JOY_BUTTON_PADDLE1,device)
		check(state.story_flags.get("inscription_seen",false) and state.journal_entries.has("gibberish_inscription"),"Loaded controller remap must examine and record a world clue on any slot")
	state.reset_input_bindings()
	for device in [0,1,3]:
		mappings_accept_device(device)
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("CONTROLLER_DEVICE_REGRESSION: ","PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
