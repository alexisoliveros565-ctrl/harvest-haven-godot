# Harvest Haven Presentation and World Systems Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Upgrade title presentation, world creation feedback, HUD clarity, seed-based decoration and original foley/regional music without disturbing existing gameplay or saves.

**Architecture:** Keep the current script-built menu and HUD, adding small focused helpers for the title transition, pixel glyphs, deterministic decoration and foley synthesis. Route seed and surface information through existing WorldManager, farm/zone worlds, Player and AudioManager interfaces; keep UI and audio caches bounded and leave the save schema unchanged.

**Tech Stack:** Godot 4.7, typed GDScript 2.0, CanvasItem shader, TileMapLayer coordinate queries, AudioStreamWAV PCM16 generation, existing shared Theme and GitHub Actions workflow.

**Spec:** `docs/superpowers/specs/2026-12-07-harvest-haven-presentation-and-world-systems.md`

## Global Constraints

- Logical viewport stays 640×360, nearest pixel filtering and integer viewport scaling.
- Renderer stays GL Compatibility; Android remains arm64-v8a.
- Keep the current top-down playable map and all fixed gameplay landmarks/interaction coordinates.
- Keep world metadata format version 1, SaveService paths and legacy-save migration unchanged.
- Use the current `WorldManager.current_world_seed` and deterministic local RNG only; never mutate global random state.
- Preserve HUD hitboxes, modal scrim, lower-corner touch controls and non-overlapping top-right utility toolbar.
- No per-frame procedural terrain rebuild, shader screen-texture reads, large audio downloads or invented physical-device QA.
- Keep isometric developer-preview resources and export exclusions isolated.

## Review Focus

1. **New-world creation fails after metadata or save creation:** the overlay must not report success or lock the menu; covered in Task 4's create-flow error test.
2. **Decoration placement intersects paths, crops, pond, buildings or resources:** each generated cell is checked against fixed protected regions and authored prop clearance in Task 1.
3. **Region/time changes leave music stale or restart audio repeatedly:** context-to-track selection and cache/player behavior are verified in Task 3.
4. **Surface lookup fails at map edges or inside the farmhouse:** invalid/out-of-bounds cells return safe defaults and interior footsteps choose wood in Task 2.
5. **HUD glyphs obscure labels or shrink touch targets on expanded viewports:** real global rectangles, tooltip labels and existing button sizes are checked in Task 5.

---

### Task 1: Deterministic, route-safe farm decoration

**Files:**
- Create: `scripts/world/farm_decoration_generator.gd`
- Modify: `scripts/world/farm_world.gd` (add one seeded decoration pass after authored props/resource visuals)
- Create: `tests/procedural_generation_smoke.gd`
- Modify: `.github/workflows/godot-core-checks.yml` (add the smoke command)

**Interfaces:**
- Produces: `static func generate(seed_value: int, count: int = 10) -> Array[Dictionary]`; `static func is_safe_cell(cell: Vector2i) -> bool`.
- Each generated Dictionary has `cell: Vector2i`, `detail_type: String`, and `variant: int`.
- Consumes: `PixelDetailProp` with its existing supported `detail_type` values and the current `WorldManager.current_world_seed`.

- [ ] **Step 1: Write the failing test** proving identical output for the same seed, different output for two distinct seeds, unique in-bounds cells, allowed detail types, and clearance from the main road, crop field, pond, fixed buildings/trees and authored landmarks.
- [ ] **Step 2: Run RED** with `godot --headless --path . --script res://tests/procedural_generation_smoke.gd`; the absent generator must produce the expected missing-resource assertion.
- [ ] **Step 3: Implement** the seeded candidate-pool shuffle and explicit protected/keep-out rules in `farm_decoration_generator.gd`; add only non-colliding `PixelDetailProp` children in `FarmWorld` after existing authored objects are placed.
- [ ] **Step 4: Run GREEN** with the same command; verify fixed crop cells, paths and resource cells stay unchanged in the instantiated farm.
- [ ] **Step 5: Commit** `feat: add deterministic safe farm decoration`.

### Task 2: Surface-aware foley

**Files:**
- Create: `scripts/audio/foley_library.gd`
- Modify: `scripts/audio/audio_manager.gd` (cache variants, `play_foley`, invalid-surface fallback)
- Modify: `scripts/player/player.gd` (surface selection and existing footstep call)
- Modify: `scripts/world/farm_world.gd` and `scripts/world/zone_world.gd` (surface-provider group and lookup)
- Create: `tests/foley_smoke.gd`
- Modify: `.github/workflows/godot-core-checks.yml`

**Interfaces:**
- Produces: `FoleyLibrary.create_surface_stream(surface: String, variation: int) -> AudioStreamWAV`; `AudioManager.play_foley(surface: String, strength: float = 1.0) -> void`; `get_surface_at_world_position(world_position: Vector2) -> String` on farm/zone world providers.
- Surface IDs: `grass`, `dirt`, `stone`, `wood`, `sand`; unknown values safely map to the existing `footstep` SFX.
- Consumes: existing 4-player SFX pool, `Player.global_position`, current TileMapLayer cell and `main.gd.is_inside_house()`.

