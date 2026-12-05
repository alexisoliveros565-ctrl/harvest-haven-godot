extends CanvasLayer

## Landscape HUD with contextual farm actions and a proximity-gated village shop.

const SHOP_CENTER := Vector2(41 * 16 + 8, 10 * 16 + 8)
const SHOP_INTERACTION_RADIUS: float = 80.0

var status_label: Label
var inventory_label: Label
var message_label: Label
var shop_panel: PanelContainer
var shop_button: Button


func _ready() -> void:
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var status_panel := PanelContainer.new()
	status_panel.position = Vector2(12, 10)
	status_panel.custom_minimum_size = Vector2(236, 100)
	status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.12, 0.19, 0.14, 0.91)
	panel_style.border_color = Color(0.77, 0.72, 0.55, 0.88)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(7)
	panel_style.content_margin_left = 10
	panel_style.content_margin_right = 10
	panel_style.content_margin_top = 7
	panel_style.content_margin_bottom = 7
	status_panel.add_theme_stylebox_override("panel", panel_style)
	root.add_child(status_panel)

	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 2)
	status_panel.add_child(stack)

	var title := Label.new()
	title.text = "HARVEST HAVEN"
	title.add_theme_color_override("font_color", Color(0.95, 0.86, 0.62))
	title.add_theme_font_size_override("font_size", 13)
	stack.add_child(title)

	status_label = Label.new()
	status_label.add_theme_color_override("font_color", Color(0.96, 0.92, 0.79))
	status_label.add_theme_font_size_override("font_size", 12)
	stack.add_child(status_label)

	inventory_label = Label.new()
	inventory_label.add_theme_color_override("font_color", Color(0.78, 0.86, 0.71))
	inventory_label.add_theme_font_size_override("font_size", 11)
	stack.add_child(inventory_label)

	message_label = Label.new()
	message_label.add_theme_color_override("font_color", Color(0.95, 0.83, 0.62))
	message_label.add_theme_font_size_override("font_size", 11)
	message_label.text = "Explore your farm."
	stack.add_child(message_label)

	var action_button := _make_button("ACTION", Vector2(-132, -68), Vector2(-16, -16), root)
	var rest_button := _make_button("SLEEP", Vector2(-248, -68), Vector2(-144, -16), root)
	shop_button = _make_button("SHOP", Vector2(-132, -124), Vector2(-16, -72), root)
	action_button.pressed.connect(_on_action_pressed)
	rest_button.pressed.connect(_on_rest_pressed)
	shop_button.pressed.connect(_on_shop_pressed)

	_build_shop_panel(root)

	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.connect("coins_changed", _on_state_event)
		events.connect("energy_changed", _on_state_event)
		events.connect("day_changed", _on_day_event)
		events.connect("state_reset", _refresh)

	var inventory := get_node_or_null("/root/Inventory")
	if inventory != null:
		inventory.connect("inventory_changed", _refresh)

	var farming := get_node_or_null("/root/FarmingSystem")
	if farming != null:
		farming.connect("action_result", _on_action_result)

	var gathering := get_node_or_null("/root/GatheringSystem")
	if gathering != null:
		gathering.connect("action_result", _on_action_result)

	var economy := get_node_or_null("/root/EconomySystem")
	if economy != null:
		economy.connect("transaction_completed", _on_shop_message)
		economy.connect("transaction_failed", _on_shop_message)

	_refresh()


