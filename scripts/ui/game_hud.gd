extends CanvasLayer

## Landscape HUD with a compact status card, item hotbar and tactile pixel-style buttons.

const ITEM_ICON_SCRIPT: Script = preload("res://scripts/ui/pixel_item_icon.gd")

const SHOP_CENTER := Vector2(41 * 16 + 8, 10 * 16 + 8)
const SHOP_INTERACTION_RADIUS: float = 80.0
const PANEL_DARK := Color(0.09, 0.15, 0.11, 0.96)
const PANEL_MID := Color(0.16, 0.25, 0.17, 0.98)
const PANEL_BORDER := Color(0.76, 0.69, 0.48, 0.98)
const TEXT_MAIN := Color(0.96, 0.92, 0.78)
const TEXT_MUTED := Color(0.70, 0.79, 0.64)
const TEXT_GOLD := Color(0.99, 0.82, 0.43)

var status_label: Label
var inventory_label: Label
var clock_weather_label: Label
var message_label: Label
var energy_bar: ProgressBar
var shop_panel: PanelContainer
var shop_button: Button
var bag_button: Button
var inventory_panel: PanelContainer
var inventory_summary_label: Label
var _inventory_slots: Array[PanelContainer] = []
var _inventory_slot_ids: Array[String] = []
var _hotbar_counts: Dictionary = {}
var _message_tween: Tween


func _ready() -> void:
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_build_status_card(root)
	_build_location_tag(root)
	_build_hotbar(root)
	_build_inventory_panel(root)
	_build_message_toast(root)

	var action_button := _make_button("ACTION", Vector2(-120, -64), Vector2(-16, -8), root, true)
	var rest_button := _make_button("SLEEP", Vector2(-224, -64), Vector2(-128, -8), root, false)
	shop_button = _make_button("SHOP", Vector2(-120, -120), Vector2(-16, -72), root, false)
	shop_button.name = "ShopButton"
	action_button.name = "ActionButton"
	action_button.pressed.connect(_on_action_pressed)
	rest_button.name = "SleepButton"
	rest_button.pressed.connect(_on_rest_pressed)
	shop_button.pressed.connect(_on_shop_pressed)

	_build_shop_panel(root)
	_connect_gameplay_signals()
	_refresh()


func _build_status_card(root: Control) -> void:
	var status_panel := PanelContainer.new()
	status_panel.name = "StatusCard"
	status_panel.position = Vector2(12.0, 10.0)
	status_panel.size = Vector2(236.0, 96.0)
	status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_panel.add_theme_stylebox_override("panel", _panel_style(PANEL_DARK, PANEL_BORDER))
	root.add_child(status_panel)

	var stack := VBoxContainer.new()
	stack.name = "StatusStack"
	stack.add_theme_constant_override("separation", 2)
	status_panel.add_child(stack)

	var title := Label.new()
	title.text = "HARVEST HAVEN"
	title.add_theme_color_override("font_color", TEXT_GOLD)
	title.add_theme_font_size_override("font_size", 13)
	stack.add_child(title)

	status_label = Label.new()
	status_label.add_theme_color_override("font_color", TEXT_MAIN)
	status_label.add_theme_font_size_override("font_size", 11)
	stack.add_child(status_label)

	clock_weather_label = Label.new()
	clock_weather_label.name = "ClockWeather"
	clock_weather_label.text = "6:00 AM  ·  CLEAR"
	clock_weather_label.add_theme_font_size_override("font_size", 8)
	clock_weather_label.add_theme_color_override("font_color", TEXT_GOLD)
	stack.add_child(clock_weather_label)

	inventory_label = Label.new()
	inventory_label.add_theme_color_override("font_color", TEXT_MUTED)
	inventory_label.add_theme_font_size_override("font_size", 9)
	stack.add_child(inventory_label)

	energy_bar = ProgressBar.new()
	energy_bar.name = "EnergyBar"
	energy_bar.custom_minimum_size = Vector2(208.0, 9.0)
	energy_bar.size = Vector2(208.0, 9.0)
	energy_bar.show_percentage = false
	var energy_background := StyleBoxFlat.new()
	energy_background.bg_color = Color(0.06, 0.09, 0.07, 1.0)
	energy_background.border_color = Color(0.40, 0.48, 0.35, 1.0)
	energy_background.set_border_width_all(1)
	energy_bar.add_theme_stylebox_override("background", energy_background)
	var energy_fill := StyleBoxFlat.new()
	energy_fill.bg_color = Color(0.70, 0.79, 0.40, 1.0)
	energy_fill.set_corner_radius_all(1)
	energy_bar.add_theme_stylebox_override("fill", energy_fill)
	stack.add_child(energy_bar)


