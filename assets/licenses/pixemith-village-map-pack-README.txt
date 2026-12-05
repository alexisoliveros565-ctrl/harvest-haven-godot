Free Pixel Art Village Map Pack 16x16 (made with pixemith.com)
=============================================================

Everything you need to build a top-down village map: houses, farm, fences,
bridge, market and street props. CC0.

Buildings (buildings/, 3/4 top-down view, transparent PNG)
  house_red 48x48, house_blue 64x56, tavern 80x64, blacksmith 64x56,
  shop 48x48, barn 64x56

Tiles (tileset/village_tileset.png, 8 columns, ids in tileset/tile_index.txt)
  ground: grass x3, grass with flowers, dirt, path, sand, stone, animated water
          (same look as the free Nature Tileset pack, so both packs mix)
  new: cobblestone, wood floor, farmland, sprouts, wheat, cabbage, pumpkin,
       flower bed, hedge, bridge (horizontal / vertical),
       fence: straight, corners, post and gate

Props (props/)
  well, market stalls (red / blue), notice board, cart, bench, barrel, crate,
  haystack, signpost, woodpile, flower pot
  props/nature/: oak, autumn and pine trees, bushes, rocks, stump (from the Nature pack)

Animated (sprites-animated/, GIF + sheet; Godot SpriteFrames and Aseprite JSON)
  lamp_post 16x32 (4-frame glow), chimney_smoke 16x24 (4 frames)

Ready-made map
  tiled/sample_village.tmx   open in Tiled (ground, fences/bridges, buildings & props)
  preview/                   the same map as PNG, 2x PNG and animated GIF

Folders
  godot/              TileSet (village_tileset.tres) + SpriteFrames; put the PNGs next to the .tres
  aseprite-phaser/    Aseprite JSON for the animated sprites (Phaser / PixiJS)
  pixemith-projects/  editable projects: every building has separate walls / roof /
                      doors & windows layers, so recoloring a roof takes seconds.
                      Open them free at https://app.pixemith.com

License: CC0 1.0 (public domain). Use in personal and commercial projects.
Credit is optional but appreciated: "Art by Arslan Eren / Pixemith".

Made with Pixemith (pixemith.com), a free pixel art & sprite animation editor.
