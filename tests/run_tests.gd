extends SceneTree

## Lightweight, dependency-free core regression runner.
## Run with: godot --headless --path . --script res://tests/run_tests.gd

const EventBusScript = preload("res://scripts/core/event_bus.gd")
const GameStateScript = preload("res://scripts/core/game_state.gd")
const InventoryScript = preload("res://scripts/core/inventory.gd")
const FarmingScript = preload("res://scripts/systems/farming_system.gd")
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
	_ensure_autoload("SaveService", SaveServiceScript)

	var state := root.get_node("GameState")
	var inventory := root.get_node("Inventory")
	var farming := root.get_node("FarmingSystem")
	var saver := root.get_node("SaveService")
	saver.save_path = test_save_path

	state.reset_new_game(100)
	inventory.reset_new_game()
	farming.reset_new_game()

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

	_expect_true("initial save writes successfully", saver.save_game())
	state.coins = 7
	state.day = 9
	state.energy = 3
	_expect_true("second save rotates the previous save to backup", saver.save_game())

	var backup_path := test_save_path + ".bak"
	_expect_true("backup file exists after rotation", FileAccess.file_exists(backup_path))
	var backup_raw := FileAccess.get_file_as_string(backup_path)
	var parser := JSON.new()
	var parse_result := parser.parse(backup_raw)
	print("SAVE DIAGNOSTIC: parse=", parse_result, " data=", parser.data)
	if parse_result == OK and typeof(parser.data) == TYPE_DICTIONARY:
		var payload: Dictionary = parser.data
		print("SAVE DIAGNOSTIC: schema=", payload.get("schema_version"), " type=", typeof(payload.get("schema_version")))
		print("SAVE DIAGNOSTIC: game state valid=", state.validate_save_data(payload.get("game_state")), " value=", payload.get("game_state"))
		print("SAVE DIAGNOSTIC: inventory valid=", inventory.validate_save_data(payload.get("inventory")), " value=", payload.get("inventory"))
		print("SAVE DIAGNOSTIC: farming valid=", farming.validate_save_data(payload.get("farming")), " value=", payload.get("farming"))
	print("SAVE DIAGNOSTIC: validator result=", saver.call("_read_valid_save", backup_path))

	var corrupt_file := FileAccess.open(test_save_path, FileAccess.WRITE)
	_expect_true("test can open primary save for corruption check", corrupt_file != null)
	if corrupt_file != null:
		corrupt_file.store_string("not valid JSON")
		corrupt_file.close()

	state.coins = 0
	state.day = 1
	state.energy = 0
	_expect_true("corrupt primary recovers from valid backup", saver.load_game())
	_expect_equal("recovered coins match previous save", state.coins, 110)
	_expect_equal("recovered day matches previous save", state.day, 2)
	_expect_equal("recovered energy matches previous save", state.energy, 100)
	_expect_true("recovery restores a valid primary save", saver.call("_read_valid_save", test_save_path).size() > 0)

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
