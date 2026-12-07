# Harvest Haven — Production Quality Overhaul

**Date:** 2026-12-06  
**Target:** Godot 4.7, GDScript, Android landscape, HONOR X9a (2400×1080 landscape), GL Compatibility renderer.

## Intent

Raise Harvest Haven from a playable early vertical slice to a visually coherent, properly responsive and more substantial cozy farming/exploration game. Fix the reported distorted map and furniture first, then improve rendering, world-object alignment, typography, UI, character animation, environments, audio and meaningful gameplay systems. This is a quality project: no artificial APK padding and no claim of completion based solely on CI.

## What the current code tells us

- The logical canvas is 640×360, but the project uses canvas_items stretching without an explicit aspect policy. A 20:9 display can therefore distort the design if the aspect is ignored.
- Building sprites currently range from 48×48 to 80×64; village props from 16×16 to 32×32. Placement routines generally put sprite centers on tile coordinates and sort by those centers. Multi-tile buildings, trees, NPCs and small furniture do not share a consistent ground/foot origin.
- Farm and region maps use seeded TileMapLayer generation with several independent placement routines. Landmarks and path layouts are not fully organized into reusable scene modules.
- The shared Harvest Journal Theme already exists, but it relies on a small bitmap font and local size overrides. A font upgrade must be applied centrally and audited for small Android screens.
- The world has farming, gathering, shops, requests, time/weather and five connected regions. Fishing and mining are not yet real gameplay loops; Stonefall Mine is presently a destination/visual area.
- Existing Pixemith and Kenney art/audio are CC0 and already imported. The asset catalog contains additional licence-verified CC0 candidates that are still pending download. They must not be treated as shipped until inspected and integrated.
- The last recorded Android build is a 27 MiB debug package. The requested 100 MiB+ target must be met only by shipping useful content, not generated padding or duplicate files.

## Goals

1. Preserve sprite proportions on the 20:9 target while keeping nearest-neighbour pixels crisp and making use of the wider view.
2. Standardize world object origins: every large building, tree, character and furniture prop gets a documented ground/foot anchor. Collision footprints remain separate from the visual texture.
3. Make depth ordering predictable: actor feet and prop ground contacts determine Y-sort; canopies and roofs can extend upward without shifting collision.
4. Rebuild the visual system around the existing Harvest Journal palette and coherent pixel-art scale: legible display/body fonts, consistent button and panel states, accurate icon scale, meaningful spacing and restrained effects.
5. Replace procedural one-pose NPC appearance where possible with curated, matching CC0 animated characters; add readable player idle/tool/action feedback using compatible SpriteFrames.
6. Improve the visual composition of each region: primary landmark, readable route, open interaction clearings, consistent props, layered depth, restrained biome color ramps and seeded variation.
7. Add meaningful activity depth in sequenced steps: fishing at Bluebell Lake and mineable resource nodes at Stonefall Mine, with clear feedback, non-punitive failure, data-driven drops and tests. Preserve the relaxed farming loop.
8. Improve audio using carefully selected CC0 BGM/SFX, mixed and compressed for mobile. Retain centralized AudioManager and user volume settings.
9. Profile and validate Android build size, installability, frame pacing, memory and thermals. Do not claim real-device results without a physical test.

## Non-goals / anti-goals

- No copying another game's maps, sprites, text, music or proprietary mechanics.
- No paid asset packs, unlicensed files or sampler content that belongs to a paid tier.
- No APK size padding, duplicate asset bundles or lossless WAV music used solely to increase package size.
- No default CRT, chromatic aberration, full-screen blur or heavy shader stack.
- No full-scene real-time normal-mapped lighting or widespread shadow-casting 2D lights on the mobile baseline.
- No random clutter, overfilled paths, floating props, or giant sprites scaled non-uniformly.
- No feature creep into bullet-hell/combat mechanics; the game remains a cozy farming/exploration RPG.
- No wholesale architecture rewrite or proliferation of Autoload singletons.
- No merging to main.

## Technical decisions

### Rendering / aspect ratio

**Selected:** viewport stretch, aspect expand, integer scale. The logical project canvas remains 640×360. At a 2400×1080 20:9 landscape target, the intended scale is 3× and the visible logical width can grow to approximately 800 while keeping 360 logical pixels high. This retains the 16:9 artwork proportions and reveals more world to the sides rather than widening sprites.

Expand requires an anchor audit: HUD buttons and panels stay attached to their intended logical-screen edges, while the camera/world uses the larger visible region. Any aspect-specific layout must use viewport dimensions, not hard-coded 640-wide assumptions. Validate 16:9 as well as 20:9.

### Object anchoring and depth

Create a shared WorldPropAnchor utility/scene pattern. Each prop root is positioned at the ground contact or actor feet; its visual child is offset upward by half its source frame height (or an authored per-prop offset). Y-sort the anchor roots as siblings on a consistent layer. Static bodies/collision shapes are positioned relative to the root using their actual ground footprint, not the sprite's visual center. Do not manually set contradictory Z values inside a Y-sorted group. Preserve stable node names and interaction paths.

### Typography / UI

Use one licensed display/body font resource throughout the shared Theme; centralize font size, weight, contrast, focus and disabled states. Choose Pixelify Sans (SIL OFL 1.1) for display and body after testing native-size readability; do not use the font as a novelty if it harms long descriptions or small controls. Maintain a separate high-clarity numeric style only if needed. Audit all menu, HUD, dialogue, inventory, shop, map and pause controls. Keep touch targets at least the existing 48×48 utility / 56×56 action size.

### Art and content pipeline

Keep Pixemith 16×24 characters and 16×16 environment resources as the primary visual source. Import only selected CC0 pack content after checking archive README, license, dimensions, transparency, pivots, animation frames and palette. Keep a copy of the source license and update ASSET_CATALOG.json and LICENSES.md. Convert/pack assets only in the Godot-native pipeline; never assume a pack's paid tier or unprovided files.

### Game architecture

Use small scenes for reusable props and interaction stations, typed GDScript APIs/signals, Resources for definitions and deterministic world seeds. Keep global state in current services; add a new Autoload only for a truly cross-scene persistent domain system. Add automated integration tests for each new activity and save compatibility for any persisted state.

## Approaches considered

1. **Patch the map by moving individual sprites.** Lowest short-term cost, but the same origin/depth bug remains in other props and regions.
2. **Rebuild the renderer and all world systems from scratch.** Could produce a clean architecture, but discards working gameplay and creates unacceptable regression risk.
3. **Recommended — staged production overhaul on the current architecture.** Fix the viewport and shared world-object anchor first, then apply centralized fonts/UI and curate compatible open assets. Upgrade each region and add fishing/mining as separately tested game loops. This preserves stable gameplay contracts and lets every milestone be reviewed.

## Definition of done

- 16:9 and 20:9 logical viewport behavior is correct; pixels are not stretched; no HUD button overlaps another at either ratio.
- Buildings/furniture/trees/NPCs sit on the ground, sort consistently behind/in front of the player, and their collision footprints stay aligned to the intended walkable space.
- All shipped controls use one coherent font, Theme and palette; body copy and labels are readable at target phone scale.
- Added assets have verified licenses, source records and integration tests.
- Fishing/mining work end-to-end, are touch-friendly and save/load safely.
- Godot 4.7 import, main scene boot, full smoke/core suite and ARM64 Android debug export pass.
- APK size is reported with an asset breakdown; no filler is allowed.
- Physical HONOR X9a install, touch, camera, sound, save/resume, frame pacing, memory and thermal QA are explicitly recorded as passed or pending.
