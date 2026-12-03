extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	for binding in [["examine",KEY_Q],["activate",KEY_R]]:
		var event := InputEventKey.new()
		event.physical_keycode = binding[1]
		check(state.rebind_action(binding[0],event),"Prepare custom prompt binding")
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	var seen := {}
	var solved := {}
	for flag in room.JOURNAL_CATALOG.AUTO_RECORDED_CLUES:
		if flag.ends_with("_seen"):
			seen[flag] = true
		else:
			solved[flag] = true
	solved["first_gate_open"] = true
	var partial: Dictionary = seen.duplicate()
	for flag in ["beth_awake","waterworks_solved","quarter_household_restored","cistern_solved","archive_puzzle_solved","observatory_orrery_solved","quiet_garden_restored"]:
		partial[flag] = true
	var complete := solved.duplicate()
	complete.merge(seen)
	var covered := {}
	var checked := 0
	for flags in [{},partial,solved,complete,{"cistern_solved":true,"cistern_record_seen":true},{"cistern_solved":true,"cistern_record_seen":true,"cistern_measure_seen":true,"cistern_measure_solved":true}]:
		for place in state.SAVE_PHASES:
			room.phase = place
			state.story_flags = flags.duplicate()
			state.story_flags["reached_bell_court"] = true
			state.inventory.assign(["medallion","river_glass","mirror_shard","seed_pod"] if not flags.is_empty() else [])
			state.selected_item_id = "medallion" if not state.inventory.is_empty() else ""
			state.journal_entries.assign(["archive_second_image"])
			for target in room._get_targets():
				room.traveler.position = target.position
				var actual: String = room._nearest_target().get("id","")
				room.prompt_label.text = "STALE"
				room._update_prompt()
				var text: String = room.prompt_label.text
				check(not text.is_empty() and not text.contains("STALE"),"Every available target must supply a current prompt: " + place + "/" + actual)
				var dual := actual.begins_with("waterworks_board_") and actual != "waterworks_board_note"
				dual = dual or actual.begins_with("quarter_figure_") or actual.begins_with("cistern_jug_") or (actual.begins_with("observatory_signal_") and actual != "observatory_signal_plate")
				dual = dual or actual.begins_with("lens_")
				dual = dual or actual.begins_with("sluice_") or actual.begins_with("gallery_mirror_") or actual.begins_with("steps_vane_") or actual.begins_with("observatory_arm_")
				dual = dual or ["quarter_bridge_cross","quarter_bridge_reset","cistern_measure_reset","gate"].has(actual)
				if dual:
					check(text.contains("Q") and text.contains("R"),"Puzzle control prompt must show both custom actions: " + actual)
				covered[actual] = true
				checked += 1
	for required in ["gate","waterworks_board_note","waterworks_board_8","quarter_bridge_note","quarter_figure_3","quarter_bridge_cross","quarter_bridge_reset","observatory_signal_plate","observatory_signal_4","cistern_measure_notice","cistern_jug_2","cistern_measure_reset","cistern_measure_reward"]:
		check(covered.has(required),"Prompt scenarios must cover " + required)
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("PROMPT_REGRESSION: ","PASS" if failures == 0 else "FAIL"," (",covered.size()," targets, ",checked," states)")
	quit(0 if failures == 0 else 1)
