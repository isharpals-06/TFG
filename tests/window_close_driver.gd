extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func phase(text: String) -> void:
	var file := FileAccess.open("user://window_close_test_phase.txt",FileAccess.WRITE)
	file.store_string(text)
	file.close()

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	var state := root.get_node("RunState")
	if auto_accept_quit:
		push_error("Native close must use the guarded exit path")
		quit(2)
		return
	var mode := OS.get_environment("TFW_CLOSE_CASE")
	if mode == "verify":
		if not state.load_game() or not state.story_flags.get("ruins_kiln_tag_seen",false) or not state.journal_entries.has("ruins_kiln_tag"):
			push_error("Native exit did not persist the latest progress")
			quit(2)
			return
		print("WINDOW_CLOSE_VERIFY: PASS")
		quit()
		return
	if mode != "fresh":
		state.start_new_journey()
		state.settings["ambient_audio"] = false
		state.story_flags = {"beth_awake":true,"crossed_into_world":true}
		state.inventory.assign(["medallion"])
		state.update_checkpoint("ruins",Vector2(305,275))
		state.save_game()
	var old_primary: String = FileAccess.get_file_as_string(state.SAVE_PATH) if FileAccess.file_exists(state.SAVE_PATH) else ""
	var old_backup: String = FileAccess.get_file_as_string(state.SAVE_PATH+".bak") if FileAccess.file_exists(state.SAVE_PATH+".bak") else ""
	if mode == "blocked":
		if DirAccess.make_dir_absolute(ProjectSettings.globalize_path(state.SAVE_PATH+".tmp")) != OK:
			push_error("Could not create isolated close-test obstruction")
			quit(2)
			return
	if mode != "fresh":
		state.story_flags["ruins_kiln_tag_seen"] = true
		state.journal_entries.append("ruins_kiln_tag")
	change_scene_to_file("res://src/scenes/main_menu.tscn" if mode == "fresh" else "res://src/scenes/prologue.tscn")
	await scene_changed
	root.title = "The Forgotten World - Close Probe"
	var window_info := FileAccess.open("user://window_close_native.json",FileAccess.WRITE)
	window_info.store_string(JSON.stringify({"handle":str(DisplayServer.window_get_native_handle(DisplayServer.WINDOW_HANDLE)),"process_id":OS.get_process_id()}))
	window_info.close()
	phase("READY")
	var blocked_seen := false
	for frame in range(12000):
		await process_frame
		OS.delay_msec(2)
		if mode == "blocked" and not blocked_seen and is_instance_valid(state._quit_dialog):
			if state.last_save_error.is_empty() or FileAccess.get_file_as_string(state.SAVE_PATH) != old_primary or FileAccess.get_file_as_string(state.SAVE_PATH+".bak") != old_backup:
				push_error("Blocked native close altered healthy saves or failed to report its error")
				phase("FAILED")
				quit(2)
				return
			blocked_seen = true
			phase("BLOCKED")
	push_error("Native close probe timed out")
	quit(2)
