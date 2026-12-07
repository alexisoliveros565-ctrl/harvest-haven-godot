extends SceneTree

const CropCatalog = preload("res://scripts/data/crop_catalog.gd")

## End-to-end farm rules run against the actual autoload services.

var passed: int = 0
var failed: int = 0
var observed_soil_tilled: Array[Vector2i] = []
var observed_crop_planted: Array[Dictionary] = []
var observed_crop_watered: Array[Dictionary] = []
var observed_crop_harvested: Array[Dictionary] = []
var observed_crop_growth: Array[Dictionary] = []
var observed_inventory_added: Array[Dictionary] = []
var observed_inventory_removed: Array[Dictionary] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var state := root.get_node("GameState")
	var inventory := root.get_node("Inventory")
	var farming := root.get_node("FarmingSystem")
	var events := root.get_node("EventBus")
	var turnip_definition: Resource = CropCatalog.get_definition("turnip")
	_expect_true("turnip definition loads through the crop catalog", turnip_definition != null)
	if turnip_definition != null:
		_expect_true("turnip definition passes data validation", bool(turnip_definition.call("is_valid_definition")))
		_expect_equal("turnip definition keeps the legacy seed item ID", str(turnip_definition.get("seed_item_id")), "turnip_seed")
		_expect_equal("turnip definition keeps three growth days", int(turnip_definition.get("growth_days")), 3)
		_expect_equal("turnip definition keeps the existing harvest item", str(turnip_definition.get("harvest_item_id")), "turnip")
	_expect_true("unknown crop IDs are not silently mapped to turnips", CropCatalog.get_definition("missing_crop") == null)
	events.connect("soil_tilled", _on_soil_tilled)
	events.connect("crop_planted", _on_crop_planted)
	events.connect("crop_watered", _on_crop_watered)
	events.connect("crop_harvested", _on_crop_harvested)
	events.connect("crop_growth_advanced", _on_crop_growth_advanced)
	events.connect("inventory_item_added", _on_inventory_item_added)
	events.connect("inventory_item_removed", _on_inventory_item_removed)
	state.reset_new_game(100)
	inventory.reset_new_game()
	farming.reset_new_game()

	var crop_cell := Vector2i(8, 23)
	_expect_true("farm field cell is valid", farming.is_valid_plot_cell(crop_cell))
	_expect_false("outside field cell is rejected", farming.interact_at_cell(Vector2i(7, 23)))
	_expect_true("empty plot can be tilled", farming.interact_at_cell(crop_cell))
	_expect_equal("tilled state is stored", farming.get_plot_state(crop_cell), "tilled")
	_expect_equal("global soil-tilled event reports the edited cell", observed_soil_tilled.back(), crop_cell)
	_expect_equal("hoe action spends three energy", state.energy, 97)

	_expect_true("seed can be planted in tilled soil", farming.interact_at_cell(crop_cell))
	_expect_equal("planting consumes one seed", inventory.get_count("turnip_seed"), 9)
	_expect_equal("planted plot state is stored", farming.get_plot_state(crop_cell), "planted")
	_expect_equal("global crop-planted event reports the crop ID", observed_crop_planted.back().get("crop_id"), "turnip")
	_expect_equal("planting emits a global seed-removal event", observed_inventory_removed.back().get("item_id"), "turnip_seed")
	_expect_true("crop can be watered", farming.interact_at_cell(crop_cell))
	_expect_true("crop reports watered state", farming.get_plot_data(crop_cell).get("watered", false))
	_expect_equal("player watering publishes its event source", observed_crop_watered.back().get("source"), "player")
	_expect_false("same crop cannot be watered twice in one day", farming.interact_at_cell(crop_cell))

	state.advance_day()
	_expect_equal("first watered day advances crop growth", farming.get_plot_data(crop_cell).get("days_grown", -1), 1)
	_expect_equal("daily growth publishes the updated growth day", observed_crop_growth.back().get("days_grown"), 1)
	_expect_false("crop needs watering again after day rollover", farming.get_plot_data(crop_cell).get("watered", true))
	_expect_true("crop can be watered on the second day", farming.interact_at_cell(crop_cell))
	state.advance_day()
	_expect_true("crop can be watered on the third day", farming.interact_at_cell(crop_cell))
	state.advance_day()
	_expect_equal("crop becomes ready after three watered days", farming.get_plot_state(crop_cell), "ready")
	_expect_true("final growth event marks the crop ready", bool(observed_crop_growth.back().get("is_ready", false)))

	inventory.remove_item("turnip_seed", inventory.get_count("turnip_seed"))
	inventory.slot_limit = 1
	_expect_true("single wood stack occupies the only inventory slot", inventory.add_item("wood", 1))
	var harvest_events_before_blocked_attempt: int = observed_crop_harvested.size()
	_expect_false("harvest is rejected when inventory has no free slot", farming.interact_at_cell(crop_cell))
	_expect_equal("rejected harvest does not publish a crop-harvested event", observed_crop_harvested.size(), harvest_events_before_blocked_attempt)
	_expect_equal("failed harvest preserves mature crop", farming.get_plot_state(crop_cell), "ready")
	_expect_equal("failed harvest does not delete wood", inventory.get_count("wood"), 1)

	inventory.remove_item("wood", 1)
	var harvest_events_before: int = observed_crop_harvested.size()
	_expect_true("mature crop can be harvested after making room", farming.interact_at_cell(crop_cell))
	_expect_equal("successful harvest publishes one crop event", observed_crop_harvested.size(), harvest_events_before + 1)
	_expect_equal("harvest event reports turnip identity", observed_crop_harvested.back().get("crop_id"), "turnip")
	_expect_equal("harvest event reports one item", observed_crop_harvested.back().get("quantity"), 1)
	_expect_equal("harvest publishes the new inventory stack total", observed_inventory_added.back().get("new_total"), 1)
	_expect_equal("harvest adds one turnip", inventory.get_count("turnip"), 1)
	_expect_equal("harvested plot returns to empty", farming.get_plot_state(crop_cell), "empty")
	_expect_true("empty harvested plot can be tilled again", farming.interact_at_cell(crop_cell))
	_expect_equal("new till action does not duplicate the previous harvest", inventory.get_count("turnip"), 1)

	inventory.slot_limit = 24
	_expect_false("inventory rejects a stack above its limit", inventory.add_item("turnip", 99))
	_expect_equal("rejected stack addition preserves amount", inventory.get_count("turnip"), 1)

	# Rain is a daily gameplay condition, not only a visual particle effect.
	state.reset_new_game(100)
	inventory.reset_new_game()
	farming.reset_new_game()
	events.emit_signal("weather_changed", "clear")
	var rainy_cell := Vector2i(10, 23)
	_expect_true("rain test plot can be tilled", farming.interact_at_cell(rainy_cell))
	_expect_true("rain test plot can be planted", farming.interact_at_cell(rainy_cell))
	_expect_false("new crop is dry before rain", farming.get_plot_data(rainy_cell).get("watered", true))
	var energy_before_rain: int = state.energy
	events.emit_signal("weather_changed", "rain")
	_expect_true("rain automatically waters planted crops", farming.get_plot_data(rainy_cell).get("watered", false))
	_expect_equal("rain watering is distinguished from player watering", observed_crop_watered.back().get("source"), "rain")
	_expect_equal("rain does not consume player energy", state.energy, energy_before_rain)
	state.advance_day()
	_expect_equal("rain-watered crop grows at day rollover", farming.get_plot_data(rainy_cell).get("days_grown", -1), 1)

	farming.reset_new_game()
	inventory.reset_new_game()
	events.emit_signal("weather_changed", "rain")
	var rainy_plant_cell := Vector2i(11, 23)
	_expect_true("rainy-day soil can be tilled", farming.interact_at_cell(rainy_plant_cell))
	_expect_true("seed can be planted during rain", farming.interact_at_cell(rainy_plant_cell))
	_expect_true("seed planted during rain starts watered", farming.get_plot_data(rainy_plant_cell).get("watered", false))
	events.emit_signal("weather_changed", "clear")

	print("Harvest Haven farming tests: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _on_soil_tilled(cell: Vector2i) -> void:
	observed_soil_tilled.append(cell)


func _on_crop_planted(cell: Vector2i, crop_id: String) -> void:
	observed_crop_planted.append({"cell": cell, "crop_id": crop_id})


func _on_crop_watered(cell: Vector2i, crop_id: String, source: String) -> void:
	observed_crop_watered.append({"cell": cell, "crop_id": crop_id, "source": source})


func _on_crop_harvested(cell: Vector2i, crop_id: String, quantity: int) -> void:
	observed_crop_harvested.append({"cell": cell, "crop_id": crop_id, "quantity": quantity})


func _on_crop_growth_advanced(cell: Vector2i, crop_id: String, days_grown: int, is_ready: bool) -> void:
	observed_crop_growth.append({"cell": cell, "crop_id": crop_id, "days_grown": days_grown, "is_ready": is_ready})


func _on_inventory_item_added(item_id: String, amount: int, new_total: int) -> void:
	observed_inventory_added.append({"item_id": item_id, "amount": amount, "new_total": new_total})


func _on_inventory_item_removed(item_id: String, amount: int, remaining: int) -> void:
	observed_inventory_removed.append({"item_id": item_id, "amount": amount, "remaining": remaining})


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
