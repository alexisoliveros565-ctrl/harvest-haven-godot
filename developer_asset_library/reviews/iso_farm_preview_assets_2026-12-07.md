# Isometric Preview Asset Review — 2026-12-07

This review applies only to `scenes/dev/iso_farm_preview.tscn`. It does not approve an isometric migration of the live top-down farm. The original source archives and original license files remain in this private developer-only gallery.

## Promoted subset

| Source | Preview files | Source geometry / processing |
|---|---|---|
| Screaming Brain Studios — Overworld Pack | `terrain1_flat_64x32.png`, `river_water_64x32.png` | 64×32 logical diamonds. Water sheet was reduced 2× with nearest-neighbour filtering; its Tiled source sheet declares magenta transparency. The ground atlas uses its own explicit `trans="000000"` key, removed to alpha. |
| Screaming Brain Studios — Wall Pack | `wall_se_plain.png`, `wall_sw_plain.png`, `wall_se_window.png` | 64×96 wall pieces. The wall pack uses magenta backgrounds; only `#FF00FF` was removed. Measured Sprite2D bottom-edge-centre offset: `(-32,-79)`. |
| Screaming Brain Studios — Town Pack | `thatched_roof_144x92.png` | One roof tile at 144×92. The source pack uses teal backgrounds; only `#008080` was removed. Building atlases were not imported. |
| Screaming Brain Studios — Object Pack | `wood_crate_64x64.png` | One 64×64 wood crate. Its bundled `Boxes/Tiled Tsx/Crates - Wood 64x64.tsx` explicitly declares `trans="000000"`; only pure black was removed. |
| SpritePilot — Forest Backgrounds | `forest_sky.png`, `forest_far.png`, `forest_middle.png` | Three 384×216 layers from the forest scene. Preview scales them to 640×360 using nearest filtering; all layers retain original proportions. |
| SpritePilot — Environment | `water_32px_strip8.png`, `tall_grass_32px_strip12.png` | 32×32 frames. Water: 8 frames at 8 fps. Tall grass: 12 frames at 10 fps. Animated loops and frame timings are preserved. |

All sources are CC0/Public Domain according to their official source pages and/or bundled license files. Source archives have been retained; runtime contains only this reviewed subset.

## Rejected or deferred

- The separate Temple Kit was rejected for the first farm cottage because its sandy masonry palette and temple proportions do not fit the warm rural cabin.
- The Town Pack building atlases were inspected but deferred; the modular set is larger and more urban than this single cottage. Only its roof module is used.
- The forest-ground atlas was not used as a tree sprite: its cells are ground-texture diamonds, not complete trees. Polygon trees and the rock/bridge remain preview placeholders pending a consistent sprite source.
- No furniture set was promoted in this pass. Interior layout is a separate preview step.

## Layout checks

- Ground: 12×7 = 84 authored 64×32 isometric cells.
- River: 15 edge-adjacent water cells with one bridge crossing.
- Dirt road: 12 edge-adjacent soil cells.
- Farmhouse: four 64×96 wall modules with measured bottom-edge anchors and one 144×92 roof.
- Animation: water 8×8 fps; tall grass 12×10 fps.
- The preview stays separate from the live top-down world. All developer preview scenes/scripts and the newly promoted preview-only resource folders are excluded from Android export.
