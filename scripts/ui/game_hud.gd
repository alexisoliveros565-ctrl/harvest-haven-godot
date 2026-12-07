extends CanvasLayer

signal npc_shop_requested(npc_id: String)

## Landscape HUD with a compact status card, item hotbar and tactile pixel-style buttons.

const ITEM_ICON_SCRIPT: Script = preload("res://scripts/ui/pixel_item_icon.gd")
const UI_THEME_SCRIPT: Script = preload("res://scripts/ui/harvest_ui_theme.gd")
const WORLD_MAP_SCRIPT: Script = preload("res://scripts/ui/world_map_view.gd")

const SHOP_CENTER := Vector2(41 * 16 + 8, 10 * 16 + 8)
const SHOP_INTERACTION_RADIUS: float = 80.0
const PANEL_DARK: Color = UI_THEME_SCRIPT.DEEP_FOREST
const PANEL_MID: Color = UI_THEME_SCRIPT.MOSS
const PANEL_BORDER: Color = UI_THEME_SCRIPT.HONEY
const TEXT_MAIN: Color = UI_THEME_SCRIPT.CREAM
const TEXT_MUTED: Color = UI_THEME_SCRIPT.MUTED_TEXT
const TEXT_GOLD: Color = UI_THEME_SCRIPT.HONEY

var status_label: Label
var inventory_label: Label
var journey_label: Label
var clock_weather_label: Label
var message_label: Label
var energy_bar: ProgressBar
var shop_panel: PanelContainer
var commission_panel: PanelContainer
var commission_day_label: Label
var commission_order_title: Label
var commission_description: Label
var commission_progress_label: Label
var commission_reward_label: Label
var commission_status_label: Label
var commission_item_icon: Control
var commission_turn_in_button: Button
var modal_scrim: ColorRect
var shop_currency_label: Label
var shop_close_button: Button
var shop_preview_icon: Control
var shop_preview_description: Label
var _gameplay_buttons: Array[Control] = []
var shop_title_label: Label
var npc_dialogue_panel: PanelContainer
var npc_dialogue_title: Label
var npc_dialogue_message: Label
var npc_shop_button: Button
var _npc_dialogue_id: String = ""
var shop_button: Button
var bag_button: Button
var map_button: Button
var map_panel: PanelContainer
var map_view: Control
var location_label: Label
var inventory_panel: PanelContainer
var inventory_summary_label: Label
var _inventory_slots: Array[PanelContainer] = []
var _inventory_slot_ids: Array[String] = []
var _hotbar_counts: Dictionary = {}
var _message_tween: Tween
var pause_button: Button
var pause_panel: PanelContainer
var pause_settings_panel: PanelContainer
var pause_status_label: Label


func _set_centered_rect(control: Control, rect_size: Vector2, vertical_offset: float = 0.0) -> void:
	control.anchor_left = 0.5
	control.anchor_right = 0.5
	control.anchor_top = 0.5
	control.anchor_bottom = 0.5
	control.offset_left = -rect_size.x * 0.5
	control.offset_right = rect_size.x * 0.5
	control.offset_top = -rect_size.y * 0.5 + vertical_offset
	control.offset_bottom = rect_size.y * 0.5 + vertical_offset


func _set_top_centered_rect(control: Control, rect_size: Vector2, top_margin: float) -> void:
	control.anchor_left = 0.5
	control.anchor_right = 0.5
	control.anchor_top = 0.0
	control.anchor_bottom = 0.0
	control.offset_left = -rect_size.x * 0.5
	control.offset_right = rect_size.x * 0.5
	control.offset_top = top_margin
	control.offset_bottom = top_margin + rect_size.y


func _set_bottom_centered_rect(control: Control, rect_size: Vector2, bottom_margin: float) -> void:
	control.anchor_left = 0.5
	control.anchor_right = 0.5
	control.anchor_top = 1.0
	control.anchor_bottom = 1.0
	control.offset_left = -rect_size.x * 0.5
	control.offset_right = rect_size.x * 0.5
	control.offset_top = -bottom_margin - rect_size.y
	control.offset_bottom = -bottom_margin


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UI_THEME_SCRIPT.get_shared_theme()
	add_child(root)

	_build_status_card(root)
	_build_location_tag(root)
	_build_hotbar(root)
	_build_inventory_panel(root)
	_build_world_map_panel(root)
	_build_npc_dialogue_panel(root)
	_build_commission_panel(root)
	_build_message_toast(root)

	var action_button := _make_button("ACT", Vector2(-120, -132), Vector2(-64, -76), root, true)
	var rest_button := _make_button("REST", Vector2(-188, -132), Vector2(-132, -76), root, false)
	shop_button = _make_button("SHOP", Vector2(-120, -200), Vector2(-64, -144), root, false)
	shop_button.name = "ShopButton"
	action_button.name = "ActionButton"
	action_button.pressed.connect(_on_action_pressed)
	rest_button.name = "SleepButton"
	rest_button.pressed.connect(_on_rest_pressed)
	shop_button.pressed.connect(_on_shop_pressed)

	_build_pause_button(root)
	_build_pause_panel(root)
	_build_pause_settings_panel(root)
	_build_shop_panel(root)
	_build_modal_scrim(root)
	_gameplay_buttons = [action_button, rest_button, shop_button, bag_button, map_button, pause_button]
	_connect_gameplay_signals()
	_refresh()


func _build_status_card(root: Control) -> void:
	var status_panel := PanelContainer.new()
	status_panel.name = "StatusCard"
	status_panel.position = Vector2(12.0, 10.0)
	status_panel.size = Vector2(236.0, 110.0)
	status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_panel.theme_type_variation = &"DarkPanel"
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

	journey_label = Label.new()
	journey_label.name = "JourneyProgress"
	journey_label.add_theme_color_override("font_color", TEXT_GOLD)
	journey_label.add_theme_font_size_override("font_size", 8)
	stack.add_child(journey_label)

	energy_bar = ProgressBar.new()
	energy_bar.name = "EnergyBar"
	energy_bar.custom_minimum_size = Vector2(208.0, 9.0)
	energy_bar.size = Vector2(208.0, 9.0)
	energy_bar.show_percentage = false
	var energy_background := StyleBoxFlat.new()
	energy_background.bg_color = UI_THEME_SCRIPT.DEEP_FOREST
	energy_background.border_color = UI_THEME_SCRIPT.SAGE
	energy_background.set_border_width_all(1)
	energy_bar.add_theme_stylebox_override("background", energy_background)
	var energy_fill := StyleBoxFlat.new()
	energy_fill.bg_color = UI_THEME_SCRIPT.MOSS
	energy_fill.set_corner_radius_all(1)
	energy_bar.add_theme_stylebox_override("fill", energy_fill)
	stack.add_child(energy_bar)


