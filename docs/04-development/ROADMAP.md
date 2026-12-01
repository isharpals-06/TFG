# Roadmap

The creator is a beginner with a few hours per week. Deliver understandable milestones while preserving the approximately 2–3 hour first-play target. Implementation is authorized and in progress; no versioned release has been published.

## Milestones

1. **Foundation** — Godot project, title, traveler choice, direct movement, input mappings, camera, and local state exist. Walking routes exercise required interactions around authored obstacles. Physical device and full display review remain.
2. **Core journey loop** — Beth, clue journal, three hint levels, escalating echo, inventory, settings, pause and save/resume exist. Panel input/layout and save-recovery checks cover defined cases; human usability and transition-interruption review remain.
3. **Route and item loop** — twelve main locations, four branch locations, thirteen required puzzle stages, seven optional puzzles, history discoveries, and the inscription cliffhanger exist. [CONTENT_INVENTORY.md](../01-product/CONTENT_INVENTORY.md) lists them. Walking checks reach the ending and restore Continue, including both heavy-hint variants and camera turns.
4. **Full content and pacing** — deepen authored exploration, distinct puzzles and connective story where chapters need them, then measure first-play discovery and solving. The approximately 2–3 hour experience is not established. Do not infer it from mechanism counts or known-answer execution time, and do not pad travel to meet it.
5. **Visual/audio production** — generated backgrounds cover the title and sixteen locations; traveler walk/idle art, Beth expressions, procedural ambiences and area motifs exist. HUD contrast, central room captures, the cistern walks and departure-model relief have received local visual passes. Remaining foreground/overlay alignment, other puzzle states, animations, and audio quality need review and refinement.
6. **Quality and accessibility** — automated journey, puzzle, panel, guidance, save and camera checks provide scoped evidence. Complete first-play comprehension, physical keyboard/controller use, custom bindings, all display scales and reduced-motion review before release. Passing automated checks does not close this milestone.
7. **Release** — repeatable Windows export, embedded game data, SHA-256 manifest and a standalone-package startup check exist. Finish rights/license decisions, final credits and release notes, another-system visible launch, creator review and explicit publication approval.

## Current evidence

[TEST_PLAN.md](../05-testing/TEST_PLAN.md) records check commands and their limits. Direct-position and movement-driven journeys reach the cliffhanger and Continue. The heavy-hint route used 22 requests and 176 trace points, completed both altered later puzzles, and preserved consequences after reload. The camera route used all four orientations across twelve main rooms with larger text, snap/easing and zoom; it checked HUD clearance and upright actors at required targets. These are known-answer runs, not first-player timing or physical hardware reviews.

The local Windows package and its matching checksum live in the ignored `build/` folder. [DEPLOYMENT.md](../06-operations/DEPLOYMENT.md) records package checks; [CONTENT_PLAN.md](CONTENT_PLAN.md) keeps chapter pacing targets; [COMPLETION_AUDIT.md](COMPLETION_AUDIT.md) is the release-gap ledger. Keep those documents updated when evidence changes instead of treating old prototype statements as current blockers or completed release claims.
