extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.set_script(load("res://tests/support/save_trace_state.gd"))
	var checked := 0
	for reduced in [false,true]:
		for large in [false,true]:
			state.start_new_journey()
			state.settings["reduced_motion"] = reduced
			state.settings["large_text"] = large
			state.story_flags = {"beth_awake":true,"reached_observatory":true,"observatory_orrery_solved":true,"observatory_signals_solved":true}
			state.inventory.assign(["medallion"])
			state.selected_item_id = "medallion"
			state.hint_uses = 16 if large else 0
			state.total_hint_points = 80 if large else 0
			state.update_checkpoint("observatory", Vector2(320,232))
			state.save_game()
			change_scene_to_file("res://src/scenes/prologue.tscn")
			await scene_changed
			room = current_scene
			state.committed_snapshots.clear()
			room._activate_target()
			var saw_partial := false
			var saw_full_before_commit := false
			var premature_record := false
			for frame in range(1500):
				await process_frame
				if current_scene == null:
					await scene_changed
				if current_scene.scene_file_path.ends_with("ending.tscn"):
					break
				if room.inscription_label != null:
					premature_record = premature_record or (not state.story_flags.get("ending_revealed",false) and state.journal_entries.has("message_from_past"))
					var text: String = room.inscription_label.text
					saw_partial = saw_partial or (text != room.FINAL_INSCRIPTION and text != room.JOURNAL_CATALOG.INSCRIPTION_RUBBING)
					saw_full_before_commit = saw_full_before_commit or (text == room.FINAL_INSCRIPTION and not state.story_flags.get("ending_revealed",false))
			check(current_scene.scene_file_path.ends_with("ending.tscn"), "Actual inscription sequence must reach the ending")
			await process_frame
			check_ending_layout()
			check(saw_partial != reduced, "Only normal motion should animate intermediate inscription text")
			check(saw_full_before_commit, "Full inscription must have a reading pause before completion commits")
			check(not premature_record, "Animation must not add the journal message before completing the reveal")
			var snapshots: Array[String] = state.committed_snapshots.duplicate()
			var saw_unrevealed := false
			var saw_completed := false
			for snapshot in snapshots:
				var data: Dictionary = JSON.parse_string(snapshot)
				var ended: bool = data.get("story_flags",{}).get("ending_revealed",false)
				var recorded: bool = data.get("journal_entries",[]).has("message_from_past")
				check(ended == recorded, "Every committed ending snapshot must pair the reveal flag with its journal message")
				saw_unrevealed = saw_unrevealed or not ended
				saw_completed = saw_completed or ended
				var file := FileAccess.open(state.SAVE_PATH, FileAccess.WRITE)
				file.store_string(snapshot)
				file.close()
				change_scene_to_file("res://src/scenes/main_menu.tscn")
				await scene_changed
				current_scene._continue_journey()
				await scene_changed
				if ended:
					check(current_scene.scene_file_path.ends_with("ending.tscn") and state.journal_entries.has("message_from_past"), "Completed snapshot must Continue to ending with message retained")
				else:
					check(current_scene.scene_file_path.ends_with("prologue.tscn"), "Interrupted reveal must return to the observatory")
					check(current_scene.traveler.movement_enabled and not current_scene.transitioning, "Interrupted reveal must return control")
					check(not state.journal_entries.has("message_from_past"), "Interrupted reveal must not expose the journal message early")
					var can_replay := false
					for target in current_scene._get_targets():
						can_replay = can_replay or target.id == "final_inscription"
					check(can_replay and state.selected_item_id == "medallion", "Interrupted reveal must remain replayable")
				await process_frame
				checked += 1
			check(saw_unrevealed and saw_completed, "Sequence must commit both a replayable start and a completed ending")
			print("INSCRIPTION_SNAPSHOTS: reduced=", reduced, " large=", large, " (", snapshots.size(), ")")
	root.get_node("Soundscape").leave_journey()
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("INSCRIPTION_SAVE_REGRESSION: ", "PASS" if failures == 0 else "FAIL", " (", checked, " snapshots)")
	quit(0 if failures == 0 else 1)

func check_ending_layout() -> void:
	var labels := 0
	var previous_bottom := 0.0
	for child in current_scene.get_children():
		if child is Label and child.is_visible_in_tree():
			var bounds: Rect2 = child.get_global_rect()
			check(Rect2(0, 0, 320, 148).encloses(bounds), "Ending text must fit above its return button")
			check(absf(bounds.get_center().x - 160.0) < 0.5, "Ending text must stay centered")
			check(bounds.position.y >= previous_bottom, "Ending reading areas must not overlap")
			check(child.get_minimum_size().y <= child.size.y, "Ending must show every wrapped line")
			previous_bottom = bounds.end.y
			labels += 1
	check(labels == 3, "Ending must retain the inscription, Beth note and answering light")
