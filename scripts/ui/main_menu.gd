extends Control

## Original title, world selector and world creator. UI is built in code so it
## remains crisp at the game's 640x360 pixel-art viewport.

const GAME_SCENE: PackedScene = preload("res://scenes/main.tscn")
const UI_THEME_SCRIPT: Script = preload("res://scripts/ui/harvest_ui_theme.gd")
const HOUSE_TEXTURE: Texture2D = preload("res://assets/buildings/house_red.png")

const INK: Color = UI_THEME_SCRIPT.INK
const BARK: Color = UI_THEME_SCRIPT.WARM_WOOD
const BARK_DARK: Color = UI_THEME_SCRIPT.DARK_WOOD
const PAPER: Color = UI_THEME_SCRIPT.PARCHMENT
const PAPER_LIGHT: Color = UI_THEME_SCRIPT.CREAM
const EDGE: Color = UI_THEME_SCRIPT.HONEY
const MOSS: Color = UI_THEME_SCRIPT.MOSS
const MOSS_DARK: Color = UI_THEME_SCRIPT.DEEP_FOREST
const MUTED: Color = UI_THEME_SCRIPT.MUTED_TEXT

var _main_card: PanelContainer
var _create_card: PanelContainer
var _worlds_card: PanelContainer
var _settings_card: PanelContainer
var _message: Label
var _world_name: LineEdit
var _world_seed: SpinBox
var _world_list: VBoxContainer
var _continue_button: Button
var _master_slider: HSlider
var _sfx_slider: HSlider
var _music_slider: HSlider
var _background_clock: float = 0.0
var _background_redraw_timer: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UI_THEME_SCRIPT.get_shared_theme()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_screen()
	_refresh_world_state()
	queue_redraw()
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.call("play_music", "title", 1.0)


func _process(delta: float) -> void:
	_background_clock += delta
	_background_redraw_timer += delta
	if _background_redraw_timer >= 0.08:
		_background_redraw_timer = fposmod(_background_redraw_timer, 0.08)
		queue_redraw()


