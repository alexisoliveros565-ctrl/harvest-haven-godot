# Visual Presentation and Input Upgrade

## Implemented in this pass

- **Shared day/night lighting:** `WorldLighting` is a `CanvasModulate` that reuses the existing game clock tint. It adds a maximum of four warm `PointLight2D` sources to existing torches, campfires, and lamp sprites. The lights use a generated 32×32 nearest-filtered radial texture and do not cast real-time shadows.
- **Movement-aware camera:** the existing smoothed `Camera2D` now eases up to 8 pixels toward the current movement vector. Teleports and zone transitions clear the offset before the camera snap.
- **Forgiving interaction input:** one recent interaction press is held for up to 0.24 seconds while the existing 0.18-second cooldown is active. It is consumed once, never repeated while a key is held, and the direct interaction method retains its existing cooldown contract.
- **Reactive foliage:** the original frame-by-frame pixel sprites remain in use. Trees and grass receive a small bend when the moving player passes within 22 pixels. Proximity checks run at 5 Hz per foliage sprite, while the visual easing remains smooth.
- **Regression coverage:** the shared clock/NPC tests cover light activation, buffered interaction behavior, camera look-ahead, and camera reset. Visual feedback tests cover light-source discovery, the mobile light cap, and foliage registration.

## Why some listed techniques are not enabled yet

Harvest Haven is a top-down, tile-filled world rather than a side-view platformer. The current farm and generated zones use opaque `TileMapLayer` ground across the play area. A scrolling parallax background placed behind that ground would be hidden, or would appear detached from the world. Depth is better expressed here through y-sorted props, canopy placement, animated sprites, and local light.

The player already uses `CharacterBody2D` with `move_and_slide()`, which is supported for top-down movement. A custom raycast controller would add complexity without solving a current collision defect. Coyote time, jump buffering, corner correction, combat hitbox timing, and platform-jump navigation are platformer/combat systems that do not match the present farming loop.

The existing world water animation already draws low-cost pixel ripples at 20 Hz. Full-screen distortion or chromatic aberration would soften the crisp pixel palette, so those effects are not applied. Per-sprite normal maps and shadow occluders are also not fabricated: the original sprite assets do not yet have authored matching normal maps and outlines. The current light system therefore keeps shadows disabled and the number of lights capped.

NPCs are visual `Node2D` actors with short routines, not physics bodies. A* is deferred until every zone has an authoritative walkability grid derived from the actual collision geometry, including water and bridge exceptions. Adding pathfinding before that data exists could route residents through buildings or water.

## Art and rendering constraints

- Keep the 640×360 logical viewport, 16-pixel tile scale, nearest filtering, and pixel snapping.
- Keep frame-by-frame sprite sheets for the current expressive pixel-art style; do not introduce skeletal rigs just to make animation modular.
- Preserve the current `TileMapLayer` world-building pipeline. Terrain auto-tiling should only be introduced after the project's TileSets have configured terrain sets and peering rules.
- Keep lighting effects subtle and test them on the Android export before increasing the light cap or enabling shadows.

## References used for the engine decisions

- Godot 4.7, [2D lights and shadows](https://docs.godotengine.org/en/4.7/tutorials/2d/2d_lights_and_shadows.html): `CanvasModulate`, `PointLight2D`, normal maps, occluders, and the performance trade-off of 2D lighting.
- Godot 4.7, [Using CharacterBody2D](https://docs.godotengine.org/en/4.7/tutorials/physics/using_character_body_2d.html): manual character movement and `move_and_slide()` for top-down games.
- Godot 4.7, [2D navigation overview](https://docs.godotengine.org/en/4.7/tutorials/navigation/navigation_introduction_2d.html): `AStarGrid2D` is a suitable grid primitive once real walkability data is available.


## Farm life and landmark expansion

- The opening farm now has a fenced five-hen paddock, an expanded orchard/tree line, fuller grass and flower borders, a framed crop garden, a barn work yard, and a campfire rest nook.
- The road toward Bluebell gains a two-stall market corner with a notice board, well, cart, storage props, and flags.
- A farmer named Tomas now patrols the barn lane using the existing four-direction farmer animation frames.
- Most dressing uses existing project assets or the existing pixel-detail renderer. It is decorative only unless a small prop blocker is explicitly added; farm plot state, resource cells, travel points, and the main walking route remain unchanged.
- The visual smoke suite checks for the new landmarks and an authored scenery-root count.
- The additional sprites and animated foliage should still be profiled on an actual Android device; CI does not establish device frame rate.
