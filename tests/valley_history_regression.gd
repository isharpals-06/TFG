extends "res://tests/garden_regression.gd"

const HISTORY := preload("res://src/art/valley_history_art.gd")

func examine_key() -> void:
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.physical_keycode = KEY_E
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
		await process_frame

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	var visits := 0
	for large in [false,true]:
		for id in HISTORY.OBSERVATIONS:
			var entry: Dictionary = HISTORY.OBSERVATIONS[id]
			state.start_new_journey()
			state.settings["large_text"] = large
			state.story_flags = {"beth_awake":true}
			var reached: String = {"waterworks":"reached_waterworks","archive":"reached_archive","highland_refuge":"in_highland_refuge"}[entry.phase]
			state.story_flags[reached] = true
			state.update_checkpoint(entry.phase,entry.position+Vector2(0,30))
			change_scene_to_file("res://src/scenes/prologue.tscn")
			await scene_changed
			room = current_scene
			check(room.phase == entry.phase,"Observation fixture must load the intended room")
			for outline in room.ROOM_GEOMETRY.get_polygons(entry.phase):
				check(not Geometry2D.is_point_in_polygon(entry.position,outline),"History approach must remain outside authored obstacles")
			await walk_to(entry.position)
			for frame in range(3): await process_frame
			check(room._nearest_target().get("id","") == id,"History object must be reachable without another target stealing focus")
			check(room.prompt_label.text.contains("E"),"History prompt must identify examine")
			var inventory: Array = state.inventory.duplicate()
			var progress: Dictionary = state.puzzle_progress.duplicate(true)
			await examine_key()
			check(state.story_flags.get(entry.flag,false),"Examining must mark the observed history")
			check(state.journal_entries.has(entry.clue),"Observed history must be recorded")
			check(room.status_label.text == room._clue_text(entry.clue),"The actual discovery text must appear in the scene")
			var count: int = state.journal_entries.size()
			await examine_key()
			check(state.journal_entries.size() == count,"Re-examining must preserve one journal record")
			check(state.inventory == inventory and state.puzzle_progress == progress,"History must not consume items or change a puzzle")
			check(state.hint_uses == 0 and not state.story_flags.get("ending_revealed",false),"Optional history must not charge hints or reveal the ending")
			check(state.load_game(),"History discovery save must load")
			check(state.story_flags.get(entry.flag,false) and state.journal_entries.has(entry.clue),"Discovery flag and journal must survive Continue")
			change_scene_to_file("res://src/scenes/prologue.tscn")
			await scene_changed
			room = current_scene
			check(room.phase == entry.phase,"Continue must return to the observation's room")
			check(room._get_targets().any(func(target): return target.id == id),"History object must remain available after reading and Continue")
			visits += 1
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("VALLEY_HISTORY_REGRESSION: ","PASS" if failures == 0 else "FAIL"," (",visits," discovery/Continue cases)")
	quit(0 if failures == 0 else 1)
