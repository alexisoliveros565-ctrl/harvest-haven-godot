# Harvest Haven — Production and Quality Playbook

Revision: 2026-12-06
Engine: Godot 4.7 / GDScript 2.0
Target: Android landscape, HONOR X9a, 20:9 display
Frame target: 60 FPS, 16.67 ms budget

This is the project's working production standard. It converts game-development principles into practices that can be checked in source, tests, asset records and builds. It does not claim that planned features are implemented.

## 1. Product pillars

Harvest Haven should consistently deliver:
1. A welcoming place: calm, readable fantasy valley, recognizable landmarks, warm interiors and friendly residents.
2. A satisfying daily loop: prepare soil, plant, tend, harvest, sell or fulfil requests, improve the farm.
3. Purposeful discovery: every region introduces a useful resource, resident, scenery identity or activity.
4. Comfortable touch play: essential actions are reachable and understandable without precision tapping.

A feature is accepted only when it strengthens a pillar without damaging the others.

## 2. Design the whole loop, not just the interaction

Minute-to-minute: move, observe, interact, gather or tend a crop.
Daily: plan energy and time, care for the farm, fulfil a request, sell or shop, return home and sleep.
Multi-day: improve tools and facilities, unlock regions and expand the crop/resource catalogue.
Long-term: progress the valley restoration and discover each region's story.

A feature brief must define its trigger, preconditions, happy path, failure path, cancel path, data ownership, feedback, mobile input, performance budget, save impact and acceptance tests.

A vertical slice is one complete representative experience. A fishing slice, for example, is not finished when a button opens a panel: it must include a valid shoreline, casting, bite/reel input, win and miss feedback, inventory, shop/commission integration, sound, save behavior and tests.

## 3. Production workflow

1. Reproduce the current behavior or bug.
2. Write the design decision and acceptance criteria.
3. Add a failing test where behavior is testable.
4. Implement the smallest complete change.
5. Run focused tests, then all regression tests.
6. Review node paths, signals, ownership, save impact and performance.
7. Inspect in-game at target aspect ratio and touch scale.
8. Export and verify a clean Android build.
9. Play-test on the physical device and record issues.
10. Update implementation status, asset catalogue and play-test checklist.

A green headless test is not a substitute for screenshot, touch, audio or physical-device QA.

## 4. World and level composition

Use landmark-led layouts. Each region needs a focal landmark recognizable from the normal camera view. The player should understand where they are and where they can go without opening the map.

Build the main route first, then place decoration. Use path bends, bridges, clearings, fences and entrances to communicate navigation. Keep interaction pads around doors, residents, signs, stations and resource nodes. Preserve negative space; empty grass, water or ground provides visual breathing room. Cluster props near an owner or purpose rather than scattering them randomly.

Use distinct terrain, path, ground-detail, interactive-object, character and foreground/occlusion layers. Use TileMapLayer for repeated terrain and large grids; use reusable scenes for interactive, animated or uniquely configured objects. Collision must remain independent of visual texture.

Ground-anchor rules:
- Building, tree, furniture, animal and character roots represent ground contact or feet.
- Render tall artwork upward from the root using a child Sprite2D or AnimatedSprite2D offset.
- Sort all actors and props using the same ground-contact convention.
- Never sort tall objects by their texture center.
- Visual offsets must not move collision, interaction or navigation.
- Keep pixel-art positions integer-aligned; avoid fractional sprite scales.

## 5. Pixel-art production

- World grid: 16×16 px base cells.
- Character baseline: 16×24 px unless a larger class is deliberately authored.
- Use nearest-neighbour texture filtering and avoid non-uniform scaling.
- Establish one light direction and use consistent palette ramps across tiles, props, characters and UI.
- Sprite sheets must document frame size, row/column meaning, playback speed, origin and direction convention.
- Character animation must preserve the same foot line from frame to frame.
- Buildings need a documented base line and a separate collision footprint.
- Nature/water loops should preserve stable silhouettes and use few frames.
- Shader motion should be limited to effects that benefit from continuous motion, such as subtle water shimmer.

Player animation should cover four-direction locomotion and idle plus contextual tool/action feedback. NPCs should prioritize readable idle, walk, work and attention behavior. Stagger ambient animation phases; do not animate every actor continuously without a visible benefit.

## 6. UI and interaction

The Harvest Journal system uses forest/moss/sage green for primary navigation, warm wood for structure, parchment/cream for information, honey-gold for focus/reward and terracotta for caution/destructive actions. Avoid applying every accent to every component.

Use one shared Theme, named type variations and reusable panel/button construction. Use Containers for internal content flow and anchors for viewport-edge or centered elements. Never assume the visible width is fixed at 640 when aspect expansion is active. Center modals in the live viewport. Keep Pause/Map/Bag in a dedicated toolbar and keep the hotbar/action controls separated.

Touch targets: 48×48 logical pixels for utilities, 56×56 for primary actions. Keep keyboard/controller focus visible. Do not use color alone to communicate error, selection or disabled state. Use clear labels, state feedback and a cancel path.

Text must remain readable at phone size. Do not shrink a label just to fit a crowded panel; reflow, wrap or enlarge the panel. Check clipping, contrast, long strings, dialogue and numerical values.

