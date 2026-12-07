# Third-party asset licenses

This file records the sources and licenses for imported and approved third-party assets. The machine-readable queue lives in `assets/ASSET_CATALOG.json`.

## Pixemith — top-down RPG characters, village map pack, and nature tileset
- Author: Arslan Eren (Pixemith)
- License: CC0 1.0 Universal (public-domain dedication)
- Source pages:
  - https://arslaneren-dev.itch.io/free-top-down-rpg-characters
  - https://arslaneren-dev.itch.io/free-pixel-art-village-map-pack-16x16
  - https://arslaneren-dev.itch.io/free-pixel-art-nature-tileset-16x16
- Attribution is not required by CC0; creator credit is retained here as a courtesy.

Imported PNGs are sourced from the project's supplied Pixemith archives.

## Pixemith — free animated pixel art props 16×16
- Author: Arslan Eren (Pixemith)
- License: CC0 1.0 Universal
- Source: https://arslaneren-dev.itch.io/free-animated-pixel-art-props-16x16
- Imported into Harvest Haven: torch and campfire 16×16 sprite sheets and Godot 4 SpriteFrames resources.
- Attribution is optional under CC0; creator credit is retained here as a courtesy.

## Pixemith — Free Pixel UI Pack
- Author: Arslan Eren (Pixemith)
- License: CC0 1.0 Universal
- Source: https://arslaneren-dev.itch.io/free-pixel-ui-pack
- Imported subset: Godot 4 wood and parchment Theme resources, referenced PNG textures, and the regular bitmap font.
- Full source license is included in `pixemith_ui/LICENSE.txt`.

## Pixemith — Free Pixel Art Village Map Pack 16x16
- Author: Arslan Eren (Pixemith)
- License: CC0 1.0 (public-domain dedication)
- Source: https://arslaneren-dev.itch.io/free-pixel-art-village-map-pack-16x16
- Imported subset: alternate houses, barn, blacksmith, tavern, village props, lamp-post and chimney-smoke animation sheets.
- Original pack README is retained at `assets/licenses/pixemith-village-map-pack-README.txt`.
- Credit is optional under CC0; creator attribution is retained here as a courtesy.

## Approved CC0 sources queued for import (not yet in the game)
These source pages and license statements have been checked. Their archives are **not yet imported**, so they must not be described as active game assets until the binary files are committed and their in-engine integration is tested.

### VeniceMenaceBakingCo — Farm Friends Top-Down Pack, Free Sampler
- License: CC0; free sampler only.
- Source: https://venicemenacebakingco.itch.io/farm-friends-topdown-pack-free-sampler
- Verified sampler contents: 14 pasture/path/yard tiles, sheep, goat, wheat in four growth stages, and a two-frame idle fox farmhand.
- The full pack is paid; none of its extra content is included in the free sampler.
- The listing describes white-background PNG props and a loose tile arrangement; inspect and slice the actual archive before importing.

### VeniceMenaceBakingCo — Cozy Farm Top-Down Pack, Free Sampler
- License: CC0; free sampler only.
- Source: https://venicemenacebakingco.itch.io/cozy-farm-topdown-pack-free-sampler
- Verified sampler contents: 16 farm tiles, static chicken/pig/cow sprites, and a fox farmer NPC.
- The complete pack is paid. The free sampler does not include the complete crop and prop sheets.

### VeniceMenaceBakingCo — Bakery Cozy Interior Top-Down Pack, Free Sampler
- License: CC0; free sampler only.
- Source: https://venicemenacebakingco.itch.io/bakery-cozy-interior-topdown-pack-free-sampler
- Verified sampler contents: selected bakery interior tiles, a fox baker NPC, and a selection of bakery props.
- The complete interior tileset, all props and wide scene are paid.

### VeniceMenaceBakingCo — Forest Grove Top-Down Pack, Free Sampler
- License: CC0; free sampler only.
- Source: https://venicemenacebakingco.itch.io/forest-grove-topdown-pack-free-sampler
- Verified sampler contents: selected large top-down forest ground tiles, fox ranger NPC and nature props.
- The complete six-tile ground set, all nature props and wide scene are paid.

