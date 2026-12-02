# Data Flow

## Interaction

Movement input → nearest visible target → contextual prompt → examine/take/activate/use action → authored feedback → persistent state update when needed.

Continuous movement reads held actions during physics updates. Discrete journey commands read `InputEvent.is_action_pressed` in `_unhandled_input`, so only the current event triggers a command. Frame-wide `Input.is_action_just_pressed` must not dispatch these commands: unrelated stick updates, key releases or other events in the same frame could otherwise repeat puzzle turns, camera commands and panel toggles. Keyboard echo is ignored. Menu-consumed events do not reach the journey handler.

## Puzzle

Observe environment → examine a clue → add a clue ID to the journal → experiment without resource loss → update puzzle state → show a visible world response → autosave. The optional causeway stores progress through its seven-step crossing pattern and supports returning to the orchard mid-puzzle. After solving the waterworks sequence, the player may enter the lower cistern, read its water-clock pattern, use river glass to reveal an extra waterline, turn the three valves through a saved four-step sequence, and study the optional water-sharing ledger. Restoring the village households opens an optional west-house room whose three saved study markers follow the lesson slate; solving the puzzle reveals a book of children's river-path lessons. The Archive's main stair leads to a saved three-place map sequence; tracing spring, bridge, then village opens the way to the reflection gallery, while the player can return to the Archive at any time. In the archive, the optional mirror-shard clue enables a second lens solution after the main stair opens; solving it reveals a separate history record and leaves the main exit available.

## Hint

Open Beth's hint panel → choose level 1, 2, or 3 → provide the matching authored clue → increment the journey-wide hint-use count and echo → increase added echo on repeated requests → update Beth/world appearance. Solving a puzzle clears the local echo; the journey-wide trace remains.

## Inventory

Take item → add if a slot is free → otherwise open the exchange panel → protect the medallion → replace a selected non-story item → select and inspect an item → use on an authored compatible target.

## Save

The ending displays any unresolved save failure carried from the reveal. Its Return to title retries the save and remains on the ending on failure, preserving the live reveal until a successful retry.

Persistent state → JSON version 3 in Godot's per-user data directory. Writes use a temporary file and a `.bak` fallback. Autosave runs every 30 seconds during active play and state-changing interactions save immediately. Continue restores the current area and bounded player position, falling back to story progress for invalid checkpoints.

The writer stores/flushes the temporary JSON, checks the write error and reads back identical contents before rotating the previous healthy primary and promoting the temporary file. These filesystem phases are separate methods; failure records `last_save_error` and emits `save_status_changed(false)`. Success clears the error and emits true. This runtime status is not part of the save schema. The journey keeps a failure reminder alongside authored feedback; the pause panel offers Resume and another Save and return attempt. Failed Save and return stays in the live journey.

The interrupted-save harness pauses a test subclass immediately after each real filesystem phase, terminates that specific process, then starts an unmodified fresh autoload to load and Continue. Verified temporary and rotated states restore the complete previous snapshot; promoted states restore the complete new snapshot. This exercises three replacement boundaries, not power loss or every possible interruption inside a filesystem operation.

Room arrival → update destination collision/recover a safe floor position → `RunState.commit_room_checkpoint` applies the checkpoint and related branch/reached/variant flags → save one complete arrival record. All nineteen doorway/return methods use this grouped commit. A close around the transition can restore its previous committed source or its complete destination; it must not observe a reached room without the hint variant selected for that entry.

On loading an older save, reached Bell Court/High Steps rooms with absent variant decisions infer them from the saved hint-request count. Explicit true or false decisions are preserved. This repair stays in memory until a normal subsequent save; loading does not overwrite the primary or backup.

The inscription's start saves a replayable observatory checkpoint. Its animation and reading pause do not persist a completed ending. `RunState.commit_inscription_reveal` then stores `ending_revealed` and `message_from_past` together, before emitting the clue notification. Older completed saves with a missing message repair that journal entry on load; unfinished saves do not gain it.

Examine, take, activate and item-use handlers run through `RunState.perform_persistent_action`. Nested synchronous actions defer their save requests until the outer action returns, so a mechanism's state, completion flag, automatic journal reward and local-echo reset share one write. Early returns still leave the wrapper normally. This groups writes; it is not an in-memory rollback mechanism. Do not keep the group open over an `await`: doorway arrivals already commit explicitly, and a causeway landing starts a separate grouped action after its hop completes.

Playtime pauses while journal, inventory, hints, pause, and ending overlays are open.