func _draw() -> void:
	# Preserve the 640x360 artwork scale while filling the wider expanded viewport.
	var view_width: int = maxi(640, roundi(size.x))
	draw_rect(Rect2(0, 0, view_width, 360), Color("#b8b58f"))
	for band in range(15):
		var tint := Color("#e8d6ad").lerp(Color("#82916f"), float(band) / 15.0)
		draw_rect(Rect2(0, band * 8, view_width, 8), tint)

	# Square sunset and drifting block clouds.
	var sun_y := 74 + int(round(sin(_background_clock * 0.22) * 2.0))
	draw_rect(Rect2(450, sun_y - 8, 32, 32), Color("#d7a86e"))
	draw_rect(Rect2(454, sun_y - 12, 24, 40), Color("#e9c47f"))
	draw_rect(Rect2(446, sun_y - 4, 40, 24), Color("#e9c47f"))
	draw_rect(Rect2(458, sun_y - 4, 16, 24), Color("#f4dfa6"))
	for cloud_index in range(3):
		var cloud_x := int(fposmod(float(cloud_index * 205) + _background_clock * (3.0 + float(cloud_index)), float(view_width + 120))) - 70
		var cloud_y := 43 + cloud_index * 29
		var cloud_tint := Color("#e7d8b5", 0.84)
		draw_rect(Rect2(cloud_x + 9, cloud_y, 28, 6), cloud_tint)
		draw_rect(Rect2(cloud_x, cloud_y + 5, 46, 7), cloud_tint)
		draw_rect(Rect2(cloud_x + 6, cloud_y + 11, 33, 4), Color("#c7c4a4", 0.9))

	# Distant ridges are built as stepped blocks, not smooth polygons.
	for hill_x in range(0, view_width, 16):
		var ridge := 144 + int(12.0 * sin(float(hill_x) * 0.021)) + int(5.0 * sin(float(hill_x) * 0.047))
		draw_rect(Rect2(hill_x, ridge, 16, 220), Color("#839071"))
		draw_rect(Rect2(hill_x, ridge + 16, 16, 204), Color("#738664"))
		draw_rect(Rect2(hill_x, ridge + 7, 16, 3), Color("#9aa17b"))

	draw_rect(Rect2(0, 218, view_width, 142), Color("#557247"))
	draw_rect(Rect2(0, 238, view_width, 122), Color("#4c693f"))
	for x in range(0, view_width, 32):
		var height := 5 + int(3.0 * (0.5 + 0.5 * sin(float(x) * 0.07)))
		draw_rect(Rect2(x, 232 - height, 16, height), Color("#718652"))

	# Winding dirt path with lighter shoulder, darker earth and occasional pebbles.
	for step in range(0, view_width, 8):
		var path_y := 283 + int(9.0 * sin(float(step) * 0.013)) + int(4.0 * sin(float(step) * 0.029))
		draw_rect(Rect2(step, path_y, 8, 20), Color("#b69b6a"))
		draw_rect(Rect2(step, path_y + 2, 8, 2), Color("#d4b987"))
		draw_rect(Rect2(step, path_y + 17, 8, 3), Color("#8f7652"))
		if step % 24 == 0:
			draw_rect(Rect2(step + 2, path_y + 8, 3, 2), Color("#9e8359"))

	# Reuse the same authored farmhouse sprite shown in the playable world.
	# Integer 3x scaling preserves its 48x48 pixel-art proportions.
	draw_rect(Rect2(326, 273, 168, 12), Color("#3d4e35", 0.42))
	draw_rect(Rect2(336, 137, 144, 144), Color("#332d27", 0.22))
	draw_texture_rect(HOUSE_TEXTURE, Rect2(336, 132, 144, 144), false)
	# A short worn path leads from the front step toward the foreground trail.
	draw_rect(Rect2(389, 272, 38, 9), Color("#b69b6a"))
	draw_rect(Rect2(395, 279, 26, 12), Color("#a88a5c"))
	draw_rect(Rect2(399, 291, 18, 9), Color("#9a8057"))
	draw_rect(Rect2(392, 272, 32, 2), Color("#d4b987"))
	# A pair of low shrubs frame the house without obscuring its silhouette.
	for shrub_x in [321, 472]:
		draw_rect(Rect2(shrub_x, 252, 20, 10), Color("#3f5c3b"))
		draw_rect(Rect2(shrub_x + 4, 246, 12, 8), Color("#5d7845"))
		draw_rect(Rect2(shrub_x + 7, 248, 4, 3), Color("#7d9452"))

	# Old oak canopy is composed of crisp stepped clusters that sway subtly.
	draw_rect(Rect2(548, 150, 30, 171), Color("#49372b"))
	draw_rect(Rect2(535, 202, 15, 79), Color("#49372b"))
	draw_rect(Rect2(577, 191, 15, 96), Color("#49372b"))
	for leaf_row in range(5):
		var row_width := 86 - leaf_row * 8
		var leaf_y := 67 + leaf_row * 17
		draw_rect(Rect2(558 - int(row_width / 2), leaf_y, row_width, 18), Color("#3f5c3b"))
		for cluster in range(4):
			var leaf_x := 528 + cluster * 28 + ((leaf_row + cluster) % 2) * 5
			var leaf_color := Color("#62814b") if int(_background_clock * 2.0 + cluster + leaf_row) % 3 == 0 else Color("#4e6c41")
			var leaf_sway := int(round(sin(_background_clock * 1.4 + float(cluster + leaf_row)) * 1.0))
			draw_rect(Rect2(leaf_x + leaf_sway, leaf_y - 4, 18, 10), leaf_color)

	# Animated pixel river across the foreground.
	draw_rect(Rect2(0, 322, view_width, 38), Color("#426b72"))
	draw_rect(Rect2(0, 326, view_width, 29), Color("#4e8790"))
	draw_rect(Rect2(0, 333, view_width, 14), Color("#5c99a0"))
	for ripple_index in range(12):
		var ripple_x := int(fposmod(float(ripple_index * 61) + _background_clock * (16.0 + float(ripple_index % 3) * 4.0), float(view_width + 20))) - 10
		var ripple_y := 328 + (ripple_index * 11) % 25
		draw_rect(Rect2(ripple_x, ripple_y, 12, 2), Color("#b1d0b5", 0.70))
		draw_rect(Rect2(ripple_x + 3, ripple_y - 2, 5, 1), Color("#e4e5c4", 0.68))

	# Pixel grasses, flowers and fireflies finish the parallax-like motion.
	for index in range(44):
		var x := (index * 73 + 19) % view_width
		var y := 292 + (index * 31) % 28
		var sway := int(round(sin(_background_clock * 2.0 + float(index)) * 1.0))
		draw_rect(Rect2(x, y - 3 + sway, 2, 5), Color("#83935a"))
		if index % 5 == 0:
			draw_rect(Rect2(x - 1, y - 5 + sway, 4, 3), Color("#d7bd7c"))
	for fly in range(6):
		var fly_x := int(fposmod(float(fly * 113) + _background_clock * (5.0 + float(fly)), float(view_width - 8)))
		var fly_y := 252 + (fly * 17) % 56 + int(sin(_background_clock + float(fly)) * 3.0)
		if int(_background_clock * 3.0 + fly) % 4 != 0:
			draw_rect(Rect2(fly_x, fly_y, 2, 2), Color("#f2df9b", 0.8))


