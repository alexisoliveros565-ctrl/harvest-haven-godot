extends SceneTree

## End-to-end farm rules run against the actual autoload services.

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var state := root.get_node("GameState")
	var inventory := root.get_node("Inventory")
	var farming := root.get_node("FarmingSystem")
	state.reset_new_game(100)
	inventory.reset_new_game()
	farming.reset_new_game()

	var crop_cell := Vector2i(8, 23)
	_expect_true("farm field cell is valid", farming.is_valid_plot_cell(crop_cell))
	_expect_false("outside field cell is rejected", farming.interact_at_cell(Vector2i(7, 23)))
	_expect_true("empty plot can be tilled", farming.interact_at_cell(crop_cell))
	_expect_equal("tilled state is stored", farming.get_plot_state(crop_cell), "tilled")
	_expect_equal("hoe action spends three energy", state.energy, 97)

	_expect_true("seed can be planted in tilled soil", farming.interact_at_cell(crop_cell))
	_expect_equal("planting consumes one seed", inventory.get_count("turnip_seed"), 9)
	_expect_equal("planted plot state is stored", farming.get_plot_state(crop_cell), "planted")
	_expect_true("crop can be watered", farming.interact_at_cell(crop_cell))
	_expect_true("crop reports watered state", farming.get_plot_data(crop_cell).get("watered", false))
	_expect_false("same crop cannot be watered twice in one day", farming.interact_at_cell(crop_cell))

	state.advance_day()
	_expect_equal("first watered day advances crop growth", farming.get_plot_data(crop_cell).get("days_grown", -1), 1)
	_expect_false("crop needs watering again after day rollover", farming.get_plot_data(crop_cell).get("watered", true))
	_expect_true("crop can be watered on the second day", farming.interact_at_cell(crop_cell))
	state.advance_day()
	_expect_true("crop can be watered on the third day", farming.interact_at_cell(crop_cell))
	state.advance_day()
	_expect_equal("crop becomes ready after three watered days", farming.get_plot_state(crop_cell), "ready")

	inventory.remove_item("turnip_seed", inventory.get_count("turnip_seed"))
	inventory.slot_limit = 1
	_expect_true("single wood stack occupies the only inventory slot", inventory.add_item("wood", 1))
	_expect_false("harvest is rejected when inventory has no free slot", farming.interact_at_cell(crop_cell))
	_expect_equal("failed harvest preserves mature crop", farming.get_plot_state(crop_cell), "ready")
	_expect_equal("failed harvest does not delete wood", inventory.get_count("wood"), 1)

	inventory.remove_item("wood", 1)
	_expect_true("mature crop can be harvested after making room", farming.interact_at_cell(crop_cell))
	_expect_equal("harvest adds one turnip", inventory.get_count("turnip"), 1)
	_expect_equal("harvested plot returns to empty", farming.get_plot_state(crop_cell), "empty")
	_expect_true("empty harvested plot can be tilled again", farming.interact_at_cell(crop_cell))
	_expect_equal("new till action does not duplicate the previous harvest", inventory.get_count("turnip"), 1)

	inventory.slot_limit = 24
	_expect_false("inventory rejects a stack above its limit", inventory.add_item("turnip", 99))
	_expect_equal("rejected stack addition preserves amount", inventory.get_count("turnip"), 1)

	# Rain is a daily gameplay condition, not only a visual particle effect.
	var events := root.get_node("EventBus")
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
