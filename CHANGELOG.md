# Changelog

No versioned release has been published.

## Unreleased

### Added

- Orchard sluices, Gallery mirrors, High Steps vanes and Observatory arms now show their current cardinal bearing in the upright header when approached. Camera turns do not rotate these readings. Opening a panel or leaving/completing the mechanism restores the area objective; clues, solutions and hint costs are unchanged.

- Closing the window or choosing Quit now saves before exiting and keeps the session open if that write fails. A paused retry dialog offers Retry save and quit or Keep window open, preserving the underlying scene/panel and keyboard/controller focus. Added real filesystem-failure checks and a native Windows close-message harness with fresh-process save verification.

- Window focus loss now pauses the scene tree and in-game clock, including movement, audio, panel animations and the inscription reveal. Focus return restores the previous tree/panel state and clears held action strengths. Background controller input is ignored. Added checks for repeated notifications, audio/mute state, four open panels and actual normal/reduced inscription interruption/resumption.

- Added a local creator playtest ZIP builder with a guide without story spoilers, a blank feedback form, executable build identification, rights/provenance files and inner/outer checksums. It verifies extraction and standalone startup with isolated saves before replacing an existing ZIP. Player-facing guide/form copies use Windows text filenames; source templates stay in the documentation tree.

- Corrected objectives that sent players back to unread clues after their puzzle was already solved. Completed stages now lead to the next mechanism, reward or open route; the cistern's unread measuring drawer stays discoverable. High Steps guidance distinguishes its optional cairn from the open door, and post-ending hints refer to Notes/Pause instead of an unavailable inscription action. No observations are awarded or puzzle state changed by this guidance.

- Archive lenses now have glass/brass stands, north/index marks, alignment slits and focus corners. A shore rubbing repeats the ceiling's morning/window, washing-cup and evening/book duties; optional older grooves appear on separate plates. The selected lens's current bearing stays upright in the header, and prompts expose inspect/turn. Reading the rubbing refreshes the objective; a completed alignment points to the open route even if its clue was not read.

- Three persistent environmental discoveries connect the valley's flood and dry channels with its uphill evacuation: a spillway tally, a wrapped grafting book and a living orchard cutting at the refuge. Original object art remains visible and re-examinable after reading; the Archive bundle opens. Records describe ordinary valley life and preserve the inscription as the sole clear sign of the traveler's past. They add no required gate, inventory cost or hint charge.

- Cistern measuring vessels now have glass bodies, brass bands, handles, level notches and readable amount/capacity labels, plus a bench, opening reward drawer and refill spout. Focus corners replace the overhead marker; Beth observes from beside the station. The header repeats live amounts and the selected source while nearby, keeping readings upright through camera turns; the prompt names the destination capacity. Pour rules and interaction positions are unchanged.

- Traveler now uses matching rear idle/walking artwork when facing away, including camera turns and inspection. Reduced motion keeps a correctly facing still pose. Mist selectively recolors the mantle to cool slate while retaining skin/leather colors. Native-size pose reviews and 48 directional cases cover this pass; generated artwork prompts/provenance and Godot-generated UID sidecars are retained in source control.

- Controller bindings now accept any device slot for defaults, menu actions and loaded remaps, fixing input ignored outside device zero. The default controller footer uses one Left stick movement label so Run/Look/Pause remain visible with larger text. Added nonzero-device movement/menu/remap checks and a full device-three controller journey through ending/Continue.

- Filled missing/stale prompts for the channel board, departure model, signal lanterns, measuring vessels, reading-room drawings and Archive entries; the first open gate now shows Enter at its current approach. Puzzle reminders stay concise while Notes retains full rules. Channel framing fits the board/troughs above messages when space permits, with Beth beside the view. Added a complete custom-keyboard event journey and sampled prompt coverage across sixteen areas.

- Bell Court now has a readable caller relief at the carving approach, with every caller visible before playing, progress notches and a distinct fifth-call inset for the hint-altered route. Marked pull ropes connect the reachable controls to their hanging bells. A brief rope response settles after ringing and remains still with Reduced motion.

- Save writes now verify temporary-file contents before rotating healthy saves and report failure to the journey UI. A failed Save and return keeps the live journey open with a readable warning and retry path. Added real filesystem-obstruction checks and a harness that terminates a writer after temporary verification, backup rotation or primary promotion, then restores Continue in a fresh process.

