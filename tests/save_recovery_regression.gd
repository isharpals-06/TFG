extends "res://tests/garden_regression.gd"

func write_json(path: String, data: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	state = root.get_node("RunState")
	state.start_new_journey()
	state.story_flags = {"reached_quarter":true,"quarter_household_restored":true}
	state.puzzle_progress = {"quarter_bridge":83,"waterworks_board":90369,"observatory_signals":19,"cistern_measure_state":5}
	state.record_clue("quarter_bridge_rules")
	state.update_checkpoint("empty_quarter", Vector2(315,318))
	state.save_game()
	var valid: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(state.SAVE_PATH))
	valid["presentation"] = 1
	write_json(state.SAVE_PATH + ".bak", valid)
	var bad := valid.duplicate(true)
	bad["presentation"] = {}
	write_json(state.SAVE_PATH, bad)
	check(state.load_game(), "Malformed primary numeric field must recover backup")
	check(state.puzzle_progress.get("quarter_bridge", 0) == 83, "Backup must preserve departure model")
	for field in ["presentation", "hint_echo", "total_hint_points", "local_hint_points", "hint_uses", "seconds_played"]:
		for invalid in [{}, [], "broken", true, null]:
			bad = valid.duplicate(true)
			bad["presentation"] = 0
			bad[field] = invalid
			write_json(state.SAVE_PATH, bad)
			check(state.load_game(), "Malformed numeric field must fall back: " + field)
			check(state.presentation == 1, "Backup must win over invalid primary: " + field)
	for invalid_version in [0, 4, 1.5]:
		bad = valid.duplicate(true)
		bad["version"] = invalid_version
		bad["presentation"] = 0
		write_json(state.SAVE_PATH, bad)
		check(state.load_game() and state.presentation == 1, "Unsupported header must recover backup")
	var truncated := FileAccess.open(state.SAVE_PATH, FileAccess.WRITE)
	truncated.store_string("{\"version\":3,")
	truncated.close()
	check(state.load_game() and state.presentation == 1, "Interrupted JSON must recover backup")
	state.save_game()
	var preserved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(state.SAVE_PATH + ".bak"))
	check(preserved.get("puzzle_progress", {}).get("quarter_bridge", 0) == 83, "Saving after recovery must preserve healthy backup")
	bad = valid.duplicate(true)
	bad["hint_echo"] = 1e200
	bad["puzzle_progress"]["quarter_bridge"] = 1e200
	bad["puzzle_progress"]["archive_lenses"] = {"west":1e200}
	write_json(state.SAVE_PATH, bad)
	check(state.load_game(), "Large finite values must load without conversion errors")
	check(state.hint_echo == state.SAVE_COUNTER_LIMIT, "Hint value must clamp before integer conversion")
	check(state.puzzle_progress.get("quarter_bridge", 0) == 575, "New puzzle counter must clamp safely")
	check(state.puzzle_progress.get("archive_lenses", {}).get("west", 0) == 3, "Nested orientation must clamp safely")
	for version in [1,2,3]:
		var older := valid.duplicate(true)
		older["version"] = version
		older["puzzle_progress"] = {"first_gate":2}
		older["input_bindings"] = {"examine":{"kind":"key","code":KEY_Q}}
		write_json(state.SAVE_PATH, older)
		check(state.load_game(), "Supported save version must migrate: " + str(version))
		check(state.puzzle_progress.get("first_gate", 0) == 2, "Existing puzzle progress must survive migration")
		check(state.input_bindings.get("examine", {}).get("key", -1) == KEY_Q, "Legacy JSON numeric binding must migrate")
	for version in [1,2,3]:
		for requests in [0,8,16]:
			var variant_save := valid.duplicate(true)
			variant_save["version"] = version
			variant_save["puzzle_progress"] = {"first_gate":2}
			variant_save["hint_uses"] = requests
			variant_save["total_hint_points"] = requests * 2
			variant_save["story_flags"] = {"reached_bell_court":true,"reached_high_steps":true}
			write_json(state.SAVE_PATH, variant_save)
			check(state.load_game(), "Interrupted legacy variant save must load")
			check(state.story_flags.get("bell_echo_variant", false) == (requests >= 8), "Missing bell variant must infer from saved requests")
			check(state.story_flags.get("high_steps_echo_variant", false) == (requests >= 12), "Missing vane variant must infer from saved requests")
			variant_save["story_flags"]["bell_echo_variant"] = false
			variant_save["story_flags"]["high_steps_echo_variant"] = false
			write_json(state.SAVE_PATH, variant_save)
			check(state.load_game(), "Explicit legacy normal variants must load")
			check(not state.story_flags.get("bell_echo_variant", true) and not state.story_flags.get("high_steps_echo_variant", true), "Explicit normal variants must survive later hint requests")
	for version in [1,2,3]:
		var ending_save := valid.duplicate(true)
		ending_save["version"] = version
		ending_save["puzzle_progress"] = {"first_gate":2}
		ending_save["story_flags"] = {"ending_revealed":true}
		ending_save["journal_entries"] = []
		write_json(state.SAVE_PATH, ending_save)
		check(state.load_game() and state.journal_entries.has("message_from_past"), "Completed legacy ending must recover its journal message")
		check(not JSON.parse_string(FileAccess.get_file_as_string(state.SAVE_PATH)).get("journal_entries",[]).has("message_from_past"), "Loading an ending repair must not overwrite the original save")
		ending_save["story_flags"]["ending_revealed"] = false
		write_json(state.SAVE_PATH, ending_save)
		check(state.load_game() and not state.journal_entries.has("message_from_past"), "Unfinished legacy reveal must not gain the final message")
		ending_save["story_flags"]["ending_revealed"] = true
		for index in range(128):
			ending_save["journal_entries"].append("record_" + str(index))
		write_json(state.SAVE_PATH, ending_save)
		check(state.load_game() and state.journal_entries.size() == 128 and state.journal_entries.has("message_from_past"), "Mandatory ending repair must respect the imported journal cap")
		state.commit_inscription_reveal()
		check(state.journal_entries.count("message_from_past") == 1, "Repeated ending completion must not duplicate its message")
	var catalog := preload("res://src/core/journal_catalog.gd")
	for flag_name in catalog.AUTO_RECORDED_CLUES:
		var clue_id: String = catalog.AUTO_RECORDED_CLUES[flag_name]
		var reward_save := valid.duplicate(true)
		reward_save["story_flags"] = {flag_name:true}
		reward_save["journal_entries"] = []
		write_json(state.SAVE_PATH, reward_save)
		check(state.load_game() and state.journal_entries.has(clue_id), "Known persisted fact must recover its lost record: " + flag_name)
		reward_save["story_flags"][flag_name] = false
		write_json(state.SAVE_PATH, reward_save)
		check(state.load_game() and not state.journal_entries.has(clue_id), "Unobserved fact must not gain a record: " + flag_name)
		if flag_name.ends_with("_seen"):
			reward_save["journal_entries"] = [clue_id]
			write_json(state.SAVE_PATH, reward_save)
			check(state.load_game() and state.story_flags.get(flag_name,false), "Recorded observation must recover its seen flag: " + flag_name)
	var crowded := valid.duplicate(true)
	crowded["story_flags"] = {"ending_revealed":true}
	crowded["journal_entries"] = []
	for flag_name in catalog.AUTO_RECORDED_CLUES:
		crowded["story_flags"][flag_name] = true
	for clue_id in catalog.AUTO_RECORDED_CLUES.values().slice(0,16):
		crowded["journal_entries"].append(clue_id)
	for index in range(112):
		crowded["journal_entries"].append("record_" + str(index))
	write_json(state.SAVE_PATH, crowded)
	check(state.load_game() and state.journal_entries.size() == 128, "Bulk recovery must preserve the journal bound")
	for clue_id in catalog.AUTO_RECORDED_CLUES.values():
		check(state.journal_entries.has(clue_id), "Bulk recovery must protect all required records")
	check(state.journal_entries.has("message_from_past"), "Bulk recovery must retain the final message")
	var interrupted_gate := valid.duplicate(true)
	interrupted_gate["story_flags"] = {"crossed_into_world":true,"beth_awake":true,"inscription_seen":true,"resonance_clue_seen":false}
	interrupted_gate["journal_entries"] = ["resonance_mosaic"]
	interrupted_gate["puzzle_progress"] = {"first_gate":3}
	interrupted_gate["checkpoint"] = {"phase":"ruins","position":[285,275]}
	write_json(state.SAVE_PATH, interrupted_gate)
	check(state.load_game(), "Legacy final-count gate save must load")
	check(state.puzzle_progress.get("first_gate",0) == 2 and state.story_flags.get("resonance_clue_seen",false), "Legacy gate must resume at its final step with its recorded clue recognized")
	change_scene_to_file("res://src/scenes/prologue.tscn")
	await scene_changed
	room = current_scene
	await interact("resonator_seed")
	check(state.story_flags.get("first_gate_open",false), "Interrupted final resonator count must recover without indexing past the pattern")
	var retained_progress: Dictionary = state.puzzle_progress.duplicate(true)
	write_json(state.SAVE_PATH, {"version":4})
	write_json(state.SAVE_PATH + ".bak", {"version":4})
	check(not state.load_game(), "Two unsupported saves must fail cleanly")
	check(state.puzzle_progress == retained_progress, "Failed load must retain in-memory journey")
	root.get_node("Soundscape").leave_journey()
	room.queue_free()
	await process_frame
	OS.delay_msec(100)
	await process_frame
	print("SAVE_RECOVERY_REGRESSION: ", "PASS" if failures == 0 else "FAIL")
	quit(0 if failures == 0 else 1)
