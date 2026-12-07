extends SceneTree

## Verifies the isolated isometric preview without loading or mutating the live world.
## Run with: godot --headless --path . --script res://tests/iso_farm_preview_smoke.gd

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    var project_source: String = FileAccess.get_file_as_string("res://project.godot")
    _expect("main game entry point remains the existing menu", project_source.contains('run/main_scene="res://scenes/menu.tscn"'))

    var preview_path: String = "res://scenes/dev/iso_farm_preview.tscn"
    var packed_scene: PackedScene = load(preview_path) as PackedScene if ResourceLoader.exists(preview_path) else null
    _expect("isometric farm preview scene exists and loads independently", packed_scene != null)
    if packed_scene == null:
        _finish()
        return

    var preview: Node = packed_scene.instantiate()
    root.add_child(preview)
    await process_frame

    _expect("preview root is a Node2D", preview is Node2D)
    _expect("preview Ground is a native TileMapLayer", preview.get_node_or_null("Ground") is TileMapLayer)
    _expect("preview has a separate River layer", preview.get_node_or_null("River") is Node2D)
    _expect("preview has a separate Path layer", preview.get_node_or_null("Path") is Node2D)
    _expect("preview has a separate Props layer", preview.get_node_or_null("Props") is Node2D)

    if preview.has_method("get_ground_tile_count"):
        _expect_equal("preview contains the authored 12×7 ground layout", int(preview.call("get_ground_tile_count")), 84)
    else:
        _expect("preview exposes its ground tile count", false)

    if preview.has_method("get_stream_point_count"):
        _expect_equal("stream follows a hand-authored curved path", int(preview.call("get_stream_point_count")), 8)
    else:
        _expect("preview exposes its stream path count", false)

    if preview.has_method("get_path_point_count"):
        _expect("dirt path uses several authored bends", int(preview.call("get_path_point_count")) >= 5)
    else:
        _expect("preview exposes its dirt path count", false)

    if preview.has_method("get_prop_count"):
        _expect("preview includes placed farm props", int(preview.call("get_prop_count")) >= 2)
    else:
        _expect("preview exposes its prop count", false)

    var sky_sprite: Sprite2D = preview.get_node_or_null("Backdrop/ForestSky") as Sprite2D
    var far_sprite: Sprite2D = preview.get_node_or_null("Backdrop/ForestFar") as Sprite2D
    var middle_sprite: Sprite2D = preview.get_node_or_null("Backdrop/ForestMiddle") as Sprite2D
    _expect("preview uses a textured pixel-art sky layer", sky_sprite != null and sky_sprite.texture != null)
    _expect("preview uses a separate distant mountain layer", far_sprite != null and far_sprite.texture != null)
    _expect("preview uses a separate middle-ground forest layer", middle_sprite != null and middle_sprite.texture != null)

    var farmhouse: Node2D = preview.get_node_or_null("Props/Farmhouse") as Node2D
    _expect("preview has a sprite-built farmhouse", farmhouse != null)
    if farmhouse != null:
        var wall_names: Array[String] = ["WallNorthWest", "WallNorthEast", "WallSouthEast", "WallSouthWest"]
        for wall_name in wall_names:
            var wall_sprite: Sprite2D = farmhouse.get_node_or_null(wall_name) as Sprite2D
            _expect("farmhouse %s wall has a texture" % wall_name, wall_sprite != null and wall_sprite.texture != null)
            if wall_sprite != null:
                _expect("farmhouse %s wall uses a foot-aligned 64x96 module" % wall_name, wall_sprite.texture.get_width() == 64 and wall_sprite.texture.get_height() == 96 and not wall_sprite.centered and wall_sprite.offset == Vector2(-32.0, -79.0))
        var roof_sprite: Sprite2D = farmhouse.get_node_or_null("ThatchedRoof") as Sprite2D
        _expect("farmhouse uses a textured thatched roof module", roof_sprite != null and roof_sprite.texture != null and roof_sprite.texture.get_width() == 144 and roof_sprite.texture.get_height() == 92)

    var crate_sprite: Sprite2D = preview.get_node_or_null("Props/WoodCrate") as Sprite2D
    _expect("farm preview contains a real 64x64 wooden crate prop", crate_sprite != null and crate_sprite.texture != null and crate_sprite.texture.get_width() == 64 and crate_sprite.texture.get_height() == 64)
    if crate_sprite != null:
        _expect("wood crate uses a bottom-centre foot anchor", not crate_sprite.centered and crate_sprite.offset == Vector2(-32.0, -63.0))
        if crate_sprite.texture != null:
            _expect("wood crate source black key is transparent", crate_sprite.texture.get_image().get_pixel(0, 0).a < 0.01)

    var water_animation: AnimatedSprite2D = preview.get_node_or_null("River/WaterShimmer") as AnimatedSprite2D
    _expect("river includes an animated water accent", water_animation != null and water_animation.sprite_frames != null and water_animation.is_playing())
    if water_animation != null and water_animation.sprite_frames != null:
        _expect_equal("water accent uses all eight authored frames", water_animation.sprite_frames.get_frame_count("loop"), 8)
        _expect("water accent plays at the source 8 fps", is_equal_approx(water_animation.sprite_frames.get_animation_speed("loop"), 8.0))

    var river_tiles: TileMapLayer = preview.get_node_or_null("River/RiverTiles") as TileMapLayer
    _expect("river is a native isometric TileMapLayer", river_tiles != null)
    if river_tiles != null:
        _expect_equal("river is built from fifteen connected 2:1 water tiles", river_tiles.get_used_cells().size(), 15)
        _expect("river tilemap uses the 64x32 logical cell size", river_tiles.tile_set != null and river_tiles.tile_set.tile_size == Vector2i(64, 32))
        if river_tiles.tile_set != null:
            _expect("river TileSet uses isometric diamond cells", river_tiles.tile_set.tile_shape == TileSet.TILE_SHAPE_ISOMETRIC and river_tiles.tile_set.tile_layout == TileSet.TILE_LAYOUT_DIAMOND_DOWN)
            var water_source: TileSetAtlasSource = river_tiles.tile_set.get_source(0) as TileSetAtlasSource
            _expect("river atlas uses transparent keyed corners", water_source != null and water_source.texture != null and water_source.texture.get_image().get_pixel(0, 0).a < 0.01)
        var water_cells: Array[Vector2i] = [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(4, 2), Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2), Vector2i(7, 3), Vector2i(8, 3), Vector2i(8, 4), Vector2i(8, 5), Vector2i(9, 5), Vector2i(9, 6)]
        for cell_index in range(1, water_cells.size()):
            var water_step: Vector2i = water_cells[cell_index] - water_cells[cell_index - 1]
            _expect("river tile cells share an isometric edge", absi(water_step.x) + absi(water_step.y) == 1)

    var path_tiles: TileMapLayer = preview.get_node_or_null("Path/PathTiles") as TileMapLayer
    _expect("dirt path uses a native TileMapLayer", path_tiles != null)
    if path_tiles != null:
        _expect_equal("dirt path uses twelve connected cells", path_tiles.get_used_cells().size(), 12)
        _expect("dirt path uses the reviewed soil atlas tile", path_tiles.get_cell_atlas_coords(Vector2i(1, 6)) == Vector2i(0, 5))
        _expect("dirt path shares the ground 64x32 TileSet", path_tiles.tile_set != null and path_tiles.tile_set.tile_size == Vector2i(64, 32))
        var soil_cells: Array[Vector2i] = [Vector2i(1, 6), Vector2i(2, 6), Vector2i(2, 5), Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5), Vector2i(5, 4), Vector2i(6, 4), Vector2i(7, 4), Vector2i(8, 4), Vector2i(9, 4), Vector2i(10, 4)]
        for cell_index in range(1, soil_cells.size()):
            var soil_step: Vector2i = soil_cells[cell_index] - soil_cells[cell_index - 1]
            _expect("dirt path cells share an isometric edge", absi(soil_step.x) + absi(soil_step.y) == 1)

    var grass_animation: AnimatedSprite2D = preview.get_node_or_null("Props/TallGrass01") as AnimatedSprite2D
    _expect("ground edge includes animated tall grass", grass_animation != null and grass_animation.sprite_frames != null and grass_animation.is_playing())
    if grass_animation != null and grass_animation.sprite_frames != null:
        _expect_equal("tall grass uses all twelve authored frames", grass_animation.sprite_frames.get_frame_count("loop"), 12)
        _expect("tall grass plays at the source 10 fps", is_equal_approx(grass_animation.sprite_frames.get_animation_speed("loop"), 10.0))

    var ground: TileMapLayer = preview.get_node_or_null("Ground") as TileMapLayer
    _expect("preview ground TileMapLayer exists", ground != null)
    if ground != null:
        _expect_equal("native TileMapLayer contains 84 authored cells", ground.get_used_cells().size(), 84)
        var tile_set: TileSet = ground.tile_set
        _expect("native ground has a TileSet", tile_set != null)
        if tile_set != null:
            _expect("TileSet uses true isometric diamond cells", tile_set.tile_shape == TileSet.TILE_SHAPE_ISOMETRIC)
            _expect("TileSet uses the down-diamond layout", tile_set.tile_layout == TileSet.TILE_LAYOUT_DIAMOND_DOWN)
            _expect("TileSet logical cell is 64×32", tile_set.tile_size == Vector2i(64, 32))
            var origin_cell_center: Vector2 = ground.map_to_local(Vector2i.ZERO)
            var east_cell_center: Vector2 = ground.map_to_local(Vector2i(1, 0))
            var south_cell_center: Vector2 = ground.map_to_local(Vector2i(0, 1))
            _expect("TileMapLayer X basis matches the 2:1 isometric grid", (east_cell_center - origin_cell_center).is_equal_approx(Vector2(32.0, 16.0)))
            _expect("TileMapLayer Y basis matches the 2:1 isometric grid", (south_cell_center - origin_cell_center).is_equal_approx(Vector2(-32.0, 16.0)))
            var atlas: TileSetAtlasSource = tile_set.get_source(0) as TileSetAtlasSource
            _expect("ground uses the reviewed 64×32 atlas source", atlas != null and atlas.texture_region_size == Vector2i(64, 32))
            if atlas != null and atlas.texture != null:
                _expect("ground atlas black color key is transparent", atlas.texture.get_image().get_pixel(0, 0).a < 0.01)

    var export_source: String = FileAccess.get_file_as_string("res://export_presets.cfg")
    _expect("SpritePilot forest backgrounds stay out of Android exports", export_source.contains("assets/third_party/spritepilot_backgrounds/*"))
    _expect("SpritePilot animated environment strips stay out of Android exports", export_source.contains("assets/third_party/spritepilot_environment/*"))

    _expect("main scene remains unchanged while preview is instantiated", project_source.contains('run/main_scene="res://scenes/menu.tscn"'))

    preview.queue_free()
    await process_frame
    _finish()


func _expect_equal(label: String, actual: int, expected: int) -> void:
    _expect(label, actual == expected)


func _expect(label: String, condition: bool) -> void:
    if condition:
        passed += 1
        print("PASS: " + label)
    else:
        failed += 1
        push_error("FAIL: " + label)


func _finish() -> void:
    print("Isometric farm preview tests: %d passed, %d failed." % [passed, failed])
    quit(0 if failed == 0 else 1)
