# Harvest Haven Production Overhaul Implementation Plan

> **For agentic workers:** Execute inline with Superpowers TDD, systematic debugging and verification-before-completion. Work only on feature/village-liveliness. Steps use checkbox syntax.

**Goal:** Correct the stretched world and inconsistent prop anchors, then create a much more coherent and content-rich Harvest Haven with verified licensed assets and tested gameplay systems.

**Architecture:** Keep the current Godot 4.7 architecture and improve shared foundations first: viewport policy, anchor-based world prop scenes, central Theme/font, reusable visual FX and data-driven interaction systems. Integrate only compatible CC0 art/audio and preserve existing save/gameplay contracts.

**Tech Stack:** Godot 4.7, GDScript 2.0, TileMapLayer/TileSet, Sprite2D/AnimatedSprite2D, Theme/FontVariation, CanvasItem shaders, GitHub Actions, Context7.

**Spec:** docs/superpowers/specs/2026-12-06-production-quality-overhaul-design.md

## Global Constraints

- Godot 4.7, typed GDScript, GL Compatibility, Android ARM64, landscape.
- Keep 640×360 logical base, 16×16 terrain grid and nearest-neighbour pixel art.
- Target 20:9 phone; no non-uniform sprite scaling.
- Keep feature/village-liveliness; never modify main.
- Use CC0/OFL/MIT assets only with exact license files recorded.
- Keep stable public node names and gameplay contracts, save schema versioning and tests.
- Do not pad the APK; only real content may increase its size.
- Do not claim physical phone QA from CI.

## Review Focus

- 20:9 expand viewport with integer scale must not clip or collide with HUD elements.
- Large variable-size buildings must not move their interaction collision away from doors or block paths after anchor conversion.
- Y-sort groups must interleave with player and actors correctly; child visual offsets must not alter ground anchors.
- Font metrics must not clip long English labels, dialogue, inventory counts or numeric prices.
- Asset frame slicing, CC0 provenance and importer metadata must remain correct on clean CI import.

---

### Task 1: Correct pixel viewport and responsive camera/HUD

**Files:**
- Modify: project.godot
- Modify: tests/visual_feedback_smoke.gd, tests/menu_smoke.gd
- Modify as required: scripts/ui/main_menu.gd, scripts/ui/game_hud.gd, scripts/ui/world_map_view.gd
- Create if useful: tests/display_layout_smoke.gd

**Target project settings:** window/stretch/mode="viewport", window/stretch/aspect="expand", window/stretch/scale_mode="integer"; keep viewport 640×360.

Steps:
- [ ] Add assertions for 640×360 base, viewport stretch, expand aspect, integer scale.
- [ ] Run the targeted smoke test and confirm it fails on the current missing aspect/integer setup.
- [ ] Change project settings and adapt only layouts that rely on fixed 640-wide view assumptions.
- [ ] Add a viewport layout test with simulated 640×360 and 800×360 visible sizes, checking Pause/Map/Bag separation and the hotbar/action button safe zones.
- [ ] Run menu, UI, visual feedback, full core and 16:9/20:9 logic checks.

### Task 2: Standardize world props to ground/foot anchors

**Files:**
- Create: scripts/world/world_prop_anchor.gd or reusable anchor scene/resource as justified by implementation.
- Modify: scripts/world/zone_world.gd, scripts/world/farm_world.gd, scripts/world/npc_motion.gd, scripts/world/farm_animal_wanderer.gd, scripts/world/depth_sort_2d.gd
- Modify: tests/zone_smoke.gd, tests/visual_feedback_smoke.gd, tests/gameplay_smoke.gd

