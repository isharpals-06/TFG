# Traveler direction artwork

Generated 2026-12-02 using the built-in `image_gen` tool (no CLI). These are new sibling assets; earlier front-facing images remain unchanged. Only the project's existing generated artwork was supplied as reference. Both results retain transparent backgrounds.

## Rear walking sheet

Saved asset: `traveler_back_cycle.png`, 2172 × 724 RGBA. References: `traveler_sprite.png` and `traveler_walk_cycle.png`, in that order. Tool setting: `transparent_background: true`.

Exact prompt:

> Use case: identity-preserve. Asset type: transparent pixel-art game sprite sheet, four-frame rear walking cycle for the SAME silent traveler. Image 1 is the character identity/design reference; Image 2 is the existing front walk-cycle scale/style/layout reference. Create a NEW back-facing variation: four full-body frames in one evenly spaced horizontal row, all viewed from the same rear three-quarter angle, walking away from the viewer toward the upper-right. Show the outside/back of the moss hood and cloak, no face. Preserve the olive moss mantle, weathered tan repair patches, hood silhouette, brown satchel and diagonal strap on the same anatomical side, linen tunic, dark trousers and leather boots. Frame sequence: left foot forward, passing/contact, right foot forward, passing/contact. Consistent silhouette, body size, head height and foot baseline across all four cells; modest arm/leg motion and cloak shift. Same chunky readable pixel-art style and established proportions as the references; no redesign. A wide canvas with generous clear transparent gutters between the four equal cells, complete heads/boots, no cropping. Genuinely transparent background, hard clean alpha edges, no background or floor, no drop shadow, no glow or halo. No text, labels, grid lines, props or additional characters.

## Rear idle

Saved asset: `traveler_back_idle.png`, 1024 × 1536 RGBA. References: `traveler_sprite.png` and `traveler_back_cycle.png`, in that order. Tool setting: `transparent_background: true`.

Exact prompt:

> Use case: identity-preserve. Asset type: one transparent pixel-art idle sprite for the SAME silent traveler. Image 1 is the established idle sprite and is the target framing/proportion/pose reference. Image 2 is the accepted rear walking design reference. Produce a NEW sibling idle sprite, changing only the view to rear three-quarter, facing away toward the upper-right. A calm neutral standing pose with both boots planted, no walking stride; show the outside/back of the hood, no face. Match the same body proportions, scale on the canvas and generous margins as Image 1. Lock the moss-olive patched hood/mantle, tan repair marks, linen tunic, dark trousers, brown leather boots, satchel and diagonal strap; use the back-view costume placement from Image 2. Same chunky readable pixel-art style, clean silhouette and muted palette as both references. Full body and complete hood/boots, tall portrait canvas, one centered character only. Genuinely transparent background, clean hard alpha edges; no scene, floor, shadow, glow, halo, words, labels or additional props.

## Integration and review

The four rear frames use the front sheet's existing source rectangles. Rear idle uses a separate crop to align the opaque head and boot baseline with the front pose. Rendering remains 18 × 32 game pixels with nearest filtering. View-relative facing selects front/rear and horizontal mirroring; normalizing it prevents low stick strength from changing the selected direction. Walking speeds and collision remain unchanged.

Native 320 × 180 contact sheets were rendered on the local NVIDIA OpenGL backend and inspected for both palettes and motion settings: four directions, idle and four walk frames. Reduced motion renders still idle poses. This is a limited local artwork review; it does not establish complete in-room foreground layering or another-machine display quality.

The Mist shader samples the original texture and changes green cloth pixels rather than multiplying the whole sprite blue. It retains vertex tint and texture alpha using the CanvasItem shader inputs described in [Godot's shader reference](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/canvas_item_shader.html).

Godot-generated script/shader UID sidecars are retained per [Godot's UID guidance](https://godotengine.org/article/uid-changes-coming-to-godot-4-4/); these are resource metadata, not additional authored behavior.
