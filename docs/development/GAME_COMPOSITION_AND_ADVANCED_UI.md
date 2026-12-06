# Harvest Haven — Composition, UI systems and technical workflow

## Purpose and scope

This guide treats *game composition* as three connected design problems: spatial/level composition, what the player can read in the camera view, and the hierarchy/rhythm of interface feedback. It is a design standard for the existing cozy farming game, not a claim that all five regions have already been rebuilt.

The target remains Godot 4.7, GDScript, 640×360 logical landscape viewport, 16×16 pixel tiles, nearest filtering and the GL Compatibility renderer. Keep the original warm natural palette and low-pressure farming identity.

## Pixel-art production standard

The full project rules for pixel clusters, outlines, color ramps, animation, terrain, UI assets, shaders and final rendering live in the [Pixel Art Production Standard](../art/PIXEL_ART_PRODUCTION_STANDARD.md). Follow that guide for new and revised assets; techniques marked selective or deferred are not assumed to be active game features.

## 1. World and level composition

Composition is not just making a screenshot attractive. A useful landmark should help the player understand where they are or where an activity happens. Build a hierarchy of recognizable landmarks, open routes and smaller decorative details. Use empty space deliberately so paths, entrances, crops and interactables remain readable.

### Shared layout rules

- **One primary anchor per local area:** give each camera view a recognizable focal landmark, such as the farmhouse, noticeboard, lake edge or mine entrance. Secondary decorations should support it rather than compete with it.
- **Readable routes:** entrances, exits and frequently used work areas need an unobstructed route. Avoid placing tall foliage, props or UI panels over interaction points.
- **Useful contrast:** distinguish important areas through shape, scale, spacing, silhouette and restrained palette contrast, not by making every object bright.
- **Negative space:** keep small clearings around interaction hotspots and preserve open patches in dense scenery. Empty ground is part of the composition, not wasted space.
- **Landmark-to-route connection:** a landmark must be visible from an approach or be discoverable from an obvious path. Decorative background objects that never help orientation are not navigation landmarks.
- **Depth hierarchy:** keep ground and crop layers separate from Y-sorted props; use foot anchors for characters and objects that overlap the player. Preserve collision clearance around benches, mailboxes, stalls and doors.
- **Camera test:** inspect the playable camera at the player's actual movement positions, not only the full-map editor view. Verify arrival points, entrances and interaction zones remain visible during normal play.

### Region composition brief

| Region | Primary composition anchor | Spatial organization to preserve |
|---|---|---|
| Harvest Farm | Farmhouse and central crop/work area | Keep the farmhouse approach, field access, well/pond route and farm exit legible. Cluster small props around the yard perimeter; leave work lanes and crop access open. |
| Bluebell Village | Market/noticeboard hub | Make the noticeboard and market readable as the social center. Arrange stalls and NPC work pockets around a clear pedestrian loop; preserve access to every shop interaction. |
| Whispering Woods | Forest path and clearing landmarks | Use groups of trees to frame paths and make clearings memorable. Keep enough gaps to read the next path segment; do not create a solid wall of foliage. |
| Bluebell Lake | Shoreline and water vista | Let the open water create a distinct visual break from the forest. Use a clear shoreline path and a recognizable approach to the water; future fishing spots remain planned content. |
| Stonefall Mine | Mine entrance and descending route | Give the mine mouth a strong silhouette and a clear approach. Keep future resource nodes and player movement space visually distinct; do not imply a complete mining loop exists yet. |

These are composition constraints for upcoming world passes. Only mark a region as updated after a scene change and a camera-position playtest.

## 2. HUD and interface composition

### Global hierarchy

1. **Primary gameplay view:** keep the center of the screen available for movement, farming and exploration.
2. **Persistent status:** clock, day, energy and location are compact and grouped; do not split related status into unrelated corners.
3. **Frequent actions:** joystick and action controls remain on their established lower-screen sides.
4. **Utility actions:** pause, map and bag occupy a single top-right toolbar with consistent 48×48 hit targets and a clear gap. At 640×360, the intended horizontal ranges are Pause 480–528, Map 532–580 and Bag 584–632, with a 4px gap between buttons.
5. **Modal UI:** inventory, map, shop, request board and pause use one shared modal scrim/state. A modal hides or blocks background gameplay controls and exposes an explicit close/back/resume route.

