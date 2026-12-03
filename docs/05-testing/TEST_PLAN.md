# Test Plan

## Directional mechanism readouts

Run `scripts/test_garden.ps1 -TestScript tests/bearing_regression.gd -SuccessMarker 'BEARING_REGRESSION: PASS' -MaxFrames 6000`, optionally adding Windows `-Pack`. The test loads the actual Orchard, Gallery, High Steps and Observatory scenes with their room collision, then samples twelve mechanisms at four bearings, four camera orientations and both text sizes (384 views). It checks current-state wording and header width, actual turns and disk reloads, hint panel release/restoration and completed-target removal. The prompt regression additionally requires both remapped inspect/turn actions for these targets. Eight native rotated-room captures, one per area/text size, were reviewed. This does not establish human clue comprehension, every display scale or first-play duration.

## Controller devices and complete controller journey

Use `-TestScript tests/controller_device_regression.gd -SuccessMarker 'CONTROLLER_DEVICE_REGRESSION: PASS' -MaxFrames 12000` with the isolated launcher and optional Windows `-Pack`. It checks mapping acceptance on devices 0/1/3, real injected movement/menu events on 1/3 in both text sizes, footer width, and a device-three remap reloaded and used to examine a clue from all three IDs. The replaced button must stop examining; resetting controls must restore slot-independent defaults. These events are synthetic and do not simulate physical reconnection or hardware.

Use `-TestScript tests/controller_journey_regression.gd -SuccessMarker 'CONTROLLER_JOURNEY_AUDIT: PASS' -MaxFrames 60000` for device-three stick/button events across the twelve-room/four-angle main route. All eighteen journey actions, panel opening/cancellation, journal scrolling, ending Return and title Continue are exercised without keyboard input. The inherited route uses known solutions and generated paths. It does not establish physical controller drivers, dead-zone comfort, hardware disconnection behavior or human first-play duration.

## Full custom-keyboard journey and prompt coverage

Use `scripts/test_garden.ps1 -TestScript tests/custom_controls_journey_regression.gd -SuccessMarker 'CUSTOM_CONTROLS_JOURNEY_AUDIT: PASS' -MaxFrames 60000`, optionally with Windows `-Pack`. Every remappable action receives a unique F1–F18 binding, which reloads before play. Movement, run, interactions and camera commands use injected `InputEventKey` events across twelve main areas and four orientations; inventory/journal/pause open and close in each area, hints are checked in the ten later areas after Beth wakes, and custom movement scrolls accumulated journal text. Ending Return and title Continue use default menu keys. All eighteen bindings must survive Continue. The route uses known solutions and generated walking paths; this proves event integration, not physical devices, OS shortcut handling, human usability or first-play duration.

Use `-TestScript tests/prompt_regression.gd -SuccessMarker 'PROMPT_REGRESSION: PASS' -MaxFrames 6000` to check 166 available target IDs across 576 sampled target states in all sixteen areas. The fixtures combine representative observation/completion flags, special measuring stages and item context. Every selected target must supply its own nonempty prompt; changed puzzle controls show custom Q/R actions. This positions the traveler directly and does not prove every possible flag combination or physical accessibility.

Channel checks additionally cover all nine pieces at 0/180 degrees and zoom 0.9/1.1 with larger text, checking that the frame/troughs fit above the message panel under normal turn feedback. Quarter turns can make the full board taller than the available viewport; full-board fitting is conditional on available space.

## Bell Court presentation response

The existing `tests/bells_regression.gd` check (`BELLS_REGRESSION: PASS`) also verifies that a normal-motion ring starts a short pull response and that it settles, while Reduced motion leaves the pull still. Both normal/fifth-echo variants retain wrong-input recovery, saved partial progress, completion and the refuge exit. These checks do not establish the relief's visual readability; use rendered review at the carving and pull approaches for that evidence.

## Save failure and forced termination