func _build_screen() -> void:
	var shade := ColorRect.new()
	shade.name = "SoftOverlay"
	shade.color = Color(0.12, 0.16, 0.12, 0.12)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var title_plaque := PanelContainer.new()
	title_plaque.name = "TitlePlaque"
	title_plaque.position = Vector2(19.0, 15.0)
	title_plaque.size = Vector2(452.0, 82.0)
	title_plaque.theme_type_variation = &"WoodPanel"
	title_plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title_plaque)

	var title := Label.new()
	title.name = "GameTitle"
	title.text = "HARVEST HAVEN"
	title.position = Vector2(31, 24)
	title.size = Vector2(430, 42)
	title.theme_type_variation = &"TitleLabel"
	title.add_theme_font_size_override("font_size", 27)
	title.add_theme_color_override("font_color", PAPER_LIGHT)
	title.add_theme_color_override("font_outline_color", BARK_DARK)
	title.add_theme_constant_override("outline_size", 4)
	add_child(title)

	var subtitle := Label.new()
	subtitle.text = "A LITTLE PLACE TO GROW ROOTS"
	subtitle.position = Vector2(35, 69)
	subtitle.size = Vector2(350, 16)
	subtitle.add_theme_font_size_override("font_size", 9)
	subtitle.add_theme_color_override("font_color", Color("#f1d8a4"))
	add_child(subtitle)

	_main_card = _make_card("MainMenuCard", Vector2(26, 112), Vector2(224, 222))
	add_child(_main_card)
	var menu_column := _make_column(_main_card)
	menu_column.name = "MainButtons"
	var section := _make_label("YOUR JOURNEY", 10, EDGE)
	menu_column.add_child(section)
	menu_column.add_child(_make_button("NEW WORLD", "NewWorldButton", _on_new_world_pressed, true))
	_continue_button = _make_button("CONTINUE", "ContinueButton", _on_continue_pressed)
	menu_column.add_child(_continue_button)
	menu_column.add_child(_make_button("SELECT WORLD", "SelectWorldButton", _on_select_world_pressed))
	menu_column.add_child(_make_button("SETTINGS", "SettingsButton", _on_settings_pressed))
	menu_column.add_child(_make_button("EXIT", "ExitButton", _on_exit_pressed))
	_message = _make_label("", 8, Color("#f2d6a6"))
	_message.name = "MenuMessage"
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu_column.add_child(_message)

	_build_create_panel()
	_build_worlds_panel()
	_build_settings_panel()


func _build_create_panel() -> void:
	_create_card = _make_card("CreateWorldPanel", Vector2(266, 108), Vector2(340, 220))
	_create_card.visible = false
	add_child(_create_card)
	var column := _make_column(_create_card)
	column.add_child(_make_label("CREATE A WORLD", 15, EDGE))
	column.add_child(_make_label("Give your new valley a name.", 9, MUTED))
	_world_name = LineEdit.new()
	_world_name.name = "WorldNameInput"
	_world_name.placeholder_text = "Bluebell Farm"
	_world_name.text = "Bluebell Farm"
	_world_name.max_length = 24
	_world_name.custom_minimum_size = Vector2(0, 32)
	_world_name.add_theme_color_override("font_color", INK)
	_world_name.add_theme_color_override("font_placeholder_color", MUTED)
	column.add_child(_world_name)
	column.add_child(_make_label("WORLD SEED  ·  SAME SEED = SAME LAYOUT", 8, MUTED))
	_world_seed = SpinBox.new()
	_world_seed.name = "WorldSeedInput"
	_world_seed.min_value = 0
	_world_seed.max_value = 999999999
	_world_seed.step = 1
	_world_seed.value = randi_range(100000, 999999999)
	_world_seed.custom_minimum_size = Vector2(0, 30)
	column.add_child(_world_seed)
	column.add_child(_make_button("CREATE WORLD", "CreateWorldConfirmButton", _on_create_world_confirmed, true))
	column.add_child(_make_button("BACK", "CreateWorldBackButton", _show_main))


func _build_worlds_panel() -> void:
	_worlds_card = _make_card("WorldSelectionPanel", Vector2(266, 78), Vector2(340, 258))
	_worlds_card.visible = false
	add_child(_worlds_card)
	var column := _make_column(_worlds_card)
	column.add_child(_make_label("YOUR WORLDS", 15, EDGE))
	var scroll := ScrollContainer.new()
	scroll.name = "WorldScroll"
	scroll.custom_minimum_size = Vector2(0, 150)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	_world_list = VBoxContainer.new()
	_world_list.name = "WorldList"
	_world_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_world_list)
	column.add_child(_make_button("BACK", "WorldsBackButton", _show_main))


