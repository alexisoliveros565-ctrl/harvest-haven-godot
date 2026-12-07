# Plan — Harvest Haven isometric migration

**Spec:** `docs/superpowers/specs/2026-12-07-harvest-haven-isometric-migration-design.md`
**Branch:** `feature/village-liveliness`
**Starting HEAD:** `d32501aa2229f9e56e71840983a10f5ef41b1ef6`

## Global constraints

- Godot 4.7, typed GDScript 2.0, GL Compatibility, nearest filtering, logical viewport 640×360.
- True 2:1 isometric logical cell: 64×32. Keep the formula in one helper.
- Preserve game rules and existing scene node names/signals where practical. No unrelated gameplay additions.
- Keep source archives in `developer_asset_library/`, marked `.gdignore`; raw packs must not be referenced by runtime scenes.
- Never commit assets with unclear licenses. Keep source, author, license, and original archive metadata.
- Test first: every bug/feature task must have a test that fails for the expected reason before implementation.
- Keep all work on `feature/village-liveliness`; do not modify `main`.

## Task 1 — Repair fishing smoke-test harness

**Status:** in progress; regression test is committed and its RED run is confirmed.

Files: `tests/fishing_harness_contract_smoke.gd`, `.github/workflows/godot-core-checks.yml`, `tests/fishing_smoke.gd`.

- Run the helper-contract test and confirm it fails for undefined `_expect` calls and label/condition argument reversal.
- Change only the fishing test call sites to match `_expect_true(label, condition)`, `_expect_false(label, condition)`, and `_expect_equal(label, actual, expected)`.
- Run the helper-contract test and fishing integration smoke test in the workflow. Do not change fishing gameplay to make the harness green.

Expected: contract test passes; fishing script parses and the fishing integration assertions run.

## Task 2 — Define and test the shared isometric coordinate contract

Files: `tests/isometric_grid_smoke.gd`, `scripts/world/iso_grid_2d.gd`, `.github/workflows/godot-core-checks.yml`.

- The smoke test must run before `iso_grid_2d.gd` exists and fail because the helper is missing, not because the test script has a parse error.
- Verify origin, east/south diamond basis vectors, positive/negative cell positions, `cell_to_local`/`local_to_cell` round trips, vector transform inverses, and upward foot elevation.
- Implement a small `RefCounted` helper with `TILE_SIZE = Vector2(64, 32)`, `cell_to_local`, `local_to_cell`, `grid_vector_to_local`, `local_vector_to_grid`, `cell_foot_anchor`, and `get_tile_size`.

Expected: all transform cases pass within an approximate floating-point tolerance; no other systems are modified in this task.

## Task 3 — Convert movement and actor anchors

Files to inspect before editing: player movement/controller script, player scene, NPC motion script, joystick controller and farming/gathering interaction conversion.

- Add tests for all eight touch-stick directions, zero input, normalized diagonal speed, and grid/screen round trips.
- Convert screen-direction input through the inverse isometric vector transform before applying movement.
- Ensure player and NPC feet/ground anchors drive Y-sort; collision bodies remain centered on the ground footprint rather than the full sprite height.
- Convert action target/cell selection to the same shared helper; preserve existing action signals.

Expected: no movement drift, diagonal speed remains bounded, interaction cells match the visual diamond, and existing touch-control tests stay green.

## Task 4 — Migrate Harvest Farm as the first isometric region

Files to inspect before editing: `scripts/world/farm_world.gd`, `scenes/world/world.tscn`, `assets/tilesets/*.tres`, farm interaction systems and zone transition bounds.

- Add layout regression tests before changing the farm renderer: farmhouse front door approach, crop plot positions, pond/river edge, barn yard, boundaries, and open walking lanes.
- Use a native isometric TileSet/TileMapLayer with diamond cells. Enable the Y-sort ancestry needed by Godot's isometric TileSet.
- Preserve logical cell IDs for crops/resources; map visual cells through the shared helper rather than changing gameplay data formats.
- Keep collision geometry and interaction spots attached to their grid footprints.

Expected: farm loads with diamond ground, interactions still address the correct cells, and the player can reach farmhouse, plots, barn and exit.

## Task 5 — Convert village and the other regions

Files to inspect before editing: `scripts/world/zone_world.gd`, `scripts/world/zone_water.gd`, `scripts/world/river_bridge.gd`, `scripts/world/zone_landmark.gd`, region tests and zone-transition code.

- Add tests for the planned street loop, each house lot entrance, market/notice board access, bridge crossing, both river banks, lake shoreline, forest paths, and mine entrance approach.
- Use explicit authored layouts and connected terrain edges. No random prop placement in navigable lanes.
- Make the river follow a curved cell layout with coherent bank transitions and collision gaps only at crossings.
- Build layered scenery with cliffs/hills/mountain ridges and sky backdrops. Keep distant layers behind playable terrain; do not use 3D or a fake skew.
- Group furniture and yard objects around house/market use; leave negative space at routes and doors.

Expected: all five regions render as one consistent projection; zone travel/map/save tests remain green.

## Task 6 — Curate the developer-only asset library and download approved packs

Files: `developer_asset_library/.gdignore`, `README.md`, `catalog.json`, `downloads/`, `previews/`, `licenses/`, `approved/`, `rejected/`; asset-download workflow/tooling; asset integrity tests.

- Keep packs in the separate gallery and retain source archive/license details.
- Only download CC0 or otherwise explicitly permitted material. Record AI-assisted source status.
- Start with isometric town/terrain/nature/furniture, an eight-side idle villager, and restrained weather/ambient audio. Inspect original dimensions, pixel scale, palette, pivots and frame metadata.
- Keep Newc42's tiny mountain/water subset as supplementary material only; its listing has 69 tiles but only two mountain and three water tiles.
- Treat PtDesigns's large source grid dimensions as candidates; downscale only after a contact-sheet review, and reject if edge detail/pixel clusters degrade.
- Add an export check confirming `.gdignore` keeps gallery downloads out of Godot imports and Android exports.

Expected: gallery source files are browsable outside Godot; only approved selected assets are copied to runtime `assets/`; Android PCK excludes gallery content.

## Task 7 — Replace utility button labels with pixel icons

Files: `scripts/ui/game_hud.gd`, shared Theme/icon assets and UI tests.

- Test Pause/Map/Bag names, signal callbacks, 48×48 touch rectangles, non-overlap and modal behavior before visual changes.
- Replace visible BAG/MAP/PAUSE text with high-contrast pixel icons from the approved pack or original pixel-cluster controls.
- Do not change button hit areas, anchors, modal state or action signals.

Expected: utility toolbar reads as pixel-art UI and all input/hit-target tests remain green.

## Task 8 — Full verification and Android export

- Run all core smoke tests and asset integrity checks on the final migration commit.
- Run an Android export build from the branch and inspect artifact size/content filters.
- Inspect the diff and run a separate code review pass before claiming the branch phase complete.
- State honestly that physical HONOR X9a testing was not performed unless an actual device run is recorded.

Expected: CI green, APK export completed and gallery excluded, all five regions playable in their isometric form.
