# Data and Save Design

There is no database server. Journey state is stored locally at `user://forgotten_world_save.json`.

## Save schema version 3

- `version`: integer schema version.
- `presentation`: selected traveler palette.
- `inventory`, `selected_item_id`: stable item IDs and selected item, bounded to four slots.
- `journal_entries`: stable clue IDs, in discovery order.
- `puzzle_progress`: per-puzzle values such as resonator sequence, sluice states, lens positions, the causeway's seven-step rhythm, the waterworks' four-mark wheel order, the lower cistern's four-turn valve pattern, the reading room's three study markers, the map chamber's three-place route sequence, and the observatory's three astrolabe arms. Nested maps are rebuilt from known keys; orientations and sequence counts are clamped to their legal ranges.
- `story_flags`: progression and optional-discovery flags, including entry to the optional lower cistern, reading room, and map chamber; their clues, solved states, and records; the archive's independent fourth-path puzzle and hidden-leaf record; the waterworks map and bowl record; plus the observatory chart, required astrolabe alignment, and optional weather ledger.
- `hint_echo`, `total_hint_points`, `local_hint_points`, `hint_uses`: escalating hint consequence.
- `journey_started`, `seconds_played`: journey presence and elapsed playtime.
- `checkpoint`: known room ID and bounded world-space position. Room arrivals commit it together with their related progression/branch/variant flags, after recovering a safe floor point.
- `settings`, `input_bindings`: local options and user control overrides.

Version 1 saves are accepted and receive a conservative estimated hint-use count. Unknown future versions are rejected. The current checkpoint list includes the optional `reed_causeway`, `reading_room`, and `cistern_vault` phases and the main-route `waterworks` and `map_chamber` rooms. Earlier single-binding and current per-device input bindings are accepted and filtered against supported actions and valid key/button ranges.

Versions 1–3 also repair absent Bell Court/High Steps variant decisions when the corresponding reached flag is present, using the loaded request count (including version 1's estimate). An explicitly stored false decision remains false even if later requests crossed the threshold. The schema remains version 3; grouped room commits change write ordering, not the serialized field format.

Completed endings also require the `message_from_past` journal ID. If an older reached ending lacks it, loading adds it in memory. At the 128-entry import limit, the oldest entry makes room for this mandatory ending record; normal project content remains below that limit. Loading does not rewrite files, and explicit unfinished endings receive no message. Fresh inscription completion saves the flag and message in one record, with no duplicate clue on repeated completion.

## Current limitations

Writes go to a temporary file, rotate a valid prior file to `.bak`, then replace the primary save. Loading falls back to the backup when the primary JSON is malformed. Inventory IDs and capacity, clue IDs and count, boolean story flags, supported settings, nested puzzle keys and ranges, binding actions and ranges, bounded hint counters/playtime, and checkpoint coordinates are validated before use. The current room and a bounded player position are saved; named save slots are not implemented.
