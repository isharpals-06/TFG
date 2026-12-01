# Product Requirements Document

## Status
Working product baseline. Automated interaction, walking, heavy-hint, and camera-turn routes reach the ending and restore Continue. Human first-play review, the 2–3 hour target, and release quality remain incomplete.

## Product
The Forgotten World is a single-player isometric pixel-art narrative exploration and puzzle adventure. The experience is calm, mysterious, nostalgic, and occasionally melancholic. Storytelling relies on places, objects, animation, and limited text.

## Goals
1. Deliver a complete beginning, middle, and ending in roughly 2–3 hours.
2. Make a small, memorable world with consistent art and sound.
3. Center exploration, environmental observation, and puzzles.
4. Make Beth an expressive companion and subtle guide.
5. Let players request help while allowing repeated hint use to leave meaningful in-world consequences.

## Audience and experience
For players who enjoy calm exploration, environmental puzzles, atmosphere, and subtle mystery. No combat or time pressure. Players should feel curious, observant, and connected to the world and Beth.

## Current gameplay baseline
- One continuous journey; the current twelve main spaces are an implementation slice, not a fixed limit on the final level plan.
- Main route leads; optional branches are short. A few return paths permit revisiting discoveries.
- Direct eight-direction movement mapped to the isometric view; walking and player-controlled running.
- The optional reed causeway uses short hop animations between stepping stones as a low-pressure traversal action.
- A small icon marks interactable objects. Examine, pick up, and activate are distinct actions.
- Four inventory slots as a provisional baseline; most items reusable, rare consumables, swap when full.
- Journal automatically animates discovered clues into an archive; players make connections themselves.
- Mostly short observation-led puzzles, with occasional multi-step puzzles across connected areas.
- Wrong attempts do not consume keepsakes. Resettable model quantities, such as lantern oil, support experimentation without a timer. Puzzle progress usually persists after leaving.
- Solutions may open routes, reveal history, and visibly change the environment.
- Optional puzzles mainly reward extra history and restoration, sometimes a shortcut.
- Main-route difficulty rises gradually; optional puzzles may be harder.
- Camera follows, offers limited zoom and flat-map quarter turns, and can snap instead of easing. HUD-aware framing and upright character art are implemented; broader foreground handling and visual review remain open.
- Beth is primarily a subtle guide, with companion reactions and occasional puzzle-partner moments.

## Narrative direction
The opening combines an ancient structure, an unusual medallion, crossing into a forgotten world, and discovering Beth asleep among ruins. An inscription found earlier animates from gibberish into a hidden message near the ending. This is the first clear sign of the protagonist's connection to the world's past; the deeper explanation remains open.

## Hint consequences
Beth offers a gentle nudge, a clearer clue, and a near-solution. Repeated use escalates an in-world effect, communicated through the environment and Beth rather than a direct warning. Effects build within a puzzle, mostly recede afterward, and leave a small trace. Across the journey they may change Beth, later puzzle variants, optional discoveries, and ending presentation. The main route remains completable.

Current prototype: each hint adds an echo; every second request makes the added cost higher. A solved puzzle clears its local echo, while the journey-wide trace remains and changes the world tint, Beth, and the ending image. If eight or more hints have been used before entering the Bell Court, a pale fifth echo note is added to its visible carving and bell pattern. At twelve or more before the High Steps, the middle vane's direction changes and a doubled arrow shows the new direction in the map and journal. Both routes remain completable by following their changed clues. A heavy-hint walking route completes both variants, the ending, and Continue with escalating displayed/charged costs. Human balance and presentation review remain open.

## First playable slice
A small opening sequence demonstrating movement, camera, interaction, one environmental puzzle, a visible world response, Beth, one journal entry, and a prototype of hint consequences. Placeholder art and writing are acceptable.

## Success criteria
A player can move and interact without unexplained friction; fair clues support puzzle solving; optional hints help; solving the puzzle visibly changes the world and prompts a readable Beth reaction.

## Completion gap

The current source contains twelve main locations, four branch locations, thirteen required puzzle stages, and seven optional puzzles. [CONTENT_INVENTORY.md](CONTENT_INVENTORY.md) lists mechanisms, completion flags, and what is excluded from those counts. Required additions include the waterworks channel board, village departure model, and observatory signal lanterns; the cistern measuring lesson is optional.

Known-answer walking routes prove that the required journey and both hint-altered variants can reach the cliffhanger and restore Continue. Camera checks use all four orientations across the route. These checks do not measure first-player discovery, reading, or solving time and do not establish the approximately 2–3 hour experience.

The inscription remains the only clear sign of the traveler's link to the past. Optional histories concern the valley's people: the gathering connects records from the waterworks, Archive and bells, while the mirror shard and lower cistern reveal further ordinary history.

Content depth and first-play pacing, remaining art/foreground alignment, character and audio polish, physical control/accessibility review, rights and licensing, and final release preparation remain open. Use [CONTENT_PLAN.md](../04-development/CONTENT_PLAN.md) for pacing targets and [COMPLETION_AUDIT.md](../04-development/COMPLETION_AUDIT.md) for current evidence and unfinished work. A local Windows executable exists; no versioned release has been published.
