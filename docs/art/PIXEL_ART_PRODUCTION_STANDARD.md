# Harvest Haven — Pixel Art Production Standard

**Project target:** Godot 4.7, GDScript, 640×360 logical canvas, 16×16 world tiles, GL Compatibility renderer, Android-first performance.

This is the production rulebook for new sprites, tiles, props, animation, UI, shaders and final rendering. It turns general pixel-art techniques into decisions that fit Harvest Haven's cozy farming and exploration identity. It is not a claim that every existing imported asset has already been repainted to one palette or that every advanced technique is already implemented.

## The art direction in one sentence

Handcrafted, readable pixel art with warm material colors, clear silhouettes, compact clusters, restrained highlights and gentle motion. The environment should feel alive without making every tile, sprite and effect compete for attention.

### Status labels

- **Adopt now:** the default production rule for new work.
- **Use selectively:** appropriate only on focal assets, static scenery or a specific feature.
- **Defer:** technically valid, but no current game feature needs it yet.
- **Avoid by default:** conflicts with readability, the cozy tone or Android performance budget.

---

## 1. Pixel-level craft and linework

| Technique | Harvest Haven rule |
|---|---|
| Pixel cluster shaping | **Adopt now.** Build material forms from connected, intentional clusters. Each cluster should communicate a surface, plane, shadow or highlight; do not sprinkle decorative pixels without a job. |
| Orphan / stray pixel cleanup | **Adopt now.** Inspect transparent edges and animation frames at 100% zoom. Remove isolated pixels unless they are intentional stars, dust, glints or one-pixel details. |
| Jaggie cleanup | **Adopt now.** Use deliberate stair-step progressions for curves and diagonals. Check roof slopes, tree crowns, round props and character silhouettes for accidental uneven steps. |
| Doubles removal | **Adopt now, where relevant.** Keep 1px contours clean. Remove awkward L-shaped doubles on thin diagonals, but do not mechanically erase pixels that are needed for a stylized corner or a thicker contour. |
| Manual anti-aliasing | **Use selectively.** Use one intermediate shade inside a curve or diagonal when it materially improves shape readability. Prefer a small number of deliberate clusters over smooth gradients. |
| Internal vs external AA | **Adopt now.** Keep the outside silhouette crisp. Do not add soft halos around sprites; they become muddy against different grass, water and indoor backgrounds. |
| Selective outlining (sel-out) | **Adopt now.** Use a dark hue related to the material: deep green on foliage, brown on wood, cool slate on stone. Reserve near-black for the deepest occlusion or the strongest focal contrast. |
| Lineless style | **Use selectively.** Flat ground, distant scenery and some soft foliage can use shape/value separation without a hard border. Keep character and interaction silhouettes clear. |
| Two-tone / silhouette outlines | **Use selectively.** A dark outer edge plus a sparse inner rim can separate a focal character or important prop. Do not put a bright outline around every object. |

**Quick pixel audit:** view the sprite at native size; inspect its silhouette on both a light and dark background; check the 1px contour; then inspect every animation frame side by side. The sprite must read without relying on zoom.

## 2. Color theory and shading

### Shared palette strategy

Do not force every current CC0 pack into a rigid 16-color global palette. Existing licensed packs were drawn with different source palettes, and replacing or remapping every asset would be a broad art-revision project. Instead:

1. Keep a small shared set of project anchors: ink, deep forest, moss, sage, dark wood, warm wood, parchment, cream, honey and muted terracotta.
2. Build a 4–6 step ramp for each frequently used material. Share one or two compatible shadow/midtone colors between ramps where it helps the whole scene harmonize.
3. Give each biome a compact set of local accents while retaining the shared outline and highlight language.
4. Track palette edits in source art. Do not recolor imported assets destructively in the only copy.

| Area | Palette emphasis | Contrast rule |
|---|---|---|
| Harvest Farm | Moss and sage greens, warm soil, straw and wood | Crops, ripe produce and farm interactables get the strongest local contrast. |
| Bluebell Village | Warm wood, parchment, cream, muted terracotta and garden greens | Shops, signs and the noticeboard should read before small street clutter. |
| Whispering Woods | Deeper forest greens, cool shadow greens and restrained mushroom/flower accents | Keep paths and clearings clearer than background tree masses. |
| Bluebell Lake | Muted blue-green water, cool reflected shadows and warm shoreline accents | Water stays visually calm; use a few bright glints rather than a noisy sparkling surface. |
| Stonefall Mine | Slate, charcoal-brown stone, muted mineral colors and small honey/amber accents | Mine entrances, paths and resource landmarks need readable silhouettes against dark rock. |

