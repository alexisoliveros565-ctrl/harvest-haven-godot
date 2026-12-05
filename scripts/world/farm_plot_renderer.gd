extends Node2D

## Small pixel-style state overlay for the prepared farm plots.
## All crop state comes from FarmingSystem; visuals never own gameplay data.

const TILE_SIZE: int = 16
var _plots: Dictionary = {}


func _ready() -> void:
	z_index = 2
	var farming := get_node_or_null("/root/FarmingSystem")
	if farming == null:
		return
	var saved: Dictionary = farming.call("export_save_data")
	_plots = saved.get("plots", {}).duplicate(true)
	farming.connect("plot_changed", _on_plot_changed)
	farming.connect("plot_removed", _on_plot_removed)
	farming.connect("plots_reset", _on_plots_reset)
	queue_redraw()


func _draw() -> void:
	for key in _plots:
		var cell := _key_to_cell(key)
		var plot: Dictionary = _plots[key]
		var origin := Vector2(cell) * TILE_SIZE
		var state := str(plot.get("state", ""))
		var soil := Color(0.32, 0.20, 0.13)
		if bool(plot.get("watered", false)):
			soil = Color(0.20, 0.22, 0.19)
		draw_rect(Rect2(origin + Vector2(1, 1), Vector2(14, 14)), soil)

		if state == "planted" or state == "ready":
			var center := origin + Vector2(8, 9)
			var growth := int(plot.get("days_grown", 0))
			var stem_height := 3 + growth * 2
			draw_rect(Rect2(center + Vector2(-1, -stem_height), Vector2(2, stem_height)), Color(0.38, 0.65, 0.30))
			draw_rect(Rect2(center + Vector2(-4, -stem_height + 2), Vector2(3, 2)), Color(0.48, 0.74, 0.34))
			draw_rect(Rect2(center + Vector2(1, -stem_height + 1), Vector2(3, 2)), Color(0.39, 0.67, 0.29))
			if state == "ready":
				draw_rect(Rect2(center + Vector2(-3, -7), Vector2(6, 4)), Color(0.90, 0.76, 0.38))
				draw_rect(Rect2(center + Vector2(-2, -8), Vector2(4, 2)), Color(0.96, 0.86, 0.53))

		if bool(plot.get("watered", false)):
			draw_rect(Rect2(origin + Vector2(3, 12), Vector2(2, 1)), Color(0.47, 0.70, 0.84))
			draw_rect(Rect2(origin + Vector2(11, 3), Vector2(2, 1)), Color(0.47, 0.70, 0.84))


func _on_plot_changed(cell: Vector2i, plot_data: Dictionary) -> void:
	_plots["%d,%d" % [cell.x, cell.y]] = plot_data.duplicate(true)
	queue_redraw()


func _on_plot_removed(cell: Vector2i) -> void:
	_plots.erase("%d,%d" % [cell.x, cell.y])
	queue_redraw()


func _on_plots_reset() -> void:
	_plots.clear()
	queue_redraw()


func _key_to_cell(key: String) -> Vector2i:
	var parts := key.split(",")
	if parts.size() != 2:
		return Vector2i.ZERO
	return Vector2i(int(parts[0]), int(parts[1]))
