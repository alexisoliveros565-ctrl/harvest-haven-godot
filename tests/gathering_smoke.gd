extends SceneTree

## Resource gathering tests, including depletion, regrowth and no-loss failures.

const EventBusScript: Script = preload("res://scripts/core/event_bus.gd")
const GameStateScript: Script = preload("res://scripts/core/game_state.gd")
const InventoryScript: Script = preload("res://scripts/core/inventory.gd")
const GatheringScript: Script = preload("res://scripts/systems/gathering_system.gd")

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_ensure_autoload("EventBus", EventBusScript)
	_ensure_autoload("GameState", GameStateScript)
	_ensure_autoload("Inventory", InventoryScript)
	_ensure_autoload("GatheringSystem", GatheringScript)

	var state: Node = root.get_node("GameState")
	var inventory: Node = root.get_node("Inventory")
	var gathering: Node = root.get_node("GatheringSystem")
	state.reset_new_game(100)
	inventory.reset_new_game()
	gathering.reset_new_game()

	var first_tree := Vector2i(4, 5)
	_expect_true("known tree coordinate is gatherable", gathering.is_resource_cell(first_tree))
	_expect_false("ordinary ground coordinate is not gatherable", gathering.is_resource_cell(Vector2i(3, 5)))
	_expect_true("healthy tree can be harvested", gathering.gather_at_cell(first_tree))
	_expect_equal("harvesting adds two wood", inventory.get_count("wood"), 2)
	_expect_equal("harvesting spends four energy", state.energy, 96)
	_expect_true("harvested tree becomes depleted", gathering.is_depleted(first_tree))
	_expect_false("depleted tree cannot be harvested twice", gathering.gather_at_cell(first_tree))
	_expect_equal("repeat attempt does not duplicate wood", inventory.get_count("wood"), 2)

	state.advance_day()
	state.advance_day()
	_expect_true("tree remains depleted before three days", gathering.is_depleted(first_tree))
	state.advance_day()
	_expect_false("tree regrows after three day transitions", gathering.is_depleted(first_tree))

	var berry_cell := Vector2i(16, 24)
	_expect_equal("blueberry patch has its own resource kind", gathering.get_resource_kind(berry_cell), "blueberry_bush")
	var berry_energy_before: int = state.energy
	_expect_true("blueberry bush can be harvested", gathering.gather_at_cell(berry_cell))
	_expect_equal("blueberry harvest adds two berries", inventory.get_count("blueberry"), 2)
	_expect_equal("blueberry harvest costs one energy", state.energy, berry_energy_before - 1)
	_expect_true("harvested blueberry bush becomes depleted", gathering.is_depleted(berry_cell))
	_expect_false("depleted blueberry bush cannot be harvested twice", gathering.gather_at_cell(berry_cell))
	state.advance_day()
	state.advance_day()
	_expect_true("blueberry bush remains resting before day three", gathering.is_depleted(berry_cell))
	state.advance_day()
	_expect_false("blueberry bush regrows after three days", gathering.is_depleted(berry_cell))

	var herb_cell := Vector2i(6, 25)
	_expect_equal("herb patch has its own resource kind", gathering.get_resource_kind(herb_cell), "wild_herb_patch")
	var herb_energy_before: int = state.energy
	_expect_true("wild herb patch can be gathered", gathering.gather_at_cell(herb_cell))
	_expect_equal("wild herb harvest adds one herb", inventory.get_count("wild_herb"), 1)
	_expect_equal("herb gathering costs one energy", state.energy, herb_energy_before - 1)
	_expect_true("harvested herb patch becomes depleted", gathering.is_depleted(herb_cell))
	state.advance_day()
	_expect_true("wild herb remains depleted after one day", gathering.is_depleted(herb_cell))
	state.advance_day()
	_expect_false("wild herb regrows after two days", gathering.is_depleted(herb_cell))

	# Schema v3 tree-only saves from before forage was added remain loadable.
	var legacy_nodes: Dictionary = {}
	for cell in GatheringScript.WOOD_CELLS:
		legacy_nodes["%d,%d" % [cell.x, cell.y]] = {"kind": "wood_tree", "depleted_day": -1}
	var legacy_payload := {"nodes": legacy_nodes}
	_expect_true("legacy tree-only resource save validates", gathering.validate_save_data(legacy_payload))
	_expect_true("legacy tree-only resource save restores", gathering.apply_save_data(legacy_payload))
	_expect_false("new blueberry nodes are available after legacy load", gathering.is_depleted(berry_cell))
	_expect_false("new herb nodes are available after legacy load", gathering.is_depleted(herb_cell))

	inventory.remove_item("blueberry", inventory.get_count("blueberry"))
	inventory.remove_item("wild_herb", inventory.get_count("wild_herb"))
	inventory.remove_item("turnip_seed", inventory.get_count("turnip_seed"))
	_expect_true("wood stack can be raised to 98", inventory.add_item("wood", 96))
	var energy_before_full_stack: int = state.energy
	_expect_false("gathering is rejected when two wood exceed stack limit", gathering.gather_at_cell(first_tree))
	_expect_equal("full-stack rejection preserves current wood", inventory.get_count("wood"), 98)
	_expect_equal("full-stack rejection does not spend energy", state.energy, energy_before_full_stack)
	_expect_false("failed gathering does not deplete tree", gathering.is_depleted(first_tree))

	inventory.remove_item("wood", 98)
	inventory.slot_limit = 1
	_expect_true("full-slot test adds one stone stack", inventory.add_item("stone", 1))
	var energy_before_slot_failure: int = state.energy
	_expect_false("gathering is rejected when inventory has no free slot", gathering.gather_at_cell(first_tree))
	_expect_equal("full-slot failure preserves existing stone", inventory.get_count("stone"), 1)
	_expect_equal("full-slot failure does not spend energy", state.energy, energy_before_slot_failure)
	_expect_false("full-slot failure leaves tree available", gathering.is_depleted(first_tree))

	print("Harvest Haven gathering tests: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _ensure_autoload(node_name: String, script: Script) -> void:
	if root.get_node_or_null(node_name) != null:
		return
	var service_node: Node = script.new() as Node
	service_node.name = node_name
	root.add_child(service_node)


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
