extends SceneTree

## End-to-end tests for automatic region travel and the discovered-area map.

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
const CommissionScript: Script = preload("res://scripts/systems/commission_system.gd")
const SettingsScript: Script = preload("res://scripts/core/settings_manager.gd")
const ZoneRoutePlanner = preload("res://scripts/core/zone_route_planner.gd")
const WorldMapViewScript: Script = preload("res://scripts/ui/world_map_view.gd")

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(15.0).timeout.connect(_on_test_watchdog_timeout)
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
	_ensure_autoload("CommissionSystem", CommissionScript)

	var manager := root.get_node("WorldManager")
	var world_id: String = manager.call("create_world", "Zone Travel Test", 731905)
	_expect(not world_id.is_empty(), "zone test world is created")
	if world_id.is_empty():
		quit(1)
		return

	var game := MainScene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var player := game.get_node("Player") as CharacterBody2D
	_expect(game.call("get_current_zone_id") == "harvest_farm", "new world begins at Harvest Farm")
	_expect(manager.call("get_discovered_zones").has("harvest_farm"), "starting farm is discovered")
	_expect(manager.call("get_zone_route", "harvest_farm", "stonefall_mine") == ["harvest_farm", "bluebell_village", "whispering_woods", "stonefall_mine"], "A* finds the connected route from the farm to Stonefall Mine")
	_expect(manager.call("get_zone_route", "harvest_farm", "unknown_zone").is_empty(), "A* rejects unknown region IDs")
	_expect(manager.call("get_next_exploration_route", "harvest_farm") == ["harvest_farm", "bluebell_village"], "exploration guidance points to the next undiscovered frontier")

	# Leave the farm to the market square.
	player.global_position = Vector2(872, 312)
	game.set("_zone_transition_cooldown", 0.0)
	game.call("_process", 0.016)
	await process_frame
	await process_frame
	_expect(game.call("get_current_zone_id") == "bluebell_village", "farm exit automatically enters Bluebell Village")
	var village := game.get_node("Zone_bluebell_village")
	_expect(village.call("get_ground_cell_count") == 72 * 48, "village generates a full 72x48 tile map")
	_expect(village.get_node_or_null("Willowbridge") != null, "Bluebell Village has a walkable wooden river bridge")
	var cottage_sprite := village.get_node_or_null("Props/Cottage_West") as Sprite2D
	_expect(cottage_sprite != null, "village cottage keeps its stable sprite node")
	if cottage_sprite != null:
		_expect(is_equal_approx(cottage_sprite.offset.y, -24.0), "cottage visual is bottom-anchored for Y sorting")
		_expect(cottage_sprite.z_index == roundi(cottage_sprite.position.y), "cottage depth follows its ground contact")
	var well_sprite := village.get_node_or_null("Props/VillageWell") as Sprite2D
	_expect(well_sprite != null, "village well keeps its stable prop node")
	if well_sprite != null:
		_expect(is_equal_approx(well_sprite.offset.y, -16.0), "well visual is bottom-anchored for Y sorting")
		_expect(well_sprite.z_index == roundi(well_sprite.position.y), "well depth follows its ground contact")
	var baker_node := village.get_node_or_null("Props/Baker") as Node2D
	var baker_sprite := village.get_node_or_null("Props/Baker/AnimatedSprite2D") as AnimatedSprite2D
	_expect(baker_node != null and baker_sprite != null, "village NPC keeps its stable actor and sprite nodes")
	if baker_node != null and baker_sprite != null:
		_expect(is_equal_approx(baker_node.position.y, 516.0), "NPC root is anchored to the feet rather than the body center")
		_expect(is_equal_approx(baker_sprite.offset.y, -12.0), "NPC sprite draws above its foot anchor")
		var baker_name := village.get_node_or_null("Props/Baker/NameTag") as Label
		_expect(baker_name != null and is_equal_approx(baker_name.position.y, -40.0), "NPC name tag retains its screen position after foot anchoring")
	_expect(village.get_node_or_null("RiverCollision_304") != null and village.get_node_or_null("RiverCollision_856") != null, "river water blocks both banks but leaves the bridge crossing open")
	var water_animator := village.get_node_or_null("ZoneWaterAnimation")
	_expect(water_animator != null and int(water_animator.call("get_ripple_count")) >= 14, "village river has animated pixel ripples")
	var water_material := water_animator.get("material") as ShaderMaterial if water_animator != null else null
	_expect(water_material != null, "zone water uses the dedicated pixel shimmer shader")
	if water_material != null:
		_expect(water_material.shader != null and water_material.shader.resource_path.ends_with("pixel_water_shimmer.gdshader"), "zone water loads the project pixel shimmer shader")
		_expect(is_equal_approx(float(water_material.get_shader_parameter("shimmer_strength")), 0.035), "water shimmer remains within the subtle pixel-art intensity target")
	for bystander_id in ["Baker", "Gardener", "Traveler"]:
		var bystander := village.get_node_or_null("Props/" + bystander_id) as Node2D
		_expect(bystander != null and bystander.is_in_group("interactable_npc"), bystander_id + " is a walking interactable bystander")
		_expect(bystander != null and bystander.get_script() != null and str(bystander.get_script().resource_path).ends_with("npc_motion.gd"), bystander_id + " uses the NPC animation controller")
	_expect(village.get_node("Willowbridge").get_script() != null and str(village.get_node("Willowbridge").get_script().resource_path).ends_with("river_bridge.gd"), "Willowbridge uses its pixel-art bridge renderer")
	var zone_ambience := village.get_node_or_null("ZoneAmbience")
	_expect(zone_ambience != null, "generated village has a background ambience layer")
	_expect(zone_ambience != null and int(zone_ambience.call("get_particle_count")) >= 34, "village ambience includes gentle motes, drifting leaves and a small firefly group")
	for cottage_id in ["Cottage_NorthWest", "Cottage_NorthEast", "Cottage_SouthWest", "Cottage_SouthEast"]:
		_expect(village.get_node_or_null("Props/" + cottage_id) != null, cottage_id + " is visible in the village outskirts")
	var village_npc_ids := ["VillageResident", "MarketKeeper", "Baker", "Gardener", "Traveler", "Innkeeper", "Scholar", "Fisher"]
	var unique_npc_regions: Dictionary = {}
	for npc_id in village_npc_ids:
		var npc_node := village.get_node_or_null("Props/" + npc_id) as Node2D
		var npc_sprite: AnimatedSprite2D = null
		if npc_node != null:
			npc_sprite = npc_node.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		_expect(npc_sprite != null, npc_id + " has its own animated character sprite")
		if npc_sprite != null:
			var first_frame := npc_sprite.sprite_frames.get_frame_texture("walk_down", 0) as AtlasTexture
			_expect(first_frame != null, npc_id + " uses a pixel atlas frame")
			if first_frame != null and first_frame.atlas != null:
				unique_npc_regions[str(first_frame.atlas.get_instance_id())] = true
			_expect(npc_sprite.sprite_frames.has_animation("work"), npc_id + " includes a profession action animation")
	_expect(unique_npc_regions.size() == 8, "all eight village residents use visually distinct sprite frames")
	_expect(manager.call("get_discovered_zones").has("bluebell_village"), "village discovery is persisted")
	var next_route: Array[String] = manager.call("get_next_exploration_route", "bluebell_village")
	_expect(next_route == ["bluebell_village", "whispering_woods"], "A* routes through known regions to the nearest unexplored frontier")
	var route_preview := Control.new()
	route_preview.set_script(WorldMapViewScript)
	route_preview.size = Vector2(270, 160)
	root.add_child(route_preview)
	route_preview.call("set_map_data", ["harvest_farm", "bluebell_village"], "bluebell_village")
	_expect(route_preview.call("get_suggested_route") == next_route, "valley map highlights the same A* exploration route")
	route_preview.queue_free()
	await process_frame
	var village_resident := village.get_node_or_null("Props/VillageResident") as Node2D
	_expect(village_resident != null and village_resident.get_script() != null and str(village_resident.get_script().resource_path).ends_with("npc_motion.gd"), "village resident has the NPC motion controller")
	_expect(village_resident != null and village_resident.is_in_group("interactable_npc"), "village resident is registered for proximity dialogue")
	_expect(village.get_node_or_null("Props/NoticeBoardMarker") != null, "daily request board has a gently bobbing pixel marker")
	_expect(village.get_node_or_null("Props/NoticeBoardCollision") != null, "daily request board blocks walking through its stand")
	var board_hud := game.get_node("GameHUD")
	game.call("_on_player_interaction_requested", Vector2i(39, 18))
	var request_panel := board_hud.get_node("HUDRoot/CommissionPanel") as Control
	var request_title := request_panel.get_node("CommissionLayout/OrderCard/OrderRow/OrderCopy/OrderTitle") as Label
	var request_button := request_panel.get_node("CommissionLayout/CommissionFooter/CommissionTurnIn") as Button
	_expect(request_panel.visible, "notice board opens the daily request panel")
	_expect(request_title.text == "A Stack of Firewood", "request panel shows the active village order")
	_expect(request_button.disabled, "delivery stays disabled until the player has enough items")
	var board_inventory := root.get_node("Inventory")
	var board_state := root.get_node("GameState")
	var coins_before_delivery: int = board_state.coins
	_expect(board_inventory.add_item("wood", 4), "player can add the requested wood to their bag")
	_expect(not request_button.disabled, "request board updates when the bag gains enough wood")
	var request_progress := request_panel.get_node("CommissionLayout/CommissionInfo/CommissionProgress") as Label
	_expect(request_progress.text == "WOOD IN BAG  4 / 4", "request board shows the exact item and live delivery count")
	request_button.pressed.emit()
	_expect(board_state.coins == coins_before_delivery + 40, "delivering the order pays its coin reward")
	_expect(board_inventory.get_count("wood") == 0, "delivering the order consumes only the requested wood")
	_expect(request_button.disabled and request_button.text == "DONE TODAY", "completed order cannot be claimed a second time")
	var cancel_board := InputEventAction.new()
	cancel_board.action = "ui_cancel"
	cancel_board.pressed = true
	board_hud.call("handle_cancel_input", cancel_board)
	_expect(not request_panel.visible and not board_hud.get_node("HUDRoot/ModalScrim").visible, "Back closes the commission board and restores gameplay")
	board_hud.call("open_daily_order_board")
	var request_close := request_panel.get_node("CommissionLayout/CommissionHeader/CommissionClose") as Button
	request_close.pressed.emit()
	_expect(not request_panel.visible, "commission board X closes the panel")

	# Walk east through the market to the woodland trail.
	player.global_position = Vector2(1128, 392)
	game.set("_zone_transition_cooldown", 0.0)
	game.call("_process", 0.016)
	await process_frame
	await process_frame
	_expect(game.call("get_current_zone_id") == "whispering_woods", "village east road enters Whispering Woods")
	var woods := game.get_node("Zone_whispering_woods")
	_expect(woods.call("get_ground_cell_count") == 72 * 48, "woods generates a full 72x48 tile map")

	# Visit the lake from the eastern woodland path.
	player.global_position = Vector2(1128, 392)
	game.set("_zone_transition_cooldown", 0.0)
	game.call("_process", 0.016)
	await process_frame
	await process_frame
	_expect(game.call("get_current_zone_id") == "bluebell_lake", "woods east path enters Bluebell Lake")
	_expect(manager.call("get_discovered_zones").has("bluebell_lake"), "lake discovery is persisted")

	# Return west to the woods and approach the southern mine trail.
	player.global_position = Vector2(24, 392)
	game.set("_zone_transition_cooldown", 0.0)
	game.call("_process", 0.016)
	await process_frame
	await process_frame
	_expect(game.call("get_current_zone_id") == "whispering_woods", "lake west path returns to Whispering Woods")

	player.global_position = Vector2(568, 744)
	game.set("_zone_transition_cooldown", 0.0)
	game.call("_process", 0.016)
	await process_frame
	await process_frame
	_expect(game.call("get_current_zone_id") == "stonefall_mine", "southern forest trail enters Stonefall Mine")
	_expect(manager.call("get_discovered_zones").has("stonefall_mine"), "mine discovery is persisted")

	# Use the map button: all visited places should be visible and current location highlighted.
	var hud := game.get_node("GameHUD")
	hud.call("_on_map_pressed")
	var map_panel := hud.get_node("HUDRoot/WorldMapPanel") as PanelContainer
	var map_view := hud.get_node("HUDRoot/WorldMapPanel/MapLayout/WorldMapView")
	_expect(map_panel.visible, "map button opens valley map")
	_expect(map_view.discovered_zones.size() == 5, "map reveals each visited destination")
	_expect(map_view.current_zone == "stonefall_mine", "map highlights current destination")
	var journey_progress: Dictionary = root.get_node("GameState").call("get_journey_progress")
	_expect(int(journey_progress.get("regions", 0)) == 5, "all five discovered regions update the Valley Steward journey")
	_expect(journey_progress.get("milestones", []).has("valley_explorer"), "visiting all five regions unlocks Valley Explorer")

	# Exit the mine north, then walk back through the woods and village to the farm.
	player.global_position = Vector2(568, 24)
	game.set("_zone_transition_cooldown", 0.0)
	game.call("_process", 0.016)
	await process_frame
	await process_frame
	_expect(game.call("get_current_zone_id") == "whispering_woods", "mine entrance returns to the forest path")

	player.global_position = Vector2(24, 392)
	game.set("_zone_transition_cooldown", 0.0)
	game.call("_process", 0.016)
	await process_frame
	await process_frame
	_expect(game.call("get_current_zone_id") == "bluebell_village", "woodland west trail returns to the village")

	player.global_position = Vector2(24, 392)
	game.set("_zone_transition_cooldown", 0.0)
	game.call("_process", 0.016)
	await process_frame
	await process_frame
	_expect(game.call("get_current_zone_id") == "harvest_farm", "village west gate returns to the home farm")

	game.queue_free()
	print("Harvest Haven zone tests: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _ensure_autoload(node_name: String, script: Script) -> void:
	if root.get_node_or_null(node_name) != null:
		return
	var node := script.new() as Node
	node.name = node_name
	root.add_child(node)


func _expect(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS: " + label)
	else:
		failed += 1
		push_error("FAIL: " + label)


func _on_test_watchdog_timeout() -> void:
	if failed == 0:
		failed = 1
	push_error("Zone travel integration test timed out.")
	print("Harvest Haven zone tests: %d passed, %d failed (watchdog)." % [passed, failed])
	quit(1)