### sheetwise — Soft Rooms BGM Loops
- License: CC0 1.0 (public-domain dedication).
- Source: https://sheetwise.itch.io/soft-rooms-bgm-loops
- Verified contents: eight seamless 8-bar loops in OGG Vorbis and WAV, 44.1 kHz stereo.
- Intended use includes title/menu, exploration, night, shop, village and cave scenes.
- Archive not yet imported. Courtesy credit: “Music: Soft Rooms BGM Loops by Sheetwise Studio”.

### sheetwise — Pocket Blips SFX
- License: CC0 1.0 (public-domain dedication).
- Source: https://sheetwise.itch.io/pocket-blips-sfx
- Verified contents: 100 short effects in OGG Vorbis and WAV, including UI, notification, pickup and transition groups.
- Import only the small subset useful to Harvest Haven; unrelated sound categories are not part of the game's active design.
- Archive not yet imported. Courtesy credit: “Sound effects: Pocket Blips by Sheetwise Studio”.

## Harvest Haven original pixel artwork
- Village resident sprites (eight roles, four directional walk cycles and one profession/work row each) and cottage variants are generated by the project world script specifically for Harvest Haven.
- License: original project artwork; no third-party asset license applies.
- These are legacy assets scheduled for gradual replacement where compatible third-party packs are available. Keep a working fallback until each replacement passes tests.

## Licensing rule
- Prefer CC0 1.0 or an explicitly stated public-domain dedication.
- Never label a pack “open source” when the page only grants personal/commercial game use without an identified open license.
- Keep the source URL, author, exact license, downloaded archive name and original README/license in the repository for every imported pack.
- A free sampler does not grant access to the full paid pack; only use files present in the sampler download.


## Kenney — Tiny Farm (1.0)
- Author: Kenney (kenney.nl)
- License: Creative Commons Zero 1.0 (CC0); attribution is optional.
- Official source: https://kenney.nl/assets/tiny-farm
- Public source mirror used to retrieve the original files: https://github.com/TianyaSKY/SKYCity/tree/main/kenney_tiny-farm
- Original license text is retained at `assets/third_party/kenney_tiny_farm/LICENSE.txt`.
- Imported files: the two original tile atlas PNG variants and the original `Tilesheet.txt` layout note. The atlas contains 132 cells at 16×16 px; the spaced sheet uses 1 px gaps. The original pack page lists 130 assets.
- Staging only: the new atlas files are not yet referenced by gameplay scenes or TileSet resources. Existing live artwork remains unchanged pending in-engine integration tests.


## Kenney — Interface Sounds (1.0)
- Author: Kenney (kenney.nl)
- License: Creative Commons Zero 1.0 (CC0); attribution is optional.
- Official source: https://kenney.nl/assets/interface-sounds
- Godot-ready public mirror used for WAV exports: https://github.com/Calinou/kenney-interface-sounds
- Original license text is retained at `assets/third_party/kenney_interface_sounds/LICENSE.txt`.
- Imported subset: eight curated interface cues. The upstream pack contains 100 sounds; only these eight files are included here.
- The mirror converted the original OGG files to WAV and describes the conversion as lossless. Imported files were checked as RIFF/WAVE, 44.1 kHz, 16-bit PCM.

### Kenney — Pixel UI Pack (pending download and inspection)
- Author: Kenney.
- License: Creative Commons Zero 1.0 (CC0), as listed on the official asset page.
- Official source: https://kenney.nl/assets/pixel-ui-pack
- The page lists 750+ files. The archive has not yet been downloaded or reviewed, so no pack files are shipped in the game yet.
- Before integration, inspect the actual archive and license, native pixel scale, alpha edges, palette and any 9-slice margins. Select only components that fit Harvest Haven's existing warm wood/parchment style.
- Planned use: candidate panels, buttons and interface widgets. Keep the imported Pixemith theme as the working fallback until the replacement passes visual, regression and Android touch QA.