func _build_location_tag(root: Control) -> void:
	var location_panel := PanelContainer.new()
	location_panel.name = "LocationTag"
	location_panel.position = Vector2(270.0, 12.0)
	location_panel.size = Vector2(142.0, 27.0)
	_set_top_centered_rect(location_panel, location_panel.size, 12.0)
	location_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	location_panel.theme_type_variation = &"WoodPanel"
	root.add_child(location_panel)

	location_label = Label.new()
	location_label.name = "LocationName"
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
	_set_bottom_centered_rect(hotbar, hotbar.size, 10.0)
	hotbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hotbar.theme_type_variation = &"DarkPanel"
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
		slot.theme_type_variation = &"SlotPanel"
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
		count_label.add_theme_font_size_override("font_size", 8)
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
	bag_button.offset_left = -56.0
	bag_button.offset_top = 8.0
	bag_button.offset_right = -8.0
	bag_button.offset_bottom = 56.0
	bag_button.custom_minimum_size = Vector2(48.0, 48.0)
	bag_button.focus_mode = Control.FOCUS_NONE
	bag_button.add_theme_font_size_override("font_size", 10)
	_apply_circular_button_style(bag_button, Color(0.20, 0.31, 0.22), PANEL_BORDER, Color(0.29, 0.41, 0.27), 48.0)
	bag_button.add_theme_font_size_override("font_size", 10)
	bag_button.pressed.connect(_on_bag_pressed)
	root.add_child(bag_button)

	map_button = Button.new()
	map_button.name = "MapButton"
	map_button.text = "MAP"
	map_button.tooltip_text = "View discovered places"
	map_button.anchor_left = 1.0
	map_button.anchor_right = 1.0
	map_button.offset_left = -108.0
	map_button.offset_top = 8.0
	map_button.offset_right = -60.0
	map_button.offset_bottom = 56.0
	map_button.custom_minimum_size = Vector2(48.0, 48.0)
	map_button.focus_mode = Control.FOCUS_NONE
	map_button.add_theme_font_size_override("font_size", 10)
	_apply_circular_button_style(map_button, Color(0.20, 0.31, 0.22), PANEL_BORDER, Color(0.29, 0.41, 0.27), 48.0)
	map_button.add_theme_font_size_override("font_size", 10)
	map_button.pressed.connect(_on_map_pressed)
	root.add_child(map_button)

	inventory_panel = PanelContainer.new()
	inventory_panel.name = "InventoryPanel"
	inventory_panel.position = Vector2(144.0, 50.0)
	inventory_panel.size = Vector2(352.0, 260.0)
	_set_centered_rect(inventory_panel, inventory_panel.size)
	inventory_panel.z_index = 20
	inventory_panel.visible = false
	inventory_panel.theme_type_variation = &"ParchmentPanel"
	root.add_child(inventory_panel)

	var layout := VBoxContainer.new()
	layout.name = "InventoryLayout"
	layout.add_theme_constant_override("separation", 3)
	inventory_panel.add_child(layout)

	var title_row := HBoxContainer.new()
	title_row.name = "BagHeader"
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
	close.custom_minimum_size = Vector2(28.0, 28.0)
	close.focus_mode = Control.FOCUS_NONE
	close.add_theme_font_size_override("font_size", 11)
	_apply_circular_button_style(close, Color(0.20, 0.31, 0.22), PANEL_BORDER, Color(0.29, 0.41, 0.27), 28.0)
	close.pressed.connect(func() -> void:
		_close_modal(inventory_panel)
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
		slot.custom_minimum_size = Vector2(46.0, 45.0)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.theme_type_variation = &"SlotPanel"
		grid.add_child(slot)
		_inventory_slots.append(slot)
		_inventory_slot_ids.append(item_id)

		var column := VBoxContainer.new()
		column.name = "SlotContent"
		column.add_theme_constant_override("separation", 0)
		slot.add_child(column)

		if not item_id.is_empty():
			var icon_holder := CenterContainer.new()
			icon_holder.custom_minimum_size = Vector2(34.0, 26.0)
			column.add_child(icon_holder)
			var icon := Control.new()
			icon.name = "Icon"
			icon.set_script(ITEM_ICON_SCRIPT)
			icon.set("item_id", item_id)
			icon.custom_minimum_size = Vector2(24.0, 24.0)
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon_holder.add_child(icon)

		var item_label := Label.new()
		item_label.name = "ItemName"
		item_label.text = _short_item_name(item_id)
		item_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		item_label.add_theme_font_size_override("font_size", 8)
		item_label.add_theme_color_override("font_color", TEXT_MUTED)
		column.add_child(item_label)

		var count_label := Label.new()
		count_label.name = "Count"
		count_label.text = "00"
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count_label.add_theme_font_size_override("font_size", 8)
		count_label.add_theme_color_override("font_color", TEXT_MAIN)
		column.add_child(count_label)



func _build_world_map_panel(root: Control) -> void:
	map_panel = PanelContainer.new()
	map_panel.name = "WorldMapPanel"
	map_panel.position = Vector2(120.0, 48.0)
	map_panel.size = Vector2(400.0, 264.0)
	_set_centered_rect(map_panel, map_panel.size)
	map_panel.z_index = 20
	map_panel.visible = false
	map_panel.theme_type_variation = &"ParchmentPanel"
	root.add_child(map_panel)

	var layout := VBoxContainer.new()
	layout.name = "MapLayout"
	layout.add_theme_constant_override("separation", 4)
	map_panel.add_child(layout)

	var header := HBoxContainer.new()
	header.name = "MapHeader"
	layout.add_child(header)
	var title := Label.new()
	title.name = "MapTitle"
	title.text = "THE BLUEBELL VALLEY"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", TEXT_GOLD)
	title.add_theme_font_size_override("font_size", 12)
	header.add_child(title)

	var close := Button.new()
	close.name = "MapClose"
	close.text = "X"
	close.custom_minimum_size = Vector2(28, 28)
	close.focus_mode = Control.FOCUS_NONE
	close.add_theme_font_size_override("font_size", 11)
	_apply_circular_button_style(close, Color(0.20, 0.31, 0.22), PANEL_BORDER, Color(0.29, 0.41, 0.27), 28.0)
	close.pressed.connect(func() -> void:
		_close_modal(map_panel)
	)
	header.add_child(close)

	map_view = Control.new()
	map_view.name = "WorldMapView"
	map_view.set_script(WORLD_MAP_SCRIPT)
	map_view.custom_minimum_size = Vector2(368, 208)
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(map_view)
	var manager := get_node_or_null("/root/WorldManager")
	if manager != null:
		map_view.call("set_map_data", manager.get_discovered_zones(), "harvest_farm")


func _on_map_pressed() -> void:
	if map_panel == null:
		return
	if map_panel.visible:
		_close_modal(map_panel)
		return
	var manager := get_node_or_null("/root/WorldManager")
	var zone_id := "harvest_farm"
	var game := get_parent()
	if game != null and game.has_method("get_current_zone_id"):
		zone_id = str(game.call("get_current_zone_id"))
	if manager != null and map_view != null:
		map_view.call("set_map_data", manager.get_discovered_zones(), zone_id)
	_open_modal(map_panel)


func set_current_location(zone_id: String) -> void:
	var manager := get_node_or_null("/root/WorldManager")
	var display_name: String = manager.get_zone_name(zone_id) if manager != null else zone_id.replace("_", " ").capitalize()
	if location_label != null:
		location_label.text = display_name.to_upper()
	if map_panel != null and map_panel.visible and manager != null and map_view != null:
		map_view.call("set_map_data", manager.get_discovered_zones(), zone_id)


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



func _build_npc_dialogue_panel(root: Control) -> void:
	npc_dialogue_panel = PanelContainer.new()
	npc_dialogue_panel.name = "NPCDialoguePanel"
	npc_dialogue_panel.position = Vector2(160.0, 166.0)
	npc_dialogue_panel.size = Vector2(320.0, 88.0)
	_set_centered_rect(npc_dialogue_panel, npc_dialogue_panel.size, 30.0)
	npc_dialogue_panel.visible = false
	npc_dialogue_panel.theme_type_variation = &"ParchmentPanel"
	root.add_child(npc_dialogue_panel)

	var layout := VBoxContainer.new()
	layout.name = "NPCDialogueLayout"
	layout.add_theme_constant_override("separation", 3)
	npc_dialogue_panel.add_child(layout)

	var header := HBoxContainer.new()
	header.name = "NPCDialogueHeader"
	layout.add_child(header)
	npc_dialogue_title = Label.new()
	npc_dialogue_title.name = "NPCName"
	npc_dialogue_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	npc_dialogue_title.add_theme_color_override("font_color", TEXT_GOLD)
	npc_dialogue_title.add_theme_font_size_override("font_size", 11)
	header.add_child(npc_dialogue_title)

	var close := Button.new()
	close.name = "NPCDialogueClose"
	close.text = "X"
	close.custom_minimum_size = Vector2(24, 22)
	close.focus_mode = Control.FOCUS_NONE
	close.add_theme_font_size_override("font_size", 9)
	_apply_button_style(close, Color("#81513b"), PANEL_BORDER, Color("#a56849"))
	close.pressed.connect(hide_npc_dialogue)
	header.add_child(close)

	npc_dialogue_message = Label.new()
	npc_dialogue_message.name = "NPCMessage"
	npc_dialogue_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	npc_dialogue_message.add_theme_color_override("font_color", TEXT_MAIN)
	npc_dialogue_message.add_theme_font_size_override("font_size", 9)
	layout.add_child(npc_dialogue_message)

	npc_shop_button = Button.new()
	npc_shop_button.name = "NPCShopButton"
	npc_shop_button.text = "BROWSE GOODS"
	npc_shop_button.custom_minimum_size = Vector2(120, 25)
	npc_shop_button.focus_mode = Control.FOCUS_NONE
	npc_shop_button.add_theme_font_size_override("font_size", 9)
	_apply_button_style(npc_shop_button, Color("#687b4b"), PANEL_BORDER, Color("#80945b"))
	npc_shop_button.pressed.connect(_on_npc_shop_pressed)
	layout.add_child(npc_shop_button)


func show_npc_dialogue(npc_id: String, display_name: String, message: String, has_shop: bool = false) -> void:
	_npc_dialogue_id = npc_id
	if npc_dialogue_title != null:
		npc_dialogue_title.text = display_name.to_upper()
	if npc_dialogue_message != null:
		npc_dialogue_message.text = message
	if npc_shop_button != null:
		npc_shop_button.visible = has_shop
	if inventory_panel != null:
		inventory_panel.hide()
	if shop_panel != null:
		shop_panel.hide()
	if map_panel != null:
		map_panel.hide()
	if commission_panel != null and commission_panel.visible:
		commission_panel.hide()
		_refresh_modal_state()
	if npc_dialogue_panel != null:
		npc_dialogue_panel.show()
	_play_sound("ui")


func hide_npc_dialogue() -> void:
	if npc_dialogue_panel != null:
		npc_dialogue_panel.hide()
	_npc_dialogue_id = ""


func _on_npc_shop_pressed() -> void:
	var npc_id := _npc_dialogue_id
	hide_npc_dialogue()
	npc_shop_requested.emit(npc_id)
	_play_sound("ui")


func open_shop_for_npc(npc_id: String) -> void:
	if shop_panel == null:
		return
	hide_npc_dialogue()
	if inventory_panel != null:
		inventory_panel.hide()
	if map_panel != null:
		map_panel.hide()
	if shop_title_label != null:
		shop_title_label.text = "MABEL'S MARKET" if npc_id == "Mabel" else "VILLAGE MARKET"
	_open_modal(shop_panel)



func _build_pause_button(root: Control) -> void:
	pause_button = Button.new()
	pause_button.name = "PauseButton"
	pause_button.text = "II"
	pause_button.theme_type_variation = &"UtilityButton"
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	# Keep the three utility actions in one predictable, non-overlapping toolbar.
	# At the 640px reference width these 48px controls have 4px gaps:
	# Pause (480-528), Map (532-580), Bag (584-632).
	pause_button.offset_left = -160.0
	pause_button.offset_top = 8.0
	pause_button.offset_right = -112.0
	pause_button.offset_bottom = 56.0
	pause_button.z_index = 5
	pause_button.add_theme_font_size_override("font_size", 11)
	_apply_circular_button_style(
		pause_button,
		Color(0.17, 0.27, 0.19),
		PANEL_BORDER,
		Color(0.34, 0.47, 0.29),
		48.0
	)
	pause_button.tooltip_text = "Pause game"
	pause_button.pressed.connect(_pause_game)
	root.add_child(pause_button)


func _build_pause_panel(root: Control) -> void:
	pause_panel = PanelContainer.new()
	pause_panel.name = "PausePanel"
	pause_panel.position = Vector2(195.0, 65.0)
	pause_panel.size = Vector2(250.0, 230.0)
	_set_centered_rect(pause_panel, pause_panel.size)
	pause_panel.theme_type_variation = &"DarkPanel"
	
	pause_panel.z_index = 20
	pause_panel.visible = false
	root.add_child(pause_panel)

	var layout := VBoxContainer.new()
	layout.name = "PauseLayout"
	layout.add_theme_constant_override("separation", 5)
	pause_panel.add_child(layout)

	var title := Label.new()
	title.name = "PauseTitle"
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", TEXT_GOLD)
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Your valley is taking a break."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 9)
	subtitle.add_theme_color_override("font_color", TEXT_MUTED)
	layout.add_child(subtitle)

	pause_status_label = Label.new()
	pause_status_label.name = "PauseStatusLabel"
	pause_status_label.text = ""
	pause_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_status_label.add_theme_font_size_override("font_size", 8)
	pause_status_label.add_theme_color_override("font_color", TEXT_MUTED)
	layout.add_child(pause_status_label)

	var resume := _make_panel_button("RESUME", layout, "ResumeButton")
	resume.pressed.connect(_resume_game)
	var save := _make_panel_button("SAVE WORLD", layout, "SaveWorldButton")
	save.pressed.connect(_on_pause_save_pressed)
	var audio_settings := _make_panel_button("AUDIO SETTINGS", layout, "AudioSettingsButton")
	audio_settings.pressed.connect(_on_pause_settings_pressed)
	var title_button := _make_panel_button("RETURN TO TITLE", layout, "ReturnToTitleButton")
	title_button.pressed.connect(_on_pause_title_pressed)


func _build_pause_settings_panel(root: Control) -> void:
	pause_settings_panel = PanelContainer.new()
	pause_settings_panel.name = "PauseAudioSettingsPanel"
	pause_settings_panel.position = Vector2(178.0, 48.0)
	pause_settings_panel.size = Vector2(284.0, 264.0)
	_set_centered_rect(pause_settings_panel, pause_settings_panel.size)
	pause_settings_panel.theme_type_variation = &"DarkPanel"
	
	pause_settings_panel.z_index = 21
	pause_settings_panel.visible = false
	root.add_child(pause_settings_panel)

	var layout := VBoxContainer.new()
	layout.name = "PauseAudioSettingsLayout"
	layout.add_theme_constant_override("separation", 7)
	pause_settings_panel.add_child(layout)

	var title := Label.new()
	title.text = "AUDIO SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", TEXT_GOLD)
	layout.add_child(title)

	var settings := get_node_or_null("/root/SettingsManager")
	var master_value: float = float(settings.get("master_volume")) if settings != null else 0.82
	var sfx_value: float = float(settings.get("sfx_volume")) if settings != null else 0.78
	var music_value: float = float(settings.get("music_volume")) if settings != null else 0.64
	_add_pause_volume_control(layout, "MASTER VOLUME", "MasterVolumeSlider", master_value, _on_pause_master_volume_changed)
	_add_pause_volume_control(layout, "SOUND EFFECTS", "SfxVolumeSlider", sfx_value, _on_pause_sfx_volume_changed)
	_add_pause_volume_control(layout, "MUSIC VOLUME", "MusicVolumeSlider", music_value, _on_pause_music_volume_changed)

	var back := _make_panel_button("BACK", layout, "AudioSettingsBackButton")
	back.pressed.connect(_on_pause_settings_back_pressed)


