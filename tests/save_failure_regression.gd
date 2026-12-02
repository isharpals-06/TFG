extends "res://tests/panels_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	for large in [false, true]:
		state.start_new_journey()
		state.settings["large_text"] = large
		state.settings["reduced_motion"] = true
		state.story_flags = {"crossed_into_world": true, "beth_awake": true}
		state.add_item("medallion")
		state.record_clue("crossing_floodlines")
		state.update_checkpoint("ruins", Vector2(305,275))
		state.save_game()
		var old_primary := FileAccess.get_file_as_string(state.SAVE_PATH)
		var old_backup := FileAccess.get_file_as_string(state.SAVE_PATH + ".bak")
		change_scene_to_file("res://src/scenes/prologue.tscn")
		await scene_changed
		room = current_scene
		var temporary: String = ProjectSettings.globalize_path(state.SAVE_PATH + ".tmp")
		check(DirAccess.make_dir_absolute(temporary) == OK, "Create a real filesystem obstruction at the temporary save path")
		state.story_flags["ruins_kiln_tag_seen"] = true
		state.journal_entries.append("ruins_kiln_tag")
		room._open_pause_menu()
		room._save_and_return_to_title()
		await settle()
		check(current_scene == room and room.pause_panel != null, "Failed save-and-return must keep the live journey open")
		check(not state.last_save_error.is_empty(), "A failed disk write must report failure")
		check(room.pause_save_warning.visible and room.status_label.text.contains("Progress not saved"), "Failure must be visible in the pause menu and journey status")
		var bounds: Rect2 = room.pause_panel.get_global_rect()
		check(Rect2(0,0,320,180).encloses(bounds), "Save-failure pause panel must fit both text sizes: " + str(bounds))
		check(bounds.encloses(room.pause_save_warning.get_global_rect()), "Save warning must fit the pause panel")
		check(room.pause_save_warning.get_minimum_size().y <= room.pause_save_warning.size.y, "Every warning line must remain readable")
		check(FileAccess.get_file_as_string(state.SAVE_PATH) == old_primary and FileAccess.get_file_as_string(state.SAVE_PATH + ".bak") == old_backup, "A temporary-write failure must preserve both healthy saves")
		check(state.story_flags.get("ruins_kiln_tag_seen",false), "Unwritten live progress must remain in memory for retry")
		await key(KEY_ESCAPE)
		check(room.pause_panel == null and room.traveler.movement_enabled, "Player must be able to resume after a failed save")
		check(DirAccess.remove_absolute(temporary) == OK, "Remove only the isolated test obstruction")
		state.save_game()
		check(state.last_save_error.is_empty() and not room.status_label.text.contains("Progress not saved"), "Successful retry must clear the visible failure state")
		check(state.load_game() and state.story_flags.get("ruins_kiln_tag_seen",false), "Retry must persist the previously unwritten progress")
		room._open_pause_menu()
		room._save_and_return_to_title()
		await scene_changed
		check(current_scene.scene_file_path.ends_with("main_menu.tscn"), "Successful save-and-return must still reach title")
		state.story_flags["ending_revealed"] = true
		state.journal_entries.append("message_from_past")
		state.update_checkpoint("observatory",Vector2(320,232))
		check(DirAccess.make_dir_absolute(temporary) == OK, "Create isolated ending-save obstruction")
		state.save_game()
		change_scene_to_file("res://src/scenes/ending.tscn")
		await scene_changed
		var ending := current_scene
		check(ending.save_warning.visible, "Ending must carry a failed reveal-save warning into view")
		ending._return_to_title()
		await settle()
		check(current_scene == ending and ending.save_warning.visible, "Failed ending Return must keep the live ending open for retry")
		check(Rect2(0,0,320,180).encloses(ending.save_warning.get_global_rect()), "Ending save warning must fit both text sizes")
		check(DirAccess.remove_absolute(temporary) == OK, "Remove isolated ending-save obstruction")
		ending._return_to_title()
		await scene_changed
		check(state.load_game() and state.story_flags.get("ending_revealed",false) and state.journal_entries.has("message_from_past"), "Ending retry must preserve the reveal and journal message")
	root.get_node("Soundscape").leave_journey()
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("SAVE_FAILURE_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
