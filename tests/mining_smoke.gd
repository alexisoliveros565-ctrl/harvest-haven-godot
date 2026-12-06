extends SceneTree

## Stonefall Mine activity and persistence integration tests.
## Run with: godot --headless --path . --script res://tests/mining_smoke.gd

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var mining := root.get_node_or_null("MiningSystem")
	_expect(mining != null, "MiningSystem is registered as a persistent activity service")
	if mining == null:
		_finish()
		return

	var state := root.get_node_or_null("GameState")
	var inventory := root.get_node_or_null("Inventory")
	_expect(state != null and inventory != null, "mining uses the existing game state and inventory")
	if state == null or inventory == null:
		_finish()
		return

	mining.call("reset_new_game")
	state.call("reset_new_game", 100)
	inventory.call("reset_new_game")
	var first_node := Vector2i(22, 17)
	_expect_true(bool(mining.call("is_resource_cell", first_node)), "Stonefall Mine contains authored mineable veins")
	_expect_false(bool(mining.call("mine_at_cell", "bluebell_lake", first_node)), "mining is unavailable outside Stonefall Mine")
	_expect_false(bool(mining.call("mine_at_cell", "stonefall_mine", Vector2i(21, 17))), "ordinary mine floor is not mineable")
	_expect_equal("invalid mining attempts do not spend energy", int(state.get("energy")), 100)

	_expect_equal("fresh vein starts with three strikes", int(mining.call("get_hits_remaining", first_node)), 3)
	_expect_true(bool(mining.call("mine_at_cell", "stonefall_mine", first_node)), "first pickaxe strike succeeds")
	_expect_equal("first strike cracks the vein", int(mining.call("get_hits_remaining", first_node)), 2)
	_expect_equal("first strike consumes two energy", int(state.get("energy")), 98)
	_expect_equal("partial mining does not grant stone early", int(inventory.call("get_count", "stone")), 0)
	_expect_true(bool(mining.call("mine_at_cell", "stonefall_mine", first_node)), "second pickaxe strike succeeds")
	_expect_equal("second strike leaves one hit", int(mining.call("get_hits_remaining", first_node)), 1)
	_expect_true(bool(mining.call("mine_at_cell", "stonefall_mine", first_node)), "final pickaxe strike succeeds")
	_expect_equal("completed vein yields three stone", int(inventory.call("get_count", "stone")), 3)
	_expect_equal("completed vein is depleted", int(mining.call("get_hits_remaining", first_node)), 0)
	_expect_false(bool(mining.call("mine_at_cell", "stonefall_mine", first_node)), "depleted vein cannot be mined twice")
	_expect_equal("repeat mining cannot duplicate stone", int(inventory.call("get_count", "stone")), 3)

	var saved_data: Dictionary = mining.call("export_save_data")
	_expect_true("mining node damage and depletion validate for saving", bool(mining.call("validate_save_data", saved_data)))
	var invalid_data := saved_data.duplicate(true)
	invalid_data["nodes"]["999,999"] = {"hits_remaining": 1, "depleted_day": -1}
	_expect_false(bool(mining.call("validate_save_data", invalid_data)), "unknown mining cells are rejected by save validation")
	mining.call("reset_new_game")
	_expect_true(bool(mining.call("apply_save_data", saved_data)), "depleted veins are restored from a valid save")
	_expect_equal("loaded depleted vein remains unavailable", int(mining.call("get_hits_remaining", first_node)), 0)

	state.call("advance_day")
	_expect_equal("depleted vein remains unavailable before regrow day", int(mining.call("get_hits_remaining", first_node)), 0)
	state.call("advance_day")
	_expect_equal("depleted vein regrows after two days", int(mining.call("get_hits_remaining", first_node)), 3)

	# Filling the final stack after the first two strikes must not consume the last strike energy.
	var full_bag_node := Vector2i(47, 16)
	_expect_true(bool(mining.call("mine_at_cell", "stonefall_mine", full_bag_node)), "second vein accepts first strike")
	_expect_true(bool(mining.call("mine_at_cell", "stonefall_mine", full_bag_node)), "second vein accepts second strike")
	inventory.call("reset_new_game")
	inventory.call("add_item", "stone", 99)
	var energy_before_full_stack: int = int(state.get("energy"))
	_expect_false(bool(mining.call("mine_at_cell", "stonefall_mine", full_bag_node)), "final strike is rejected when the stone stack is full")
	_expect_equal("full-stack rejection preserves energy", int(state.get("energy")), energy_before_full_stack)
	_expect_equal("full-stack rejection preserves final hit", int(mining.call("get_hits_remaining", full_bag_node)), 1)
	_expect_equal("full-stack rejection preserves stone total", int(inventory.call("get_count", "stone")), 99)

	_finish()


func _finish() -> void:
	print("Harvest Haven mining tests: %d passed, %d failed." % [passed, failed])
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