### Shading rules

- **Hue shifting — adopt now:** shadows should generally move cooler or toward a related deeper hue; highlights may move warmer. Avoid merely changing brightness while keeping the same hue.
- **Value hierarchy — adopt now:** focal faces, crop states, item icons and interactables receive the clearest value separation. Background details use lower contrast.
- **Color ramps and ramp sharing — adopt now:** organize ramps by material, not by object. Share selected greens/browns where possible so separate assets feel like one game.
- **Dithering — use selectively:** reserve checker, Bayer or organic patterns for large static gradients, distant stone or fixed background texture. Keep small moving sprites, water glints and UI icons mostly clean to avoid crawling texture.
- **Banding avoidance — adopt now:** shade according to a believable light direction and form. Avoid repeated contour-following rings and pillow shading.
- **Rim lighting — use selectively:** use a one-pixel edge only when a dark silhouette needs separation from a dark scene. Keep its direction consistent with the scene light.
- **Specular highlights — adopt now, sparingly:** use one- or two-pixel accents for glass, metal, wet surfaces and eyes. Do not add white dots to every material.
- **Subsurface-scattering simulation — use selectively:** a warm transition near the shadow edge can help thin leaves, flower petals and similar translucent shapes. Keep it subtle and hand-authored; it is not a global shader.
- **Clean cel shading — adopt for moving sprites:** avoid heavy dithering on NPCs, animals and the player. Stable, readable clusters matter more than noisy texture.

## 3. Pixel-art animation

### General animation budget

Use a few strong readable poses rather than adding frames for their own sake. Typical small props and creature loops should start with 2–4 purposeful frames. Add frames only when motion actually becomes clearer.

| Technique | Harvest Haven rule |
|---|---|
| Sub-pixel animation | **Use selectively.** Simulate tiny motion by changing edge clusters or alternating a highlight pixel. Do not continuously offset a 16px sprite by fractional pixels. |
| Smear frames | **Defer.** There is no action-combat system requiring fast attack smears. For a fast non-combat tool or pickup effect, use a brief directional streak only if it remains cozy and readable. |
| Anticipation and overshoot | **Adopt for feedback.** A small anticipation, one-pixel overshoot or squash/stretch can emphasize harvesting, item pickup, menu selection and building interactions. Keep the hit target stationary. |
| Hitstop | **Avoid by default.** Freezing gameplay for a hit is not part of the current calm farming loop. Do not add global pauses to ordinary harvest or UI interactions. |
| Secondary motion | **Adopt now.** Hair, leaves, tails, grass and hanging signs can follow the main motion by a frame or a small offset. Keep the movement low amplitude. |
| Staggered cycles | **Adopt now.** Offset the starting frame and timing of nearby foliage, fireflies and animals so the whole scene does not move in unison. Use seeded offsets where the world must be deterministic. |
| Limited frame economy | **Adopt now.** Prefer a readable 2–4-frame loop for small props. Use more frames only when needed for a distinct action or silhouette change. |
| Procedural mixing | **Adopt selectively.** Combine authored sprite frames with short code-driven tweens, small particle bursts and localized color flashes. Do not scale or blur an entire sprite so far that its pixels smear. |

**Animation QA:** compare frame 1 with the last frame for loop pops; check feet and anchor points; verify that the shadow/ground contact does not jump; test against several backgrounds; and confirm that no visual tween moves a touch target.

## 4. Environment, tilesets and world-building

### Tile and prop rules

