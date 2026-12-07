extends RefCounted

## Shared top-down draw-order policy. Sort against the actor's world-space foot
## position so actors move cleanly in front of/behind props as they walk.

static func calculate_z_index(world_y: float, origin_offset: float = 0.0) -> int:
    return clampi(int(world_y - origin_offset), -4096, 4096)


static func apply(canvas_item: CanvasItem, world_position: Vector2, origin_offset: float = 0.0) -> void:
    if not is_instance_valid(canvas_item):
        return
    canvas_item.z_index = calculate_z_index(world_position.y, origin_offset)
