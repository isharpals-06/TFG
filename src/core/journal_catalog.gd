extends RefCounted

const INSCRIPTION_RUBBING := "/|:+ ~|/: +/: :|~/ |:~+ /:||~+."
const INSCRIPTION_MESSAGE := "YOUR HAND HAS BEEN HERE BEFORE."

# Records unconditionally awarded by these flags. Do not include a solved
# puzzle's separate, unread reward (for example the cistern measuring drawer).
const AUTO_RECORDED_CLUES := {
	"quarter_bridge_seen": "quarter_bridge_rules",
	"waterworks_board_seen": "waterworks_board_route",
	"observatory_signals_seen": "observatory_signal_pattern",
	"cistern_measure_seen": "cistern_measuring_lesson",
	"cistern_measure_reward_seen": "cistern_last_water",
	"crossing_stone_seen": "crossing_floodlines",
	"ruins_kiln_tag_seen": "ruins_kiln_tag",
	"orchard_mural_seen": "orchard_drawgate",
	"orchard_rope_seen": "orchard_grafts_uphill",
	"waterworks_map_seen": "waterworks_channel_map",
	"waterworks_bowl_record_seen": "waterworks_waiting_bowls",
	"waterworks_spillway_seen": "waterworks_spillway_tally",
	"archive_book_wrap_seen": "archive_grafting_wrap",
	"refuge_cutting_seen": "refuge_orchard_cutting",
	"cistern_record_seen": "cistern_shared_water",
	"causeway_record_seen": "causeway_departure",
	"quarter_register_seen": "quarter_register",
	"village_gathering_record_seen": "village_last_gathering",
	"refuge_map_seen": "refuge_high_path",
	"refuge_guest_book_seen": "refuge_guest_book",
	"refuge_lantern_seen": "refuge_last_lantern",
	"reading_lesson_seen": "reading_lesson",
	"archive_last_entry_seen": "archive_last_entry",
	"archive_hidden_ledger_seen": "archive_hidden_register",
	"map_chamber_record_seen": "map_chamber_ledger",
	"gallery_mural_seen": "gallery_reflection_map",
	"gallery_memory_seen": "gallery_memory",
	"gallery_figures_seen": "gallery_procession",
	"bell_mural_seen": "bell_garden_pattern",
	"bell_bench_seen": "bell_bench_memory",
	"bell_keeper_names_seen": "bell_keeper_list",
	"high_steps_lantern_seen": "high_steps_last_lantern",
	"high_steps_cairn_seen": "high_steps_trail_cairn",
	"garden_carving_seen": "quiet_garden_order",
	"garden_bench_seen": "quiet_garden_bench",
	"garden_cup_seen": "quiet_garden_cup",
	"observatory_chart_seen": "observatory_star_chart",
	"observatory_weather_log_seen": "observatory_weather_log",
	"inscription_seen": "gibberish_inscription",
	"resonance_clue_seen": "resonance_mosaic",
	"orchard_memory_seen": "orchard_memory",
	"cistern_mural_seen": "cistern_valve_pattern",
	"causeway_marks_seen": "causeway_rhythm",
	"quarter_mural_seen": "quarter_household_map",
	"reading_mural_seen": "reading_order",
	"archive_mural_seen": "archive_reflection_map",
	"map_chamber_mural_seen": "map_chamber_route",
	"high_steps_map_seen": "high_steps_wind_map",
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
	"observatory_signals_solved": "observatory_signal_restored",
	"quiet_garden_restored": "quiet_garden_memory",
	"quiet_garden_song_solved": "quiet_garden_song",
	"causeway_solved": "causeway_crossing_open",
	"reading_puzzle_solved": "reading_markers_aligned",
	"cistern_solved": "cistern_basin_balanced",
	"archive_fourth_path_solved": "archive_fourth_path",
	"village_gathering_solved": "village_gathering_restored",
}

