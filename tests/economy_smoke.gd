extends SceneTree

## Shop transaction tests; every failed transaction must leave both sides intact.

const EconomyScript: Script = preload("res://scripts/systems/economy_system.gd")
const InventoryScript: Script = preload("res://scripts/core/inventory.gd")
const GameStateScript: Script = preload("res://scripts/core/game_state.gd")
const EventBusScript: Script = preload("res://scripts/core/event_bus.gd")

var passed: int = 0
var failed: int = 0
var observed_shop_completed: Array[Dictionary] = []
var observed_shop_failed: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_ensure_autoload("EventBus", EventBusScript)
	_ensure_autoload("GameState", GameStateScript)
	_ensure_autoload("Inventory", InventoryScript)
	_ensure_autoload("EconomySystem", EconomyScript)

	var state := root.get_node("GameState")
	var inventory := root.get_node("Inventory")
	var economy := root.get_node("EconomySystem")
	var events := root.get_node("EventBus")
	events.connect("shop_transaction_completed", _on_shop_transaction_completed)
	events.connect("shop_transaction_failed", _on_shop_transaction_failed)
	state.reset_new_game(100)
	inventory.reset_new_game()

	_expect_equal("turnip seed has a five-coin unit price", economy.get_buy_price("turnip_seed"), 5)
	_expect_equal("turnip sells for fifteen coins", economy.get_sell_price("turnip"), 15)
	_expect_true("buying two seeds succeeds", economy.buy_item("turnip_seed", 2))
	_expect_equal("buy subtracts exact total cost", state.coins, 90)
	_expect_equal("buy adds exact item amount", inventory.get_count("turnip_seed"), 12)
	_expect_equal("successful buy publishes one shop event", observed_shop_completed.size(), 1)
	_expect_equal("shop event identifies a buy", observed_shop_completed.back().get("action"), "buy")
	_expect_equal("shop event includes the final coin balance", observed_shop_completed.back().get("new_balance"), 90)

	state.coins = 4
	_expect_false("purchase rejects insufficient coins", economy.buy_item("turnip_seed", 1))
	_expect_equal("failed purchase preserves coins", state.coins, 4)
	_expect_equal("failed purchase preserves inventory", inventory.get_count("turnip_seed"), 12)
	_expect_equal("failed purchase publishes failure but no success event", observed_shop_failed.size(), 1)
	_expect_equal("failed purchase does not increment successful transaction events", observed_shop_completed.size(), 1)

	_expect_false("unknown item cannot be purchased", economy.buy_item("wood", 1))
	_expect_false("zero quantity is rejected", economy.buy_item("turnip_seed", 0))
	_expect_false("quantity over maximum is rejected", economy.buy_item("turnip_seed", 100))

	_expect_false("selling an item not owned is rejected", economy.sell_item("wood", 1))
	_expect_true("wood can be added for sale test", inventory.add_item("wood", 2))
	_expect_true("selling one wood succeeds", economy.sell_item("wood", 1))
	_expect_equal("sale adds exact revenue", state.coins, 8)
	_expect_equal("sale removes exact quantity", inventory.get_count("wood"), 1)
	_expect_equal("successful sale publishes a second shop event", observed_shop_completed.size(), 2)
	_expect_equal("shop event identifies a sale", observed_shop_completed.back().get("action"), "sell")
	_expect_false("selling more than owned is rejected", economy.sell_item("wood", 2))
	_expect_equal("failed sale preserves remaining wood", inventory.get_count("wood"), 1)
	_expect_equal("failed sale preserves coin balance", state.coins, 8)

	inventory.remove_item("turnip_seed", inventory.get_count("turnip_seed"))
	_expect_true("99-item seed stack can be prepared", inventory.add_item("turnip_seed", 99))
	var coins_before_full_stack: int = state.coins
	_expect_false("buy refuses to exceed item stack limit", economy.buy_item("turnip_seed", 1))
	_expect_equal("full-stack rejection preserves coins", state.coins, coins_before_full_stack)

	inventory.remove_item("turnip_seed", 99)
	inventory.slot_limit = 1
	_expect_true("wood uses the only available inventory slot", inventory.add_item("wood", 1))
	var coins_before_full_inventory: int = state.coins
	_expect_false("buy refuses a full inventory", economy.buy_item("turnip_seed", 1))
	_expect_equal("full-inventory rejection preserves coins", state.coins, coins_before_full_inventory)

	inventory.slot_limit = 24
	_expect_true("coin balance can be set near cap for overflow test", state.apply_save_data({"coins": 999999998, "day": 1, "energy": 100}))
	var wood_before_overflow: int = inventory.get_count("wood")
	_expect_false("sale is rejected when coin cap would be exceeded", economy.sell_item("wood", 1))
	_expect_equal("overflow rejection preserves item", inventory.get_count("wood"), wood_before_overflow)
	_expect_equal("overflow rejection preserves maximum-safe coins", state.coins, 999999998)

	print("Harvest Haven economy tests: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _on_shop_transaction_completed(action: String, item_id: String, quantity: int, coin_amount: int, new_balance: int) -> void:
	observed_shop_completed.append({"action": action, "item_id": item_id, "quantity": quantity, "coin_amount": coin_amount, "new_balance": new_balance})


func _on_shop_transaction_failed(message: String) -> void:
	observed_shop_failed.append(message)


func _ensure_autoload(node_name: String, script: Script) -> void:
	if root.get_node_or_null(node_name) != null:
		return
	var service_node: Node = script.new() as Node
	service_node.name = node_name
	root.add_child(service_node)


func _expect_true(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("PASS: " + label)
	else:
		failed += 1
		push_error("FAIL: " + label)


func _expect_false(label: String, condition: bool) -> void:
	_expect_true(label, not condition)


func _expect_equal(label: String, actual: Variant, expected: Variant) -> void:
	_expect_true(label, actual == expected)
