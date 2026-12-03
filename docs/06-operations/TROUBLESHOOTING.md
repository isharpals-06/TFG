# Troubleshooting

## Progress could not be saved

A failed window close or title Quit opens a paused retry dialog. Retry save and quit writes the progress still in memory before exiting; Keep window open (or Escape/controller East) returns to the existing scene/panel. A repeated close request retries the same save. The application does not silently discard the unwritten journey. Fix the filesystem problem before retrying.

The ending also retains its Return button as a save retry and shows any unresolved reveal-save failure. It stays open when that retry fails.

The journey and pause menu display a warning when writing fails. Resume keeps the current session available; Save and return stays in the game until a save succeeds. Free disk space, check access to the Godot user-data folder and close applications locking its save files, then try Save and return again. A successful retry clears the warning and includes the progress still held in memory. Closing or forcibly terminating the process before a successful retry can lose that unwritten progress; the previous healthy save remains the recovery point.

- **Godot does not open:** confirm extraction completed and Windows has not blocked the executable.
- **Project Manager cannot import:** choose the directory containing `project.godot`, not `src/` or the editor executable folder.
- **First import takes time:** Godot rebuilds the ignored `.godot/` import cache.
- **Pixel art looks blurry:** check nearest texture filtering, viewport stretch mode, and integer scaling.
- **Movement feels wrong for the diamond grid:** inspect the input-to-isometric conversion in `src/actors/traveler.gd`.
- **Continue is missing:** Continue only appears when the local JSON save reports an active journey.
- **A clue or puzzle looks reset:** check that its state is written to RunState and saved after the interaction.
- **Git lists editor/cache files:** review `.gitignore`; editor binaries and `.godot/` are excluded, authored project files are not.
