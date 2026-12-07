extends Node2D

const REACTIVE_FOLIAGE_SCRIPT: Script = preload("res://scripts/world/reactive_foliage.gd")

## First handcrafted playable area: Harvest Farm with a visible route toward
## Bluebell Village. Art uses the supplied CC0 16px Pixemith atlases.

const WORLD_WIDTH := 56
const WORLD_HEIGHT := 36
const TILE_SIZE := 16

const NATURE_TILESET: TileSet = preload("res://assets/tilesets/nature_tileset.tres")
const VILLAGE_TILESET: TileSet = preload("res://assets/tilesets/village_tileset.tres")
const HOUSE_TEXTURE: Texture2D = preload("res://assets/buildings/house_red.png")
const BARN_TEXTURE: Texture2D = preload("res://assets/buildings/barn.png")
const FARMER_FRAMES: SpriteFrames = preload("res://assets/characters/farmer_frames.tres")
const CHIMNEY_SMOKE_FRAMES: SpriteFrames = preload("res://assets/props/chimney_smoke_frames.tres")
const BENCH_TEXTURE: Texture2D = preload("res://assets/village_props/bench.png")
const BARREL_TEXTURE: Texture2D = preload("res://assets/village_props/barrel.png")
const CRATE_TEXTURE: Texture2D = preload("res://assets/village_props/crate.png")
const CART_TEXTURE: Texture2D = preload("res://assets/village_props/cart.png")
const HAYSTACK_TEXTURE: Texture2D = preload("res://assets/village_props/haystack.png")
const WOODPILE_TEXTURE: Texture2D = preload("res://assets/village_props/woodpile.png")
const MARKET_STALL_BLUE_TEXTURE: Texture2D = preload("res://assets/village_props/market_stall_blue.png")
const MARKET_STALL_RED_TEXTURE: Texture2D = preload("res://assets/village_props/market_stall_red.png")
const NOTICE_BOARD_TEXTURE: Texture2D = preload("res://assets/village_props/notice_board.png")
const WELL_TEXTURE: Texture2D = preload("res://assets/village_props/well.png")
const FLOWER_POT_TEXTURE: Texture2D = preload("res://assets/village_props/flower_pot.png")
const SIGNPOST_TEXTURE: Texture2D = preload("res://assets/village_props/signpost.png")
const NPC_MOTION_SCRIPT: Script = preload("res://scripts/world/npc_motion.gd")
const SHOP_TEXTURE: Texture2D = preload("res://assets/buildings/shop.png")
const OAK_SHEET: Texture2D = preload("res://assets/props/oak_tree_sheet.png")
const GRASS_SHEET: Texture2D = preload("res://assets/props/tall_grass_sheet.png")
const MAGE_FRAMES: SpriteFrames = preload("res://assets/characters/mage_frames.tres")
const TORCH_FRAMES: SpriteFrames = preload("res://assets/props/torch_frames.tres")
const CAMPFIRE_FRAMES: SpriteFrames = preload("res://assets/props/campfire_frames.tres")
const EMBER_SCRIPT: Script = preload("res://scripts/world/pixel_ember_effect.gd")
const FORAGE_VISUAL_SCRIPT: Script = preload("res://scripts/world/forage_resource_visual.gd")
const PIXEL_DETAIL_SCRIPT: Script = preload("res://scripts/world/pixel_detail_prop.gd")
const PATH_DETAIL_SCRIPT: Script = preload("res://scripts/world/path_detail_renderer.gd")
const TINY_FARM_ATLAS_TEXTURE: Texture2D = preload("res://assets/third_party/kenney_tiny_farm/Tilemap/tilemap_packed.png")
const FARM_ANIMAL_WANDER_SCRIPT: Script = preload("res://scripts/world/farm_animal_wanderer.gd")
const HEN_DEFINITION: Resource = preload("res://data/animals/hen.tres")
const TINY_FARM_DECORATIONS := [
	{"name": "TinyFarmPine_North", "atlas_cell": Vector2i(3, 0), "world_cell": Vector2i(17, 6)},
	{"name": "TinyFarmPine_East", "atlas_cell": Vector2i(3, 1), "world_cell": Vector2i(39, 6)},
	{"name": "TinyFarmPine_South", "atlas_cell": Vector2i(3, 0), "world_cell": Vector2i(51, 24)},
	{"name": "TinyFarmFlower_West", "atlas_cell": Vector2i(11, 8), "world_cell": Vector2i(6, 21)},
	{"name": "TinyFarmFlower_Field", "atlas_cell": Vector2i(11, 8), "world_cell": Vector2i(16, 21)},
	{"name": "TinyFarmFlower_East", "atlas_cell": Vector2i(11, 8), "world_cell": Vector2i(38, 22)},
	{"name": "TinyFarmFlower_South", "atlas_cell": Vector2i(11, 8), "world_cell": Vector2i(45, 26)}
]

