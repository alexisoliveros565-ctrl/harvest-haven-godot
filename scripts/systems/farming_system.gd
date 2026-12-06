extends Node

const GameRules = preload("res://scripts/core/game_rules.gd")
const CropCatalog = preload("res://scripts/data/crop_catalog.gd")
const STARTER_CROP: Resource = CropCatalog.STARTER_CROP

## Data-driven crop lifecycle. World rendering listens to plot_changed; the
## farming rules do not depend on TileMap nodes or UI nodes.

signal plot_changed(cell: Vector2i, plot_data: Dictionary)
signal plot_removed(cell: Vector2i)
signal plots_reset
signal action_result(message: String)

const MIN_PLOT: Vector2i = GameRules.FARM_MIN_CELL
const MAX_PLOT: Vector2i = GameRules.FARM_MAX_CELL

var _plots: Dictionary = {}
var _is_raining: bool = false


func _ready() -> void:
	var events := get_node_or_null("/root/EventBus")
	if events != null:
		if not events.is_connected("day_changed", _on_day_changed):
			events.connect("day_changed", _on_day_changed)
		if not events.is_connected("weather_changed", _on_weather_changed):
			events.connect("weather_changed", _on_weather_changed)


func reset_new_game() -> void:
	_plots.clear()
	_is_raining = false
	plots_reset.emit()


func is_valid_plot_cell(cell: Vector2i) -> bool:
	return (
		cell.x >= MIN_PLOT.x and cell.x <= MAX_PLOT.x
		and cell.y >= MIN_PLOT.y and cell.y <= MAX_PLOT.y
	)


func get_plot_data(cell: Vector2i) -> Dictionary:
	return _plots.get(_cell_key(cell), {}).duplicate(true)


func get_plot_state(cell: Vector2i) -> String:
	return str(_plots.get(_cell_key(cell), {}).get("state", "empty"))


func interact_at_cell(cell: Vector2i) -> bool:
	if not is_valid_plot_cell(cell):
		action_result.emit("This ground is not part of your crop field.")
		return false

	var key := _cell_key(cell)
	var plot: Dictionary = _plots.get(key, {})
	var state := str(plot.get("state", "empty"))

	match state:
		"empty":
			if not _spend_energy(GameRules.COST_TILL):
				return _not_enough_energy()
			_set_plot(cell, {
				"state": "tilled",
				"crop_id": "",
				"days_grown": 0,
				"watered": false
			})
			_emit_global_event(&"soil_tilled", [cell])
			action_result.emit("Soil prepared. Plant %s seed next." % str(STARTER_CROP.get("display_name")).to_lower())
			return true

		"tilled":
			var inventory := get_node_or_null("/root/Inventory")
			var seed_item_id := str(STARTER_CROP.get("seed_item_id"))
			var crop_id := str(STARTER_CROP.get("crop_id"))
			var crop_name := str(STARTER_CROP.get("display_name"))
			if inventory == null or not inventory.has_item(seed_item_id, 1):
				action_result.emit("You need a %s seed." % crop_name.to_lower())
				return false
			if not _spend_energy(GameRules.COST_PLANT):
				return _not_enough_energy()
			if not inventory.remove_item(seed_item_id, 1):
				action_result.emit("Could not use the seed.")
				return false
			plot["state"] = "planted"
			plot["crop_id"] = crop_id
			plot["days_grown"] = 0
			plot["watered"] = _is_raining
			_set_plot(cell, plot)
			_emit_global_event(&"crop_planted", [cell, crop_id])
			if _is_raining:
				_emit_global_event(&"crop_watered", [cell, crop_id, "rain"])
				action_result.emit("%s planted in the rain. Nature watered it for you." % crop_name)
			else:
				action_result.emit("%s seed planted. Water it each day." % crop_name)
			return true

		"planted":
			if bool(plot.get("watered", false)):
				action_result.emit("This crop is already watered today.")
				return false
			if not _spend_energy(GameRules.COST_WATER):
				return _not_enough_energy()
			plot["watered"] = true
			_set_plot(cell, plot)
			_emit_global_event(&"crop_watered", [cell, str(plot.get("crop_id", "")), "player"])
			action_result.emit("Crop watered. It will grow after the day ends.")
			return true

		"ready":
			var inventory := get_node_or_null("/root/Inventory")
			var crop_id := str(plot.get("crop_id", ""))
			var crop_definition: Resource = CropCatalog.get_definition(crop_id)
			if crop_definition == null or not bool(crop_definition.call("is_valid_definition")):
				action_result.emit("This crop has no valid definition.")
				return false
			var harvest_item_id := str(crop_definition.get("harvest_item_id"))
			var harvest_quantity := int(crop_definition.get("harvest_quantity"))
			if inventory == null or not inventory.can_add_item(harvest_item_id, harvest_quantity):
				action_result.emit("Your inventory is full. Make room before harvesting.")
				return false
			if not _spend_energy(GameRules.COST_HARVEST):
				return _not_enough_energy()
			if not inventory.add_item(harvest_item_id, harvest_quantity):
				action_result.emit("Could not add the harvest to your inventory.")
				return false
			_plots.erase(key)
			plot_removed.emit(cell)
			_emit_global_event(&"crop_harvested", [cell, crop_id, harvest_quantity])
			var game_state := get_node_or_null("/root/GameState")
			if crop_id == CropCatalog.STARTER_CROP_ID and game_state != null and game_state.has_method("record_turnip_harvested"):
				game_state.call("record_turnip_harvested", harvest_quantity)
			action_result.emit("%s harvested. Nice work!" % str(crop_definition.get("display_name")))
			return true

		_:
			action_result.emit("This plot has an unknown state.")
			return false


