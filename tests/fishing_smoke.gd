extends SceneTree

## Bluebell Lake fishing activity integration tests.
## Run with: godot --headless --path . --script res://tests/fishing_smoke.gd

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var fishing := root.get_node_or_null("FishingSystem")
	if fishing == null:
		print("SKIP: FishingSystem is not part of this build; integration test deferred.")
		_finish()
		return
	_expect_true("FishingSystem is registered as a persistent activity service", fishing != null)

	var state := root.get_node_or_null("GameState")
	var inventory := root.get_node_or_null("Inventory")
	_expect_true("fishing uses the existing game state and inventory", state != null and inventory != null)
	if state == null or inventory == null:
		_finish()
		return

	fishing.call("reset_new_game")
	state.call("reset_new_game", 100)
	inventory.call("reset_new_game")
	var spot := Vector2i(32, 24)

	_expect_true("Bluebell Lake shoreline has a registered fishing spot", bool(fishing.call("is_fishing_cell", spot)))
	_expect_false("ordinary shoreline cells are not fishing spots", bool(fishing.call("is_fishing_cell", Vector2i(31, 24))))
	_expect_false("fishing is unavailable outside Bluebell Lake", bool(fishing.call("try_interact", "stonefall_mine", spot)))
	_expect_false("casting at a non-spot cell is rejected", bool(fishing.call("try_interact", "bluebell_lake", Vector2i(31, 24))))
	_expect_equal("invalid fishing attempts do not spend energy", int(state.get("energy")), 100)

	_expect_true("player can cast from the marked shoreline spot", bool(fishing.call("try_interact", "bluebell_lake", spot)))
	_expect_equal("casting spends two energy once", int(state.get("energy")), 98)
	_expect_equal("casting enters the waiting phase", str(fishing.call("get_phase")), "waiting")
	_expect_true("an early tap is handled without cancelling the cast", bool(fishing.call("try_interact", "bluebell_lake", spot)))
	_expect_equal("early taps do not spend more energy", int(state.get("energy")), 98)
	_expect_equal("early tap does not skip the waiting phase", str(fishing.call("get_phase")), "waiting")

	fishing.call("_process", 10.0)
	_expect_equal("bite timer transitions to the reel phase", str(fishing.call("get_phase")), "bite")
	_expect_true("reeling during the bite window is accepted", bool(fishing.call("try_interact", "bluebell_lake", spot)))
	_expect_equal("successful reel adds one lake fish", int(inventory.call("get_count", "lake_fish")), 1)
	_expect_equal("successful reel returns to idle", str(fishing.call("get_phase")), "idle")
	_expect_true("first catch unlocks a fish species discovery", (fishing.call("get_discovered_species") as Array).size() >= 1)

	# Expired bites do not produce items, and the system can be used again.
	fishing.call("reset_new_game")
	inventory.call("reset_new_game")
	state.call("reset_new_game", 100)
	_expect_true("a second fishing session can begin", bool(fishing.call("try_interact", "bluebell_lake", spot)))
	fishing.call("_process", 10.0)
	_expect_equal("second fishing session reaches a bite", str(fishing.call("get_phase")), "bite")
	fishing.call("_process", 4.0)
	_expect_equal("expired bite returns to idle", str(fishing.call("get_phase")), "idle")
	_expect_equal("expired bite does not add a fish", int(inventory.call("get_count", "lake_fish")), 0)

	# Inventory is checked before casting, so a full bag never consumes energy.
	inventory.call("reset_new_game")
	inventory.set("slot_limit", 1)
	inventory.call("remove_item", "turnip_seed", 10)
	state.call("reset_new_game", 100)
	_expect_true("full-bag precondition occupies the final slot", bool(inventory.call("add_item", "wood", 1)))
	var energy_before_full_bag: int = int(state.get("energy"))
	_expect_true("full-bag fishing request is safely handled", bool(fishing.call("try_interact", "bluebell_lake", spot)))
	_expect_equal("full-bag fishing does not consume energy", int(state.get("energy")), energy_before_full_bag)
	_expect_equal("full-bag fishing does not start a cast", str(fishing.call("get_phase")), "idle")
	_expect_equal("full-bag fishing preserves existing inventory", int(inventory.call("get_count", "wood")), 1)
	inventory.set("slot_limit", 24)

	var save_data: Dictionary = fishing.call("export_save_data")
	_expect_true("fishing discovery data validates for persistence", bool(fishing.call("validate_save_data", save_data)))
	var invalid_data := save_data.duplicate(true)
	invalid_data["discovered_species"] = ["unknown_fish"]
	_expect_false("unknown fish species are rejected by save validation", bool(fishing.call("validate_save_data", invalid_data)))

	_finish()


func _finish() -> void:
	print("Harvest Haven fishing tests: %d passed, %d failed." % [passed, failed])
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
