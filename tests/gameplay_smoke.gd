extends SceneTree

## Integration smoke test: instantiate the actual main scene and verify its
## primary gameplay nodes and generated map content exist after _ready.

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _ensure_autoload(node_name: String, script_path: String) -> void:
	if root.get_node_or_null(node_name) != null:
		return
	var script: Script = load(script_path)
	var service_node: Node = script.new() as Node
	service_node.name = node_name
	root.add_child(service_node)


func _run() -> void:
	_ensure_autoload("EventBus", "res://scripts/core/event_bus.gd")
	_ensure_autoload("GameState", "res://scripts/core/game_state.gd")
	_ensure_autoload("SaveService", "res://scripts/core/save_service.gd")

	var packed: PackedScene = load("res://scenes/main.tscn")
	_expect(packed != null, "main scene resource loads")
	if packed == null:
		quit(1)
		return

	var game: Node = packed.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	var world: Node = game.get_node_or_null("HarvestFarmWorld")
	var player: Node = game.get_node_or_null("Player")
	_expect(world != null, "farm world instantiated")
	_expect(player is CharacterBody2D, "player CharacterBody2D instantiated")
	_expect(game.get_node_or_null("GameHUD") != null, "HUD CanvasLayer instantiated")
	_expect(game.get_node_or_null("TouchControls") != null, "touch controls CanvasLayer instantiated")

	if world != null:
		var ground := world.get_node_or_null("Ground") as TileMapLayer
		var plots := world.get_node_or_null("FarmPlots") as TileMapLayer
		_expect(ground != null and ground.get_used_cells().size() >= 1900, "world ground tiles generated")
		_expect(plots != null and plots.get_used_cells().size() == 35, "farm plot area contains 35 prepared tiles")
		_expect(world.find_child("PondCollision", true, false) != null, "pond collision body exists")
		_expect(world.find_child("FarmhouseCollision", true, false) != null, "farmhouse collision body exists")
		_expect(world.find_child("VillageShopCollision", true, false) != null, "shop collision body exists")

	if player != null and player is CharacterBody2D:
		_expect(player.get_node_or_null("AnimatedSprite2D") != null, "player animated sprite exists")
		_expect(player.get_node_or_null("Camera2D") != null, "player follow camera exists")
		var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
		_expect(sprite.sprite_frames.get_animation_names().size() == 4, "four directional animations are loaded")

	var joystick: Node = root.get_tree().get_first_node_in_group("virtual_joystick")
	_expect(joystick != null, "virtual joystick registers its input group")

	print("Harvest Haven gameplay smoke: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _expect(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS: " + label)
	else:
		failed += 1
		push_error("FAIL: " + label)