func _add_pause_volume_control(
	parent: Control,
	label_text: String,
	slider_name: String,
	initial_value: float,
	callback: Callable
) -> HSlider:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 1)
	parent.add_child(row)

	var label := Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", TEXT_MAIN)
	row.add_child(label)

	var slider := HSlider.new()
	slider.name = slider_name
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = clampf(initial_value, 0.0, 1.0)
	slider.custom_minimum_size = Vector2(0.0, 20.0)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(callback)
	row.add_child(slider)
	return slider


func _pause_game() -> void:
	if pause_panel == null or get_tree().paused:
		return
	for panel in [shop_panel, inventory_panel, map_panel, commission_panel]:
		if panel != null:
			panel.hide()
	hide_npc_dialogue()
	if pause_settings_panel != null:
		pause_settings_panel.hide()
	pause_panel.show()
	var state := get_node_or_null("/root/GameState")
	if state != null:
		state.call("set_clock_running", false)
	get_tree().paused = true
	_refresh_modal_state()
	_play_sound("ui_open")


func _resume_game() -> void:
	if pause_panel != null:
		pause_panel.hide()
	if pause_settings_panel != null:
		pause_settings_panel.hide()
	if get_tree().paused:
		get_tree().paused = false
	var state := get_node_or_null("/root/GameState")
	if state != null:
		state.call("set_clock_running", true)
	_refresh_modal_state()
	_play_sound("ui_cancel")


