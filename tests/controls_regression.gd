extends "res://tests/panels_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"crossed_into_world": true}
	state.add_item("medallion")
	state.record_clue("crossing_floodlines")
	state.update_checkpoint("ruins", Vector2(48, 230))
	state.save_game()
	change_scene_to_file("res://src/scenes/main_menu.tscn")
	await scene_changed
	var menu := current_scene
	for large in [false, true]:
		state.settings["large_text"] = large
		menu._show_controls()
		await settle()
		var first: Control = root.gui_get_focus_owner()
		check(first is Button and first.text == "Change", "Controls must start at the first editable row")
		var rows: Array[Button] = []
		for child in menu._view_root.find_children("*", "Button", true, false):
			if child.text == "Change":
				rows.append(child)
		check(rows.size() == state.REBINDABLE_ACTIONS.size(), "Every journey action must have a control row")
		for index in range(rows.size()):
			var row := rows[index].get_parent()
			check(row.size.y <= 18, "Control rows must stay compact in both text sizes")
			check(row.get_child(0).text.contains(" / "), "Rows must show keyboard and controller bindings together")
			if index > 0:
				await joy(JOY_BUTTON_DPAD_DOWN)
			check(root.gui_get_focus_owner() == rows[index], "D-pad must reach every remapping row in order")
		var scroll: ScrollContainer = rows[0].get_parent().get_parent().get_parent()
		check(scroll.scroll_vertical > 0, "Focused lower control rows must scroll into view")
		check(scroll.get_global_rect().encloses(rows[-1].get_global_rect()), "Last focused control must be visible")
		menu._show_controls()
		await settle()
		await key(KEY_ENTER)
		check(menu.waiting_for_action == "move_left", "Accept must begin remapping the focused action")
		await key(KEY_K)
		check(state.get_binding_text("move_left", "keyboard") == "K", "A captured key must replace the movement binding")
		check(state.get_binding_text("move_left", "controller") == "Left Stick Left", "Key changes must retain controller axes")
		menu._begin_rebind("examine")
		await joy(JOY_BUTTON_PADDLE1)
		check(state.get_binding_text("examine", "keyboard") == "E", "Pad changes must retain keyboard bindings")
		menu._begin_rebind("examine")
		await key(KEY_Q)
		check(state.get_binding_text("examine", "keyboard") == "Q", "Both device changes must coexist")
		menu._begin_rebind("examine")
		await key(KEY_F)
		check(state.get_binding_text("examine", "keyboard") == "Q", "Conflicting controls must leave the previous binding intact")
		menu._begin_rebind("examine")
		await key(KEY_ESCAPE)
		check(menu.waiting_for_action.is_empty() and state.get_binding_text("examine", "keyboard") == "Q", "Escape must cancel without changing controls")
		check(state.load_game(), "Custom controls must load with the journey")
		check(state.get_binding_text("move_left", "keyboard") == "K" and state.get_binding_text("examine", "keyboard") == "Q", "Reload must retain custom keys")
		check(state.input_bindings.examine.joy_button == JOY_BUTTON_PADDLE1, "Reload must retain the custom pad button")
		menu._begin_rebind("run")
		menu._reset_controls()
		await settle()
		check(menu.waiting_for_action.is_empty(), "Reset must cancel a pending input capture")
		check(state.input_bindings.is_empty(), "Reset must remove saved overrides")
		check(state.get_binding_text("move_left", "keyboard") == "A" and state.get_binding_text("examine", "keyboard") == "E", "Reset must restore keyboard defaults")
		check(state.get_binding_text("examine", "controller") == "South", "Reset must restore controller defaults")
		var old_key := InputEventKey.new()
		old_key.physical_keycode = KEY_K
		old_key.pressed = true
		check(not old_key.is_action_pressed("move_left"), "Reset must remove custom keys from the live input map")
		var old_button := InputEventJoypadButton.new()
		old_button.button_index = JOY_BUTTON_PADDLE1
		old_button.pressed = true
		check(not old_button.is_action_pressed("examine"), "Reset must remove custom pad buttons from the live input map")
		check(InputMap.action_get_events("move_left").size() == 3 and InputMap.action_get_events("examine").size() == 2, "Repeated resets must restore exact default event sets")
		check(state.load_game() and state.input_bindings.is_empty(), "Reset must persist through reload")
		check(state.inventory.has("medallion") and state.journal_entries.has("crossing_floodlines") and state.checkpoint_phase == "ruins", "Control changes must preserve the saved journey")
		await joy(JOY_BUTTON_B)
		check(not menu._back_action.is_valid(), "Controller cancel must return from Controls to title")
		menu._show_settings()
		await key(KEY_ESCAPE)
		check(not menu._back_action.is_valid(), "Escape must return from Settings to title")
		menu._show_identity_choice()
		await joy(JOY_BUTTON_B)
		check(not menu._back_action.is_valid(), "Controller cancel must return from traveler choice to title")
		menu._show_new_journey_confirmation(0)
		await key(KEY_ESCAPE)
		check(menu._back_action.is_valid() and state.inventory.has("medallion"), "Cancelling replacement must return to traveler choice and keep the save")
		await key(KEY_ESCAPE)
		check(not menu._back_action.is_valid(), "Second cancel must return to title")
		menu._show_controls()
		menu._begin_rebind("examine")
		menu._show_main_menu()
		await key(KEY_Q)
		check(menu.waiting_for_action.is_empty() and state.get_binding_text("examine", "keyboard") == "E", "Leaving Controls must cancel capture before later keys arrive")
	# Exercise every remappable keyboard action against Godot's actual event map.
	for index in range(state.REBINDABLE_ACTIONS.size()):
		var action: String = state.REBINDABLE_ACTIONS[index]
		var event := InputEventKey.new()
		event.physical_keycode = KEY_F1 + index
		event.pressed = true
		check(state.rebind_action(action, event), "Every journey action must accept a free custom key: " + action)
		check(event.is_action_pressed(action), "Physical custom event must map to its action: " + action)
	check(state.load_game(), "Complete custom control set must reload")
	for index in range(state.REBINDABLE_ACTIONS.size()):
		var event := InputEventKey.new()
		event.physical_keycode = KEY_F1 + index
		event.pressed = true
		check(event.is_action_pressed(state.REBINDABLE_ACTIONS[index]), "Every custom mapping must survive reload")
	state.reset_input_bindings()
	var examine_event := InputEventKey.new()
	examine_event.physical_keycode = KEY_Q
	check(state.rebind_action("examine", examine_event), "Prepare custom examine for runtime check")
	menu._continue_journey()
	await scene_changed
	room = current_scene
	await key(KEY_E)
	check(not state.story_flags.get("beth_awake", false), "Replaced examine key must stop triggering the world")
	await key(KEY_Q)
	check(state.story_flags.get("beth_awake", false), "Custom physical key must reach the world interaction")
	check(room._action_mark("examine") == "Q", "Journey prompts must use the custom key")
	state.reset_input_bindings()
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("CONTROLS_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
