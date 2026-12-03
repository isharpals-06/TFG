extends "res://tests/garden_regression.gd"

const AREAS := [
	["orchard", "sluice_", "orchard_valves", "sluice", ["west", "north", "east"], "orchard_water_restored"],
	["gallery", "gallery_mirror_", "gallery_mirrors", "mirror", ["west", "center", "east"], "gallery_lights_solved"],
	["high_steps", "steps_vane_", "high_steps_vanes", "vane", ["west", "center", "east"], "high_steps_aligned"],
	["observatory", "observatory_arm_", "observatory_arms", "arm", ["west", "center", "east"], "observatory_orrery_solved"],
]

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	var checked := 0
	for large in [false, true]:
		state.settings["large_text"] = large
		for area in AREAS:
			state.story_flags = {"beth_awake": true, "observatory_chart_seen": true}
			state.story_flags["reached_" + area[0]] = true
			state.update_checkpoint(area[0], Vector2(320, 280))
			change_scene_to_file("res://src/scenes/prologue.tscn")
			await scene_changed
			room = current_scene
			for side in area[4]:
				var id: String = area[1] + side
				var found := false
				for target in room._get_targets():
					if target.id == id:
						room.traveler.position = target.position
						found = true
				check(found, "Directional target must exist: " + id)
				for direction in range(4):
					state.puzzle_progress[area[2]] = {side: direction}
					for angle in range(4):
						room.camera_snap = true
						room.camera_target_rotation = angle * PI / 2
						await process_frame
						room._update_prompt()
						var label_side: String = "upper" if id == "observatory_arm_center" else side
						var expected := "%s %s: %s" % [label_side.capitalize(), area[3], ["north", "east", "south", "west"][direction]]
						check(room.objective_label.text == expected, "Bearing must report current state independently of camera: " + id)
						var font: Font = room.objective_label.get_theme_font("font")
						check(font.get_string_size(expected, HORIZONTAL_ALIGNMENT_LEFT, -1, room.objective_label.get_theme_font_size("font_size")).x <= room.objective_label.size.x, "Bearing must fit text size: " + expected)
						checked += 1
				# A real turn must update the header and survive a disk reload.
				state.puzzle_progress[area[2]] = {side: 0}
				await interact(id)
				room._update_prompt()
				check(room.objective_label.text.ends_with(": east"), "Turn must refresh bearing: " + id)
				check(state.load_game() and int(state.puzzle_progress[area[2]][side]) == 1, "Turn must persist: " + id)
				room._open_hint_panel()
				room._update_prompt()
				check(room.focused_bearing_target.is_empty(), "Panel must restore area objective")
				room._close_hint_panel()
				for frame in range(16):
					await process_frame
				room._update_prompt()
				check(room.focused_bearing_target == id, "Closing panel must restore current mechanism")
			state.story_flags[area[5]] = true
			room._update_prompt()
			check(room.focused_bearing_target.is_empty(), "Completed mechanism must release bearing header")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("BEARING_REGRESSION: ", "PASS" if failures == 0 else "FAIL", " (", checked, " bearing views)")
	quit(0 if failures == 0 else 1)