func _on_pause_settings_pressed() -> void:
	if pause_panel == null or pause_settings_panel == null:
		return
	pause_panel.hide()
	pause_settings_panel.show()
	_refresh_modal_state()
	_play_sound("ui_open")


func _on_pause_settings_back_pressed() -> void:
	if pause_settings_panel != null:
		pause_settings_panel.hide()
	if pause_panel != null:
		pause_panel.show()
	_refresh_modal_state()
	_play_sound("ui_cancel")


func _on_pause_master_volume_changed(value: float) -> void:
	var settings := get_node_or_null("/root/SettingsManager")
	if settings != null:
		settings.call("set_master_volume", value)


func _on_pause_sfx_volume_changed(value: float) -> void:
	var settings := get_node_or_null("/root/SettingsManager")
	if settings != null:
		settings.call("set_sfx_volume", value)


func _on_pause_music_volume_changed(value: float) -> void:
	var settings := get_node_or_null("/root/SettingsManager")
	if settings != null:
		settings.call("set_music_volume", value)


func _save_pause_game() -> bool:
	var save_service := get_node_or_null("/root/SaveService")
	if save_service == null or not save_service.has_method("save_game"):
		_set_pause_status("SAVE UNAVAILABLE — PLEASE RETRY", false)
		_play_sound("ui_error")
		return false
	var saved: bool = bool(save_service.call("save_game"))
	_set_pause_status("WORLD SAVED SAFELY" if saved else "SAVE FAILED — PLEASE RETRY", saved)
	_play_sound("ui_confirm" if saved else "ui_error")
	return saved


func _set_pause_status(message: String, success: bool) -> void:
	if pause_status_label == null:
		return
	pause_status_label.text = message
	pause_status_label.add_theme_color_override("font_color", TEXT_GOLD if success else UI_THEME_SCRIPT.TERRACOTTA)


func _on_pause_save_pressed() -> void:
	_save_pause_game()


