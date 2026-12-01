extends "res://tests/panels_regression.gd"

func check_panel(panel: Control, name: String) -> void:
	var bounds := panel.get_global_rect()
	check(bounds.position.x >= 0 and bounds.position.y >= 0 and bounds.end.x <= 320.5 and bounds.end.y <= 180.5, name + " must fit viewport: " + str(bounds))
	for child in panel.find_children("*", "Button", true, false):
		var button := child as Button
		var text_width := button.get_theme_font("font").get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
		check(text_width <= button.size.x - 4.0, name + " button text must fit: " + button.text)
		check(bounds.encloses(button.get_global_rect()), name + " button must fit panel: " + button.text)

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "crossed_into_world": true}
	for item in ["medallion", "moss_button", "stone_chip", "old_bead"]:
		state.add_item(item)
	for clue in ["gibberish_inscription", "cistern_measuring_lesson", "observatory_signal_pattern", "reading_lesson"]:
		state.record_clue(clue)
	state.update_checkpoint("ruins", Vector2(285, 275))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	for large in [false, true]:
		state.settings["large_text"] = large
		for pending in ["", "mirror_shard"]:
			room.pending_pickup_id = pending
			room._open_inventory()
			await settle()
			for item in state.inventory:
				room._select_inventory_item(item)
				await process_frame
				await process_frame
				check_panel(room.inventory_panel, "Inventory large=%s pending=%s" % [large, pending])
			room._close_inventory()
			await settle()
		for extra in ["seed_pod", "river_glass", "mirror_shard"]:
			state.remove_item(state.inventory[3])
			state.add_item(extra)
			room.pending_pickup_id = "old_bead"
			room._open_inventory()
			await settle()
			room._select_inventory_item(extra)
			await process_frame
			await process_frame
			check_panel(room.inventory_panel, "Full swap inventory with " + extra)
			room._close_inventory()
			await settle()
		room._open_journal()
		await settle()
		check_panel(room.journal_panel, "Journal large=" + str(large))
		room._close_journal()
		await settle()
		room._open_hint_panel()
		await settle()
		check_panel(room.hint_panel, "Hints large=" + str(large))
		room._close_hint_panel()
		await settle()
		room._open_pause_menu()
		await settle()
		check_panel(room.pause_panel, "Pause large=" + str(large))
		room._close_pause_menu()
		await settle()
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("LAYOUT_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