- [ ] **Step 1: Write the failing test** that verifies each supported surface/variation returns non-empty mono PCM16 WAV data, variants differ, invalid names fall back, and known tile cells map to the expected surface.
- [ ] **Step 2: Run RED** with `godot --headless --path . --script res://tests/foley_smoke.gd`.
- [ ] **Step 3: Implement** a deterministic short-noise/impact envelope per surface; cache three variants per surface in `AudioManager` and reuse the current player pool. Keep `Player._play_footstep` fallback behavior and select wood indoors.
- [ ] **Step 4: Run GREEN** and existing visual/audio smoke tests; confirm no extra AudioStreamPlayers are created.
- [ ] **Step 5: Commit** `feat: add surface-aware procedural foley`.

### Task 3: Regional procedural soundtrack

**Files:**
- Modify: `scripts/audio/audio_manager.gd`
- Modify: `tests/time_audio_npc_smoke.gd`

**Interfaces:**
- Produces: `get_current_music_track_name() -> String` and contextual music selection for `harvest_farm`, `bluebell_village`, `whispering_woods`, `bluebell_lake`, `stonefall_mine`.
- Track names: existing `title`, `day`, `night`, plus `<region>_day` / `<region>_night` for village, woods, lake and mine.
- Consumes: existing music synthesis/cache, `set_world_context`, `time_changed`, crossfade tween and SettingsManager volume.

- [ ] **Step 1: Write the failing test** for all four regional themes in day/night states, context transition, existing title/farm tracks and stable cache/player count.
- [ ] **Step 2: Run RED** with `godot --headless --path . --script res://tests/time_audio_npc_smoke.gd`.
- [ ] **Step 3: Implement** distinct chord/melody patterns using the existing 11025 Hz PCM16 loop generator; select the context track from zone/time and fade on zone/time changes. Keep `title`, `day`, `night` compatible.
- [ ] **Step 4: Run GREEN** and listen only where audio playback is available; CI proves buffer validity/state transitions, not subjective audio quality.
- [ ] **Step 5: Commit** `feat: add regional procedural soundtrack themes`.

### Task 4: Layered title menu and creation animation

**Files:**
- Create: `assets/backgrounds/title/forest_sky.png`, `forest_far.png`, `forest_middle.png` (curated SpritePilot CC0 subset)
- Create: `shaders/title_atmosphere.gdshader`
- Create: `scripts/ui/world_creation_transition.gd`
- Modify: `scripts/ui/main_menu.gd`
- Modify: `tests/menu_smoke.gd`
- Modify: `assets/ASSET_CATALOG.json` and `assets/LICENSES.md`

**Interfaces:**
- Produces: `WorldCreationTransition.play(world_name: String, seed_value: int, decoration_count: int) -> void`, with `completed(seed_value: int)` signal.
- Consumes: the current hand-drawn title details, existing SpritePilot CC0 backgrounds (copied into a runtime-only directory), `FarmDecorationGenerator.generate`, and existing world creation/save sequence.

- [ ] **Step 1: Write the failing test** for title asset loading, integer nearest-neighbour backdrop composition, valid shader resource/material, overlay stage completion exactly once, and hidden/unblocked state after completion.
- [ ] **Step 2: Run RED** with `godot --headless --path . --script res://tests/menu_smoke.gd`.
- [ ] **Step 3: Implement** layered 2x pixel backgrounds with small quantized parallax, a low-cost CanvasItem atmosphere shader, and a blocking creation overlay. Call the overlay only after world metadata and initial save succeed; call `_start_game()` only after its completion.
- [ ] **Step 4: Run GREEN**; verify service/save errors leave the creator usable and never invoke a success transition.
- [ ] **Step 5: Commit** `feat: polish title valley and world creation flow`.

### Task 5: Pixel-glyph HUD and legibility pass

**Files:**
- Create: `scripts/ui/pixel_glyph.gd`
- Modify: `scripts/ui/game_hud.gd` (glyphs, tooltips, numeric energy text)
- Modify: `tests/visual_feedback_smoke.gd`

**Interfaces:**
- Produces: `PixelGlyph` drawing a named 16×16 or 18×18 pixel glyph for `hoe`, `bed`, `stall`, `pause`, `map`, and `bag`.
- Consumes: existing button nodes, theme tokens, status card and all existing touch rectangles/modal behavior.

- [ ] **Step 1: Write the failing test** proving each primary HUD button has a non-emoji glyph child and tooltip, energy number refreshes from actual state, and all current target rectangles remain non-overlapping and retain 48×48 utility targets.
- [ ] **Step 2: Run RED** with `godot --headless --path . --script res://tests/visual_feedback_smoke.gd`.
- [ ] **Step 3: Implement** crisp 1-bit/2-tone glyph drawings and add numeric energy legibility without changing existing anchors, hitboxes, modal routing or touch joystick.
- [ ] **Step 4: Run GREEN** plus `ui_theme_smoke.gd` and `visual_feedback_smoke.gd` at reference and expanded viewport widths.
- [ ] **Step 5: Commit** `feat: clarify pixel HUD controls and status`.

### Final verification and review

- [ ] Run the complete `Godot core checks` workflow on the final feature-branch HEAD.
- [ ] Inspect import/boot, all existing save, farming, map, shop, ambience, HUD, world-preview, procedural and foley job logs; resolve any regression before completion.
- [ ] Check the final diff for unchanged save format, fixed gameplay landmarks, export exclusions and bounded node/audio counts.
- [ ] Complete a read-only review against this plan and commit any required fixes.
- [ ] Report CI separately from physical HONOR X9a profiling; do not claim an APK/device run unless it is actually performed.