Steps:
- [ ] Add failing tests for building visual base alignment, tree base alignment, NPC feet anchor, prop anchor Y-sort and unchanged collision/interaction.
- [ ] Run the tests to observe the expected failures on current centered placements.
- [ ] Implement shared typed anchor helpers: root position = ground contact; visual frame offset = negative half texture/frame height; collision position is explicit and independent.
- [ ] Convert building, furniture, tree, grass, NPC and hen placement without changing stable node paths or world coordinates for interaction.
- [ ] Ensure actor root Y and prop root Y share the same Z/sort layer; remove contradictory manual center-based Z values in Y-sorted layers.
- [ ] Run farm, zone, collision, interaction, depth-sort and complete core regression suites.

### Task 3: Upgrade typography and shared UI Theme

**Files:**
- Add: assets/fonts/PixelifySans[wght].ttf, assets/licenses/PixelifySans-OFL.txt
- Modify: scripts/ui/harvest_ui_theme.gd, scripts/ui/main_menu.gd, scripts/ui/game_hud.gd
- Modify: assets/ASSET_CATALOG.json, assets/LICENSES.md
- Tests: tests/ui_theme_smoke.gd, tests/menu_smoke.gd, tests/visual_feedback_smoke.gd

Steps:
- [ ] Add tests requiring a non-fallback Theme default font, expected readable font sizes, font license/catalog record and consistent control theme assignment.
- [ ] Run tests to confirm the current theme does not meet those assertions.
- [ ] Import Pixelify Sans variable font and SIL OFL file; set the shared Theme default font and only a few explicit size/weight variations.
- [ ] Rework title, section, body, helper, inventory-number and dialogue font sizes; verify text clipping/overflow on all panels.
- [ ] Keep existing Pixemith wood/parchment texture-backed button/panel styling; update selected focus, disabled and hover states without a second competing UI pack.
- [ ] Run all UI regression tests and menu/HUD integration tests.

### Task 4: Curate compatible CC0 visual/audio assets

**Files:**
- Add selected imported CC0 assets under assets/third_party/ and assets/audio/.
- Modify assets/ASSET_CATALOG.json, assets/LICENSES.md, scripts/audio/audio_manager.gd, and tests as appropriate.
- Potential sources: Pixemith character pack (16×24), Pixemith dungeon tileset (16×16), Kenney Pixel UI Pack (only if visually better than current Pixemith style), Soft Rooms BGM (OGG), Pocket Blips SFX (small selected OGG subset).

Steps:
- [ ] Download archives from the exact author/source pages and inspect embedded license/README files.
- [ ] Generate a dimension/transparency/frame-count report; reject incompatible sprites rather than resizing blindly.
- [ ] Import selected character/dungeon/audio assets and record source/license/provenance.
- [ ] Add regression tests for asset paths, animation frame metadata, sound mapping and correct CC0 record.
- [ ] Integrate only approved content; maintain original style and avoid mixing unrelated UI styles.
- [ ] Run asset integrity, audio/NPC, zone and Android import checks.

### Task 5: Upgrade player/NPC animation and ambient feedback

**Files:**
- Modify: assets/characters/, scripts/player/player.gd, scripts/world/zone_world.gd, scripts/world/npc_motion.gd, scripts/world/reactive_foliage.gd, scripts/world/world_ambience.gd, scripts/world/feedback_effects.gd
- Tests: tests/time_audio_npc_smoke.gd, tests/visual_feedback_smoke.gd

Steps:
- [ ] Write tests for idle/locomotion/action animation availability, stable foot anchors, staggered animation cycle and FX pool bounds.
- [ ] Verify tests fail because idle/action animation resources are not yet wired into gameplay.
- [ ] Add player idle and contextual tool/action animation without changing CharacterBody2D physics ownership.
- [ ] Replace/augment only selected NPCs with matching CC0 16×24 animated frames; preserve their node IDs, dialogue identity and schedule data.
- [ ] Improve subtle leaf/water/lighting feedback with bounded/pixel-aligned effects. Do not add a global filter or large shadow light grid.
- [ ] Run full character/audio/visual tests and profile object counts.

### Task 6: Redesign region composition and terrain transitions