Do not use the visible art size as the touch hitbox. Keep the control's touch rectangle at least as large as the specified target and test its actual global rectangle. Never allow sibling controls to overlap, even when their visible circles seem visually separated.

### Reusable UI architecture

- Move toward one saved project Theme resource with named type variations for buttons, panels, labels, sliders, progress bars and tooltips.
- Centralize palette, font sizes, content margins, border widths and hover/pressed/disabled states as theme tokens. Avoid repeated per-widget color and margin literals.
- Build panel internals with `MarginContainer`, `VBoxContainer`, `HBoxContainer`, `GridContainer` and `ScrollContainer`. Use anchors on screen-level roots, not manual offsets for every child inside an active Container.
- Use scene-based reusable components for common pieces: `PixelButton`, `WoodPanel`, `InventorySlot`, `QuestRow`, `Tooltip` and `ModalFrame`. Extract current procedural UI gradually; preserve existing node paths until the integration tests are updated.
- If a selected atlas has clean borders, use `StyleBoxTexture`/nine-slice margins so panels can resize without stretching their corners. Inspect the source art first; not every sprite is nine-slice-safe.
- Keep pixel UI integer-scaled and nearest-filtered. Prefer crisp 1–2px borders and a restrained highlight color over gradients, blur or neon decoration.
- Animate feedback with short, subtle tweens on content/decoration. Never animate the hitbox away from the touch location; keep button geometry stable while visual children scale or fade.
- Add UI changes with an explicit empty/error/disabled state and a test for open, close, back, pause and touch blocking.

## 3. Advanced Godot coding standards

### Responsibility boundaries

- **Autoloads:** reserve them for truly global services/state that multiple scenes require (for example EventBus, GameState, SaveService, AudioManager and settings). Avoid making every helper a singleton.
- **Scene-owned nodes:** keep local behavior with the world, player, HUD or interactive prop that owns its lifetime.
- **Resources:** use typed custom `Resource` data for crops, animals, item definitions, upgrade costs, dialogue data and other content that should be edited separately from behavior.
- **Signals:** use typed signals for cross-system events. A system should not reach through unrelated nodes to mutate another system's internal state.
- **Composition root:** keep `main.gd` responsible for assembling high-level gameplay nodes and transitions, not for owning every activity rule.
- **Feature systems:** keep farming, gathering, economy, commissions, world discovery and save logic in their focused services. UI requests actions and displays the returned result; it does not become the authority for game rules.

### Refactor path

The existing game has working systems, so avoid a giant rewrite. Extract the HUD into focused scenes/scripts one panel at a time, beginning with shared modal behavior and reusable button/panel components. Keep signal contracts and stable node paths until the matching tests are migrated. Add new services only when ownership or reuse justifies them.

### Runtime and memory discipline

- Use `_process()` only for behavior that genuinely changes every frame. Prefer signals or timers for event-driven UI refreshes and slower world ambience.
- Use object pools for recurring, short-lived effects only where repeated allocation is measured or already bounded by the current particle/feedback systems. Do not pool static UI panels or ordinary actors without evidence.
- Keep procedural generation deterministic when a saved world seed is involved. Store authoritative gameplay state in save data, not in transient visual nodes.
- Validate preconditions before mutating resources, inventory, energy, currency or save data. Keep operations bounded and fail safely.
- Keep large art/audio resources out of frequently instantiated scenes when they can be shared or lazily loaded.
- Optimize measured bottlenecks, not guesses. Record frame-time spikes, script/physics time, memory/VRAM and node/object counts before and after a change.

## 4. Toolchain decisions

