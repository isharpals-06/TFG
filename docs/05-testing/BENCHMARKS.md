# Benchmarks

No numeric performance target is established for this small 2D game. During the vertical slice, review startup, frame pacing on a typical Windows PC, input responsiveness, and pixel clarity. Set numeric targets only if profiling shows a need.

## First-playthrough duration

Use a fresh journey and a player who has not seen the puzzle solutions. Start timing when the player chooses a traveler and stop when the inscription becomes readable. Include exploration, reading the journal, using Beth's hints and retracing steps. Subtract breaks away from the game. The save's `seconds_played` counter pauses in menus, so report that separately from the player's elapsed time.

Record the build revision, elapsed time, optional areas visited, hints used and any place where the player stopped making progress. A run through the main route with known solutions verifies progression. Only first-time player timings can establish whether the release meets the 2–3 hour target.

## Audio integrity

Generated 16-bit area loops must remain non-silent and unclipped. Their loop-boundary sample change should be comparable to adjacent changes near the join, rather than introducing a discontinuity. `audio_regression.gd` allows 1.25 times the largest adjacent change in the first/last 256 frames plus two quantization units. All sixteen area loops passed after aligning ambient frequencies to whole cycles in the ten-second buffer and releasing motif notes before their boundaries. Bell/event pitches are unchanged.

The former decibel-interpolated area fade retained about 2.52% of the starting gain power at its midpoint. The corrected sine/cosine amplitude fade measured approximately 100% for a normal full-level transition. This is a gain-envelope measurement, not equal perceived loudness across different sounds. The conservative summed peak bound covers the current two ambience players plus one effect at their configured gains; changes to buses, gains or polyphony require revisiting it.

The checked Windows audio build measured a conservative peak bound of 0.05726 on the normalized digital scale where 1.0 is full scale. This assumes the current player gains and no additional bus amplification. The same check passed ambience mute/resume, interrupted fades and journey-exit cleanup.

Human listening remains required for ambience/effect balance, repetition, tone, transitions and different audio hardware. Numeric checks do not establish atmosphere or final audio quality.
