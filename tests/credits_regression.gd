extends "res://tests/garden_regression.gd"

var menu: Control

func press_button(text: String) -> void:
	for child in menu._view_root.get_children():
		if child is Button and child.text == text:
			child.pressed.emit()
			await process_frame
			await process_frame
			return
	check(false, "Missing credits button: " + text)

func joy(button: int, held_frames := 2) -> void:
	for pressed in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		for frame in range(held_frames if pressed else 2):
			await process_frame

func check_buttons() -> void:
	var rectangles: Array[Rect2] = []
	for child in menu._view_root.get_children():
		if child is Button:
			var bounds: Rect2 = child.get_global_rect()
			check(Rect2(0,0,320,180).encloses(bounds), "Credit button must fit viewport: " + child.text + " " + str(bounds) + " minimum=" + str(child.get_minimum_size()) + " font=" + str(child.get_theme_font_size("font_size")))
			for previous in rectangles:
				check(not previous.intersects(bounds), "Menu buttons must not overlap")
			rectangles.append(bounds)

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	change_scene_to_file("res://src/scenes/main_menu.tscn")
	await scene_changed
	menu = current_scene
	for large in [false, true]:
		state.settings["large_text"] = large
		menu._show_main_menu()
		check_buttons()
		menu._show_credits()
		check_buttons()
		await press_button("Asset credits")
		check(menu._credits_scroll != null, "Asset provenance must open inside the game")
		var provenance: String = menu._credits_scroll.get_child(0).text
		check(provenance.contains("OpenAI") and provenance.contains("traveler_sprite.png") and provenance.contains("departure_model_art.gd"), "Package must contain complete current provenance, including the procedural relief")
		check(provenance.contains("traveler_back_cycle.png") and provenance.contains("traveler_back_idle.png"), "Package provenance must include the rear traveler artwork")
		check(provenance.contains("measuring_vessels_art.gd"), "Package provenance must include the cistern measuring station")
		check(provenance.contains("valley_history_art.gd"), "Package provenance must include the connected valley-history objects")
		check(provenance.contains("archive_lens_art.gd"), "Package provenance must include the Archive instruments and rubbing")
		check_buttons()
		await joy(JOY_BUTTON_DPAD_DOWN, 90)
		check(menu._credits_scroll.scroll_vertical > 20, "Controller must scroll asset credits")
		await joy(JOY_BUTTON_B)
		check(menu._credits_scroll == null, "Controller cancel must return to About")
		await press_button("Engine notices")
		var notices: String = menu._credits_scroll.get_child(0).text
		check(notices.contains(Engine.get_license_text()), "Engine's complete license text must remain available offline")
		for license_text in Engine.get_license_info().values():
			check(notices.contains(str(license_text)), "Every engine-supplied license text must be available")
		for component in Engine.get_copyright_info():
			check(notices.contains(str(component.name)), "Every engine-supplied component notice must be available")
			for part in component.parts:
				for owner in part.copyright:
					check(notices.contains(str(owner)), "Component copyright attribution must be preserved")
		await joy(JOY_BUTTON_DPAD_DOWN, 90)
		check(menu._credits_scroll.scroll_vertical > 20, "Controller must scroll engine notices")
		await joy(JOY_BUTTON_B)
		await joy(JOY_BUTTON_B)
		check(menu._back_action.is_null(), "Cancelling About must return to the main title")
	root.get_node("Soundscape").leave_journey()
	menu.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("CREDITS_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