func _on_pause_title_pressed() -> void:
	if not _save_pause_game():
		return
	get_tree().paused = false
	var change_error: Error = get_tree().change_scene_to_file("res://scenes/menu.tscn")
	if change_error != OK:
		_pause_game()
		_set_message("Could not return to the title screen.")


func _build_modal_scrim(root: Control) -> void:
	modal_scrim = ColorRect.new()
	modal_scrim.name = "ModalScrim"
	modal_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal_scrim.color = Color(0.035, 0.050, 0.040, 0.72)
	modal_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	modal_scrim.gui_input.connect(_on_modal_scrim_gui_input)
	modal_scrim.z_index = 10
	modal_scrim.visible = false
	root.add_child(modal_scrim)


func _refresh_modal_state() -> void:
	var modal_open := (
		(inventory_panel != null and inventory_panel.visible)
		or (map_panel != null and map_panel.visible)
		or (shop_panel != null and shop_panel.visible)
		or (commission_panel != null and commission_panel.visible)
		or (pause_panel != null and pause_panel.visible)
		or (pause_settings_panel != null and pause_settings_panel.visible)
	)
	if modal_scrim != null:
		modal_scrim.visible = modal_open
	for control in _gameplay_buttons:
		if is_instance_valid(control):
			control.visible = not modal_open


func _open_modal(panel: PanelContainer) -> void:
	if panel == null:
		return
	hide_npc_dialogue()
	for other in [inventory_panel, map_panel, shop_panel, commission_panel]:
		if other != null and other != panel:
			other.hide()
	panel.show()
	_refresh_modal_state()
	_play_sound("ui_open")


func _close_modal(panel: PanelContainer) -> void:
	if panel == null or not panel.visible:
		return
	panel.hide()
	_refresh_modal_state()
	_play_sound("ui_cancel")


func _close_active_overlay() -> bool:
	if pause_settings_panel != null and pause_settings_panel.visible:
		_on_pause_settings_back_pressed()
		return true
	if pause_panel != null and pause_panel.visible:
		_resume_game()
		return true
	for panel in [shop_panel, inventory_panel, map_panel, commission_panel]:
		if panel != null and panel.visible:
			_close_modal(panel)
			return true
	if npc_dialogue_panel != null and npc_dialogue_panel.visible:
		hide_npc_dialogue()
		_play_sound("ui_cancel")
		return true
	return false


func _is_cancel_event(event: InputEvent) -> bool:
	if event.is_action_pressed("ui_cancel"):
		return true
	if event is InputEventKey and event.pressed and not event.echo:
		return event.keycode == KEY_ESCAPE
	return false


func handle_cancel_input(event: InputEvent) -> bool:
	if not _is_cancel_event(event):
		return false
	if _close_active_overlay():
		return true
	_pause_game()
	return true


func _input(event: InputEvent) -> void:
	if handle_cancel_input(event):
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if handle_cancel_input(event):
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if not _close_active_overlay():
			_pause_game()


func _build_commission_panel(root: Control) -> void:
	commission_panel = PanelContainer.new()
	commission_panel.name = "CommissionPanel"
	commission_panel.position = Vector2(132.0, 62.0)
	commission_panel.size = Vector2(376.0, 236.0)
	_set_centered_rect(commission_panel, commission_panel.size)
	commission_panel.z_index = 22
	commission_panel.visible = false
	commission_panel.theme_type_variation = &"ParchmentPanel"
	
	root.add_child(commission_panel)

	var layout := VBoxContainer.new()
	layout.name = "CommissionLayout"
	layout.add_theme_constant_override("separation", 5)
	commission_panel.add_child(layout)

	var header := HBoxContainer.new()
	header.name = "CommissionHeader"
	header.add_theme_constant_override("separation", 6)
	layout.add_child(header)
	var title := Label.new()
	title.text = "BLUEBELL REQUEST BOARD"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", UI_THEME_SCRIPT.DARK_WOOD)
	title.add_theme_font_size_override("font_size", 13)
	header.add_child(title)
	var close := _make_panel_button("X", header, "CommissionClose")
	close.custom_minimum_size = Vector2(32, 32)
	close.add_theme_font_size_override("font_size", 13)
	_apply_circular_button_style(close, UI_THEME_SCRIPT.TERRACOTTA, UI_THEME_SCRIPT.HONEY, UI_THEME_SCRIPT.TERRACOTTA, 32.0)
	close.pressed.connect(func() -> void:
		_close_modal(commission_panel)
	)

	commission_day_label = Label.new()
	commission_day_label.name = "CommissionDay"
	commission_day_label.text = "DAY 01  ·  TODAY'S REQUEST"
	commission_day_label.add_theme_color_override("font_color", UI_THEME_SCRIPT.MUTED_TEXT)
	commission_day_label.add_theme_font_size_override("font_size", 8)
	layout.add_child(commission_day_label)
	var rule := ColorRect.new()
	rule.color = Color("#b79769")
	rule.custom_minimum_size = Vector2(0, 2)
	layout.add_child(rule)

	var order_card := PanelContainer.new()
	order_card.name = "OrderCard"
	order_card.theme_type_variation = &"ParchmentPanel"
	order_card.custom_minimum_size = Vector2(0, 86)
	
	layout.add_child(order_card)
	var card_row := HBoxContainer.new()
	card_row.name = "OrderRow"
	card_row.add_theme_constant_override("separation", 10)
	order_card.add_child(card_row)
	var icon_holder := CenterContainer.new()
	icon_holder.custom_minimum_size = Vector2(66, 68)
	card_row.add_child(icon_holder)
	var icon_script: Script = preload("res://scripts/ui/pixel_item_icon.gd")
	commission_item_icon = Control.new()
	commission_item_icon.name = "CommissionItemIcon"
	commission_item_icon.set_script(icon_script)
	commission_item_icon.set("item_id", "wood")
	commission_item_icon.set("render_scale", 2.0)
	commission_item_icon.custom_minimum_size = Vector2(52, 52)
	commission_item_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_holder.add_child(commission_item_icon)

	var copy := VBoxContainer.new()
	copy.name = "OrderCopy"
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.add_theme_constant_override("separation", 3)
	card_row.add_child(copy)
	commission_order_title = Label.new()
	commission_order_title.name = "OrderTitle"
	commission_order_title.text = "A Stack of Firewood"
	commission_order_title.add_theme_color_override("font_color", UI_THEME_SCRIPT.DARK_WOOD)
	commission_order_title.add_theme_font_size_override("font_size", 12)
	copy.add_child(commission_order_title)
	commission_description = Label.new()
	commission_description.name = "OrderDescription"
	commission_description.text = "The tavern needs dry timber before tonight's supper rush."
	commission_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	commission_description.add_theme_color_override("font_color", UI_THEME_SCRIPT.WARM_WOOD)
	commission_description.add_theme_font_size_override("font_size", 8)
	copy.add_child(commission_description)

	var info_row := HBoxContainer.new()
	info_row.name = "CommissionInfo"
	info_row.add_theme_constant_override("separation", 8)
	layout.add_child(info_row)
	commission_progress_label = Label.new()
	commission_progress_label.name = "CommissionProgress"
	commission_progress_label.text = "IN YOUR BAG  0 / 4"
	commission_progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	commission_progress_label.add_theme_color_override("font_color", UI_THEME_SCRIPT.DARK_WOOD)
	commission_progress_label.add_theme_font_size_override("font_size", 9)
	info_row.add_child(commission_progress_label)
	commission_reward_label = Label.new()
	commission_reward_label.name = "CommissionReward"
	commission_reward_label.text = "REWARD 40G"
	commission_reward_label.add_theme_color_override("font_color", UI_THEME_SCRIPT.HONEY)
	commission_reward_label.add_theme_font_size_override("font_size", 10)
	info_row.add_child(commission_reward_label)

	commission_status_label = Label.new()
	commission_status_label.name = "CommissionStatus"
	commission_status_label.text = "Bring the requested goods back to this board."
	commission_status_label.add_theme_color_override("font_color", UI_THEME_SCRIPT.MUTED_TEXT)
	commission_status_label.add_theme_font_size_override("font_size", 8)
	layout.add_child(commission_status_label)
	var footer := HBoxContainer.new()
	footer.name = "CommissionFooter"
	footer.add_theme_constant_override("separation", 8)
	layout.add_child(footer)
	var note := Label.new()
	note.text = "One request each day"
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.add_theme_color_override("font_color", UI_THEME_SCRIPT.MUTED_TEXT)
	note.add_theme_font_size_override("font_size", 8)
	footer.add_child(note)
	commission_turn_in_button = _make_panel_button("DELIVER ORDER", footer, "CommissionTurnIn")
	commission_turn_in_button.custom_minimum_size = Vector2(128, 32)
	commission_turn_in_button.add_theme_font_size_override("font_size", 9)
	commission_turn_in_button.pressed.connect(_on_commission_turn_in_pressed)
	_refresh_commission_board()