- Observatory signals now use brass fixtures, numbered stone bases, visibly open/lit versus slatted/closed shutters, a return linkage and a larger pattern plate. Focus corners replace the overlapping target marker; Beth waits on the clear side of the selected shutter as the camera turns and returns to following afterward.

- Fixed frame-wide input polling replaying actions on unrelated events: concurrent keyboard/controller events could turn a puzzle or camera multiple times, or immediately close a newly opened panel. Journey actions now dispatch from the triggering event, ignoring keyboard echo/releases. Added burst coverage for puzzle turns, camera/zoom/snap, panel toggles, hint charges and a custom binding.

- Controls now show keyboard/controller bindings together on backed, compact rows, follow keyboard/controller focus and retain the edited row after remapping. Reset controls restores both devices without replacing journey progress. Escape/controller cancel works through Controls, Settings, traveler choice and saved-journey confirmation. Added synthetic remapping, reset, reload, navigation and world-input checks.

- Restored village households keep their inspection points and doorway evidence after completion and Continue. Completed niches no longer turn, and the well carving remains available until the later gathering controls need its approach point.

- Corrected clipped/offscreen ending text in both text sizes, using width-aware wrapping, separated centered reading areas, existing medallion/Beth artwork and a compact return button. Reveal regression now checks ending text bounds alongside save/Continue behavior.

- Grouped interaction saves keep puzzle state, solved flags, automatic journal rewards and local echo resets together; causeway landings commit after their hop. Added required/optional completion audits, recovery of known missing records and observation flags, and a guard for older stuck resonator counts. The Archive's second lens path now clears local echo.

- Inscription completion now saves the ending flag and journal message together; interrupted reveals remain replayable. Older completed saves recover a missing message without revealing it in unfinished journeys. Added actual reveal/Continue snapshot checks across both text and motion options.

- Room arrivals now save the checkpoint, branch flags and hint-dependent variant as one record, preventing partial doorway saves from restoring the wrong room or variant. Added replay coverage for 100 committed transition snapshots in both motion modes and legacy recovery of absent variant decisions while preserving explicit normal choices.

- Corrected ambience loop discontinuities and the deep area-crossfade volume dip. Ambient frequencies now complete whole cycles within the loop and motifs release before boundaries; fades use equal-power amplitude gains. Added signal, mix-headroom, mute/resume, interrupted-fade and cleanup checks.

- Refined waterworks channel-board art with engraved ports, reciprocal wet seams and clear inlet/outlet shapes. Tile corner marks replace the obstructing overhead marker, and Beth waits clear of the board while a tile is selected.

- Offline asset credits and engine/component notices are readable inside the standalone game, with controller/keyboard scrolling and Back navigation. The provenance document is explicitly included in exports. Fixed cached default button height causing menu overlap and footer clipping; checked both text sizes.

- Added a mechanism/flag content inventory and reconciled product requirements, scope, roadmap and agent handoff with the current thirteen required stages, seven optional puzzles and scoped verification evidence. First-play duration and release quality remain open.

- Village departure model now has an authored wooden relief, stone banks, plank bridge, distinct traveler silhouettes, a moving lantern, visible selection plaques, and an oil counter placed inside the board to avoid viewport clipping at the lever.

- Camera framing now keeps the traveler above live dialogue/action panels at room edges. Traveler and Beth remain upright through camera turns; Beth's following and hop animation use the viewing direction. Added a large-text camera-turn walking journey covering four orientations, snap/easing, zoom, and ending/Continue.

- Room HUD now uses dark backing for readable objectives, action prompts, and controls over bright scenery. Increased footer text, shortened long objectives, contained objective overflow, corrected the causeway's stone-count wording, and textured the cistern maintenance walks.

- Repeatable Windows package startup check verifies the checksum and launches a copied executable from an otherwise empty folder with isolated save data and a bounded runtime.

- Full walking journey regression with heavy hint use now checks displayed/charged escalating costs, both later puzzle variants, local echo reset, and saved ending/Continue consequences.

- Save recovery rejects malformed numeric progress fields before conversion, preserves healthy backups, bounds large numbers safely, and accepts legacy JSON numeric control bindings. Added isolated corruption and versions 1–3 migration checks.

- Completed-puzzle hints now point to available routes or discoveries rather than removed controls. Resumed village, cistern, and observatory text reflects the new puzzle stages, and world-memory discoveries refresh objectives.

- Required village departure model after household restoration: carry four wooden travelers and a lantern across within seventeen oil measures. Includes free reset, saved banks/oil, contextual hints, visible state, and ordinary departure history before the Archive stair opens.

