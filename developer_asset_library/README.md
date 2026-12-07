# Harvest Haven — developer asset gallery

This folder is for the development team only. It is not a game feature and must never be referenced by runtime scenes or scripts.

`.gdignore` tells Godot to skip importing this folder. Source archives, previews and licensing documents therefore stay out of the game's imported resources and Android export.

## Folder layout

- `downloads/` — original source archives, kept unchanged when the source license allows redistribution.
- `previews/` — contact sheets, screenshots and inspection notes.
- `licenses/` — copied license texts, README files and per-archive provenance.
- `approved/` — selected assets approved for possible migration into `res://assets/`.
- `rejected/` — inspected material that does not fit the game or cannot be used under its terms.
- `catalog.json` — source URLs, creator, exact license, source dimensions, categories, AI disclosure, and review/download state.

## Intake checklist

1. Read the original listing and the license included in the download. Resolve any conflict before use.
2. Preserve the original archive, README and license where redistribution is allowed.
3. Record tile projection, grid size, sprite dimensions, pivots/foot anchors, animation frame timing and texture filtering.
4. Make a contact sheet at native scale and at the intended in-game scale; check palette, outlines, pixel density and readability.
5. Inspect the asset in an isolated Godot preview scene before wiring it into a live region.
6. Move only the selected approved files into the runtime `res://assets/` tree and update `assets/ASSET_CATALOG.json` and `assets/LICENSES.md`.

A pack appearing in `catalog.json` means it is a candidate, not downloaded or approved. The catalog's `download_state` must be updated only after the archive is actually retrieved and inspected.

## Large source archives

Archives larger than the repository upload limit are stored as numbered `.partNNN` files in `downloads/`. Their original size, full SHA-256 and per-part hashes are listed in `archive_parts.json`. Reconstruct and verify them from the repository root with:

```bash
python developer_asset_library/tools/reassemble_archives.py --all
```

The reconstructed ZIPs are written to `developer_asset_library/reassembled/`. The utility verifies every part hash, the full original hash, and ZIP CRC before declaring success.