Failure coverage also carries an unsuccessful reveal-save into the ending, checks its warning and Return retry in both text sizes, and verifies that retry preserves the ending flag and journal message before leaving.

Use the isolated launcher with `-TestScript tests/save_failure_regression.gd -SuccessMarker 'SAVE_FAILURE_REGRESSION: PASS' -MaxFrames 6000`, optionally adding Windows `-Pack`. A real directory obstruction prevents opening the temporary save path. In both text sizes, Save and return must retain the live journey, show an unclipped warning, preserve healthy primary/backup bytes, allow Resume and persist previously unwritten progress after removing the obstruction. Expected `Could not open the temporary save file` warnings are part of this check.

Run `powershell -ExecutionPolicy Bypass -File scripts/test_interrupted_save.ps1`, optionally with `-Pack 'build/The Forgotten World.exe'`. Its test subclass pauses after real temporary-file verification, backup rotation and primary promotion. The harness observes the specific live child's marker, terminates that process and starts a fresh verifier. Inventory, selection, puzzle state, hint counters, checkpoint, paired ending/journal data and title Continue must recover as a coherent old/new snapshot. All APPDATA and process markers are isolated; failure retains logs and success cleans a verified temporary directory. Three forced boundary terminations do not simulate power loss, an interruption inside a filesystem call, a full disk or another computer.

## Multiple events in one frame

Run the isolated launcher with `-TestScript tests/input_dispatch_regression.gd -SuccessMarker 'INPUT_DISPATCH_REGRESSION: PASS' -MaxFrames 6000`, adding the Windows `-Pack` argument when validating an export. A deliberate press, keyboard echo, unrelated key, controller-stick updates and releases arrive before the next frame. Puzzle turns, camera turns/zoom/snap, panel opening/closing and all three hint shortcuts must respond once; each hint charges the expected cost once. Controller and remapped-key activation also receive burst checks. This reproduced multiple turns and immediate panel closures before event-specific dispatch was implemented; it is synthetic event evidence, not a physical hardware review.

## Controls and defaults regression

Run `scripts/test_garden.ps1 -TestScript tests/controls_regression.gd -SuccessMarker 'CONTROLS_REGRESSION: PASS' -MaxFrames 12000`, optionally with the Windows `-Pack` argument. It navigates all remapping rows by synthetic D-pad events in both text sizes, checks focus scrolling, captures keyboard/controller changes, rejects conflicts, cancels a capture, reloads overrides and resets exact live defaults without losing journey data. All eighteen keyboard actions are rebound and reloaded; a custom physical-key event must wake Beth while its replaced default does nothing. Menu cancellation covers Controls, Settings, traveler choice and save-replacement confirmation. This does not prove physical controller/hardware behavior or a complete custom-binding playthrough.

## Observatory geometry regression

Use the isolated launcher with `-TestScript tests/observatory_regression.gd -SuccessMarker 'OBSERVATORY_REGRESSION: PASS'`, optionally adding the usual Windows `-Pack` argument. It recovers an old altar checkpoint, drives movement into the altar, checks floor anchors, reads all three sightings, solves the astrolabe, reads its drawer, walks toward the inscription, and reloads saved alignment. The full journey regression separately checks the inscription animation, ending, and Continue.

## Verification status

Automated interaction-driven route checks have reached the ending and restored its save. These checks do not establish visual quality, physical controller usability, or first-play duration. A complete manual release playthrough remains open.

Before release, review a fresh save and Continue path, all main puzzles without hints, the map chamber's wrong-place reset, saved sequence, Archive return and gallery exit, the lower cistern's water-clock clue, saved valve sequence and return, the optional causeway's wrong-step/reset and return paths, the archive's mirror-shard fourth path and still-open stair, optional hint levels and consequences, inventory full/swap/use behavior, controller and keyboard flow, settings, text scaling, reduced motion, save migration, autosave, and the ending. Verification is part of the authorized implementation work.

## Repeatable garden regression

