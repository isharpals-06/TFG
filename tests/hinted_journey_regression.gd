extends "res://tests/walking_journey_regression.gd"

var hinted_rooms: Array[String] = []

func interact(id: String, examine := false) -> void:
	if state.story_flags.get("beth_awake", false) and not hinted_rooms.has(room.phase):
		hinted_rooms.append(room.phase)
		for request in range(2):
			var before: int = state.hint_uses
			var before_trace: int = state.total_hint_points
			var expected_cost: int = 3 + before / 2
			room._open_hint_panel()
			check(room.hint_panel != null, "Beth's real hint panel must open")
			var displayed := false
			for button in room.hint_panel.find_children("*", "Button", true, false):
				if button.text.begins_with("3"):
					displayed = button.text.contains("+%d echo" % expected_cost)
			check(displayed, "Panel must display the escalating cost before request")
			room._give_hint(3)
			for frame in range(24):
				await process_frame
			check(state.hint_uses == before + 1, "Each request must count exactly once")
			check(state.total_hint_points - before_trace == expected_cost, "Charged trace must match displayed cost")
			check(room.traveler.movement_enabled, "Hint panel must return control before continuing")
	await super.interact(id, examine)

func steps(sequence: String) -> void:
	var altered := sequence.replace("court_bell_3 bell_door", "court_bell_3 court_bell_1 bell_door")
	altered = altered.replace("steps_vane_east steps_door", "steps_vane_east steps_vane_center*2 steps_door")
	await super.steps(altered)

func audit_journey() -> void:
	check(state.hint_uses >= 12, "Hinted journey must cross both variant thresholds")
	check(state.story_flags.get("bell_echo_variant", false), "Five-note Bell Court variant must survive ending reload")
	check(state.story_flags.get("high_steps_echo_variant", false), "Refuge-directed vane variant must survive ending reload")
	check(state.total_hint_points > 0, "Journey-wide hint trace must survive ending reload")
	check(state.local_hint_points == 0, "Last solved puzzle must clear local echo")
	print("HINTED_ROUTE_AUDIT: ", "PASS" if failures == 0 else "FAIL", " (", state.hint_uses, " requests, ", state.total_hint_points, " trace points)")