## Google Fonts — Pixelify Sans
- Designer: Stefie Justprince; copyright: The Pixelify Sans Project Authors.
- License: SIL Open Font License 1.1 (OFL). The font may be bundled with the game under the OFL terms; it may not be sold by itself.
- Source: https://github.com/google/fonts/tree/main/ofl/pixelifysans
- Source metadata: ofl/pixelifysans/METADATA.pb in Google Fonts; variable wght axis 400–700.
- Imported file: assets/fonts/PixelifySans[wght].ttf (79,160 bytes).
- Full license text is shipped at assets/licenses/PixelifySans-OFL.txt.
- Use in Harvest Haven: shared default font for menu, HUD, dialogue and panels; title/section labels use a semibold weight variation. Verify actual device rendering before considering the typography pass final.


## Screaming Brain Studios — Isometric Overworld preview subset
- Author: Screaming Brain Studios
- License: CC0 / Public Domain (original `License.txt` retained at `assets/licenses/ScreamingBrainStudios-Overworld-License.txt`).
- Source: https://screamingbrainstudios.itch.io/iso-overworld-pack
- Imported preview subset: `Overworld - Small/Flat/Overworld - Terrain 1 - Flat 128x64.png`, reduced 2× with nearest-neighbour filtering to a 192×192 atlas containing eighteen 64×32 tiles.
- The bundled `Overworld - Terrain 1 - Flat 128x64.tsx` declares `trans="000000"`; the reduced runtime atlas removes only pure black to alpha.
- Used only in `scenes/dev/iso_farm_preview.tscn`; preview resources are excluded from Android exports and are not part of the live farm yet.

## Screaming Brain Studios — Isometric Wall Pack preview subset
- Author: Screaming Brain Studios.
- License: CC0 1.0 Universal (Public Domain dedication), as stated on the official source page; the source archive's `License.txt` is retained at `assets/licenses/ScreamingBrainStudios-Wall-License.txt`.
- Source: https://screamingbrainstudios.itch.io/isowallpack
- Imported preview subset: three flat wood-wall modules at 64×96 pixels. The pack states that its wall sheets use magenta backgrounds; only the exact #FF00FF color was keyed to alpha.
- Used only by `scenes/dev/iso_farm_preview.tscn`; not part of the live world and excluded from Android export.

## Screaming Brain Studios — Isometric Town Pack roof preview subset
- Author: Screaming Brain Studios.
- License: CC0 1.0 Universal; the source archive's `License.txt` is retained at `assets/licenses/ScreamingBrainStudios-Town-License.txt`.
- Source: https://screamingbrainstudios.itch.io/iso-town-pack
- Imported preview subset: one 144×92 roof tile. The pack states that its PNG sheets use teal backgrounds; only the exact #008080 color was keyed to alpha.
- The building atlases were inspected but not promoted into this first cottage preview.

## Screaming Brain Studios — Isometric Object Pack crate preview subset
- Author: Screaming Brain Studios.
- License: CC0 1.0 Universal, as stated on the official source page: https://screamingbrainstudios.itch.io/isometric-object-pack
- Imported preview subset: one 64×64 wood crate from `Crates - Wood 64x64.png`. The bundled `Boxes/Tiled Tsx/Crates - Wood 64x64.tsx` declares `trans="000000"`; only pure black was keyed to alpha. The source archive remains in `developer_asset_library/downloads/object.zip`.
- Used only by the isolated developer preview and excluded from Android export.

## SpritePilot — Forest parallax background preview subset
- Author: SpritePilot.
- License: CC0 1.0; full source license retained at `assets/licenses/SpritePilot-Backgrounds-CC0.txt`.
- Source: https://spritepilot.com/free-game-assets/backgrounds
- Imported subset: forest sky, far and middle layers, each 384×216 pixels. They are scaled to the preview viewport with nearest-neighbour filtering.
- Preview only; not used by any live game scene and excluded from Android export.

## SpritePilot — Environment animation preview subset
- Author: SpritePilot.
- License: CC0 1.0; full source license retained at `assets/licenses/SpritePilot-Environment-CC0.txt`.
- Source: https://spritepilot.com/free-game-assets/environment
- Imported subset: 32×32 water strip (8 frames at 8 fps) and 32×32 tall-grass strip (12 frames at 10 fps). Source timing and looping are preserved.
- Preview only; not used by any live game scene and excluded from Android export.