func _build_location_tag(root: Control) -> void:
	var location_panel := PanelContainer.new()
	location_panel.name = "LocationTag"
	location_panel.position = Vector2(270.0, 12.0)
	location_panel.size = Vector2(142.0, 27.0)
	location_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	location_panel.add_theme_stylebox_override("panel", _panel_style(PANEL_MID, PANEL_BORDER))
	root.add_child(location_panel)

	var location_label := Label.new()
	location_label.text = "HARVEST FARM"
	location_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	location_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	location_label.add_theme_color_override("font_color", TEXT_MAIN)
	location_label.add_theme_font_size_override("font_size", 10)
	location_panel.add_child(location_label)


func _build_hotbar(root: Control) -> void:
	var hotbar := PanelContainer.new()
	hotbar.name = "Hotbar"
	hotbar.position = Vector2(178.0, 306.0)
	hotbar.size = Vector2(284.0, 44.0)
	hotbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hotbar.add_theme_stylebox_override("panel", _panel_style(PANEL_DARK, PANEL_BORDER))
	root.add_child(hotbar)

	var row := HBoxContainer.new()
	row.name = "HotbarSlots"
	row.add_theme_constant_override("separation", 3)
	hotbar.add_child(row)

	var items: Array[Dictionary] = [
		{"id": "turnip_seed", "title": "SEED"},
		{"id": "turnip", "title": "TURNIP"},
		{"id": "wood", "title": "WOOD"},
		{"id": "stone", "title": "STONE"},
		{"id": "blueberry", "title": "BERRY"},
		{"id": "wild_herb", "title": "HERB"}
	]
	for item in items:
		var item_id: String = str(item["id"])
		var slot := PanelContainer.new()
		slot.name = "Slot_" + item_id
		slot.custom_minimum_size = Vector2(41.0, 37.0)
		slot.size = Vector2(41.0, 37.0)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var slot_style := StyleBoxFlat.new()
		slot_style.bg_color = Color(0.13, 0.19, 0.14, 1.0)
		slot_style.border_color = Color(0.47, 0.53, 0.39, 0.92)
		slot_style.set_border_width_all(1)
		slot_style.set_corner_radius_all(2)
		slot.add_theme_stylebox_override("panel", slot_style)
		row.add_child(slot)

		var column := VBoxContainer.new()
		column.name = "SlotContent"
		column.add_theme_constant_override("separation", 0)
		slot.add_child(column)

		var icon := Control.new()
		icon.name = "Icon"
		icon.set_script(ITEM_ICON_SCRIPT)
		icon.set("item_id", item_id)
		icon.custom_minimum_size = Vector2(22.0, 20.0)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(icon)

		var count_label := Label.new()
		count_label.name = "Count"
		count_label.text = str(item["title"]) + " 00"
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count_label.add_theme_font_size_override("font_size", 7)
		count_label.add_theme_color_override("font_color", TEXT_MAIN)
		column.add_child(count_label)
		_hotbar_counts[item_id] = count_label


