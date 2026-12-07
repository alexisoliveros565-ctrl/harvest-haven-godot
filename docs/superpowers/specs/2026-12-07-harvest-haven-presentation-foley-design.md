# Harvest Haven — Presentation, World Variation, and Foley Design

**Date:** 2026-12-07  
**Project:** Harvest Haven Creation  
**Engine:** Godot 4.7  
**Target:** Android first; HONOR X9a / Snapdragon 695; GL Compatibility renderer; 640×360 logical pixel-art viewport with nearest filtering.

## Intent

Make Harvest Haven feel more alive and polished from the first menu screen through world creation and everyday play. Improve the home-menu scenery, make creating a world feel like a small memorable event, refine the mobile HUD and its touch UX, and expand the original music, environmental audio, and Foley. Add controlled procedural scenery and restrained shaders without replacing the existing farm design.

## Selected approach and alternatives

**Selected — deterministic scenery layer on top of authored maps.** Keep authored terrain, farm plots, roads, doors, buildings, NPC work areas, resource cells, landmarks, collision bodies, and interaction coordinates unchanged. Add only decorative variants to safe, explicitly allowed cells. Generate their positions and visual variants from the saved world seed, zone ID, and independent feature streams.

**Rejected — regenerate the whole terrain.** That conflicts with the selected B direction and risks moving paths, crop plots, buildings, door triggers, resource nodes, and zone landmarks.

**Rejected — randomize decorations on every launch.** That would make a saved seed inconsistent between launches and complicate testing and player expectations.

The current farm already seeds its own `RandomNumberGenerator` from `WorldManager.current_world_seed`. The generator must use separate RNG instances derived from stable seed components; it must not consume the existing farm RNG sequence, because changing that sequence could reshuffle current ground variations, foliage animation phases, and animal wander seeds.

## Goals

1. Give the title screen a richer layered rural scene with subtle parallax, moving clouds/foliage/water, warm light, and a clear title/menu hierarchy.
2. Turn world creation into a short, skippable, touch-friendly reveal that presents the chosen name and seed and shows the seed-driven scenery preview before entering the farm.
3. Add repeatable decorative variety across the farm and existing zones: grass clusters, flowers, small foliage variants, ground accents, and non-interactive scenic details.
4. Improve HUD legibility, information priority, responsive layout, button hit areas, state feedback, and modal transitions while preserving every existing action and signal contract.
5. Add original procedural music variations and contextual Foley for player movement and world interactions.
6. Add a small shader set for water, foliage/ambient polish, and transition effects, compatible with GL Compatibility and low-end mobile hardware.
7. Keep all world/save data backward-compatible; the seed remains the source of procedural visual variation.

## Non-goals and anti-goals

- No complete terrain or isometric conversion in this work.
- No moving or replacing the current farm plots, paths, doors, buildings, NPCs, resource nodes, landmarks, collision geometry, or zone exits.
- No random gameplay resources, loot, crop state, animals, or collision obstacles from the scenery generator.
- No giant decorative asset packs, padded game size, expensive full-screen post-processing, real-time shadow systems, or heavy particle simulation.
- No removal or silent redesign of existing menu, save, inventory, shop, map, sleep, joystick, pause, or settings functions.
- No save-schema migration unless a concrete compatibility need is found and separately tested.
- No merge to `main` and no APK release in this phase.

## Design

### 1. Deterministic decorative generation

Add a typed `WorldDecorationGenerator` helper with a small deterministic API. Inputs: world seed, zone ID, zone dimensions, a list or mask of reserved/blocked cells, and a generator version. Output: a stable array of decoration descriptors (kind, cell, visual variant, frame phase, and optional facing).

Use independently-derived RNG streams for each decoration category. A new flower rule must not alter tree or grass placement. Sort output by stable cell/kind keys before instancing. Do not use global `randomize()` for generated placements. Keep the existing authored scene builders authoritative; the generator only instantiates decorative sprites under a dedicated `GeneratedDecorations` child.

