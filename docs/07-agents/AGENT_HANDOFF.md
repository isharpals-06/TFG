# Agent Handoff

## Workspace and authority

Workspace: `C:\Users\ishar\Projects\GGG`. Repository: `https://github.com/isharpals-06/TFG.git`. Implementation work is on `codex/forgotten-world-repo-sync` and has been pushed through implementation milestone `c532b34`; inspect Git for the latest documentation or code commit. Do not assume this branch is merged into main or that a release has been published.

The creator authorized full implementation and routine creative decisions. Preserve calm exploration, fictional medieval setting, silent protagonist, Beth, no combat/time pressure, and the animated inscription as the sole clear connection to the traveler's past. No new start confirmation is needed. Do not publish a release without explicit authorization. Do not delegate to sub-agents unless the user or applicable instructions request delegation.

## Current build

Godot 4.7.2 stable is extracted locally and excluded from Git. The Windows export script uses an isolated project/editor environment and replaces the existing executable only after a successful export and checksum check. `build/` is ignored; its current executable and `SHA256SUMS.txt` are local playtest artifacts, not a published release.

The source has twelve main locations, four optional branch locations, thirteen required puzzle stages, and seven optional puzzles. [CONTENT_INVENTORY.md](../01-product/CONTENT_INVENTORY.md) is the mechanism/flag inventory. Later required stages include the waterworks channel board, village departure model and observatory signals. The cistern measuring lesson is optional. Do not revert to older ten/six counts.

The journey ends when the earlier gibberish inscription animates into **YOUR HAND HAS BEEN HERE BEFORE.** Ending/Continue persistence exists. Optional histories concern valley life and departure, not the traveler's identity. Beth's escalating hints alter the later bell and vane solutions with changed visible clues; the main journey remains completable.

Recent presentation work adds HUD backing and concise objectives, HUD-aware camera framing, upright actors through map turns, detailed cistern walks, and a village departure relief with distinct role tokens and a visible oil gauge. Artwork provenance is in `design/assets/ASSET_CREDITS.md`; reference links are inspiration only. Scenery camera turns rotate the flat painted room rather than revealing alternate building sides.

## Verification evidence and limits

- Required direct-position and walking routes reach the ending and Continue. Walking uses movement actions around authored obstacles; interaction handlers still perform the final action.
- The heavy-hint walking route completed with 22 requests and 176 trace points, both altered later puzzles, cost-display checks and persistent consequences.
- The large-text camera walking route used all four orientations across twelve rooms, toggled snap/easing and zoom, and checked upright actors and HUD clearance at required targets. This is not all room/angle combinations or physical hardware.
- Separate checks cover puzzles, panel input/layout, guidance and save corruption/migration. [TEST_PLAN.md](../05-testing/TEST_PLAN.md) gives their actual scope and commands. Check files alone are not proof of a current successful run.
- A copied Windows executable has launched headlessly from an otherwise empty folder with isolated save data. [DEPLOYMENT.md](../06-operations/DEPLOYMENT.md) records hashes and package-level results. This does not prove another-system visible launch.
- Central room captures were reviewed in both text sizes across sixteen locations. Departure-model initial/partial/selected/completed states received a local rendered review. The full art pass is unfinished.

All automated runs must isolate APPDATA to protect player saves. Use `scripts/test_garden.ps1` for game regression scripts. A timeout or observation failure is not proof a live export/test stopped: poll the same session handle before restarting it.

## Remaining work

Controller bindings created in `_add_action` and `_event_from_binding` now use device `-1`; defaults and saved remaps previously ignored nonzero slots. No save-schema change was required. The default controller movement footer is compact, while remapped button labels remain explicit. `controller_device_regression.gd` covers 0/1/3 matching, nonzero-device menus/movement, saved remap world use and reset. `controller_journey_regression.gd` drives device-three stick/button events through the main camera journey, all eighteen actions, panels and ending/Continue. Packaged checks passed for `b8d8b40522a899f16e76d4946d5fa4b051d5de22156fb5ae15960535d2c2183b`; physical hardware/reconnection remains unverified.

