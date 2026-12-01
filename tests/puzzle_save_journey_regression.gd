extends "res://tests/hinted_journey_regression.gd"

const COMPLETIONS := {
	"first_gate_open": "",
	"orchard_water_restored": "orchard_water_memory",
	"waterworks_solved": "waterworks_gate_open",
	"waterworks_board_solved": "waterworks_board_restored",
	"quarter_household_restored": "quarter_household_restored",
	"quarter_bridge_solved": "quarter_departure_rebuilt",
	"archive_puzzle_solved": "archive_hidden_stair",
	"map_route_solved": "map_chamber_route_open",
	"gallery_lights_solved": "gallery_hidden_stair",
	"bell_court_solved": "bell_garden_answer",
	"high_steps_aligned": "high_steps_open_door",
	"observatory_orrery_solved": "observatory_orrery_aligned",
	"observatory_signals_solved": "observatory_signal_restored"
}

func run() -> void:
	if OS.get_environment("TFW_TEST_ISOLATED") != "1":
		quit(2)
		return
	root.get_node("RunState").set_script(load("res://tests/support/save_trace_state.gd"))
	await super.run()

func audit_journey() -> void:
	super.audit_journey()
	var previous_flags: Dictionary = {}
	var completions := 0
	for snapshot in state.committed_snapshots:
		var data: Dictionary = JSON.parse_string(snapshot)
		var flags: Dictionary = data.get("story_flags",{})
		for flag in COMPLETIONS:
			if flags.get(flag,false) and not previous_flags.get(flag,false):
				completions += 1
				var clue: String = COMPLETIONS[flag]
				check(clue.is_empty() or data.get("journal_entries",[]).has(clue), "First committed completion must include its journal reward: " + flag)
				check(data.get("local_hint_points",0) == 0, "First committed completion must clear local echo: " + flag)
		check(int(data.get("puzzle_progress",{}).get("first_gate",0)) < 3 or flags.get("first_gate_open",false), "Completed resonator sequence must not persist without an open gate")
		previous_flags = flags
	check(completions == COMPLETIONS.size(), "Save audit must observe all thirteen required completions")
	print("PUZZLE_SAVE_AUDIT: ", "PASS" if failures == 0 else "FAIL", " (", completions, " completions, ", state.committed_snapshots.size(), " snapshots)")
