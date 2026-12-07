extends SceneTree

## Regression contract for the true 2:1 isometric coordinate transform.
## Run with: godot --headless --path . --script res://tests/isometric_grid_smoke.gd

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    var script_path := "res://scripts/world/iso_grid_2d.gd"
    var grid_script := load(script_path) as Script if ResourceLoader.exists(script_path) else null
    _expect("shared isometric grid helper exists and loads", grid_script != null)
    if grid_script == null:
        _finish()
        return

    var grid := grid_script.new() as RefCounted
    _expect("grid helper can be instantiated", grid != null)
    if grid == null:
        _finish()
        return

    _expect_vector("logical tile size is a 2:1 64×32 diamond", grid.call("get_tile_size"), Vector2(64.0, 32.0))
    _expect_vector("origin cell maps to the origin", grid.call("cell_to_local", Vector2i.ZERO), Vector2.ZERO)
    _expect_vector("positive X cell advances down-right", grid.call("cell_to_local", Vector2i(1, 0)), Vector2(32.0, 16.0))
    _expect_vector("positive Y cell advances down-left", grid.call("cell_to_local", Vector2i(0, 1)), Vector2(-32.0, 16.0))
    _expect_vector("diagonal cell advances vertically", grid.call("cell_to_local", Vector2i(1, 1)), Vector2(0.0, 32.0))
    _expect_vector("negative cell coordinates retain the same basis", grid.call("cell_to_local", Vector2i(-2, 3)), Vector2(-160.0, 16.0))

    var cells: Array[Vector2i] = [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(-2, 3), Vector2i(7, -5)]
    for cell in cells:
        var local: Vector2 = grid.call("cell_to_local", cell)
        _expect("cell/local conversion round-trips %s" % [cell], grid.call("local_to_cell", local) == cell)

    _expect_vector("grid east vector maps to screen down-right", grid.call("grid_vector_to_local", Vector2.RIGHT), Vector2(32.0, 16.0))
    _expect_vector("grid south vector maps to screen down-left", grid.call("grid_vector_to_local", Vector2.DOWN), Vector2(-32.0, 16.0))
    _expect_vector("screen vector transform is the inverse", grid.call("local_vector_to_grid", Vector2(32.0, 16.0)), Vector2.RIGHT)
    _expect_vector("direction vector inverse works for diagonal movement", grid.call("local_vector_to_grid", grid.call("grid_vector_to_local", Vector2(1.0, -1.0))), Vector2(1.0, -1.0))
    _expect("screen-direction mapping helper exists", grid.has_method("screen_direction_to_cell_delta"))
    if grid.has_method("screen_direction_to_cell_delta"):
        _expect("screen right maps to the rising-right diamond edge", grid.call("screen_direction_to_cell_delta", Vector2.RIGHT, 1) == Vector2i(1, -1))
        _expect("screen left maps to the rising-left diamond edge", grid.call("screen_direction_to_cell_delta", Vector2.LEFT, 1) == Vector2i(-1, 1))
        _expect("screen up maps to the rear diamond corner", grid.call("screen_direction_to_cell_delta", Vector2.UP, 1) == Vector2i(-1, -1))
        _expect("screen down maps to the front diamond corner", grid.call("screen_direction_to_cell_delta", Vector2.DOWN, 1) == Vector2i(1, 1))
        _expect("interaction range scales in grid cells", grid.call("screen_direction_to_cell_delta", Vector2.RIGHT, 3) == Vector2i(3, -3))


    var cell := Vector2i(3, -1)
    var base_anchor: Vector2 = grid.call("cell_foot_anchor", cell, 0.0)
    var raised_anchor: Vector2 = grid.call("cell_foot_anchor", cell, 12.0)
    _expect_vector("foot anchor starts at cell ground contact", base_anchor, grid.call("cell_to_local", cell))
    _expect_vector("elevation moves the art anchor upward without changing the cell", raised_anchor, base_anchor + Vector2(0.0, -12.0))

    _finish()


func _expect_vector(label: String, actual: Variant, expected: Vector2) -> void:
    _expect(label, actual is Vector2 and (actual as Vector2).is_equal_approx(expected))


func _expect(label: String, condition: bool) -> void:
    if condition:
        passed += 1
        print("PASS: " + label)
    else:
        failed += 1
        push_error("FAIL: " + label)


func _finish() -> void:
    print("Harvest Haven isometric grid tests: %d passed, %d failed." % [passed, failed])
    quit(0 if failed == 0 else 1)
