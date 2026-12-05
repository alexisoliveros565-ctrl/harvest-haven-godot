extends Node

## Rotating village delivery requests. Item removal and coin rewards use the
## same authoritative Inventory and GameState as the regular market.
signal order_updated(order: Dictionary)
signal order_completed(item_id: String, quantity: int, reward: int)

const DAILY_ORDERS: Array[Dictionary] = [
	{"item_id": "wood", "quantity": 4, "reward": 40, "title": "A Stack of Firewood", "description": "The tavern needs dry timber before tonight's supper rush."},
	{"item_id": "blueberry", "quantity": 4, "reward": 52, "title": "Blueberry Basket", "description": "Bring fresh berries to the village baker for tomorrow's tarts."},
	{"item_id": "wild_herb", "quantity": 3, "reward": 38, "title": "Riverbank Herbs", "description": "The gardener is preparing a new batch of fragrant tea."},
	{"item_id": "turnip", "quantity": 3, "reward": 62, "title": "Fresh Turnips", "description": "Mabel wants fresh roots for the market's vegetable crates."}
]

func _ready() -> void:
	var events := get_node_or_null("/root/EventBus")
	if events != null and not events.is_connected("day_changed", _on_day_changed):
		events.connect("day_changed", _on_day_changed)

func get_current_order() -> Dictionary:
	var state := get_node_or_null("/root/GameState")
	if state == null or DAILY_ORDERS.is_empty():
		return {}
	var current_day: int = maxi(1, int(state.get("day")))
	var index := posmod(current_day - 1, DAILY_ORDERS.size())
	var order: Dictionary = DAILY_ORDERS[index].duplicate(true)
	order["day"] = current_day
	return order

func get_progress() -> int:
	var order := get_current_order()
	var inventory := get_node_or_null("/root/Inventory")
	if order.is_empty() or inventory == null:
		return 0
	return mini(int(order["quantity"]), int(inventory.call("get_count", str(order["item_id"]))))

func is_completed_today() -> bool:
	var state := get_node_or_null("/root/GameState")
	return state != null and bool(state.call("has_completed_daily_order"))

func can_complete() -> bool:
	if is_completed_today():
		return false
	var order := get_current_order()
	var state := get_node_or_null("/root/GameState")
	var inventory := get_node_or_null("/root/Inventory")
	if order.is_empty() or state == null or inventory == null:
		return false
	var item_id := str(order["item_id"])
	var quantity := int(order["quantity"])
	var reward := int(order["reward"])
	return bool(inventory.call("has_item", item_id, quantity)) and bool(state.call("can_add_coins", reward))

func claim_order() -> bool:
	if is_completed_today():
		return false
	var order := get_current_order()
	var state := get_node_or_null("/root/GameState")
	var inventory := get_node_or_null("/root/Inventory")
	if order.is_empty() or state == null or inventory == null:
		return false
	var item_id := str(order["item_id"])
	var quantity := int(order["quantity"])
	var reward := int(order["reward"])
	if not bool(inventory.call("has_item", item_id, quantity)) or not bool(state.call("can_add_coins", reward)):
		return false
	if not bool(inventory.call("remove_item", item_id, quantity)):
		return false
	if not bool(state.call("add_coins", reward)):
		inventory.call("add_item", item_id, quantity)
		return false
	if not bool(state.call("mark_daily_order_completed")):
		state.call("spend_coins", reward)
		inventory.call("add_item", item_id, quantity)
		return false
	order_completed.emit(item_id, quantity, reward)
	order_updated.emit(get_current_order())
	return true

func _on_day_changed(_new_day: int, _previous_day: int) -> void:
	order_updated.emit(get_current_order())
