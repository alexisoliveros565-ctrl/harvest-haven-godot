extends Node

## Harvestable world resources with resource-specific energy costs and regrowth.
## The save validator accepts the older tree-only v3 payload and seeds new forage
## nodes as available, so previous farm progress remains intact.

signal resource_node_changed(cell: Vector2i, active: bool)
signal action_result(message: String)

const WOOD_CELLS: Array[Vector2i] = [
	Vector2i(4, 5), Vector2i(7, 6), Vector2i(14, 5), Vector2i(19, 7),
	Vector2i(22, 4), Vector2i(25, 15), Vector2i(27, 17), Vector2i(28, 24),
	Vector2i(35, 25), Vector2i(46, 6), Vector2i(50, 8), Vector2i(53, 15),
	Vector2i(4, 29), Vector2i(19, 31), Vector2i(23, 28), Vector2i(48, 29),
	Vector2i(52, 32)
]
const BLUEBERRY_CELLS: Array[Vector2i] = [
	Vector2i(16, 24), Vector2i(20, 21), Vector2i(30, 22), Vector2i(38, 30),
	Vector2i(44, 22), Vector2i(50, 24), Vector2i(32, 30)
]
const HERB_CELLS: Array[Vector2i] = [
	Vector2i(6, 25), Vector2i(17, 11), Vector2i(24, 12),
	Vector2i(34, 18), Vector2i(42, 24), Vector2i(51, 20)
]

const WOOD_PER_TREE: int = 2
const ENERGY_PER_TREE: int = 4
const REGROW_DAYS: int = 3

const RESOURCE_PROFILES: Dictionary = {
	"wood_tree": {
		"item_id": "wood",
		"amount": 2,
		"energy": 4,
		"regrow_days": 3,
		"display": "wood"
	},
	"blueberry_bush": {
		"item_id": "blueberry",
		"amount": 2,
		"energy": 1,
		"regrow_days": 3,
		"display": "blueberries"
	},
	"wild_herb_patch": {
		"item_id": "wild_herb",
		"amount": 1,
		"energy": 1,
		"regrow_days": 2,
		"display": "wild herb"
	}
}

var _nodes: Dictionary = {}


func _ready() -> void:
	_initialize_nodes()
	var events := get_node_or_null("/root/EventBus")
	if events != null and not events.is_connected("day_changed", _on_day_changed):
		events.connect("day_changed", _on_day_changed)


func _all_resource_cells() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	result.append_array(WOOD_CELLS)
	result.append_array(BLUEBERRY_CELLS)
	result.append_array(HERB_CELLS)
	return result


func get_resource_cells() -> Array[Vector2i]:
	return _all_resource_cells()


func get_resource_kind(cell: Vector2i) -> String:
	var key := _cell_key(cell)
	if not _nodes.has(key):
		return ""
	return str(_nodes[key].get("kind", ""))


func _initialize_nodes() -> void:
	for cell in WOOD_CELLS:
		_register_node(cell, "wood_tree")
	for cell in BLUEBERRY_CELLS:
		_register_node(cell, "blueberry_bush")
	for cell in HERB_CELLS:
		_register_node(cell, "wild_herb_patch")


func _register_node(cell: Vector2i, kind: String) -> void:
	var key := _cell_key(cell)
	if not _nodes.has(key):
		_nodes[key] = {"kind": kind, "depleted_day": -1}


func reset_new_game() -> void:
	_nodes.clear()
	_initialize_nodes()
	for cell in _all_resource_cells():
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
	var kind: String = str(record.get("kind", ""))
	var profile: Dictionary = RESOURCE_PROFILES.get(kind, {})
	if profile.is_empty():
		action_result.emit("This resource cannot be gathered.")
		return false

	var depleted_day := int(record.get("depleted_day", -1))
	if depleted_day >= 0:
		action_result.emit("This resource is resting and will grow back soon.")
		return false

	var state := get_node_or_null("/root/GameState")
	var inventory := get_node_or_null("/root/Inventory")
	if state == null or inventory == null:
		action_result.emit("Gathering is unavailable right now.")
		return false

	var item_id: String = str(profile["item_id"])
	var amount: int = int(profile["amount"])
	var energy_cost: int = int(profile["energy"])
	if not inventory.can_add_item(item_id, amount):
		action_result.emit("Your bag cannot hold any more %s." % str(profile["display"]))
		return false
	if not state.spend_energy(energy_cost):
		action_result.emit("You are too tired to gather %s." % str(profile["display"]))
		return false
	if not inventory.add_item(item_id, amount):
		state.restore_energy(energy_cost)
		action_result.emit("The resource could not be collected.")
		return false

	record["depleted_day"] = state.day
	_nodes[key] = record
	resource_node_changed.emit(cell, false)
	action_result.emit(
		"Collected %d %s. It regrows in %d days."
		% [amount, str(profile["display"]), int(profile["regrow_days"])]
	)
	return true


func export_save_data() -> Dictionary:
	return {"nodes": _nodes.duplicate(true)}


func validate_save_data(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	var node_data: Variant = data.get("nodes")
	if typeof(node_data) != TYPE_DICTIONARY:
		return false
	var all_cells := _all_resource_cells()
	if node_data.size() < WOOD_CELLS.size() or node_data.size() > all_cells.size():
		return false

	for key in node_data:
		if typeof(key) != TYPE_STRING:
			return false
		var cell := _key_to_cell(key)
		if not all_cells.has(cell) or _cell_key(cell) != key:
			return false
		var record: Variant = node_data[key]
		if typeof(record) != TYPE_DICTIONARY:
			return false
		var expected_kind: String = _kind_for_cell(cell)
		if expected_kind.is_empty() or str(record.get("kind", "")) != expected_kind:
			return false
		var depleted_value: Variant = _as_integer(record.get("depleted_day"))
		if depleted_value == null or int(depleted_value) < -1:
			return false

	# Tree-only v3 saves are still valid; newer resource nodes are optional.
	for cell in WOOD_CELLS:
		if not node_data.has(_cell_key(cell)):
			return false
	return true


func apply_save_data(data: Variant) -> bool:
	if not validate_save_data(data):
		return false

	# Initialize every current resource, then overlay saved records. A legacy
	# tree-only save naturally gives the newly added forage nodes fresh state.
	_nodes.clear()
	_initialize_nodes()
	for key in data["nodes"]:
		_nodes[key] = data["nodes"][key].duplicate(true)
	for cell in _all_resource_cells():
		resource_node_changed.emit(cell, not is_depleted(cell))
	return true


func _kind_for_cell(cell: Vector2i) -> String:
	if WOOD_CELLS.has(cell):
		return "wood_tree"
	if BLUEBERRY_CELLS.has(cell):
		return "blueberry_bush"
	if HERB_CELLS.has(cell):
		return "wild_herb_patch"
	return ""


func _on_day_changed(new_day: int, _previous_day: int) -> void:
	for key in _nodes.keys():
		var record: Dictionary = _nodes[key]
		var depleted_day := int(record.get("depleted_day", -1))
		if depleted_day < 0:
			continue
		var profile: Dictionary = RESOURCE_PROFILES.get(str(record.get("kind", "")), {})
		var regrow_days: int = int(profile.get("regrow_days", REGROW_DAYS))
		if new_day - depleted_day >= regrow_days:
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
