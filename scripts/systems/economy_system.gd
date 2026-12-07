extends Node

const GameRules = preload("res://scripts/core/game_rules.gd")

## Centralized shop transactions. UI code never edits coins or inventory directly.

signal transaction_completed(message: String)
signal transaction_failed(message: String)

const BUY_PRICES: Dictionary = {
	"turnip_seed": 5
}
const SELL_PRICES: Dictionary = {
	"turnip": 15,
	"wood": 4,
	"stone": 3,
	"blueberry": 8,
	"wild_herb": 6,
	"lake_fish": 20
}
const MAX_TRANSACTION_QUANTITY: int = GameRules.MAX_TRANSACTION_QUANTITY


func get_buy_price(item_id: String) -> int:
	return int(BUY_PRICES.get(item_id, -1))


func get_sell_price(item_id: String) -> int:
	return int(SELL_PRICES.get(item_id, -1))


func buy_item(item_id: String, quantity: int = 1) -> bool:
	if quantity < 1 or quantity > MAX_TRANSACTION_QUANTITY:
		return _reject("Choose a quantity from 1 to 99.")

	var unit_price := get_buy_price(item_id)
	if unit_price <= 0:
		return _reject("That item is not sold here.")

	var total_cost := unit_price * quantity
	var state := get_node_or_null("/root/GameState")
	var inventory := get_node_or_null("/root/Inventory")
	if state == null or inventory == null:
		return _reject("The shop is temporarily unavailable.")

	if not inventory.can_add_item(item_id, quantity):
		return _reject("There is not enough room in your inventory.")
	if state.coins < total_cost:
		return _reject("You do not have enough coins.")

	if not state.spend_coins(total_cost):
		return _reject("The purchase could not be completed.")
	if not inventory.add_item(item_id, quantity, false):
		# Defensive rollback. Preflight checks should make this unreachable.
		state.add_coins(total_cost)
		return _reject("The item could not be added; your coins were returned.")

	_emit_global_event(&"inventory_item_added", [item_id, quantity, inventory.get_count(item_id)])
	transaction_completed.emit("Bought %d %s for %d coins." % [quantity, _item_label(item_id), total_cost])
	_emit_global_event(&"shop_transaction_completed", ["buy", item_id, quantity, total_cost, state.coins])
	return true


func sell_item(item_id: String, quantity: int = 1) -> bool:
	if quantity < 1 or quantity > MAX_TRANSACTION_QUANTITY:
		return _reject("Choose a quantity from 1 to 99.")

	var unit_price := get_sell_price(item_id)
	if unit_price <= 0:
		return _reject("The shop does not buy that item.")

	var total_value := unit_price * quantity
	var state := get_node_or_null("/root/GameState")
	var inventory := get_node_or_null("/root/Inventory")
	if state == null or inventory == null:
		return _reject("The shop is temporarily unavailable.")

	if not inventory.has_item(item_id, quantity):
		return _reject("You do not have enough of that item.")
	if not state.can_add_coins(total_value):
		return _reject("Your coin balance is at its limit.")

	if not inventory.remove_item(item_id, quantity, false):
		return _reject("The item could not be removed from your inventory.")
	if not state.add_coins(total_value):
		# Defensive rollback. Capacity is checked before removing the item.
		inventory.add_item(item_id, quantity, false)
		return _reject("The sale could not be completed; your item was returned.")

	_emit_global_event(&"inventory_item_removed", [item_id, quantity, inventory.get_count(item_id)])
	transaction_completed.emit("Sold %d %s for %d coins." % [quantity, _item_label(item_id), total_value])
	_emit_global_event(&"shop_transaction_completed", ["sell", item_id, quantity, total_value, state.coins])
	return true


func _reject(message: String) -> bool:
	transaction_failed.emit(message)
	_emit_global_event(&"shop_transaction_failed", [message])
	return false


func _emit_global_event(signal_name: StringName, arguments: Array = []) -> void:
	var event_bus := get_node_or_null("/root/EventBus")
	if event_bus == null or not event_bus.has_signal(signal_name):
		return
	var call_arguments: Array = [signal_name]
	call_arguments.append_array(arguments)
	event_bus.callv("emit_signal", call_arguments)


func _item_label(item_id: String) -> String:
	return item_id.replace("_", " ")
