extends SceneTree

## The editor can exit successfully even when an individual PNG fails import.
## Decode raw PNG data directly; this validates CRC without resource-loader warnings.

var passed: int = 0
var failed: int = 0

const PNG_CASES := [
	{"path": "res://assets/tilesets/nature_tileset.png", "width": 128, "height": 80},
	{"path": "res://assets/tilesets/village_tileset.png", "width": 128, "height": 64},
	{"path": "res://assets/characters/farmer_sheet.png", "width": 64, "height": 96},
	{"path": "res://assets/characters/mage_sheet.png", "width": 64, "height": 96},
	{"path": "res://assets/props/oak_tree_sheet.png", "width": 128, "height": 40},
	{"path": "res://assets/props/tall_grass_sheet.png", "width": 64, "height": 16},
	{"path": "res://assets/props/torch_sheet.png", "width": 96, "height": 16},
	{"path": "res://assets/props/campfire_sheet.png", "width": 96, "height": 16},
	{"path": "res://assets/buildings/house_red.png", "width": 48, "height": 48},
	{"path": "res://assets/buildings/shop.png", "width": 48, "height": 48},
	{"path": "res://assets/buildings/house_blue.png", "width": 64, "height": 56},
	{"path": "res://assets/buildings/barn.png", "width": 64, "height": 56},
	{"path": "res://assets/buildings/blacksmith.png", "width": 64, "height": 56},
	{"path": "res://assets/buildings/tavern.png", "width": 80, "height": 64},
	{"path": "res://assets/village_props/barrel.png", "width": 16, "height": 16},
	{"path": "res://assets/village_props/bench.png", "width": 32, "height": 16},
	{"path": "res://assets/village_props/cart.png", "width": 32, "height": 24},
	{"path": "res://assets/village_props/crate.png", "width": 16, "height": 16},
	{"path": "res://assets/village_props/flower_pot.png", "width": 16, "height": 16},
	{"path": "res://assets/village_props/haystack.png", "width": 16, "height": 16},
	{"path": "res://assets/village_props/market_stall_blue.png", "width": 32, "height": 32},
	{"path": "res://assets/village_props/market_stall_red.png", "width": 32, "height": 32},
	{"path": "res://assets/village_props/notice_board.png", "width": 32, "height": 24},
	{"path": "res://assets/village_props/signpost.png", "width": 16, "height": 16},
	{"path": "res://assets/village_props/well.png", "width": 32, "height": 32},
	{"path": "res://assets/village_props/woodpile.png", "width": 16, "height": 16},
	{"path": "res://assets/props/chimney_smoke_sheet.png", "width": 64, "height": 24},
	{"path": "res://assets/props/lamp_post_sheet.png", "width": 64, "height": 32}
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_expect(FileAccess.file_exists("res://scripts/world/npc_motion.gd"), "NPC motion controller script exists")
	_expect(FileAccess.file_exists("res://scripts/world/zone_ambience.gd"), "generated-zone particle controller script exists")
	_expect(FileAccess.file_exists("res://scripts/world/zone_water.gd"), "animated river water script exists")
	_expect(FileAccess.file_exists("res://scripts/world/river_bridge.gd"), "pixel river bridge script exists")
	_expect(FileAccess.file_exists("res://scripts/world/notice_board_marker.gd"), "pixel request-board marker script exists")
	_expect(FileAccess.file_exists("res://scripts/systems/commission_system.gd"), "daily commission system script exists")
	_expect(load("res://scripts/world/farmhouse_interior.gd") is Script, "detailed farmhouse interior script loads")
	_expect(bool(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc", false)), "Android ETC2/ASTC texture import is enabled")
	var wood_theme := load("res://pixemith_ui/pixemith_wood_theme.tres") as Theme
	var parchment_theme := load("res://pixemith_ui/pixemith_parchment_theme.tres") as Theme
	_expect(wood_theme != null, "CC0 wood Godot theme loads")
	_expect(parchment_theme != null, "CC0 parchment Godot theme loads")
	_expect(FileAccess.file_exists("res://pixemith_ui/themes/wood/panel.png"), "wood pixel panel texture exists")
	_expect(FileAccess.file_exists("res://pixemith_ui/themes/parchment/panel.png"), "parchment pixel panel texture exists")
	_expect(FileAccess.file_exists("res://pixemith_ui/fonts/pixemith_regular.fnt"), "Pixel UI bitmap font source exists")
	for entry in PNG_CASES:
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(entry["path"])
		var image := Image.new()
		var result: Error = image.load_png_from_buffer(bytes)
		_expect(result == OK, "PNG decodes: " + entry["path"])
		if result == OK:
			_expect(
				image.get_width() == entry["width"] and image.get_height() == entry["height"],
				"PNG dimensions match: " + entry["path"]
			)

	_expect(load("res://assets/characters/farmer_frames.tres") is SpriteFrames, "farmer SpriteFrames resource loads")
	_expect(load("res://assets/characters/mage_frames.tres") is SpriteFrames, "mage SpriteFrames resource loads")
	var torch_frames := load("res://assets/props/torch_frames.tres") as SpriteFrames
	var campfire_frames := load("res://assets/props/campfire_frames.tres") as SpriteFrames
	var smoke_frames := load("res://assets/props/chimney_smoke_frames.tres") as SpriteFrames
	var lamp_frames := load("res://assets/props/lamp_post_frames.tres") as SpriteFrames
	_expect(smoke_frames != null and smoke_frames.has_animation("smoke"), "CC0 chimney smoke animation loads")
	_expect(lamp_frames != null and lamp_frames.has_animation("glow"), "CC0 lamp glow animation loads")
	_expect(FileAccess.file_exists("res://assets/licenses/pixemith-village-map-pack-README.txt"), "CC0 village pack README is preserved")
	_expect(torch_frames != null, "CC0 torch SpriteFrames resource loads")
	_expect(campfire_frames != null, "CC0 campfire SpriteFrames resource loads")
	if torch_frames != null:
		_expect(torch_frames.has_animation("torch") and torch_frames.get_frame_count("torch") == 6, "torch has six animation frames")
	if campfire_frames != null:
		_expect(campfire_frames.has_animation("campfire") and campfire_frames.get_frame_count("campfire") == 6, "campfire has six animation frames")
	_expect(load("res://assets/tilesets/nature_tileset.tres") is TileSet, "nature TileSet resource loads")
	_expect(load("res://assets/tilesets/village_tileset.tres") is TileSet, "village TileSet resource loads")

	print("Harvest Haven asset checks: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _expect(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS: " + label)
	else:
		failed += 1
		push_error("FAIL: " + label)
