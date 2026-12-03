# Accessibility

## Implemented in the prototype

- Keyboard and controller defaults for movement and core actions.
- Controller bindings accept any device slot, including loaded remaps. The default controller footer groups movement as Left stick so Run/Look/Pause stay visible in larger text; custom movement button labels remain explicit.
- Journey actions respond to their triggering event. Concurrent stick/key events, releases and keyboard echo do not replay a puzzle turn, camera command or panel toggle; hint shortcuts charge once per deliberate press.
- Losing application focus pauses the scene tree, audio and play counter. Returning focus restores the previous pause/panel state and clears held action strengths; background controller input is ignored. Synthetic notification checks cover movement, four journey panels and both inscription motion modes. Native window/device behavior remains to review.
- A failed window-close/title-Quit save keeps the current session behind a paused retry dialog, in either text size. Keyboard/controller cancel keeps the window open and restores the prior panel focus without charging a hint or consuming a control capture. Focus changes leave that dialog paused until it is dismissed or saving succeeds.
- Remapping for movement, run, examine, take, activate, keepsakes, journal, hints, pause, camera turns, zoom, and camera snap.
- Controls shows keyboard and controller bindings together, scrolls focused rows into view, and offers Reset controls for both devices. Reset preserves journey progress. Escape/controller East cancels menu subpages and save-replacement confirmation; cancelling a key capture retains the existing binding.
- Larger-text toggle applied to menu, journal, hint, inventory, pause, and ending text and buttons; long menu buttons widen to fit.
- Reduced-motion option that removes the traveler step cycle and Beth's bobbing/reaction motion, makes area transitions and interface panels appear without slides/fades, and speeds up camera easing. The ending inscription resolves immediately while keeping its full reading pause.
- Reduced motion skips the optional causeway hop animation while keeping the same safe stepping sequence and feedback.
- Reduced motion also removes the brief Bell Court rope pull. Caller pictures, marked pulls, progress notches and the separate fifth-call inset provide visual cues independent of the bell audio.
- Reduced motion also holds the lower-cistern water still; its gentle ripple strokes appear only when that setting is off.
- Camera snap option.
- Context prompts, short text feedback, and puzzle symbols/shapes so essential cues are not audio-only.
- Channel/model/lantern/vessel controls and optional drawing/catalogue records show mapped action prompts. Full mechanism rules remain in Notes, with compact play reminders. Channel framing includes the board and troughs when the view fits; Beth waits beside the visible board rather than above it.
- A compact journey control strip keeps primary actions legible at the bottom edge; nearby prompts show the current remapped interaction in detail.
- Header, prompt, and footer backing keeps text readable over bright paving and grass. The six-pixel footer grows to eight pixels with larger text. Central approach screenshots in all sixteen locations were reviewed at 320×180 in both text sizes; broader camera/state/display-scale review remains.
- No combat, timers, or resource cost for incorrect puzzle attempts.

## Still required

- Review all menus and the full route with keyboard and controller.
- Review every remappable action and the matching on-screen prompt after a custom binding is chosen.
- Check text at every supported display scale and prevent clipping with larger text.
- Keep low-vision puzzle clues legible and distinct without color alone.
- Consider a separate UI-scale choice and check controller focus order.
- Review reduced motion across every transition/effect, including the instant inscription reveal.
- Confirm that audio is never the only route or puzzle cue.

No accessibility review has been completed in a runtime playthrough. Do not describe the game as fully accessible until this work is done.

The controls regression exercises all eighteen custom keyboard mappings, a controller-button remap, conflict rejection, capture cancellation, per-device preservation, saved reload, repeated exact default restoration, every row's D-pad focus/scrolling in both text sizes, menu cancellation and one actual custom-key world interaction. Source renders of the first and last Controls rows were reviewed in both text sizes at 320×180. These are synthetic/local checks; physical device and full-route custom-control reviews remain.
