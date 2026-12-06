extends SceneTree

## Validates the title menu and per-world registry without needing a display.

const WorldManagerScript: Script = preload("res://scripts/core/world_manager.gd")
const SettingsManagerScript: Script = preload("res://scripts/core/settings_manager.gd")
const SaveServiceScript: Script = preload("res://scripts/core/save_service.gd")
const MenuScene: PackedScene = preload("res://scenes/menu.tscn")

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_expect(
		"logical pixel-art viewport remains 640x360",
		int(ProjectSettings.get_setting("display/window/size/viewport_width")) == 640
		and int(ProjectSettings.get_setting("display/window/size/viewport_height")) == 360
	)
	_expect(
		"pixel art uses viewport stretch instead of non-uniform canvas stretching",
		str(ProjectSettings.get_setting("display/window/stretch/mode")) == "viewport"
	)
	_expect(
		"pixel-art viewport expands for wider phone aspect ratios",
		str(ProjectSettings.get_setting("display/window/stretch/aspect")) == "expand"
	)
	_expect(
		"pixel-art viewport uses integer scaling",
		int(ProjectSettings.get_setting("display/window/stretch/scale_mode")) == 1
	)
	_ensure_autoload("SaveService", SaveServiceScript)
	_ensure_autoload("WorldManager", WorldManagerScript)
	_ensure_autoload("SettingsManager", SettingsManagerScript)

	var menu_viewport := Control.new()
	menu_viewport.name = "MenuViewportTest"
	menu_viewport.size = Vector2(640.0, 360.0)
	root.add_child(menu_viewport)
	var menu := MenuScene.instantiate()
	menu_viewport.add_child(menu)
	await process_frame
	_expect("title menu main card exists", menu.get_node_or_null("MainMenuCard") != null)
	var main_card := menu.get_node("MainMenuCard") as Control
	_expect(
		"title card uses horizontal center anchors for expanded viewports",
		is_equal_approx(main_card.anchor_left, 0.5) and is_equal_approx(main_card.anchor_right, 0.5)
	)
	var original_viewport_size: Vector2 = menu_viewport.size
	menu_viewport.size = Vector2(800.0, 360.0)
	await process_frame
	_expect(
		"title card stays centered at 800x360 logical viewport width",
		is_equal_approx(main_card.get_global_rect().get_center().x, 400.0)
	)
	menu_viewport.size = original_viewport_size
	await process_frame
	_expect("title screen displays Harvest Haven", menu.get_node_or_null("GameTitle") != null)
	_expect("new world button exists", menu.get_node_or_null("MainMenuCard/MainButtons/NewWorldButton") != null)
	_expect("continue button exists", menu.get_node_or_null("MainMenuCard/MainButtons/ContinueButton") != null)
	_expect("world selection button exists", menu.get_node_or_null("MainMenuCard/MainButtons/SelectWorldButton") != null)
	_expect("world creation panel exists", menu.get_node_or_null("CreateWorldPanel") != null)
	_expect("world selection panel exists", menu.get_node_or_null("WorldSelectionPanel") != null)
	_expect("settings panel exists", menu.get_node_or_null("SettingsPanel") != null)

	var manager := root.get_node("WorldManager")
	var world_id: String = manager.call("create_world", "Automated Menu Test", 845120)
	_expect("world manager creates a named world", not world_id.is_empty())
	_expect("world manager selects the created world", manager.call("select_world", world_id))
	_expect("world seed is stored", int(manager.current_world_seed) == 845120)
	_expect("save service routes to selected world", str(root.get_node("SaveService").save_path).ends_with("save.json"))
	var worlds: Array = manager.call("list_worlds")
	var found := false
	for world in worlds:
		if str(world.get("id", "")) == world_id:
			found = true
	_expect("world list returns created world metadata", found)

	var settings := root.get_node("SettingsManager")
	settings.set_master_volume(0.65)
	settings.set_sfx_volume(0.55)
	_expect("master volume setting updates", is_equal_approx(float(settings.master_volume), 0.65))
	_expect("SFX volume setting updates", is_equal_approx(float(settings.sfx_volume), 0.55))

	menu_viewport.queue_free()
	print("Harvest Haven menu tests: %d passed, %d failed." % [passed, failed])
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