func _build_inventory_panel(root: Control) -> void:
	bag_button = Button.new()
	bag_button.name = "BagButton"
	bag_button.text = "BAG"
	bag_button.tooltip_text = "Open your inventory"
	bag_button.anchor_left = 1.0
	bag_button.anchor_right = 1.0
	bag_button.offset_left = -76.0
	bag_button.offset_top = 10.0
	bag_button.offset_right = -12.0
	bag_button.offset_bottom = 42.0
	bag_button.custom_minimum_size = Vector2(64.0, 32.0)
	bag_button.focus_mode = Control.FOCUS_NONE
	bag_button.add_theme_font_size_override("font_size", 10)
	_apply_button_style(bag_button, Color(0.20, 0.31, 0.22), PANEL_BORDER, Color(0.29, 0.41, 0.27))
	bag_button.pressed.connect(_on_bag_pressed)
	root.add_child(bag_button)

	inventory_panel = PanelContainer.new()
	inventory_panel.name = "InventoryPanel"
	inventory_panel.position = Vector2(190.0, 58.0)
	inventory_panel.size = Vector2(260.0, 238.0)
	inventory_panel.visible = false
	inventory_panel.add_theme_stylebox_override("panel", _panel_style(PANEL_DARK, PANEL_BORDER))
	root.add_child(inventory_panel)

	var layout := VBoxContainer.new()
	layout.name = "InventoryLayout"
	layout.add_theme_constant_override("separation", 3)
	inventory_panel.add_child(layout)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 4)
	layout.add_child(title_row)

	var title := Label.new()
	title.text = "TRAVELER'S BAG"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", TEXT_GOLD)
	title.add_theme_font_size_override("font_size", 12)
	title_row.add_child(title)

	var close := Button.new()
	close.name = "BagClose"
	close.text = "X"
	close.custom_minimum_size = Vector2(24.0, 20.0)
	close.focus_mode = Control.FOCUS_NONE
	close.add_theme_font_size_override("font_size", 9)
	_apply_button_style(close, Color(0.20, 0.31, 0.22), PANEL_BORDER, Color(0.29, 0.41, 0.27))
	close.pressed.connect(func() -> void:
		_play_sound("ui")
		inventory_panel.hide()
	)
	title_row.add_child(close)

	inventory_summary_label = Label.new()
	inventory_summary_label.name = "BagSummary"
	inventory_summary_label.text = "0 / 24 slots used"
	inventory_summary_label.add_theme_color_override("font_color", TEXT_MUTED)
	inventory_summary_label.add_theme_font_size_override("font_size", 8)
	layout.add_child(inventory_summary_label)

	var grid := GridContainer.new()
	grid.name = "BagGrid"
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	layout.add_child(grid)

	var inventory := get_node_or_null("/root/Inventory")
	var item_ids: Array = inventory.ITEM_IDS if inventory != null else []
	for slot_index in range(24):
		var item_id: String = str(item_ids[slot_index]) if slot_index < item_ids.size() else ""
		var slot := PanelContainer.new()
		slot.name = "BagSlot_" + (item_id if not item_id.is_empty() else "%02d" % slot_index)
		slot.custom_minimum_size = Vector2(36.0, 39.0)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var slot_style := StyleBoxFlat.new()
		slot_style.bg_color = Color(0.13, 0.19, 0.14, 1.0)
		slot_style.border_color = Color(0.42, 0.49, 0.38, 0.88)
		slot_style.set_border_width_all(1)
		slot_style.set_corner_radius_all(1)
		slot.add_theme_stylebox_override("panel", slot_style)
		grid.add_child(slot)
		_inventory_slots.append(slot)
		_inventory_slot_ids.append(item_id)

		var column := VBoxContainer.new()
		column.name = "SlotContent"
		column.add_theme_constant_override("separation", 0)
		slot.add_child(column)

		if not item_id.is_empty():
			var icon_holder := CenterContainer.new()
			icon_holder.custom_minimum_size = Vector2(28.0, 22.0)
			column.add_child(icon_holder)
			var icon := Control.new()
			icon.name = "Icon"
			icon.set_script(ITEM_ICON_SCRIPT)
			icon.set("item_id", item_id)
			icon.custom_minimum_size = Vector2(20.0, 20.0)
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon_holder.add_child(icon)

		var item_label := Label.new()
		item_label.name = "ItemName"
		item_label.text = _short_item_name(item_id)
		item_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		item_label.add_theme_font_size_override("font_size", 6)
		item_label.add_theme_color_override("font_color", TEXT_MUTED)
		column.add_child(item_label)

		var count_label := Label.new()
		count_label.name = "Count"
		count_label.text = "00"
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count_label.add_theme_font_size_override("font_size", 8)
		count_label.add_theme_color_override("font_color", TEXT_MAIN)
		column.add_child(count_label)


func _short_item_name(item_id: String) -> String:
	match item_id:
		"turnip_seed":
			return "SEED"
		"turnip":
			return "TURN"
		"wood":
			return "WOOD"
		"stone":
			return "STONE"
		"blueberry":
			return "BERRY"
		"wild_herb":
			return "HERB"
		"lake_fish":
			return "FISH"
		_:
			return ""


