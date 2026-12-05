extends Control

## Original title, world selector and world creator. UI is built in code so it
## remains crisp at the game's 640x360 pixel-art viewport.

const GAME_SCENE: PackedScene = preload("res://scenes/main.tscn")
const WOOD_THEME: Theme = preload("res://pixemith_ui/pixemith_wood_theme.tres")
const PARCHMENT_THEME: Theme = preload("res://pixemith_ui/pixemith_parchment_theme.tres")

const INK := Color("#3d3028")
const BARK := Color("#574033")
const BARK_DARK := Color("#392c26")
const PAPER := Color("#e8d6ad")
const PAPER_LIGHT := Color("#f4e6c4")
const EDGE := Color("#a57b4c")
const MOSS := Color("#687b4b")
const MOSS_DARK := Color("#465b3a")
const MUTED := Color("#9e8969")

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


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PARCHMENT_THEME
	_build_screen()
	_refresh_world_state()
	queue_redraw()
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.call("play_music", "title", 1.0)


func _draw() -> void:
	# Layered dusky valley illustration; every shape lands on whole pixels.
	draw_rect(Rect2(Vector2.ZERO, Vector2(640, 360)), Color("#c3b58f"))
	for index in range(18):
		var ratio := float(index) / 18.0
		var band := Color("#e5c999").lerp(Color("#80906d"), ratio)
		draw_rect(Rect2(0, index * 9, 640, 9), band)

	# Warm sunset and distant hills.
	draw_circle(Vector2(465, 83), 34, Color("#e8c47f"))
	draw_circle(Vector2(465, 83), 27, Color("#f0d99b"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 171), Vector2(76, 118), Vector2(144, 154),
		Vector2(225, 106), Vector2(321, 158), Vector2(392, 126),
		Vector2(497, 168), Vector2(640, 128), Vector2(640, 360), Vector2(0, 360)
	]), Color("#8d9270"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 210), Vector2(116, 168), Vector2(218, 197),
		Vector2(346, 153), Vector2(454, 205), Vector2(555, 169),
		Vector2(640, 207), Vector2(640, 360), Vector2(0, 360)
	]), Color("#687b55"))

	# Meadow floor and the winding village path.
	draw_rect(Rect2(Vector2(0, 210), Vector2(640, 150)), Color("#526c43"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 281), Vector2(112, 246), Vector2(204, 257),
		Vector2(302, 233), Vector2(390, 253), Vector2(494, 226),
		Vector2(640, 249), Vector2(640, 291), Vector2(499, 270),
		Vector2(386, 294), Vector2(291, 267), Vector2(195, 293),
		Vector2(107, 278), Vector2(0, 315)
	]), Color("#b49b6b"))
	draw_line(Vector2(0, 281), Vector2(112, 246), Color("#d4b987"), 2.0)
	draw_line(Vector2(300, 233), Vector2(390, 253), Color("#d4b987"), 2.0)

	# Farmhouse silhouette on the middle horizon.
	draw_rect(Rect2(Vector2(357, 180), Vector2(90, 62)), Color("#684b37"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(344, 183), Vector2(400, 140), Vector2(460, 183)
	]), Color("#8b523e"))
	draw_rect(Rect2(Vector2(393, 202), Vector2(20, 40)), Color("#3d3028"))
	draw_rect(Rect2(Vector2(366, 194), Vector2(15, 14)), Color("#efce84"))
	draw_rect(Rect2(Vector2(423, 194), Vector2(15, 14)), Color("#efce84"))
	draw_rect(Rect2(Vector2(372, 200), Vector2(3, 3)), Color("#fff0bc"))
	draw_rect(Rect2(Vector2(429, 200), Vector2(3, 3)), Color("#fff0bc"))

	# Large old oak on the right creates a strong title-screen silhouette.
	draw_rect(Rect2(Vector2(548, 120), Vector2(31, 188)), Color("#49372b"))
	draw_rect(Rect2(Vector2(541, 168), Vector2(12, 93)), Color("#49372b"))
	draw_rect(Rect2(Vector2(574, 160), Vector2(13, 112)), Color("#49372b"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(514, 154), Vector2(520, 94), Vector2(553, 57),
		Vector2(592, 69), Vector2(628, 105), Vector2(641, 174),
		Vector2(612, 193), Vector2(541, 190)
	]), Color("#3f5c3b"))
	draw_rect(Rect2(Vector2(530, 115), Vector2(22, 24)), Color("#527348"))
	draw_rect(Rect2(Vector2(568, 85), Vector2(31, 22)), Color("#65804a"))
	draw_rect(Rect2(Vector2(601, 122), Vector2(25, 21)), Color("#4a693d"))

	# Foreground grasses and small flowers.
	for index in range(38):
		var x := float((index * 73 + 19) % 640)
		var y := float(292 + (index * 31) % 57)
		draw_rect(Rect2(Vector2(x, y), Vector2(2, 5)), Color("#83935a"))
		if index % 5 == 0:
			draw_rect(Rect2(Vector2(x - 1, y - 2), Vector2(4, 3)), Color("#d7bd7c"))


func _build_screen() -> void:
	var shade := ColorRect.new()
	shade.name = "SoftOverlay"
	shade.color = Color(0.12, 0.16, 0.12, 0.12)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var title := Label.new()
	title.name = "GameTitle"
	title.text = "HARVEST HAVEN"
	title.position = Vector2(28, 22)
	title.size = Vector2(455, 48)
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", PAPER_LIGHT)
	title.add_theme_color_override("font_outline_color", BARK_DARK)
	title.add_theme_constant_override("outline_size", 4)
	add_child(title)

	var subtitle := Label.new()
	subtitle.text = "A LITTLE PLACE TO GROW ROOTS"
	subtitle.position = Vector2(32, 68)
	subtitle.size = Vector2(350, 18)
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
	panel.theme = PARCHMENT_THEME
	return panel


func _make_column(panel: PanelContainer) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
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
	button.custom_minimum_size = Vector2(0, 30 if primary else 27)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 10)
	button.theme = WOOD_THEME
	button.add_theme_color_override("font_color", PAPER_LIGHT)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", PAPER_LIGHT)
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
