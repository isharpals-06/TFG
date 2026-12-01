# Agent Context

## Creator

Beginner, a few hours per week, personal learning project. The creator authorized full implementation and asked for routine creative choices to be made independently; ask only about material decisions. Use multiple choice if a question is necessary.

## Vision

The Forgotten World: peaceful, mysterious, nostalgic, occasionally melancholic fictional medieval fantasy. Isometric pixel art, no combat, 2–3 hour target, silent traveler, Beth as playful glowing spirit orb. Environmental storytelling carries the experience.

The village well also has an optional saved bowl → lamp → bell memory sequence, unlocked by reading the waterworks bowl record, Archive last entry, and bell keeper's list. It reveals ordinary valley history only and does not explain the traveler's past.

## Story

The opening combines a crossing and the discovery of an unusual medallion. The traveler enters abandoned ruins and wakes Beth. A previously discovered inscription starts as gibberish and animates into a hidden message near the ending. The reveal is subtle. The cliffhanger message “YOUR HAND HAS BEEN HERE BEFORE.” is the first clear sign of the traveler's connection to the world's past. Do not explain the full connection in this release.

## Gameplay

Exploration, fair observation-led puzzles, safe experimentation, occasional multi-step mechanisms, optional clues, and a clear main route. Four provisional inventory slots with safe swapping. Journal clues are recorded but not connected for the player. Beth offers three hint levels; each use increases the journey-wide echo, while solving a puzzle clears local intensity. The echo affects Beth, the environment, optional findings, and the ending without hard-locking progress.

## Technical baseline

Godot 4.7.2 stable, GDScript, Windows PC, keyboard/controller, 320×180 logical canvas, local JSON save, Git repository supplied by creator. Figma/Canva are optional. Original generated backgrounds cover the title and current route; traveler and Beth have generated sprite assets with simple in-engine motion. Puzzle marks and interface pieces are drawn in GDScript. No third-party game assets are included.

## Status

The current source includes twelve main locations, four optional branch locations, thirteen required stages and seven optional puzzles. [CONTENT_INVENTORY.md](../01-product/CONTENT_INVENTORY.md) is the current mechanism/flag list; [AGENT_HANDOFF.md](AGENT_HANDOFF.md) records implementation and verification context. Required additions include the channel-routing board, departure model and observatory signals. The cistern also offers an optional measuring lesson.

Automated interaction/walking journeys reach the ending and Continue. Heavy-hint and camera-turn routes add evidence for both changed later puzzles, escalating costs, four orientations across the journey, larger text and HUD framing. These checks do not establish human comprehension, physical device behavior, all visual states or first-play duration. The 2–3 hour experience, remaining art/audio work, full accessibility review, rights and release preparation remain open. Do not claim release readiness from known-answer route completion.