const TINY_FARM_HENS := [
	{"name": "Hen_West", "start": Vector2(18 * TILE_SIZE + 8, 10 * TILE_SIZE + 8), "bounds": Rect2(Vector2(16 * TILE_SIZE, 9 * TILE_SIZE), Vector2(8 * TILE_SIZE, 4 * TILE_SIZE))},
	{"name": "Hen_East", "start": Vector2(21 * TILE_SIZE + 8, 11 * TILE_SIZE + 8), "bounds": Rect2(Vector2(16 * TILE_SIZE, 9 * TILE_SIZE), Vector2(8 * TILE_SIZE, 4 * TILE_SIZE))},
	{"name": "Hen_Garden", "start": Vector2(17 * TILE_SIZE + 8, 12 * TILE_SIZE + 8), "bounds": Rect2(Vector2(16 * TILE_SIZE, 9 * TILE_SIZE), Vector2(8 * TILE_SIZE, 4 * TILE_SIZE))},
	{"name": "Hen_Roamer", "start": Vector2(22 * TILE_SIZE + 8, 10 * TILE_SIZE + 8), "bounds": Rect2(Vector2(16 * TILE_SIZE, 9 * TILE_SIZE), Vector2(8 * TILE_SIZE, 4 * TILE_SIZE))},
	{"name": "Hen_Speckle", "start": Vector2(20 * TILE_SIZE + 8, 12 * TILE_SIZE + 8), "bounds": Rect2(Vector2(16 * TILE_SIZE, 9 * TILE_SIZE), Vector2(8 * TILE_SIZE, 4 * TILE_SIZE))}
]

@onready var ground: TileMapLayer = $Ground
@onready var farm_tiles: TileMapLayer = $FarmPlots
@onready var props: Node2D = $Props

var rng := RandomNumberGenerator.new()


func _ready() -> void:
	var manager := get_node_or_null("/root/WorldManager")
	rng.seed = int(manager.current_world_seed) if manager != null else 20261205
	ground.tile_set = NATURE_TILESET
	farm_tiles.tile_set = VILLAGE_TILESET
	_build_ground()
	_build_path_and_farm()
	_build_pond()
	_build_buildings()
	_build_mabel()
	_build_trees()
	_build_tiny_farm_accents()
	_build_tiny_farm_hens()
	_build_grass()
	_build_foraging_props()
	_build_light_props()
	_build_environment_details()
	_build_farm_life()
	_build_boundaries()

	var gathering := get_node_or_null("/root/GatheringSystem")
	if gathering != null:
		gathering.connect("resource_node_changed", _on_resource_node_changed)
		for cell in gathering.get_resource_cells():
			_on_resource_node_changed(cell, not gathering.is_depleted(cell))


func _build_ground() -> void:
	for y in range(WORLD_HEIGHT):
		for x in range(WORLD_WIDTH):
			var tile_x := rng.randi_range(0, 2)
			if rng.randf() < 0.075:
				tile_x = 3
			ground.set_cell(Vector2i(x, y), 0, Vector2i(tile_x, 0))


func _build_path_and_farm() -> void:
	# A broader, gently winding path replaces the old ruler-straight strip.
	for x in range(WORLD_WIDTH):
		var bend := int(round(sin(float(x) * 0.105) * 1.15 + sin(float(x) * 0.027) * 0.7))
		var path_y := 19 + bend
		for offset in range(-1, 2):
			var cell := Vector2i(x, path_y + offset)
			ground.set_cell(cell, 0, Vector2i(5, 0))
		# Worn sandy shoulders break up the repeated dirt-tile silhouette.
		if x % 6 == 2:
			ground.set_cell(Vector2i(x, path_y - 2), 0, Vector2i(6, 0))
		if x % 8 == 5:
			ground.set_cell(Vector2i(x, path_y + 2), 0, Vector2i(6, 0))

	# Clear footpaths to the farmhouse, barn, village gate and pond.
	for y in range(13, 21):
		for x in [10, 25, 39]:
			ground.set_cell(Vector2i(x, y), 0, Vector2i(5, 0))
	for x in range(39, 46):
		ground.set_cell(Vector2i(x, 12), 0, Vector2i(5, 0))
	for y in range(11, 19):
		ground.set_cell(Vector2i(29, y), 0, Vector2i(5, 0))

	# A pale sandy edge and stony patch add two clearly different terrain zones.
	for y in range(6, 13):
		for x in range(28, 37):
			if x in [28, 36] or y in [6, 12]:
				ground.set_cell(Vector2i(x, y), 0, Vector2i(6, 0))
	for y in range(26, 31):
		for x in range(43, 49):
			if (x + y) % 3 != 0:
				ground.set_cell(Vector2i(x, y), 0, Vector2i(7, 0))

	# Keep the established seven-by-five crop block unchanged.
	for y in range(23, 28):
		for x in range(8, 15):
			farm_tiles.set_cell(Vector2i(x, y), 0, Vector2i(6, 1))
	_build_path_detail_renderer()