Run `powershell -ExecutionPolicy Bypass -File scripts/test_garden.ps1` from the project root. To check the exported resources, append `-Pack 'build/The Forgotten World.exe'`.

The launcher gives the test a fresh temporary APPDATA directory and restores the environment afterward, protecting player saves. It checks the unread-carving gate, incorrect first note, saved partial sequence, water–seed–moon solution, journal reward, orchard return checkpoint, and garden re-entry. It positions the traveler at targets and invokes interaction handlers; it does not test walking or actual device input.

It also checks that read clue targets remain available for unsolved puzzles in thirteen route areas and that repeated garden clue readings do not duplicate journal entries.

## Village geometry regression

The village check also inspects all four doorways after restoration, verifies their journal evidence and inspection-only prompts, attempts to turn each completed niche without changing its objects, and repeats the inspections after title Continue. It then completes the seeded gathering and departure model to check that preserved discoveries do not obstruct either route.

Use `-TestScript tests/village_regression.gd -SuccessMarker 'VILLAGE_REGRESSION: PASS'` with the isolated launcher. It recovers a checkpoint inside the well, drives movement into the well base, solves the household puzzle and optional gathering, then takes the Archive stair. Gathering prerequisites are seeded directly; acquisition of the three cross-area records is outside this check. Garden regression now also checks raised-bed collision, old-checkpoint recovery, and floor anchors around all three garden obstacles.

## Gallery pool regression

Use the isolated launcher with `-TestScript tests/gallery_regression.gd -SuccessMarker 'GALLERY_REGRESSION: PASS'`. It recovers a saved position inside the pool, drives movement into the rim, checks that controls are on shore, solves the mirrors, and takes the stair to Bell Court. Add the usual `-Pack` argument for Windows embedded-resource validation.

## Full-route regression

Run the isolated launcher with `-TestScript tests/journey_regression.gd -SuccessMarker 'JOURNEY_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It collects the medallion, solves every required mechanism, reaches the inscription and ending, returns to the title, and uses Continue to restore the ending save. It verifies the saved message and ending flag. It positions the traveler beside targets and supplies known answers, so it does not establish walking quality, puzzle comprehension, input-device usability, or first-play duration. The launcher rejects Godot errors even when a script prints its success marker.

## Archive room regression

The check also begins with an older position inside the Archive pool, verifies floor recovery, drives movement into the rim, and checks that available interaction anchors remain outside the pool footprint.

Use `-TestScript tests/archive_regression.gd -SuccessMarker 'ARCHIVE_REGRESSION: PASS'` with the isolated launcher. It reads the three new records, reloads partially aligned lenses, solves the main and older alignments, reads the hidden keeper record, and verifies onward passage and saved records. The older-image unlock is seeded directly; this check does not cover acquiring or using the mirror shard.

## Reading-room route regression

The reading-room check also drives movement actions into the furniture boundary, verifies the study marker is reachable from the floor, and walks away. It exercises Godot physics rather than teleporting for that part of the check.

Use the isolated launcher with `-TestScript tests/reading_regression.gd -SuccessMarker 'READING_REGRESSION: PASS'`, optionally appending `-Pack 'build/The Forgotten World.exe'`. It reads all three drawings, reloads a partially aligned marker, completes the lesson, reads the reward, returns to the village, and verifies the saved record. Physical movement and visual readability still require review.

## Opening route regression

The opening check uses the same launcher with `-TestScript tests/opening_regression.gd -SuccessMarker 'OPENING_REGRESSION: PASS'`. It checks the sleeping-Beth gate, wrong physical-order input, partial-save recovery, non-spoiling progress feedback, the completed-gate guard, and onward passage to the orchard.

## Refuge interaction regression

This check also recovers a checkpoint inside the table, walks into its edge, verifies guest-book access, follows four waypoints around the furniture using movement actions, and checks that interaction anchors stay outside its footprint.

Run `powershell -ExecutionPolicy Bypass -File scripts/test_garden.ps1 -TestScript tests/refuge_regression.gd -SuccessMarker 'REFUGE_REGRESSION: PASS'`, optionally appending the same `-Pack` argument. This reuses the isolated launcher. It prepares all three hearth objects through interaction handlers, checks Beth's arrival and return to following, verifies reduced-motion positioning and walking-away cancellation, and reloads the saved completion record.

## Map chamber geometry regression

Use the isolated launcher with `-TestScript tests/map_regression.gd -SuccessMarker 'MAP_REGRESSION: PASS'`, optionally adding the usual Windows `-Pack` argument. It checks old-checkpoint recovery, movement into a side pool, reachable floor anchors, wrong crossing choices, partial-save recovery, solving, the ledger reward, Archive return and re-entry, and the gallery exit.

## Lower cistern traversal regression

Use the isolated launcher with `-TestScript tests/cistern_regression.gd -SuccessMarker 'CISTERN_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It checks old water-checkpoint recovery, blocked movement between walkways, traversal and return on all three walks, wrong valve recovery, partial-save reload, solving, the ledger, return to waterworks, and onward passage to the village.

