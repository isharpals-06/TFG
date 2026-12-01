# Scope

## Release intent

Create a complete beginning, middle, and cliffhanger ending for a calm isometric puzzle adventure, aiming for approximately 2–3 hours on a first playthrough. Keep the world small and memorable, with fair environmental puzzles, Beth, optional discoveries, and a clear main route.

## Current implementation

The source contains twelve main locations, four optional branch locations, thirteen required puzzle stages, and seven optional puzzles. [CONTENT_INVENTORY.md](CONTENT_INVENTORY.md) lists each mechanism and its completion flag. The waterworks includes both the wheel round and channel board; village household restoration leads to the departure model; the observatory requires both astrolabe alignment and signal restoration before the inscription. The lower cistern includes its valve sequence and a separate optional measuring lesson.

Keepsakes, journal clues, three escalating hint levels, saved progress, reduced motion, keyboard/controller mappings, location backgrounds, procedural ambience, and the inscription cliffhanger are implemented. Walking checks reach the ending and restore Continue, including heavy-hint variants and a camera-turn route. These checks use known answers. Natural puzzle comprehension, full art/input review, and approximately 2–3 hour first-play duration remain unverified; the project is not a finished release.

## In scope for the full game

- Single-player exploration; no combat or time pressure.
- Original fictional medieval setting and silent protagonist with a small appearance choice.
- Isometric pixel art, original or properly licensed audio, and Windows PC distribution.
- Beth as the curious spirit companion and optional three-level hint guide.
- Item discovery, inspection, selection, compatible use, and inventory swapping.
- A clue journal that archives observations without connecting them for the player.
- Locally saved story, puzzle, journal, inventory, setting, and hint state.
- Keyboard/controller support, readable text, reduced motion, and non-audio cues.
- A subtle inscription reveal at the cliffhanger; no further explanation of the protagonist's past in this release.

Optional history stays independent of the traveler's identity. The village-well gathering connects records from separate areas and rewards an ordinary-history entry. No optional puzzle blocks the main ending. Puzzle-model quantities such as lantern oil have free resets and do not consume real keepsakes.

## Not planned

Combat, multiplayer, accounts, online services, analytics, monetization, mod support, or generated story/gameplay AI.

## Scope rule

Add only features that strengthen calm exploration, puzzle clarity, atmosphere, or story. Keep optional content non-blocking. Do not publish until content, assets, rights, accessibility, and Windows packaging have been reviewed. [COMPLETION_AUDIT.md](../04-development/COMPLETION_AUDIT.md) tracks that work without reducing the original scope to the checks already passing.
