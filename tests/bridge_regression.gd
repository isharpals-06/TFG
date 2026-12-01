extends "res://tests/garden_regression.gd"

const MODEL := preload("res://src/core/bridge_model.gd")

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	check(MODEL.cross(0, 7) == -1, "Bridge must reject three travelers")
	check(MODEL.cross(0, 0) == -1, "Lantern must have a carrier")
	var code := 0
	for party in [3,1,12,2,3]:
		code = MODEL.cross(code, party)
	check(code == 575, "All four must cross using exactly seventeen measures")
	check(MODEL.cross(17 * 32, 1) == -1, "Crossing must respect remaining oil")
	code = 0
	for step in range(10):
		if code % 32 == 31:
			break
		var party := MODEL.next_party(code)
		check(party > 0, "Initial model must have hint-guided solution")
		code = MODEL.cross(code, party)
	check(code == 575, "State-aware hints must solve within allowance")
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"beth_awake": true, "reached_quarter": true, "quarter_household_restored": true}
	state.update_checkpoint("empty_quarter", Vector2(440,310))
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	var stair := false
	for target in room._get_targets():
		stair = stair or target.id == "quarter_well_stair"
	check(not stair, "Household restoration alone must not bypass departure model")
	await interact("quarter_bridge_note", true)
	await interact("quarter_figure_0")
	await interact("quarter_figure_1")
	await interact("quarter_bridge_cross")
	check(state.load_game(), "Partial departure save must load")
	check(state.puzzle_progress.get("quarter_bridge", 0) == 83, "Oil and traveler banks must survive save validation")
	await interact("quarter_bridge_reset")
	check(state.puzzle_progress.get("quarter_bridge", -1) == 0, "Reset must restore all markers and oil")
	await solve_bridge_model()
	check(state.journal_entries.has("quarter_departure_rebuilt"), "Departure history must enter journal")
	await interact("quarter_well_stair")
	check(room.phase == "archive", "Model completion must open Archive route")
	check(state.load_game(), "Model completion save must load")
	check(state.story_flags.get("quarter_bridge_solved", false), "Departure completion must persist")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("BRIDGE_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