static func get_place_name(clue_id: String) -> String:
	if clue_id.begins_with("crossing_"):
		return "The buried crossing"
	if clue_id.begins_with("ruins_") or clue_id in ["gibberish_inscription", "bead_resonance", "resonance_mosaic"]:
		return "The first ruins"
	if clue_id.begins_with("orchard_"):
		return "The quiet orchard"
	if clue_id.begins_with("causeway_"):
		return "The reed causeway"
	if clue_id.begins_with("waterworks_"):
		return "The old waterworks"
	if clue_id.begins_with("cistern_"):
		return "The lower cistern"
	if clue_id.begins_with("quarter_") or clue_id.begins_with("village_"):
		return "The empty quarter"
	if clue_id.begins_with("reading_"):
		return "The reading room"
	if clue_id.begins_with("archive_") or clue_id == "river_glass_memory":
		return "The Archive"
	if clue_id.begins_with("map_chamber_"):
		return "The map chamber"
	if clue_id.begins_with("gallery_"):
		return "The reflection gallery"
	if clue_id.begins_with("bell_"):
		return "The bell garden"
	if clue_id.begins_with("refuge_"):
		return "The highland refuge"
	if clue_id.begins_with("high_steps_"):
		return "The High Steps"
	if clue_id.begins_with("quiet_garden_"):
		return "The quiet garden"
	if clue_id.begins_with("observatory_") or clue_id == "message_from_past":
		return "The observatory"
	if clue_id == "matching_stone_cuts":
		return "The old inscription"
	return "The journey"