- **Terrain connections / autotiling — adopt when the atlas supports it.** Use Godot 4 TileSet terrain sets for complete ground, shore, path and wall transitions. A terrain set cannot invent missing corner tiles; inspect all required peering bits and transitions first.
- **47-tile / Wang-style sets — use as a source-art method, not a requirement.** Choose the terrain mode that matches the actual atlas. Do not build a complex bitmask system when a small hand-painted transition set is enough.
- **Edge overlap pixels — adopt now.** Use occasional grass, moss, pebbles, shoreline foam or cracks that overlap a base tile edge. Keep the base tile readable and do not obscure collision or interaction cues.
- **Tile variation — adopt now.** Aim for roughly 4–8 compatible variants on large repeated surfaces where the source sheet supports them. Use common variants often and rare cracks/pebbles sparingly.
- **Weighted randomization — adopt now.** Keep generated variation deterministic from the world seed. Rare accents should remain rare and never obscure paths, crops, doorways or interaction tiles.
- **Depth separation — adopt now.** Keep ground, ground detail, actors/props and foreground canopy on deliberate layers. Use foot anchors and y-sorting for things that should pass in front of or behind the player.
- **Parallax — use selectively.** Multi-plane parallax can help a distant title-screen vista or a deliberately framed background. The playable top-down areas should prioritize spatial clarity and stable navigation over 4–8 decorative scrolling layers.
- **Animated environment tiles — adopt selectively.** Animate water, waterfalls, grass tips, torches and dust only where motion adds life. Stagger loops and avoid animating every tile in a large field.
- **Modular prop kitbashing — adopt now.** Reuse a coherent set of barrels, crates, flowers, signs, vines, moss, logs and small decals. Place them in distinct clusters around landmarks; never clutter the main route or the interaction radius.

### Layer order to use

1. Base terrain and water.
2. Ground-level path/shore details.
3. Crops, pickups and low props.
4. Y-sorted actors and props with foot/ground anchors.
5. Selective foreground canopy or framing foliage.
6. Screen-space HUD and modal UI.

Keep navigation lines and interaction targets visible in the actual player camera, not just in a full-map view. Preserve empty ground around work areas so the player can read the next action.

## 5. Characters, UI and effects architecture

- **Paper-doll / layered rigs — defer.** This becomes worthwhile when wearable outfits, equipment or character customization are real features. Until then, use complete authored sprite sheets; do not create a large rigging abstraction for a single fixed outfit.
- **Indexed palette swapping / LUT shaders — defer.** Consider this when player appearance, seasonal variants or NPC recolors become data-driven. Keep the original palette and test color ramps before building a remapping pipeline.
- **9-slice pixel UI — adopt where validated.** Use texture-backed nine-slice panels for resizable windows only when the source frame has clean fixed corners and repeatable edges. Keep existing Pixemith wood/parchment textures and Theme styles as the fallback.
- **Pixel-consistent fonts and icons — adopt now.** Use bitmap fonts and icons that share the game’s visual scale and line weight. Check small labels at the native logical resolution and avoid thin high-resolution glyphs beside chunky pixel art.
- **Pixel-snapped particles and VFX — adopt now.** Favor small authored shapes, one-pixel sparks, leaves, dust and short pixel bursts. Avoid soft circles, blurred glows and large transparent particle clouds unless the effect specifically calls for them.
- **Paper-doll props and modular decals — use selectively.** Layered props should share anchors and exact pixel scale. Keep collision on a stable parent, separate from purely visual layers.

## 6. Engine, camera, shader and final-render rules

### Pixel consistency

- Maintain the current 16×16 world tile scale and the established source texel density. Do not non-uniformly stretch sprites or mix arbitrary sprite scales in the same depth plane.
- Keep nearest texture filtering and the current pixel-snapping baseline. Review the result at logical resolution and on the real device.
- Integer scaling avoids uneven pixel sizes, but the current 640×360 canvas and modern 20:9 phone screens have different aspect ratios. Do not force integer scaling or letterboxing without testing visible area, safe zones and HUD composition on target devices.
- Pixel snapping and Camera2D smoothing can fight each other: snapping improves crispness but can reduce smooth movement. Keep the existing settings until camera jitter and frame pacing have been compared during real movement on the target phone. Do not hide a camera issue with blur.
- The UI must remain anchored to the logical canvas and must not inherit camera movement.

### 2D lighting and normal maps

- Keep CanvasModulate for day/night mood and a small number of localized PointLight2D accents.
- The current mobile budget is at most four nearby warm lights, with shadows disabled. Keep lights local to torches, lamps or campfires; do not add a light to every prop.
- Real-time shadow-casting 2D lights and normal maps are **deferred**. A small number of authored normal maps on selected water/stone/wood surfaces may be evaluated later, but only after Android profiling. Compatibility-renderer shadows use extra passes, so a large shadow-light scene is not an acceptable default.
- If pixelated lighting is later required, nearest texture filtering alone is not enough to pixelate the lighting buffer. Use a dedicated, tested light-grid shader rather than assuming sprite texture filtering will do it.

### Shaders and screen effects