## Bell Court geometry and variant regression

Use the isolated launcher with `-TestScript tests/bells_regression.gd -SuccessMarker 'BELLS_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It enters Bell Court with zero and eight prior hint uses, verifies variant selection, recovers a wall checkpoint, drives movement into the rear wall, checks floor anchors, reads clues, tests wrong input and partial-save reload, solves both sequences, and takes the refuge door.

## Waterworks traversal regression

Use the isolated launcher with `-TestScript tests/waterworks_regression.gd -SuccessMarker 'WATERWORKS_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It checks old basin-checkpoint recovery, blocked water movement, dry interaction anchors, walking around both sides and behind the wheels, wrong wheel recovery, partial-save reload, solving, a cistern visit and return, and the village exit. The walking helper is shared with the refuge check.

## Opening obstacle coverage

The opening regression also starts from an older checkpoint inside the altar, tests altar and resonator collision with movement input, walks to collect the medallion and approach the arch, and checks initial interaction anchors against obstacle outlines. It continues through the first puzzle to the orchard. Other opening interactions still use direct positioning in this automated check.

## High Steps geometry and variant regression

Use the isolated launcher with `-TestScript tests/steps_regression.gd -SuccessMarker 'STEPS_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It enters with zero and twelve prior hint uses, verifies variant selection, recovers a pedestal checkpoint, tests collision and floor anchors, reads the bearings, reloads partial alignment, solves both variants, walks to the observatory door, and enters.

## Orchard geometry and branch regression

Use the isolated launcher with `-TestScript tests/orchard_regression.gd -SuccessMarker 'ORCHARD_REGRESSION: PASS'`. It checks old trunk-checkpoint recovery, basin-wall collision, walking through the central opening, initial floor anchors, a closed drawgate, saved sluice alignment, water restoration, seed pickup and planting, garden entry/return, causeway entry/return, and onward waterworks passage. Source and Windows embedded-resource validation passed.

## Causeway traversal regression

Use the isolated launcher with `-TestScript tests/causeway_regression.gd -SuccessMarker 'CAUSEWAY_REGRESSION: PASS'`. It checks water-checkpoint recovery, walking blocked at shore, selecting adjacent stones, landing on the selected stone, partial-save checkpoint accuracy, wrong-choice return, all seven hops, walking the restored path, and entry to the waterworks. Both normal and reduced-motion settings run. Intermediate stone selection positions the traveler near the chosen edge of the current stone; it does not test physical controller input.

## Cistern measuring regression

Use the isolated launcher with `-TestScript tests/measure_regression.gd -SuccessMarker 'MEASURE_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It verifies conservation, capacities, and a hint-guided solution from all 24 distributions, then completes the seven-pour room interaction, tests refill and partial-save sanitization, collects the reward, returns, and reloads completion.

## Observatory signal regression

