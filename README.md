# The Forgotten World

An isometric exploration and puzzle adventure about a silent traveler, a sleeping world, and Beth, a small spirit who remembers more than she can say.

## Project status

The project is in active development. The current main route connects the crossing, first ruins, orchard, old waterworks, empty quarter, archive, map chamber, reflection gallery, bell garden, highland refuge, highland steps, and observatory, where a chart-led astrolabe and five linked signal lanterns open the way to the inscription cliffhanger. The weather ledger in the opened drawer is optional. The waterworks gate also requires a saved nine-piece channel-routing board. The map chamber adds a saved spring-bridge-village tracing puzzle and an optional ledger about valley flood seasons. Solving the Archive also opens a return to the village well, where a new optional reflection clue appears. Restoring the village households reveals a required departure-model planning puzzle and opens an optional west-house reading room with a three-marker puzzle, three drawing clues, and local history records. Restoring water in the waterworks opens a lower cistern with a saved four-turn valve pattern and a water-sharing ledger; the village gate stays available. Restoring orchard water opens an optional reed causeway; planting the pale seed opens an optional hidden garden. The title menu includes an About & Credits page that links players to detailed asset provenance. Core movement, interaction, journal, hints, local saving, settings, a small keepsake inventory, and procedural ambience are implemented.

The 2–3 hour first-play target remains unverified. Artwork, character animation and audio still need broader production review. Automated routes reach the ending and restore it through Continue; a complete manual playthrough and release review remain open. The local Windows export under `build/` is not a finished release.

## Creative direction

- Peaceful, mysterious, nostalgic, and occasionally melancholic.
- Original fictional medieval world; magic stays subtle.
- Silent protagonist with two appearance palettes.
- Isometric pixel-art presentation; no combat or time pressure.
- Exploration, environmental puzzles, Beth's reactions, and a clue journal carry the story.
- The cliffhanger is the first clear sign of the traveler's connection to the past: an inscription found earlier starts as gibberish and animates into **“YOUR HAND HAS BEEN HERE BEFORE.”**

## Current prototype features

- Eight-direction isometric movement, running, camera follow, quarter turns, zoom, and optional snap turns.
- Separate examine, take, activate, and use-keepsake actions with nearby prompts.
- Four-slot keepsake inventory, item notes, selection, safe swapping, and a protected story medallion.
- Persistent first-gate sequence, orchard water puzzle, four-household empty-quarter puzzle, Archive lens puzzle, saved map-route sequence, reflection alignment, four-note bell sequence, and highland vane alignment.
- Optional restored garden with its own short chime puzzle and memory clues.
- Optional reed causeway with a seven-step waterline pattern, brief stepping-stone hops, a return route, a village entrance, and a record about families crossing together.
- Optional archive reflection puzzle unlocked by the mirror shard, revealing a hidden keeper's note without touching the main route.
- Optional west-house reading room unlocked by restoring the village households, with a saved three-marker puzzle and ordinary-history journal entries.
- Optional lower cistern unlocked by restoring the waterworks, with a water-clock clue, saved four-turn valve sequence, three hint levels, a river-glass discovery, and a water-sharing ledger.
- Optional environmental records add the valley's history to the field journal without resolving the traveler's mystery.
- Three records from separate locations unlock a saved village-well sequence about the valley's final gathering.
- Main-route highland refuge between the bell garden and High Steps, with its own atmosphere, guest book, keeper's notes, and safe route back or onward.
- Beth's three hint levels; repeated use adds an escalating visual echo that changes her color and the ending image.
- Front/rear traveler idle poses and four-frame walking cycles follow view-relative movement, with distinct Moss/Mist cloth palettes; Beth has four expressive faces, subtle floating, nearby-object investigations and discovery reactions with reduced-motion support.
- Scrollable clue journal, save/resume at the current room and position, playtime tracking that pauses in menus, and autosave.
- Reduced camera motion, larger text, ambient-audio toggle, and remappable movement, interaction, journal, inventory, pause, and camera controls. Context prompts follow the last-used device and name controller buttons and stick directions.
- Procedural ambient layers with crossfaded area changes, quiet area-specific chord motifs, and event chimes; original generated backgrounds for the title, twelve main locations, optional garden, causeway, reading room, and lower cistern, plus Beth's four-pose expression sheet.

## Creator playtest package

After exporting the local Windows executable, run `powershell -ExecutionPolicy Bypass -File scripts/package_playtest.ps1`. It creates `build/creator-playtest/The Forgotten World - Creator Playtest.zip` with the game, a guide without story spoilers, a blank feedback form, build identification, asset credits, rights notice and checksums. It extracts the candidate archive, verifies its inventory and file hashes, and checks standalone startup with isolated save data before replacing an existing package. This is a local creator-review artifact; no release is published by the script.

The [player guide](docs/06-operations/PLAYTEST_GUIDE.md) explains controls and saves. The [feedback form](docs/05-testing/PLAYTEST_FEEDBACK.md) records first-play timing, comprehension, presentation and input issues without supplying puzzle answers.

## Run the project

1. Install or open Godot **4.7.2 stable**.
2. Open the folder containing `project.godot` in Godot Project Manager.
3. Press **F6** to run the current scene or **F5** to start from the title screen.

Keyboard defaults: WASD or arrows move; Shift runs; E examines; F takes; Space activates; U uses the selected keepsake; I opens keepsakes; J opens the journal; H opens Beth's hints; Escape pauses. The Controls screen lets you rebind movement, interaction, menus, and camera actions. Controller defaults are shown there too.

Godot-generated import data is excluded from Git. No external account or network service is needed to run the game.

To rebuild the local Windows x86_64 executable, install the matching Godot export template and run `powershell -ExecutionPolicy Bypass -File scripts/export_windows.ps1`. The output goes to the ignored `build/` folder. See [deployment notes](docs/06-operations/DEPLOYMENT.md).

## Project map

- `src/actors/` traveler and Beth.
- `src/art/` procedural puzzle artwork, including the village departure relief.
- `src/audio/` generated ambient sound and event chimes.
- `src/core/` input, settings, save data, inventory, journal IDs, and hint state.
- `src/scenes/` title, journey, and cliffhanger scenes.
- `design/assets/` original project backgrounds, import metadata, and asset credits.
- `design/references/` inspiration links only; these images are not included game assets.
- `docs/` product, architecture, design, production, QA, operations, and handoff notes.

## Documentation

[Content inventory](docs/01-product/CONTENT_INVENTORY.md) lists all thirteen required stages and seven optional puzzles, with the save flags used by the current implementation. [Completion audit](docs/04-development/COMPLETION_AUDIT.md) separates existing evidence from unfinished release work.

Start with [product requirements](docs/01-product/PRD.md), [scope](docs/01-product/SCOPE.md), [roadmap](docs/04-development/ROADMAP.md), and [setup](docs/06-operations/SETUP.md). See [visual references](design/references/VISUAL_REFERENCES.md) and [asset credits](design/assets/ASSET_CREDITS.md).

## Rights

No open-source license has been selected. Project code, writing, and original assets remain reserved to the creator. The visual reference links are for research only; verify third-party rights before using any referenced work.
