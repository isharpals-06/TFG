# The Forgotten World - Creator Playtest

## Start playing

1. Extract the entire ZIP into a folder on your Windows 64-bit computer.
2. Open the extracted folder and run `The Forgotten World.exe`.
3. Choose Begin and a traveler appearance. If you already have a journey, Continue resumes it; Begin asks before replacing it.
4. Explore normally. Nearby prompts identify what you can inspect, take or operate. Notes keeps discovered clues, and Beth can offer help.

The executable contains the game resources. Godot, a source checkout, an account and an internet connection are not required to play this package.

## Default controls

Controls can be changed from the title menu. Nearby prompts follow your current bindings and last-used device. Controller face buttons are named by position in the game: South, East, West and North.

| Action | Keyboard | Controller |
| --- | --- | --- |
| Move | WASD or arrow keys | Left stick |
| Run | Hold Shift | Hold left-stick press (L3) |
| Inspect | E | South / A |
| Take | F | North / Y |
| Activate a mechanism or route | Space | West / X |
| Use the selected keepsake | U | RB |
| Open keepsakes | I | D-pad right |
| Open Notes | J | Back / View |
| Ask Beth for a hint | H | East / B |
| Pause | Escape | Start / Menu |
| Turn the map left / right | Z / C | D-pad left / LB |
| Zoom in / out | = / - | D-pad up / down |
| Toggle camera snap | V | Right-stick press (R3) |

In menus, use arrows or the stick/D-pad to move, Enter/South to confirm, and Escape/East to go back. After opening Beth's hints, choose a level with menu controls or keyboard 1, 2 or 3. The Controls screen includes Reset controls if you want the defaults back.

The camera rotates the painted map in quarter turns. Objects do not gain new building sides when it turns. If you prefer a steady view, keep the initial angle or enable camera snap.

## Clues, keepsakes and help

Inspecting objects adds observations to Notes. Compare those observations with the world; there is no combat or timer. You can try mechanisms again after a mistake. Keepsakes has four slots: select an item there before using it in the world.

Near a directional mechanism, the header names it and shows its current north/east/south/west bearing. These directions stay tied to the world when you rotate the view. The reading describes its current position; compare it with discovered clues to decide where to turn it.

Beth offers three levels of help. Repeated requests increase their echo cost and may change later clues. Changed clues remain solvable. Use help whenever you would during an ordinary playthrough; you do not need to avoid it for the playtest.

Settings offers larger text, reduced motion, ambient audio and camera snap. Controls and Settings are available from the title. Your settings and bindings are saved locally.

## Save and return

Progress saves during play. To leave deliberately, Pause and choose Save and return to title. If a save warning appears, keep the game open and retry after resolving the reported problem; the previous healthy save remains the recovery point.

The window's close button and the title's Quit button also save an existing journey before exiting. If saving fails, the game stays open with Retry save and quit and Keep window open choices. Escape or the controller's East button keeps the window open. Keeping it open preserves your current scene and any open panel so you can fix the save problem and retry.

Switching away from the game pauses movement, presentation, audio and its play counter. Returning to the window resumes the prior state; an open Notes, hints, keepsakes or Pause panel stays open.

The Windows save folder is normally:

`%APPDATA%\Godot\app_userdata\The Forgotten World\`

The main file is `forgotten_world_save.json`, with recovery files beside it. Close the game before copying the whole folder for a personal backup. Extracting a newer package does not create a separate save slot: it uses the same Windows user's journey. Starting a fresh journey replaces progress only after the in-game confirmation.

## Record your playtest

`BUILD_INFO.txt` identifies this exact executable. Put that build ID in `FEEDBACK.txt`, then record when you started, when you stopped and any breaks. If this is your first play, avoid reading walkthroughs or the repository's story documents beforehand. Notes and Beth's hints are part of normal play.

Use the feedback form after playing or when you stop. Describe what you expected at a confusing point and what happened. Optional-area visits, hint use, text readability, audio and save/Continue behavior are especially useful. The game does not submit this form automatically.

## Current review status

This is a creator playtest build. Automated routes reach its ending and restore Continue, but first-play discovery, comprehension and duration remain unmeasured. Physical controller behavior, other computers/displays, audio balance and broader visual review are still open. Record the Windows version and visible error if the game cannot start.

About & credits contains offline asset provenance and engine/component notices. `ASSET_CREDITS.md` repeats the project's asset provenance, and `LICENSE.txt` records the current reserved-rights status. A public release and project license have not been finalized.
