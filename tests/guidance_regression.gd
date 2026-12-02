extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	var cases := [
		["ruins", {"first_gate_open":true}, "gate", "gate"],
		["waterworks", {"waterworks_solved":true}, "waterworks_board_note", "inlet plate"],
		["empty_quarter", {"quarter_household_restored":true}, "quarter_bridge_note", "departure model"],
		["empty_quarter", {"quarter_household_restored":true,"quarter_bridge_solved":true}, "quarter_well_stair", "well stair"],
		["reed_causeway", {"causeway_solved":true}, "causeway_village_gate", "waterworks"],
		["reading_room", {"reading_puzzle_solved":true}, "reading_ledger", "lesson book"],
		["reading_room", {"reading_puzzle_solved":true,"reading_lesson_seen":true}, "reading_return", "village"],
		["waterworks", {"waterworks_solved":true,"waterworks_board_solved":true}, "waterworks_exit", "village gate"],
		["cistern_vault", {"cistern_solved":true}, "cistern_record", "ledger"],
		["cistern_vault", {"cistern_solved":true,"cistern_record_seen":true,"cistern_measure_seen":true,"cistern_measure_solved":true}, "cistern_measure_reward", "drawer"],
		["cistern_vault", {"cistern_measure_reward_seen":true}, "cistern_return", "waterworks"],
		["map_chamber", {"map_route_solved":true}, "map_chamber_exit", "gallery arch"],
		["map_chamber", {"map_route_solved":true,"map_chamber_record_seen":true}, "map_chamber_exit", "gallery arch"],
		["archive", {"archive_puzzle_solved":true,"archive_hidden_ledger_seen":true}, "archive_stair", "map chamber"],
		["highland_refuge", {"refuge_guest_book_seen":true,"refuge_carry_bowl":true}, "refuge_place", "set down"],
		["highland_refuge", {"refuge_guest_book_seen":true,"refuge_set_bowl":true}, "refuge_supply_blanket", "blanket"],
		["gallery", {"gallery_lights_solved":true}, "gallery_stair", "stair"],
		["bell_court", {"bell_court_solved":true}, "bell_door", "refuge"],
		["quiet_garden", {"quiet_garden_song_solved":true}, "garden_return", "orchard"],
		["observatory", {"observatory_orrery_solved":true}, "observatory_signal_plate", "signal plate"],
		["observatory", {"observatory_signals_solved":true,"observatory_orrery_solved":true}, "final_inscription", "medallion"],
		["high_steps", {"high_steps_aligned":true}, "steps_door", "upper door"]
	]
	var objective_words := {"gate":"gate","waterworks_board_note":"maintenance","quarter_bridge_note":"bridge","quarter_well_stair":"archive","causeway_village_gate":"channel","reading_ledger":"lesson book","reading_return":"village","waterworks_exit":"quarter","cistern_record":"ledger","cistern_measure_reward":"drawer","cistern_return":"waterworks","map_chamber_exit":"enter","archive_stair":"reflected light","refuge_place":"explore","refuge_supply_blanket":"explore","gallery_stair":"stair","bell_door":"path","garden_return":"orchard","observatory_signal_plate":"signal","final_inscription":"inscription","steps_door":"door"}
	for large in [false,true]:
		state.settings["large_text"] = large
		room.hud.free()
		room._create_hud()
		for entry in cases:
			room.phase = entry[0]
			state.story_flags = entry[1].duplicate()
			room._update_objective()
			check(room.objective_label.text.to_lower().contains(objective_words[entry[2]]),"Completed-stage objective must describe available progress instead of an unread old clue: "+room.phase)
			var font: Font = room.objective_label.get_theme_font("font")
			check(font.get_string_size(room.objective_label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,room.objective_label.get_theme_font_size("font_size")).x <= room.objective_label.size.x,"Completed-stage objective must fit either text size")
			var hint: String = room.HINT_CATALOG.get_hint(room.phase, 3, state.story_flags, state.journal_entries, state.puzzle_progress)
			check(hint.to_lower().contains(entry[3]), "Completed-stage hint must identify next step: " + room.phase)
			var available := false
			for target in room._get_targets():
				available = available or target.id == entry[2]
			check(available, "Hinted interaction must actually exist: " + entry[2])
	room.phase = "observatory"
	state.story_flags = {"ending_revealed":true,"observatory_signals_solved":true,"observatory_orrery_solved":true}
	room._update_objective()
	check(room.objective_label.text == "The world remembers","Completed ending must take priority over an unread chart")
	for level in [1,2,3]:
		var hint: String = room.HINT_CATALOG.get_hint(room.phase,level,state.story_flags,state.journal_entries,state.puzzle_progress)
		check(not hint.contains("medallion"),"Completed ending must not ask the player to activate an unavailable inscription")
	check(room.HINT_CATALOG.get_hint(room.phase,3,state.story_flags,state.journal_entries,state.puzzle_progress).contains("Notes"),"Post-ending guidance must point to the saved message")
	room.phase = "empty_quarter"
	state.story_flags = {"quarter_household_restored":true}
	check(room._initial_status_for_phase().contains("model"), "Resumed village must describe new model stage")
	room.phase = "observatory"
	state.story_flags = {"observatory_chart_seen":true,"observatory_orrery_solved":true}
	check(room._initial_status_for_phase().contains("signal"), "Resumed observatory must describe signals before inscription")
	room.phase = "cistern_vault"
	state.story_flags = {"cistern_measure_seen":true}
	check(room._initial_status_for_phase().contains("vessels"), "Resumed measuring lesson must describe vessels")
	# The gallery permits experimentation without first examining its mural.
	# Exercise the real completion and fresh-scene reload, not just flag fixtures.
	for large in [false,true]:
		state.start_new_journey()
		state.settings["large_text"] = large
		state.story_flags = {"beth_awake":true,"reached_gallery":true}
		state.update_checkpoint("gallery",Vector2(320,310))
		change_scene_to_file("res://src/scenes/prologue.tscn")
		await scene_changed
		room = current_scene
		for side in ["west","center","east"]:
			for turn in range({"west":0,"center":2,"east":3}[side]):
				await interact("gallery_mirror_"+side)
		check(state.story_flags.get("gallery_lights_solved",false) and not state.story_flags.get("gallery_mural_seen",false),"Actual gallery actions must complete without the mural being read")
		check(room.objective_label.text == "Follow the stair below","A real completion must immediately replace the unread-clue objective")
		check(state.load_game(),"Completed gallery save must load")
		change_scene_to_file("res://src/scenes/prologue.tscn")
		await scene_changed
		room = current_scene
		check(room.objective_label.text == "Follow the stair below","Continue must preserve forward guidance without inventing a clue read")
		check(not state.story_flags.get("gallery_mural_seen",false) and not state.journal_entries.has("gallery_reflection_map"),"Guidance must not award unread observations")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("GUIDANCE_REGRESSION: ", "PASS" if failures == 0 else "FAIL"," (",cases.size()*2," objective/hint cases; 2 gallery completion/reload cases)")
	quit(0 if failures == 0 else 1)
