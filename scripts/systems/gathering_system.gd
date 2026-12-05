extends Node

## Harvestable world resources with energy costs, three-day regrowth and
## persisted depletion. World art listens to resource_node_changed.

signal resource_node_changed(cell: Vector2i, active: bool)
signal action_result(message: String)

const WOOD_CELLS: Array[Vector2i] = [
	Vector2i(4, 5), Vector2i(7, 6), Vector2i(14, 5), Vector2i(19, 7),
	Vector2i(22, 4), Vector2i(25, 15), Vector2i(27, 17), Vector2i(28, 24),
	Vector2i(35, 25), Vector2i(46, 6), Vector2i(50, 8), Vector2i(53, 15),
	Vector2i(4, 29), Vector2i(19, 31), Vector2i(23, 28), Vector2i(48, 29),
	Vector2i(52, 32)
]
const WOOD_PER_TREE: int = 2
const ENERGY_PER_TREE: int = 4
const REGROW_DAYS: int = 3

var _nodes: Dictionary = {}


func _ready() -> void:
	_initialize_nodes()
	var events := get_node_or_null("/root/EventBus")
	if events != null and not events.is_connected("day_changed", _on_day_changed):
		events.connect("day_changed", _on_day_changed)


func _initialize_nodes() -> void:
	for cell in WOOD_CELLS:
		var key := _cell_key(cell)
		if not _nodes.has(key):
			_nodes[key] = {"kind": "wood_tree", "depleted_day": -1}


func reset_new_game() -> void:
	_nodes.clear()
	_initialize_nodes()
	for cell in WOOD_CELLS:
		resource_node_changed.emit(cell, true)


func is_resource_cell(cell: Vector2i) -> bool:
	return _nodes.has(_cell_key(cell))


func is_depleted(cell: Vector2i) -> bool:
	var record: Dictionary = _nodes.get(_cell_key(cell), {})
	return int(record.get("depleted_day", -1)) >= 0


func gather_at_cell(cell: Vector2i) -> bool:
	var key := _cell_key(cell)
	if not _nodes.has(key):
		action_result.emit("There is nothing here to gather.")
		return false

	var record: Dictionary = _nodes[key]
	var depleted_day := int(record.get("depleted_day", -1))
	if depleted_day >= 0:
		action_result.emit("This tree needs a few days to grow back.")
		return false

	var state := get_node_or_null("/root/GameState")
	var inventory := get_node_or_null("/root/Inventory")
	if state == null or inventory == null:
		action_result.emit("Gathering is unavailable right now.")
		return false
	if not inventory.can_add_item("wood", WOOD_PER_TREE):
		action_result.emit("Your inventory cannot hold any more wood.")
		return false
	if not state.spend_energy(ENERGY_PER_TREE):
		action_result.emit("You are too tired to gather wood.")
		return false
	if not inventory.add_item("wood", WOOD_PER_TREE):
		state.restore_energy(ENERGY_PER_TREE)
		action_result.emit("The wood could not be collected.")
		return false

	record["depleted_day"] = state.day
	_nodes[key] = record
	resource_node_changed.emit(cell, false)
	action_result.emit("Collected %d wood. This tree will regrow in %d days." % [WOOD_PER_TREE, REGROW_DAYS])
	return true


func export_save_data() -> Dictionary:
	return {"nodes": _nodes.duplicate(true)}


func validate_save_data(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	var node_data: Variant = data.get("nodes")
	if typeof(node_data) != TYPE_DICTIONARY or node_data.size() != WOOD_CELLS.size():
		return false

	for key in node_data:
		if typeof(key) != TYPE_STRING:
			return false
		var cell := _key_to_cell(key)
		if not WOOD_CELLS.has(cell) or _cell_key(cell) != key:
			return false
		var record: Variant = node_data[key]
		if typeof(record) != TYPE_DICTIONARY:
			return false
		if str(record.get("kind", "")) != "wood_tree":
			return false
		var depleted_value: Variant = _as_integer(record.get("depleted_day"))
		if depleted_value == null or int(depleted_value) < -1:
			return false
	return true


func apply_save_data(data: Variant) -> bool:
	if not validate_save_data(data):
		return false
	_nodes = data["nodes"].duplicate(true)
	for cell in WOOD_CELLS:
		resource_node_changed.emit(cell, not is_depleted(cell))
	return true


func _on_day_changed(new_day: int, _previous_day: int) -> void:
	for key in _nodes.keys():
		var record: Dictionary = _nodes[key]
		var depleted_day := int(record.get("depleted_day", -1))
		if depleted_day >= 0 and new_day - depleted_day >= REGROW_DAYS:
			record["depleted_day"] = -1
			_nodes[key] = record
			resource_node_changed.emit(_key_to_cell(key), true)


func _cell_key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]


func _key_to_cell(key: String) -> Vector2i:
	var parts := key.split(",")
	if parts.size() != 2:
		return Vector2i(-999, -999)
	return Vector2i(int(parts[0]), int(parts[1]))


func _as_integer(value: Variant) -> Variant:
	if typeof(value) == TYPE_INT:
		return value
	if typeof(value) != TYPE_FLOAT:
		return null
	var number: float = float(value)
	if not is_finite(number) or number != floor(number):
		return null
	return int(number)