static func get_text(clue_id: String, story_flags: Dictionary) -> String:
	match clue_id:
		"quarter_bridge_rules":
			return "Four wooden travelers need 1, 2, 5, and 10 oil measures to cross. The bridge carries one or two at a time; a pair uses the slower pace. Every crossing needs the lantern, carried back by a traveler when needed. Get all four and the lantern across using at most 17 measures. The reset handle restores the model freely."
		"quarter_departure_rebuilt":
			return "The keeper's model leaves no traveler behind. Two quick walkers carried the lantern back so the slower pair could cross together. The last line of the departure register reads: count the people, not the distance."
		"waterworks_board_route":
			return "The maintenance board feeds the village gate. Water enters from the west of the upper-left piece and leaves east of the lower-right. Every one of the nine pieces must carry water, with no open end. Turn pieces clockwise; watch the wet channels to trace the flow."
		"waterworks_board_restored":
			return "The keeper connected every channel before opening the village gate. A note beneath the board reads: no household at the end of the line should be forgotten."
		"observatory_signal_pattern":
			return "The keeper's signal plate shows five lamps from west to east: lit, dark, lit, dark, lit. Each shutter moves its own lamp and both neighbors. A return rod links the two ends. This signal guided the last walkers through the valley fog."
		"observatory_signal_restored":
			return "The keeper's three steady signal lights shine again. The same pattern once marked a safe path home through low cloud."
		"cistern_measuring_lesson":
			return "Three vessels hold three, five, and eight measures. Eight measures remain in the largest. Divide them equally between the five- and eight-measure vessels. Pour until one vessel empties or the other fills. The spout returns all water for another attempt."
		"cistern_last_water":
			return "The keeper's last account divides eight measures between two households. One lived above the bridge, one below. Neither was asked to leave first. A small drawing shows two doorways beneath the same rain cloud."
		"crossing_floodlines":
			return "Three floodlines climb the roadstone. Beyond the highest, someone carved a row of little boats."
		"ruins_kiln_tag":
			return "The kiln's last clay tag says: bowls packed first; bells left to dry."
		"orchard_grafts_uphill":
			return "Two crossed twigs mark the grafting label. It lists trees sent uphill when the river failed. Each orchard tree began as a cutting."
		"waterworks_spillway_tally":
			return "Two notes share the spillway tally. 'High water: shut the field gates.' Beneath it: 'Silt in the intake. Keep them shut until the wheel runs clear.' The flood stain ends above a narrow overflow chute."
		"archive_grafting_wrap":
			return "Oilcloth protects a thin book of grafting drawings. A pressed leaf marks a page about keeping a cutting through its first cold season. On the wrapper: 'Send this with the young trees. The upper hearth wall holds its warmth after dark.'"
		"refuge_orchard_cutting":
			return "A young tree leans toward the warm wall. The clay tag bears the orchard keeper's graft mark. New leaves have grown above the old binding, and a grafting drawing is tucked beneath the pot. Someone kept a small part of the orchard alive here."
		"causeway_rhythm":
			return "Seven waterlines climb to the highest mark, then return to shore: near, second, third, far, third, second, near."
		"causeway_departure":
			return "A reed basket held four colored wrist cords. Its note asked the families to wait by the water and cross together."
		"causeway_crossing_open":
			return "The old stepping stones answered in a path that rose toward the gate and returned to shore."
		"archive_last_entry":
			return "The last catalogue line reads: carry the books east. When water reaches the village well, leave one lamp to guide the stragglers."
		"gallery_procession":
			return "Three travelers carry bowls along a painted shore. From left to right their lanterns point south, north, then west."
		"bell_keeper_list":
			return "The keeper listed twelve names. Beside the boat crews is a rain-line. Beside the sowers is a seed. Below the names: when the lamp at the village well goes dark, ring once for the empty road."
		"high_steps_last_lantern":
			return "The lamp has two shutters. NORTH faces the upper stair. SOUTH faces the refuge. The keeper trimmed both wicks."
		"high_steps_trail_cairn":
			return "Travelers added a stone at the fork. The base reads: village to the west, beacon to the east."
		"refuge_high_path":
			return "North of the refuge the stair climbs to the ridge. From the ridge the village lies west and the beacon east."
		"refuge_guest_book":
			return "The last guest wrote: leave a stool by the hearth, a blanket against the cold, and a bowl for whoever comes up after dark."
		"refuge_place_set":
			return "A blanket lies folded on the stool. Beth rests in the empty bowl a moment, then lifts out and leaves it ready for the next traveler."
		"refuge_last_lantern":
			return "A keeper asks that the sheltered lantern stay lit until the last bell is answered."
		"quiet_garden_cup":
			return "Under the clay cup, a rain-line marks the watering groove. The seed fits a hollow just above it."
		"gibberish_inscription":
			return "A rubbing from the ruin wall:\n" + INSCRIPTION_RUBBING
		"resonance_mosaic":
			return "A worn mosaic repeats three shapes: crescent, rain-line, seed."
		"orchard_drawgate":
			return "The orchard keeper drew three floats above a wooden bar. A hand lifts the bar and water spills into the beds."
		"orchard_inlet_west":
			return "Chips of red pottery line the eastern lip of the western sluice. A clay gutter runs from them to the basin."
		"orchard_inlet_north":
			return "Only the southern sill of the northern sluice is worn smooth. Its groove feeds the basin below."
		"orchard_inlet_east":
			return "A trail of old reeds lies west of the eastern sluice. Their roots reach into the basin."
		"orchard_memory":
			return "A pale flower chimed as the orchard water returned."
		"quarter_household_map":
			return "Four things were returned each evening: a book, a bowl, a seed and a lamp. The carving shows four doorways. Its labels have washed away."
		"quarter_threshold_west":
			return "West house. A strip of linen lies between two thin boards. On the sill someone practiced the same letter until the ink ran out."
		"quarter_threshold_north":
			return "North house. A ladle hangs above a round hollow in the counter. Dried broth marks its rim."
		"quarter_threshold_east":
			return "East house. Folded paper packets fill the shelves. A single green shoot has split the seam of one."
		"quarter_threshold_south":
			return "South house. Soot stains the underside of a hook. A coil of unused wick hangs beside the door."
		"quarter_register":
			return "The village register remembers readers, potters, growers, and lamplighters. Its last column is worn blank."
		"quarter_household_restored":
			return "Four household objects sit once more in the doorways around the well. The keeper's departure model waits on the paving."
		"quarter_well_reflection":
			return "After the Archive opens, the village well reflects its starless sky. Four warm lights gather around a quiet gap."
		"village_gathering_order":
			return "Three trades signed the well rim. A water carrier, a keeper of books, and a bell keeper each left a mark for the last gathering."
		"village_gathering_restored":
			return "The three marks answer around the well. A hidden line remembers how the village gathered before the road closed."
		"village_last_gathering":
			return "At the last gathering, the village set aside the first clean water, left a lamp in the doorway, and rang once when the road was empty. The register's blank final column is filled with one word: together."
		"reading_crossing":
			return "A drawing pinned above the low shelf shows children in a flat-bottomed boat. Their teacher holds the towrope across deep water."
		"reading_passage":
			return "On a loose practice sheet, a lantern hangs in a covered passage. Small footprints follow its pool of light through the dark."
		"reading_bank":
			return "A drawing beside the door shows reeds on a shallow bank. Children wait there in pairs while the teacher counts them."
		"reading_order":
			return "The lesson slate reads from left to right: cross the deep water; carry light through the dark passage; wait together at the rustling bank. Three drawings around the room illustrate the journey."
		"reading_markers_aligned":
			return "The three study markers now follow the order of the children's lesson slate."
		"reading_lesson":
			return "The final lesson asks each child to draw the safe journey. One page adds a smaller boat beside the first: 'For those who cannot walk fast.' Below it, the teacher wrote: 'We leave together.' The next page is blank."
		"orchard_water_memory":
			return "Three sluices feed the same basin; water returns to the garden."
		"archive_bearing_morning":
			return "Morning record. The eastern window caught the first light. Readers opened the shutters before bringing out the day's volumes."
		"archive_bearing_water":
			return "Water record. A channel carried clean water to the entrance on the south wall. Each arriving reader washed ink from their hands there."
		"archive_bearing_evening":
			return "Evening record. The last reader sat at the western desk to mend torn leaves in the setting light. A needle still lies beside a folded scrap."
		"archive_reflection_map":
			return "The ceiling mural and its shore rubbing assign the western lens to morning light, the middle lens to water at the entrance, and the eastern lens to the evening desk. Small records remain at each place. N on each lens marks north."
		"archive_memory":
			return "The reflecting pool holds a sky that is absent above the ruins."
		"archive_hidden_stair":
			return "Aligned lenses reveal a stair below the archive."
		"gallery_reflection_map":
			return "Each mirror stands beneath one of the procession's lanterns. The mason carved a line between the real shore and its reflection."
		"gallery_memory":
			return "On the pool rim, north and south trade places beneath the waterline. The west mark stays west. Beth's light rests between them."
		"gallery_second_sky":
			return "The mirror shard catches the same stars around a missing place in the reflected sky."
		"gallery_hidden_stair":
			return "Three aligned reflections reveal a stair beneath the starless pool."
		"bell_garden_pattern":
			return "The wall names the callers: watch, boat crews, sowers, watch again. Below, a faint extra line calls the boats back." if story_flags.get("bell_echo_variant", false) else "The wall names the callers: the watch at dawn, boat crews at the landing, sowers in the fields, then the watch at dusk."
		"bell_bench_memory":
			return "Beth curls up on the bench. A watchman carved a crescent into the seat: my call opens and closes each working day."
		"bell_garden_answer":
			return "The bells carried the calls of an ordinary working day across the empty garden."
		"high_steps_wind_map":
			return "Three sockets read: village, upper stair, beacon. A newer plate covers the middle label: guide stragglers back to the refuge." if story_flags.get("high_steps_echo_variant", false) else "Three sockets read, left to right: village, upper stair, beacon. Each vane guided travelers toward its named landmark."
		"high_steps_open_door":
			return "When the three vanes faced the rising path, a lantern appeared beside the upper door."
		"waterworks_channel_map":
			return "The keeper wrote: wash the silt away, fill the drinking bowls, water the beds, then fill the bowls for those still walking."
		"waterworks_wheel_west":
			return "Grit cakes the western wheel. Its chute empties into a sand trap below the intake."
		"waterworks_wheel_center":
			return "Cup rims have worn rings into the shelf below the middle wheel. Its spout reaches the bowls."
		"waterworks_wheel_east":
			return "Strands of orchard root cling to the eastern wheel. Its trough feeds the planting beds."
		"waterworks_gate_open":
			return "The waterwheels clear the intake and restore the first flow. The maintenance board must carry it to the village outlet before the gate can open."
		"waterworks_waiting_bowls":
			return "Three bowls waited at the waterline. Each summer the children carried the first clean bowl to the village well before anyone drank."
		"cistern_valve_pattern":
			return "The lower cistern's water clock gives four turns: east, west, center, west."
		"cistern_basin_balanced":
			return "The three cistern channels settle into an even flow."
		"cistern_shared_water":
			return "The water keeper recorded the dry seasons by household. Each family took one measure at dawn; anyone who missed a turn was written in the next day's margin."
		"cistern_glass_memory":
			return "Through river glass, a fourth waterline appears beneath the cistern clock. Three cups wait beside the mark, one for each shared channel."
		"observatory_star_chart":
			return "The chart pairs crescent with last light, rain-line with the storm pass, and seed with first light. Three notches on the terrace frame the sightings."
		"observatory_sunset":
			return "The western notch frames the last strip of sunset. A watchman's thumb has polished the brass smooth."
		"observatory_storm":
			return "Through the northern notch, a band of rain trails into the mountain pass. The keeper cut flood dates into the sill."
		"observatory_dawn":
			return "The eastern notch frames a gap above the orchard. A planting calendar marks the mornings when first light reaches the seed beds."
		"observatory_orrery_aligned":
			return "The three brass arms settle into the keeper's star chart. A narrow drawer opens beneath the astrolabe."
		"observatory_weather_log":
			return "The drawer holds years of careful weather notes: first floodwater, last spring rain, and the nights the valley's lanterns were lit. The final page is a blank table for the next season."
		"quiet_garden_order":
			return "The gardener carved three scenes: a hand wets the earth, a thumb presses a hollow, then someone takes the night watch."
		"quiet_garden_bench":
			return "A crescent marks the night watcher’s seat. Beth settles in the hollow worn by years of watching the beds."
		"quiet_garden_song":
			return "Three glass chimes answered above the seedling; one white flower opened by the basin."
		"matching_stone_cuts":
			return "A broken chip fits a narrow break at the observatory inscription."
		"crossing_sun_mark":
			return "A green brass button fits an old mark on the buried arch."
		"quiet_garden_memory":
			return "A small green shoot returned where the orchard channels meet."
		"archive_second_image":
			return "The shard shows an older groove beside each arrow. Small plates repeat the grooves at the lenses. Each groove is one quarter turn counterclockwise from its arrow."
		"archive_fourth_path":
			return "A fourth path of reflected light opens a narrow shelf beneath the archive's western wall."
		"archive_hidden_register":
			return "A loose leaf is headed “Borrowed skies.” Its final line asks the keeper to leave the east windows uncovered so the last light has somewhere to go."
		"map_chamber_route":
			return "Flood duty. Fill the cart with clean water. Find a crossing its wheels can use and take the load to the waiting households."
		"map_chamber_spring":
			return "Spring. Water runs clear above the flood line. Two wheel ruts lead away from the filling trough."
		"map_chamber_ford":
			return "Ford. The flood gauge stands a hand above the tallest stepping stone. A cart would sink to its axles."
		"map_chamber_ferry":
			return "Ferry. The landing posts stand on opposite banks. A frayed length of towrope hangs from one. The boat is gone."
		"map_chamber_bridge":
			return "Bridge. Silt streaks the stone below the deck. Paired wheel ruts cross its dry planks."
		"map_chamber_village":
			return "Village. Empty pitchers line the steps. Each door has a chalk mark for the day's water."
		"map_chamber_route_open":
			return "The spring, bridge, and village answer in sequence. A quiet arch opens toward the reflected pool."
		"map_chamber_ledger":
			return "The map keeper recorded flood seasons, bridge repairs, and which homes shared lantern oil. The last page leaves a blank map for a river that never came."
		"river_glass_memory":
			return "Green river glass catches a hidden thread beneath the pool's false sky."
		"bead_resonance":
			return "A blue fleck in a cloudy bead answers the rain-line with a low note."
		"message_from_past":
			return "The old inscription changed: Your hand has been here before."
		_:
			return clue_id.replace("_", " ").capitalize()
