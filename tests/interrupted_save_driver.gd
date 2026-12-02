extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	var phase := OS.get_environment("TFW_SAVE_STOP_PHASE")
	if not ["temporary", "rotated", "promoted"].has(phase):
		quit(2)
		return
	if OS.get_environment("TFW_SAVE_MODE") == "write":
		state.set_script(load("res://tests/support/interrupted_save_state.gd"))
		state.start_new_journey()
		state.story_flags = {"crossed_into_world":true,"beth_awake":true}
		state.inventory.assign(["medallion","stone_chip"])
		state.selected_item_id = "stone_chip"
		state.journal_entries.assign(["gibberish_inscription"])
		state.puzzle_progress = {"first_gate":1}
		state.hint_uses = 3
		state.total_hint_points = 7
		state.local_hint_points = 4
		state.update_checkpoint("ruins",Vector2(285,275))
		state.save_game()
		state.story_flags = {"crossed_into_world":true,"beth_awake":true,"first_gate_open":true,"reached_observatory":true,"observatory_signals_solved":true,"ending_revealed":true}
		state.inventory.assign(["medallion","river_glass"])
		state.selected_item_id = "river_glass"
		state.journal_entries.assign(["gibberish_inscription","message_from_past"])
		state.puzzle_progress = {"first_gate":3,"observatory_signals":21}
		state.hint_uses = 22
		state.total_hint_points = 176
		state.local_hint_points = 0
		state.update_checkpoint("observatory",Vector2(320,232))
		state.stop_after_phase = phase
		state.save_game()
		check(false,"Writer must pause at its requested physical save phase")
	else:
		var ended := phase == "promoted"
		check(state.load_game(),"A fresh process must load the interrupted save")
		check(state.checkpoint_phase == ("observatory" if ended else "ruins"),"Recovery must select the complete old or new checkpoint")
		check(state.inventory == (["medallion","river_glass"] if ended else ["medallion","stone_chip"]),"Recovery must retain a coherent inventory")
		check(state.selected_item_id == ("river_glass" if ended else "stone_chip"),"Selected keepsake must match recovered inventory")
		check(state.hint_uses == (22 if ended else 3) and state.total_hint_points == (176 if ended else 7) and state.local_hint_points == (0 if ended else 4),"Hint counters must belong to one complete snapshot")
		check(state.puzzle_progress.get("first_gate",0) == (3 if ended else 1),"Puzzle progress must belong to the recovered snapshot")
		check(bool(state.story_flags.get("ending_revealed",false)) == ended and state.journal_entries.has("message_from_past") == ended,"Ending flag and journal message must recover together")
		change_scene_to_file("res://src/scenes/main_menu.tscn")
		await scene_changed
		current_scene._continue_journey()
		await scene_changed
		check(current_scene.scene_file_path.ends_with("ending.tscn" if ended else "prologue.tscn"),"Fresh-process Continue must restore the matching scene")
		if not ended:
			check(current_scene.phase == "ruins" and current_scene.traveler.movement_enabled,"Unfinished recovered journey must remain playable")
		root.get_node("Soundscape").leave_journey()
		current_scene.queue_free()
		await process_frame
		OS.delay_msec(100)
		await process_frame
		print("INTERRUPTED_SAVE_RECOVERY: ","PASS" if failures == 0 else "FAIL"," (",phase,")")
	quit(0 if failures == 0 else 1)
