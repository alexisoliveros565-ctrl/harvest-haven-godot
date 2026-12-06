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
