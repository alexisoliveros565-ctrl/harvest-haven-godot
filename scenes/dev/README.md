# Isometric farm preview (developer-only)

Open `scenes/dev/iso_farm_preview.tscn` in Godot and run it with **F6**. This is a separate visual composition test and is not connected to the menu, save data, or existing playable farm.

The preview uses an 84-cell native 64×32 isometric TileMapLayer, a hand-drawn curved stream, a shaped dirt path, one bridge, and a small set of fixed props. The selected ground atlas is a two-times nearest-neighbour reduction of Screaming Brain Studios’ 128×64 flat isometric ground source.

The preview scene, script, and temporary atlas are excluded from Android export. Once the visual design is approved, selected pieces can be integrated one region at a time with their own collision and interaction tests.
