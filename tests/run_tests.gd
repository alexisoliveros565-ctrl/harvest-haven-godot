extends SceneTree

## Dependency-free core regression runner.
## Run with: godot --headless --path . --script res://tests/run_tests.gd

const EventBusScript = preload("res://scripts/core/event_bus.gd")
const GameStateScript = preload("res://scripts/core/game_state.gd")
const InventoryScript = preload("res://scripts/core/inventory.gd")
const FarmingScript = preload("res://scripts/systems/farming_system.gd")
const GatheringScript = preload("res://scripts/systems/gathering_system.gd")
const CommissionScript = preload("res://scripts/systems/commission_system.gd")
const SaveServiceScript = preload("res://scripts/core/save_service.gd")

var passed: int = 0
var failed: int = 0
var test_save_path: String = "user://harvest_haven_test_save.json"


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_ensure_autoload("EventBus", EventBusScript)
	_ensure_autoload("GameState", GameStateScript)
	_ensure_autoload("Inventory", InventoryScript)
	_ensure_autoload("FarmingSystem", FarmingScript)
	_ensure_autoload("GatheringSystem", GatheringScript)
	_ensure_autoload("CommissionSystem", CommissionScript)
	_ensure_autoload("SaveService", SaveServiceScript)

	var state := root.get_node("GameState")
	var inventory := root.get_node("Inventory")
	var farming := root.get_node("FarmingSystem")
	var gathering := root.get_node("GatheringSystem")
	var saver := root.get_node("SaveService")
	saver.save_path = test_save_path

	state.reset_new_game(100)
	inventory.reset_new_game()
	farming.reset_new_game()
	gathering.reset_new_game()

	_expect_equal("default starting coins", state.coins, 100)
	_expect_equal("default day", state.day, 1)
	_expect_equal("default energy", state.energy, 100)
	_expect_true("adding positive coins succeeds", state.add_coins(50))
	_expect_equal("coin addition updates total", state.coins, 150)
	_expect_false("zero coin addition is rejected", state.add_coins(0))
	_expect_false("negative coin addition is rejected", state.add_coins(-5))
	_expect_true("valid purchase succeeds", state.spend_coins(40))
	_expect_equal("purchase subtracts exact cost", state.coins, 110)
	_expect_false("overspending is rejected", state.spend_coins(111))
	_expect_equal("rejected purchase leaves balance unchanged", state.coins, 110)

	_expect_true("energy use succeeds", state.spend_energy(25))
	_expect_equal("energy use subtracts exact amount", state.energy, 75)
	_expect_false("energy cannot go below zero", state.spend_energy(76))
	_expect_true("energy restoration succeeds", state.restore_energy(50))
	_expect_equal("energy restoration is capped", state.energy, 100)
	_expect_true("day advances", state.advance_day())
	_expect_equal("day increments exactly once", state.day, 2)

	var saved_plot := Vector2i(8, 23)
	_expect_true("test plot is tilled before saving", farming.interact_at_cell(saved_plot))
	_expect_equal("farm action changes saved energy", state.energy, 97)
	_expect_true("tree can be gathered before first save", gathering.gather_at_cell(Vector2i(4, 5)))
	_expect_equal("first resource harvest adds two wood", inventory.get_count("wood"), 2)
	_expect_true("initial save writes successfully", saver.save_game())

	state.coins = 7
	state.day = 9
	state.energy = 10
	inventory.add_item("wood", 1)
	_expect_true("later tree can be gathered after save", gathering.gather_at_cell(Vector2i(7, 6)))
	farming.interact_at_cell(Vector2i(9, 23))
	_expect_true("second save rotates previous save to backup", saver.save_game())

	var backup_path := test_save_path + ".bak"
	_expect_true("backup file exists after rotation", FileAccess.file_exists(backup_path))
	var backup_payload: Dictionary = saver.call("_read_valid_save", backup_path)
	_expect_true("backup payload passes v3 validation", not backup_payload.is_empty())

	var corrupt_file := FileAccess.open(test_save_path, FileAccess.WRITE)
	_expect_true("test can open primary save for corruption check", corrupt_file != null)
	if corrupt_file != null:
		corrupt_file.store_string("not valid JSON")
		corrupt_file.close()

	state.reset_new_game(0)
	inventory.reset_new_game()
	farming.reset_new_game()
	gathering.reset_new_game()
	_expect_true("corrupt primary recovers from valid backup", saver.load_game())
	_expect_equal("recovered coins match previous save", state.coins, 110)
	_expect_equal("recovered day matches previous save", state.day, 2)
	_expect_equal("recovered energy matches previous save", state.energy, 93)
	_expect_equal("recovered inventory has original seed count", inventory.get_count("turnip_seed"), 10)
	_expect_equal("recovered inventory has original wood count", inventory.get_count("wood"), 2)
	_expect_equal("later wood changes are absent from backup", inventory.get_count("wood"), 2)
	_expect_equal("recovered farm plot remains tilled", farming.get_plot_state(saved_plot), "tilled")
	_expect_equal("later farm plot is absent from recovered backup", farming.get_plot_state(Vector2i(9, 23)), "empty")
	_expect_true("first harvested tree remains depleted after load", gathering.is_depleted(Vector2i(4, 5)))
	_expect_false("later harvested tree is restored as available", gathering.is_depleted(Vector2i(7, 6)))
	_expect_true("recovery restores a valid primary save", not saver.call("_read_valid_save", test_save_path).is_empty())

	var before_invalid_load: Dictionary = state.export_save_data()
	_expect_false("invalid state payload is rejected", state.apply_save_data({"coins": -1, "day": 50, "energy": 40}))
	_expect_false("fractional coin value is rejected", state.apply_save_data({"coins": 4.5, "day": 3, "energy": 80}))
	_expect_equal("invalid load does not partially mutate state", state.export_save_data(), before_invalid_load)


	# Daily village order: requirements, atomic delivery, rotation and persistence.
	var commission := root.get_node("CommissionSystem")
	state.reset_new_game(100)
	inventory.reset_new_game()
	farming.reset_new_game()
	gathering.reset_new_game()
	var first_order: Dictionary = commission.call("get_current_order")
	_expect_equal("day one village order uses a gatherable resource", first_order.get("item_id"), "wood")
	_expect_equal("day one request quantity is shown consistently", first_order.get("quantity"), 4)
	_expect_false("order cannot be claimed without enough goods", commission.call("claim_order"))
	_expect_true("four gathered wood can be added for delivery", inventory.add_item("wood", 4))
	_expect_true("order becomes ready when the bag has the required amount", commission.call("can_complete"))
	_expect_true("daily order delivery succeeds", commission.call("claim_order"))
	_expect_equal("delivery pays the configured reward", state.coins, 140)
	_expect_equal("delivery consumes only the requested goods", inventory.get_count("wood"), 0)
	_expect_true("daily order is marked completed", commission.call("is_completed_today"))
	_expect_false("same daily order cannot be claimed twice", commission.call("claim_order"))
	_expect_true("daily order completion is included in a save", saver.save_game())

	state.reset_new_game(100)
	inventory.reset_new_game()
	farming.reset_new_game()
	gathering.reset_new_game()
	_expect_true("saved daily order can be loaded", saver.load_game())
	_expect_true("completed order remains completed after loading", commission.call("is_completed_today"))
	_expect_equal("saved completion marker is restored", state.daily_order_completed_day, 1)
	_expect_true("next day advances after delivery", state.advance_day())
	_expect_false("previous day's delivery does not block a new order", commission.call("is_completed_today"))
	var second_order: Dictionary = commission.call("get_current_order")
	_expect_equal("daily order rotates on the next day", second_order.get("item_id"), "blueberry")
	_expect_true("older saves without a commission field remain valid", state.validate_save_data({"coins": 25, "day": 4, "energy": 75, "clock_minutes": 360}))
	_expect_false("completion marker cannot be later than the saved day", state.validate_save_data({"coins": 25, "day": 4, "energy": 75, "clock_minutes": 360, "daily_order_completed_day": 5}))

	# Valley Steward chapter progression is cumulative, persisted and non-punitive.
	state.reset_new_game(100)
	inventory.reset_new_game()
	farming.reset_new_game()
	gathering.reset_new_game()
	_expect_true("first harvest progress records positive turnip harvests", state.record_turnip_harvested(1))
	var first_journey: Dictionary = state.call("get_journey_progress")
	_expect_true("First Harvest milestone unlocks after one turnip", first_journey.get("milestones", []).has("first_harvest"))
	_expect_false("chapter stays open before all long-term goals are met", state.call("is_journey_complete"))
	state.record_turnip_harvested(9)
	state.record_daily_order_completed()
	state.record_daily_order_completed()
	state.record_daily_order_completed()
	state.set_discovered_zone_count(5)
	var completed_journey: Dictionary = state.call("get_journey_progress")
	_expect_equal("chapter target counts ten harvested turnips", completed_journey.get("turnips"), 10)
	_expect_equal("chapter target counts three village deliveries", completed_journey.get("orders"), 3)
	_expect_equal("chapter target counts all five discovered regions", completed_journey.get("regions"), 5)
	_expect_true("Valley Steward chapter completes when all three goals are met", completed_journey.get("chapter_complete", false))
	_expect_true("Trusted Neighbor milestone unlocks", completed_journey.get("milestones", []).has("trusted_neighbor"))
	_expect_true("Valley Explorer milestone unlocks", completed_journey.get("milestones", []).has("valley_explorer"))
	_expect_true("Valley Steward milestone unlocks", completed_journey.get("milestones", []).has("valley_steward"))
	_expect_true("chapter progress can be saved", saver.save_game())
	state.reset_new_game(100)
	inventory.reset_new_game()
	farming.reset_new_game()
	gathering.reset_new_game()
	_expect_true("chapter progress reloads from the normal save file", saver.load_game())
	var loaded_journey: Dictionary = state.call("get_journey_progress")
	_expect_equal("turnip chapter progress survives loading", loaded_journey.get("turnips"), 10)
	_expect_equal("delivery chapter progress survives loading", loaded_journey.get("orders"), 3)
	_expect_equal("region chapter progress survives loading", loaded_journey.get("regions"), 5)
	_expect_true("chapter completion survives loading", loaded_journey.get("chapter_complete", false))
	_expect_false("negative journey counters are rejected", state.validate_save_data({"coins": 25, "day": 4, "energy": 75, "total_turnips_harvested": -1}))
	_expect_false("unknown journey milestone IDs are rejected", state.validate_save_data({"coins": 25, "day": 4, "energy": 75, "journey_milestones": ["fake_milestone"]}))
	_expect_true("older saves without chapter fields remain valid", state.validate_save_data({"coins": 25, "day": 4, "energy": 75, "clock_minutes": 360}))

	_cleanup_test_files()
	print("Harvest Haven core tests: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _ensure_autoload(node_name: String, script: Script) -> void:
	if root.get_node_or_null(node_name) != null:
		return
	var service_node: Node = script.new() as Node
	service_node.name = node_name
	root.add_child(service_node)


func _cleanup_test_files() -> void:
	for path in [test_save_path, test_save_path + ".tmp", test_save_path + ".bak", test_save_path + ".restore"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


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
