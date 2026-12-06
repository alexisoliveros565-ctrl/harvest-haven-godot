extends SceneTree

## Shared-clock, adaptive music and automatic NPC shop integration checks.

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
const DepthSort2D = preload("res://scripts/world/depth_sort_2d.gd")

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(20.0).timeout.connect(_on_watchdog_timeout)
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

	var state := root.get_node("GameState")
	var audio := root.get_node("AudioManager")
	_expect("distinct open, cancel and hover UI sounds are available", audio.has_sfx("ui_open") and audio.has_sfx("ui_cancel") and audio.has_sfx("ui_hover"))
	var kenney_keys: Array[String] = ["ui", "ui_open", "ui_cancel", "ui_hover", "ui_close", "ui_confirm", "ui_error", "ui_toggle"]
	var kenney_streams: Dictionary = audio.get("_streams")
	var all_kenney_sounds_loaded := true
	for sound_key in kenney_keys:
		all_kenney_sounds_loaded = all_kenney_sounds_loaded and audio.has_sfx(sound_key)
	_expect("curated Kenney CC0 interface sounds are loaded", all_kenney_sounds_loaded)
	_expect("primary UI click uses an imported WAV stream", kenney_streams.get("ui") is AudioStreamWAV)
	_expect("primary UI confirmation uses an imported WAV stream", kenney_streams.get("ui_confirm") is AudioStreamWAV)
	audio.call("set_world_context", "whispering_woods", true, "rain", 0.0)
	var ambience_state: Dictionary = audio.call("get_ambience_state")
	_expect("woods context starts a continuous wind layer", bool(ambience_state.get("wind_playing", false)))
	_expect("woods context starts a zone-specific night layer", bool(ambience_state.get("detail_playing", false)))
	_expect("rain weather adds a third ambience layer", bool(ambience_state.get("rain_playing", false)) and int(ambience_state.get("layer_count", 0)) == 3)
	var detail_player := audio.get_node("AmbienceDetailPlayer") as AudioStreamPlayer
	_expect("zone ambience is a loopable generated WAV", detail_player != null and detail_player.stream is AudioStreamWAV and (detail_player.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD)
	audio.call("set_weather_context", "clear", 0.0)
	ambience_state = audio.call("get_ambience_state")
	_expect("clear weather removes only the rain layer", not bool(ambience_state.get("rain_playing", true)) and bool(ambience_state.get("wind_playing", false)) and bool(ambience_state.get("detail_playing", false)))
	audio.call("set_ambience_enabled", false, 0.0)
	ambience_state = audio.call("get_ambience_state")
	_expect("ambient mute stops all three layers", int(ambience_state.get("layer_count", -1)) == 0)
	audio.call("set_ambience_enabled", true, 0.0)
	ambience_state = audio.call("get_ambience_state")
	_expect("ambient unmute restores wind and zone detail", bool(ambience_state.get("wind_playing", false)) and bool(ambience_state.get("detail_playing", false)))
	audio.call("set_world_context", "harvest_farm", false, "clear", 0.0)
	state.reset_new_game()
	state.call("set_clock_running", false)
	_expect("new day begins at 6:00 AM", state.clock_minutes == 6 * 60)
	_expect("night is false during morning", not state.call("is_night"))

	# Time advances independently of the active map and pauses when the app is paused.
	state.call("set_clock_running", true)
	state.call("_process", 1.0)
	state.call("set_clock_running", false)
	_expect("shared clock advances three in-game minutes per real second", state.clock_minutes == 6 * 60 + 3)

	# Nightfall switches the generated original music track.
	audio.call("play_music", "title", 0.0)
	var music_player := audio.get_node("MusicPlayer") as AudioStreamPlayer
	_expect("title theme stream is generated and playing", music_player != null and music_player.playing and music_player.stream != null)
	_expect("title theme is loopable", music_player != null and music_player.stream is AudioStreamWAV and (music_player.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD)

	state.call("set_clock_minutes", 20 * 60)
	_expect("8 PM is classified as night", state.call("is_night"))
	_expect("time signal selects the original night score", audio.get("_current_music_track") == "night")
	state.call("set_clock_minutes", 6 * 60)
	_expect("6 AM is classified as daytime", not state.call("is_night"))
	_expect("morning signal selects the original day score", audio.get("_current_music_track") == "day")

	var settings := root.get_node("SettingsManager")
	settings.call("set_music_volume", 0.25)
	_expect("music volume setting reaches AudioManager", is_equal_approx(float(settings.music_volume), 0.25) and audio.music_volume_db <= -11.9 and audio.music_volume_db >= -12.2)

	# The shared clock rolls the day forward at 6 AM even outside the original farm scene.
	var rollover_day: int = state.day
	state.call("set_clock_minutes", 5 * 60 + 59)
	state.call("set_clock_running", true)
	state.call("_process", 1.0)
	state.call("set_clock_running", false)
	_expect("clock automatically advances the day at 6 AM", state.day == rollover_day + 1)
	_expect("clock continues into the new morning after rollover", state.clock_minutes == 6 * 60 + 2)

	var game := MainScene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	state.call("set_clock_running", false)

	var player := game.get_node("Player") as CharacterBody2D
	var initial_world_audio: Dictionary = audio.call("get_ambience_state")
	_expect("gameplay starts with Harvest Farm ambience context", str(initial_world_audio.get("zone_id", "")) == "harvest_farm")
	_expect("farm gameplay starts its two outdoor ambience layers", bool(initial_world_audio.get("wind_playing", false)) and bool(initial_world_audio.get("detail_playing", false)))
	var farm_detail_stream: AudioStream = detail_player.stream if detail_player != null else null
	var lighting := game.get_node_or_null("WorldLighting") as CanvasModulate
	_expect("world lighting controller is part of the gameplay scene", lighting != null)
	if lighting != null:
		state.call("set_clock_minutes", 20 * 60)
		_expect("warm pixel lights turn on at night", int(lighting.call("get_active_light_count")) > 0)
		state.call("set_clock_minutes", 6 * 60)
		_expect("warm pixel lights switch off at morning", int(lighting.call("get_active_light_count")) == 0)

	# The action button and keyboard share one short input cooldown.
	player.global_position = Vector2(160.0, 160.0)
	var interaction_cells: Array[Vector2i] = []
	player.interaction_requested.connect(func(cell: Vector2i) -> void:
		interaction_cells.append(cell)
	)
	var expected_interaction_cell: Vector2i = player.call("get_interaction_cell")
	player.call("request_interaction")
	player.call("request_interaction")
	_expect("rapid duplicate interactions are blocked by the cooldown", interaction_cells.size() == 1)
	_expect("interaction targets the single tile in front of the player", interaction_cells.size() == 1 and interaction_cells[0] == expected_interaction_cell)
	player.call("queue_interaction_request")
	_expect("a recent interaction press is buffered during cooldown", bool(player.call("has_buffered_interaction")))
	player.call("_process", 0.18)
	_expect("buffered interaction fires once when its cooldown ends", interaction_cells.size() == 2 and not bool(player.call("has_buffered_interaction")))
	player.call("_process", 0.18)
	player.call("request_interaction")
	_expect("interaction becomes available again after 0.18 seconds", interaction_cells.size() == 3)
	var touch_hud := game.get_node("GameHUD")
	player.call("request_interaction")
	touch_hud.call("_on_action_pressed")
	_expect("Android Action button queues an interaction during cooldown", bool(player.call("has_buffered_interaction")))
	player.call("_process", 0.18)
	_expect("Android Action button buffer is consumed exactly once", interaction_cells.size() == 4 and not bool(player.call("has_buffered_interaction")))

	var player_camera := player.get_node("Camera2D") as Camera2D
	player.call("_update_camera_look_ahead", Vector2.RIGHT, 1.0)
	_expect("camera looks slightly ahead in the movement direction", player_camera.offset.x > 0.0 and is_zero_approx(player_camera.offset.y))
	player.call("reset_camera_look_ahead")
	_expect("camera look-ahead resets cleanly after a transition", player_camera.offset == Vector2.ZERO)
	var mabel := game.get_node("HarvestFarmWorld/Props/Mabel") as Node2D
	_expect("Mabel has the new idle motion controller", mabel != null and mabel.get_script() != null and str(mabel.get_script().resource_path).ends_with("npc_motion.gd"))
	_expect("Mabel is registered as an interactable NPC", mabel != null and mabel.is_in_group("interactable_npc"))
	if mabel != null:
		var mabel_start_y: float = mabel.global_position.y
		mabel.set("_walk_axis", Vector2.DOWN)
		mabel.set("_walk_direction", 1.0)
		mabel.set("_walk_remaining", 12.0)
		mabel.set("_walking", true)
		mabel.call("_process", 0.25)
		_expect("NPC movement advances its world-space foot position", mabel.global_position.y > mabel_start_y)
		_expect("NPC depth order updates as it walks vertically", mabel.z_index == DepthSort2D.calculate_z_index(mabel.global_position.y))
	var player_sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D
	player.call("_physics_process", 0.35)
	_expect("player idle animation has subtle breathing motion", absf(player_sprite.position.y) > 0.01)
	_expect("player uses the shared world-space depth calculation", player.z_index == DepthSort2D.calculate_z_index(player.global_position.y, player.z_index_origin_offset))
	var hud := game.get_node("GameHUD")
	var dialogue := hud.get_node("HUDRoot/NPCDialoguePanel") as PanelContainer
	var shop := hud.get_node("HUDRoot/ShopPanel") as PanelContainer

	# Move within the real Mabel NPC radius to trigger dialogue with no ACTION press.
	player.global_position = Vector2(664, 184)
	game.call("_process", 0.016)
	_expect("approaching Mabel automatically opens dialogue", dialogue.visible)
	_expect("Mabel is identified by her name tag", str(hud.get_node("HUDRoot/NPCDialoguePanel/NPCDialogueLayout/NPCDialogueHeader/NPCName").text) == "MABEL")

	# Selecting Browse Goods opens the existing transactional shop panel.
	hud.call("_on_npc_shop_pressed")
	_expect("Mabel dialogue exposes the shop interaction", shop.visible)
	_expect("shop opens modal scrim", bool(hud.get_node("HUDRoot/ModalScrim").visible))
	_expect("action buttons are hidden while shop is open", not hud.get_node("HUDRoot/ActionButton").visible and not hud.get_node("HUDRoot/SleepButton").visible)
	_expect("shop is branded for Mabel", str(hud.get_node("HUDRoot/ShopPanel/ShopLayout/ShopHeader/ShopTitle").text).contains("MABEL"))
	_expect("shop includes the existing seed purchase", hud.get_node_or_null("HUDRoot/ShopPanel/ShopLayout/ShopColumns/ShopSupplies/BuySeed") != null)
	_expect("shop includes existing forage and lake sale options", hud.get_node_or_null("HUDRoot/ShopPanel/ShopLayout/ShopColumns/ShopGoods/SellGoodsGrid/SellBlueberries") != null and hud.get_node_or_null("HUDRoot/ShopPanel/ShopLayout/ShopColumns/ShopGoods/SellGoodsGrid/SellLakeFish") != null)

	game.call("_travel_to_zone", "bluebell_village", Vector2(56, 392))
	await create_timer(0.7).timeout
	var village_audio: Dictionary = audio.call("get_ambience_state")
	var village_detail_stream: AudioStream = detail_player.stream if detail_player != null else null
	_expect("zone transition selects the village ambience context", str(village_audio.get("zone_id", "")) == "bluebell_village")
	_expect("village transition fades to its own cached audio stream", village_detail_stream != null and village_detail_stream != farm_detail_stream)
	game.call("_travel_to_zone", "harvest_farm", Vector2(840, 312))
	await create_timer(0.7).timeout
	var farm_audio: Dictionary = audio.call("get_ambience_state")
	_expect("returning home restores farm ambience context", str(farm_audio.get("zone_id", "")) == "harvest_farm")
	_expect("return trip reuses the cached farm ambience stream", detail_player != null and detail_player.stream == farm_detail_stream)
	game.queue_free()
	await process_frame
	print("Harvest Haven time/audio/NPC tests: %d passed, %d failed." % [passed, failed])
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



func _on_watchdog_timeout() -> void:
	if failed == 0:
		failed = 1
	push_error("Time, audio and NPC integration test timed out.")
	quit(1)
