# Room geometry

`src/core/room_geometry.gd` owns the currently authored solid footprints for the reading room, gallery, refuge table, Archive pool, village well, hidden garden furniture, observatory altar/plinth, map chamber wall/pools, lower cistern water/machinery, Bell Court wall/bench, waterworks basin, crossing altar/trees, first-ruin clue walls/resonators, High Steps pedestals/facade, and orchard trunks/basin walls. Coordinates use the game's 640 by 360 world canvas, not the source-image dimensions.

Each room entry has polygon outlines and a safe floor Y. The journey controller creates a static collision body when the room changes and places a collision polygon beneath each outline. The traveler's four-pixel foot circle collides with these bodies. Interaction anchors belong on reachable ground beside their depicted objects.

When a checkpoint or room transition places the traveler inside an obstacle, recovery checks the point and four nearby offsets, then moves the traveler to that room's safe floor Y while retaining X. Every authored outline must leave that recovery row unobstructed. Existing room tests exercise movement and checkpoint recovery; add equivalent checks when authoring another room.

The remaining locations still use only the outer movement bounds. Do not treat the geometry pass as complete.

The reed causeway uses positive walkable rectangles for its two shores and four stones. The traveler rejects ordinary walking outside those regions; authored hops can cross the gaps. Completing the pattern adds the narrow restored path to the walkable regions. Water checkpoints recover to the near shore. Causeway landing coordinates are shared by the room geometry and journey controller.
