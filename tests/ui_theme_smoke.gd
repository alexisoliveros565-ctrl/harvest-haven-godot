extends SceneTree

## Verifies the shared Harvest Journal Theme is used by the real menu and HUD.
## Run with: godot --headless --path . --script res://tests/ui_theme_smoke.gd

const MENU_SCENE: PackedScene = preload("res://scenes/menu.tscn")
const HUD_SCRIPT: Script = preload("res://scripts/ui/game_hud.gd")

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var menu := MENU_SCENE.instantiate() as Control
	root.add_child(menu)
	await process_frame

	var hud := HUD_SCRIPT.new() as CanvasLayer
	hud.name = "ThemeSmokeHUD"
	root.add_child(hud)
	await process_frame

	var hud_root := hud.get_node_or_null("HUDRoot") as Control
	var shared_theme: Theme = menu.theme if menu != null else null

	_expect("menu root has the shared Theme", shared_theme != null)
	_expect(
		"shared Theme uses the licensed Pixelify Sans font",
		shared_theme != null
		and shared_theme.get_default_font() != null
		and shared_theme.get_default_font().resource_path.ends_with("PixelifySans[wght].ttf")
	)
	_expect(
		"shared Theme keeps a readable minimum base font size",
		shared_theme != null and shared_theme.get_default_font_size() >= 9
	)
	_expect(
		"title typography uses a dedicated font variation",
		shared_theme != null and shared_theme.get_font(&"font", &"TitleLabel") != null
	)
	_expect(
		"Pixelify Sans SIL OFL license is included in the project",
		FileAccess.file_exists("res://assets/licenses/PixelifySans-OFL.txt")
	)
	_expect("HUD root uses the same shared Theme", hud_root != null and hud_root.theme == shared_theme)
	_expect("primary button variation inherits Button", shared_theme != null and shared_theme.is_type_variation(&"PrimaryButton", &"Button"))
	_expect("secondary button variation inherits Button", shared_theme != null and shared_theme.is_type_variation(&"SecondaryButton", &"Button"))
	_expect("danger button variation inherits Button", shared_theme != null and shared_theme.is_type_variation(&"DangerButton", &"Button"))
	_expect("wood panel variation inherits PanelContainer", shared_theme != null and shared_theme.is_type_variation(&"WoodPanel", &"PanelContainer"))
	_expect("parchment panel variation inherits PanelContainer", shared_theme != null and shared_theme.is_type_variation(&"ParchmentPanel", &"PanelContainer"))
	_expect("dark panel variation inherits PanelContainer", shared_theme != null and shared_theme.is_type_variation(&"DarkPanel", &"PanelContainer"))

	if shared_theme != null:
		_expect("primary button has normal style", shared_theme.has_stylebox(&"normal", &"PrimaryButton"))
		_expect("primary button has hover style", shared_theme.has_stylebox(&"hover", &"PrimaryButton"))
		_expect("primary button has pressed style", shared_theme.has_stylebox(&"pressed", &"PrimaryButton"))
		_expect("primary button has disabled style", shared_theme.has_stylebox(&"disabled", &"PrimaryButton"))
		_expect("primary button has distinct pressed feedback", _primary_pressed_style_is_distinct(shared_theme))
		_expect("primary button retains pixel texture states", _button_uses_pixel_textures(shared_theme, &"PrimaryButton"))
		_expect("secondary button retains pixel texture states", _button_uses_pixel_textures(shared_theme, &"SecondaryButton"))
		_expect("danger button retains pixel texture states", _button_uses_pixel_textures(shared_theme, &"DangerButton"))
		_expect("menu New World uses primary variant", _variation_is(menu, "MainMenuCard/MainButtons/NewWorldButton", &"PrimaryButton"))
		_expect("menu Exit uses danger variant", _variation_is(menu, "MainMenuCard/MainButtons/ExitButton", &"DangerButton"))
		_expect("title menu card uses wood panel", _variation_is(menu, "MainMenuCard", &"WoodPanel"))
		_expect("world creation panel uses parchment panel", _variation_is(menu, "CreateWorldPanel", &"ParchmentPanel"))
		_expect("HUD pause button uses utility variant", _variation_is(hud_root, "PauseButton", &"UtilityButton"))
		_expect("HUD status card uses dark panel", _variation_is(hud_root, "StatusCard", &"DarkPanel"))

	menu.queue_free()
	hud.queue_free()
	await process_frame
	print("Harvest Haven UI theme tests: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _variation_is(parent: Node, path: String, expected: StringName) -> bool:
	if parent == null:
		return false
	var control := parent.get_node_or_null(path) as Control
	return control != null and control.theme_type_variation == expected


func _primary_pressed_style_is_distinct(theme_value: Theme) -> bool:
	var normal := theme_value.get_stylebox(&"normal", &"PrimaryButton") as StyleBoxTexture
	var pressed := theme_value.get_stylebox(&"pressed", &"PrimaryButton") as StyleBoxTexture
	return (
		normal != null
		and pressed != null
		and normal.texture != null
		and pressed.texture != null
		and normal.modulate_color != pressed.modulate_color
	)


func _button_uses_pixel_textures(theme_value: Theme, variation: StringName) -> bool:
	for state in [&"normal", &"hover", &"pressed", &"disabled"]:
		var style := theme_value.get_stylebox(state, variation) as StyleBoxTexture
		if style == null or style.texture == null:
			return false
	return true


func _expect(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("PASS: " + label)
	else:
		failed += 1
		push_error("FAIL: " + label)
