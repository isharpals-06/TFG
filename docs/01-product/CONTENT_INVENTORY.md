# Implemented content inventory

This describes the current source, not a completed release or measured playtime. Counts refer to distinct puzzle stages; the crossing introduction, keepsake discoveries, refuge object placement, and optional history records are not counted as separate puzzles. The approximately 2–3 hour first-play target remains open.

## Main journey

Twelve main locations: crossing, ruins, orchard, waterworks, empty quarter, Archive, map chamber, reflection gallery, Bell Court, highland refuge, High Steps, and observatory. The crossing introduces the medallion; the ruins introduce the sleeping Beth and unreadable inscription. The refuge provides rest, local history, and object-placement interactions between the bells and ascent.

| # | Location | Required mechanism | Persistent completion flag |
| --- | --- | --- | --- |
| 1 | Ruins | Return the resonator pattern from the mosaic | `first_gate_open` |
| 2 | Orchard | Align the sluices and restore the basin | `orchard_water_restored` |
| 3 | Waterworks | Restore the keeper's wheel round | `waterworks_solved` |
| 4 | Waterworks | Connect all nine maintenance channels without leaks | `waterworks_board_solved` |
| 5 | Empty quarter | Restore four household objects using doorway evidence | `quarter_household_restored` |
| 6 | Empty quarter | Reconstruct the four-traveler crossing within seventeen oil measures | `quarter_bridge_solved` |
| 7 | Archive | Align the three lenses from the mural | `archive_puzzle_solved` |
| 8 | Map chamber | Find a dry crossing for the spring-water cart | `map_route_solved` |
| 9 | Reflection gallery | Align the reflected stones | `gallery_lights_solved` |
| 10 | Bell Court | Return the bell pattern; heavy hint use adds a fifth note | `bell_court_solved` |
| 11 | High Steps | Align the wind vanes; heavy hint use alters the middle direction | `high_steps_aligned` |
| 12 | Observatory | Align the astrolabe using the keeper's chart | `observatory_orrery_solved` |
| 13 | Observatory | Restore the five linked signal lanterns | `observatory_signals_solved` |

After the signals, the medallion activates the inscription. Its animated message is the only clear sign of the protagonist's connection to the world's past. Ending/Continue persistence uses `ending_revealed`; it is not another puzzle.

## Optional puzzles

Four branch locations supplement puzzles in main areas: quiet garden, reed causeway, west-house reading room, and lower cistern.

| Location | Optional mechanism | Persistent completion flag |
| --- | --- | --- |
| Quiet garden | Return the garden's three-note song | `quiet_garden_song_solved` |
| Reed causeway | Follow the seven-hop stepping-stone rhythm | `causeway_solved` |
| Reading room | Arrange study markers from the lesson pictures | `reading_puzzle_solved` |
| Lower cistern | Restore the water-clock valve sequence | `cistern_solved` |
| Lower cistern | Divide eight measures equally with three vessels | `cistern_measure_solved` |
| Archive | Reveal and solve the mirror shard's second lens path | `archive_fourth_path_solved` |
| Village well | Connect three history records and return the gathering sequence | `village_gathering_solved` |

These seven puzzles reward ordinary valley history, restoration, or a connecting path. They do not explain the traveler's identity or gate the main ending. The model's oil is a resettable puzzle quantity, not a timer or consumed keepsake.

## Connected environmental discoveries

The waterworks spillway tally records why field gates stayed closed after the flood silted the intake. An oilcloth bundle in the Archive protects grafting drawings intended for the young trees carried uphill. A living cutting at the highland refuge supplies a quiet payoff to the orchard's earlier grafting label. Each object can be examined again, records its own journal entry and observation flag, and remains visible after Continue. These are authored discoveries, not additional puzzles, gates or measured playtime. The bundle opens after inspection; its art and the other two props live in `src/art/valley_history_art.gd`.

## Evidence and remaining work

Interactions and completion transitions live in `src/scenes/prologue.gd`. Rule modules include `src/core/channel_board.gd`, `bridge_model.gd`, `signal_lanterns.gd`, and `water_measure.gd`. Journal and hint catalogs supply observations and guidance.

Direct-position, walking, heavy-hint, and camera-turn journey checks cover the required route and ending/Continue. Separate area checks cover optional mechanisms; [TEST_PLAN.md](../05-testing/TEST_PLAN.md) gives their scope and commands. Known-answer execution time does not measure a new player's reading, exploration, or solving time.

See [CONTENT_PLAN.md](../04-development/CONTENT_PLAN.md) for pacing goals and [COMPLETION_AUDIT.md](../04-development/COMPLETION_AUDIT.md) for unfinished release work. New content must strengthen the journey rather than add empty travel or repeated mechanisms to inflate duration.
