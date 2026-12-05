extends Node2D

## Runtime composition root. Gameplay services remain separate autoloads.

const WORLD_SCENE: PackedScene = preload("res://scenes/world/world.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const JOYSTICK_SCRIPT: Script = preload("res://scripts/ui/virtual_joystick.gd")
const HUD_SCRIPT: Script = preload("res://scripts/ui/game_hud.gd")
const INTERIOR_SCRIPT: Script = preload("res://scripts/world/farmhouse_interior.gd")
const ZONE_WORLD_SCRIPT: Script = preload("res://scripts/world/zone_world.gd")

const HOUSE_DOOR_POSITION := Vector2(160.0, 234.0)
const HOUSE_EXIT_POSITION := Vector2(160.0, 268.0)
const HOUSE_INTERACTION_RADIUS: float = 25.0
const INTERIOR_ORIGIN := Vector2(5000.0, 5000.0)
const INTERIOR_PLAYER_SPAWN := Vector2(320.0, 250.0)
const INTERIOR_EXIT_POINT := Vector2(320.0, 340.0)

var _world: Node2D
var _player: CharacterBody2D
var _hud: CanvasLayer
var _touch_controls: CanvasLayer
var _interior: Node2D
var _inside_house: bool = false
var _house_entry_cooldown: float = 0.0
var _zone_transition_cooldown: float = 0.0
var _current_zone_id: String = "harvest_farm"


func _ready() -> void:
	for service_path in [
		"/root/EventBus",
		"/root/GameState",
		"/root/Inventory",
		"/root/FarmingSystem",
		"/root/GatheringSystem",
		"/root/EconomySystem",
		"/root/SaveService",
		"/root/AudioManager",
		"/root/WorldManager",
		"/root/SettingsManager"
	]:
		if get_node_or_null(service_path) == null:
			push_error("Harvest Haven startup error: missing service %s" % service_path)
			return

	_world = WORLD_SCENE.instantiate() as Node2D
	_world.name = "HarvestFarmWorld"
	add_child(_world)

	_player = PLAYER_SCENE.instantiate() as CharacterBody2D
	_player.name = "Player"
	_player.position = Vector2(12 * 16 + 8, 22 * 16 + 8)
	_player.interaction_requested.connect(_on_player_interaction_requested)
	add_child(_player)

	_hud = CanvasLayer.new()
	_hud.set_script(HUD_SCRIPT)
	_hud.name = "GameHUD"
	add_child(_hud)

	_touch_controls = CanvasLayer.new()
	_touch_controls.name = "TouchControls"
	var joystick_control := Control.new()
	joystick_control.set_script(JOYSTICK_SCRIPT)
	_touch_controls.add_child(joystick_control)
	add_child(_touch_controls)

	var events := get_node_or_null("/root/EventBus")
	if events != null and not events.is_connected("day_changed", _on_day_changed):
		events.connect("day_changed", _on_day_changed)

	var manager := get_node_or_null("/root/WorldManager")
	if manager != null:
		manager.mark_zone_discovered("harvest_farm")
	if _hud != null:
		_hud.call("set_current_location", _current_zone_id)
	print("Harvest Haven farm loaded: %s" % (str(manager.current_world_name) if manager != null else ""))



func _process(delta: float) -> void:
	_house_entry_cooldown = maxf(0.0, _house_entry_cooldown - delta)
	_zone_transition_cooldown = maxf(0.0, _zone_transition_cooldown - delta)
	if _player == null:
		return
	if _inside_house:
		var exit_world_position := INTERIOR_ORIGIN + INTERIOR_EXIT_POINT
		if _player.global_position.distance_to(exit_world_position) <= 22.0:
			_exit_farmhouse()
		return

	if _current_zone_id == "harvest_farm" and _house_entry_cooldown <= 0.0:
		if _player.global_position.distance_to(HOUSE_DOOR_POSITION) <= HOUSE_INTERACTION_RADIUS:
			_enter_farmhouse()
			return

	if _zone_transition_cooldown <= 0.0:
		_check_zone_exits()



func get_current_zone_id() -> String:
	return _current_zone_id


func _check_zone_exits() -> void:
	var position := _player.global_position
	match _current_zone_id:
		"harvest_farm":
			if position.distance_to(Vector2(872, 312)) <= 20.0:
				_travel_to_zone("bluebell_village", Vector2(56, 392))
		"bluebell_village":
			if position.distance_to(Vector2(24, 392)) <= 20.0:
				_travel_to_zone("harvest_farm", Vector2(840, 312))
			elif position.distance_to(Vector2(1128, 392)) <= 20.0:
				_travel_to_zone("whispering_woods", Vector2(56, 392))
		"whispering_woods":
			if position.distance_to(Vector2(24, 392)) <= 20.0:
				_travel_to_zone("bluebell_village", Vector2(1096, 392))
			elif position.distance_to(Vector2(1128, 392)) <= 20.0:
				_travel_to_zone("bluebell_lake", Vector2(56, 392))
			elif position.distance_to(Vector2(568, 744)) <= 20.0:
				_travel_to_zone("stonefall_mine", Vector2(568, 56))
		"bluebell_lake":
			if position.distance_to(Vector2(24, 392)) <= 20.0:
				_travel_to_zone("whispering_woods", Vector2(1096, 392))
		"stonefall_mine":
			if position.distance_to(Vector2(568, 24)) <= 20.0:
				_travel_to_zone("whispering_woods", Vector2(568, 712))


func _travel_to_zone(target_zone: String, arrival_position: Vector2) -> void:
	if _player == null or target_zone == _current_zone_id:
		return
	var manager := get_node_or_null("/root/WorldManager")
	if manager == null or not manager.get_zone_ids().has(target_zone):
		return

	_save_current_world()
	manager.mark_zone_discovered(target_zone)
	var previous_world := _world
	if previous_world != null:
		remove_child(previous_world)
		previous_world.queue_free()

	if target_zone == "harvest_farm":
		_world = WORLD_SCENE.instantiate() as Node2D
		_world.name = "HarvestFarmWorld"
	else:
		_world = Node2D.new()
		_world.name = "Zone_" + target_zone
		_world.set_script(ZONE_WORLD_SCRIPT)
		_world.set("zone_id", target_zone)
		_world.set("world_seed", int(manager.current_world_seed))
	add_child(_world)

	_current_zone_id = target_zone
	_player.global_position = arrival_position
	_zone_transition_cooldown = 1.5
	_house_entry_cooldown = 1.5
	_snap_player_camera()
	if _hud != null:
		_hud.call("set_current_location", _current_zone_id)
		_hud.call("_on_action_result", "Arrived at %s." % manager.get_zone_name(_current_zone_id))
	_play_transition_sound()


func _play_transition_sound() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method("play_sfx"):
		audio.call("play_sfx", "ui")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		_save_current_world()


func is_inside_house() -> bool:
	return _inside_house


func _enter_farmhouse() -> void:
	if _inside_house or _player == null or _world == null:
		return
	_save_current_world()
	_world.visible = false
	_interior = Node2D.new()
	_interior.name = "FarmhouseInterior"
	_interior.set_script(INTERIOR_SCRIPT)
	_interior.position = INTERIOR_ORIGIN
	add_child(_interior)
	_inside_house = true
	_player.global_position = INTERIOR_ORIGIN + INTERIOR_PLAYER_SPAWN
	_snap_player_camera()
	_show_house_message("You step into your farmhouse. The bed is ready whenever you need it.")


func _exit_farmhouse() -> void:
	if not _inside_house:
		return
	_save_current_world()
	_inside_house = false
	if _interior != null:
		_interior.queue_free()
		_interior = null
	_world.visible = true
	_player.global_position = HOUSE_EXIT_POSITION
	_house_entry_cooldown = 1.4
	_snap_player_camera()
	_show_house_message("Back outside. The valley is waiting.")


func _snap_player_camera() -> void:
	if _player == null:
		return
	var camera := _player.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		return
	camera.position_smoothing_enabled = false
	camera.reset_smoothing()
	camera.position_smoothing_enabled = true


func _on_day_changed(_new_day: int, _previous_day: int) -> void:
	_save_current_world()


func _save_current_world() -> void:
	var save_service := get_node_or_null("/root/SaveService")
	if save_service != null:
		save_service.call("save_game")


func _show_house_message(message: String) -> void:
	if _hud != null and _hud.has_method("_on_action_result"):
		_hud.call("_on_action_result", message)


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