func _build_shop_panel(root: Control) -> void:
	shop_panel = PanelContainer.new()
	shop_panel.name = "ShopPanel"
	shop_panel.position = Vector2(396, 80)
	shop_panel.custom_minimum_size = Vector2(232, 214)
	shop_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.18, 0.14, 0.97)
	style.border_color = Color(0.88, 0.78, 0.55, 0.98)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	shop_panel.add_theme_stylebox_override("panel", style)
	root.add_child(shop_panel)

	var layout := VBoxContainer.new()
	layout.name = "ShopLayout"
	layout.add_theme_constant_override("separation", 5)
	shop_panel.add_child(layout)

	var title := Label.new()
	title.text = "MABEL'S VILLAGE SHOP"
	title.add_theme_color_override("font_color", Color(0.96, 0.86, 0.64))
	title.add_theme_font_size_override("font_size", 13)
	layout.add_child(title)

	var buy_seed := _make_panel_button("Buy turnip seed  ·  5c", layout, "BuySeed")
	var sell_turnip := _make_panel_button("Sell turnip  ·  15c", layout, "SellTurnip")
	var sell_wood := _make_panel_button("Sell wood  ·  4c", layout, "SellWood")
	var sell_stone := _make_panel_button("Sell stone  ·  3c", layout, "SellStone")
	var close := _make_panel_button("Close", layout, "CloseShop")

	buy_seed.pressed.connect(func() -> void: _run_transaction(true, "turnip_seed"))
	sell_turnip.pressed.connect(func() -> void: _run_transaction(false, "turnip"))
	sell_wood.pressed.connect(func() -> void: _run_transaction(false, "wood"))
	sell_stone.pressed.connect(func() -> void: _run_transaction(false, "stone"))
	close.pressed.connect(func() -> void: shop_panel.hide())


func _make_panel_button(label: String, parent: VBoxContainer, node_name: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = label
	button.custom_minimum_size = Vector2(0, 29)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 11)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.24, 0.33, 0.23, 0.97)
	style.border_color = Color(0.71, 0.68, 0.51, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	button.add_theme_stylebox_override("normal", style)
	parent.add_child(button)
	return button


func _make_button(label: String, top_left: Vector2, bottom_right: Vector2, parent: Control) -> Button:
	var button := Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_NONE
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = top_left.x
	button.offset_top = top_left.y
	button.offset_right = bottom_right.x
	button.offset_bottom = bottom_right.y
	button.add_theme_font_size_override("font_size", 13)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.19, 0.29, 0.20, 0.94)
	normal.border_color = Color(0.83, 0.77, 0.58)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", normal)
	var pressed := normal.duplicate()
	pressed.bg_color = Color(0.31, 0.43, 0.27, 0.98)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color(0.98, 0.94, 0.80))
	parent.add_child(button)
	return button


func _on_action_pressed() -> void:
	var player := get_parent().get_node_or_null("Player")
	if player != null and player.has_method("request_interaction"):
		player.request_interaction()


func _on_rest_pressed() -> void:
	var state := get_node_or_null("/root/GameState")
	if state != null and state.advance_day():
		_on_action_result("A new day begins. Watered crops have grown.")


func _on_shop_pressed() -> void:
	var player := get_parent().get_node_or_null("Player")
	if player == null:
		_on_action_result("The shop is unavailable right now.")
		return
	if player.global_position.distance_to(SHOP_CENTER) > SHOP_INTERACTION_RADIUS:
		_on_action_result("Walk up to Mabel's shop in Bluebell Village.")
		return
	shop_panel.visible = true
	_on_action_result("Mabel: Welcome! Take a look at my goods.")


func _run_transaction(is_buy: bool, item_id: String) -> void:
	var economy := get_node_or_null("/root/EconomySystem")
	if economy == null:
		_on_shop_message("The shop is unavailable right now.")
		return
	if is_buy:
		economy.buy_item(item_id, 1)
	else:
		economy.sell_item(item_id, 1)


func _on_shop_message(message: String) -> void:
	_on_action_result(message)
	_refresh()


func _on_action_result(message: String) -> void:
	if message_label != null:
		message_label.text = message


func _on_state_event(_value: int, _delta: int) -> void:
	_refresh()


func _on_day_event(_new_day: int, _previous_day: int) -> void:
	_refresh()


func _refresh() -> void:
	if status_label == null or inventory_label == null:
		return
	var state := get_node_or_null("/root/GameState")
	var inventory := get_node_or_null("/root/Inventory")
	if state == null or inventory == null:
		return
	status_label.text = "DAY %02d    COINS %03d    ENERGY %03d" % [state.day, state.coins, state.energy]
	inventory_label.text = "SEEDS %02d   TURNIPS %02d   WOOD %02d" % [
		inventory.get_count("turnip_seed"),
		inventory.get_count("turnip"),
		inventory.get_count("wood")
	]
