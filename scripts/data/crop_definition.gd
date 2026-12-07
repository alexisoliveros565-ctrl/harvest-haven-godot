extends Resource
class_name CropDefinition

@export var crop_id: String = ""
@export var seed_item_id: String = ""
@export var harvest_item_id: String = ""
@export var display_name: String = ""
@export_range(1, 30, 1) var growth_days: int = 3
@export_range(1, 99, 1) var harvest_quantity: int = 1


func is_valid_definition() -> bool:
    return (
        not crop_id.is_empty()
        and not seed_item_id.is_empty()
        and not harvest_item_id.is_empty()
        and not display_name.is_empty()
        and growth_days > 0
        and harvest_quantity > 0
    )
