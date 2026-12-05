extends Node2D

## Runtime composition root. Gameplay services remain separate autoloads.

const WORLD_SCENE: PackedScene = preload("res://scenes/world/world.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const JOYSTICK_SCRIPT: Script = preload("res://scripts/ui/virtual_joystick.gd")
const HUD_SCRIPT: Script = preload("res://scripts/ui/game_hud.gd")


func _ready() -> void:
	for service_path in [
		"/root/EventBus",
		"/root/GameState",
		"/root/Inventory",
		"/root/FarmingSystem",
		"/root/GatheringSystem",
		"/root/EconomySystem",
		"/root/SaveService",
		"/root/AudioManager"
	]:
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
		var previous_state: String = farming.get_plot_state(cell)
		var success: bool = farming.interact_at_cell(cell)
		if success:
			match previous_state:
				"empty":
					_spawn_feedback(cell, "SOIL TILLED", Color(0.89, 0.75, 0.48), "till")
				"tilled":
					_spawn_feedback(cell, "SEED PLANTED", Color(0.79, 0.91, 0.61), "plant")
				"planted":
					_spawn_feedback(cell, "WATERED", Color(0.62, 0.85, 0.96), "water")
				"ready":
					_spawn_feedback(cell, "+1 TURNIP", Color(1.0, 0.84, 0.43), "harvest")
		return

	var gathering := get_node_or_null("/root/GatheringSystem")
	if gathering != null:
		var resource_kind: String = gathering.get_resource_kind(cell)
		var gathered: bool = gathering.gather_at_cell(cell)
		if gathered:
			match resource_kind:
				"wood_tree":
					_spawn_feedback(cell, "+2 WOOD", Color(0.91, 0.75, 0.49), "chop")
				"blueberry_bush":
					_spawn_feedback(cell, "+2 BLUEBERRIES", Color(0.67, 0.75, 0.96), "harvest")
				"wild_herb_patch":
					_spawn_feedback(cell, "+1 WILD HERB", Color(0.69, 0.88, 0.54), "harvest")


func _spawn_feedback(cell: Vector2i, message: String, tint: Color, sound_name: String) -> void:
	var world := get_node_or_null("HarvestFarmWorld")
	if world != null:
		var feedback := world.get_node_or_null("FeedbackEffects")
		if feedback != null and feedback.has_method("spawn_feedback"):
			feedback.call("spawn_feedback", cell, message, tint)

	var audio := get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method("play_sfx"):
		audio.call("play_sfx", sound_name)
