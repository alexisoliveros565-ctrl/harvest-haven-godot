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
	_ensure_autoload("SaveService", SaveServiceScript)
	_ensure_autoload("WorldManager", WorldManagerScript)
	_ensure_autoload("SettingsManager", SettingsManagerScript)

	var menu := MenuScene.instantiate()
	root.add_child(menu)
	await process_frame
	_expect(menu.get_node_or_null("MainMenuCard") != null, "title menu main card exists")
	_expect(menu.get_node_or_null("GameTitle") != null, "title screen displays Harvest Haven")
	_expect(menu.get_node_or_null("MainMenuCard/MainButtons/NewWorldButton") != null, "new world button exists")
	_expect(menu.get_node_or_null("MainMenuCard/MainButtons/ContinueButton") != null, "continue button exists")
	_expect(menu.get_node_or_null("MainMenuCard/MainButtons/SelectWorldButton") != null, "world selection button exists")
	_expect(menu.get_node_or_null("CreateWorldPanel") != null, "world creation panel exists")
	_expect(menu.get_node_or_null("WorldSelectionPanel") != null, "world selection panel exists")
	_expect(menu.get_node_or_null("SettingsPanel") != null, "settings panel exists")

	var manager := root.get_node("WorldManager")
	var world_id: String = manager.call("create_world", "Automated Menu Test", 845120)
	_expect(not world_id.is_empty(), "world manager creates a named world")
	_expect(manager.call("select_world", world_id), "world manager selects the created world")
	_expect(int(manager.current_world_seed) == 845120, "world seed is stored")
	_expect(str(root.get_node("SaveService").save_path).ends_with("save.json"), "save service routes to selected world")
	var worlds: Array = manager.call("list_worlds")
	var found := false
	for world in worlds:
		if str(world.get("id", "")) == world_id:
			found = true
	_expect(found, "world list returns created world metadata")

	var settings := root.get_node("SettingsManager")
	settings.set_master_volume(0.65)
	settings.set_sfx_volume(0.55)
	_expect(is_equal_approx(float(settings.master_volume), 0.65), "master volume setting updates")
	_expect(is_equal_approx(float(settings.sfx_volume), 0.55), "SFX volume setting updates")

	menu.queue_free()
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
