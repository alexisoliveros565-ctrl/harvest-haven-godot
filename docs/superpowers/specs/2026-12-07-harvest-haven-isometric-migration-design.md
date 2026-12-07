# Harvest Haven — true isometric world migration

## Intent

Convert Harvest Haven from its current square-grid top-down presentation to a coherent 2:1 isometric world. The goal is a world that looks authored rather than scattered: connected ground and dirt transitions, a naturally shaped river, layered hills and distant mountain silhouettes, deliberate house lots, and furniture placed around useful rooms and yards. Add a separate developer-only asset library so candidate packs can be downloaded, inspected, previewed, licensed and approved without becoming runtime content.

## Goals

- Use a true diamond grid with a 2:1 projection. The initial logical cell is 64×32 pixels, selected to retain useful map coverage at the existing 640×360 logical viewport.
- Keep player feet, collision bodies, door triggers, NPC interaction cells, crops, and resource locations aligned to the same isometric grid.
- Use a coherent terrain hierarchy: ground, elevation/cliff faces, water and shore transitions, path overlays, Y-sorted props/actors, and distant scenery.
- Replace the rectangular river strip with connected irregular banks, shallow margins, a readable crossing, and restrained animated water.
- Compose houses as neighborhoods and farm lots with yards, clear entries, open routes and purposeful furniture clusters.
- Replace text-only utility HUD controls with pixel icons while retaining their existing 48×48 touch targets and signal behavior.
- Keep downloaded source packs and license records in a developer-only folder that Godot does not import or export.
- Preserve the existing gameplay systems: farming, gathering, inventory, shop/economy, fishing, requests, world discovery, saves, day/night, audio and touch controls.

## Non-goals

- No new gameplay mechanics, combat, equipment trees, or unrelated systems.
- No fake isometric skew of the existing top-down maps or sprites.
- No size padding. APK size may grow only from useful, licensed game content.
- No removal of existing art until a replacement has passed visual review and automated checks.
- No claim of physical HONOR X9a testing from CI results.

## Chosen approach

**Native Godot isometric TileSet/TileMapLayer with a shared coordinate transform.** The other options were a custom diamond renderer, which duplicates native tilemap and collision behavior, and skewing existing square-grid art, which produces distorted sprites and incorrect collision footprints. The project already depends on TileMapLayer and scene-based props, so Godot's isometric tile shape with shared Y-sorted layers is the lowest-risk direction.

The coordinate contract uses a 64×32 logical diamond:

- cell to local: `x = (cell.x - cell.y) * 32`, `y = (cell.x + cell.y) * 16`
- local to cell: invert that transform and round each grid axis to the nearest cell
- grid vectors and screen vectors use the same pair of inverse transforms; movement and interaction must not invent their own formulas
- positive elevation moves the visual anchor upward; the collision footprint remains attached to the ground cell

The constant is centralized in `IsoGrid2D`; source packs with different pixel dimensions must be normalized in a preview/import step or rejected. Do not silently resize individual production sprites.

## World composition

Each region keeps its existing gameplay identity and transition points, but receives a planned isometric layout. The farm is the first playable migration slice. Bluebell Village follows with a clear street/market loop, properly spaced house plots, a village river and one obvious bridge. Whispering Woods uses grouped tree masses around open paths and clearings. Bluebell Lake uses a continuous shoreline and dock. Stonefall Mine uses stepped rock faces and a readable descending approach.

World layers are ordered by responsibility: distant backdrop/parallax, ground diamonds, elevated terrain/cliff faces, water/shore details, paths and farm plots, then Y-sorted props and actors. All layers that need to overlap use consistent Y-sort ancestry. Tall sprites use a ground/foot anchor and texture origin; a sprite's visual height is not its collision footprint.

The river and dirt path are authored from connected tile shapes and explicit layouts, not scattered random coordinates. Random variation is constrained to decorative variants and is seeded. Doors, bridge crossings and working areas keep explicit collision and route tests.

## Developer asset library

`developer_asset_library/` is a source archive and review workspace only. It is marked with `.gdignore`, and it is never referenced by game scenes. It contains `downloads/`, `previews/`, `licenses/`, `approved/`, `rejected/` and a provenance catalog. Each imported source keeps the original archive/README/license where permitted, author, exact source URL, exact license, dimensions/grid, and review status. CC0 sources are preferred. A free sampler is not a license for its paid contents. AI-assisted sources are labeled, not hidden. Sources with license conflicts or non-redistribution terms remain reference-only until cleared.

The initial curation queue includes new isometric town/nature/furniture material from PtDesigns, Newc42's CC0 biome tiles, Pixor's CC0 eight-side idle villager, and SpritePilot's CC0 weather/ambient set. Only selected assets that match pixel density, palette, projection, pivots and use-case move into the game. Unused packs stay outside the Android export.

## UI

The pause, map and bag controls keep their current positions and 48×48 touch geometry. Replace the label glyphs with crisp icons inside the existing button surfaces. Modal panels, HUD signals, and input ownership remain unchanged. Test button hit rectangles independently from icon size.

## Verification and migration order

1. Reproduce and fix the current fishing smoke-test helper parse failure; keep the new helper-contract regression test.
2. Add a red isometric coordinate test, implement `IsoGrid2D`, and prove the forward/inverse transforms and foot elevation anchor.
3. Migrate player input, facing/animation direction, movement and interaction-cell conversion to the shared transform; test all eight directions and grid round trips.
4. Convert one region (Harvest Farm) to true isometric TileSet/TileMapLayer composition, preserving crop/gameplay coordinates through an explicit mapping.
5. Convert the remaining regions, bridge/shore collisions, doors and NPC movement with regression tests.
6. Replace dirt/river/house layouts, layer hills and distant mountain scenery, and add restrained furniture clusters after asset preview approval.
7. Replace HUD utility labels with pixel icons and verify touch rectangles.
8. Validate the developer asset library is not imported/exported, run the full Godot 4.7 workflow, then produce an Android export. Physical device QA remains separate.

The migration is complete only after the five regions, player controls, interactions, saves, UI and Android export have passed their relevant checks. A successful helper test alone is not a claim that the world conversion is finished.