| Tool | Decision | Use in Harvest Haven |
|---|---|---|
| Godot 4.7 | Keep as the only runtime engine | Scenes, TileMapLayer, TileSet, Theme, Control/Containers, Tween, signals, GDScript, Android export and built-in profiler. No engine migration planned. |
| Pixelorama | Recommended free/open-source art tool | Create and edit pixel sprites, animation frames, palettes, tile layers and spritesheet exports. Keep source project files where practical. |
| Kenney Pixel UI Pack | CC0 source candidate; pending download/inspection | Compare its panels/buttons/widgets against the existing imported Pixemith wood/parchment Theme. Import only a small coherent subset if it fits. |
| Existing Pixemith UI pack | Keep as current working UI foundation | Its wood/parchment Theme, textures and bitmap font are already imported and licensed. Do not remove it until a replacement is validated. |
| OpenGameArt | Secondary discovery source | Use only items with a clearly identified license. Record CC0 or the exact attribution/share-alike conditions before import. |
| Figma/Canva | Optional planning tools only | Use for mockups, layout comparisons and visual review; they are not game runtime dependencies. |

No additional engine, UI framework plugin or map editor is required at this stage. Godot's native 2D TileMapLayer and Theme tools already cover the current project's needs. Reconsider external tools only when a concrete production bottleneck appears.

## 5. Asset intake and licensing rules

- Prefer CC0 1.0/public-domain dedication for art, UI, fonts and audio. “Free download” or “commercial use permitted” is not by itself proof of an open license.
- For CC-BY, record title, creator, source, license notice and modifications. Check distribution/DRM restrictions. Treat ShareAlike and other licenses as a legal review item before combining or shipping.
- Keep the exact archive's README/license with imported assets when allowed. Record source, author, license, archive, directory, categories and integration status in `assets/ASSET_CATALOG.json` and `assets/LICENSES.md`.
- A free sampler remains a sampler; do not use paid-only files or imply they are included.
- Inspect dimensions, alpha, palette, outlines, animation frame layout and 9-slice bounds before wiring assets into live scenes.
- Import into a preview scene first. Keep the old art/theme as a fallback until new assets pass visual review, headless checks and device QA.

## 6. Definition of done for composition/UI work

- The focal landmark, player route and interaction points are understandable during normal play, not only in a map screenshot.
- No two visible/touchable HUD controls intersect; every control remains reachable on the target landscape viewport.
- Panels use the shared theme and container layout where appropriate; responsive resizing does not break the pixel scale.
- Keyboard, touch, pause/resume and modal/back behavior remain correct.
- Automated tests cover node paths, modal state, hit-target geometry and key button actions.
- Physical HONOR X9a checks cover safe-area spacing, touch accuracy, text legibility and 60fps frame pacing. CI is not a substitute for device QA.

## Research references

- Godot 4.7 Theme editor: https://docs.godotengine.org/en/4.7/tutorials/ui/gui_using_theme_editor.html
- Godot 4.7 GUI skinning: https://docs.godotengine.org/en/4.7/tutorials/ui/gui_skinning.html
- Godot 4.7 Control nodes: https://docs.godotengine.org/en/4.7/classes/class_control.html
- Godot 4.7 TileMapLayer workflow: https://docs.godotengine.org/en/4.7/tutorials/2d/using_tilemaps.html
- Godot 4.7 TileSets and terrain connections: https://docs.godotengine.org/en/4.7/tutorials/2d/using_tilesets.html
- Godot 4.7 autoloads vs regular nodes: https://docs.godotengine.org/en/4.7/tutorials/best_practices/autoloads_versus_regular_nodes.html
- Godot performance guidance: https://docs.godotengine.org/en/4.7/tutorials/performance/general_optimization.html
- The Level Design Book — Composition: https://book.leveldesignbook.com/process/blockout/massing/composition
- Kenney — Pixel UI Pack: https://kenney.nl/assets/pixel-ui-pack
- Pixelorama: https://pixelorama.org/
- OpenGameArt licensing FAQ: https://opengameart.org/content/faq
