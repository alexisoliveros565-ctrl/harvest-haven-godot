extends SceneTree

## Checks the first visual/audio polish pass through the real main scene.

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	create_timer(12.0).timeout.connect(_on_test_watchdog_timeout)
	var packed: PackedScene = load("res://scenes/main.tscn")
	_expect(packed != null, "main scene loads")
	if packed == null:
		quit(1)
		return

	var game: Node = packed.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	var world := game.get_node_or_null("HarvestFarmWorld")
	_expect(world != null, "farm world exists")
	if world != null:
		var ground_layer := world.get_node_or_null("Ground") as TileMapLayer
		var crop_layer := world.get_node_or_null("FarmPlots") as TileMapLayer
		var prop_layer := world.get_node_or_null("Props") as Node2D
		_expect(ground_layer != null and ground_layer.tile_set != null, "base terrain is owned by its own TileMapLayer")
		_expect(crop_layer != null and crop_layer.tile_set != null, "farm plots use a separate TileMapLayer")
		_expect(prop_layer != null and prop_layer.y_sort_enabled, "world props use Y-sorting for top-down depth")
	var world_lighting := game.get_node_or_null("WorldLighting") as CanvasModulate
	_expect(world_lighting != null, "world-wide ambient lighting controller exists")
	if world_lighting != null:
		var light_count: int = int(world_lighting.call("get_light_count"))
		_expect(light_count > 0, "farm torches and campfire receive real 2D point lights")
		_expect(light_count <= 4, "local point lights are capped for mobile performance")
	var foliage_nodes := get_nodes_in_group("reactive_foliage")
	_expect(foliage_nodes.size() >= 10, "tree and grass sprites register as reactive foliage")
	if not foliage_nodes.is_empty():
		var foliage := foliage_nodes[0] as AnimatedSprite2D
		_expect(foliage.get_script() != null and str(foliage.get_script().resource_path).ends_with("reactive_foliage.gd"), "reactive foliage uses the shared bend controller")
	if world != null:
		var ground := world.get_node("Ground") as TileMapLayer
		_expect(ground.get_node_or_null("DirtPathDetails") != null, "winding farm path has a crisp pixel-detail overlay")
		_expect(ground.get_cell_atlas_coords(Vector2i(28, 7)) == Vector2i(6, 0), "pond has a sandy shoreline terrain tile")
		_expect(ground.get_cell_atlas_coords(Vector2i(46, 28)) == Vector2i(7, 0), "farm has a separate stony terrain patch")
		_expect(ground.get_cell_atlas_coords(Vector2i(10, 17)) == Vector2i(5, 0), "winding dirt path still connects the farmhouse approach")
	if world != null:
		var props := world.get_node_or_null("Props")
		_expect(props != null, "world prop layer exists")
		if props != null:
			for yard_prop in ["PorchPlanterLeft", "PorchPlanterRight", "FarmBench", "FarmMailbox", "YardBarrel", "YardCrate", "GardenFlowers_West", "GardenFlowers_East", "OrchardMushrooms", "QuarryRocks", "NorthFallenLog", "OldTreeStump", "SeedSacks"]:
				_expect(props.get_node_or_null(yard_prop) != null, "farmhouse yard contains " + yard_prop)
			for landmark in ["ChickenPen_North_16", "ChickenPen_East_11", "MarketRedStall", "MarketBlueStall", "MarketNoticeBoard", "FarmWell", "BarnHaystack", "Farmhand_Tomas", "DecorativeTree_2_12"]:
				_expect(props.get_node_or_null(landmark) != null, "farm world landmark exists: " + landmark)
			var decoration_count := 0
			for decoration in props.get_children():
				if decoration.is_in_group("world_decoration"):
					decoration_count += 1
			_expect(decoration_count >= 80, "farm has a dense authored scenery layer (at least eighty decoration roots)")
			_expect(props.get_node_or_null("Hen_Speckle") != null, "five roaming hens populate the fenced paddock")
			_expect(world.get_node_or_null("FarmBenchCollision") != null and world.get_node_or_null("FarmMailboxCollision") != null, "yard furniture has real collision blockers")
			var farmhouse_sprite := props.get_node_or_null("FarmhouseSprite") as Sprite2D
			_expect(farmhouse_sprite != null, "farmhouse keeps its stable visual node")
			if farmhouse_sprite != null:
				_expect(
					is_equal_approx(farmhouse_sprite.offset.y, -float(farmhouse_sprite.texture.get_height()) * 0.5),
					"farmhouse sprite origin is anchored to its visible ground edge"
				)
				_expect(farmhouse_sprite.z_index == roundi(farmhouse_sprite.position.y), "farmhouse depth follows its ground anchor")
			var farmhouse_collision := world.get_node_or_null("FarmhouseCollision") as StaticBody2D
			_expect(farmhouse_collision != null, "farmhouse collision remains a separate world object")
			if farmhouse_collision != null:
				_expect(is_equal_approx(farmhouse_collision.position.y, 215.0), "farmhouse collision footprint stays on its authored door-side position")
			var bench_sprite := props.get_node_or_null("FarmBench") as Sprite2D
			_expect(bench_sprite != null, "farm bench keeps its stable visual node")
			if bench_sprite != null:
				_expect(is_equal_approx(bench_sprite.offset.y, -8.0), "bench visual uses its bottom edge as the depth origin")
				_expect(bench_sprite.z_index == roundi(bench_sprite.position.y), "bench depth follows its ground anchor")
			var tree_root := props.get_node_or_null("DecorativeTree_2_12") as Node2D
			var tree_leaves := props.get_node_or_null("DecorativeTree_2_12/Leaves") as AnimatedSprite2D
			_expect(tree_root != null and tree_leaves != null, "decorative tree retains its anchor and leaves nodes")
			if tree_root != null and tree_leaves != null:
				_expect(is_equal_approx(tree_root.position.y, 211.0), "tree root is positioned at the canopy sprite ground contact")
				_expect(tree_leaves.position == Vector2.ZERO and is_equal_approx(tree_leaves.offset.y, -20.0), "tree canopy renders above its foot anchor")
				_expect(tree_root.z_index == roundi(tree_root.position.y), "tree depth follows the trunk base")
			var torch := props.get_node_or_null("Torch_FarmGateLeft/AnimatedSprite2D") as AnimatedSprite2D
			var campfire := props.get_node_or_null("Campfire_Clearing/AnimatedSprite2D") as AnimatedSprite2D
			_expect(torch != null, "animated CC0 farm-gate torch is placed")
			_expect(campfire != null, "animated CC0 clearing campfire is placed")
			_expect(props.get_node_or_null("Bush_16_24/ForageVisual") != null, "blueberry bush model is placed")
			_expect(props.get_node_or_null("Herb_6_25/ForageVisual") != null, "wild herb model is placed")
			if torch != null:
				_expect(torch.sprite_frames.has_animation("torch"), "torch animation is assigned")
			if campfire != null:
				_expect(campfire.sprite_frames.has_animation("campfire"), "campfire animation is assigned")
		var ambience := world.get_node_or_null("WorldAmbience")
		_expect(ambience != null, "world ambience node exists")
		if ambience != null:
			_expect(int(ambience.call("get_particle_count")) >= 30, "wind, leaf and firefly ambience particles are active")
			_expect_equal("farm ambience keeps eighty-seven reusable particle slots", ambience.call("get_particle_pool_capacity"), 87)
			var weather_name: String = str(ambience.call("get_weather_name"))
			_expect(["clear", "cloudy", "rain"].has(weather_name), "daily weather is a supported state")
			var clock_text: String = str(ambience.call("get_clock_text"))
			_expect(clock_text.contains("AM") or clock_text.contains("PM"), "world clock returns a readable time")
			_expect_equal("rain drops use a fixed fifty-two-slot pool", ambience.call("get_rain_pool_capacity"), 52)
			ambience.call("_set_weather_for_day", 1)
			_expect_equal("clear weather deactivates rain without releasing its pool", ambience.call("get_rain_particle_count"), 0)
			ambience.call("_set_weather_for_day", 2)
			_expect_equal("weather changes reuse the same rain pool", ambience.call("get_rain_pool_capacity"), 52)
			var active_rain: int = int(ambience.call("get_rain_particle_count"))
			_expect(active_rain == 0 or active_rain == 52, "rain pool activates all drops as one bounded batch")
		var feedback := world.get_node_or_null("FeedbackEffects")
		_expect(feedback != null, "item feedback node exists")
		if feedback != null:
			feedback.call("spawn_feedback", Vector2i(12, 23), "+1 TURNIP", Color(1.0, 0.84, 0.43))
			_expect_equal("feedback effect is queued", feedback.call("get_effect_count"), 1)
			_expect_equal("feedback system preallocates twelve burst slots", feedback.call("get_pool_capacity"), 12)
			for burst_index in range(20):
				feedback.call("spawn_feedback", Vector2i(12 + burst_index % 4, 23), "+1", Color(1.0, 0.84, 0.43))
			_expect_equal("rapid feedback bursts never exceed the fixed pool", feedback.call("get_effect_count"), 12)
			_expect(int(feedback.call("get_active_particle_count")) <= 84, "pooled feedback particles stay within eighty-four slots")
			feedback.call("_process", 1.0)
			_expect_equal("expired feedback slots return to the pool", feedback.call("get_effect_count"), 0)

	var audio := root.get_node_or_null("AudioManager")
	_expect(audio != null, "audio manager autoload exists")
	if audio != null:
		_expect(audio.call("has_sfx", "ui"), "UI sound is available")
		_expect(audio.call("has_sfx", "harvest"), "harvest sound is available")
		_expect(audio.call("has_sfx", "water"), "watering sound is available")

	var hud := game.get_node_or_null("GameHUD")
	_expect(hud != null, "HUD exists")
	if hud != null:
		_expect(hud.get_node_or_null("HUDRoot/StatusCard") != null, "redesigned status card exists")
		_expect(hud.get_node_or_null("HUDRoot/StatusCard/StatusStack/ClockWeather") != null, "HUD displays the live clock and weather")
		_expect(hud.get_node_or_null("HUDRoot/Hotbar") != null, "inventory hotbar exists")
		var hotbar_seed_icon := hud.get_node_or_null("HUDRoot/Hotbar/HotbarSlots/Slot_turnip_seed/SlotContent/Icon")
		_expect(hotbar_seed_icon != null, "hotbar seed has a real pixel icon")
		_expect(hud.get_node_or_null("HUDRoot/BagButton") != null, "inventory bag button exists")
		_expect(hud.get_node_or_null("HUDRoot/MapButton") != null, "world map button exists")
		var toolbar_pause := hud.get_node_or_null("HUDRoot/PauseButton") as Button
		var toolbar_map := hud.get_node("HUDRoot/MapButton") as Button
		var toolbar_bag := hud.get_node("HUDRoot/BagButton") as Button
		_expect(toolbar_pause != null, "pause button exists in the top-right utility toolbar")
		if toolbar_pause != null:
			_expect(toolbar_pause.custom_minimum_size == Vector2(48, 48), "pause target matches the 48px map and bag targets")
			var pause_circle := toolbar_pause.get_theme_stylebox("normal") as StyleBoxFlat
			_expect(pause_circle != null and pause_circle.corner_radius_top_left == 24, "pause control uses the same circular pixel-button style")
			_expect(not toolbar_pause.get_global_rect().intersects(toolbar_map.get_global_rect()), "pause and map controls do not overlap")
			_expect(not toolbar_pause.get_global_rect().intersects(toolbar_bag.get_global_rect()), "pause and bag controls do not overlap")
			_expect(not toolbar_map.get_global_rect().intersects(toolbar_bag.get_global_rect()), "map and bag controls do not overlap")
		var hotbar := hud.get_node("HUDRoot/Hotbar") as Control
		var hud_root := hud.get_node("HUDRoot") as Control
		_expect(is_equal_approx(hotbar.anchor_left, 0.5) and is_equal_approx(hotbar.anchor_right, 0.5), "hotbar is horizontally centered for expanded aspect ratios")
		_expect(is_equal_approx(hotbar.anchor_top, 1.0) and is_equal_approx(hotbar.anchor_bottom, 1.0), "hotbar is anchored to the bottom safe area")
		var old_hud_size := hud_root.size
		hud_root.size = Vector2(800.0, 360.0)
		await process_frame
		_expect(is_equal_approx(hotbar.get_global_rect().position.x, 258.0), "hotbar remains centered in an 800x360 expanded viewport")
		hud_root.size = old_hud_size
		await process_frame
		var action_button := hud.get_node("HUDRoot/ActionButton") as Control
		var sleep_button := hud.get_node("HUDRoot/SleepButton") as Control
		var action_circle := action_button.get_theme_stylebox("normal") as StyleBoxFlat
		_expect(action_button.custom_minimum_size == Vector2(56, 56) and action_circle != null and action_circle.corner_radius_top_left == 28, "primary action uses a crisp 56px circular touch target")
		_expect(action_button.get_theme_font_size("font_size") == 12, "primary action text keeps its 12px label size")
		var rest_circle := sleep_button.get_theme_stylebox("normal") as StyleBoxFlat
		_expect(sleep_button.custom_minimum_size == Vector2(56, 56) and rest_circle != null and rest_circle.corner_radius_top_left == 28, "rest control is circular and thumb-sized")
		_expect(sleep_button.get_theme_font_size("font_size") == 10, "sleep control text keeps its 10px label size")
		var bag_circle := hud.get_node("HUDRoot/BagButton").get_theme_stylebox("normal") as StyleBoxFlat
		_expect(bag_circle != null and bag_circle.corner_radius_top_left == 24, "bag control uses a circular button skin")
		var map_circle := hud.get_node("HUDRoot/MapButton").get_theme_stylebox("normal") as StyleBoxFlat
		_expect(map_circle != null and map_circle.corner_radius_top_left == 24, "map control uses a circular button skin")
		var shop_control := hud.get_node("HUDRoot/ShopButton") as Button
		var shop_circle := shop_control.get_theme_stylebox("normal") as StyleBoxFlat
		_expect(shop_control.custom_minimum_size == Vector2(56, 56) and shop_circle != null and shop_circle.corner_radius_top_left == 28, "shop touch control uses a circular 56px target")
		_expect(hud.get_node("HUDRoot/BagButton").custom_minimum_size == Vector2(48, 48), "bag touch target remains square at 48px")
		_expect(hud.get_node("HUDRoot/MapButton").custom_minimum_size == Vector2(48, 48), "map touch target remains square at 48px")
		var bag_utility := hud.get_node("HUDRoot/BagButton") as Button
		var map_utility := hud.get_node("HUDRoot/MapButton") as Button
		_expect(bag_utility.get_theme_font_size("font_size") == 10, "bag utility label remains readable at 10px")
		_expect(map_utility.get_theme_font_size("font_size") == 10, "map utility label remains readable at 10px")
		_expect(not action_button.get_global_rect().intersects(hotbar.get_global_rect()), "action button is clear of the hotbar")
		_expect(not sleep_button.get_global_rect().intersects(hotbar.get_global_rect()), "sleep button is clear of the hotbar")
		_expect(not hud.get_node("HUDRoot/BagButton").get_global_rect().intersects(hud.get_node("HUDRoot/MapButton").get_global_rect()), "bag and map buttons do not overlap")
		hud.call("_on_bag_pressed")
		var modal_bag_panel := hud.get_node("HUDRoot/InventoryPanel") as PanelContainer
		var modal_scrim := hud.get_node("HUDRoot/ModalScrim") as ColorRect
		_expect(modal_bag_panel.visible and modal_scrim.visible, "inventory opens with a blocking modal overlay")
		_expect(not action_button.visible and not sleep_button.visible, "gameplay controls hide while inventory is open")
		hud.get_node("HUDRoot/InventoryPanel/InventoryLayout/BagHeader/BagClose").pressed.emit()
		_expect(not modal_bag_panel.visible and not modal_scrim.visible, "closing inventory restores the game view")
		_expect(action_button.visible and sleep_button.visible, "closing inventory restores action controls")
		_expect(hud.get_node_or_null("HUDRoot/WorldMapPanel") != null, "world map panel exists")
		var world_map_layout := hud.get_node("HUDRoot/WorldMapPanel") as Control
		_expect(is_equal_approx(world_map_layout.anchor_left, 0.5) and is_equal_approx(world_map_layout.anchor_right, 0.5), "world map panel is centered within the current viewport")
		hud.call("_on_map_pressed")
		var world_map_panel := hud.get_node_or_null("HUDRoot/WorldMapPanel") as PanelContainer
		var scrim := modal_scrim
		_expect(world_map_panel != null and world_map_panel.visible, "world map opens from its button handler")
		_expect(scrim.visible, "world map opens its touch-blocking modal scrim")
		_expect(not action_button.visible and not sleep_button.visible, "gameplay buttons hide while a modal is open")
		if world_map_panel != null:
			hud.get_node("HUDRoot/WorldMapPanel/MapLayout/MapHeader/MapClose").pressed.emit()
			_expect(not world_map_panel.visible, "world map closes from its close control")
			_expect(not scrim.visible and action_button.visible and sleep_button.visible, "closing the map restores the gameplay controls")
		_expect(hud.get_node_or_null("HUDRoot/Hotbar/HotbarSlots/Slot_blueberry/SlotContent/Icon") != null, "blueberry has a quick-bar pixel icon")
		_expect(hud.get_node_or_null("HUDRoot/Hotbar/HotbarSlots/Slot_wild_herb/SlotContent/Icon") != null, "wild herb has a quick-bar pixel icon")

		var bag_panel := hud.get_node_or_null("HUDRoot/InventoryPanel")
		var bag_grid := hud.get_node_or_null("HUDRoot/InventoryPanel/InventoryLayout/BagGrid") as GridContainer
		_expect(bag_grid != null, "24-slot inventory grid exists")
		if bag_grid != null:
			_expect_equal("bag has twenty-four visible slots", bag_grid.get_child_count(), 24)

		hud.call("_on_bag_pressed")
		var inventory := root.get_node("Inventory")
		_expect(bag_panel != null and bag_panel.visible, "bag opens from its button handler")
		if bag_grid != null:
			var seed_slot := bag_grid.get_node_or_null("BagSlot_turnip_seed")
			var seed_count: Label = null
			if seed_slot != null:
				seed_count = seed_slot.get_node_or_null("SlotContent/Count") as Label
			_expect(seed_count != null, "seed inventory counter exists")
			if seed_count != null:
				_expect_equal("bag reads actual seed inventory", seed_count.text, "10")

			inventory.add_item("wood", 2)
			var wood_slot := bag_grid.get_node_or_null("BagSlot_wood")
			var wood_count: Label = null
			if wood_slot != null:
				wood_count = wood_slot.get_node_or_null("SlotContent/Count") as Label
			_expect(wood_count != null, "wood inventory counter exists")
			if wood_count != null:
				_expect_equal("bag refreshes after inventory changes", wood_count.text, "02")
			inventory.remove_item("wood", 2)

			inventory.add_item("blueberry", 2)
			var hotbar_seed_count := hud.get_node("HUDRoot/Hotbar/HotbarSlots/Slot_turnip_seed/SlotContent/Count") as Label
			_expect(hotbar_seed_count.get_theme_font_size("font_size") == 8, "hotbar item count uses the readable 8px minimum")
			var bag_item_label := bag_grid.get_node("BagSlot_turnip_seed/SlotContent/ItemName") as Label
			_expect(bag_item_label.get_theme_font_size("font_size") == 8, "inventory item names use the readable 8px minimum")
			var berry_hotbar_count := hud.get_node("HUDRoot/Hotbar/HotbarSlots/Slot_blueberry/SlotContent/Count") as Label
			_expect_equal("quick bar reads live blueberry count", berry_hotbar_count.text, "BERRY 02")
			inventory.remove_item("blueberry", 2)

		hud.call("_on_bag_pressed")
		_expect(bag_panel != null and not bag_panel.visible, "bag closes from its button handler")
		_expect(hud.get_node_or_null("HUDRoot/MessageToast") != null, "message toast exists")


		var pause_button := hud.get_node_or_null("HUDRoot/PauseButton") as Button
		var pause_panel := hud.get_node_or_null("HUDRoot/PausePanel") as PanelContainer
		var pause_settings := hud.get_node_or_null("HUDRoot/PauseAudioSettingsPanel") as PanelContainer
		_expect(hud.process_mode == Node.PROCESS_MODE_ALWAYS, "HUD remains interactive while the game tree is paused")
		_expect(pause_button != null and pause_panel != null and pause_settings != null, "touch pause button and both pause panels exist")
		if pause_button != null and pause_panel != null and pause_settings != null:
			_expect(pause_panel.get_node_or_null("PauseLayout/SaveWorldButton") != null, "pause menu exposes a save action")
			_expect(pause_panel.get_node_or_null("PauseLayout/PauseStatusLabel") != null, "pause menu shows save confirmation in its own panel")
			_expect(pause_panel.get_node_or_null("PauseLayout/ReturnToTitleButton") != null, "pause menu exposes a return-to-title action")
			_expect(pause_settings.find_child("MasterVolumeSlider", true, false) != null, "pause audio settings expose master volume")
			_expect(pause_settings.find_child("SfxVolumeSlider", true, false) != null, "pause audio settings expose sound-effects volume")
			_expect(pause_settings.find_child("MusicVolumeSlider", true, false) != null, "pause audio settings expose music volume")
			pause_button.pressed.emit()
			_expect(root.get_tree().paused, "touch pause button pauses the SceneTree")
			_expect(pause_panel.visible and hud.get_node("HUDRoot/ModalScrim").visible, "pause opens a blocking pause panel")
			_expect(not pause_button.visible, "gameplay touch controls hide under the pause overlay")
			var game_state := root.get_node_or_null("GameState")
			_expect(game_state != null and not bool(game_state.get("clock_running")), "pausing stops the in-game clock")
			game.call("_notification", NOTIFICATION_APPLICATION_RESUMED)
			_expect(game_state != null and not bool(game_state.get("clock_running")), "Android resume does not restart the clock while pause remains open")
			var audio_button := pause_panel.get_node_or_null("PauseLayout/AudioSettingsButton") as Button
			if audio_button != null:
				audio_button.pressed.emit()
			_expect(pause_settings.visible and not pause_panel.visible, "audio settings open inside the paused state")
			var settings_back := pause_settings.get_node_or_null("PauseAudioSettingsLayout/AudioSettingsBackButton") as Button
			if settings_back != null:
				settings_back.pressed.emit()
			_expect(pause_panel.visible and not pause_settings.visible and root.get_tree().paused, "back from audio settings returns to the paused menu")
			var resume_button := pause_panel.get_node_or_null("PauseLayout/ResumeButton") as Button
			if resume_button != null:
				resume_button.pressed.emit()
			_expect(not root.get_tree().paused and not pause_panel.visible, "resume restores live gameplay")
			_expect(pause_button.visible, "resume restores the touch pause control")
			_expect(game_state != null and bool(game_state.get("clock_running")), "resuming restarts the in-game clock")

	var player := game.get_node_or_null("Player")
	if player != null:
		player.call("request_interaction")
		await process_frame
		var farming := root.get_node_or_null("FarmingSystem")
		_expect(
			farming != null and farming.get_plot_state(Vector2i(12, 23)) == "tilled",
			"real farm interaction still works with feedback enabled"
		)

	var menu_scene := load("res://scenes/menu.tscn") as PackedScene
	_expect(menu_scene != null, "pixel title scene loads")
	if menu_scene != null:
		var menu := menu_scene.instantiate() as Control
		root.add_child(menu)
		await process_frame
		var before_clock: float = float(menu.get("_background_clock"))
		menu.call("_process", 0.25)
		_expect(float(menu.get("_background_clock")) > before_clock, "title valley background animates")
		_expect(menu.get_node_or_null("MainMenuCard") != null, "animated title keeps its interactive menu")
		menu.queue_free()

	print("Harvest Haven visual feedback tests: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _expect(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS: " + label)
	else:
		failed += 1
		push_error("FAIL: " + label)


func _expect_equal(label: String, actual: Variant, expected: Variant) -> void:
	_expect(actual == expected, label)



func _on_test_watchdog_timeout() -> void:
	if failed == 0:
		failed = 1
	push_error("Visual feedback test timed out before reaching its completion point.")
	print("Harvest Haven visual feedback tests: %d passed, %d failed (watchdog)." % [passed, failed])
	quit(1)
