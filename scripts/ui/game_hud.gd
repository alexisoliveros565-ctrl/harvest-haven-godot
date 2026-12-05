extends CanvasLayer

## Compact landscape HUD. It displays authoritative shared state only.

var status_label: Label


func _ready() -> void:
	var root := Control.new()
	root.name = "HUDRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var panel := PanelContainer.new()
	panel.position = Vector2(12, 10)
	panel.size = Vector2(220, 62)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.19, 0.14, 0.90)
	style.border_color = Color(0.77, 0.72, 0.55, 0.88)
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)

	status_label = Label.new()
	status_label.add_theme_color_override("font_color", Color(0.96, 0.92, 0.79))
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.text = "HARVEST HAVEN"
	panel.add_child(status_label)

	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.connect("coins_changed", _on_state_changed)
		events.connect("energy_changed", _on_state_changed)
		events.connect("day_changed", _on_state_changed)
	_refresh()


func _on_state_changed(_value: int, _delta: int) -> void:
	_refresh()


func _refresh() -> void:
	var state := get_node_or_null("/root/GameState")
	if state == null or status_label == null:
		return
	status_label.text = "HARVEST HAVEN\nDAY %02d    COINS %03d    ENERGY %03d" % [state.day, state.coins, state.energy]
