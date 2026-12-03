# QA Checklist

This is the human release-review checklist. Unchecked items below do not erase the automated evidence; they identify review that automated runs cannot substitute for. The creator confirmed that a fresh playtest has not been played yet.

## Evidence available for review

| Deliverable | Inspected evidence | Limit |
| --- | --- | --- |
| Requested documentation structure | All 40 requested files exist and are nonempty; all nine requested support directories exist. All 44 relative links found in 45 root/docs Markdown files resolve. | Existence and navigation do not prove every design statement or release requirement. |
| Current Windows build | Executable SHA-256 `a7622d0016fb94c8f698628c5b1a8c26ed08f3e554bee6ed0b1ddff7b3d752ab`; walking route reaches ending and Continue. | Known solutions and generated walking paths; not a first play. |
| Current creator ZIP | ZIP SHA-256 `ad09195724ad1dec3741a6bc78124a5f1339292c2a050bd2959637ad46803968`; exact inventory, payload hashes, extraction and standalone startup passed. | Local artifact; not another-system review or a public release. |
| Directional puzzle readouts | 384 current-bearing views in real room fixtures; actual turns/reloads, panel release/restoration and completion checked. Eight native rotated-room renders reviewed. | Sampled local presentation; not human clue comprehension. |
| Broader system checks | [Test plan](TEST_PLAN.md) and [completion audit](../04-development/COMPLETION_AUDIT.md) record save, input, hint, optional-route, visual and audio checks with their limits. | Older artifact checks must not be represented as fresh checks of every subsequent build. |

## Next review, without spoilers

Use the [player guide](../06-operations/PLAYTEST_GUIDE.md) and [blank feedback form](PLAYTEST_FEEDBACK.md), not the story/solution documents, for a fresh play. Record the executable build ID, elapsed time excluding breaks, ending reached, optional areas, hint use and the first confusing point. Include whether text, movement and audio felt comfortable. Physical controller and another-PC launch checks may be recorded separately if that hardware is available.

Compare this evidence with the original 2–3 hour target before deciding whether a chapter needs additional content or clearer clues. Unknown timing is not evidence that the target is met or missed. Keep the scope small; do not pad travel, add repeated puzzles or keep making speculative polish changes to replace this review. Fix concrete findings, export a new identified build and rerun the checks affected by those fixes.

After the final candidate is reviewable, the creator chooses its license and approves any publication. The existing reserved-rights notice remains in force until then. No publication approval is being requested at this stage.

## Human release checks

- [ ] Complete beginning-to-cliffhanger route plays from a clean save.
- [ ] Main route completes without hints.
- [ ] Restoring the village households opens the optional reading room; its clue, five-turn marker puzzle, journal records, hints, saved progress, and return door work correctly.
- [ ] Causeway hop animation is calm and brief, mistakes remain safe, and reduced motion removes the animation.
- [ ] Hint consequences rise clearly, recede locally, and never hard-lock progress.
- [ ] Save/load and interrupted-save recovery preserve story, puzzles, clues, items, settings, and hint state.
- [ ] Keyboard and controller mappings, rebinding, focus, and prompts work.
- [ ] Text size, contrast, reduced motion, and non-audio cues are reviewed.
- [ ] Pixel art scales cleanly and important objects stay visible.
- [ ] Placeholder geometry and sound are resolved or intentionally retained.
- [ ] 2–3 hour duration is measured on a first playthrough.
- [ ] The Archive map chamber route puzzle, checkpoint restore, Archive return, gallery exit, and optional ledger are reviewed in a runtime playthrough.
- [ ] The lower cistern's water-clock clue, saved valve sequence, safe return, optional ledger, and independent village route are reviewed in a runtime playthrough.
- [ ] The highland refuge restores and saves correctly; its three history records, return to Bell Court, and onward route to High Steps are reviewed in a runtime playthrough.
- [ ] Third-party licenses and attributions are recorded.
- [ ] Windows export launches on a clean system without the editor.
- [ ] Creator approves the final release candidate.