func _build_path_detail_renderer() -> void:
	var detail := Node2D.new()
	detail.name = "DirtPathDetails"
	detail.set_script(PATH_DETAIL_SCRIPT)
	detail.set("world_width", WORLD_WIDTH)
	detail.set("tile_size", TILE_SIZE)
	detail.set("world_seed", int(rng.seed))
	detail.z_index = 1
	ground.add_child(detail)


func _build_environment_details() -> void:
	# Small landmarks add scale and lived-in detail without crowding the walk lanes.
	_add_pixel_detail_prop("GardenFlowers_West", "flower_cluster", Vector2(6, 14))
	_add_pixel_detail_prop("GardenFlowers_East", "flower_cluster", Vector2(16, 14))
	_add_pixel_detail_prop("OrchardMushrooms", "mushroom_cluster", Vector2(20, 30))
	_add_pixel_detail_prop("QuarryRocks", "rock_cluster", Vector2(48, 30))
	_add_pixel_detail_prop("NorthFallenLog", "fallen_log", Vector2(48, 9))
	_add_pixel_detail_prop("OldTreeStump", "stump", Vector2(4, 30))
	_add_pixel_detail_prop("SeedSacks", "market_sack", Vector2(27, 14))
	for fence_x in [7, 10, 13, 16]:
		_add_pixel_detail_prop("GardenFence_%d" % fence_x, "fence_segment", Vector2(fence_x, 30))


func _add_pixel_detail_prop(node_name: String, detail_type: String, cell: Vector2) -> void:
	var detail := Node2D.new()
	detail.name = node_name
	detail.set_script(PIXEL_DETAIL_SCRIPT)
	detail.set("detail_type", detail_type)
	detail.set("variant", posmod(int(cell.x * 3 + cell.y * 5), 4))
	detail.position = (cell + Vector2(0.5, 0.5)) * TILE_SIZE
	detail.z_index = int(detail.position.y)
	detail.add_to_group("world_decoration")
	props.add_child(detail)


func _build_pond() -> void:
	for y in range(7, 12):
		for x in range(29, 36):
			var edge := x == 29 or x == 35 or y == 7 or y == 11
			var tile := Vector2i(6, 0) if edge else Vector2i(0, 1)
			ground.set_cell(Vector2i(x, y), 0, tile)

	var water_body := StaticBody2D.new()
	water_body.name = "PondCollision"
	water_body.position = Vector2(32 * TILE_SIZE + 8, 9 * TILE_SIZE + 8)
	var water_shape := CollisionShape2D.new()
	var water_rect := RectangleShape2D.new()
	water_rect.size = Vector2(5 * TILE_SIZE, 3 * TILE_SIZE)
	water_shape.shape = water_rect
	water_body.add_child(water_shape)
	add_child(water_body)


func _build_buildings() -> void:
	_add_building("Farmhouse", HOUSE_TEXTURE, Vector2(10 * TILE_SIZE, 13 * TILE_SIZE))
	_add_building("VillageShop", SHOP_TEXTURE, Vector2(41 * TILE_SIZE, 10 * TILE_SIZE))
	_add_building("Barn", BARN_TEXTURE, Vector2(25 * TILE_SIZE, 13 * TILE_SIZE))

	# A narrow stone approach points directly to the front door and remains open.
	for y in range(14, 18):
		ground.set_cell(Vector2i(10, y), 0, Vector2i(5, 0))

	# Porch props sit beside, never across, the door/exit walking lane.
	_add_yard_prop("PorchPlanterLeft", FLOWER_POT_TEXTURE, Vector2(126, 235), Vector2(12, 8))
	_add_yard_prop("PorchPlanterRight", FLOWER_POT_TEXTURE, Vector2(194, 235), Vector2(12, 8))
	_add_yard_prop("FarmBench", BENCH_TEXTURE, Vector2(101, 254), Vector2(25, 8))
	_add_yard_prop("FarmMailbox", SIGNPOST_TEXTURE, Vector2(218, 236), Vector2(7, 8))
	_add_yard_prop("YardBarrel", BARREL_TEXTURE, Vector2(225, 265), Vector2(10, 10))
	_add_yard_prop("YardCrate", CRATE_TEXTURE, Vector2(244, 265), Vector2(10, 10))


