extends SceneTree

## Verifies automatic farmhouse entry/exit and bed-only night sleep.

const MainScene: PackedScene = preload("res://scenes/main.tscn")
const EventBusScript: Script = preload("res://scripts/core/event_bus.gd")
const GameStateScript: Script = preload("res://scripts/core/game_state.gd")
const InventoryScript: Script = preload("res://scripts/core/inventory.gd")
const FarmingScript: Script = preload("res://scripts/systems/farming_system.gd")
const GatheringScript: Script = preload("res://scripts/systems/gathering_system.gd")
const EconomyScript: Script = preload("res://scripts/systems/economy_system.gd")
const SaveServiceScript: Script = preload("res://scripts/core/save_service.gd")
const AudioScript: Script = preload("res://scripts/audio/audio_manager.gd")
const WorldManagerScript: Script = preload("res://scripts/core/world_manager.gd")
const SettingsScript: Script = preload("res://scripts/core/settings_manager.gd")

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(20.0).timeout.connect(_on_test_watchdog_timeout)
	_ensure_autoload("EventBus", EventBusScript)
	_ensure_autoload("GameState", GameStateScript)
	_ensure_autoload("Inventory", InventoryScript)
	_ensure_autoload("FarmingSystem", FarmingScript)
	_ensure_autoload("GatheringSystem", GatheringScript)
	_ensure_autoload("EconomySystem", EconomyScript)
	_ensure_autoload("SaveService", SaveServiceScript)
	_ensure_autoload("AudioManager", AudioScript)
	_ensure_autoload("WorldManager", WorldManagerScript)
	_ensure_autoload("SettingsManager", SettingsScript)

	var game := MainScene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	var player := game.get_node("Player") as CharacterBody2D
	var world := game.get_node("HarvestFarmWorld") as Node2D
	_expect("farm world exists", world != null)
	_expect("player exists", player != null)

	# Approach the front door: the player enters without pressing ACTION.
	player.global_position = Vector2(160, 223)
	game.call("_process", 0.016)
	await process_frame
	_expect("approaching farmhouse automatically enters interior", game.call("is_inside_house"))
	_expect("walkable interior is created", game.get_node_or_null("FarmhouseInterior") != null)
	_expect("farm world is hidden while indoors", not world.visible)
	var room := game.get_node("FarmhouseInterior")
	for prop_name in ["IndoorBench", "StorageBarrel", "StorageCrate", "FirewoodStack", "WindowPlanter", "BedsideCrate"]:
		_expect("farmhouse has " + prop_name, room.get_node_or_null(prop_name) != null)
	_expect("furniture has collision blockers", room.get_node_or_null("IndoorBenchCollision") != null and room.get_node_or_null("StorageBarrelCollision") != null)
	var indoor_bench := room.get_node("IndoorBench") as Sprite2D
	var storage_barrel := room.get_node("StorageBarrel") as Sprite2D
	_expect("bench art uses native 1x pixel scale", indoor_bench.scale == Vector2.ONE)
	_expect("storage furniture uses native 1x pixel scale", storage_barrel.scale == Vector2.ONE)
	player.call("_physics_process", 0.016)
	_expect("player depth is local to the farmhouse room", player.z_index == 250)
	_expect("bed interaction point is preserved", room.call("get_bed_interaction_position") == Vector2(481, 203))

	var interior := game.get_node("FarmhouseInterior") as Node2D
	var expected_exit := interior.position + Vector2(320, 340)
	player.global_position = expected_exit
	game.call("_process", 0.016)
	await process_frame
	_expect("reaching interior doorway automatically exits", not game.call("is_inside_house"))
	_expect("farm world returns after exit", world.visible)
	_expect("player returns to outside doorway", player.global_position.distance_to(Vector2(160, 268)) < 1.0)

	# The front-door trigger is forgiving from either side of the porch.
	player.global_position = Vector2(205, 270)
	game.call("_process", 1.5)
	player.global_position = Vector2(184, 230)
	_expect("approaching the door from the side activates its larger trigger", game.call("is_near_farmhouse_door"))
	game.call("_process", 0.016)
	await process_frame
	_expect("side approach can also enter the farmhouse", game.call("is_inside_house"))
	player.global_position = game.get_node("FarmhouseInterior").position + Vector2(320, 340)
	game.call("_process", 0.016)
	await process_frame
	_expect("player can leave after a side-door entry", not game.call("is_inside_house"))

	# Sleeping is blocked outdoors, then blocked indoors until the player is beside the bed at night.
	var state := root.get_node("GameState")
	state.reset_new_game()
	state.call("set_clock_running", false)
	var hud := game.get_node("GameHUD")
	var day_before: int = state.day
	hud.call("_on_rest_pressed")
	_expect("sleep is refused while outside the farmhouse", state.day == day_before)

	# Re-enter automatically to test the actual bed interaction point.
	player.global_position = Vector2(160, 223)
	game.set("_house_entry_cooldown", 0.0)
	game.call("_process", 0.016)
	await process_frame
	await process_frame
	_expect("player can re-enter farmhouse for bed use", game.call("is_inside_house"))
	var farmhouse_room := game.get_node("FarmhouseInterior") as Node2D
	var bed_local: Vector2 = farmhouse_room.call("get_bed_interaction_position")
	player.global_position = farmhouse_room.global_position + bed_local

	hud.call("_on_rest_pressed")
	_expect("sleep is refused beside the bed during daytime", state.day == day_before)
	_expect("daytime sleep refusal keeps the morning clock", state.clock_minutes == 6 * 60)

	state.call("set_clock_minutes", 19 * 60 + 59)
	hud.call("_on_rest_pressed")
	_expect("sleep remains locked before 8 PM", state.day == day_before)

	state.call("set_clock_minutes", 20 * 60)
	state.spend_energy(60)
	hud.call("_on_rest_pressed")
	_expect("bed sleep succeeds at night", state.day == day_before + 1)
	_expect("sleep advances the shared clock to 6 AM", state.clock_minutes == 6 * 60)
	_expect("sleep restores player energy", state.energy == state.MAX_ENERGY)

	game.queue_free()
	print("Harvest Haven interior tests: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _ensure_autoload(node_name: String, script: Script) -> void:
	if root.get_node_or_null(node_name) != null:
		return
	var node := script.new() as Node
	node.name = node_name
	root.add_child(node)


func _expect(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("PASS: " + label)
	else:
		failed += 1
		push_error("FAIL: " + label)

func _on_test_watchdog_timeout() -> void:
	if failed == 0:
		failed = 1
	push_error("Farmhouse interior test timed out before reaching its completion point.")
	print("Harvest Haven interior tests: %d passed, %d failed (watchdog)." % [passed, failed])
	quit(1)