- Required waterworks maintenance board after the wheel sequence: rotate nine channel pieces to carry water from inlet to outlet without leaks. Includes wet-channel feedback, connection descriptions, saved rotations, proportional hints, and a keeper-history reward.

- Full-journey traversal regression now routes around authored obstacles using movement actions, checks the reached interaction before acting, and completes the ending/Continue flow. The earlier direct-position route check remains available.

- Large-text full-inventory swap panel now opens high enough to keep its close button on screen. Added viewport/button-fit checks across keepsake descriptions and journey panels, plus a rendered layout review.

- Explicit controller menu navigation, South/A accept, and East/B cancel bindings. Journal, inventory, hints, and pause support consistent cancellation and updated close labels. Added synthetic keyboard/controller panel and title-Continue checks in both text sizes.

- Required observatory signal puzzle after the astrolabe: five linked shutters must match the keeper's constellation before the inscription is available. Includes saved lights, state-aware hints, visible rods/target pattern, and ordinary keeper history.

- Optional cistern measuring puzzle: divide eight measures equally using three-, five-, and eight-measure vessels, with saved pours, safe refill, state-aware hints, visible quantities, and a keeper-history reward.

- Causeway walking stays on shore and stones; correct hops land on the selected stone, mistakes return to shore, and completing the pattern reveals a narrow walking path to the gate. Added normal/reduced-motion traversal and save checks.

- Orchard trunks and flanking basin walls now block movement while the central basin opening stays walkable. Added source regression for the sluices, planting, both optional branch returns, and onward waterworks passage.

- High Steps vane pedestals and observatory facade now block movement, with trail-level interaction anchors and map placement. Regression covers both normal and hint-altered vane solutions and walking to the observatory door.

- Crossing altar/trees and ruin clue walls/resonators now block walking. Opening interactions use ground anchors, with old-checkpoint recovery and movement coverage through the medallion approach and arch.

- Waterworks basin now blocks walking while both side routes and the rear wheel path remain traversable. Bowl record sits on dry paving; old basin checkpoints recover outside the water.

- Bell Court rear wall and bench now block walking, with bell ropes, carving, bench, and onward door reachable from the paving. Added regression coverage for both normal and hint-altered bell sequences.

- Lower cistern now has solid water boundaries and three visible maintenance walkways to its valves. Old water/machinery checkpoints recover onto the floor, and the clock can be read from its landing.

- Map chamber rear wall and side pools now block walking. Route controls are floor markers on open paving beneath the mural, with safe recovery for old wall/pool checkpoints.

- Observatory altar and astrolabe plinth now block walking. Chart, arm, drawer, sighting, and final-inscription anchors sit on reachable terrace ground, with recovery for old altar checkpoints.

- Village well and hidden garden bowl, raised bed, and bench now have solid footprints. Affected puzzle interactions use floor anchors; old checkpoints recover onto paving.

- Archive pool now blocks walking and keeps lens, clue, and stair interactions on shore. Room obstacle outlines and old-checkpoint recovery now share a dedicated geometry catalog across the four authored locations.

- Refuge table now blocks movement, with a reachable guest-book anchor, a floor-level blanket pickup, and recovery for older checkpoints inside the table. Movement checks cover approaching and walking around it.

- Reflection gallery pool now blocks walking, mirror controls and the stair can be reached from shore, and old checkpoints in the water recover onto the floor. Direction overlays now sit on the painted mirrors.

- Traveler foot collider and the first room geometry pass: the reading-room shelves and desk now block walking, with reachable floor interaction anchors and recovery for older checkpoints behind the boundary. Other rooms still require authored geometry.

- Repeatable isolated full-journey check covering all required puzzles, the ending save, and Continue. Test runs now reject Godot runtime errors even when a success marker is printed.
- Ending button takes focus immediately, avoiding a deferred focus call after a rapid return to the title.

- Archive lens clues now connect the keeper's daily duties to three inspectable room records. Solving the main alignment restores the ceiling arrows used by the optional older reflection path.

- Reading room now connects a river-safety lesson to three inspectable drawings distributed around the room, with journal records and revised hints. Its final page adds a child's account of leaving together.

- Opening resonators now require matching the mosaic's sequence to stones in a different physical order. Correct notes illuminate progress without announcing the next answer; Beth's explicit hint remains available. Existing semantic sequence saves remain compatible.

- Completing the refuge hearth now lets Beth settle into the bowl briefly before following again, with a still pose for reduced motion and an immediate return when the traveler walks away.

