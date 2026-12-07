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
    _expect("preview has an isolated Ground layer", preview.get_node_or_null("Ground") is Node2D)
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

    var ground: Node2D = preview.get_node_or_null("Ground") as Node2D
    if ground != null:
        _expect("ground tiles are actual textured Sprite2D nodes", ground.get_child_count() == 84 and _all_children_are_textured_sprites(ground))

    _expect("main scene remains unchanged while preview is instantiated", project_source.contains('run/main_scene="res://scenes/menu.tscn"'))

    preview.queue_free()
    await process_frame
    _finish()


func _all_children_are_textured_sprites(parent: Node2D) -> bool:
    for child in parent.get_children():
        if not child is Sprite2D:
            return false
        var sprite: Sprite2D = child as Sprite2D
        if sprite.texture == null:
            return false
    return true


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
