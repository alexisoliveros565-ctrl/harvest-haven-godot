extends Node

const GameRules = preload("res://scripts/core/game_rules.gd")

## Bounded item storage. Adds/removes are all-or-nothing: no partial item loss.

signal inventory_changed

const MAX_SLOTS: int = GameRules.INVENTORY_SLOTS
const MAX_STACK: int = GameRules.ITEM_STACK_LIMIT
const ITEM_IDS: Array[String] = [
	"turnip_seed", "turnip", "wood", "stone", "blueberry", "wild_herb", "lake_fish"
]

@export_range(1, MAX_SLOTS, 1) var slot_limit: int = MAX_SLOTS
var _items: Dictionary = {"turnip_seed": 10}


func reset_new_game() -> void:
	_items = {"turnip_seed": 10}
	inventory_changed.emit()


func get_count(item_id: String) -> int:
	return int(_items.get(item_id, 0))


func has_item(item_id: String, amount: int = 1) -> bool:
	return amount > 0 and get_count(item_id) >= amount


func can_add_item(item_id: String, amount: int = 1) -> bool:
	if not ITEM_IDS.has(item_id) or amount <= 0:
		return false

	var current := get_count(item_id)
	if current + amount > MAX_STACK:
		return false
	if current == 0 and _items.size() >= mini(slot_limit, MAX_SLOTS):
		return false
	return true


func add_item(item_id: String, amount: int = 1, publish_global_event: bool = true) -> bool:
	if not can_add_item(item_id, amount):
		return false

	_items[item_id] = get_count(item_id) + amount
	inventory_changed.emit()
	if publish_global_event:
		_emit_global_event(&"inventory_item_added", [item_id, amount, get_count(item_id)])
	return true


func remove_item(item_id: String, amount: int = 1, publish_global_event: bool = true) -> bool:
	if not ITEM_IDS.has(item_id) or amount <= 0 or not has_item(item_id, amount):
		return false

	var remaining := get_count(item_id) - amount
	if remaining == 0:
		_items.erase(item_id)
	else:
		_items[item_id] = remaining
	inventory_changed.emit()
	if publish_global_event:
		_emit_global_event(&"inventory_item_removed", [item_id, amount, remaining])
	return true


func export_save_data() -> Dictionary:
	return {"items": _items.duplicate(true)}


func validate_save_data(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	var item_data: Variant = data.get("items")
	if typeof(item_data) != TYPE_DICTIONARY:
		return false
	if item_data.size() > MAX_SLOTS:
		return false

	for key in item_data:
		if typeof(key) != TYPE_STRING or not ITEM_IDS.has(key):
			return false
		var amount: Variant = _as_integer(item_data[key])
		if amount == null or int(amount) < 1 or int(amount) > MAX_STACK:
			return false
	return true


func apply_save_data(data: Variant) -> bool:
	if not validate_save_data(data):
		return false

	var next_items: Dictionary = {}
	for key in data["items"]:
		next_items[key] = int(_as_integer(data["items"][key]))

	_items = next_items
	inventory_changed.emit()
	return true


func _emit_global_event(signal_name: StringName, arguments: Array = []) -> void:
	var event_bus := get_node_or_null("/root/EventBus")
	if event_bus == null or not event_bus.has_signal(signal_name):
		return
	var call_arguments: Array = [signal_name]
	call_arguments.append_array(arguments)
	event_bus.callv("emit_signal", call_arguments)


func _as_integer(value: Variant) -> Variant:
	if typeof(value) == TYPE_INT:
		return value
	if typeof(value) != TYPE_FLOAT:
		return null
	var number: float = float(value)
	if not is_finite(number) or number != floor(number):
		return null
	return int(number)