func open_daily_order_board() -> void:
	if commission_panel == null:
		return
	_open_modal(commission_panel)
	_refresh_commission_board()


func _refresh_commission_board() -> void:
	# Keep hidden UI quiet during world ticks and sleep/day transitions.
	if commission_panel == null or not commission_panel.visible:
		return
	var system := get_node_or_null("/root/CommissionSystem")
	if system == null:
		return
	var order: Dictionary = system.call("get_current_order")
	if order.is_empty():
		return
	var day_number := int(order.get("day", 1))
	var item_id := str(order.get("item_id", "wood"))
	var quantity := int(order.get("quantity", 0))
	var reward := int(order.get("reward", 0))
	var progress := int(system.call("get_progress"))
	var completed := bool(system.call("is_completed_today"))
	var ready_to_deliver := bool(system.call("can_complete"))
	commission_day_label.text = "DAY %02d  ·  TODAY'S REQUEST" % day_number
	commission_order_title.text = str(order.get("title", "Village request"))
	commission_description.text = str(order.get("description", "Bring the requested goods to the market."))
	commission_progress_label.text = "%s IN BAG  %d / %d" % [item_id.replace("_", " ").to_upper(), progress, quantity]
	commission_reward_label.text = "REWARD %dG" % reward
	commission_item_icon.set("item_id", item_id)
	commission_item_icon.queue_redraw()
	commission_turn_in_button.disabled = completed or not ready_to_deliver
	if completed:
		commission_turn_in_button.text = "DONE TODAY"
		commission_status_label.text = "Order delivered! A new request arrives tomorrow."
	elif ready_to_deliver:
		commission_turn_in_button.text = "DELIVER ORDER"
		commission_status_label.text = "Everything is ready. Deliver the goods for your reward."
	else:
		commission_turn_in_button.text = "NOT ENOUGH ITEMS"
		commission_status_label.text = "Collect the missing goods, then return to this board."


func _on_commission_turn_in_pressed() -> void:
	var system := get_node_or_null("/root/CommissionSystem")
	if system == null:
		_set_message("The village board is unavailable right now.")
		return
	var order: Dictionary = system.call("get_current_order")
	if bool(system.call("claim_order")):
		_set_message("Order delivered! %dG added to your purse." % int(order.get("reward", 0)))
	else:
		_set_message("The order could not be delivered. Check your items and coin balance.")
	_refresh()
	_refresh_commission_board()


func _on_modal_scrim_gui_input(event: InputEvent) -> void:
	var pressed := false
	if event is InputEventMouseButton:
		pressed = event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		pressed = event.pressed
	if pressed and _close_active_overlay():
		get_viewport().set_input_as_handled()


func _build_message_toast(root: Control) -> void:
	var message_panel := PanelContainer.new()
	message_panel.name = "MessageToast"
	message_panel.position = Vector2(172.0, 263.0)
	message_panel.size = Vector2(208.0, 34.0)
	_set_bottom_centered_rect(message_panel, message_panel.size, 63.0)
	message_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	message_panel.theme_type_variation = &"DarkPanel"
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
		events.connect("time_changed", _on_time_changed)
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

	var state := get_node_or_null("/root/GameState")
	if state != null:
		if state.has_signal("journey_progress_changed"):
			state.connect("journey_progress_changed", _on_journey_progress_changed)
		_on_time_changed(int(state.clock_minutes), str(state.call("get_clock_text")), bool(state.call("is_night")))
	var world := get_parent().get_node_or_null("HarvestFarmWorld/WorldAmbience")
	if world != null and world.has_signal("clock_updated"):
		world.connect("clock_updated", _on_clock_updated)
		_on_clock_updated(str(world.call("get_clock_text")), str(world.call("get_weather_name")))



func _on_clock_updated(clock_text: String, weather_name: String) -> void:
	var state := get_node_or_null("/root/GameState")
	var condition := weather_name.to_upper()
	if state != null and bool(state.call("is_night")):
		condition = "NIGHT"
	if clock_weather_label != null:
		clock_weather_label.text = "%s  ·  %s" % [clock_text, condition]


func _on_time_changed(_minutes: int, clock_text: String, night: bool) -> void:
	if clock_weather_label != null:
		clock_weather_label.text = "%s  ·  %s" % [clock_text, "NIGHT" if night else "DAY"]


