class_name IsoGrid2D
extends RefCounted

## Shared 2:1 isometric grid transform for world placement and touch targeting.
## Logical tile: 64×32 pixels. It is a 2× nearest-neighbour reduction of the selected 128×64 isometric source tiles.

const TILE_SIZE: Vector2 = Vector2(64.0, 32.0)
const HALF_TILE_WIDTH: float = 32.0
const HALF_TILE_HEIGHT: float = 16.0


func get_tile_size() -> Vector2:
    return TILE_SIZE


func cell_to_local(cell: Vector2i) -> Vector2:
    return Vector2(
        float(cell.x - cell.y) * HALF_TILE_WIDTH,
        float(cell.x + cell.y) * HALF_TILE_HEIGHT
    )


func local_to_cell(local_position: Vector2) -> Vector2i:
    var grid_x: float = (
        local_position.x / HALF_TILE_WIDTH
        + local_position.y / HALF_TILE_HEIGHT
    ) * 0.5
    var grid_y: float = (
        -local_position.x / HALF_TILE_WIDTH
        + local_position.y / HALF_TILE_HEIGHT
    ) * 0.5
    return Vector2i(roundi(grid_x), roundi(grid_y))


func grid_vector_to_local(grid_vector: Vector2) -> Vector2:
    return Vector2(
        (grid_vector.x - grid_vector.y) * HALF_TILE_WIDTH,
        (grid_vector.x + grid_vector.y) * HALF_TILE_HEIGHT
    )


func local_vector_to_grid(local_vector: Vector2) -> Vector2:
    var grid_x: float = (
        local_vector.x / HALF_TILE_WIDTH
        + local_vector.y / HALF_TILE_HEIGHT
    ) * 0.5
    var grid_y: float = (
        -local_vector.x / HALF_TILE_WIDTH
        + local_vector.y / HALF_TILE_HEIGHT
    ) * 0.5
    return Vector2(grid_x, grid_y)


func screen_direction_to_cell_delta(screen_direction: Vector2, distance: int = 1) -> Vector2i:
    if screen_direction.is_zero_approx() or distance <= 0:
        return Vector2i.ZERO
    var grid_direction: Vector2 = local_vector_to_grid(screen_direction.normalized())
    var cell_direction := Vector2i(
        int(signf(grid_direction.x)),
        int(signf(grid_direction.y))
    )
    return cell_direction * distance


func cell_foot_anchor(cell: Vector2i, elevation_px: float = 0.0) -> Vector2:
    return cell_to_local(cell) - Vector2(0.0, elevation_px)
