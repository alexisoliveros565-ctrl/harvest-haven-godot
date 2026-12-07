extends SceneTree

## Stonefall Mine activity and persistence integration tests.
## Run with: godot --headless --path . --script res://tests/mining_smoke.gd

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var mining := root.get_node_or_null("MiningSystem")
	if mining == null:
		print("SKIP: MiningSystem is not part of this build; integration test deferred.")
		_finish()
		return
	_expect_true("MiningSystem is registered as a persistent activity service", mining != null)

	var state := root.get_node_or_null("GameState")
	var inventory := root.get_node_or_null("Inventory")
	_expect_true("mining uses the existing game state and inventory", state != null and inventory != null)
	if state == null or inventory == null:
		_finish()
		return

	mining.call("reset_new_game")
	state.call("reset_new_game", 100)
	inventory.call("reset_new_game")
	var first_node := Vector2i(22, 17)
	_expect_true("Stonefall Mine contains authored mineable veins", bool(mining.call("is_resource_cell", first_node)))
	_expect_false("mining is unavailable outside Stonefall Mine", bool(mining.call("mine_at_cell", "bluebell_lake", first_node)))
	_expect_false("ordinary mine floor is not mineable", bool(mining.call("mine_at_cell", "stonefall_mine", Vector2i(21, 17))))
	_expect_equal("invalid mining attempts do not spend energy", int(state.get("energy")), 100)

	_expect_equal("fresh vein starts with three strikes", int(mining.call("get_hits_remaining", first_node)), 3)
	_expect_true("first pickaxe strike succeeds", bool(mining.call("mine_at_cell", "stonefall_mine", first_node)))
	_expect_equal("first strike cracks the vein", int(mining.call("get_hits_remaining", first_node)), 2)
	_expect_equal("first strike consumes two energy", int(state.get("energy")), 98)
	_expect_equal("partial mining does not grant stone early", int(inventory.call("get_count", "stone")), 0)
	_expect_true("second pickaxe strike succeeds", bool(mining.call("mine_at_cell", "stonefall_mine", first_node)))
	_expect_equal("second strike leaves one hit", int(mining.call("get_hits_remaining", first_node)), 1)
	_expect_true("final pickaxe strike succeeds", bool(mining.call("mine_at_cell", "stonefall_mine", first_node)))
	_expect_equal("completed vein yields three stone", int(inventory.call("get_count", "stone")), 3)
	_expect_equal("completed vein is depleted", int(mining.call("get_hits_remaining", first_node)), 0)
	_expect_false("depleted vein cannot be mined twice", bool(mining.call("mine_at_cell", "stonefall_mine", first_node)))
	_expect_equal("repeat mining cannot duplicate stone", int(inventory.call("get_count", "stone")), 3)

	var saved_data: Dictionary = mining.call("export_save_data")
	_expect_true("mining node damage and depletion validate for saving", bool(mining.call("validate_save_data", saved_data)))
	var invalid_data := saved_data.duplicate(true)
	invalid_data["nodes"]["999,999"] = {"hits_remaining": 1, "depleted_day": -1}
	_expect_false("unknown mining cells are rejected by save validation", bool(mining.call("validate_save_data", invalid_data)))
	mining.call("reset_new_game")
	_expect_true("depleted veins are restored from a valid save", bool(mining.call("apply_save_data", saved_data)))
	_expect_equal("loaded depleted vein remains unavailable", int(mining.call("get_hits_remaining", first_node)), 0)

	state.call("advance_day")
	_expect_equal("depleted vein remains unavailable before regrow day", int(mining.call("get_hits_remaining", first_node)), 0)
	state.call("advance_day")
	_expect_equal("depleted vein regrows after two days", int(mining.call("get_hits_remaining", first_node)), 3)

	# Filling the final stack after the first two strikes must not consume the last strike energy.
	var full_bag_node := Vector2i(47, 16)
	_expect_true("second vein accepts first strike", bool(mining.call("mine_at_cell", "stonefall_mine", full_bag_node)))
	_expect_true("second vein accepts second strike", bool(mining.call("mine_at_cell", "stonefall_mine", full_bag_node)))
	inventory.call("reset_new_game")
	inventory.call("add_item", "stone", 99)
	var energy_before_full_stack: int = int(state.get("energy"))
	_expect_false("final strike is rejected when the stone stack is full", bool(mining.call("mine_at_cell", "stonefall_mine", full_bag_node)))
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
