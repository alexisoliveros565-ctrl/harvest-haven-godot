extends RefCounted

## Shared Harvest Journal UI palette and reusable Theme variations.
## The cached Theme is reused by the title menu and gameplay HUD.

const PIXELIFY_SANS_FONT: FontFile = preload("res://assets/fonts/PixelifySans[wght].ttf")
const WOOD_THEME: Theme = preload("res://pixemith_ui/pixemith_wood_theme.tres")
const PARCHMENT_THEME: Theme = preload("res://pixemith_ui/pixemith_parchment_theme.tres")

const INK: Color = Color("#382D24")
const DEEP_FOREST: Color = Color("#304334")
const MOSS: Color = Color("#536D43")
const SAGE: Color = Color("#81916A")
const DARK_WOOD: Color = Color("#513A2C")
const WARM_WOOD: Color = Color("#8B6242")
const PARCHMENT: Color = Color("#F1E4C9")
const CREAM: Color = Color("#F8EED9")
const HONEY: Color = Color("#D1A45F")
const TERRACOTTA: Color = Color("#A75C45")
const MUTED_TEXT: Color = Color("#8A795F")
const DISABLED_TEXT: Color = Color("#B0A58D")

static var _shared_theme: Theme


static func get_shared_theme() -> Theme:
	if _shared_theme != null:
		return _shared_theme

	var shared: Theme = WOOD_THEME.duplicate(true) as Theme
	shared.set_default_font(PIXELIFY_SANS_FONT)
	shared.set_default_font_size(9)
	var display_font := FontVariation.new()
	display_font.base_font = PIXELIFY_SANS_FONT
	var text_server := TextServerManager.get_primary_interface()
	display_font.variation_opentype = {text_server.name_to_tag("wght"): 650}
	shared.set_font(&"font", &"TitleLabel", display_font)
	shared.set_font(&"font", &"SectionLabel", display_font)
	_define_button_variation(shared, &"PrimaryButton", Color("#D2E0B7"), Color("#E2EBCB"), Color("#A9C18D"), HONEY)
	_define_button_variation(shared, &"SecondaryButton", Color("#F3E2C9"), Color("#FFF0D8"), Color("#D7BE9A"), HONEY)
	_define_button_variation(shared, &"DangerButton", Color("#F1C9B8"), Color("#F8D8C8"), Color("#DDA18C"), Color("#D9A16D"))
	_define_button_variation(shared, &"UtilityButton", Color("#D2E0B7"), Color("#E2EBCB"), Color("#A9C18D"), HONEY)

	shared.set_type_variation(&"WoodPanel", &"PanelContainer")
	var wood_panel := WOOD_THEME.get_stylebox(&"panel", &"PanelContainer")
	if wood_panel != null:
		shared.set_stylebox(&"panel", &"WoodPanel", wood_panel.duplicate(true))

	shared.set_type_variation(&"ParchmentPanel", &"PanelContainer")
	var parchment_panel := PARCHMENT_THEME.get_stylebox(&"panel", &"PanelContainer")
	if parchment_panel != null:
		shared.set_stylebox(&"panel", &"ParchmentPanel", parchment_panel.duplicate(true))

	shared.set_type_variation(&"DarkPanel", &"PanelContainer")
	shared.set_stylebox(&"panel", &"DarkPanel", make_panel_style(DEEP_FOREST, HONEY, 9.0))

	shared.set_type_variation(&"SlotPanel", &"PanelContainer")
	shared.set_stylebox(&"panel", &"SlotPanel", make_panel_style(Color("#E8D7B4"), Color("#B59668"), 3.0))

	_define_label_variation(shared, &"TitleLabel", CREAM, 20)
	_define_label_variation(shared, &"SectionLabel", HONEY, 11)
	_define_label_variation(shared, &"BodyLabel", INK, 10)
	_define_label_variation(shared, &"MutedLabel", MUTED_TEXT, 9)
	_define_label_variation(shared, &"ValueLabel", Color("#6C7A45"), 10)

	shared.set_color(&"font_color", &"LineEdit", INK)
	shared.set_color(&"font_placeholder_color", &"LineEdit", MUTED_TEXT)
	shared.set_color(&"font_color", &"CheckBox", INK)
	shared.set_color(&"font_color", &"CheckButton", INK)
	shared.set_color(&"font_color", &"OptionButton", CREAM)
	shared.set_color(&"font_hover_color", &"OptionButton", CREAM)
	shared.set_color(&"font_pressed_color", &"OptionButton", CREAM)
	shared.set_color(&"font_disabled_color", &"OptionButton", DISABLED_TEXT)

	_shared_theme = shared
	return _shared_theme


static func _define_button_variation(
	theme_value: Theme,
	variation: StringName,
	normal_tint: Color,
	hover_tint: Color,
	pressed_tint: Color,
	border_color: Color
) -> void:
	theme_value.set_type_variation(variation, &"Button")
	theme_value.set_stylebox(&"normal", variation, make_textured_button_style(&"normal", normal_tint))
	theme_value.set_stylebox(&"hover", variation, make_textured_button_style(&"hover", hover_tint))
	theme_value.set_stylebox(&"pressed", variation, make_textured_button_style(&"pressed", pressed_tint))
	theme_value.set_stylebox(&"disabled", variation, make_textured_button_style(&"disabled", Color("#B0A58D")))
	theme_value.set_stylebox(&"focus", variation, StyleBoxEmpty.new())
	theme_value.set_color(&"font_color", variation, CREAM)
	theme_value.set_color(&"font_hover_color", variation, Color.WHITE)
	theme_value.set_color(&"font_pressed_color", variation, Color("#F2D8A6"))
	theme_value.set_color(&"font_focus_color", variation, CREAM)
	theme_value.set_color(&"font_disabled_color", variation, DISABLED_TEXT)
	theme_value.set_font_size(&"font_size", variation, 9)


static func make_textured_button_style(state: StringName, tint: Color) -> StyleBoxTexture:
	var source := WOOD_THEME.get_stylebox(state, &"Button") as StyleBoxTexture
	if source == null:
		push_error("HarvestUITheme: missing Pixemith button texture state: %s" % state)
		return StyleBoxTexture.new()
	var style := source.duplicate(true) as StyleBoxTexture
	style.set_modulate(tint)
	return style


static func _define_label_variation(
	theme_value: Theme,
	variation: StringName,
	font_color: Color,
	font_size: int
) -> void:
	theme_value.set_type_variation(variation, &"Label")
	theme_value.set_color(&"font_color", variation, font_color)
	theme_value.set_font_size(&"font_size", variation, font_size)


static func make_button_style(fill: Color, border: Color, pressed: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(1)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	style.shadow_color = Color(0.10, 0.12, 0.08, 0.62)
	style.shadow_size = 0 if pressed else 2
	style.shadow_offset = Vector2.ZERO if pressed else Vector2(0.0, 2.0)
	return style


static func make_panel_style(fill: Color, border: Color, margin: float = 8.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(1)
	style.content_margin_left = margin
	style.content_margin_right = margin
	style.content_margin_top = margin
	style.content_margin_bottom = margin
	return style


static func make_circle_style(fill: Color, border: Color, diameter: float, pressed: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(int(diameter * 0.5))
	style.shadow_color = Color(0.10, 0.13, 0.09, 0.65)
	style.shadow_size = 0 if pressed else 2
	style.shadow_offset = Vector2.ZERO if pressed else Vector2(0.0, 2.0)
	style.content_margin_left = 2.0
	style.content_margin_right = 2.0
	style.content_margin_top = 2.0
	style.content_margin_bottom = 2.0
	return style