`custom_controls_journey_regression.gd` drives all eighteen remaps through injected key events across the complete main route/camera journey and ending/Continue. `journey_regression.gd` has small overridable setup/input hooks to reuse that route; default behavior remains checked separately. This found and fixed a stale gate prompt plus missing mechanism/drawing/catalogue prompts. Prompt text clears before target dispatch. Full rule records remain unchanged in Notes; compact summaries and channel-aware framing keep selected views clearer. Package `c40da280e08be802ad1d4dfb60ccc9057fc7d5d9a34e9b0ccc5a561c680fcdc3` passed custom/default journeys, 166-target prompt samples, selected channel framing and startup. Physical devices and unreviewed states remain open.

Bell Court now draws its caller relief and marked pull ropes through `src/art/bell_court_art.gd`, which supplies the unchanged pull anchors. All caller pictures are engraved before playing; notches show progress and the fifth echo has a separate inset. A short `_bell_pull_time` response settles and is removed by Reduced motion. Local render scope and package evidence for `b31048ed8c8e0a2a27bf56c0f5e298a9eb2359aab99b76085564047433ffc8fc` are recorded in the completion audit; other approaches/angles remain unreviewed.

Save storage is now split into `_store_temporary_save` (flush/error/read-back verification), `_rotate_previous_save`, and `_promote_temporary_save`. `last_save_error`/`save_status_changed` are runtime UI state, not schema fields. Failed journey/ending returns retain the live scene and permit retry. `test_interrupted_save.ps1` kills a specific paused writer after each real phase and verifies Continue with a fresh process; its helpers stay under tests. Package `37304d06e4d6ed62a86d145c85167f7d7e1f9ef25b2645525218273ee3a2c01c` passed those three terminations, failed-path retries, recovery, inscription and heavy-hint save audits (140 snapshots; the ending now saves before returning). Boundary tests do not establish power-loss or another-machine behavior.

Observatory signals now draw through `src/art/signal_lantern_art.gd`, which also supplies their unchanged floor anchors. Authored fixtures, open/closed shutters, numbered bases, return rail and pattern plate replace the plain blocks. Signal focus corners and Beth's side-selection share observation handling with the channel board. Packaged signal/channel/credits checks and the full camera journey passed for `3f724e4021659b1c539d0916f192a0376810b352c44be6fb5ad842d9e1a110be`; source render review covered documented states/angles, not the full art pass.

Journey `_unhandled_input` now uses the triggering event for discrete actions. Do not restore frame-wide `Input.is_action_just_pressed` there: a reproduced bug replayed puzzle/camera commands and closed freshly opened panels on unrelated events. Continuous movement still polls held actions in physics. `input_dispatch_regression.gd` verifies same-frame key echo/releases, unrelated keys/stick motion, controller/custom activation, panel toggles and exact hint charges. Packaged burst/panel checks and the complete four-angle camera journey passed for artifact `02a03de54832949b5ce4235eab8e7976178b819c05190e314f34c96884b64bef`.

Recent control work adds a tested Reset controls action, dual-device binding labels, compact backed rows, retained remap focus and menu Back/Escape navigation. `tests/controls_regression.gd` covers all eighteen keyboard remaps/reload, one pad remap, exact reset without journey loss, row navigation in both text sizes and one custom-key world interaction. Leaving/resetting cancels pending capture. Credits and journey-panel checks also passed after the shared menu-back change. Physical input and full custom-control route coverage remain open.

The full-game goal remains active. First-play discovery, comprehension and approximately 2–3 hour duration have not been measured. Known-answer routes take minutes and cannot establish those requirements. Continue authored content and production work; [CONTENT_PLAN.md](../04-development/CONTENT_PLAN.md) and [COMPLETION_AUDIT.md](../04-development/COMPLETION_AUDIT.md) preserve the full target.

Finish remaining art/foreground and animation/audio quality, physical controller/custom-binding/display review, broader save/transition interruption checks, asset/license and release materials, another-system launch and creator review. Keep source understandable to a beginner; the large journey script still needs maintainability attention as changes justify it. Do not mark the goal complete or publish based only on automated route completion.