- Puzzle clue objects remain inspectable after their first reading while the related puzzle is unsolved, allowing players to compare the physical clue with its mechanism.

- Hidden garden chimes now use distinct tones and an arrangement that must be interpreted from the carving, cup, and bench clues. Added an isolated regression check for the solution, partial saves, and return route.

- Context prompts follow the last-used keyboard or controller; controller movement labels show stick directions and button labels use positions such as South and East.
- Main-route highland refuge between the bell garden and High Steps, with original background art, a separate ambient motif, three ordinary-history journal entries, a visible return arch, and safe return and onward paths.
- Optional village-well gathering sequence that connects three history records across the route, saves its bowl-lamp-bell progress, and reveals a final account of ordinary valley life.
- Optional lower cistern below the restored waterworks, with original background, water-clock clue, saved four-turn valve puzzle, three hint levels, a river-glass discovery, return stair, and water-sharing ledger.
- Added a slow, quiet chord-tone motif to the existing area-specific procedural ambience.
- Lower-cistern water now has small, reduced-motion-aware ripple strokes.
- Main-route Archive map chamber with original background, saved spring-bridge-village tracing puzzle, three hint levels, a return stair, gallery passage, and optional flood-season ledger.
- Godot 4.7.2 project, title menu, two traveler color choices, movement, camera controls, Beth, journal, and a first puzzle route.
- Crossing, ruins, orchard, empty quarter, archive, reflection gallery, bell garden, highland steps, and the animated inscription cliffhanger.
- Seven main puzzle mechanisms and an optional seed-restored garden with a three-note chime puzzle.
- Four-slot keepsake inventory with item descriptions, selection, dropping, safe swaps, and optional item interactions.
- Pause, saved playtime, autosave, versioned save loading, hint echoes, and procedural ambient audio and event cues.
- Original generated title and location backgrounds, including the empty quarter, traveler and Beth sprites, and asset-credit notes.
- Optional valley-history discoveries across the route and scrollable field notes.
- Remapping for movement, interaction, inventory, journal, hints, pause, and camera actions; prompts reflect current bindings.
- Subtle Beth float and discovery reactions, with reduced-motion behavior.
- Version 3 saves resume at the current room and position; playtime pauses while menus are open.
- Reduced-motion support now removes journey fades and sliding interface panels and resolves the inscription without scrambling.
- Heavy hint use can add an extra Bell Court note and alter the High Steps map; both variants are shown in the world, journal, and Beth's hints.
- Optional reed causeway adds a seven-step waterline crossing, a safe return, village entrance, and valley-history record.
- Mirror shard reveals an optional second archive lens path and hidden keeper's note; the main stair remains open.
- Traveler's four-frame walk cycle turns left/right with isometric movement and camera turns; Beth has neutral, blink, curious, and happy poses.
- Larger-text support now applies to journey controls and menu buttons widen to fit longer labels.
- Area ambience now crossfades between the original procedural loops during room transitions.
- Observatory's optional astrolabe puzzle aligns three marked arms from a keeper's chart and reveals a weather ledger; the inscription remains available throughout.
- Old waterworks main-route room adds an original background, a saved four-mark waterwheel sequence, an optional waterline record, and a passage linking the orchard to the empty quarter. The optional causeway now rejoins through this room.
- Solving the Archive opens a stair back to the village well. Beth turns toward the changed reflection on return; examining it reveals an optional journal clue that echoes the starless sky below.
- Shortened the persistent journey control strip to reduce crowding with larger text; detailed, remappable actions remain visible in contextual prompts.
- Resuming a saved room now begins with a location- and progress-aware status line instead of repeating the opening medallion message.
- Moved authored journal clue descriptions into a dedicated catalog, keeping the journey controller focused on room flow.
- Moved authored three-level hints into a dedicated catalog while leaving hint penalties, Beth's reactions, and presentation in the journey flow.
- Added an optional west-house reading room that opens after the village household puzzle. Its children's lesson slate guides a saved three-marker puzzle, with an ordinary-life journal reward and a safe return to the square.
- The optional reed causeway now advances the traveler with a brief hop between stones; wrong choices return gently to shore, and reduced-motion mode skips the hop.
- Windows x86_64 export script builds from an isolated copy, checks for GDScript parser errors, and records the verified output hash; runtime review remains due.

### In progress

- Content and puzzle depth for the 2–3 hour target.
- Full-duration content, additional animation/audio production, creator runtime and accessibility review, and release materials.
