extends "res://tests/garden_regression.gd"

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "reached_archive": true}
	state.update_checkpoint("archive", Vector2(320, 220))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	check(room.traveler.position.y >= 280.0, "Older pool checkpoint must recover to floor")
	Input.action_press("move_left")
	Input.action_press("move_up")
	for frame in range(100):
		await physics_frame
	Input.action_release("move_left")
	Input.action_release("move_up")
	await physics_frame
	check(room.traveler.position.y >= 251.0 and room.traveler.position.y < 260.0, "Archive pool must stop walking at its rim")
	for target in room._get_targets():
		check(not Geometry2D.is_point_in_polygon(target.position, room.ROOM_GEOMETRY.get_polygons("archive")[0]), "Archive target must remain on shore: " + target.id)
	for large in [false,true]:
		state.settings["large_text"] = large
		room.hud.free()
		room._create_hud()
		for reduced in [false,true]:
			state.settings["reduced_motion"] = reduced
			for angle in range(4):
				room.camera_snap = true
				room.camera_target_rotation = angle*PI/2
				for side in room.ARCHIVE_LENS_ART.SIDES:
					room.traveler.position = room.ARCHIVE_LENS_ART.anchor(side)
					for frame in range(8): await process_frame
					check(room.focused_archive_lens == side and not room.target_icon.visible,"Lens focus must mark the glass rather than the floor approach")
					check(room.objective_label.text == side.capitalize()+" lens: north","Current bearing must remain readable at every camera orientation")
					check(room.prompt_label.text.contains("inspect") and room.prompt_label.text.contains("turn"),"Lens prompt must expose both available actions")
					var font: Font = room.objective_label.get_theme_font("font")
					check(font.get_string_size(room.objective_label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,room.objective_label.get_theme_font_size("font_size")).x <= room.objective_label.size.x,"Lens bearing must fit either text size")
					var feet: Vector2 = room.get_viewport().get_canvas_transform()*room.traveler.position
					check(feet.y >= 68.9 and feet.y <= room.hud_messages.get_global_rect().position.y-4,"Lens framing must preserve the traveler's HUD clearance")
	room._open_hint_panel()
	await process_frame
	check(room.focused_archive_lens.is_empty(),"A panel must release lens focus")
	room._close_hint_panel()
	await interact("archive_mural", true)
	check(room.objective_label.text == "Align the three lenses","Reading the rubbing must refresh the area objective")
	for record in ["morning", "water", "evening"]:
		await interact("archive_record_" + record, true)
		check(state.journal_entries.has("archive_bearing_" + record), "Record must enter journal: " + record)
	await interact("lens_west")
	await process_frame
	check(room.objective_label.text == "West lens: east","A turn must refresh the current bearing")
	await interact("lens_center")
	check(state.load_game(), "Partial Archive save must load")
	check(state.puzzle_progress.get("archive_lenses", {}).get("center", 0) == 1, "Partial lens orientation must persist")
	await interact("lens_center")
	for turn in range(3):
		await interact("lens_east")
	check(state.story_flags.get("archive_puzzle_solved", false), "Daily duties must align main lenses")
	await process_frame
	check(room.focused_archive_lens.is_empty(),"Main completion must release lens focus until the optional image is found")
	state.story_flags["archive_mural_seen"] = false
	room._update_objective()
	check(room.objective_label.text == "Follow the reflected light","A solved alignment must not request its unread clue before the open stair")
	state.story_flags["archive_mural_seen"] = true
	# The second image unlocks the older alignment after the main stair opens.
	state.record_clue("archive_second_image")
	for side in ["west", "center", "east"]:
		for turn in range(3):
			await interact("lens_" + side)
	check(state.story_flags.get("archive_fourth_path_solved", false), "Older quarter-turn path must remain solvable")
	await interact("archive_hidden_ledger", true)
	await interact("archive_stair")
	check(room.phase == "map_chamber", "Optional alignment must preserve onward stair")
	check(state.load_game(), "Completed Archive save must load")
	check(state.journal_entries.has("archive_hidden_register"), "Optional keeper record must persist")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("ARCHIVE_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
