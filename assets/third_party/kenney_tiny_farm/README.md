# Kenney Tiny Farm (1.0) — staged source pack

**Author:** Kenney  
**License:** CC0 1.0 (the original license is retained in `LICENSE.txt`)  
**Official source:** https://kenney.nl/assets/tiny-farm  
**Public mirror used for retrieval:** https://github.com/TianyaSKY/SKYCity/tree/main/kenney_tiny-farm

## Included

- `Tilemap/tilemap.png` — atlas with 1 px spacing between 16×16 cells.
- `Tilemap/tilemap_packed.png` — packed atlas variant without inter-cell gaps.
- `Tilesheet.txt` — original layout note (12 columns × 11 rows; 132 cells).
- `LICENSE.txt` — original Kenney license text.

The official Kenney page lists 130 assets; the supplied tilesheet note describes 132 atlas cells. The two atlases are imported instead of duplicating the 132 individual per-tile PNGs.

## Integration status

These files are staged as third-party sources only. No live scene, TileSet, gameplay rule, or existing asset was replaced. Before integration, verify atlas cell IDs and palette in Godot, keep nearest-neighbor filtering, and run the project regression tests.


## Godot atlas resource and preview

The packed atlas is also exposed as `tiny_farm_tileset.tres`, a Godot 4 TileSet with 132 registered atlas cells at 16×16 pixels. It uses the packed 192×176 texture so no inter-cell gap is included in tile coordinates.

Open `scenes/previews/tiny_farm_atlas_preview.tscn` to inspect the source atlas at native pixel scale. This is a standalone preview and is not the game's main scene. The TileSet is staged for integration; existing live world maps and gameplay assets are unchanged.
