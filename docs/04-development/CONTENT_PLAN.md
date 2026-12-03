# Content and pacing plan

## Target

Design for a first playthrough of about 2 hours 15 minutes on the main route, with optional areas adding about 25–35 minutes. These are pacing targets, not measured results. The existing route has passed automated interaction-driven and walking playthroughs with known answers. First-time player duration has not been measured, so whether the current content meets the 2–3 hour goal remains unproven.

| Chapter | Main spaces | First-play target | Chapter focus to assess during first-play review |
| --- | --- | ---: | --- |
| 1. The buried crossing | Crossing, ruins | 15 min | Let players learn movement, observe the inscription, wake Beth, and solve the first stone sequence at an unhurried pace. Add a few discoverable environmental details without adding tutorial popups. |
| 2. Water returns | Orchard, waterworks | 20 min | Build a connected investigation from dry channels to the wheel room. Give each room multiple useful observations and make the restored flow visibly change both spaces. |
| 3. A square without voices | Empty quarter, reading room | 20 min | Deepen the four-house restoration, optional study room, well return, and the village-gathering memory thread. Keep its records about the people who lived here. |
| 4. The record beneath the water | Archive, map chamber | 25 min | Expand the lens route and map sequence with room to inspect, revisit, and compare records. Keep the main route clear while rewarding the mirror shard and route ledger. |
| 5. What the reflections kept | Gallery, Bell Court | 20 min | Pace the reflected-stone puzzle and bell sequence as separate discoveries. Make the empty procession and keeper's records carry the valley's departure story. |
| 6. The last high path | Highland refuge, High Steps | 20 min | Make the refuge a real rest point with several authored discoveries. Expand the vane puzzle and hint-dependent map variant with fair, visible clues. |
| 7. Under an open sky | Observatory, inscription | 15 min | Make the keeper's chart and astrolabe a required observation puzzle, keep the weather ledger optional, let the player approach the earlier inscription again, then end on its subtle animated message alone. |

The main chapter targets total approximately 135 minutes. Optional paths should add 25–35 minutes for players who explore them. Avoid adding empty walking distance or repeated puzzle patterns just to increase time.

## Current content status

- Three connective discoveries now link existing chapters: the waterworks spillway tally, an Archive grafting-book bundle and a living refuge cutting. They clarify the valley's flood/silt history and show that part of the orchard was carried uphill. They add no required puzzle and no traveler-identity reveal. First-player discovery time remains unmeasured.

- Twelve main spaces, thirteen main puzzle mechanisms, and seven optional puzzles are implemented in the local source. The observatory's chart-led astrolabe is now required before the inscription; its weather ledger remains optional. The High Steps also has an optional ridge-fork cairn and a short record of the trail custom.
- The village well's saved bowl → lamp → bell sequence connects three records from separate locations and reveals ordinary valley history.
- The highland refuge adds a saveable rest area and three records between Bell Court and High Steps.
- Optional records, wrong-input recovery, local saves, three hint levels, reduced motion, and a Windows export exist.
- Repeatable direct-position and walking journeys reach the ending and restore it through Continue. Walking variants cover heavy hint use and camera turns; all use known answers. A manual first-play review and duration measurement remain open. The 2–3 hour target remains open. [CONTENT_INVENTORY.md](../01-product/CONTENT_INVENTORY.md) lists the current mechanisms and completion flags.

## Completion approach

1. Add authored room interactions and connective story beats where they develop an existing chapter.
2. Add a new room only when it contributes a distinct location, puzzle idea, or story beat.
3. Give every required puzzle an inspectable clue, a safe wrong-input response, visible progress, and three proportional hint levels.
4. Keep optional history independent from the traveler's identity. The observatory inscription remains the only clear sign of that connection in this release.
5. Estimate chapter time during design, then leave the target unverified until a complete playthrough is requested and performed.

## Main route baseline

An isolated Godot run walked between all required targets using movement actions at normal walking speed. With known answers, direct approaches and immediate interactions, the saved journey clock reached 194.5 seconds at the cliffhanger. This measures traversal and puzzle execution. A first-time player's search, reading and solving time still needs measurement.

In the village, the well carving lists four objects. Examining the houses records physical evidence of reading, cooking, planting and lamplighting. Players can compare those observations in the journal and request increasingly explicit hints.

The Archive map asks players to deliver spring water during a flood. They can inspect five landmarks and compare three crossings. The submerged ford and the missing ferry each explain why the cart cannot pass. Trying either preserves the traced spring. A fresh-save Godot run tried both crossings, completed the delivery, reached the cliffhanger and reloaded all five map notes.

The lower cistern now includes a second optional challenge after its ledger: a three-, five-, and eight-measure vessel puzzle. Players pour between vessels to divide eight measures equally; a refill spout supports experimentation and the third hint responds to the current distribution. It rewards a record of two households sharing the last water. Added playtime remains unmeasured.

The observatory now requires the keeper's five-lantern signal after astrolabe alignment. Players observe the ring linkage and target constellation, then toggle shutters to match it. Wrong configurations are reversible, all 32 states can reach the target, and the third hint responds to the current pattern. The inscription remains the sole clear reveal of the traveler's connection to the past. Added first-play time remains unmeasured.

## Current walking baseline

The Windows embedded-resource walking regression traversed all twelve main areas, used every required interaction, reached the ending, and restored Continue. The journey clock read 224.6 seconds before the inscription reveal. This uses generated walking routes and known solutions, so it measures traversal/execution only. The previous 194.5-second figure above is historical. Neither result establishes first-play duration; the 2–3 hour content target remains unverified.

The main waterworks route now includes a nine-piece channel-routing board after the wheels. Every piece must carry water with no open end before the village gate opens. The cistern branch remains available after wheel restoration. The updated source walking baseline is 254.2 seconds with known answers; this is execution time, not first-play pacing.

The village now requires a keeper's departure model after household restoration. Four wooden travelers need different oil measures to cross with one lantern; at most two cross together and all must arrive within seventeen measures. There is no timer, and resetting the model has no inventory cost. The reward concerns the valley's departure, preserving the inscription as the only clear clue about the traveler. First-play duration remains unmeasured.