func _build_settings_panel() -> void:
	_settings_card = _make_card("SettingsPanel", Vector2(266, 72), Vector2(340, 284))
	_settings_card.visible = false
	add_child(_settings_card)
	var column := _make_column(_settings_card)
	column.add_child(_make_label("SETTINGS", 15, EDGE))
	column.add_child(_make_label("MASTER VOLUME", 8, MUTED))
	_master_slider = HSlider.new()
	_master_slider.name = "MasterVolumeSlider"
	_master_slider.min_value = 0.0
	_master_slider.max_value = 1.0
	_master_slider.step = 0.01
	_master_slider.value = 0.82
	column.add_child(_master_slider)
	column.add_child(_make_label("SOUND EFFECTS", 8, MUTED))
	_sfx_slider = HSlider.new()
	_sfx_slider.name = "SfxVolumeSlider"
	_sfx_slider.min_value = 0.0
	_sfx_slider.max_value = 1.0
	_sfx_slider.step = 0.01
	_sfx_slider.value = 0.78
	column.add_child(_sfx_slider)
	_master_slider.value_changed.connect(_on_master_volume_changed)
	_sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	column.add_child(_make_label("MUSIC", 8, MUTED))
	_music_slider = HSlider.new()
	_music_slider.name = "MusicVolumeSlider"
	_music_slider.min_value = 0.0
	_music_slider.max_value = 1.0
	_music_slider.step = 0.01
	_music_slider.value = 0.64
	column.add_child(_music_slider)
	_music_slider.value_changed.connect(_on_music_volume_changed)
	column.add_child(_make_button("BACK", "SettingsBackButton", _show_main))
	_load_settings_values()


func _make_card(node_name: String, position_value: Vector2, size_value: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = node_name
	panel.position = position_value
	panel.size = size_value
	# Main menu composition is intentionally asymmetric: the menu card stays left
	# beneath the broad title plaque while the expanded viewport reveals more scenery.
	if node_name != "MainMenuCard":
		panel.anchor_left = 0.5
		panel.anchor_right = 0.5
		panel.anchor_top = 0.5
		panel.anchor_bottom = 0.5
		panel.offset_left = -size_value.x * 0.5
		panel.offset_right = size_value.x * 0.5
		panel.offset_top = position_value.y - 180.0
		panel.offset_bottom = position_value.y + size_value.y - 180.0
	panel.theme_type_variation = &"WoodPanel" if node_name == "MainMenuCard" else &"ParchmentPanel"
	return panel


func _make_column(panel: PanelContainer) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	return column


func _make_label(text_value: String, font_size: int, color_value: Color) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color_value)
	return label


func _make_button(
	text_value: String,
	node_name: String,
	callback: Callable,
	primary: bool = false
) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = text_value
	button.custom_minimum_size = Vector2(0, 34 if primary else 31)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_NONE
	button.theme_type_variation = (
		&"PrimaryButton" if primary
		else &"DangerButton" if node_name == "ExitButton"
		else &"SecondaryButton"
	)
	button.add_theme_font_size_override("font_size", 10 if primary else 9)
	button.pressed.connect(callback)
	return button


func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(1)
	style.content_margin_left = 11.0
	style.content_margin_right = 11.0
	style.content_margin_top = 9.0
	style.content_margin_bottom = 9.0
	return style


func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(1)
	style.content_margin_left = 5.0
	style.content_margin_right = 5.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	return style


func _refresh_world_state() -> void:
	var manager := get_node_or_null("/root/WorldManager")
	var worlds: Array = manager.call("list_worlds") if manager != null else []
	var can_continue := false
	for world in worlds:
		if manager.call("has_save", str(world.get("id", ""))):
			can_continue = true
			break
	if _continue_button != null:
		_continue_button.disabled = not can_continue


func _show_main() -> void:
	_main_card.visible = true
	_create_card.visible = false
	_worlds_card.visible = false
	_settings_card.visible = false
	_refresh_world_state()


func _hide_all_cards() -> void:
	_main_card.visible = false
	_create_card.visible = false
	_worlds_card.visible = false
	_settings_card.visible = false


func _on_new_world_pressed() -> void:
	_hide_all_cards()
	_create_card.visible = true
	_world_name.grab_focus()
	_set_message("A new world starts with a fresh farm and its own save.")