func _build_message_toast(root: Control) -> void:
	var message_panel := PanelContainer.new()
	message_panel.name = "MessageToast"
	message_panel.position = Vector2(172.0, 263.0)
	message_panel.size = Vector2(208.0, 34.0)
	message_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	message_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.09, 0.15, 0.11, 0.90), Color(0.64, 0.63, 0.45, 0.90)))
	root.add_child(message_panel)

	message_label = Label.new()
	message_label.name = "Message"
	message_label.text = "A new day on the farm."
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.add_theme_font_size_override("font_size", 9)
	message_label.add_theme_color_override("font_color", TEXT_MAIN)
	message_panel.add_child(message_label)


func _connect_gameplay_signals() -> void:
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

	var world := get_parent().get_node_or_null("HarvestFarmWorld/WorldAmbience")
	if world != null and world.has_signal("clock_updated"):
		world.connect("clock_updated", _on_clock_updated)
		_on_clock_updated(str(world.call("get_clock_text")), str(world.call("get_weather_name")))



func _on_clock_updated(clock_text: String, weather_name: String) -> void:
	if clock_weather_label != null:
		clock_weather_label.text = "%s  ·  %s" % [clock_text, weather_name.to_upper()]


func _build_shop_panel(root: Control) -> void:
	shop_panel = PanelContainer.new()
	shop_panel.name = "ShopPanel"
	shop_panel.position = Vector2(390.0, 66.0)
	shop_panel.size = Vector2(236.0, 218.0)
	shop_panel.visible = false
	shop_panel.add_theme_stylebox_override("panel", _panel_style(PANEL_DARK, PANEL_BORDER))
	root.add_child(shop_panel)

	var layout := VBoxContainer.new()
	layout.name = "ShopLayout"
	layout.add_theme_constant_override("separation", 4)
	shop_panel.add_child(layout)

	var title := Label.new()
	title.text = "MABEL'S VILLAGE SHOP"
	title.add_theme_color_override("font_color", TEXT_GOLD)
	title.add_theme_font_size_override("font_size", 12)
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "SEEDS & FARM SUPPLIES"
	subtitle.add_theme_color_override("font_color", TEXT_MUTED)
	subtitle.add_theme_font_size_override("font_size", 8)
	layout.add_child(subtitle)

	var buy_seed := _make_panel_button("Buy turnip seed  ·  5G", layout, "BuySeed")
	var sell_turnip := _make_panel_button("Sell turnip  ·  15G", layout, "SellTurnip")
	var sell_wood := _make_panel_button("Sell wood  ·  4G", layout, "SellWood")
	var sell_stone := _make_panel_button("Sell stone  ·  3G", layout, "SellStone")
	var close := _make_panel_button("Close shop", layout, "CloseShop")
	buy_seed.pressed.connect(func() -> void: _run_transaction(true, "turnip_seed"))
	sell_turnip.pressed.connect(func() -> void: _run_transaction(false, "turnip"))
	sell_wood.pressed.connect(func() -> void: _run_transaction(false, "wood"))
	sell_stone.pressed.connect(func() -> void: _run_transaction(false, "stone"))
	close.pressed.connect(func() -> void:
		_play_sound("ui")
		shop_panel.hide()
	)


func _make_panel_button(label: String, parent: VBoxContainer, node_name: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = label
	button.custom_minimum_size = Vector2(0.0, 29.0)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 10)
	_apply_button_style(button, Color(0.20, 0.31, 0.22), PANEL_BORDER, Color(0.29, 0.41, 0.27))
	parent.add_child(button)
	return button


func _make_button(
	label: String,
	top_left: Vector2,
	bottom_right: Vector2,
	parent: Control,
	is_primary: bool
) -> Button:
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
	button.add_theme_font_size_override("font_size", 12 if is_primary else 10)
	button.custom_minimum_size = Vector2(92.0, 48.0)
	var fill := Color(0.25, 0.38, 0.24) if is_primary else Color(0.17, 0.27, 0.19)
	_apply_button_style(button, fill, PANEL_BORDER, Color(0.34, 0.47, 0.29))
	parent.add_child(button)
	return button


