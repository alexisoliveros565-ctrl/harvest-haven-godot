# External asset intake and migration

## Target

Harvest Haven is a top-down 16×16 pixel farming and exploration RPG. External art and audio should replace placeholder families gradually while preserving the project's warm natural palette, readable silhouettes, clean pixel edges and Android performance.

The canonical source and rights status is `assets/ASSET_CATALOG.json`. License notes are in `assets/LICENSES.md`.

## Hard intake gates

1. **Rights:** CC0 1.0/public domain is preferred. Any other open license must be explicitly named and its conditions recorded. A “free for personal/commercial games” sentence is not enough to call something open source.
2. **Exact contents:** free samplers and paid packs must be kept separate. Never include or describe paid-only files as part of a free download.
3. **Visual fit:** top-down viewpoint, target 16px tile scale, palette, outlines, transparent backgrounds and frame layout must be inspected before scene use.
4. **Technical fit:** use nearest filtering, no mipmaps for pixel sprites, lossless import, integer-aligned transforms and atlas/frame metadata. Large textures should be atlased and loaded only where needed.
5. **Attribution:** retain source/author and the original README/license even for CC0 packs. Courtesy credits are optional but useful.
6. **Testing:** run import checks and gameplay/UI smoke tests after each family is added. No scene should depend on an unreviewed file.

## Import states

- `source_verified_pending_download`: source page and rights verified; no files are in the repository yet.
- `review_after_download`: archive received but dimensions, palette, frames, transparency or slicing need inspection.
- `imported_and_licensed`: files are in the repository, source and license are recorded, and tests pass.
- `blocked`: license or compatibility is insufficient; do not import.

Do not move a source to `imported_and_licensed` merely because its itch.io page was opened.

## Recommended repository layout

```
assets/
  third_party/
    farm_friends/
    cozy_farm/
    bakery_interior/
    forest_grove/
  audio/
    bgm/
      soft_rooms/
    sfx/
      pocket_blips/
  licenses/
    <author>-<pack>-README.txt
```

Keep original archives or source READMEs only where the license permits; otherwise retain the extracted game files plus source URL and required attribution.

## Integration order

1. Farm animals and crop growth sprites.
2. Interior/furniture props for the farmhouse and village buildings.
3. Farm tool sprites and item/inventory icons.
4. Forest ground tiles and nature props.
5. Background music and the selected UI/pickup sound effects.

Each family should first be imported into an isolated folder and previewed in a small test scene. Compare sprite height, foot anchor, direction rows, frame timing, tile edges and palette before changing any live scene. Replace art family by family, not all at once.

## Audio integration rules

The existing `AudioManager` remains the single routing point for SFX and music. Keep the four-channel SFX player pool and music fade behavior. OGG loops should remain loopable and should be loaded only after files are present. Start with title/menu, day, night, village/shop and cave mappings; do not wire unused sound groups.

## Mobile performance rules

- Prefer OGG for long music loops and short selected OGG SFX.
- Do not load hundreds of sound files into active scenes.
- Avoid duplicate high-resolution sheets; keep source PNGs near their native pixel scale.
- Check APK size and memory after each import batch.
- Do not keep unused paid-pack preview art or web thumbnails in the game project.

## Current migration note

Several project assets are original procedural/placeholder artwork and PCM-generated tones. They remain as fallbacks only while replacement files are pending. The project is **not yet fully migrated** to external assets. See the states in `assets/ASSET_CATALOG.json` and `assets/LICENSES.md`.

## UI and GUI asset intake

The project already has an imported Pixemith CC0 wood/parchment Theme and bitmap font. Keep it as the working fallback. Kenney's Pixel UI Pack is recorded as a CC0 candidate in `assets/ASSET_CATALOG.json`, but its archive is pending download and inspection. Do not reference it from gameplay until it is imported and tested.

For a candidate UI pack:

1. Inspect the actual archive's license/README and confirm that the downloaded files match the official source page.
2. Preview panels, buttons, icons and widgets at native pixel scale next to the player and world palette.
3. Verify transparent edges, atlas dimensions, per-sprite margins and nine-slice borders.
4. Pick a coherent subset; do not combine competing panel styles on one screen.
5. Convert selected sprites into reusable Godot Theme StyleBoxTexture/icon items and shared UI components. Use Containers for internal layout and anchors for screen-level placement.
6. Keep the prior Theme as a fallback until import, modal/touch regression tests and physical Android checks pass.

Only CC0/public-domain or a clearly documented open license is accepted. For CC-BY, ship the required creator/title/license/source/change notice; pause integration for licenses whose share-alike or distribution conditions are unclear.