The signal check also verifies selected-control focus, hidden overhead markers, Beth's clearance from the shutter in all four orientations and both motion modes, and release of her observation point when opening hints or completing the puzzle. Channel regression separately checks that the shared observation-point handling preserves board clearance and subsequent following. These checks cover the chosen middle signal and the documented bounds, not every intermediate camera angle or approach.

Use the isolated launcher with `-TestScript tests/signals_regression.gd -SuccessMarker 'SIGNALS_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It checks hint-guided recovery and reversible toggles from all 32 configurations, inscription gating, a saved non-default light state, completion, and the journal reward. Observatory geometry and full journey checks now solve the required signal stage too. These do not establish first-player difficulty or visual readability.

## Panel input regression

Use the isolated launcher with `-TestScript tests/panels_regression.gd -SuccessMarker 'PANELS_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It injects keyboard and joypad events through Godot input dispatch, tests opening/cancelling panels in normal and large text, checks movement and journey-clock restoration, navigates to the second hint and accepts it exactly once, then navigates to Continue at the title. Synthetic events do not verify physical controller hardware or visual clipping.

## Panel layout regression

Use the isolated launcher with `-TestScript tests/layout_regression.gd -SuccessMarker 'LAYOUT_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It checks viewport bounds and button text/containment for full inventories, swap mode, all keepsake descriptions, journal, hints, and pause in both text sizes. A source rendered review of the large-text four-item swap panel showed its close button fully visible. This does not substitute for a complete art/readability review.

## Walking full-journey regression

Run the isolated launcher with `-TestScript tests/walking_journey_regression.gd -SuccessMarker 'JOURNEY_REGRESSION: PASS' -MaxFrames 60000`, optionally adding the Windows `-Pack` argument. It uses a conservative navigation grid derived from room obstacle outlines, walks via movement actions to every required interaction, verifies the nearest target, and inherits the required puzzle/ending/Continue checks. The navigation grid exists only in the test; players retain direct movement. This check uses known puzzle answers and does not establish natural discovery, camera-turn usability, physical controller behavior, or first-play duration.

## Waterworks channel-board regression

Use the isolated launcher with `-TestScript tests/channels_regression.gd -SuccessMarker 'CHANNELS_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It checks the complete route, breaking each of its nine segments, four-turn reversibility, gate prerequisites, high-bit saved rotations, restoration history, and village passage. It also checks that Beth waits outside the board during tile focus, the overhead marker is hidden, and her observation point is released after completion. Waterworks traversal and full journey checks solve this stage too. Rendered dry, partial-flow and solved configurations show all nine pieces, reciprocal wet seams, focus corners and unobstructed ports at the reviewed position. Other positions/angles still need visual review.

## Village bridge-model regression

Use the isolated launcher with `-TestScript tests/bridge_regression.gd -SuccessMarker 'BRIDGE_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It checks empty/oversized parties, the seventeen-measure optimum, exhausted oil, hint-guided recovery from the initial state, stair prerequisites, partial-save validation, free reset, reward, and Archive passage. Village and full journey checks solve this stage too. Rendered review moved the lever below the model to keep both banks visible.

## Progress guidance regression

Use the isolated launcher with `-TestScript tests/guidance_regression.gd -SuccessMarker 'GUIDANCE_REGRESSION: PASS' -MaxFrames 12000`, optionally adding the Windows `-Pack` argument. Twenty-two stage fixtures in both text sizes check forward objectives, header fit, near-solution hints and the corresponding available interaction. They include completed stages with unread clue flags, collected rewards and refuge carry/place states. Two additional gallery runs use actual puzzle actions without reading the mural, then load the saved completion into a fresh scene; the objective must point to the stair and the unread record must remain absent. All three post-ending hint levels avoid repeating the unavailable inscription action. Resumed messages cover the departure model, measuring lesson and signal lanterns. This validates these transitions rather than every possible flag combination or human navigation.

## Save recovery regression

Use the isolated launcher with `-TestScript tests/save_recovery_regression.gd -SuccessMarker 'SAVE_RECOVERY_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It checks malformed top-level numeric fields, unsupported/fractional versions, interrupted JSON, healthy-backup preservation after recovery, large finite number bounds, nested orientation bounds, versions 1–3, legacy bindings, and clean failure when both saves are unsupported. Fixtures use a temporary APPDATA directory and never touch player saves.