**Files:**
- Modify: scripts/world/zone_world.gd, scripts/world/farm_world.gd, TileSet resources and selected new scenes under scenes/world/props/.
- Modify: tests/zone_smoke.gd, tests/visual_feedback_smoke.gd

Steps:
- [ ] Add region-level tests for landmarks, path continuity, object spacing, clear interaction pads, seeded variation and terrain boundaries.
- [ ] Observe the expected gaps in current generated maps.
- [ ] Convert repeated landmark placement to reusable prop scenes with exact per-object anchors, collision footprints and y-sort.
- [ ] Rebuild farm and village first, then woods/lake/mine with region palette ramps, focal landmarks, foreground/midground/background and sparse edge decals.
- [ ] Add TileSet terrain sets only where actual atlas corners/edges exist; retain explicit game routes/collision cells.
- [ ] Run region traversal, path/door collision, object-sorting and whole core tests.

### Task 7: Add complete fishing loop

**Files:**
- Create: data/fish/, scripts/systems/fishing_system.gd, scenes/world/fishing_spot.tscn, scenes/ui/fishing_minigame.tscn
- Modify: scripts/core/event_bus.gd, scripts/ui/game_hud.gd, scripts/audio/audio_manager.gd, scripts/core/save_service.gd only if persisted fishing progress is required.
- Tests: create tests/fishing_smoke.gd, register it in .github/workflows/godot-core-checks.yml.

Steps:
- [ ] Define tests for lake-only casting, bite/timing resolution, fish rarity by time/weather, inventory-full rejection, rewards, cancellation and save migration.
- [ ] Run tests to see missing system failures.
- [ ] Build touch-first casting and bite/reel timing with gentle, non-punitive misses; use Resources for fish definitions.
- [ ] Integrate inventory/shop and optional daily commissions.
- [ ] Run fishing, economy, inventory, zone and full core tests.

### Task 8: Add complete mining/resource loop

**Files:**
- Create: data/ores/, scripts/systems/mining_system.gd, scenes/world/mine_node.tscn
- Modify: scripts/world/zone_world.gd, scripts/ui/game_hud.gd, scripts/audio/audio_manager.gd
- Tests: create tests/mining_smoke.gd, register it in core workflow.

Steps:
- [ ] Define tests for mine-only node interaction, mining progress, tool/energy costs, drop table seed determinism, depletion/regrowth, inventory full and collision.
- [ ] Run tests before implementation and confirm the expected missing behavior.
- [ ] Implement reusable ore node scenes and data-driven drops, with distinct visual damage states and localized particles.
- [ ] Integrate ore items with the existing inventory/shop/economy without duplicating item state.
- [ ] Run mining, zone, inventory, economy, farming and full core suite.

### Task 9: Game-development playbook, asset provenance and release QA

**Files:**
- Create: docs/development/PRODUCTION_PLAYBOOK.md
- Modify: docs/development/IMPLEMENTATION_STATUS.md, README.md, docs/development/PLAYTEST_CHECKLIST.md
- Workflows: Godot core and Android export.

Steps:
- [ ] Document core loop, vertical slices, scope control, user research/playtesting, difficulty/economy, UX hierarchy, accessibility, asset ingestion, QA, profiling, save migration and mobile release.
- [ ] Add a build asset breakdown (textures/audio/fonts/shaders/resources) and reject artificial file padding.
- [ ] Run fresh Godot import/main boot/all smoke tests and ARM64 Android debug export.
- [ ] Record actual APK size, archive verification and artifact SHA.
- [ ] Leave all real-device HONOR X9a tests pending until the owner installs/plays the build.

## Final review checklist

- [ ] Review all changed files for root cause fixes, no null paths, no broken signals, no old Godot 3 syntax and no unintended save breakage.
- [ ] Verify each new test passed only after showing its pre-fix failure.
- [ ] Verify full Godot 4.7 core CI and Android export on the final commit.
- [ ] Keep physical device QA honest and explicitly pending.