func _add_yard_prop(node_name: String, texture: Texture2D, center: Vector2, blocker_size: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = texture
	var ground_anchor := center + Vector2(0.0, float(texture.get_height()) * 0.5)
	sprite.position = ground_anchor
	sprite.offset.y = -float(texture.get_height()) * 0.5
	sprite.z_index = roundi(ground_anchor.y)
	sprite.add_to_group("world_decoration")
	props.add_child(sprite)

	if blocker_size.x <= 0.0 or blocker_size.y <= 0.0:
		return
	var body := StaticBody2D.new()
	body.name = node_name + "Collision"
	body.position = center + Vector2(0, 4)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = blocker_size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
func _add_building(building_name: String, texture: Texture2D, world_position: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.name = building_name + "Sprite"
	sprite.texture = texture
	var ground_anchor := world_position + Vector2(0.0, float(texture.get_height()) * 0.5 - 7.0)
	sprite.position = ground_anchor
	sprite.offset.y = -float(texture.get_height()) * 0.5
	sprite.z_index = roundi(ground_anchor.y)
	sprite.add_to_group("world_decoration")
	props.add_child(sprite)

	var body := StaticBody2D.new()
	body.name = building_name + "Collision"
	body.position = world_position + Vector2(0, 7)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(maxf(34.0, float(texture.get_width()) * 0.62), 14)
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

	if building_name in ["Farmhouse", "Barn"]:
		var smoke := AnimatedSprite2D.new()
		smoke.name = building_name + "ChimneySmoke"
		smoke.sprite_frames = CHIMNEY_SMOKE_FRAMES
		smoke.animation = "smoke"
		smoke.position = world_position + Vector2(12, -float(texture.get_height()) * 0.35)
		smoke.z_index = int(smoke.position.y) - 2
		smoke.speed_scale = 0.72
		props.add_child(smoke)
		smoke.play()
func _build_mabel() -> void:
	var mabel := Node2D.new()
	mabel.name = "Mabel"
	mabel.add_to_group("interactable_npc")
	mabel.set_script(NPC_MOTION_SCRIPT)
	mabel.set("patrol_distance", 0.0)
	mabel.position = Vector2(41 * TILE_SIZE + 8, 11 * TILE_SIZE + 8)
	mabel.z_index = int(mabel.position.y)

	var sprite := AnimatedSprite2D.new()
	sprite.name = "AnimatedSprite2D"
	sprite.sprite_frames = MAGE_FRAMES
	sprite.animation = "walk_down"
	sprite.frame = 0
	sprite.stop()
	mabel.add_child(sprite)

	var name_tag := Label.new()
	name_tag.name = "NameTag"
	name_tag.text = "Mabel"
	name_tag.position = Vector2(-17, -26)
	name_tag.add_theme_font_size_override("font_size", 8)
	name_tag.add_theme_color_override("font_color", Color(1.0, 0.91, 0.70))
	name_tag.add_theme_color_override("font_shadow_color", Color(0.12, 0.15, 0.10, 0.9))
	name_tag.add_theme_constant_override("shadow_offset_x", 1)
	name_tag.add_theme_constant_override("shadow_offset_y", 1)
	mabel.add_child(name_tag)
	props.add_child(mabel)

	var body := StaticBody2D.new()
	body.name = "MabelCollision"
	body.position = mabel.position + Vector2(0, 5)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(8, 6)
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _build_trees() -> void:
	var positions: Array[Vector2] = [
		Vector2(4, 5), Vector2(7, 6), Vector2(14, 5), Vector2(19, 7),
		Vector2(22, 4), Vector2(25, 15), Vector2(27, 17), Vector2(28, 24),
		Vector2(35, 25), Vector2(46, 6), Vector2(50, 8), Vector2(53, 15),
		Vector2(4, 29), Vector2(19, 31), Vector2(23, 28), Vector2(48, 29),
		Vector2(52, 32)
	]
	for cell in positions:
		_add_oak_tree((cell + Vector2(0.5, 0.5)) * TILE_SIZE)


func _add_oak_tree(world_position: Vector2) -> void:
	var cell := Vector2i(floori(world_position.x / TILE_SIZE), floori(world_position.y / TILE_SIZE))
	var tree_root := Node2D.new()
	tree_root.name = "Tree_%d_%d" % [cell.x, cell.y]
	tree_root.position = world_position
	tree_root.z_index = int(world_position.y)
	tree_root.add_to_group("world_decoration")

	var sprite := AnimatedSprite2D.new()
	sprite.name = "Leaves"
	sprite.set_script(REACTIVE_FOLIAGE_SCRIPT)
	sprite.sprite_frames = _make_frames(OAK_SHEET, Vector2i(32, 40), "sway", 4.2)
	sprite.animation = "sway"
	sprite.frame = rng.randi_range(0, sprite.sprite_frames.get_frame_count("sway") - 1)
	sprite.speed_scale = rng.randf_range(0.84, 1.12)
	sprite.position = Vector2(0, -9)
	tree_root.add_child(sprite)
	props.add_child(tree_root)
	sprite.play()

	var body := StaticBody2D.new()
	body.name = "TreeTrunkCollision"
	body.position = Vector2(0, 11)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(11, 7)
	collision.shape = shape
	body.add_child(collision)
	tree_root.add_child(body)


func _on_resource_node_changed(cell: Vector2i, active: bool) -> void:
	var gathering := get_node_or_null("/root/GatheringSystem")
	if gathering == null:
		return
	var kind: String = gathering.get_resource_kind(cell)
	var node_name := ""
	match kind:
		"wood_tree":
			node_name = "Tree_%d_%d" % [cell.x, cell.y]
		"blueberry_bush":
			node_name = "Bush_%d_%d" % [cell.x, cell.y]
		"wild_herb_patch":
			node_name = "Herb_%d_%d" % [cell.x, cell.y]
	if node_name.is_empty():
		return
	var resource_node := props.get_node_or_null(node_name)
	if resource_node == null:
		return
	resource_node.visible = active
	var collision := resource_node.find_child("CollisionShape2D", true, false) as CollisionShape2D
	if collision != null:
		collision.set_deferred("disabled", not active)


func _build_tiny_farm_accents() -> void:
	# Kenney Tiny Farm accents are scenery only; crop state stays in FarmingSystem.
	for decoration in TINY_FARM_DECORATIONS:
		_add_tiny_farm_atlas_sprite(
			str(decoration["name"]),
			decoration["atlas_cell"],
			decoration["world_cell"]
		)


func _add_tiny_farm_atlas_sprite(node_name: String, atlas_cell: Vector2i, world_cell: Vector2i) -> void:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = TINY_FARM_ATLAS_TEXTURE
	sprite.region_enabled = true
	sprite.region_rect = Rect2(Vector2(atlas_cell * TILE_SIZE), Vector2(TILE_SIZE, TILE_SIZE))
	sprite.position = (Vector2(world_cell) + Vector2(0.5, 0.5)) * TILE_SIZE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.z_index = int(sprite.position.y)
	props.add_child(sprite)


func _build_tiny_farm_hens() -> void:
	# The source atlas contains a single-frame hen; movement stays decorative.
	for hen_data in TINY_FARM_HENS:
		var hen := Node2D.new()
		hen.name = str(hen_data["name"])
		hen.set_script(FARM_ANIMAL_WANDER_SCRIPT)
		hen.set("definition", HEN_DEFINITION)
		var hen_bounds: Rect2 = hen_data["bounds"]
		hen_bounds.position.y += 8.0
		hen.set("wander_bounds", hen_bounds)
		hen.set("wander_seed", int(rng.randi()))
		var hen_start: Vector2 = hen_data["start"]
		hen_start.y += 8.0
		hen.position = hen_start
		hen.z_index = roundi(hen.position.y)
		hen.add_to_group("world_decoration")

		var sprite := Sprite2D.new()
		sprite.name = "Sprite"
		sprite.texture = TINY_FARM_ATLAS_TEXTURE
		sprite.region_enabled = true
		var atlas_cell: Vector2i = HEN_DEFINITION.get("atlas_cell")
		sprite.region_rect = Rect2(Vector2(atlas_cell * TILE_SIZE), Vector2(TILE_SIZE, TILE_SIZE))
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.offset.y = -8.0
		hen.add_child(sprite)
		props.add_child(hen)
func _build_grass() -> void:
	var grass_cells: Array[Vector2] = [
		Vector2(6, 17), Vector2(17, 22), Vector2(21, 14), Vector2(25, 29),
		Vector2(45, 17), Vector2(50, 22), Vector2(2, 9), Vector2(10, 8),
		Vector2(16, 10), Vector2(23, 11), Vector2(27, 21), Vector2(37, 23),
		Vector2(44, 25), Vector2(49, 18), Vector2(54, 26), Vector2(7, 32),
		Vector2(13, 32), Vector2(29, 31), Vector2(41, 29), Vector2(5, 15),
		Vector2(2, 13), Vector2(6, 12), Vector2(18, 18), Vector2(23, 20),
		Vector2(31, 17), Vector2(36, 19), Vector2(41, 21), Vector2(50, 18),
		Vector2(54, 20), Vector2(2, 26), Vector2(6, 28), Vector2(16, 31),
		Vector2(25, 32), Vector2(31, 33), Vector2(38, 33), Vector2(45, 32),
		Vector2(54, 31), Vector2(34, 27)
	]
	for cell in grass_cells:
		var sprite := AnimatedSprite2D.new()
		sprite.set_script(REACTIVE_FOLIAGE_SCRIPT)
		sprite.sprite_frames = _make_frames(GRASS_SHEET, Vector2i(16, 16), "sway", 4.8)
		sprite.animation = "sway"
		sprite.frame = rng.randi_range(0, sprite.sprite_frames.get_frame_count("sway") - 1)
		sprite.speed_scale = rng.randf_range(0.82, 1.14)
		sprite.position = (cell + Vector2(0.5, 0.5)) * TILE_SIZE
		sprite.z_index = int(sprite.position.y)
		sprite.add_to_group("world_decoration")
		props.add_child(sprite)
		sprite.play()


func _make_frames(sheet: Texture2D, frame_size: Vector2i, animation_name: String, speed: float) -> SpriteFrames:
	var result := SpriteFrames.new()
	result.add_animation(animation_name)
	result.set_animation_speed(animation_name, speed)
	result.set_animation_loop(animation_name, true)
	var columns: int = int(sheet.get_width() / frame_size.x)
	for frame_index in range(columns):
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(frame_index * frame_size.x, 0, frame_size.x, frame_size.y)
		result.add_frame(animation_name, atlas)
	return result




func _build_foraging_props() -> void:
	var gathering := get_node_or_null("/root/GatheringSystem")
	if gathering == null:
		return
	for cell in gathering.BLUEBERRY_CELLS:
		_add_forage_visual(cell, "blueberry_bush", "Bush_%d_%d" % [cell.x, cell.y])
	for cell in gathering.HERB_CELLS:
		_add_forage_visual(cell, "wild_herb_patch", "Herb_%d_%d" % [cell.x, cell.y])


func _add_forage_visual(cell: Vector2i, resource_kind: String, node_name: String) -> void:
	var root := Node2D.new()
	root.name = node_name
	root.position = (Vector2(cell) + Vector2(0.5, 0.5)) * TILE_SIZE
	root.z_index = int(root.position.y)
	root.add_to_group("world_decoration")

	var visual := Node2D.new()
	visual.name = "ForageVisual"
	visual.set_script(FORAGE_VISUAL_SCRIPT)
	visual.set("resource_kind", resource_kind)
	visual.set("variant_index", posmod(cell.x * 7 + cell.y * 3, 4))
	root.add_child(visual)

	props.add_child(root)


func _build_light_props() -> void:
	# Warm wayfinding lights lead from the farm path toward Bluebell Village.
	_add_animated_light("Torch_FarmGateLeft", TORCH_FRAMES, "torch", Vector2(10.5, 20.5), Color(1.0, 0.64, 0.30))
	_add_animated_light("Torch_FarmGateRight", TORCH_FRAMES, "torch", Vector2(14.5, 20.5), Color(1.0, 0.64, 0.30))
	_add_animated_light("Torch_VillageWest", TORCH_FRAMES, "torch", Vector2(38.5, 13.5), Color(1.0, 0.68, 0.34))
	_add_animated_light("Torch_VillageEast", TORCH_FRAMES, "torch", Vector2(46.5, 13.5), Color(1.0, 0.68, 0.34))
	_add_animated_light("Campfire_Clearing", CAMPFIRE_FRAMES, "campfire", Vector2(22.5, 22.5), Color(1.0, 0.49, 0.22))


func _add_animated_light(
	prop_name: String,
	frames: SpriteFrames,
	animation_name: String,
	cell: Vector2,
	glow_color: Color
) -> void:
	var prop := Node2D.new()
	prop.name = prop_name
	prop.position = (cell + Vector2(0.5, 0.5)) * TILE_SIZE
	prop.z_index = int(prop.position.y)

	var embers := Node2D.new()
	embers.name = "PixelEmbers"
	embers.set_script(EMBER_SCRIPT)
	embers.set("glow_color", glow_color)
	embers.z_index = -1
	prop.add_child(embers)

	var sprite := AnimatedSprite2D.new()
	sprite.name = "AnimatedSprite2D"
	sprite.sprite_frames = frames
	sprite.animation = animation_name
	sprite.frame = rng.randi_range(0, sprite.sprite_frames.get_frame_count(animation_name) - 1)
	sprite.speed_scale = rng.randf_range(0.88, 1.12)
	sprite.z_index = 1
	prop.add_child(sprite)

	props.add_child(prop)
	sprite.play()


## Visible farm-life pass: distinct activity pockets, readable landmarks and scenery.
## Decorative props have deliberately small or no blockers so the farm lanes stay open.
func _build_farm_life() -> void:
	_build_chicken_paddock()
	_build_decorative_tree_line()
	_build_farmhand()

	# A working yard behind the barn: tools, hay and a handcart frame the work area.
	_add_yard_prop("BarnHaystack", HAYSTACK_TEXTURE, Vector2(28.0 * TILE_SIZE, 15.0 * TILE_SIZE), Vector2(10, 7))
	_add_yard_prop("BarnWoodpile", WOODPILE_TEXTURE, Vector2(28.0 * TILE_SIZE, 17.0 * TILE_SIZE), Vector2(10, 6))
	_add_yard_prop("BarnBarrel", BARREL_TEXTURE, Vector2(30.0 * TILE_SIZE, 15.0 * TILE_SIZE), Vector2(7, 7))
	_add_yard_prop("BarnHandcart", CART_TEXTURE, Vector2(31.0 * TILE_SIZE, 17.0 * TILE_SIZE), Vector2(12, 7))
	_add_yard_prop("FarmWell", WELL_TEXTURE, Vector2(15.5 * TILE_SIZE, 17.0 * TILE_SIZE), Vector2(12, 10))
	_add_yard_prop("GardenCrate", CRATE_TEXTURE, Vector2(6.5 * TILE_SIZE, 18.0 * TILE_SIZE), Vector2(7, 6))

	# Bluebell's market corner becomes a real destination rather than one lone shop.
	_add_yard_prop("MarketRedStall", MARKET_STALL_RED_TEXTURE, Vector2(38.0 * TILE_SIZE, 15.0 * TILE_SIZE), Vector2(18, 8))
	_add_yard_prop("MarketBlueStall", MARKET_STALL_BLUE_TEXTURE, Vector2(45.0 * TILE_SIZE, 15.0 * TILE_SIZE), Vector2(18, 8))
	_add_yard_prop("MarketNoticeBoard", NOTICE_BOARD_TEXTURE, Vector2(49.0 * TILE_SIZE, 15.0 * TILE_SIZE), Vector2(8, 6))
	_add_yard_prop("MarketCart", CART_TEXTURE, Vector2(35.5 * TILE_SIZE, 17.0 * TILE_SIZE), Vector2(12, 7))
	_add_yard_prop("MarketWell", WELL_TEXTURE, Vector2(42.0 * TILE_SIZE, 17.0 * TILE_SIZE), Vector2(12, 10))
	_add_yard_prop("MarketCrateLeft", CRATE_TEXTURE, Vector2(39.5 * TILE_SIZE, 17.0 * TILE_SIZE), Vector2(7, 6))
	_add_yard_prop("MarketCrateRight", CRATE_TEXTURE, Vector2(47.0 * TILE_SIZE, 17.0 * TILE_SIZE), Vector2(7, 6))
	_add_yard_prop("MarketBarrel", BARREL_TEXTURE, Vector2(50.5 * TILE_SIZE, 17.0 * TILE_SIZE), Vector2(7, 7))
	_add_yard_prop("MarketWoodpile", WOODPILE_TEXTURE, Vector2(48.0 * TILE_SIZE, 17.5 * TILE_SIZE), Vector2(9, 5))

	# A small gathering spot gives the southern clearing a purpose and silhouette.
	_add_yard_prop("CampfireBenchWest", BENCH_TEXTURE, Vector2(19.0 * TILE_SIZE, 24.0 * TILE_SIZE), Vector2.ZERO)
	_add_yard_prop("CampfireBenchEast", BENCH_TEXTURE, Vector2(25.0 * TILE_SIZE, 24.0 * TILE_SIZE), Vector2.ZERO)
	_add_pixel_detail_prop("CampfireProduceBasket", "produce_basket", Vector2(24, 23))
	_add_pixel_detail_prop("GardenProduceBasket", "produce_basket", Vector2(14, 20))
	_add_pixel_detail_prop("BarnMarketSacks", "market_sack", Vector2(29, 18))
	_add_pixel_detail_prop("MarketSacks", "market_sack", Vector2(43, 18))
	_add_pixel_detail_prop("MarketFlag_Red", "market_flag", Vector2(37, 13))
	_add_pixel_detail_prop("MarketFlag_Blue", "market_flag", Vector2(46, 13))

	# Flower beds, stones and fallen timber create distinct edges around the walkable spaces.
	var flower_cells: Array[Vector2] = [Vector2(4, 18), Vector2(6, 21), Vector2(16, 18), Vector2(19, 17), Vector2(24, 27), Vector2(27, 25), Vector2(38, 22), Vector2(48, 23), Vector2(53, 21)]
	for index in range(flower_cells.size()):
		_add_pixel_detail_prop("FlowerBed_%02d" % index, "flower_cluster", flower_cells[index])
	var rock_cells: Array[Vector2] = [Vector2(2, 22), Vector2(30, 6), Vector2(36, 6), Vector2(44, 31), Vector2(52, 27)]
	for index in range(rock_cells.size()):
		_add_pixel_detail_prop("RockGarden_%02d" % index, "rock_cluster", rock_cells[index])
	var mushroom_cells: Array[Vector2] = [Vector2(2, 32), Vector2(18, 32), Vector2(34, 33), Vector2(51, 30)]
	for index in range(mushroom_cells.size()):
		_add_pixel_detail_prop("Mushrooms_%02d" % index, "mushroom_cluster", mushroom_cells[index])
	_add_pixel_detail_prop("FallenLog_SouthWest", "fallen_log", Vector2(4, 32))
	_add_pixel_detail_prop("FallenLog_East", "fallen_log", Vector2(32, 32))
	_add_pixel_detail_prop("Stump_Garden", "stump", Vector2(16, 31))

	# A low fence frames the crop beds but leaves the north side and a southern gate open.
	for y in range(23, 28):
		_add_fence_detail("CropField_West_%d" % y, Vector2i(7, y), PI * 0.5)
		_add_fence_detail("CropField_East_%d" % y, Vector2i(15, y), PI * 0.5)
	for x in [8, 9, 10, 12, 13, 14]:
		_add_fence_detail("CropField_South_%d" % x, Vector2i(x, 28))


func _build_chicken_paddock() -> void:
	# The gate is intentionally left open on the south side; these are visual rails only.
	for x in range(16, 24):
		_add_fence_detail("ChickenPen_North_%d" % x, Vector2i(x, 8))
		if x != 19:
			_add_fence_detail("ChickenPen_South_%d" % x, Vector2i(x, 14))
	for y in range(9, 14):
		_add_fence_detail("ChickenPen_West_%d" % y, Vector2i(16, y), PI * 0.5)
		_add_fence_detail("ChickenPen_East_%d" % y, Vector2i(23, y), PI * 0.5)
	_add_pixel_detail_prop("ChickenFeedBasket", "produce_basket", Vector2(18, 13))
	_add_pixel_detail_prop("ChickenHay", "market_sack", Vector2(21, 13))


func _add_fence_detail(node_name: String, cell: Vector2i, angle: float = 0.0) -> void:
	var detail := Node2D.new()
	detail.name = node_name
	detail.set_script(PIXEL_DETAIL_SCRIPT)
	detail.set("detail_type", "fence_segment")
	detail.set("variant", posmod(cell.x + cell.y, 4))
	detail.position = (Vector2(cell) + Vector2(0.5, 0.5)) * TILE_SIZE
	detail.rotation = angle
	detail.z_index = int(detail.position.y)
	detail.add_to_group("world_decoration")
	props.add_child(detail)


func _build_decorative_tree_line() -> void:
	var positions: Array[Vector2] = [
		Vector2(2, 12), Vector2(4, 16), Vector2(2, 25), Vector2(17, 5),
		Vector2(24, 7), Vector2(31, 30), Vector2(39, 29), Vector2(54, 25),
		Vector2(44, 32), Vector2(47, 4)
	]
	for cell in positions:
		var tree_root := Node2D.new()
		tree_root.name = "DecorativeTree_%d_%d" % [int(cell.x), int(cell.y)]
		tree_root.position = (cell + Vector2(0.5, 0.5)) * TILE_SIZE + Vector2(0.0, 11.0)
		tree_root.z_index = roundi(tree_root.position.y)
		tree_root.add_to_group("world_decoration")
		var leaves := AnimatedSprite2D.new()
		leaves.name = "Leaves"
		leaves.set_script(REACTIVE_FOLIAGE_SCRIPT)
		leaves.sprite_frames = _make_frames(OAK_SHEET, Vector2i(32, 40), "sway", 4.2)
		leaves.animation = "sway"
		leaves.frame = rng.randi_range(0, leaves.sprite_frames.get_frame_count("sway") - 1)
		leaves.speed_scale = rng.randf_range(0.84, 1.12)
		leaves.position = Vector2.ZERO
		leaves.offset.y = -20.0
		tree_root.add_child(leaves)
		props.add_child(tree_root)
		leaves.play()
func _build_farmhand() -> void:
	var farmhand := Node2D.new()
	farmhand.name = "Farmhand_Tomas"
	farmhand.set_script(NPC_MOTION_SCRIPT)
	farmhand.set("patrol_distance", 12.0)
	farmhand.set("patrol_axis", Vector2.RIGHT)
	farmhand.set("walk_speed", 11.0)
	farmhand.position = Vector2(26.0 * TILE_SIZE + 8.0, 16.0 * TILE_SIZE + 16.0)
	farmhand.z_index = roundi(farmhand.position.y)
	farmhand.add_to_group("world_decoration")

	var sprite := AnimatedSprite2D.new()
	sprite.name = "AnimatedSprite2D"
	sprite.sprite_frames = FARMER_FRAMES
	sprite.animation = "walk_down"
	sprite.position = Vector2.ZERO
	sprite.offset.y = -12.0
	farmhand.add_child(sprite)

	var name_tag := Label.new()
	name_tag.name = "NameTag"
	name_tag.text = "Tomas"
	name_tag.position = Vector2(-15, -34)
	name_tag.add_theme_font_size_override("font_size", 8)
	name_tag.add_theme_color_override("font_color", Color(1.0, 0.91, 0.70))
	name_tag.add_theme_color_override("font_shadow_color", Color(0.12, 0.15, 0.10, 0.9))
	name_tag.add_theme_constant_override("shadow_offset_x", 1)
	name_tag.add_theme_constant_override("shadow_offset_y", 1)
	farmhand.add_child(name_tag)
	props.add_child(farmhand)
func _build_boundaries() -> void:
	_add_wall(Vector2(WORLD_WIDTH * TILE_SIZE * 0.5, -8), Vector2(WORLD_WIDTH * TILE_SIZE, 16))
	_add_wall(Vector2(WORLD_WIDTH * TILE_SIZE * 0.5, WORLD_HEIGHT * TILE_SIZE + 8), Vector2(WORLD_WIDTH * TILE_SIZE, 16))
	_add_wall(Vector2(-8, WORLD_HEIGHT * TILE_SIZE * 0.5), Vector2(16, WORLD_HEIGHT * TILE_SIZE))
	_add_wall(Vector2(WORLD_WIDTH * TILE_SIZE + 8, WORLD_HEIGHT * TILE_SIZE * 0.5), Vector2(16, WORLD_HEIGHT * TILE_SIZE))


func _add_wall(world_position: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = world_position
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