- **Implemented in this pass:** a small CanvasItem shader on the existing water highlight node. It changes brightness by a maximum 3.5%, quantizes its shimmer phase in 4px local blocks, preserves alpha, and does not displace or blur pixels.
- Keep water movement and foam shapes in the existing draw-based renderer. The shader is only a subtle material finish; it is not a replacement water simulation.
- Add future shader effects as localized materials with explicit intensity controls. A pixel-grid dissolve or reflection can be appropriate for a single interaction, but should not become a universal post-process.
- **CRT / scanlines / phosphor / chromatic aberration — avoid by default.** They reduce readability and color accuracy for this cozy style. They may be considered as an optional presentation filter only if a specific in-world device or special screen justifies them.
- **Heat distortion and shockwave effects — use selectively.** Restrict these to a small area and short duration; avoid a full-screen pass.
- **3D-to-pixel pre-rendering — defer.** Use Blender rendering only when a bespoke large object or animation cannot be efficiently authored as 2D. Export sprite sheets at the established pixel scale and touch up by hand; do not add a 3D runtime dependency.

### Android performance guardrails

- Keep effects bounded and event-driven. Prefer fixed pools for recurring motes/rain/feedback over unbounded spawning.
- Avoid large overlapping transparent layers, full-screen shader passes, numerous shadow casters and animated tiles across every cell.
- Profile CPU, GPU frame time, memory and thermal behavior on the target phone. A headless test proves logic and resource loading, not 60fps or visual quality.
- Keep a before/after capture for a new shader, light or particle feature. Remove it if it adds visible cost without a meaningful visual improvement.

## 7. Production checklist

### Before drawing
- [ ] Confirm sprite/tile dimensions and intended texel density.
- [ ] Choose the material ramp and outline color before adding detail.
- [ ] Identify the focal silhouette and the detail that must remain readable at native size.

### After drawing
- [ ] Pixel clusters have clear jobs; stray pixels and accidental doubles are removed.
- [ ] Curves and diagonals have deliberate stair steps.
- [ ] External silhouette remains crisp; manual AA is internal and restrained.
- [ ] Shadows, midtones and highlights follow a coherent hue-shifted ramp.
- [ ] No pillow shading, unwanted banding or uncontrolled dithering.
- [ ] Asset reads on both light and dark scene backgrounds.

### After animation
- [ ] Every frame has the same canvas size, anchor and intended pixel density.
- [ ] Loop seam and foot/prop contact are stable.
- [ ] Moving detail has staggered phases and does not shimmer due to fractional transforms.
- [ ] Collision and touch targets remain independent of visual squash/stretch.

### After world integration
- [ ] Tile transitions, corners and edges are correct in every direction.
- [ ] Seeded variation is reproducible and weighted accents are genuinely uncommon.
- [ ] Ground, actor, prop and foreground depth order is intentional.
- [ ] Landmarks, paths and interaction points stay readable from the actual camera.

### Before release
- [ ] Bitmap font and UI panel edges remain crisp at 640×360 and on device.
- [ ] Shader materials load in the GL Compatibility renderer.
- [ ] No default CRT/blur, excessive dithering or full-screen distortion is active.
- [ ] Android touch, safe-area layout, frame pacing and thermal behavior are checked on a physical device.
- [ ] Asset provenance and licenses are recorded in the asset catalog and license notices.

## 8. Godot 4.7 references

- 2D lights and shadows: https://docs.godotengine.org/en/4.7/tutorials/2d/2d_lights_and_shadows.html
- CanvasItem shaders: https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/canvas_item_shader.html
- TileSets and terrain connections: https://docs.godotengine.org/en/4.7/tutorials/2d/using_tilesets.html
- TileMapLayer workflow: https://docs.godotengine.org/en/4.7/tutorials/2d/using_tilemaps.html
- Multiple resolutions and integer scaling: https://docs.godotengine.org/en/4.7/tutorials/rendering/multiple_resolutions.html
- Viewport pixel snapping: https://docs.godotengine.org/en/4.7/classes/class_viewport.html
- Renderer architecture and Compatibility trade-offs: https://docs.godotengine.org/en/4.7/engine_details/architecture/internal_rendering_architecture.html
- GPU optimization and mobile overdraw: https://docs.godotengine.org/en/4.7/tutorials/performance/gpu_optimization.html
- Pixelorama: https://pixelorama.org/
- Kenney CC0 assets: https://kenney.nl/
