extends Node2D

## Runtime composition root. Gameplay services remain separate autoloads.

const WORLD_SCENE: PackedScene = preload("res://scenes/world/world.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const JOYSTICK_SCRIPT: Script = preload("res://scripts/ui/virtual_joystick.gd")
const HUD_SCRIPT: Script = preload("res://scripts/ui/game_hud.gd")
const INTERIOR_SCRIPT: Script = preload("res://scripts/world/farmhouse_interior.gd")
const ZONE_WORLD_SCRIPT: Script = preload("res://scripts/world/zone_world.gd")
const WORLD_LIGHTING_SCRIPT: Script = preload("res://scripts/world/world_lighting.gd")

const HOUSE_DOOR_POSITION := Vector2(160.0, 234.0)
const HOUSE_EXIT_POSITION := Vector2(160.0, 268.0)
const HOUSE_INTERACTION_RADIUS: float = 36.0
const INTERIOR_ORIGIN := Vector2(5000.0, 5000.0)
const INTERIOR_PLAYER_SPAWN := Vector2(320.0, 250.0)
const INTERIOR_EXIT_POINT := Vector2(320.0, 340.0)

var _world: Node2D
var _player: CharacterBody2D
var _hud: CanvasLayer
var _touch_controls: CanvasLayer
var _world_lighting: CanvasModulate
var _interior: Node2D
var _inside_house: bool = false
var _house_entry_cooldown: float = 0.0
var _zone_transition_cooldown: float = 0.0
var _current_zone_id: String = "harvest_farm"
var _current_weather_name: String = "clear"
var _nearby_npc_id: String = ""


func _ready() -> void:
	for service_path in [
		"/root/EventBus",
		"/root/GameState",
		"/root/Inventory",
		"/root/FarmingSystem",
		"/root/GatheringSystem",
		"/root/EconomySystem",
		"/root/CommissionSystem",
		"/root/SaveService",
		"/root/AudioManager",
		"/root/WorldManager",
		"/root/SettingsManager"
	]:
		if get_node_or_null(service_path) == null:
			push_error("Harvest Haven startup error: missing service %s" % service_path)
			return

	_world_lighting = CanvasModulate.new()
	_world_lighting.name = "WorldLighting"
	_world_lighting.set_script(WORLD_LIGHTING_SCRIPT)
	add_child(_world_lighting)

	_world = WORLD_SCENE.instantiate() as Node2D
	_world.name = "HarvestFarmWorld"
	add_child(_world)
	_world_lighting.call("set_world", _world)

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
	if events != null:
		if not events.is_connected("day_changed", _on_day_changed):
			events.connect("day_changed", _on_day_changed)
		if not events.is_connected("time_changed", _on_time_changed):
			events.connect("time_changed", _on_time_changed)
		if events.has_signal("weather_changed") and not events.is_connected("weather_changed", _on_weather_changed):
			events.connect("weather_changed", _on_weather_changed)
	var initial_world_ambience := _world.get_node_or_null("WorldAmbience") if _world != null else null
	if initial_world_ambience != null and initial_world_ambience.has_method("get_weather_name"):
		_current_weather_name = str(initial_world_ambience.call("get_weather_name"))
	var state := get_node_or_null("/root/GameState")
	if state != null:
		state.call("set_clock_running", true)
		if state.has_signal("milestone_unlocked") and not state.is_connected("milestone_unlocked", _on_milestone_unlocked):
			state.connect("milestone_unlocked", _on_milestone_unlocked)
	apply_daylight_tint()
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		var is_night: bool = bool(state.call("is_night")) if state != null else false
		audio.call("play_music", "night" if is_night else "day", 1.0)
		if audio.has_method("set_world_context"):
			audio.call("set_world_context", _current_zone_id, is_night, _current_weather_name, 0.0)
	if _hud != null and _hud.has_signal("npc_shop_requested"):
		_hud.connect("npc_shop_requested", _on_npc_shop_requested)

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
	_update_npc_proximity()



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
	if _world_lighting != null:
		_world_lighting.call("set_world", _world)

	_current_zone_id = target_zone
	if target_zone == "harvest_farm":
		var farm_ambience := _world.get_node_or_null("WorldAmbience") if _world != null else null
		if farm_ambience != null and farm_ambience.has_method("get_weather_name"):
			_current_weather_name = str(farm_ambience.call("get_weather_name"))
	var state := get_node_or_null("/root/GameState")
	var is_night: bool = bool(state.call("is_night")) if state != null else false
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method("set_world_context"):
		audio.call("set_world_context", _current_zone_id, is_night, _current_weather_name, 1.25)
	_nearby_npc_id = ""
	if _hud != null:
		_hud.call("hide_npc_dialogue")
	_player.global_position = arrival_position
	_zone_transition_cooldown = 1.5
	_house_entry_cooldown = 1.5
	_snap_player_camera()
	apply_daylight_tint()
	if _hud != null:
		_hud.call("set_current_location", _current_zone_id)
		_hud.call("_on_action_result", "Arrived at %s." % manager.get_zone_name(_current_zone_id))
	_play_transition_sound()


func _play_transition_sound() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method("play_sfx"):
		audio.call("play_sfx", "ui")



func _on_time_changed(_minutes: int, _clock_text: String, _night: bool) -> void:
	apply_daylight_tint()


func _on_weather_changed(weather_name: String) -> void:
	if not ["clear", "cloudy", "rain"].has(weather_name):
		return
	_current_weather_name = weather_name
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method("set_weather_context"):
		audio.call("set_weather_context", _current_weather_name, 0.8)


func apply_daylight_tint() -> void:
	var state := get_node_or_null("/root/GameState")
	if state == null:
		return
	var tint: Color = state.call("get_daylight_tint")
	if _world_lighting != null:
		_world_lighting.call("set_ambient_tint", tint)
	else:
		if _world != null:
			_world.modulate = tint
		if _player != null:
			_player.modulate = tint
		if _interior != null:
			_interior.modulate = tint


func try_sleep() -> Dictionary:
	if not _inside_house or _player == null or _interior == null:
		return {"success": false, "message": "You need to be inside your farmhouse to sleep."}
	var bed_position: Vector2 = _interior.call("get_bed_interaction_position")
	if _player.global_position.distance_to(INTERIOR_ORIGIN + bed_position) > 28.0:
		return {"success": false, "message": "Stand beside your bed before sleeping."}
	var state := get_node_or_null("/root/GameState")
	if state == null:
		return {"success": false, "message": "Sleep is unavailable right now."}
	if not state.call("is_night"):
		return {"success": false, "message": "It is still daytime. You can sleep after 8:00 PM."}
	if not state.call("sleep_until_morning"):
		return {"success": false, "message": "You cannot sleep right now."}
	# The day_changed listener already saves this transition exactly once.
	return {"success": true, "message": "You slept through the night. Day %d begins at 6:00 AM." % state.day}


func _update_npc_proximity() -> void:
	if _inside_house or _world == null or _player == null or _hud == null:
		return
	var props := _world.get_node_or_null("Props")
	var nearest: Node2D
	var nearest_distance: float = 48.0
	if props != null:
		for child in props.get_children():
			if not child is Node2D or not child.is_in_group("interactable_npc"):
				continue
			var npc := child as Node2D
			var distance := _player.global_position.distance_to(npc.global_position)
			if distance <= nearest_distance:
				nearest = npc
				nearest_distance = distance
	if nearest == null:
		if not _nearby_npc_id.is_empty():
			_nearby_npc_id = ""
			_hud.call("hide_npc_dialogue")
		return
	if nearest.name == _nearby_npc_id:
		return
	_nearby_npc_id = str(nearest.name)
	var shop_available := _nearby_npc_id in ["Mabel", "MarketKeeper"]
	var name_node := nearest.get_node_or_null("NameTag") as Label
	var npc_name := name_node.text if name_node != null else _nearby_npc_id.replace("_", " ")
	var greeting := "Welcome to the valley. Enjoy your day!"
	match _nearby_npc_id:
		"Mabel":
			greeting = "Hello there! Need seeds or supplies for the farm?"
		"VillageResident":
			greeting = "The woods are peaceful today. Follow the eastern road to the lake."
		"MarketKeeper":
			greeting = "Welcome to Bluebell Market! Fresh valley goods are on the stalls today."
		"Baker":
			greeting = "The ovens are warm and the bread is nearly ready."
		"Gardener":
			greeting = "The riverbank soil is rich. I am growing herbs and flowers there."
		"Traveler":
			greeting = "I crossed Willowbridge on my way into the valley. Lovely place, isn't it?"
	_hud.call("show_npc_dialogue", _nearby_npc_id, npc_name, greeting, shop_available)


func _on_npc_shop_requested(npc_id: String) -> void:
	if npc_id not in ["Mabel", "MarketKeeper"]:
		return
	if _hud != null:
		_hud.call("open_shop_for_npc", npc_id)


func _notification(what: int) -> void:
	if not is_inside_tree():
		return
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_PREDELETE:
		var state := get_node_or_null("/root/GameState")
		if state != null:
			state.call("set_clock_running", false)
		_save_current_world()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		var state := get_node_or_null("/root/GameState")
		if state != null:
			state.call("set_clock_running", not get_tree().paused)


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
	_player.set("z_index_origin_offset", INTERIOR_ORIGIN.y)
	_nearby_npc_id = ""
	if _hud != null:
		_hud.call("hide_npc_dialogue")
	_player.global_position = INTERIOR_ORIGIN + INTERIOR_PLAYER_SPAWN
	_snap_player_camera()
	apply_daylight_tint()
	_show_house_message("You step into your farmhouse. The bed is ready whenever you need it.")


func is_near_farmhouse_door() -> bool:
	return (
		not _inside_house
		and _current_zone_id == "harvest_farm"
		and _player != null
		and _player.global_position.distance_to(HOUSE_DOOR_POSITION) <= HOUSE_INTERACTION_RADIUS
	)


func _exit_farmhouse() -> void:
	if not _inside_house:
		return
	_save_current_world()
	_inside_house = false
	if _player != null:
		_player.set("z_index_origin_offset", 0.0)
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
	if _player.has_method("reset_camera_look_ahead"):
		_player.call("reset_camera_look_ahead")
	camera.position_smoothing_enabled = false
	camera.reset_smoothing()
	camera.position_smoothing_enabled = true


func _on_milestone_unlocked(_milestone_id: String, title: String) -> void:
	_show_house_message("MILESTONE UNLOCKED: " + title)
	_save_current_world()


func _on_day_changed(_new_day: int, _previous_day: int) -> void:
	_save_current_world()


func _save_current_world() -> void:
	if not is_inside_tree():
		return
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
	if gathering != null and gathering.is_resource_cell(cell):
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

	# The physical notice board at (39, 18) opens the daily village request.
	if _current_zone_id == "bluebell_village" and cell == Vector2i(39, 18):
		if _hud != null:
			_hud.call("open_daily_order_board")
		return


func _spawn_feedback(cell: Vector2i, message: String, tint: Color, sound_name: String) -> void:
	var world := get_node_or_null("HarvestFarmWorld")
	if world != null:
		var feedback := world.get_node_or_null("FeedbackEffects")
		if feedback != null and feedback.has_method("spawn_feedback"):
			feedback.call("spawn_feedback", cell, message, tint)

	var audio := get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method("play_sfx"):
		audio.call("play_sfx", sound_name)
