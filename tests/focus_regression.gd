extends "res://tests/garden_regression.gd"

func focus_out() -> void:
	state.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)

func focus_in() -> void:
	state.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	await process_frame

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake":true,"reached_orchard":true}
	state.update_checkpoint("orchard",Vector2(320,280))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	await key(KEY_D,true)
	await key(KEY_W,true)
	for frame in range(6): await process_frame
	check(Input.is_action_pressed("move_right"),"Prepare held movement before losing focus")
	var mark := Node2D.new()
	room.add_child(mark)
	var tween: Tween = mark.create_tween()
	tween.tween_property(mark,"position:x",100.0,2.0)
	var audio := root.get_node("Soundscape")
	audio.play_event("complete")
	var ambience: AudioStreamPlayer = audio._ambience_players[audio._active_ambience_index]
	var stream_before: AudioStream = ambience.stream
	focus_out()
	focus_out() # Repeated events must not overwrite the previous unpaused state.
	var before_time: float = state.seconds_played
	var before_save_time: float = state.seconds_since_autosave
	var before_position: Vector2 = room.traveler.position
	var before_tween: Vector2 = mark.position
	state._process(60.0)
	for frame in range(30): await process_frame
	check(paused and state._focus_suspended,"Losing focus must suspend the scene tree")
	check(state.seconds_played == before_time and state.seconds_since_autosave == before_save_time,"Unfocused frames must not count playtime or autosave time")
	check(room.traveler.position == before_position and mark.position == before_tween,"Movement and a bound story tween must freeze")
	check(ambience.stream_paused and audio._effect_player.stream_paused,"Ambience and event audio must pause with the scene")
	check(not Input.is_action_pressed("move_right") and not Input.is_action_pressed("move_up"),"Focus loss must clear held keyboard action strengths")
	var stick := InputEventJoypadMotion.new()
	stick.device = 3
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = 1.0
	Input.parse_input_event(stick)
	await process_frame
	focus_in()
	check(not paused and not state._focus_suspended,"Returning focus must restore the former tree state")
	check(not ambience.stream_paused and ambience.stream == stream_before,"Focus return must unpause the same ambience stream")
	check(not Input.is_action_pressed("move_right"),"Returning focus must clear controller input received while suspended")
	for frame in range(12): await process_frame
	check(room.traveler.position == before_position,"Released input must not restart walking after focus returns")
	check(mark.position.x > before_tween.x and state.seconds_played > before_time,"Story tween and active playtime must resume")
	await key(KEY_D,false)
	await key(KEY_W,false)
	await key(KEY_D,true)
	await key(KEY_W,true)
	for frame in range(6): await process_frame
	check(room.traveler.position.x > before_position.x,"A fresh movement press must work after resuming")
	await key(KEY_D,false)
	await key(KEY_W,false)
	for panel in ["journal","hint","inventory","pause"]:
		match panel:
			"journal": room._open_journal()
			"hint": room._open_hint_panel()
			"inventory": room._open_inventory()
			"pause": room._open_pause_menu()
		for frame in range(30): await process_frame
		var held_panel: Control = {"journal":room.journal_panel,"hint":room.hint_panel,"inventory":room.inventory_panel,"pause":room.pause_panel}[panel]
		var panel_position := held_panel.position
		focus_out()
		for frame in range(10): await process_frame
		focus_in()
		check(is_instance_valid(held_panel) and held_panel.position == panel_position,"Focus changes must preserve the existing panel: "+panel)
		check(not state.journey_active and not room.traveler.movement_enabled,"An open panel must remain paused after returning focus")
		match panel:
			"journal": room._close_journal()
			"hint": room._close_hint_panel()
			"inventory": room._close_inventory()
			"pause": room._close_pause_menu()
		for frame in range(30): await process_frame
		check(state.journey_active and room.traveler.movement_enabled,"Closing the preserved panel must resume normally")
	paused = true
	focus_out()
	focus_in()
	check(paused,"Focus return must preserve a tree that was already paused")
	paused = false
	audio.set_ambience_enabled(false)
	focus_out()
	focus_in()
	check(not audio._ambience_players[0].playing and not audio._ambience_players[1].playing,"Focus changes must not enable muted ambience")
	for reduced in [false,true]:
		state.start_new_journey()
		state.settings["reduced_motion"] = reduced
		state.story_flags = {"beth_awake":true,"reached_observatory":true,"observatory_orrery_solved":true,"observatory_signals_solved":true}
		state.inventory.assign(["medallion"])
		state.selected_item_id = "medallion"
		state.update_checkpoint("observatory",Vector2(320,232))
		change_scene_to_file("res://src/scenes/prologue.tscn")
		await scene_changed
		room = current_scene
		room._activate_target()
		var saw_reading := false
		for frame in range(600):
			await process_frame
			if room.inscription_label != null and room.inscription_label.text != room.JOURNAL_CATALOG.INSCRIPTION_RUBBING:
				saw_reading = true
				break
		check(saw_reading,"Prepare an actual partial glyph or reduced-motion reading pause")
		focus_out()
		var held_text: String = room.inscription_label.text
		for frame in range(300): await process_frame
		check(current_scene == room and room.inscription_label.text == held_text,"The actual inscription must not animate or finish while unfocused")
		check(not state.story_flags.get("ending_revealed",false) and not state.journal_entries.has("message_from_past"),"Focus pause must not commit the unfinished reveal")
		focus_in()
		for frame in range(1500):
			await process_frame
			if current_scene != null and current_scene.scene_file_path.ends_with("ending.tscn"):
				break
		check(current_scene != null and current_scene.scene_file_path.ends_with("ending.tscn"),"The interrupted reveal must reach its ending after focus returns")
		check(state.story_flags.get("ending_revealed",false) and state.journal_entries.has("message_from_past"),"Resumed reveal must commit its message normally")
	root.get_node("Soundscape").leave_journey()
	current_scene.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("FOCUS_REGRESSION: ","PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
