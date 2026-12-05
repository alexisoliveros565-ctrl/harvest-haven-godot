extends Node2D

## Runtime composition root. Gameplay services remain separate autoloads.

const WORLD_SCENE: PackedScene = preload("res://scenes/world/world.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const JOYSTICK_SCRIPT: Script = preload("res://scripts/ui/virtual_joystick.gd")
const HUD_SCRIPT: Script = preload("res://scripts/ui/game_hud.gd")


func _ready() -> void:
	for service_path in ["/root/EventBus", "/root/GameState", "/root/Inventory", "/root/FarmingSystem", "/root/GatheringSystem", "/root/EconomySystem", "/root/SaveService"]:
		if get_node_or_null(service_path) == null:
			push_error("Harvest Haven startup error: missing service %s" % service_path)
			return

	var world := WORLD_SCENE.instantiate()
	world.name = "HarvestFarmWorld"
	add_child(world)

	var player := PLAYER_SCENE.instantiate()
	player.name = "Player"
	player.position = Vector2(12 * 16 + 8, 22 * 16 + 8)
	player.interaction_requested.connect(_on_player_interaction_requested)
	add_child(player)

	var hud := CanvasLayer.new()
	hud.set_script(HUD_SCRIPT)
	hud.name = "GameHUD"
	add_child(hud)

	var joystick := CanvasLayer.new()
	joystick.name = "TouchControls"
	var joystick_control := Control.new()
	joystick_control.set_script(JOYSTICK_SCRIPT)
	joystick.add_child(joystick_control)
	add_child(joystick)

	print("Harvest Haven farm slice booted.")


func _on_player_interaction_requested(cell: Vector2i) -> void:
	var farming := get_node_or_null("/root/FarmingSystem")
	if farming != null and farming.is_valid_plot_cell(cell):
		farming.interact_at_cell(cell)
		return

	var gathering := get_node_or_null("/root/GatheringSystem")
	if gathering != null:
		gathering.gather_at_cell(cell)
