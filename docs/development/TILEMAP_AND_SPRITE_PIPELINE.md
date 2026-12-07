# Godot tilemap and sprite-sheet workflow

This guide maps the useful parts of the Unity 2D tutorial to Harvest Haven's actual Godot 4.7 project. It is a project workflow, not a Unity-to-Godot port.

## 1. Engine and world composition

Harvest Haven stays on Godot 4.7 with GDScript. Godot already provides the needed 2D physics, scene tree, TileMapLayer, TileSet, SpriteFrames, audio and Android export systems. A second engine or raw-code renderer would add migration work without solving a current player problem.

The farm scene uses this layered structure:

```text
FarmWorld (Node2D)
├── Ground (TileMapLayer, z_index = -20)
├── FarmPlots (TileMapLayer, z_index = -10)
├── FarmPlotVisual (Node2D)
├── WorldAmbience (Node2D)
├── FeedbackEffects (Node2D)
└── Props (Node2D, y_sort_enabled = true)
```

`Ground` owns base terrain, paths, water and terrain accents. `FarmPlots` owns the farm plot cells. Dynamic crop visuals, pooled effects and world props have separate owners. The props layer uses foot-position depth sorting so characters can move behind or in front of scenery correctly.

In Godot, a Unity rectangular Tilemap layer maps most directly to a `TileMapLayer` node that references a `TileSet` resource. A Tile Palette workflow maps to the TileSet editor plus painting on the selected TileMapLayer. The two live project TileSets use 16×16 atlas regions.

## 2. Painting, variation and terrain connections

The current worlds are authored through GDScript `TileMapLayer.set_cell()` calls using explicit atlas coordinates. This keeps important paths, collision edges, crop plots and region connections deterministic. Ground variation is added with a random tile choice; the connected regions use zone-specific layout seeds so each region's composition stays repeatable.

The current TileSets are atlas sources, not full auto-connecting Terrain Sets. Do not describe Unity's Random Brush or Rule Tile behavior as already implemented. Godot's equivalent for future hand-painted organic terrain is a TileSet Terrain Set with matching terrain peering bits; use it only when a transition genuinely needs automatic edge/corner matching. Keep authored gameplay routes and collision cells explicit even if decorative terrain becomes auto-connected.

Rules for new map work:

- Keep tile size at 16×16 and align interaction/collision cells to that grid.
- Keep ground, farmable cells and Y-sorted props on separate layers/owners.
- Use deterministic seeds for region generation; avoid rerolling a connected route on every visit.
- Break visible repetition with curated tile variants and a bounded random brush, not by scattering unrelated decorations.
- Check corners, inner edges, shorelines and path connections at normal gameplay zoom, not only in the editor.
- A tile's visual footprint and its collision footprint are separate design decisions. Never infer a solid blocker from its art alone.

## 3. Sprite-sheet slicing and animation

Godot uses `AtlasTexture` frames stored in a `SpriteFrames` resource for AnimatedSprite2D. The player farmer sheet is 64×96 pixels and is sliced into 16×24 frames: four frames for each of the four movement directions. The resource is `assets/characters/farmer_frames.tres`.

The same workflow is used for animated trees, grass, torches, campfires, lamps and chimney smoke. Prefer explicit, named animation resources over hand-written frame arithmetic in every scene. When creating a new sheet:

1. Confirm the source's exact dimensions, frame width/height, row order and license.
2. Slice one frame per intended cell; do not guess frame size from a preview.
3. Create named SpriteFrames animations with deliberate speed and looping behavior.
4. Keep texture filtering nearest-neighbor and verify the sprite at the 640×360 reference viewport.
5. Test directional facing, idle pose, depth sorting and the animation's one-pixel alignment in a live scene.

For modular character customization, compose compatible licensed parts into a new approved character resource before runtime. Do not combine unrelated sprite sheets just because their frames have the same dimensions; palettes, pivots, outlines and animation rows must match.

## 4. Pixel-art import and presentation

- Reference viewport: 640×360; world tile size: 16×16.
- Project default texture filtering: nearest-neighbor.
- 2D transforms snap to pixel positions to reduce shimmer.
- Keep the GL Compatibility renderer for the current Android target.
- Prefer PNG or other lossless pixel-art source files; retain original licenses and source notes.
- Read and record the exact license before importing. A free sampler is not permission to use the paid pack's missing files.
- Use a restrained natural palette. More layers and more particles do not automatically make a world better.

The canonical provenance records remain `assets/ASSET_CATALOG.json` and `assets/LICENSES.md`.

## 5. UI, audio and pause behavior

The HUD is a CanvasLayer using the existing parchment/wood themes. The world map, inventory, shop and request board already use modal panels and a blocking scrim. The new pause overlay follows that same pattern rather than introducing a second UI framework.

The in-game pause control is a top-right touch button. Escape / `ui_cancel` and Android Back also close an open panel or open the pause menu. The pause overlay provides Resume, Save World, Audio Settings and Return to Title. Audio sliders call the persistent SettingsManager. Saving uses the existing atomic SaveService and its backup behavior.

The HUD runs in `PROCESS_MODE_ALWAYS` so its buttons remain usable while the SceneTree is paused. Pausing also stops the authoritative GameState clock; Android application resume does not restart that clock while the user is still in the pause menu. Test this explicitly—pausing only character movement while the global clock keeps advancing would be a bug.

Audio remains centralized in AudioManager. Do not create per-button AudioStreamPlayers or duplicate global volume settings.

## 6. Genre-specific techniques deliberately not imported

The tutorial also describes enemy waves, auto-attacking weapons, combat XP and weapon upgrade trees for a reverse bullet-hell game. Those mechanics do not fit Harvest Haven's current low-pressure farming/exploration identity and no combat system is defined in the authoritative gameplay rules. They are not implemented.

The transferable design principle is player choice with clear consequences. A future Harvest Haven adaptation could be a farming/tool mastery track with carefully balanced choices, but that requires its own design brief, progression rules and tests before implementation.

## 7. Verification

The automated asset and visual-feedback smoke tests verify:

- Both live TileSets load and use 16×16 atlas cells.
- The player has four named directional animations with four frames each.
- The project keeps nearest-neighbor filtering.
- The farm retains separate terrain/plot layers and a Y-sorted prop layer.
- The pause button opens the pause overlay, stops the clock, exposes audio sliders, and resumes both gameplay and time.
- Application resume while paused does not accidentally restart the in-game clock.

Automated tests do not replace a physical Android playtest. Verify the top-right pause target, screen fit, audio slider feel and resume behavior on the HONOR X9a.
