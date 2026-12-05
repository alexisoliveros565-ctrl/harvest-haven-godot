extends SceneTree

## Dependency-free core regression runner.
## Run with: godot --headless --path . --script res://tests/run_tests.gd

const EventBusScript = preload("res://scripts/core/event_bus.gd")
const GameStateScript = preload("res://scripts/core/game_state.gd")
const InventoryScript = preload("res://scripts/core/inventory.gd")
const FarmingScript = preload("res://scripts/systems/farming_system.gd")
const GatheringScript = preload("res://scripts/systems/gathering_system.gd")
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
