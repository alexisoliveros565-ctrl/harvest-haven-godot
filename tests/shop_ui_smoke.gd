extends SceneTree

## Shop presentation integration: panel is proximity gated and its controls
## call the real economy service.

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(15.0).timeout.connect(_on_watchdog_timeout)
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
	_expect(bool(hud.get_node("HUDRoot/ModalScrim").visible), "shop opens the blocking modal scrim")
	_expect(not hud.get_node("HUDRoot/ActionButton").visible, "shop hides gameplay controls while open")
	var shop_x := panel.get_node("ShopLayout/ShopHeader/ShopClose") as Button
	_expect(shop_x != null and shop_x.text == "X", "shop has an obvious header X close button")
	var plant_preview := panel.get_node("ShopLayout/ShopColumns/ShopSupplies/SeedPreviewCard/SeedPreviewRow/TurnipPlantPreview") as Control
	_expect(plant_preview != null and str(plant_preview.get("item_id")) == "turnip_plant", "shop shows a large pixel-art turnip plant preview")

	var state := root.get_node("GameState")
	var inventory := root.get_node("Inventory")
	var buy_button := panel.get_node("ShopLayout/ShopColumns/ShopSupplies/BuySeed") as Button
	buy_button.pressed.emit()
	_expect_equal("buy button spends five coins", state.coins, 95)
	_expect_equal("buy button adds one seed", inventory.get_count("turnip_seed"), 11)

	shop_x.pressed.emit()
	_expect(not panel.visible, "shop header X closes the shop")
	_expect(not hud.get_node("HUDRoot/ModalScrim").visible, "shop X removes the modal scrim")
	_expect(hud.get_node("HUDRoot/ActionButton").visible, "shop X restores gameplay controls")

	# Android system Back and desktop Escape are handled before the scrim consumes input.
	hud.call("open_shop_for_npc", "Mabel")
	var cancel_event := InputEventAction.new()
	cancel_event.action = "ui_cancel"
	cancel_event.pressed = true
	hud.call("handle_cancel_input", cancel_event)
	_expect(not panel.visible, "ui_cancel closes the shop through the early input route")
	_expect(not hud.get_node("HUDRoot/ModalScrim").visible, "Back/Escape also removes the scrim")

	hud.call("open_shop_for_npc", "Mabel")
	var escape_event := InputEventKey.new()
	escape_event.keycode = KEY_ESCAPE
	escape_event.pressed = true
	hud.call("handle_cancel_input", escape_event)
	_expect(not panel.visible, "Escape key closes the shop before UI controls consume it")

	# Tapping the shaded area outside the shop is also a reliable way back to play.
	hud.call("open_shop_for_npc", "Mabel")
	var outside_tap := InputEventScreenTouch.new()
	outside_tap.pressed = true
	outside_tap.position = Vector2(24, 180)
	hud.call("_on_modal_scrim_gui_input", outside_tap)
	_expect(not panel.visible, "tapping outside the shop closes the overlay")
	_expect(not hud.get_node("HUDRoot/ModalScrim").visible, "outside tap restores the world view")

	# The dialogue X must work too; once closed, the player can walk away.
	hud.call("show_npc_dialogue", "Mabel", "Mabel", "Welcome!", true)
	var dialogue := hud.get_node("HUDRoot/NPCDialoguePanel") as Control
	hud.get_node("HUDRoot/NPCDialoguePanel/NPCDialogueLayout/NPCDialogueHeader/NPCDialogueClose").pressed.emit()
	_expect(not dialogue.visible, "NPC dialogue X closes its panel")
	player.global_position = Vector2(600, 280)
	game.call("_process", 0.1)
	_expect(not panel.visible and player.global_position.x == 600, "player can walk away after closing the shop")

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



func _on_watchdog_timeout() -> void:
	if failed == 0:
		failed = 1
	push_error("Shop UI integration test timed out.")
	quit(1)