Legacy variant fixtures also cover versions 1–3 at zero, eight and sixteen hint requests: reached rooms with missing decisions infer the appropriate bell/vane variant, while explicit normal decisions remain normal.

## Heavy-hint walking journey regression

Use the isolated launcher with `-TestScript tests/hinted_journey_regression.gd -SuccessMarker 'HINTED_ROUTE_AUDIT: PASS' -MaxFrames 60000`, optionally adding the Windows `-Pack` argument. It walks the required route, requests two level-three hints through the real panel in each available main room, checks displayed versus charged escalation, solves the five-note Bell Court and altered High Steps, reaches the ending, and restores Continue. It verifies persistent hint trace and variant flags plus cleared local echo. Source validation used 22 requests and 176 trace points. This establishes completable variants, not player-perceived balance.

## Camera-turn walking journey regression

Use the isolated launcher with `-TestScript tests/camera_journey_regression.gd -SuccessMarker 'CAMERA_JOURNEY_AUDIT: PASS' -MaxFrames 65000`, optionally adding the Windows `-Pack` argument. It dispatches keyboard turns in both directions, toggles snap, alternates zoom, and walks the required route with larger text enabled. Across twelve rooms it uses all four orientations, checks that the traveler stays between the header and message panel at required targets, checks upright traveler/Beth transforms, and inherits ending/Continue checks. Its movement helper compensates for the current camera orientation. This does not prove every room at every angle, all intermediate turn frames, natural discovery, or physical hardware behavior.

A rendered review at the village departure lever reproduced a larger-text overlap: feet at viewport Y=138 with messages starting at Y=129. HUD-aware camera framing moved the feet above the panel. Captures at all four angles confirmed upright actors at this location. The scenery rotates as a flat painted room; these controls do not provide new rendered sides of buildings.

## Cistern measuring-station presentation

Use the isolated launcher with `-TestScript tests/measure_regression.gd -SuccessMarker 'MEASURE_REGRESSION: PASS' -MaxFrames 12000`, optionally adding the Windows `-Pack` argument. Besides water conservation, capacity, state-aware recovery, reset/save, reward discovery and return, it checks vessel focus and live numeric readings at all three approaches, four orientations and both motion settings. Beth must settle clear of all three vessels, inside the viewport and between HUD bands; the traveler must stay above messages. Hint panels/completion release the observation point. Both text sizes must fit the readings plus selected-source caption in the header. These checks do not establish every zoom, intermediate camera angle or physical input.

## Archive lens presentation

Use the isolated launcher with `-TestScript tests/archive_regression.gd -SuccessMarker 'ARCHIVE_REGRESSION: PASS' -MaxFrames 30000`, optionally adding the Windows `-Pack` argument. The check covers the three lens approaches in both text sizes, both motion settings and four quarter-turn orientations (48 selected views), current-bearing/header fit, inspect/turn prompts and traveler HUD clearance. Panels/completion release lens focus. It also covers clue-objective refresh, solved-without-read objective priority, partial-save restoration, both alignments, optional reward and onward travel. It does not prove all zoom levels/intermediate angles or human clue comprehension.

## Connected valley-history discoveries

Use the isolated launcher with `-TestScript tests/valley_history_regression.gd -SuccessMarker 'VALLEY_HISTORY_REGRESSION: PASS' -MaxFrames 12000`, optionally adding the Windows `-Pack` argument. Six cases walk to the three objects in both text sizes, dispatch the actual examine key, check journal/status/observation flags, reread without duplicates, preserve inventory and puzzle state, and load the saved discovery into a new scene. Objects remain available after Continue. Save-recovery fixtures also cover their catalog flag/record pairs. This establishes interaction/persistence at those approaches, not every camera view or human narrative comprehension.

