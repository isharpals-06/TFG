# Software Requirements Specification

This is the working requirements baseline for a Windows-first, offline, single-player game. Implementation and automated checks are separate from human first-play and release approval. The full project remains unfinished; [CONTENT_INVENTORY.md](CONTENT_INVENTORY.md) lists current mechanisms and [COMPLETION_AUDIT.md](../04-development/COMPLETION_AUDIT.md) tracks the remaining evidence.

## Functional requirements

| ID | Requirement | Current state |
| --- | --- | --- |
| FR-01 | Eight-direction movement in the isometric view, with walking and running. | Implemented. Required-route walking checks use movement actions around authored obstacles; natural movement and physical hardware review remain. |
| FR-02 | Optional low-pressure traversal actions with a short animation. | Implemented on the optional reed causeway: each correct stone advances the traveler with a brief hop; mistakes return safely to shore, and reduced-motion mode removes the hop. |
| FR-03 | Nearby targets provide a prompt; examine, take, activate, and use item are separate actions. | Prototype implemented. |
| FR-04 | Carry, inspect, select, and use a few items on compatible objects. | Prototype implemented with item notes and authored combinations. |
| FR-05 | A full inventory allows the player to exchange a non-story item for a new find. | Implemented; medallion is protected. Panel layout checks cover full/swap inventories and keepsake descriptions in both text sizes. |
| FR-06 | The journal records clues automatically and animates discovery feedback without solving connections. | Partly implemented; entries are recorded and signaled, but journal presentation needs a full pass. |
| FR-07 | Puzzle state is visible in the scene and normally persists after a transition. | Implemented for the current route. |
| FR-08 | Wrong attempts do not consume items or block the main route. | Implemented for current puzzles; future puzzles need review. |
| FR-09 | Beth offers three optional hint levels and reacts to their use. | Prototype implemented. |
| FR-10 | Hint echoes build, recede locally after puzzle completion, and affect later content and ending details. | Implemented: eight prior requests add the fifth Bell Court note; twelve alter the middle vane. Heavy-hint walking checks cover displayed/charged escalation, local reset, persistent trace, both variants, ending and Continue. Human balance review remains. |
| FR-11 | Camera follow, limited zoom, isometric turns, snap option, and occlusion handling. | Implemented follow/zoom/flat-map quarter turns, HUD-aware framing, upright actors, and orchard canopy fading. Camera route checks use all four orientations across twelve rooms with large text and snap/easing. Other foregrounds, room/angle combinations and intermediate turns remain to review. |
| FR-12 | Keyboard and controller support, with remapping for movement and core actions. | Remapping and explicit menu accept/cancel/navigation are implemented. Synthetic keyboard/controller panel checks exist; physical hardware and full custom-binding review remain. |
| FR-13 | Local save/resume preserves progress, clues, inventory, puzzles, hint state, playtime, settings, and the current checkpoint. | Version 3 JSON stores progress, validates IDs/types/ranges and falls back to a backup. Recovery checks cover malformed/truncated saves, versions 1–3 and legacy bindings/absent variants. Room arrivals group checkpoint/flags into one write, with committed-snapshot replay across normal/reduced-motion transitions. Puzzle-reward/inscription interruption and another-system review remain. |
| FR-14 | The Archive route includes a map chamber with a saved sequence puzzle, optional history record, and safe return to the Archive. | Implemented: trace spring, bridge, village; the open arch leads to the reflection gallery. Human first-play review remains due. |
| FR-15 | The restored waterworks offers an optional lower-cistern puzzle and a safe return without closing the village route. | Implemented: saved four-turn valve sequence, three hint levels, optional river-glass discovery, water-sharing ledger, and return stair. Human first-play review remains due. |
| FR-16 | Records from separate areas may combine to unlock a saved optional village memory puzzle and its history reward. | Implemented at the village well after discovering three records; progress saves, wrong inputs reset safely, and it does not gate the main route. Human first-play review remains due. |
| FR-17 | The route includes a safe highland refuge stop between the bell garden and final ascent, with inspectable local history and return paths. | Implemented with a saved room checkpoint, return to the bell garden, onward path to High Steps, and three journal records. Human first-play review remains due. |
| FR-18 | Waterworks wheel restoration leads to a required channel-routing board. | Nine saved rotations, no-leak/all-piece completion, contextual hints, visible wet channels and village gate prerequisites are implemented. Channel and required-route checks cover this stage. |
| FR-19 | Household restoration leads to a required departure model. | Four travelers, one lantern, two-person capacity and seventeen oil measures; saved banks/oil, free reset, state-aware hints and Archive gating are implemented. Model and required-route checks cover this stage. |
| FR-20 | The observatory requires linked signal restoration after astrolabe alignment. | Five saved shutters, reversible toggles, chart target, hints and inscription gating are implemented. Signal checks cover reachability from all 32 light configurations. |
| FR-21 | The lower cistern offers a second optional measuring lesson. | Three vessels divide eight measures equally; saved pours, free refill, state-aware hints and history reward are implemented. Measuring checks cover hint recovery from all valid configurations. |

## Quality requirements

- Offline-first; no accounts, server, analytics, or network service.
- Crisp integer-scaled pixel art; a consistent production art pass remains.
- Readable text, reduced motion, and useful non-audio cues.
- No time pressure, combat, keepsake loss on wrong attempts, or hint-induced hard locks. The departure model's oil can be exhausted during experimentation, but a free reset restores it without affecting inventory or story.
- GDScript and scenes should remain understandable to a beginner maintainer.
- Save data must be local and versioned; do not place personal data or credentials in it.

## Open requirements

First-play duration and comprehension, final display/physical control coverage, transition-interruption recovery, foreground/art alignment, animation/audio quality, and the complete narrative presentation need review before release. Automated check scope and commands are recorded in [TEST_PLAN.md](../05-testing/TEST_PLAN.md); their existence does not mark these release requirements complete.
