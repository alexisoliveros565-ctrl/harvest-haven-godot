extends SceneTree

const DepthSort2D = preload("res://scripts/world/depth_sort_2d.gd")

## The editor can exit successfully even when an individual PNG fails import.
## Decode raw PNG data directly; this validates CRC without resource-loader warnings.

var passed: int = 0
var failed: int = 0

const PNG_CASES := [
	{"path": "res://assets/third_party/kenney_tiny_farm/Tilemap/tilemap_packed.png", "width": 192, "height": 176},
	{"path": "res://assets/third_party/kenney_tiny_farm/Tilemap/tilemap.png", "width": 203, "height": 186},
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

	var nature_tileset := load("res://assets/tilesets/nature_tileset.tres") as TileSet
	var village_tileset := load("res://assets/tilesets/village_tileset.tres") as TileSet
	_expect(nature_tileset != null and village_tileset != null, "both live world TileSets load as Godot TileSet resources")
	for tileset_entry in [nature_tileset, village_tileset]:
		if tileset_entry == null:
			continue
		_expect(tileset_entry.tile_size == Vector2i(16, 16), "live world TileSet uses the 16px project grid")
		var atlas_source := tileset_entry.get_source(0) as TileSetAtlasSource
		_expect(atlas_source != null, "live world TileSet has a sliced atlas source")
		if atlas_source != null:
			_expect(atlas_source.get_texture_region_size() == Vector2i(16, 16), "live TileSet atlas regions match 16px cells")
			_expect(atlas_source.get_tiles_count() >= 20, "live TileSet contains enough terrain cells for authored maps")

	var farmer_frames := load("res://assets/characters/farmer_frames.tres") as SpriteFrames
	_expect(farmer_frames != null, "player farmer SpriteFrames resource loads")
	if farmer_frames != null:
		for animation_name in ["walk_down", "walk_left", "walk_right", "walk_up"]:
			_expect(farmer_frames.has_animation(animation_name), "player animation exists: " + animation_name)
			if farmer_frames.has_animation(animation_name):
				_expect(farmer_frames.get_frame_count(animation_name) == 4, "player animation has four authored frames: " + animation_name)
				_expect(farmer_frames.get_animation_loop(animation_name), "player movement animation loops: " + animation_name)
	_expect(
		int(ProjectSettings.get_setting("rendering/textures/default_filters/texture_filter", 0)) == CanvasItem.TEXTURE_FILTER_NEAREST,
		"project default texture filter preserves crisp pixel art"
	)

	_expect(FileAccess.file_exists("res://assets/third_party/kenney_tiny_farm/LICENSE.txt"), "Kenney Tiny Farm CC0 license is preserved")
	_expect(FileAccess.file_exists("res://assets/third_party/kenney_tiny_farm/Tilesheet.txt"), "Kenney Tiny Farm original tile layout note is preserved")
	_expect(FileAccess.file_exists("res://assets/third_party/kenney_tiny_farm/README.md"), "Kenney Tiny Farm source README is preserved")
	var tiny_farm_tileset := load("res://assets/third_party/kenney_tiny_farm/tiny_farm_tileset.tres") as TileSet
	_expect(tiny_farm_tileset != null, "Kenney Tiny Farm TileSet resource loads")
	if tiny_farm_tileset != null:
		_expect(tiny_farm_tileset.tile_size == Vector2i(16, 16), "Kenney Tiny Farm TileSet uses 16px cells")
		var tiny_farm_source := tiny_farm_tileset.get_source(0) as TileSetAtlasSource
		_expect(tiny_farm_source != null, "Kenney Tiny Farm atlas source loads")
		if tiny_farm_source != null:
			_expect(tiny_farm_source.get_texture_region_size() == Vector2i(16, 16), "Kenney Tiny Farm atlas uses 16px regions")
			_expect(tiny_farm_source.get_tiles_count() == 132, "Kenney Tiny Farm atlas exposes all 132 cells")
			_expect(tiny_farm_source.has_tile(Vector2i(0, 0)) and tiny_farm_source.has_tile(Vector2i(11, 10)), "Kenney Tiny Farm atlas includes opposite corner tiles")
	_expect(FileAccess.file_exists("res://scenes/previews/tiny_farm_atlas_preview.tscn"), "Kenney Tiny Farm standalone preview scene exists")
	var tiny_farm_preview := load("res://scenes/previews/tiny_farm_atlas_preview.tscn") as PackedScene
	_expect(tiny_farm_preview != null, "Kenney Tiny Farm preview scene loads")
	if tiny_farm_preview != null:
		var preview_instance := tiny_farm_preview.instantiate()
		var preview_atlas := preview_instance.get_node_or_null("Atlas") as Sprite2D
		_expect(preview_atlas != null and preview_atlas.texture != null, "Kenney Tiny Farm preview displays its atlas texture")
		if preview_atlas != null and preview_atlas.texture != null:
			_expect(preview_atlas.texture.get_width() == 192 and preview_atlas.texture.get_height() == 176, "Kenney Tiny Farm preview uses the packed 12x11 atlas")
		preview_instance.free()

	var tiny_farm_atlas_texture := load("res://assets/third_party/kenney_tiny_farm/Tilemap/tilemap_packed.png") as Texture2D
	_expect(tiny_farm_atlas_texture != null and tiny_farm_atlas_texture.get_width() == 192 and tiny_farm_atlas_texture.get_height() == 176, "Kenney Tiny Farm live-map atlas texture is valid")
	var farm_world_script := load("res://scripts/world/farm_world.gd") as Script
	_expect(farm_world_script != null, "farm world script loads with external atlas accents")
	if farm_world_script != null:
		var farm_world_constants: Dictionary = farm_world_script.get_script_constant_map()
		var decorations: Array = farm_world_constants.get("TINY_FARM_DECORATIONS", [])
		_expect(decorations.size() == 7, "live farm uses seven curated Kenney Tiny Farm decorations")
		var decoration_cells_valid := decorations.size() == 7
		for decoration in decorations:
			if not decoration is Dictionary:
				decoration_cells_valid = false
				continue
			var atlas_cell: Vector2i = decoration.get("atlas_cell", Vector2i(-1, -1))
			var world_cell: Vector2i = decoration.get("world_cell", Vector2i(-1, -1))
			if atlas_cell.x < 0 or atlas_cell.x >= 12 or atlas_cell.y < 0 or atlas_cell.y >= 11:
				decoration_cells_valid = false
			if world_cell.x < 0 or world_cell.x >= 56 or world_cell.y < 0 or world_cell.y >= 36:
				decoration_cells_valid = false
		_expect(decoration_cells_valid, "live farm decoration atlas and world coordinates stay in bounds")
		var hen_configs: Array = farm_world_constants.get("TINY_FARM_HENS", [])
		_expect(hen_configs.size() == 5, "live farm declares five bounded Kenney hens in its fenced paddock")
		var hen_definition := load("res://data/animals/hen.tres") as Resource
		_expect(hen_definition != null, "hen species definition resource loads")
		if hen_definition != null:
			_expect(bool(hen_definition.call("is_valid_definition")), "hen species definition passes data validation")
			_expect(str(hen_definition.get("animal_id")) == "hen", "hen resource exposes a stable species ID")
		var hen_cell: Vector2i = hen_definition.get("atlas_cell") if hen_definition != null else Vector2i(-1, -1)
		_expect(hen_cell == Vector2i(2, 10), "hen resource references the verified chicken cell in the Kenney atlas")
		var hen_script := load("res://scripts/world/farm_animal_wanderer.gd") as Script
		_expect(hen_script != null, "farm animal wander script loads")
		var has_wander_bounds := false
		if hen_script != null:
			for property_info in hen_script.get_script_property_list():
				if str(property_info.get("name", "")) == "wander_bounds":
					has_wander_bounds = true
		_expect(has_wander_bounds, "farm animal script exposes configurable wander bounds")
		var behavior_properties := ["definition", "wander_seed", "peck_interval_min", "peck_interval_max", "peck_duration"]
		for behavior_property in behavior_properties:
			var property_exists := false
			if hen_script != null:
				for property_info in hen_script.get_script_property_list():
					if str(property_info.get("name", "")) == behavior_property:
						property_exists = true
			_expect(property_exists, "farm animal exposes " + behavior_property)
		var hen_config_valid := hen_configs.size() == 5
		for hen_data in hen_configs:
			if not hen_data is Dictionary:
				hen_config_valid = false
				continue
			var start_position: Vector2 = hen_data.get("start", Vector2(-1, -1))
			var bounds: Rect2 = hen_data.get("bounds", Rect2())
			if start_position.x < bounds.position.x or start_position.x > bounds.end.x or start_position.y < bounds.position.y or start_position.y > bounds.end.y:
				hen_config_valid = false
			if bounds.size.x <= 0 or bounds.size.y <= 0 or bounds.position.x < 0 or bounds.position.y < 0 or bounds.end.x > 56 * 16 or bounds.end.y > 36 * 16:
				hen_config_valid = false
		_expect(hen_config_valid, "farm animal start positions and wander bounds stay inside Harvest Farm")
		if hen_script != null and tiny_farm_atlas_texture != null and hen_definition != null:
			var behavior_hen := Node2D.new()
			behavior_hen.set_script(hen_script)
			behavior_hen.set("definition", hen_definition)
			behavior_hen.set("wander_bounds", Rect2(Vector2.ZERO, Vector2(32.0, 32.0)))
			behavior_hen.set("idle_time_min", 0.2)
			behavior_hen.set("idle_time_max", 0.3)
			behavior_hen.set("wander_seed", 24680)
			behavior_hen.position = Vector2(16.0, 16.0)
			var behavior_sprite := Sprite2D.new()
			behavior_sprite.name = "Sprite"
			behavior_sprite.texture = tiny_farm_atlas_texture
			behavior_sprite.region_enabled = true
			behavior_sprite.region_rect = Rect2(Vector2(hen_cell * 16), Vector2(16, 16))
			behavior_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			behavior_hen.add_child(behavior_sprite)
			root.add_child(behavior_hen)
			await process_frame
			_expect(behavior_hen.is_in_group("farm_animals"), "live farm animal joins the farm_animals group")
			_expect(is_equal_approx(float(behavior_hen.get("move_speed")), float(hen_definition.get("move_speed"))), "animal controller applies movement tuning from its definition")
			_expect(is_equal_approx(float(behavior_hen.get("peck_duration")), float(hen_definition.get("peck_duration"))), "animal controller applies peck timing from its definition")
			behavior_hen.set("move_speed", 24.0)
			behavior_hen.set("idle_time_min", 0.2)
			behavior_hen.set("idle_time_max", 0.3)
			var simulated_inside_bounds := true
			for step in range(160):
				behavior_hen.call("_process", 0.05)
				var animal_position: Vector2 = behavior_hen.position
				if animal_position.x < 0.0 or animal_position.x > 32.0 or animal_position.y < 0.0 or animal_position.y > 32.0:
					simulated_inside_bounds = false
			_expect(simulated_inside_bounds, "farm animal movement remains within pasture bounds over 8 simulated seconds")
			_expect(behavior_hen.z_index == DepthSort2D.calculate_z_index(behavior_hen.global_position.y), "roaming hen depth order follows its moving foot position")
			var pixel_animation_bounded := absf(behavior_sprite.position.x) <= 0.01 and absf(behavior_sprite.position.y) <= 1.0
			_expect(pixel_animation_bounded, "animal bob/peck animation stays within a one-pixel offset")
			_expect(behavior_sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "farm animal sprite keeps nearest-neighbour pixel filtering")
			behavior_hen.queue_free()
			await process_frame

	print("Harvest Haven asset checks: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _expect(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS: " + label)
	else:
		failed += 1
		push_error("FAIL: " + label)