## Offline credits regression

Use the isolated launcher with `-TestScript tests/credits_regression.gd -SuccessMarker 'CREDITS_REGRESSION: PASS'`, adding the Windows `-Pack` argument to verify the packaged Markdown resource. It opens asset and engine notice pages, checks the current provenance entries, complete engine license texts and component copyright owners, scrolls each page with joypad events, and cancels back through About to the title. Normal and large-text menu buttons must fit and not overlap, including a title with Continue. This checks content availability and synthetic controls, not a final rights review or physical controller.

## Audio signal and lifecycle regression

Use the isolated launcher with `-TestScript tests/audio_regression.gd -SuccessMarker 'AUDIO_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It decodes all generated area loops and event effects, checks non-silent/unclipped PCM, compares each loop join with nearby sample changes, and bounds the current two-ambience/one-effect mix at default gains. It steps a crossfade to its midpoint to check gain-power balance, interrupts another fade, checks that the newest area settles with one player, and exercises ambience off/on plus journey-exit cleanup. Ambience muting intentionally leaves event sounds available. These are signal/control checks, not listening, speaker/headphone, or artistic approval.

## Room-transition save regression

Use the isolated launcher with `-TestScript tests/transition_save_regression.gd -SuccessMarker 'TRANSITION_SAVE_REGRESSION: PASS' -MaxFrames 30000`, optionally adding the Windows `-Pack` argument. A test-only RunState subclass records each primary save after the real writer runs. Twenty-five transition cases cover all nineteen arrival/return methods, branch/backtracking entry arguments, and a pre-existing normal bell variant. Each runs with normal and reduced motion. Replaying the source baseline and every committed arrival through the real loader/room scene checks source-or-destination restoration, control availability, solid-floor recovery, retained inventory/puzzle values, and variant decisions. The grouped implementation produces 100 snapshots across those cases.

This replays committed files rather than terminating Windows during a filesystem rename. Malformed/truncated primary and backup behavior has separate recovery coverage. Puzzle-reward interruption still needs broader review; the inscription sequence has the separate check below.

## Inscription save regression

Use the isolated launcher with `-TestScript tests/inscription_save_regression.gd -SuccessMarker 'INSCRIPTION_SAVE_REGRESSION: PASS'`, optionally adding the Windows `-Pack` argument. It runs the actual reveal in all four normal/reduced-motion and normal/large-text combinations, observes intermediate glyphs only in normal motion and the complete-message reading pause in both, and replays each committed save through title Continue. Eight snapshots cover replayable starts and completed endings. Every completed snapshot must pair the ending flag and journal message; unfinished snapshots must return control in the observatory with the medallion ready to replay and no premature journal message.

Save-recovery fixtures separately cover versions 1–3 with missing completed-ending messages, explicit unfinished endings, a full imported journal, and duplicate completion. These checks establish state/timing behavior, not a first-player narrative or visual review.

## Puzzle completion save checks

Use the isolated launcher with `-TestScript tests/puzzle_save_journey_regression.gd -SuccessMarker 'PUZZLE_SAVE_AUDIT: PASS' -MaxFrames 60000`, optionally adding the Windows `-Pack` argument. It inherits the heavy-hint walking journey and records real file writes. The first committed appearance of each of thirteen required completion flags must include its automatic reward (when one exists) and a cleared local echo. It also rejects a full resonator count persisted with a closed gate. This inspects every committed journey snapshot and completes ending/Continue; it does not reload every individual puzzle snapshot.

Run `-TestScript tests/optional_puzzle_save_regression.gd -SuccessMarker 'OPTIONAL_PUZZLE_SAVE_REGRESSION: PASS'` for seven optional final actions in both motion modes. The fourteen completions check grouped solved/reward/echo data, keep the measuring drawer record for explicit discovery, and check that an unfinished normal-motion hop has not committed its new landing. The Archive's second lens path now clears local echo like the other solved puzzles.

Recovery fixtures exercise the catalogued flag/record rules, observation flags recovered from recorded clues, protected records in a full import, and replay of an old final-count resonator save. No unobserved record should be awarded. The test-only writer tracer observes actual file writes rather than deferred save requests. Filesystem termination, arbitrary partial attempts, first-player clarity and hardware review remain separate.

## Creator playtest archive verification

Run `powershell -ExecutionPolicy Bypass -File scripts/package_playtest.ps1` after export. The builder requires the executable's export checksum, verifies its staging copy, extracts the candidate ZIP, requires the exact seven-file inventory, verifies the inner manifest and all six payload hashes, then calls the standalone startup check on the extracted executable. Replacement happens after these checks; a unique backup path in the output directory supports Windows PowerShell's replacement API. The final ZIP gets an outer SHA-256 sidecar. Successful temporary cleanup is restricted to the builder's own verified staging directory; failed staging is retained for inspection.

Initial creation and replacement of an existing archive require separate observed successful runs. This checks packaging and headless local launch, not visible play, hardware compatibility, human feedback or release approval. The guide and blank feedback template support a later first-play review; creating them does not establish the game's duration.

## Application focus suspension

Use the isolated launcher with `-TestScript tests/focus_regression.gd -SuccessMarker 'FOCUS_REGRESSION: PASS' -MaxFrames 12000`, optionally adding the Windows `-Pack` argument. Synthetic application-focus notifications must freeze movement, a bound story tween, play/autosave counters and audio pause state; held keyboard/controller action strengths clear before resuming. Repeated focus-out events must not lose the prior tree pause state. Notes, hints, keepsakes and Pause retain their panels and resume through their normal close paths. Muted ambience stays stopped. Actual inscription sequences in normal/reduced motion stay at their current text without committing during 300 suspended fixed frames, then reach the ending and record the message after focus returns.

The implementation uses [Godot's scene pause model](https://docs.godotengine.org/en/stable/tutorials/scripting/pausing_games.html); the always-processing RunState node handles focus restoration but excludes paused frames from the clock. Audio pause properties follow [AudioStreamPlayer's documented process-mode behavior](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer.html). The test establishes engine-state behavior from injected notifications, not native Windows event delivery, physical controller reconnection or listening on audio hardware.

## Guarded window closing

Use the isolated launcher with `-TestScript tests/quit_regression.gd -SuccessMarker 'QUIT_REGRESSION: PASS' -MaxFrames 12000`, optionally adding the Windows `-Pack` argument. Eight real temporary-file obstructions cover gameplay, hints, a title control capture and the ending in both text sizes. The check verifies retained live state and healthy save files, dialog/text bounds, focus-loss ordering, keyboard/controller cancel without leaking input, failed retry without stacked dialogs, and successful retry through Enter/controller South. Only the final process exit is intercepted by a test subclass; saved progress is loaded to verify the retry.

Run `powershell -ExecutionPolicy Bypass -File scripts/test_window_close.ps1`, optionally with `-Pack 'build/The Forgotten World.exe'`, for native Windows delivery. It launches three owned hidden Godot processes with isolated APPDATA, reads each process's own native window handle and checks its Windows process owner before posting WM_CLOSE. Fresh-title and healthy-journey closes must exit; an obstructed close must remain alive with unchanged healthy saves until the obstruction is removed and a second close is sent. Fresh verifier processes load the latest saved progress. The harness kills only an owned probe on timeout and retains failure logs; successful cleanup is restricted to its verified temporary root. This is native message delivery, not a physical mouse/Alt+F4 or power-loss test. Godot's default auto-accept quit is disabled so [close requests](https://docs.godotengine.org/en/stable/classes/class_scenetree.html#class-scenetree-property-auto-accept-quit) cannot bypass the save result.
