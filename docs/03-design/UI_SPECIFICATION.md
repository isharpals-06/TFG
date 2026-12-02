# UI Specification

## Screen layout

The game uses a 320×180 logical viewport with integer viewport scaling. Keep interaction text and prompts inside safe margins; do not cover important landmarks with persistent UI.

## Current components

- Title: Begin/Continue, traveler palette choice, Controls, Settings, Quit.
- About & credits includes offline Asset credits and Engine notices pages. Long documents support arrow/D-pad/stick or wheel scrolling; East/B or Escape returns to About, then to the title. Engine copyright and license data comes from the running Godot binary. Menu buttons refresh their theme minimum before using eighteen-pixel rows, including larger text.
- Play HUD: current objective, journal/hints prompts, selected-keepsake status, interaction icon and action prompt, short status line, keyboard reminder.
- While approaching a cistern measuring vessel, the header shows the three live amount/capacity readings and any selected source. The action prompt names the focused vessel's capacity. These upright readings remain available when camera rotation places the painted station behind a HUD plate. Vessel focus uses corners; Beth waits on a visible side above the message strip. Leaving the vessels restores the area objective.
- Archive lens approaches show the selected lens's current world bearing in the upright header; this reports its state, not its solution. Inspect/turn prompts accompany focus corners around the glass. A shore rubbing repeats the ceiling's window, washing cup and mending-book duties. North/index marks establish bearing on each fixture; optional older grooves have separate small plates. Framing fits the selected fixture when space permits, retaining traveler clearance above messages.
- Maintenance-board tiles use corner marks instead of the overhead interaction square, which would cover a neighboring row. Beth watches from above the board while a tile has focus; leaving the tiles or completing the board releases that observation position.
- Dark translucent plates support the header, nearby action prompt, status, and footer over bright or dark scenery. Empty nearby prompts hide their plate. The footer uses a six-pixel base font (eight with larger text); long remapped reminders trim at the edge. Objectives use concise wording and stay within their allocated width beside Notes/Hints.
- Journal: scrollable clue list with place headings, open with the current Journal binding; newest discoveries appear first and stay grouped by their source area. Entries are observations, not automatic puzzle solutions.
- Beth hints: H opens three choices, from gentle nudge to near-answer. 1/2/3 are available while open.
- Keepsakes: the current Keepsakes binding opens four slots with descriptions, selection, dropping, and item exchange when full. The current Use binding uses the selected item on authored targets.
- Pause: the current Pause binding opens Resume or Save and Return to Title.
- Ending: animated gibberish-to-message inscription, quiet aftermath, return to title.
- Settings: ambient audio, reduced motion, larger text, and camera snap.
- Controls: movement, interaction, menu, and camera actions can be rebound by keyboard or controller button. The journal and nearby prompts display the current keyboard binding.

## Visual rules

Use a restrained blue-green night palette, muted stone and brass, pale blue-white light for Beth, and clear shape/silhouette differences. Keep text short and high contrast. Buttons must retain visible focus and hover states. No arbitrary color-only puzzle clue.

## Current limitations

UI is built in scripts. Rendered 320×180 room captures have been reviewed at the central approach in all sixteen locations, including larger text. This pass corrected bright-ground HUD contrast and a larger-text refuge objective overlap. It does not cover every camera position, puzzle state, custom binding, or display scale. Separate panel checks cover viewport fit and synthetic controller focus/cancellation; physical controller and full display-scale review remain.
