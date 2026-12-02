extends RefCounted

static func get_hint(phase: String, level: int, story_flags: Dictionary, journal_entries: Array[String], puzzle_progress: Dictionary = {}) -> String:
	var hint_level := clampi(level, 1, 3)
	if phase == "ruins":
		if story_flags.get("first_gate_open", false):
			return _pick(hint_level, "Beth slips through a patch of sunlight beyond the stones.", "The gate behind the middle stone has opened.", "Activate the open gate to enter the orchard.")
		if not story_flags.get("inscription_seen", false):
			return _pick(hint_level, "Beth brushes dust from a groove in the old wall.", "Above the place where Beth slept, a line of cuts runs across the stone.", "Examine the inscription on the western wall.")
		if not story_flags.get("resonance_clue_seen", false):
			return _pick(hint_level, "A fleck of colored plaster clings to Beth's light.", "Beyond the inscription, three shapes survive on the higher wall.", "Examine the faded mosaic on the higher western wall.")
		return _pick(hint_level, "Beth traces the first curve of the mosaic in the air.", "Read the mosaic from left to right, then find those marks on the stones. The stones stand in a different order.", "Attune the crescent, then rain-line, then seed.")
	if phase == "reed_causeway":
		if story_flags.get("causeway_solved", false):
			return _pick(hint_level, "Beth follows the restored line across the water.", "The pale path now joins the two shores.", "Follow the restored path and activate the covered channel gate to the waterworks.")
		return _pick(hint_level, "Beth follows a ripple up the stones, then watches it return to shore.", "The shoreline marks rise to the far stone and descend in reverse.", "Activate near, second, third, far, third, second, then near.")
	if phase == "empty_quarter":
		if story_flags.get("quarter_household_restored", false) and not story_flags.get("quarter_bridge_solved", false):
			if not story_flags.get("quarter_bridge_seen", false):
				return _pick(hint_level, "Beth waits beside four wooden travelers.", "The keeper left a departure model beside the well.", "Examine the keeper's departure model on the paving.")
			return preload("res://src/core/bridge_model.gd").hint(int(puzzle_progress.get("quarter_bridge", 0)), hint_level)
		if story_flags.get("waterworks_bowl_record_seen", false) and story_flags.get("archive_last_entry_seen", false) and story_flags.get("bell_keeper_names_seen", false) and not story_flags.get("village_gathering_marks_seen", false):
			return _pick(hint_level, "Beth follows three worn marks around the well.", "The bowl record, catalogue, and bell list belong to the marks around the well.", "Examine the three worn marks around the well.")
		if story_flags.get("village_gathering_marks_seen", false) and not story_flags.get("village_gathering_solved", false):
			return _pick(hint_level, "Beth follows the carved line around the well, then pauses at its first mark.", "The water carriers came before the lamplighter. The bell keeper waited for the lamp to go dark.", "Activate bowl, lamp, then bell.")
		if story_flags.get("quarter_bridge_solved", false):
			return _pick(hint_level, "Beth watches the released catch beside the well.", "The departure model has opened the way beneath the well.", "Activate the opened well stair to descend into the Archive.")
		return _pick(hint_level, "Beth peers past the niches into the houses. Examine a doorway to see what its owner left behind.", "The ink belonged to a reader, the ladle to a cook. Look for signs of planting and lamplight at the other doors.", "West holds the book, north the bowl, east the seed, and south the lamp.")
	if phase == "reading_room":
		if story_flags.get("reading_lesson_seen", false):
			return _pick(hint_level, "Beth looks toward the open doorway.", "The final lesson is safely recorded in your notes.", "Use the doorway back to the village square.")
		if story_flags.get("reading_puzzle_solved", false):
			return _pick(hint_level, "Beth waits beside the open lesson drawer.", "The marker lesson has opened its book.", "Read the open lesson book, or use the doorway back to the village.")
		return _pick(hint_level, "Beth pauses beside a child's drawing, then looks toward the lesson slate.", "Compare the three drawings with the journey on the slate: deep water, dark passage, then rustling bank.", "Set boat at the west mark, lantern at center, and reeds at the east mark.")
	if phase == "orchard":
		if story_flags.get("orchard_water_restored", false):
			return _pick(hint_level, "Beth follows the running water.", "The bloom at the far edge has opened. The arch above the basin is clear.", "Examine the bloom for a seed, or enter the channel arch to continue.")
		return _pick(hint_level, "Beth peers into the grooves beside the dry sluices.", "Inspect each spout for its old waterline. Try the basin bar to see which floats still sit low.", "Turn west eastward, north southward, and east westward. Lift the drawgate at the basin.")
	if phase == "waterworks":
		if story_flags.get("waterworks_board_solved", false):
			return _pick(hint_level, "Beth watches the water pass beneath the raised gate.", "The village route is open; the lower cistern remains optional.", "Activate the opened village gate, or explore the lower cistern stair.")
		if story_flags.get("waterworks_solved", false) and not story_flags.get("waterworks_board_solved", false):
			if not story_flags.get("waterworks_board_seen", false):
				return _pick(hint_level, "Beth watches a dry groove in the maintenance board.", "An inlet plate lies beside nine channel pieces on the paving.", "Examine the maintenance board's inlet plate.")
			var board = preload("res://src/core/channel_board.gd")
			return board.hint(int(puzzle_progress.get("waterworks_board", board.INITIAL)), hint_level)
		return _pick(hint_level, "Beth peers into a chute, then follows its runnel downhill.", "Inspect each wheel to find what it supplies. The keeper serves the drinking bowls twice.", "Turn western, middle, eastern, then middle waterwheel.")
	if phase == "cistern_vault":
		if story_flags.get("cistern_measure_reward_seen", false):
			return _pick(hint_level, "Beth looks back toward the stair.", "The keeper's water-sharing lesson is complete.", "Use the stair back to the waterworks.")
		if story_flags.get("cistern_solved", false) and not story_flags.get("cistern_record_seen", false):
			return _pick(hint_level, "Beth waits beside the cups and the keeper's book.", "The balanced channels have revealed a ledger on the right.", "Read the water keeper's ledger beside the cups, or return to the waterworks.")
		if story_flags.get("cistern_measure_solved", false):
			return _pick(hint_level, "Beth waits beside the opened drawer.", "The measured water released a small drawer by the vessels.", "Read the keeper's opened drawer, or return to the waterworks.")
		if story_flags.get("cistern_measure_seen", false) and not story_flags.get("cistern_measure_solved", false):
			return preload("res://src/core/water_measure.gd").hint(int(puzzle_progress.get("cistern_measure_state", 0)), hint_level)
		if story_flags.get("cistern_record_seen", false):
			return _pick(hint_level, "Beth peers at the vessels beside the ledger.", "The keeper left a measuring lesson by the cups.", "Read the measuring lesson beside the ledger, or return to the waterworks.")
		return _pick(hint_level, "Beth follows the quiet water from the eastern channel toward the western one.", "The water clock gives four turns: east, west, center, west.", "Turn the eastern valve, western, center, then western again.")
	if phase == "archive":
		if story_flags.get("archive_hidden_ledger_seen", false):
			return _pick(hint_level, "Beth turns from the shelf toward the stairs.", "The keeper's loose leaf is recorded in your notes.", "Take the stair to the map chamber, or return to the village well.")
		if story_flags.get("archive_fourth_path_solved", false):
			return _pick(hint_level, "Beth drifts along the beam under the shelves.", "A loose page lies at the end of the beam.", "Read the leaf on the low western shelf, or take the stair to the map chamber.")
		if story_flags.get("archive_puzzle_solved", false) and not journal_entries.has("archive_second_image"):
			return _pick(hint_level, "Beth catches a glint beyond the eastern lens.", "A scrap of silvered glass can show older lines on the ceiling.", "Take the shard in the southeast corner and use it on the ceiling mural, or follow the open stair.")
		if story_flags.get("archive_puzzle_solved", false):
			return _pick(hint_level, "Beth follows the shard's pale line back over the three lenses.", "Compare each older groove to the ceiling arrow above its lens. One backward turn takes three clockwise clicks.", "Turn west north, center east, and east south.")
		return _pick(hint_level, "Beth moves from the ceiling marks toward the little records around the pool.", "Match each lens duty on the ceiling to a place in the room. The records name the bearings.", "Point west right, center down, and east left.")
	if phase == "map_chamber":
		if story_flags.get("map_chamber_record_seen", false):
			return _pick(hint_level, "Beth waits beneath the opened arch.", "The route and ledger are complete.", "Use the opened gallery arch when you are ready.")
		if story_flags.get("map_route_solved", false):
			return _pick(hint_level, "Beth drifts toward the open gallery arch.", "The route ledger is optional; the gallery arch is ready.", "Use the opened gallery arch, or read the keeper's route ledger.")
		return _pick(hint_level, "Beth peers at the little cart tracks. Inspect the places along the river.", "Start where clean water fills the cart. Compare the flood marks and look for wheel ruts on dry ground.", "Trace the spring, the bridge, then the village.")
	if phase == "gallery":
		if story_flags.get("gallery_lights_solved", false):
			return _pick(hint_level, "Beth peers down the newly revealed stair.", "The reflected light has opened the stair beneath the pool.", "Activate the stair beneath the pool to reach the bell garden.")
		return _pick(hint_level, "Beth follows the lantern bearers, then leans over the pool rim.", "Read the procession from left to right. The pool rim shows which directions reverse in a reflection.", "Point west north, center south, and east west.")
	if phase == "bell_court":
		if story_flags.get("bell_court_solved", false):
			return _pick(hint_level, "Beth watches the path beyond the bells.", "The bell pattern is complete and the upper path is open.", "Activate the path beyond the bell garden to enter the highland refuge.")
		if story_flags.get("bell_echo_variant", false):
			return _pick(hint_level, "Beth follows the faint last line to the boat crews on the keeper's list.", "Follow the four callers on the wall, then give the boat crews one more call.", "Ring crescent, rain-line, seed, crescent, then rain-line.")
		return _pick(hint_level, "Beth settles on a worn seat, then darts toward the list at the far end of the garden.", "Match the callers on the wall to their marks on the bench and the keeper's list.", "Ring crescent, rain-line, seed, then crescent.")
	if phase == "high_steps":
		if not story_flags.get("high_steps_aligned",false) and not story_flags.get("high_steps_map_seen", false):
			return _pick(hint_level, "Beth pauses by the wind-worn map above the trail.", "Study the map set into the stone beside the upper path.", "Examine the wind-worn map before turning the vanes.")
		if not story_flags.get("high_steps_aligned", false):
			if story_flags.get("high_steps_echo_variant", false):
				return _pick(hint_level, "Beth brushes dust off the newer plate, then circles the trail lantern.", "The middle vane now guides people back to the refuge. Read the lantern shutters and cairn for bearings.", "Point the western vane west, the middle vane south, and the eastern vane east.")
			return _pick(hint_level, "Beth flits from the little cairn to the shutters on the trail lantern.", "Read the destinations on the map from left to right. Match each to a bearing on the cairn or lantern.", "Point the western vane west, the middle vane north, and the eastern vane east.")
		if not story_flags.get("high_steps_cairn_seen", false):
			return _pick(hint_level, "A small stack of stones stands beside the open ridge path.", "The cairn by the eastern vane keeps a trail custom. The upper door is ready.", "Examine the trail cairn, or enter the open upper door.")
		return _pick(hint_level, "Beth watches the open ridge path in the wind.", "The upper door is ready whenever you are.", "Follow the marked trail through the open door.")
	if phase == "highland_refuge":
		if not story_flags.get("refuge_guest_book_seen", false):
			return _pick(hint_level, "Beth pauses beside the long table.", "The guest book remembers who sheltered here.", "Read the guest book on the long table, or follow the path to the high steps.")
		if not journal_entries.has("refuge_place_set"):
			for supply in ["bowl", "blanket", "stool"]:
				if story_flags.get("refuge_carry_" + supply, false):
					return _pick(hint_level, "Beth waits by the empty hearth place.", "The carried object belongs beside the sheltered lantern.", "Activate the empty place by the hearth to set down the %s." % supply)
			for supply in ["bowl", "blanket", "stool"]:
				if not story_flags.get("refuge_set_" + supply, false):
					return _pick(hint_level, "Beth peers at the shapes left in the hearth dust.", "Bring the stool, blanket, and bowl to the hearth one at a time.", "Lift the %s, then activate the empty place by the hearth." % supply)
		if not story_flags.get("refuge_map_seen", false):
			return _pick(hint_level, "Beth follows a line on the refuge wall.", "A map marks the path above this shelter.", "Examine the refuge's high-path map, or continue uphill.")
		if not story_flags.get("refuge_lantern_seen", false):
			return _pick(hint_level, "Beth waits in the sheltered lantern's glow.", "The lantern holds one more small memory.", "Examine the sheltered lantern, or follow the path to the high steps.")
		return _pick(hint_level, "Beth looks toward the ridge path.", "The refuge's discoveries are recorded in your notes.", "Activate the path climbing to the highland steps.")
	if phase == "quiet_garden":
		if story_flags.get("quiet_garden_song_solved", false):
			return _pick(hint_level, "Beth rests beside the garden's white flower.", "The song is complete. The orchard arch stays open.", "Activate the arch back to the orchard when you are ready.")
		return _pick(hint_level, "Beth listens to the glass chimes above the seedling.", "The cup shows the marks for watering and sowing. The bench bears the sign of the night watch.", "Ring rain-line, seed, then crescent.")
	if phase == "observatory":
		if story_flags.get("ending_revealed",false):
			return _pick(hint_level,"Beth rests beneath the quiet inscription.","The readable message is safely recorded in Notes.","Open Notes to read the message again, or Pause to save and return to the title.")
		if story_flags.get("observatory_orrery_solved", false) and not story_flags.get("observatory_signals_solved", false):
			if not story_flags.get("observatory_signals_seen", false):
				return _pick(hint_level, "Beth waits beside five shuttered lamps.", "The keeper left a small signal plate on the eastern terrace.", "Examine the keeper's signal plate beside the five lamps.")
			return preload("res://src/core/signal_lanterns.gd").hint(int(puzzle_progress.get("observatory_signals", 0)), hint_level)
		if not story_flags.get("observatory_orrery_solved", false):
			return _pick(hint_level, "Beth peers between two brass teeth at the terrace edge.", "Match each sign on the chart to a view through a terrace notch. Turn its arm toward that horizon.", "Point the crescent west, the rain-line north, and the seed east.")
		return _pick(hint_level, "Beth's light lingers over the hollow beneath the inscription.", "The medallion's edge fits the empty space in the old stone.", "Choose the medallion and use it on the inscription.")
	return "Beth rests quietly beside you."

static func _pick(level: int, first: String, second: String, third: String) -> String:
	match level:
		1: return first
		2: return second
		_: return third
