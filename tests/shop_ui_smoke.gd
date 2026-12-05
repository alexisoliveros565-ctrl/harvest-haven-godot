extends SceneTree

## Shop presentation integration: panel is proximity gated and its controls
## call the real economy service.

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	_expect(packed != null, "main scene loads")
	if packed == null:
		quit(1)
		return

	var game: Node = packed.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	var player := game.get_node("Player") as Node2D
	var hud := game.get_node("GameHUD")
	var panel := hud.get_node("HUDRoot/ShopPanel") as Control
	_expect(panel != null, "shop panel exists")
	_expect(not panel.visible, "shop panel starts closed")

	hud.call("_on_shop_pressed")
	_expect(not panel.visible, "shop panel stays closed away from Mabel")
	_expect(str(hud.get("message_label").text).contains("Mabel"), "distance hint directs player to Mabel")

	player.global_position = Vector2(664, 204)
	hud.call("_on_shop_pressed")
	_expect(panel.visible, "shop panel opens near Mabel")

	var state := root.get_node("GameState")
	var inventory := root.get_node("Inventory")
	var buy_button := panel.get_node("ShopLayout/BuySeed") as Button
	buy_button.pressed.emit()
	_expect_equal("buy button spends five coins", state.coins, 95)
	_expect_equal("buy button adds one seed", inventory.get_count("turnip_seed"), 11)

	var close_button := panel.get_node("ShopLayout/CloseShop") as Button
	close_button.pressed.emit()
	_expect(not panel.visible, "close button hides shop panel")

	print("Harvest Haven shop UI tests: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _expect(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS: " + label)
	else:
		failed += 1
		push_error("FAIL: " + label)


func _expect_equal(label: String, actual: Variant, expected: Variant) -> void:
	_expect(actual == expected, label)