Reservations must include farm plots and crop state, paths/bridges, water and shore access, the farmhouse door and entry/exit positions, existing buildings and their interaction radii, authored trees and their trunk colliders, animals and wander areas, forage/resource nodes, NPC routes/work areas, zone landmarks, and map boundaries. Generated objects are visual-only and have no collision. A bounded per-zone decoration budget prevents overdraw and draw-call growth. Same seed + same generator version + same zone must produce the same layout; different seeds should vary decoration choices while leaving the authored layout identical.

### 2. Home menu background

Retain the current Harvest Haven title and menu actions, but replace the monolithic hand-painted backdrop with separately-controlled pixel-art layers: sky, distant ridge/mountain, midground forest, foreground farm details, and a shallow river/flower layer. Use nearest-neighbour scaling and slow, restrained parallax. Reuse the reviewed SpritePilot CC0 forest layers only after moving the selected production subset into an Android-included runtime asset path and recording its license. Do not point a shipped scene at the current developer-preview asset folders, which are excluded from export.

Keep the title, menu panel, and main actions readable over the scenery with a subtle darkened/low-contrast backing behind text. Animate only a few elements at a time; do not redraw a full-screen scene at an unnecessarily high rate.

### 3. World-creation reveal

Keep the existing name and seed fields. After validating the name and confirming required services, show a full-screen transition overlay. It should reveal the selected name and seed, animate a small pixel map/landscape preview generated from the same deterministic decoration rules, and present honest short stages such as `Preparing the valley`, `Arranging its scenery`, and `Opening your farm`. The stages must correspond to actual preflight/layout preparation and save/scene handoff, not a fake percentage for work that has not happened. Provide a skip/continue touch target; skip affects presentation only, never generation or save completion.

Do not start the animation on invalid input, missing services, or failed save. Disable the create button while one creation is in flight to prevent duplicate worlds. Keep the existing save-before-opening behavior and never delete a world/save on an error. Fade title music into the day theme without an abrupt cut.

### 4. HUD and UX

Retain the shared Harvest Journal theme, pixel-art identity, and all existing node names/signals used by tests and gameplay. Refine the HUD hierarchy: compact but readable status/clock/weather/energy, clear selected hotbar slot and stack counts, consistent contextual action affordance, grouped secondary actions, and cleaner pause/shop/map/inventory modals. Use screen-edge anchoring and safe margins rather than relying solely on fixed pixel offsets; keep the 640×360 baseline and expanded 20:9 viewport behavior. Make touch targets comfortably tappable at phone scale, avoid overlap with the virtual joystick and gameplay action buttons, add clear pressed/disabled/focus feedback, and keep text contrast high. Do not add decorative emoji controls; use pixel icon assets or authored pixel nodes.

### 5. Music, ambience, and Foley

Extend the existing `AudioManager`; do not create a parallel singleton. Keep the current title/day/night motifs and generated zone/weather ambience working. Add a small number of distinct original variations (recommended first: title/menu, farm day, farm evening/night, village/woods ambience motif) using the existing cached `AudioStreamWAV` generation approach, coherent tempo/key, restrained arrangement and crossfades. Avoid generating huge sample buffers every frame; generate once, cache, and reuse.

Add a contextual Foley API with semantic cues such as `footstep(surface)`, `tool(action)`, `harvest`, `plant`, `door(open/close)`, `water`, and `ui(confirm/cancel)`. Connect it to existing gameplay events and player movement, not button-frame polling. Surface selection comes from the tile/cell underfoot where available; otherwise use a safe default. Add small pitch/volume variation within bounded ranges, a short voice pool/priority policy to avoid clipping and excessive overlapping sounds, and respect current SFX/master mute and volume settings. New audio should be original procedural synthesis or small properly-licensed clips with attribution/license records; do not copy recognizable commercial melodies or use downloaded songs without clear redistribution rights.