func _apply_button_style(button: Button, fill: Color, border: Color, hover_fill: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = fill
	normal.border_color = border
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(2)
	normal.content_margin_left = 5.0
	normal.content_margin_right = 5.0
	normal.content_margin_top = 3.0
	normal.content_margin_bottom = 3.0
	button.add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = hover_fill
	button.add_theme_stylebox_override("hover", hover)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.11, 0.20, 0.13, 1.0)
	pressed.border_color = TEXT_GOLD
	button.add_theme_stylebox_override("pressed", pressed)

	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(0.14, 0.18, 0.14, 0.88)
	disabled.border_color = Color(0.39, 0.43, 0.34, 0.85)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", TEXT_MAIN)
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.80))
	button.add_theme_color_override("font_pressed_color", TEXT_GOLD)


func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.content_margin_left = 7.0
	style.content_margin_right = 7.0
	style.content_margin_top = 5.0
	style.content_margin_bottom = 5.0
	return style


func _on_action_pressed() -> void:
	_play_sound("ui")
	var player := get_parent().get_node_or_null("Player")
	if player != null and player.has_method("request_interaction"):
		player.request_interaction()


func _on_rest_pressed() -> void:
	var state := get_node_or_null("/root/GameState")
	if state != null and state.advance_day():
		_play_sound("sleep")
		_on_action_result("A new day begins. Your energy is restored.")


func _on_shop_pressed() -> void:
	_play_sound("ui")
	var player := get_parent().get_node_or_null("Player")
	if player == null:
		_on_action_result("The shop is unavailable right now.")
		return
	if player.global_position.distance_to(SHOP_CENTER) > SHOP_INTERACTION_RADIUS:
		_on_action_result("Walk up to Mabel's shop in Bluebell Village.")
		return
	if inventory_panel != null:
		inventory_panel.hide()
	shop_panel.visible = true
	_on_action_result("Mabel: Welcome! Take a look at my goods.")



func _on_bag_pressed() -> void:
	_play_sound("ui")
	if inventory_panel == null:
		return
	if inventory_panel.visible:
		inventory_panel.hide()
	else:
		if shop_panel != null:
			shop_panel.hide()
		inventory_panel.show()
		_refresh()


func _run_transaction(is_buy: bool, item_id: String) -> void:
	_play_sound("ui")
	var economy := get_node_or_null("/root/EconomySystem")
	if economy == null:
		_on_shop_message("The shop is unavailable right now.")
		return
	if is_buy:
		economy.buy_item(item_id, 1)
	else:
		economy.sell_item(item_id, 1)


func _on_shop_message(message: String) -> void:
	if message.begins_with("Bought") or message.begins_with("Sold"):
		_play_sound("coin")
	_on_action_result(message)
	_refresh()


func _on_action_result(message: String) -> void:
	_set_message(message)


func _set_message(message: String) -> void:
	if message_label == null:
		return
	message_label.text = message
	message_label.modulate.a = 1.0
	if _message_tween != null and _message_tween.is_running():
		_message_tween.kill()
	_message_tween = create_tween()
	_message_tween.tween_interval(3.0)
	_message_tween.tween_property(message_label, "modulate:a", 0.72, 0.45)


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

	status_label.text = "DAY %02d     GOLD %dG" % [state.day, state.coins]
	inventory_label.text = "SEEDS %02d   TURNIPS %02d   WOOD %02d" % [
		inventory.get_count("turnip_seed"),
		inventory.get_count("turnip"),
		inventory.get_count("wood")
	]
	if energy_bar != null:
		energy_bar.max_value = state.MAX_ENERGY
		energy_bar.value = state.energy

	for item_id in _hotbar_counts:
		var count_label: Label = _hotbar_counts[item_id]
		count_label.text = "%s %02d" % [_short_item_name(item_id), inventory.get_count(item_id)]
	_refresh_inventory_grid(inventory)



func _refresh_inventory_grid(inventory: Node) -> void:
	if inventory_summary_label != null:
		var saved: Dictionary = inventory.call("export_save_data")
		var items: Dictionary = saved.get("items", {})
		inventory_summary_label.text = "%d / 24 slots used" % items.size()
	for slot_index in range(_inventory_slots.size()):
		var item_id: String = _inventory_slot_ids[slot_index]
		var count_label := _inventory_slots[slot_index].get_node("SlotContent/Count") as Label
		if item_id.is_empty():
			count_label.text = ""
		else:
			count_label.text = "%02d" % inventory.get_count(item_id)


func _play_sound(effect_name: String) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method("play_sfx"):
		audio.call("play_sfx", effect_name)
