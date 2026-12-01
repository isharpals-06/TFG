# Test Plan

Automated interaction-driven route checks have reached the ending and restored its save. These checks do not establish visual quality, physical controller usability, or first-play duration. A complete manual release playthrough remains open.

Before release, review a fresh save and Continue path, all main puzzles without hints, the map chamber's wrong-place reset, saved sequence, Archive return and gallery exit, the lower cistern's water-clock clue, saved valve sequence and return, the optional causeway's wrong-step/reset and return paths, the archive's mirror-shard fourth path and still-open stair, optional hint levels and consequences, inventory full/swap/use behavior, controller and keyboard flow, settings, text scaling, reduced motion, save migration, autosave, and the ending. Verification is part of the authorized implementation work.

## Repeatable garden regression

Run `powershell -ExecutionPolicy Bypass -File scripts/test_garden.ps1` from the project root. To check the exported resources, append `-Pack 'build/The Forgotten World.exe'`.

The launcher gives the test a fresh temporary APPDATA directory and restores the environment afterward, protecting player saves. It checks the unread-carving gate, incorrect first note, saved partial sequence, water–seed–moon solution, journal reward, orchard return checkpoint, and garden re-entry. It positions the traveler at targets and invokes interaction handlers; it does not test walking or actual device input.

It also checks that read clue targets remain available for unsolved puzzles in thirteen route areas and that repeated garden clue readings do not duplicate journal entries.
