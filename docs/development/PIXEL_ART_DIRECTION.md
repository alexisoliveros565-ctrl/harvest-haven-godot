# Harvest Haven — Pixel-art direction

## Visual identity

Harvest Haven uses a warm, readable 16-pixel tile world with a restrained natural palette:
deep forest greens for structure, lighter leaf greens for life, warm soil browns, water blue-greens, and honey-gold highlights for rewards and important UI states.

The project should feel handmade and calm. Avoid piling on random particles, rainbow gradients, glossy mobile-game buttons, or effects that make the small sprites hard to read.

## Pixel rendering rules

- Keep the 640×360 reference viewport and 16×16 world tile grid.
- Use nearest-neighbor texture filtering; do not blur or stretch pixel sprites.
- Snap 2D transforms to whole pixels so the camera and sprites do not shimmer between pixel columns.
- Keep collision shapes and interaction targets aligned to the tile grid.
- Use small pixel clusters for decorative elements instead of smooth, high-resolution effects.

## Tilemap and sprite-sheet workflow

- Use separate TileMapLayer nodes for base terrain and gameplay-owned tile layers; keep large Y-sorted props in a dedicated Node2D layer.
- Keep all live TileSet atlas regions on the 16×16 grid. Use named atlas coordinates in scripted world construction and do not move tiles in the source atlas without updating every reference and test.
- Vary large ground fields with curated tile variants; keep routes, interaction cells and collision boundaries deterministic. Use Terrain Sets only when automatic edge/corner matching is required.
- Slice sprite sheets into named SpriteFrames resources with explicit frame sizes, directional rows, frame counts and animation speeds.
- Preserve nearest filtering and whole-pixel alignment for every sprite and TileMapLayer.

## Animation rules

- Reuse AnimatedSprite2D and SpriteFrames for authored sprite sheets such as the trees, grass, player, and NPC.
- Ambient particles must be sparse and slow. Their purpose is to give the world a little movement, not to obscure it.
- Interaction feedback should be quick and readable: a short label plus a few 1–2 pixel particles, then disappear.
- Keep gameplay state in the farming/gathering systems; visual effects must never change inventory, energy, crop growth, or save data.

## Audio rules

- Give important actions distinct, short, low-volume sounds: UI tap, till, plant, water, harvest, chop, coin, sleep, and soft footsteps.
- Avoid continuous loud loops during the farm slice.
- Keep sound optional and centralized through AudioManager.
- Procedural PCM sounds are original and self-contained until the project has its own authored soundtrack and recorded asset set.

## HUD rules

- Use a compact status card, clear energy meter, contextual message toast, and readable four-slot inventory hotbar.
- Keep the virtual joystick on the lower-left and the primary action buttons on the lower-right.
- Use squared or minimally rounded borders, dark green panels, muted cream text, and warm gold for important emphasis.
- Touch targets should remain large enough for thumbs; visual ornament must not reduce their hit area.
- The shop panel must keep the same gameplay node paths so automated gameplay tests remain stable.

## Original project art

- Village residents and cottage textures are generated from pixel clusters in the world script, keeping the game self-contained and aligned to the 16px art scale.

## References consulted

- Godot stable documentation: CanvasItem nearest texture filtering and pixel rendering.
- Godot stable documentation: AnimatedSprite2D and 2D sprite animation.
- Godot stable documentation: AudioStreamWAV can hold dynamically generated PCM audio.
- Visual comparison notes from cozy pixel-art farming RPG screenshots: layered foliage, varied ground detail, compact status information, and an inventory row integrated into the scene.

This document is an art-direction constraint, not a promise that every planned feature is already in the game.

## Composition and interface hierarchy

- Compose playable spaces around useful landmarks (farmhouse, village noticeboard/market, forest clearing, lake shoreline and mine entrance), not decoration alone. The landmark should help the player orient or find an activity.
- Preserve open routes and sightlines to entrances and work areas. Use dense prop clusters around the edges and leave small negative-space clearings around interaction points.
- Give each local camera view one primary anchor; keep secondary props smaller and lower contrast. Avoid making every object equally bright or detailed.
- Keep player feet, collision blockers and interactive props readable through Y-sorting and deliberate prop placement. Never cover a route or interactable with foliage, particles or HUD panels.
- Keep the central play area clear. Group persistent status together; align Pause, Map and Bag as one separated 48px toolbar; use a blocking modal scrim for inventory/map/shop/pause.
- Prefer one reusable Theme and shared Control scenes over one-off styling. Pixel art must retain nearest filtering and integer-scale edges.

See [Composition, UI systems and technical workflow](GAME_COMPOSITION_AND_ADVANCED_UI.md) for the region-by-region brief, advanced UI standards and tool decisions.
