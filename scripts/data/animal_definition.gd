extends Resource
class_name AnimalDefinition

@export var animal_id: String = ""
@export var display_name: String = ""
@export var atlas_cell: Vector2i = Vector2i.ZERO
@export_range(0.0, 100.0, 0.1) var move_speed: float = 9.0
@export_range(0.0, 10.0, 0.1) var idle_time_min: float = 1.2
@export_range(0.0, 10.0, 0.1) var idle_time_max: float = 3.0
@export_range(0.4, 20.0, 0.1) var peck_interval_min: float = 2.0
@export_range(0.4, 20.0, 0.1) var peck_interval_max: float = 4.0
@export_range(0.06, 2.0, 0.01) var peck_duration: float = 0.22


func is_valid_definition() -> bool:
    return (
        not animal_id.is_empty()
        and not display_name.is_empty()
        and atlas_cell.x >= 0
        and atlas_cell.y >= 0
        and move_speed >= 0.0
        and idle_time_min >= 0.0
        and idle_time_max >= idle_time_min
        and peck_interval_min >= 0.4
        and peck_interval_max >= peck_interval_min
        and peck_duration >= 0.06
    )
