extends Node2D

## Main runtime composition root. Gameplay systems are instanced as separate
## scenes/scripts; this node stays intentionally small.

const WORLD_SCENE: PackedScene = preload("res://scenes/world/world.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const JOYSTICK_SCRIPT: Script = preload("res://scripts/ui/virtual_joystick.gd")
const HUD_SCRIPT: Script = preload("res://scripts/ui/game_hud.gd")


func _ready() -> void:
	for service_path in ["/root/EventBus", "/root/GameState", "/root/SaveService"]:
		if get_node_or_null(service_path) == null:
			push_error("Harvest Haven startup error: missing service %s" % service_path)
			return

	var world := WORLD_SCENE.instantiate()
	world.name = "HarvestFarmWorld"
	add_child(world)

	var player := PLAYER_SCENE.instantiate()
	player.name = "Player"
	player.position = Vector2(12 * 16 + 8, 21 * 16)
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