## 7. Gameplay architecture

- Use Resource objects for editor-authored definitions such as crops, fish, ores, tools, recipes, gifts and requests.
- Keep domain rules out of UI. UI requests actions and displays results; systems own economy, validation and persistence.
- Use typed signals with stable names/payloads.
- Limit Autoloads to state/services that truly survive scene changes.
- Use deterministic seeds for procedural rewards, weather and ambient choices where reproducibility matters.
- Check inventory capacity before consuming energy or granting a reward.
- Make transactions atomic: validate first, mutate once, then emit a result.
- Add save-schema migration for new persisted data.
- Timed activities need pause/cancel rules and a safe state when the app is backgrounded.

Every activity must support valid location/state checks, touch input, clear feedback, cancellation/interruption, correct reward/miss behavior, inventory/economy integration, bounded FX, required save handling and boundary tests.

Fishing at Bluebell Lake and mining at Stonefall Mine remain planned systems, not complete gameplay loops.

## 8. Audio, shaders and effects

Keep one AudioManager with Music, Ambience and SFX buses. Persist volume preferences. Use OGG for music and small effects with an appropriate load/stream strategy. Avoid repeated overlapping copies of the same cue. Test peaks, clipping, ambience transitions, pause and background/resume.

Every shader must have a specific visual purpose and a fallback. Avoid unnecessary texture reads and full-screen effects. No permanent CRT, chromatic aberration, blur or heavy post-processing by default. Keep pixel-grid motion integer-aligned. Provide a low-cost or disabled path where needed.

Reuse bounded particle pools for repeated harvest, pickup, weather and interaction feedback. Limit particle count, lifetime and emission radius. Use brief tweens where they improve feedback. Camera shake should be rare, short and subtle.

## 9. Android performance and package integrity

Display baseline:
- Logical canvas: 640×360.
- Stretch mode: viewport.
- Stretch aspect: expand.
- Stretch scale: integer.
- Wider 20:9 screens reveal more world while preserving sprite proportions.
- Anchor HUD and modal UI to the current viewport.
- Verify 16:9, 20:9 and a narrower supported aspect.

At 60 FPS, the frame budget is 16.67 ms. Profile CPU and GPU separately. Watch CanvasItem count, transparent overdraw, particles, animated objects, shader texture reads, audio decoder count, texture memory, duplicate atlases, scene instantiation and allocation spikes.

Use TileMapLayer for high-volume repeated ground. Use object pooling only when allocation cost has been measured. Do not add an Autoload or pool merely as a style preference.

APK size is a distribution result, not a quality score. The earlier debug APK was about 27 MiB. A 100 MiB target should only be reached through actual shipped content: additional region sets, animation variants, localization/audio, music or other content the game uses. Never add duplicate resources, arbitrary files, padding or uncompressed audio just to cross a threshold. Report APK and PCK sizes with an asset-category breakdown.

Release process: clean import in pinned Godot version, main-scene boot, all smoke/integration tests, ARM64 Android export, package/archive verification, artifact URL and checksum, then physical device QA for install, touch, audio, background/resume, save/restore, frame pacing and thermals. Keep release signing keys out of source control.

## 10. QA and definition of done

Test layers:
- Domain/unit: economy, inventory capacity, resource definitions, deterministic rewards, save validation.
- Scene integration: doors, shop, map, pause, HUD, NPCs, farming, travel and activity loops.
- Visual logic: node presence, frame metadata, anchors, overlap, theme references, collision footprints and Z sorting.
- Import/build: asset integrity, fresh import, boot, Android export and package verification.
- Device: visual inspection, real touch targets, audio, orientation, background/resume, save migration, sustained frame pacing and heat.

Bug reports include commit/build, device/OS, region, exact steps, expected/actual result, frequency, screenshot/video/log, reproducibility and severity.

A feature is done only when acceptance criteria and boundary cases pass, relevant tests fail before the fix and pass afterwards, there are no parser errors/null paths/broken signals/save regressions, visuals match palette/scale/composition, licenses are recorded, Android build passes, and physical-device status is recorded honestly.

## 11. Godot 4.7 references

- Multiple resolutions: https://docs.godotengine.org/en/4.7/tutorials/rendering/multiple_resolutions.html
- TileMaps and TileMapLayer: https://docs.godotengine.org/en/4.7/tutorials/2d/using_tilemaps.html
- Theme editor: https://docs.godotengine.org/en/4.7/tutorials/ui/gui_using_theme_editor.html
- UI Containers: https://docs.godotengine.org/en/4.7/tutorials/ui/gui_containers.html
- Theme type variations: https://docs.godotengine.org/en/4.7/tutorials/ui/gui_theme_type_variations.html
- Autoloads versus regular nodes: https://docs.godotengine.org/en/4.7/tutorials/best_practices/autoloads_versus_regular_nodes.html
- GPU optimization: https://docs.godotengine.org/en/4.7/tutorials/performance/gpu_optimization.html
- Rendering architecture: https://docs.godotengine.org/en/4.7/engine_details/architecture/internal_rendering_architecture.html

These references guide implementation; they do not replace testing the actual game on its target device.