func _on_create_world_confirmed() -> void:
	var manager := get_node_or_null("/root/WorldManager")
	if manager == null:
		_set_message("World service is unavailable.")
		return
	var world_id: String = manager.call(
		"create_world",
		_world_name.text,
		int(_world_seed.value)
	)
	if world_id.is_empty():
		_set_message("Choose a name up to 24 characters. Avoid file symbols.")
		return

	var state := get_node_or_null("/root/GameState")
	var inventory := get_node_or_null("/root/Inventory")
	var farming := get_node_or_null("/root/FarmingSystem")
	var gathering := get_node_or_null("/root/GatheringSystem")
	if state == null or inventory == null or farming == null or gathering == null:
		_set_message("A gameplay service is missing. Your world was not started.")
		return
	state.reset_new_game()
	inventory.reset_new_game()
	farming.reset_new_game()
	gathering.reset_new_game()
	var save_service := get_node_or_null("/root/SaveService")
	if save_service == null or not save_service.save_game():
		_set_message("The new world could not be saved. It has not been opened.")
		return
	_start_game()


func _on_continue_pressed() -> void:
	var manager := get_node_or_null("/root/WorldManager")
	if manager == null:
		_set_message("World service is unavailable.")
		return
	var worlds: Array = manager.call("list_worlds")
	for world in worlds:
		var world_id: String = str(world.get("id", ""))
		if not manager.call("has_save", world_id):
			continue
		if not manager.call("select_world", world_id):
			continue
		var save_service := get_node_or_null("/root/SaveService")
		if save_service != null and save_service.load_game():
			_start_game()
			return
		_set_message("That world could not be loaded. Your other worlds are untouched.")
		return
	_set_message("No saved world yet. Create a new world first.")


func _on_select_world_pressed() -> void:
	_hide_all_cards()
	_worlds_card.visible = true
	_rebuild_world_list()


func _rebuild_world_list() -> void:
	for child in _world_list.get_children():
		child.queue_free()
	var manager := get_node_or_null("/root/WorldManager")
	if manager == null:
		_world_list.add_child(_make_label("World service unavailable.", 9, MUTED))
		return
	var worlds: Array = manager.call("list_worlds")
	if worlds.is_empty():
		_world_list.add_child(_make_label("No worlds yet. Create one to begin.", 9, MUTED))
		return
	for world in worlds:
		var world_id := str(world.get("id", ""))
		var world_name := str(world.get("name", "Unnamed World"))
		var seed_value := int(world.get("seed", 0))
		var can_load: bool = manager.call("has_save", world_id)
		var button := _make_button(
			("%s   ·   SEED %d" % [world_name, seed_value]) if can_load else (world_name + "   ·   NO SAVE"),
			"World_" + world_id,
			_on_world_selected.bind(world_id)
		)
		button.disabled = not can_load
		_world_list.add_child(button)


func _on_world_selected(world_id: String) -> void:
	var manager := get_node_or_null("/root/WorldManager")
	var save_service := get_node_or_null("/root/SaveService")
	if manager == null or save_service == null or not manager.call("select_world", world_id):
		_set_message("The selected world could not be opened.")
		return
	if not save_service.load_game():
		_set_message("The selected world save is unavailable. It has not been changed.")
		return
	_start_game()


func _start_game() -> void:
	var error := get_tree().change_scene_to_packed(GAME_SCENE)
	if error != OK:
		_set_message("Could not start the farm scene: %s" % error_string(error))


func _on_settings_pressed() -> void:
	_hide_all_cards()
	_settings_card.visible = true
	_load_settings_values()


func _load_settings_values() -> void:
	var settings := get_node_or_null("/root/SettingsManager")
	if settings == null or _master_slider == null or _sfx_slider == null or _music_slider == null:
		return
	_master_slider.set_value_no_signal(float(settings.master_volume))
	_sfx_slider.set_value_no_signal(float(settings.sfx_volume))
	_music_slider.set_value_no_signal(float(settings.music_volume))


func _on_master_volume_changed(value: float) -> void:
	var settings := get_node_or_null("/root/SettingsManager")
	if settings != null:
		settings.set_master_volume(value)


func _on_sfx_volume_changed(value: float) -> void:
	var settings := get_node_or_null("/root/SettingsManager")
	if settings != null:
		settings.set_sfx_volume(value)



func _on_music_volume_changed(value: float) -> void:
	var settings := get_node_or_null("/root/SettingsManager")
	if settings != null:
		settings.call("set_music_volume", value)


func _on_exit_pressed() -> void:
	get_tree().quit()


func _set_message(value: String) -> void:
	if _message != null:
		_message.text = value