func advance_growth_for_new_day() -> void:
	for key in _plots.keys():
		var plot: Dictionary = _plots[key]
		if str(plot.get("state", "")) != "planted":
			continue
		if not bool(plot.get("watered", false)):
			continue

		var crop_id := str(plot.get("crop_id", ""))
		var crop_definition: Resource = CropCatalog.get_definition(crop_id)
		if crop_definition == null or not bool(crop_definition.call("is_valid_definition")):
			continue
		var growth_days := int(crop_definition.get("growth_days"))
		plot["days_grown"] = mini(int(plot.get("days_grown", 0)) + 1, growth_days)
		plot["watered"] = false
		if int(plot["days_grown"]) >= growth_days:
			plot["state"] = "ready"
		_plots[key] = plot
		var cell := _key_to_cell(key)
		plot_changed.emit(cell, plot.duplicate(true))
		_emit_global_event(&"crop_growth_advanced", [cell, crop_id, int(plot.get("days_grown", 0)), str(plot.get("state", "")) == "ready"])


func export_save_data() -> Dictionary:
	return {"plots": _plots.duplicate(true)}


func validate_save_data(data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY:
		return false
	var plot_data: Variant = data.get("plots")
	if typeof(plot_data) != TYPE_DICTIONARY:
		return false
	if plot_data.size() > 35:
		return false

	for key in plot_data:
		if typeof(key) != TYPE_STRING:
			return false
		var cell := _key_to_cell(key)
		if not is_valid_plot_cell(cell) or _cell_key(cell) != key:
			return false
		var entry: Variant = plot_data[key]
		if typeof(entry) != TYPE_DICTIONARY:
			return false
		var state := str(entry.get("state", ""))
		if not ["tilled", "planted", "ready"].has(state):
			return false
		var crop_id: Variant = entry.get("crop_id")
		var days_value: Variant = _as_integer(entry.get("days_grown"))
		var watered: Variant = entry.get("watered")
		if typeof(crop_id) != TYPE_STRING or typeof(watered) != TYPE_BOOL or days_value == null:
			return false
		var days := int(days_value)
		if state == "tilled":
			if crop_id != "" or days != 0 or watered:
				return false
		else:
			var crop_definition: Resource = CropCatalog.get_definition(str(crop_id))
			if crop_definition == null or not bool(crop_definition.call("is_valid_definition")):
				return false
			var growth_days := int(crop_definition.get("growth_days"))
			if days < 0 or days > growth_days:
				return false
			if state == "planted" and days >= growth_days:
				return false
			if state == "ready" and (days != growth_days or watered):
				return false
	return true


func apply_save_data(data: Variant) -> bool:
	if not validate_save_data(data):
		return false

	_plots = data["plots"].duplicate(true)
	if _is_raining:
		for key in _plots.keys():
			var plot: Dictionary = _plots[key]
			if str(plot.get("state", "")) == "planted":
				plot["watered"] = true
				_plots[key] = plot
	plots_reset.emit()
	for key in _plots:
		plot_changed.emit(_key_to_cell(key), _plots[key].duplicate(true))
	return true


func _on_weather_changed(weather_name: String) -> void:
	_is_raining = weather_name == "rain"
	if not _is_raining:
		return
	# Rain irrigates growing crops without using player energy.
	for key in _plots.keys():
		var plot: Dictionary = _plots[key]
		if str(plot.get("state", "")) != "planted" or bool(plot.get("watered", false)):
			continue
		plot["watered"] = true
		_plots[key] = plot
		var cell := _key_to_cell(key)
		plot_changed.emit(cell, plot.duplicate(true))
		_emit_global_event(&"crop_watered", [cell, str(plot.get("crop_id", "")), "rain"])


func is_raining() -> bool:
	return _is_raining


func _on_day_changed(_new_day: int, _previous_day: int) -> void:
	advance_growth_for_new_day()


func _set_plot(cell: Vector2i, plot: Dictionary) -> void:
	_plots[_cell_key(cell)] = plot.duplicate(true)
	plot_changed.emit(cell, plot.duplicate(true))


func _emit_global_event(signal_name: StringName, arguments: Array = []) -> void:
	var event_bus := get_node_or_null("/root/EventBus")
	if event_bus == null or not event_bus.has_signal(signal_name):
		return
	var call_arguments: Array = [signal_name]
	call_arguments.append_array(arguments)
	event_bus.callv("emit_signal", call_arguments)


func _spend_energy(amount: int) -> bool:
	var state := get_node_or_null("/root/GameState")
	return state != null and state.spend_energy(amount)


func _not_enough_energy() -> bool:
	action_result.emit("You are too tired. Rest before doing more farm work.")
	return false


func _cell_key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]


func _key_to_cell(key: String) -> Vector2i:
	var parts := key.split(",")
	if parts.size() != 2:
		return Vector2i(-999, -999)
	return Vector2i(int(parts[0]), int(parts[1]))


func _as_integer(value: Variant) -> Variant:
	if typeof(value) == TYPE_INT:
		return value
	if typeof(value) != TYPE_FLOAT:
		return null
	var number: float = float(value)
	if not is_finite(number) or number != floor(number):
		return null
	return int(number)