func _build_shop_panel(root: Control) -> void:
	shop_panel = PanelContainer.new()
	shop_panel.name = "ShopPanel"
	shop_panel.position = Vector2(82.0, 42.0)
	shop_panel.size = Vector2(476.0, 276.0)
	_set_centered_rect(shop_panel, shop_panel.size)
	shop_panel.visible = false
	shop_panel.z_index = 20
	shop_panel.theme_type_variation = &"WoodPanel"
	
	root.add_child(shop_panel)

	var layout := VBoxContainer.new()
	layout.name = "ShopLayout"
	layout.add_theme_constant_override("separation", 5)
	shop_panel.add_child(layout)

	var header := HBoxContainer.new()
	header.name = "ShopHeader"
	header.add_theme_constant_override("separation", 8)
	layout.add_child(header)

	shop_title_label = Label.new()
	shop_title_label.name = "ShopTitle"
	shop_title_label.text = "MABEL'S MARKET"
	shop_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_title_label.add_theme_color_override("font_color", TEXT_GOLD)
	shop_title_label.add_theme_font_size_override("font_size", 15)
	header.add_child(shop_title_label)

	shop_currency_label = Label.new()
	shop_currency_label.name = "ShopCurrency"
	shop_currency_label.text = "GOLD 000G"
	shop_currency_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	shop_currency_label.add_theme_color_override("font_color", UI_THEME_SCRIPT.HONEY)
	shop_currency_label.add_theme_font_size_override("font_size", 10)
	header.add_child(shop_currency_label)

	shop_close_button = _make_panel_button("X", header, "ShopClose")
	shop_close_button.custom_minimum_size = Vector2(34, 34)
	shop_close_button.tooltip_text = "Close shop"
	shop_close_button.add_theme_font_size_override("font_size", 15)
	_apply_circular_button_style(shop_close_button, UI_THEME_SCRIPT.TERRACOTTA, Color("#e1b778"), UI_THEME_SCRIPT.TERRACOTTA, 34.0)
	shop_close_button.pressed.connect(func() -> void:
		_close_modal(shop_panel)
	)

	var subtitle := Label.new()
	subtitle.name = "ShopSubtitle"
	subtitle.text = "SEEDS, SUPPLIES & FAIR TRADES"
	subtitle.add_theme_color_override("font_color", TEXT_MUTED)
	subtitle.add_theme_font_size_override("font_size", 8)
	layout.add_child(subtitle)

	var rule := ColorRect.new()
	rule.name = "ShopRule"
	rule.color = Color("#8a6844")
	rule.custom_minimum_size = Vector2(0, 2)
	layout.add_child(rule)

	var columns := HBoxContainer.new()
	columns.name = "ShopColumns"
	columns.add_theme_constant_override("separation", 12)
	layout.add_child(columns)

	var supplies := VBoxContainer.new()
	supplies.name = "ShopSupplies"
	supplies.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	supplies.add_theme_constant_override("separation", 5)
	columns.add_child(supplies)

	var supplies_title := Label.new()
	supplies_title.text = "SUPPLIES"
	supplies_title.add_theme_color_override("font_color", TEXT_GOLD)
	supplies_title.add_theme_font_size_override("font_size", 10)
	supplies.add_child(supplies_title)

	var preview_card := PanelContainer.new()
	preview_card.name = "SeedPreviewCard"
	preview_card.custom_minimum_size = Vector2(0, 78)
	preview_card.theme_type_variation = &"DarkPanel"
	supplies.add_child(preview_card)

	var preview_row := HBoxContainer.new()
	preview_row.name = "SeedPreviewRow"
	preview_row.add_theme_constant_override("separation", 8)
	preview_card.add_child(preview_row)

	var icon_script: Script = preload("res://scripts/ui/pixel_item_icon.gd")
	shop_preview_icon = Control.new()
	shop_preview_icon.name = "TurnipPlantPreview"
	shop_preview_icon.set_script(icon_script)
	shop_preview_icon.set("item_id", "turnip_plant")
	shop_preview_icon.set("render_scale", 3.0)
	shop_preview_icon.custom_minimum_size = Vector2(60, 60)
	preview_row.add_child(shop_preview_icon)

	var preview_copy := VBoxContainer.new()
	preview_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_copy.add_theme_constant_override("separation", 3)
	preview_row.add_child(preview_copy)

	var preview_title := Label.new()
	preview_title.name = "PreviewTitle"
	preview_title.text = "MATURE TURNIP"
	preview_title.add_theme_color_override("font_color", TEXT_GOLD)
	preview_title.add_theme_font_size_override("font_size", 9)
	preview_copy.add_child(preview_title)

	shop_preview_description = Label.new()
	shop_preview_description.name = "PreviewDescription"
	shop_preview_description.text = "A pale root with leafy greens. Grows from the seeds below."
	shop_preview_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shop_preview_description.add_theme_color_override("font_color", UI_THEME_SCRIPT.CREAM)
	shop_preview_description.add_theme_font_size_override("font_size", 8)
	preview_copy.add_child(shop_preview_description)

	var buy_seed := _make_panel_button("TURNIP SEEDS    5G", supplies, "BuySeed")
	buy_seed.custom_minimum_size = Vector2(0, 38)
	buy_seed.add_theme_font_size_override("font_size", 10)

	var stock_note := Label.new()
	stock_note.text = "Plant, water and harvest.\nMabel buys your extra goods."
	stock_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stock_note.add_theme_color_override("font_color", TEXT_MUTED)
	stock_note.add_theme_font_size_override("font_size", 8)
	supplies.add_child(stock_note)

	var sell_column := VBoxContainer.new()
	sell_column.name = "ShopGoods"
	sell_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sell_column.add_theme_constant_override("separation", 4)
	columns.add_child(sell_column)

	var sell_title := Label.new()
	sell_title.text = "SELL YOUR HARVEST"
	sell_title.add_theme_color_override("font_color", TEXT_GOLD)
	sell_title.add_theme_font_size_override("font_size", 10)
	sell_column.add_child(sell_title)

	var goods_grid := GridContainer.new()
	goods_grid.name = "SellGoodsGrid"
	goods_grid.columns = 2
	goods_grid.add_theme_constant_override("h_separation", 5)
	goods_grid.add_theme_constant_override("v_separation", 4)
	sell_column.add_child(goods_grid)

	var sell_turnip := _make_panel_button("TURNIP  15G", goods_grid, "SellTurnip")
	var sell_wood := _make_panel_button("WOOD  4G", goods_grid, "SellWood")
	var sell_stone := _make_panel_button("STONE  3G", goods_grid, "SellStone")
	var sell_blueberry := _make_panel_button("BERRY  8G", goods_grid, "SellBlueberries")
	var sell_herb := _make_panel_button("HERB  6G", goods_grid, "SellWildHerb")
	var sell_fish := _make_panel_button("FISH  20G", goods_grid, "SellLakeFish")
	for button in [sell_turnip, sell_wood, sell_stone, sell_blueberry, sell_herb, sell_fish]:
		button.custom_minimum_size = Vector2(104, 34)
		button.add_theme_font_size_override("font_size", 8)

	var footer := HBoxContainer.new()
	footer.name = "ShopFooter"
	layout.add_child(footer)
	var hint := Label.new()
	hint.text = "Prices are per item"
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.add_theme_color_override("font_color", TEXT_MUTED)
	hint.add_theme_font_size_override("font_size", 8)
	footer.add_child(hint)

	var close := _make_panel_button("CLOSE", footer, "CloseShop")
	close.custom_minimum_size = Vector2(84, 27)
	close.add_theme_font_size_override("font_size", 9)
	close.pressed.connect(func() -> void:
		_close_modal(shop_panel)
	)

	buy_seed.pressed.connect(func() -> void: _run_transaction(true, "turnip_seed"))
	sell_turnip.pressed.connect(func() -> void: _run_transaction(false, "turnip"))
	sell_wood.pressed.connect(func() -> void: _run_transaction(false, "wood"))
	sell_stone.pressed.connect(func() -> void: _run_transaction(false, "stone"))
	sell_blueberry.pressed.connect(func() -> void: _run_transaction(false, "blueberry"))
	sell_herb.pressed.connect(func() -> void: _run_transaction(false, "wild_herb"))
	sell_fish.pressed.connect(func() -> void: _run_transaction(false, "lake_fish"))


