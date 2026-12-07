# Harvest Haven — Presentation, World Generation and Foley Upgrade

**Date:** 2026-12-07  
**Target:** Godot 4.7, GDScript 2.0, GL Compatibility / Android  
**Branch:** `feature/village-liveliness`

## Goal

Give the existing Harvest Haven game a more polished, welcoming title/menu and HUD, an animated new-world creation moment, visibly seed-dependent farm decoration, and a richer original audio identity with surface-aware foley and regional music.

## Design decisions

### 1. Title valley and world creation

- Keep the existing hand-drawn farmhouse, foreground river, and warm rural palette as recognizable title-screen anchors.
- Layer the selected CC0 forest sky, far and middle background images at integer nearest-neighbour scale; move each layer only by small, quantized offsets.
- Add one low-cost CanvasItem shader over the title background only. It may tint or softly modulate quantized pixels; it must not sample the screen, displace pixels or run expensive loops.
- New-world creation remains in the current menu and uses the existing `WorldManager.create_world`, `GameState`, inventory/system reset and `SaveService.save_game` sequence.
- Once the world metadata and initial save are successful, show a blocking full-screen creation overlay with three clear stages, the chosen name/seed, a short animated progress bar and a completion signal. Only then start the existing main game scene. Failed creation/save must never show a false success state or leave the create button permanently disabled.
- No world format, ID, save path or migration changes.

### 2. HUD and UX

- Preserve the shared Harvest Journal Theme, Pixelify Sans, wood/parchment/moss palette, modal scrim and current screen composition.
- Add crisp pixel-drawn glyphs (not emoji) to the existing action, rest, shop, pause, map and bag buttons. Add concise tooltips and improve energy/status legibility.
- Keep the utility controls' 48×48 hit targets and non-overlapping 4px gaps. Keep the existing lower-corner action targets and modal blocking behavior. A glyph must never replace or shrink its button's touch rectangle.
- Keep all HUD components touch-operable on a 640×360 logical viewport with wider expanded phone aspect ratios.

### 3. Seeded procedural farm decoration

- Add a pure deterministic `FarmDecorationGenerator.generate(seed_value: int, count: int = 10) -> Array[Dictionary]` function.
- Each record contains a valid tile `cell`, one supported decorative `detail_type`, and a deterministic palette/variant index.
- Generate only from reserved-safe peripheral cells. Reject cells on the main road, side paths, crop block, pond/river, building footprints, paddock/interaction lanes, or within a one-cell keep-out of existing authored trees, resource nodes and landmarks.
- Feed the current `WorldManager.current_world_seed`; do not use global random state. The same seed must produce the same decoration records on every device.
- Add the generated sprites beneath the existing Y-sorted Props layer using `PixelDetailProp`. No collision bodies, resource state, crop cells, building positions, or world boundaries are generated or moved.
- Existing hand-authored farm details remain in place; generation adds a restrained number of small decorative variations rather than replacing the map.

### 4. Foley and procedural soundtrack

- Add a small deterministic `FoleyLibrary` that synthesizes short mono PCM footsteps at runtime for `grass`, `dirt`, `stone`, `wood` and `sand`; cache three variations per surface. No external sound package or network access is required.
- `AudioManager.play_foley(surface: String, strength: float = 1.0)` uses the existing four-player SFX pool and existing SettingsManager volume controls. Invalid surfaces safely fall back to the current `footstep` SFX.
- The player queries the current world surface through a small provider method on farm/zone worlds; footsteps inside the farmhouse use `wood`.
- Extend the existing procedural music generator with distinct, loopable day/night themes for Bluebell Village, Whispering Woods, Bluebell Lake and Stonefall Mine. Preserve existing title, farm day and farm night themes and the existing ambience layers. Region/time changes must cross-fade rather than restart the same track or spawn extra players.
- All generated WAVs remain cached, bounded and compatible with the GL Compatibility mobile target. No long audio assets, silence padding or unlicensed music.

## Non-goals / invariants

- Do not convert the playable top-down world to isometric.
- Do not change the main scene, world save format, save migration, crop block, fixed roads, pond, building positions, resource interaction coordinates, world boundaries or current movement/touch system.
- Do not replace the existing title/menu identity or shared UI theme.
- Do not increase per-frame map-generation work. Procedural placement is a one-time seeded operation during world construction.
- Keep the previous developer-only isometric preview and its asset exclusion rules intact.
- Do not claim physical Android device profiling or APK completion from CI alone.

## Verification outcomes

- Unit-style generator test proves deterministic output, seed variance, unique cells, valid bounds and protected-cell clearance.
- Foley test proves each supported surface produces bounded, non-empty PCM16 streams, variations are distinct, and invalid input falls back safely.
- Audio test proves region/time contexts select the intended cached track and preserve existing ambience/player counts.
- Menu test proves background resources/shader load, create overlay progresses and completes exactly once, and the main menu stays interactive after completion.
- HUD/visual test proves glyphs exist, tooltips are present, touch rectangles stay at their existing sizes and do not overlap, and energy values refresh.
- Full Godot 4.7 CI must pass, including all pre-existing gameplay, farming, map, inventory, audio, UI and save regressions.
