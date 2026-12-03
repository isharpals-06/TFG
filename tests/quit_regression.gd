extends "res://tests/panels_regression.gd"

func check_dialog_controls(node: Node, bounds: Rect2) -> void:
	for child in node.get_children():
		if child is Control:
			check(bounds.encloses(child.get_global_rect()),"Close-failure controls must fit their panel")
			if child is Label:
				check(child.get_minimum_size().y <= child.size.y+0.1,"Close-failure text must remain fully readable")
		check_dialog_controls(child,bounds)

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.set_script(load("res://tests/support/quit_trace_state.gd"))
	check(not auto_accept_quit,"Native close must not bypass the guarded exit path")
	state.request_quit()
	check(state.finished_quit_requests == 1 and not FileAccess.file_exists(state.SAVE_PATH),"A fresh title can quit without creating a journey")
	var checked := 0
	for large in [false,true]:
		for context in ["journey","hint","title","ending"]:
			state.start_new_journey()
			state.finished_quit_requests = 0
			state.settings["large_text"] = large
			state.settings["reduced_motion"] = true
			state.story_flags = {"beth_awake":true,"crossed_into_world":true}
			state.inventory.assign(["medallion"])
			state.update_checkpoint("ruins",Vector2(305,275))
			if context == "ending":
				state.story_flags["ending_revealed"] = true
				state.journal_entries.append("message_from_past")
			state.save_game()
			var old_primary: String = FileAccess.get_file_as_string(state.SAVE_PATH)
			var old_backup: String = FileAccess.get_file_as_string(state.SAVE_PATH+".bak")
			var scene: String = "main_menu" if context == "title" else ("ending" if context == "ending" else "prologue")
			change_scene_to_file("res://src/scenes/"+scene+".tscn")
			await scene_changed
			room = current_scene
			if context == "hint": room._open_hint_panel()
			if context == "title":
				room._show_controls()
				room.waiting_for_action = "activate"
			await settle()
			var held_hint: Control = room.hint_panel if context == "hint" else null
			var temporary: String = ProjectSettings.globalize_path(state.SAVE_PATH+".tmp")
			check(DirAccess.make_dir_absolute(temporary) == OK,"Create a real isolated save obstruction")
			state.story_flags["ruins_kiln_tag_seen"] = true
			state.journal_entries.append("ruins_kiln_tag")
			if context == "ending": state.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
			if context == "title": room._quit_game()
			else: state.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
			await settle()
			var dialog = state._quit_dialog
			check(is_instance_valid(dialog) and paused and state.finished_quit_requests == 0,"Failed close must retain the session behind a paused retry dialog")
			check(current_scene == room and state.story_flags.get("ruins_kiln_tag_seen",false),"Failed close must retain scene and unwritten progress")
			check(FileAccess.get_file_as_string(state.SAVE_PATH) == old_primary and FileAccess.get_file_as_string(state.SAVE_PATH+".bak") == old_backup,"Failed close must leave healthy primary and backup unchanged")
			check(Rect2(0,0,320,180).encloses(dialog.panel.get_global_rect()),"Close-failure dialog must fit either text size")
			check_dialog_controls(dialog.panel,dialog.panel.get_global_rect())
			state.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
			state.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
			check(paused and state._quit_dialog == dialog,"Focus return must not dismiss or unpause the failed-close dialog")
			if large: await joy(JOY_BUTTON_B)
			else: await key(KEY_ESCAPE)
			check(state._quit_dialog == null and not paused and current_scene == room,"Cancel must keep the same window open and restore its previous pause state")
			if context == "hint":
				check(room.hint_panel == held_hint and not state.journey_active and state.hint_uses == 0,"Cancelling close must preserve the hint panel without charging a hint")
			if context == "title": check(room.waiting_for_action == "activate","Cancelling close must not consume a control capture")
			state.request_quit()
			await settle()
			dialog = state._quit_dialog
			dialog.retry_button.pressed.emit()
			await settle()
			check(state._quit_dialog == dialog and state.finished_quit_requests == 0,"A failed retry must not stack dialogs or exit")
			check(DirAccess.remove_absolute(temporary) == OK,"Remove only the isolated obstruction")
			if large: await joy(JOY_BUTTON_A)
			else: await key(KEY_ENTER)
			check(state.finished_quit_requests == 1 and state.last_save_error.is_empty(),"Successful retry must request the real exit exactly once")
			state._keep_window_open() # The tracing double intercepts only the final process exit.
			check(state.load_game() and state.story_flags.get("ruins_kiln_tag_seen",false) and state.journal_entries.has("ruins_kiln_tag"),"Retry must persist the previously unwritten progress")
			checked += 1
	root.get_node("Soundscape").leave_journey()
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("QUIT_REGRESSION: ","PASS" if failures == 0 else "FAIL"," (",checked," blocked-close/retry cases)")
	quit(0 if failures == 0 else 1)