func _make_panel_button(label: String, parent: Control, node_name: String) -> Button:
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
	button.custom_minimum_size = Vector2(56.0, 56.0)
	var fill := Color(0.25, 0.38, 0.24) if is_primary else Color(0.17, 0.27, 0.19)
	_apply_circular_button_style(button, fill, PANEL_BORDER, Color(0.34, 0.47, 0.29), 56.0)
	button.add_theme_font_size_override("font_size", 12 if is_primary else 10)
	parent.add_child(button)
	return button


func _make_circle_style(fill: Color, border: Color, diameter: float, pressed: bool = false) -> StyleBoxFlat:
	return UI_THEME_SCRIPT.make_circle_style(fill, border, diameter, pressed)


func _apply_circular_button_style(
	button: Button,
	fill: Color,
	border: Color,
	hover_fill: Color,
	diameter: float
) -> void:
	button.theme_type_variation = &"UtilityButton" if diameter >= 48.0 else &"DangerButton"
	button.add_theme_stylebox_override("normal", _make_circle_style(fill, border, diameter))
	button.add_theme_stylebox_override("hover", _make_circle_style(hover_fill, UI_THEME_SCRIPT.HONEY, diameter))
	button.add_theme_stylebox_override("pressed", _make_circle_style(fill.darkened(0.22), UI_THEME_SCRIPT.HONEY, diameter, true))
	button.add_theme_stylebox_override("disabled", _make_circle_style(Color("#5D6250"), Color("#77715E"), diameter, true))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_color_override("font_color", UI_THEME_SCRIPT.CREAM)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color("#F2D8A6"))
	button.add_theme_color_override("font_disabled_color", UI_THEME_SCRIPT.DISABLED_TEXT)
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.custom_minimum_size = Vector2(diameter, diameter)
	button.focus_mode = Control.FOCUS_NONE


func _apply_button_style(button: Button, _fill: Color, _border: Color, _hover_fill: Color) -> void:
	if not button.has_meta("ui_hover_connected"):
		button.set_meta("ui_hover_connected", true)
		button.mouse_entered.connect(func() -> void:
			_play_sound("ui_hover")
		)
	if button.name.contains("Close") or button.text == "X":
		button.theme_type_variation = &"DangerButton"
	elif button.text in ["DELIVER ORDER", "BUY SEED"]:
		button.theme_type_variation = &"PrimaryButton"
	else:
		button.theme_type_variation = &"SecondaryButton"


func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	return UI_THEME_SCRIPT.make_panel_style(fill, border)


func _on_action_pressed() -> void:
	_play_sound("ui")
	var player := get_parent().get_node_or_null("Player")
	if player != null and player.has_method("queue_interaction_request"):
		player.queue_interaction_request()
	elif player != null and player.has_method("request_interaction"):
		player.request_interaction()


func _on_rest_pressed() -> void:
	var game := get_parent()
	if game == null or not game.has_method("try_sleep"):
		_on_action_result("Sleep is unavailable right now.")
		return
	var result: Variant = game.call("try_sleep")
	if typeof(result) != TYPE_DICTIONARY:
		_on_action_result("Sleep is unavailable right now.")
		return
	if bool(result.get("success", false)):
		_play_sound("sleep")
	_on_action_result(str(result.get("message", "You cannot sleep right now.")))


func _on_shop_pressed() -> void:
	_play_sound("ui")
	var player := get_parent().get_node_or_null("Player")
	if player == null:
		_on_action_result("The shop is unavailable right now.")
		return
	if player.global_position.distance_to(SHOP_CENTER) > SHOP_INTERACTION_RADIUS:
		_on_action_result("Walk up to Mabel's shop in Bluebell Village.")
		return
	open_shop_for_npc("Mabel")
	_on_action_result("Mabel: Welcome! Take a look at my goods.")



func _on_bag_pressed() -> void:
	if inventory_panel == null:
		return
	if inventory_panel.visible:
		_close_modal(inventory_panel)
	else:
		_open_modal(inventory_panel)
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


func _on_journey_progress_changed(_progress: Dictionary) -> void:
	_refresh()


func _refresh() -> void:
	if status_label == null or inventory_label == null:
		return
	var state := get_node_or_null("/root/GameState")
	var inventory := get_node_or_null("/root/Inventory")
	if state == null or inventory == null:
		return

	status_label.text = "DAY %02d   %dG" % [state.day, state.coins]
	if journey_label != null:
		var journey: Dictionary = state.call("get_journey_progress")
		if bool(journey.get("chapter_complete", false)):
			journey_label.text = "VALLEY STEWARD  ·  FREE PLAY"
		else:
			journey_label.text = "GOALS  T %d/%d  O %d/%d  A %d/%d" % [
				int(journey.get("turnips", 0)), int(journey.get("turnip_goal", 10)),
				int(journey.get("orders", 0)), int(journey.get("order_goal", 3)),
				int(journey.get("regions", 0)), int(journey.get("region_goal", 5))
			]
	if shop_currency_label != null:
		shop_currency_label.text = "GOLD %dG" % state.coins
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
	_refresh_commission_board()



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
