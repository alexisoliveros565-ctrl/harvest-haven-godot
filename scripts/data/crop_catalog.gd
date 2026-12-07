extends RefCounted

## Register crop resources by stable ID; saves persist only that ID.

const STARTER_CROP_ID: String = "turnip"
const STARTER_CROP: Resource = preload("res://data/crops/turnip.tres")
const DEFINITIONS: Dictionary = {"turnip": STARTER_CROP}


static func get_definition(crop_id: String) -> Resource:
    return DEFINITIONS.get(crop_id) as Resource


static func get_starter_definition() -> Resource:
    return get_definition(STARTER_CROP_ID)