### 6. Shaders and visual effects

Keep the current water-shimmer shader and day/night `CanvasModulate` behavior. Add only lightweight `canvas_item` effects: subtle water highlight/refraction-like shimmer that preserves pixel edges, a restrained foliage light/wind accent where it does not conflict with existing sprite animation, and a pixel-dither fade/reveal for world creation. Quantize UV/time or use a tiny stable pattern to maintain pixel alignment. Avoid screen-space blur, multi-pass bloom, large noise textures, per-pixel expensive loops, and real-time shadows. Provide a settings/quality fallback that can disable decorative shader motion without disabling gameplay or breaking the scene.

## File and system boundaries

Expected implementation areas (final names may be adjusted to match current conventions):

- `scripts/world/world_decoration_generator.gd` — deterministic pure generation helper.
- `scripts/world/farm_world.gd` and `scripts/world/zone_world.gd` — consume generated visual-only descriptors in a separate child layer; preserve current builders and RNG behavior.
- `scripts/ui/main_menu.gd` plus a small menu background/transition helper or scene — background composition and create-world reveal.
- `scripts/ui/game_hud.gd` and `scripts/ui/harvest_ui_theme.gd` — surgical UX/theme/layout refinements preserving action contracts.
- `scripts/audio/audio_manager.gd` and existing EventBus/player action call sites — cached music variants and semantic Foley.
- `shaders/` — a few compact Compatibility-safe canvas-item effects.
- `tests/` — deterministic generator, reservation safety, menu transition, responsive HUD, audio generation/voice policy, shader/resource smoke checks.
- `assets/ASSET_CATALOG.json`, `assets/LICENSES.md` and export configuration — exact records for selected runtime assets.

Existing `WorldManager` world metadata and save schema remain unchanged. Use `current_world_seed` and zone ID as generator inputs. Current menu and HUD APIs remain stable unless a test-backed adapter is added.

## Verification and acceptance criteria

- Same seed/version/zone produces byte-for-byte-equivalent decoration descriptors; different seeds produce controlled variation.
- Every generated cell is within map bounds, outside every reservation, and contains no colliding/interactable gameplay object. Authored map cells, collision shapes, resource cells, door positions, landmarks, farm plots and NPC paths compare equal before/after.
- Generator work is bounded; a fixed upper limit on decorative nodes per zone is asserted. No unbounded loops or per-frame generation.
- Existing `menu_smoke`, `gameplay_smoke`, `zone_smoke`, `time_audio_npc_smoke`, `visual_feedback_smoke`, `ui_theme_smoke`, interior, farming, gathering, inventory, shop and core regression tests remain green.
- Menu/create-world tests verify invalid input and failed saves do not show success, repeated taps cannot create duplicate worlds, skip does not change seed/layout, and the existing menu navigation still works.
- HUD tests cover 640×360 baseline and a wide expanded viewport; no control overlap with touch joystick/action regions, and all original actions remain reachable.
- Music/Foley tests verify valid cached streams, expected loops/one-shot lengths, bounded amplitudes, mute/volume honoring, player-pool limits, and no repeated allocations during playback.
- Shader/resource import tests pass under Godot 4.7 GL Compatibility. Physical Android frame-time, touch, thermals, and audio latency still require a real-device check; CI is not represented as device testing.

## Delivery sequence

1. Generator helper and deterministic/reservation regression tests.
2. Integrate preview decoration layer in the authored farm and zones; validate the authored-layout diff is zero.
3. Build the world-creation reveal using the same generator outputs and a safe scene transition.
4. Upgrade the menu backdrop and then the HUD's responsive hierarchy/feedback.
5. Extend AudioManager music and Foley, wiring one interaction category at a time.
6. Add the lightweight shader set and quality fallback.
7. Run full Godot 4.7 CI, review diffs and export exclusions, then prepare a separate Android-device test build only when requested.

All work stays on `feature/village-liveliness`; `main` and production saves are not modified.
