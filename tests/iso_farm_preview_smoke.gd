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
