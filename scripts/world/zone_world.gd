extends Node2D

const REACTIVE_FOLIAGE_SCRIPT: Script = preload("res://scripts/world/reactive_foliage.gd")

## Seeded 72x48 connected destinations using the existing 16px Pixemith atlas.
## These are exploration spaces: each has landmarks, a route and a return gate.
## Resource gathering/fishing/mining are added as separate tested systems later.

const WORLD_WIDTH: int = 72
const WORLD_HEIGHT: int = 48
const TILE_SIZE: int = 16

const NATURE_TILESET: TileSet = preload("res://assets/tilesets/nature_tileset.tres")
const HOUSE_TEXTURE: Texture2D = preload("res://assets/buildings/house_red.png")
const HOUSE_BLUE_TEXTURE: Texture2D = preload("res://assets/buildings/house_blue.png")
const TAVERN_TEXTURE: Texture2D = preload("res://assets/buildings/tavern.png")
const BLACKSMITH_TEXTURE: Texture2D = preload("res://assets/buildings/blacksmith.png")
const BARREL_TEXTURE: Texture2D = preload("res://assets/village_props/barrel.png")
const BENCH_TEXTURE: Texture2D = preload("res://assets/village_props/bench.png")
const CART_TEXTURE: Texture2D = preload("res://assets/village_props/cart.png")
const CRATE_TEXTURE: Texture2D = preload("res://assets/village_props/crate.png")
const FLOWER_POT_TEXTURE: Texture2D = preload("res://assets/village_props/flower_pot.png")
const HAYSTACK_TEXTURE: Texture2D = preload("res://assets/village_props/haystack.png")
const MARKET_STALL_BLUE_TEXTURE: Texture2D = preload("res://assets/village_props/market_stall_blue.png")
const MARKET_STALL_RED_TEXTURE: Texture2D = preload("res://assets/village_props/market_stall_red.png")
const NOTICE_BOARD_TEXTURE: Texture2D = preload("res://assets/village_props/notice_board.png")
const SIGNPOST_TEXTURE: Texture2D = preload("res://assets/village_props/signpost.png")
const WELL_TEXTURE: Texture2D = preload("res://assets/village_props/well.png")
const WOODPILE_TEXTURE: Texture2D = preload("res://assets/village_props/woodpile.png")
const CHIMNEY_SMOKE_FRAMES: SpriteFrames = preload("res://assets/props/chimney_smoke_frames.tres")
const LAMP_POST_FRAMES: SpriteFrames = preload("res://assets/props/lamp_post_frames.tres")
const SHOP_TEXTURE: Texture2D = preload("res://assets/buildings/shop.png")
# Village NPC and cottage textures are generated at the project 16px pixel scale.
const OAK_SHEET: Texture2D = preload("res://assets/props/oak_tree_sheet.png")
const GRASS_SHEET: Texture2D = preload("res://assets/props/tall_grass_sheet.png")
const LANDMARK_SCRIPT: Script = preload("res://scripts/world/zone_landmark.gd")
const NPC_MOTION_SCRIPT: Script = preload("res://scripts/world/npc_motion.gd")
const ZONE_WATER_SCRIPT: Script = preload("res://scripts/world/zone_water.gd")
const RIVER_BRIDGE_SCRIPT: Script = preload("res://scripts/world/river_bridge.gd")

const ZONE_AMBIENCE_SCRIPT: Script = preload("res://scripts/world/zone_ambience.gd")
const BOARD_MARKER_SCRIPT: Script = preload("res://scripts/world/notice_board_marker.gd")

var zone_id: String = "bluebell_village"
var world_seed: int = 20261205

var _rng := RandomNumberGenerator.new()
var _ground: TileMapLayer
var _props: Node2D
var _lamp_posts: Array[AnimatedSprite2D] = []


func _ready() -> void:
	z_index = -2
	var seed_offset: int = _zone_seed_offset(zone_id)
	_rng.seed = abs(world_seed + seed_offset)
	_ground = TileMapLayer.new()
	_ground.name = "Ground"
	_ground.z_index = -20
	_ground.tile_set = NATURE_TILESET
	add_child(_ground)

	_props = Node2D.new()
	_props.name = "Props"
	_props.y_sort_enabled = true
	add_child(_props)

	_build_ground()
	match zone_id:
		"bluebell_village":
			_build_village()
		"whispering_woods":
			_build_woods()
		"bluebell_lake":
			_build_lake()
		"stonefall_mine":
			_build_mine()
		_:
			_build_village()
	_build_boundaries()
	_sync_lamp_posts()
	var water_animation := Node2D.new()
	water_animation.name = "ZoneWaterAnimation"
	water_animation.set_script(ZONE_WATER_SCRIPT)
	water_animation.set("zone_id", zone_id)
	water_animation.z_index = -18
	add_child(water_animation)
	var ambience := Node2D.new()
	ambience.name = "ZoneAmbience"
	ambience.set_script(ZONE_AMBIENCE_SCRIPT)
	ambience.set("zone_id", zone_id)
	ambience.set("world_seed", world_seed)
	add_child(ambience)
	var events := get_node_or_null("/root/EventBus")
	if events != null and not events.is_connected("time_changed", _on_time_changed):
		events.connect("time_changed", _on_time_changed)


func get_zone_name() -> String:
	match zone_id:
		"bluebell_village":
			return "Bluebell Village"
		"whispering_woods":
			return "Whispering Woods"
		"bluebell_lake":
			return "Bluebell Lake"
		"stonefall_mine":
			return "Stonefall Mine"
		_:
			return "Unknown Area"


func get_world_size_pixels() -> Vector2:
	return Vector2(WORLD_WIDTH * TILE_SIZE, WORLD_HEIGHT * TILE_SIZE)


func get_ground_cell_count() -> int:
	return _ground.get_used_cells().size() if _ground != null else 0


func _zone_seed_offset(value: String) -> int:
	match value:
		"bluebell_village":
			return 1009
		"whispering_woods":
			return 2017
		"bluebell_lake":
			return 3023
		"stonefall_mine":
			return 4027
		_:
			return 0


func _build_ground() -> void:
	for y in range(WORLD_HEIGHT):
		for x in range(WORLD_WIDTH):
			var variation := _rng.randi_range(0, 2)
			if _rng.randf() < 0.045:
				variation = 3
			_ground.set_cell(Vector2i(x, y), 0, Vector2i(variation, 0))


func _paint_path(x0: int, y0: int, x1: int, y1: int, width: int = 2) -> void:
	var cursor := Vector2i(x0, y0)
	var destination := Vector2i(x1, y1)
	while cursor.x != destination.x:
		_paint_path_stamp(cursor, width)
		cursor.x += 1 if destination.x > cursor.x else -1
	while cursor.y != destination.y:
		_paint_path_stamp(cursor, width)
		cursor.y += 1 if destination.y > cursor.y else -1
	_paint_path_stamp(destination, width)


func _paint_path_stamp(center: Vector2i, width: int) -> void:
	var half := int(floor(float(width) / 2.0))
	for y in range(-half, half + 1):
		for x in range(-half, half + 1):
			var cell := center + Vector2i(x, y)
			if cell.x >= 0 and cell.x < WORLD_WIDTH and cell.y >= 0 and cell.y < WORLD_HEIGHT:
				_ground.set_cell(cell, 0, Vector2i(5, 0))


func _paint_water(center: Vector2i, width: int, height: int) -> void:
	var left := center.x - int(width / 2)
	var top := center.y - int(height / 2)
	for y in range(top, top + height):
		for x in range(left, left + width):
			var edge := x == left or x == left + width - 1 or y == top or y == top + height - 1
			_ground.set_cell(Vector2i(x, y), 0, Vector2i(6, 0) if edge else Vector2i(0, 1))


func _build_village() -> void:
	_build_village_river()
	# A readable central square, with a main road and short home lanes.
	for y in range(18, 31):
		for x in range(25, 48):
			_ground.set_cell(Vector2i(x, y), 0, Vector2i(7, 0))
	_paint_path(0, 24, 71, 24, 3)
	_paint_path(36, 0, 36, 47, 2)
	_paint_path(36, 24, 52, 24, 2)

	# Six homes frame the village instead of leaving the outer lanes empty.
	_add_building("Cottage_NorthWest", _village_cottage_texture(0), Vector2(7, 13))
	_add_building("Cottage_West", HOUSE_TEXTURE, Vector2(15, 13))
	_add_building("Cottage_East", HOUSE_BLUE_TEXTURE, Vector2(57, 13))
	_add_building("Cottage_NorthEast", _village_cottage_texture(2), Vector2(65, 13))
	_add_building("Cottage_SouthWest", _village_cottage_texture(1), Vector2(7, 40))
	_add_building("Cottage_SouthEast", _village_cottage_texture(3), Vector2(65, 40))
	_add_building("VillageShop", SHOP_TEXTURE, Vector2(50, 35))
	_add_building("Tavern", TAVERN_TEXTURE, Vector2(15, 35))
	_add_building("Blacksmith", BLACKSMITH_TEXTURE, Vector2(57, 35))

	# Short lanes connect the houses to the main street without blocking the plaza.
	for home_x in [7, 15, 57, 65]:
		_paint_path(home_x, 15, home_x, 24, 2)
	_paint_path(7, 39, 15, 39, 2)
	_paint_path(57, 39, 65, 39, 2)

	# Market furniture, useful landmarks and small garden details.
	_add_sprite_prop("MarketStallRed", MARKET_STALL_RED_TEXTURE, Vector2(29, 22))
	_add_sprite_prop("MarketStallBlue", MARKET_STALL_BLUE_TEXTURE, Vector2(43, 22))
	_add_sprite_prop("NoticeBoard", NOTICE_BOARD_TEXTURE, Vector2(39, 18))
	var board_collision := StaticBody2D.new()
	board_collision.name = "NoticeBoardCollision"
	board_collision.position = Vector2(39.5 * TILE_SIZE, 18.5 * TILE_SIZE + 5)
	var board_shape := CollisionShape2D.new()
	var board_rect := RectangleShape2D.new()
	board_rect.size = Vector2(12, 8)
	board_shape.shape = board_rect
	board_collision.add_child(board_shape)
	_props.add_child(board_collision)
	var board_marker := Node2D.new()
	board_marker.name = "NoticeBoardMarker"
	board_marker.position = Vector2(39.5 * TILE_SIZE, 16.25 * TILE_SIZE)
	board_marker.z_index = 25
	board_marker.set_script(BOARD_MARKER_SCRIPT)
	_props.add_child(board_marker)
	_add_sprite_prop("VillageWell", WELL_TEXTURE, Vector2(36, 31))
	_add_sprite_prop("Bench", BENCH_TEXTURE, Vector2(24, 34))
	_add_sprite_prop("FlowerPot", FLOWER_POT_TEXTURE, Vector2(46, 30))
	_add_sprite_prop("MarketCart", CART_TEXTURE, Vector2(26, 27))
	_add_sprite_prop("Barrel", BARREL_TEXTURE, Vector2(49, 29))
	_add_sprite_prop("SupplyCrate", CRATE_TEXTURE, Vector2(50, 29))
	_add_sprite_prop("Haystack", HAYSTACK_TEXTURE, Vector2(22, 29))
	_add_sprite_prop("VillageSignpost", SIGNPOST_TEXTURE, Vector2(10, 23))
	_add_sprite_prop("SmithWoodpile", WOODPILE_TEXTURE, Vector2(60, 33))
	_add_sprite_prop("CottageGarden_West", FLOWER_POT_TEXTURE, Vector2(4, 17))
	_add_sprite_prop("CottageGarden_East", FLOWER_POT_TEXTURE, Vector2(68, 17))
	_add_sprite_prop("SouthGarden_West", FLOWER_POT_TEXTURE, Vector2(4, 42))
	_add_sprite_prop("SouthGarden_East", FLOWER_POT_TEXTURE, Vector2(68, 42))
	_add_lamp_post("MarketLamp_West", Vector2(24, 30))
	_add_lamp_post("MarketLamp_East", Vector2(48, 30))
	_add_lamp_post("TavernLamp", Vector2(15, 30))

	# Residents keep their stable node names for dialogue and interaction tests.
	_add_npc("VillageResident", Vector2(34, 22), "Mabel's neighbour")
	_add_npc("MarketKeeper", Vector2(47, 25), "Market keeper")
	_add_npc("Baker", Vector2(28, 31), "Village baker")
	_add_npc("Gardener", Vector2(20, 28), "Village gardener")
	_add_npc("Traveler", Vector2(57, 26), "Passing traveler")
	_add_npc("Innkeeper", Vector2(15, 39), "The innkeeper")
	_add_npc("Scholar", Vector2(43, 15), "Village scholar")
	_add_npc("Fisher", Vector2(61, 17), "River fisher")


func _build_village_river() -> void:
	# A broad river separates the northern greenbank from the market.
	# The main north-south road is kept open as a wooden bridge.
	for x in range(4, 68):
		_ground.set_cell(Vector2i(x, 6), 0, Vector2i(6, 0))
		_ground.set_cell(Vector2i(x, 11), 0, Vector2i(6, 0))
		for y in range(7, 11):
			if x >= 34 and x <= 38:
				_ground.set_cell(Vector2i(x, y), 0, Vector2i(5, 0))
			else:
				var water_tile := Vector2i(0, 1) if (x + y) % 3 != 0 else Vector2i(1, 1)
				_ground.set_cell(Vector2i(x, y), 0, water_tile)

	# Water collision is split around the bridge, so the bridge is the only crossing.
	_add_water_collision(Vector2(19.0 * TILE_SIZE, 9.0 * TILE_SIZE), Vector2(30.0 * TILE_SIZE, 4.0 * TILE_SIZE))
	_add_water_collision(Vector2(53.5 * TILE_SIZE, 9.0 * TILE_SIZE), Vector2(29.0 * TILE_SIZE, 4.0 * TILE_SIZE))

	var bridge := Node2D.new()
	bridge.name = "Willowbridge"
	bridge.position = Vector2(36.5 * TILE_SIZE, 9.0 * TILE_SIZE)
	bridge.z_index = -8
	bridge.set_script(RIVER_BRIDGE_SCRIPT)
	add_child(bridge)

	# Greenbank and south-bank details make the river feel connected to the village.
	_add_tree(Vector2i(9, 4))
	_add_tree(Vector2i(22, 4))
	_add_tree(Vector2i(51, 4))
	_add_sprite_prop("NorthBankBarrel", BARREL_TEXTURE, Vector2(11, 12))
	_add_sprite_prop("NorthBankCrate", CRATE_TEXTURE, Vector2(13, 12))
	_add_sprite_prop("RiverbankFlowers", FLOWER_POT_TEXTURE, Vector2(60, 12))


func _add_water_collision(center: Vector2, dimensions: Vector2) -> void:
	var body := StaticBody2D.new()
	body.name = "RiverCollision_%d" % roundi(center.x)
	body.position = center
	body.collision_layer = 1
	body.collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _build_woods() -> void:
	# A shaded green corridor with two clear exits and a pond clearing.
	_paint_path(0, 24, 71, 24, 2)
	_paint_path(35, 47, 35, 24, 2)
	_paint_path(35, 24, 35, 4, 2)
	_paint_water(Vector2i(52, 13), 13, 9)
	for index in range(42):
		var cell := Vector2i(_rng.randi_range(3, 68), _rng.randi_range(3, 44))
		if abs(cell.y - 24) < 4 or abs(cell.x - 35) < 4:
			continue
		if cell.x > 44 and cell.y < 20:
			continue
		_add_tree(cell)
	for index in range(12):
		var cell := Vector2i(_rng.randi_range(5, 66), _rng.randi_range(5, 43))
		if abs(cell.y - 24) > 3 and abs(cell.x - 35) > 3:
			_add_grass(cell)
	_add_sprite_prop("ForestSign", SIGNPOST_TEXTURE, Vector2(35, 20))
	_add_landmark("ForestCamp", Vector2(16, 16), 2)
	_add_landmark("OldStump", Vector2(59, 32), 3)
	_add_landmark("MushroomRing", Vector2(24, 34), 4)
	_add_lamp_post("ForestCampLamp", Vector2(18, 17))


func _build_lake() -> void:
	_paint_path(0, 24, 23, 24, 3)
	_paint_path(23, 24, 23, 36, 2)
	_paint_water(Vector2i(47, 24), 42, 31)
	# Sandy and grass shore edging gives the lake an irregular, readable silhouette.
	for x in range(27, 68):
		for y in range(8, 41):
			var dx: float = absf(float(x - 47)) / 21.0
			var dy: float = absf(float(y - 24)) / 16.0
			if dx * dx + dy * dy < 0.88 and dx * dx + dy * dy > 0.70:
				_ground.set_cell(Vector2i(x, y), 0, Vector2i(6, 0))
	_add_landmark("LakeDock", Vector2(29, 24), 5)
	_add_sprite_prop("LakeSign", SIGNPOST_TEXTURE, Vector2(23, 21))
	_add_landmark("ReedBed", Vector2(61, 18), 4)
	_add_landmark("RowBoat", Vector2(33, 20), 6)
	_add_tree(Vector2i(12, 12))
	_add_tree(Vector2i(14, 34))
	_add_tree(Vector2i(20, 9))
	_add_tree(Vector2i(65, 40))


func _build_mine() -> void:
	_paint_path(35, 0, 35, 47, 3)
	for y in range(2, 18):
		for x in range(9, 62):
			if (x + y) % 7 == 0:
				_ground.set_cell(Vector2i(x, y), 0, Vector2i(7, 0))
	_add_landmark("StonefallMouth", Vector2(35, 12), 7)
	_add_landmark("MineCart", Vector2(27, 21), 8)
	_add_landmark("WoodCrates", Vector2(43, 21), 9)
	_add_landmark("OrePile", Vector2(52, 15), 10)
	_add_sprite_prop("MineSign", SIGNPOST_TEXTURE, Vector2(35, 19))
	_add_lamp_post("MineEntranceLamp", Vector2(40, 15))
	for index in range(18):
		var cell := Vector2i(_rng.randi_range(5, 66), _rng.randi_range(3, 44))
		if abs(cell.x - 35) < 4 or cell.y > 40:
			continue
		_add_rock(cell)


func _pixel_rect(image: Image, origin: Vector2i, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(y, y + height):
		for px in range(x, x + width):
			var target := origin + Vector2i(px, py)
			if target.x >= 0 and target.x < image.get_width() and target.y >= 0 and target.y < image.get_height():
				image.set_pixel(target.x, target.y, color)


func _village_cottage_texture(variant_index: int) -> Texture2D:
	var image := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var roof_colors: Array[Color] = [Color("#8b4f45"), Color("#66564b"), Color("#52728a"), Color("#6c6959")]
	var roof_highlights: Array[Color] = [Color("#b86c54"), Color("#9a795c"), Color("#83a5b7"), Color("#969078")]
	var wall_colors: Array[Color] = [Color("#d4b982"), Color("#b6a27a"), Color("#c4b58b"), Color("#9b856b")]
	var wall_lights: Array[Color] = [Color("#ead6a8"), Color("#d6c39a"), Color("#e7d6ac"), Color("#c4ab82")]
	var roof: Color = roof_colors[posmod(variant_index, 4)]
	var roof_light: Color = roof_highlights[posmod(variant_index, 4)]
	var wall: Color = wall_colors[posmod(variant_index, 4)]
	var wall_light: Color = wall_lights[posmod(variant_index, 4)]
	var outline := Color("#302d32")
	var wood := Color("#74503d")
	var door := Color("#694936")
	var window := Color("#8ab6b1")
	_pixel_rect(image, Vector2i.ZERO, 5, 43, 38, 3, Color("#393b36"))
	_pixel_rect(image, Vector2i.ZERO, 8, 36, 32, 8, outline)
	_pixel_rect(image, Vector2i.ZERO, 9, 37, 30, 5, Color("#b8ad91"))
	_pixel_rect(image, Vector2i.ZERO, 10, 21, 28, 17, wall)
	_pixel_rect(image, Vector2i.ZERO, 11, 22, 26, 14, wall_light)
	_pixel_rect(image, Vector2i.ZERO, 10, 34, 28, 4, wall)
	if variant_index == 0:
		_pixel_rect(image, Vector2i.ZERO, 5, 18, 38, 5, roof)
		_pixel_rect(image, Vector2i.ZERO, 8, 15, 32, 5, roof)
		_pixel_rect(image, Vector2i.ZERO, 12, 12, 24, 5, roof)
		_pixel_rect(image, Vector2i.ZERO, 17, 9, 14, 5, roof)
	elif variant_index == 1:
		_pixel_rect(image, Vector2i.ZERO, 5, 13, 38, 11, roof)
		_pixel_rect(image, Vector2i.ZERO, 8, 10, 32, 4, roof)
		_pixel_rect(image, Vector2i.ZERO, 13, 7, 22, 4, roof)
	elif variant_index == 2:
		_pixel_rect(image, Vector2i.ZERO, 6, 16, 36, 8, roof)
		_pixel_rect(image, Vector2i.ZERO, 10, 12, 28, 6, roof)
		_pixel_rect(image, Vector2i.ZERO, 15, 8, 18, 6, roof)
		_pixel_rect(image, Vector2i.ZERO, 20, 8, 8, 7, roof_light)
	else:
		_pixel_rect(image, Vector2i.ZERO, 6, 14, 36, 10, roof)
		_pixel_rect(image, Vector2i.ZERO, 9, 11, 33, 4, roof)
	_pixel_rect(image, Vector2i.ZERO, 7, 18, 34, 2, roof_light)
	_pixel_rect(image, Vector2i.ZERO, 6, 22, 36, 2, outline)
	_pixel_rect(image, Vector2i.ZERO, 9, 21, 30, 2, outline)
	_pixel_rect(image, Vector2i.ZERO, 21, 28, 8, 10, outline)
	_pixel_rect(image, Vector2i.ZERO, 22, 29, 6, 9, door)
	_pixel_rect(image, Vector2i.ZERO, 26, 33, 1, 1, Color("#d9a955"))
	for wx in [13, 32]:
		_pixel_rect(image, Vector2i.ZERO, wx, 25, 6, 7, outline)
		_pixel_rect(image, Vector2i.ZERO, wx + 1, 26, 4, 5, window)
		_pixel_rect(image, Vector2i.ZERO, wx + 2, 26, 1, 5, Color("#c8d5c0"))
		_pixel_rect(image, Vector2i.ZERO, wx + 1, 28, 4, 1, outline)
	_pixel_rect(image, Vector2i.ZERO, 33, 5, 6, 10, outline)
	_pixel_rect(image, Vector2i.ZERO, 34, 6, 4, 8, wall)
	_pixel_rect(image, Vector2i.ZERO, 32, 5, 8, 2, outline)
	_pixel_rect(image, Vector2i.ZERO, 19, 38, 12, 2, wood)
	_pixel_rect(image, Vector2i.ZERO, 20, 40, 10, 2, Color("#996a48"))
	_pixel_rect(image, Vector2i.ZERO, 21, 42, 8, 1, outline)
	_pixel_rect(image, Vector2i.ZERO, 12, 32, 8, 2, wood)
	_pixel_rect(image, Vector2i.ZERO, 13, 31, 2, 1, Color("#71945a"))
	_pixel_rect(image, Vector2i.ZERO, 16, 30, 2, 2, Color("#c87c68"))
	if variant_index in [1, 3]:
		_pixel_rect(image, Vector2i.ZERO, 2, 30, 5, 2, wood)
		_pixel_rect(image, Vector2i.ZERO, 3, 32, 1, 7, outline)
		_pixel_rect(image, Vector2i.ZERO, 4, 31, 3, 1, Color("#d9a955"))
	return ImageTexture.create_from_image(image)


func _add_building(node_name: String, texture: Texture2D, cell: Vector2) -> void:
	var world_position := (cell + Vector2(0.5, 0.5)) * TILE_SIZE
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = texture
	var ground_anchor := world_position + Vector2(0.0, float(texture.get_height()) * 0.5)
	sprite.position = ground_anchor
	sprite.offset.y = -float(texture.get_height()) * 0.5
	sprite.z_index = roundi(ground_anchor.y)
	_props.add_child(sprite)

	var body := StaticBody2D.new()
	body.name = node_name + "Collision"
	body.position = world_position + Vector2(0, texture.get_height() * 0.31)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(maxf(26.0, float(texture.get_width()) * 0.62), 10.0)
	collision.shape = shape
	body.add_child(collision)
	_props.add_child(body)

	if node_name in ["Tavern", "Blacksmith", "Cottage_West", "Cottage_East", "Cottage_NorthWest", "Cottage_NorthEast", "Cottage_SouthWest", "Cottage_SouthEast"]:
		_add_chimney_smoke(node_name + "Smoke", world_position + Vector2(10, -float(texture.get_height()) * 0.35))
func _add_sprite_prop(node_name: String, texture: Texture2D, cell: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = texture
	var ground_anchor := (cell + Vector2(0.5, 0.5)) * TILE_SIZE + Vector2(0.0, float(texture.get_height()) * 0.5)
	sprite.position = ground_anchor
	sprite.offset.y = -float(texture.get_height()) * 0.5
	sprite.z_index = roundi(ground_anchor.y)
	_props.add_child(sprite)
func _add_chimney_smoke(node_name: String, world_position: Vector2) -> void:
	var smoke := AnimatedSprite2D.new()
	smoke.name = node_name
	smoke.sprite_frames = CHIMNEY_SMOKE_FRAMES
	smoke.animation = "smoke"
	smoke.position = world_position
	smoke.z_index = int(world_position.y) - 2
	smoke.speed_scale = 0.72
	_props.add_child(smoke)
	smoke.play()


func _add_lamp_post(node_name: String, cell: Vector2) -> void:
	var lamp := AnimatedSprite2D.new()
	lamp.name = node_name
	lamp.sprite_frames = LAMP_POST_FRAMES
	lamp.animation = "glow"
	lamp.position = (cell + Vector2(0.5, 0.5)) * TILE_SIZE
	lamp.z_index = int(lamp.position.y)
	_props.add_child(lamp)
	_lamp_posts.append(lamp)
	lamp.play()


func _sync_lamp_posts() -> void:
	var state := get_node_or_null("/root/GameState")
	var night := bool(state.call("is_night")) if state != null else false
	for lamp in _lamp_posts:
		if is_instance_valid(lamp):
			lamp.visible = night


func _on_time_changed(_minutes: int, _clock_text: String, _night: bool) -> void:
	_sync_lamp_posts()


func _draw_village_npc_frame(image: Image, origin: Vector2i, style_index: int, row: int, frame_index: int) -> void:
	var skin_colors: Array[Color] = [Color("#e2b38d"), Color("#dca77f"), Color("#edc29b"), Color("#d9aa84"), Color("#d5a17f"), Color("#e6b894"), Color("#d8a987"), Color("#d7a17d")]
	var hair_colors: Array[Color] = [Color("#b8b8a8"), Color("#73503d"), Color("#6a493a"), Color("#6f8b55"), Color("#463c3a"), Color("#985b42"), Color("#52728a"), Color("#423b38")]
	var coat_colors: Array[Color] = [Color("#775b83"), Color("#63845f"), Color("#e2d0ac"), Color("#6e8b58"), Color("#5f637c"), Color("#7e5160"), Color("#596e91"), Color("#507d80")]
	var trim_colors: Array[Color] = [Color("#d7b66f"), Color("#d5a95d"), Color("#a85f4c"), Color("#b8c36e"), Color("#c1a879"), Color("#e0c49a"), Color("#bba6ce"), Color("#8db8b5")]
	var skin: Color = skin_colors[style_index]
	var hair: Color = hair_colors[style_index]
	var coat: Color = coat_colors[style_index]
	var trim: Color = trim_colors[style_index]
	var outline := Color("#302d32")
	var boot := Color("#514039")
	var is_work: bool = row == 4
	var is_back: bool = row == 3
	var is_side: bool = row == 1 or row == 2
	var step: int = frame_index % 4
	_pixel_rect(image, origin, 4, 22, 8, 1, Color("#3d3b36", 0.8))
	# Head, neck and hair/hood silhouette.
	_pixel_rect(image, origin, 4, 2, 8, 9, outline)
	_pixel_rect(image, origin, 5, 3, 6, 7, skin)
	_pixel_rect(image, origin, 4, 2, 8, 3, hair)
	_pixel_rect(image, origin, 4, 4, 2, 5, hair)
	_pixel_rect(image, origin, 10, 4, 2, 5, hair)
	if style_index == 1:
		_pixel_rect(image, origin, 2, 2, 12, 2, outline)
		_pixel_rect(image, origin, 3, 1, 10, 2, Color("#c8a66a"))
	elif style_index == 2:
		_pixel_rect(image, origin, 5, 0, 6, 4, outline)
		_pixel_rect(image, origin, 6, 1, 4, 2, Color("#eee5d1"))
	elif style_index == 3:
		_pixel_rect(image, origin, 4, 1, 8, 3, outline)
		_pixel_rect(image, origin, 5, 1, 6, 2, Color("#78975c"))
	elif style_index in [4, 6]:
		_pixel_rect(image, origin, 3, 2, 10, 7, outline)
		_pixel_rect(image, origin, 4, 3, 8, 5, coat)
	elif style_index == 5:
		_pixel_rect(image, origin, 10, 0, 4, 4, outline)
		_pixel_rect(image, origin, 11, 1, 2, 2, Color("#b66e52"))
	elif style_index == 7:
		_pixel_rect(image, origin, 4, 1, 8, 3, outline)
		_pixel_rect(image, origin, 5, 1, 6, 2, Color("#5c8b91"))
	# Eyes only appear on the front and side views.
	if row == 0:
		_pixel_rect(image, origin, 6, 7, 1, 1, outline)
		_pixel_rect(image, origin, 9, 7, 1, 1, outline)
	elif is_side:
		var eye_x: int = 9 if row == 2 else 6
		_pixel_rect(image, origin, eye_x, 7, 1, 1, outline)
	# Body outline, shoulders, sleeves and clothing.
	_pixel_rect(image, origin, 3, 11, 10, 8, outline)
	_pixel_rect(image, origin, 4, 12, 8, 6, coat)
	_pixel_rect(image, origin, 2, 12, 2, 6, outline)
	_pixel_rect(image, origin, 12, 12, 2, 6, outline)
	_pixel_rect(image, origin, 2, 13, 1, 4, skin)
	_pixel_rect(image, origin, 13, 13, 1, 4, skin)
	_pixel_rect(image, origin, 4, 17, 8, 1, trim)
	_pixel_rect(image, origin, 7, 11, 2, 7, trim)
	if style_index in [2, 5]:
		_pixel_rect(image, origin, 5, 13, 6, 5, Color("#e8d9bd"))
		_pixel_rect(image, origin, 7, 13, 2, 5, trim)
	elif style_index == 6:
		_pixel_rect(image, origin, 4, 15, 8, 3, Color("#46556e"))
		_pixel_rect(image, origin, 5, 15, 6, 1, trim)
	# Work poses lift the arms; walking frames alternate feet.
	if is_work:
		_pixel_rect(image, origin, 1, 10, 3, 3, outline)
		_pixel_rect(image, origin, 2, 10, 2, 2, skin)
		_pixel_rect(image, origin, 12, 10, 3, 3, outline)
		_pixel_rect(image, origin, 12, 10, 2, 2, skin)
	else:
		_pixel_rect(image, origin, 2, 16, 2, 3, skin)
		_pixel_rect(image, origin, 12, 16, 2, 3, skin)
	# Personal props create readable silhouettes at the tiny sprite scale.
	if style_index == 0:
		_pixel_rect(image, origin, 1, 16, 1, 7, Color("#8f7654"))
	elif style_index == 1:
		_pixel_rect(image, origin, 12, 15, 3, 4, Color("#9a7049"))
		_pixel_rect(image, origin, 13, 16, 1, 2, trim)
	elif style_index == 3:
		_pixel_rect(image, origin, 12, 15, 3, 3, Color("#79965a"))
		_pixel_rect(image, origin, 13, 14, 1, 1, Color("#8cb66a"))
	elif style_index == 4:
		_pixel_rect(image, origin, 3, 12, 2, 6, Color("#927455"))
	elif style_index == 6:
		_pixel_rect(image, origin, 12, 14, 3, 4, Color("#5d6b8d"))
		_pixel_rect(image, origin, 13, 15, 1, 2, Color("#ead9b1"))
	elif style_index == 7:
		_pixel_rect(image, origin, 12, 15, 3, 4, Color("#477c86"))
		_pixel_rect(image, origin, 13, 14, 1, 1, Color("#8ab6b1"))
	# Feet change by a pixel each frame; the back pose hides facial details.
	var left_step: int = 0 if step in [0, 2] else 1
	var right_step: int = 1 if step in [0, 2] else 0
	_pixel_rect(image, origin, 5, 18 + left_step, 3, 4 - left_step, outline)
	_pixel_rect(image, origin, 5, 19 + left_step, 2, 3 - left_step, boot)
	_pixel_rect(image, origin, 8, 18 + right_step, 3, 4 - right_step, outline)
	_pixel_rect(image, origin, 9, 19 + right_step, 2, 3 - right_step, boot)
	if is_back:
		_pixel_rect(image, origin, 5, 3, 6, 5, hair)
		_pixel_rect(image, origin, 4, 7, 8, 2, hair)


func _make_village_npc_frames(style_index: int) -> SpriteFrames:
	var character_image := Image.create(64, 120, false, Image.FORMAT_RGBA8)
	character_image.fill(Color(0, 0, 0, 0))
	for row in range(5):
		for frame_index in range(4):
			_draw_village_npc_frame(character_image, Vector2i(frame_index * 16, row * 24), style_index, row, frame_index)
	var character_atlas := ImageTexture.create_from_image(character_image)
	var result := SpriteFrames.new()
	var animation_names: Array[String] = ["walk_down", "walk_left", "walk_right", "walk_up"]
	for row in range(animation_names.size()):
		var animation_name: String = animation_names[row]
		result.add_animation(animation_name)
		result.set_animation_speed(animation_name, 7.0)
		result.set_animation_loop(animation_name, true)
		for frame_index in range(4):
			var atlas_frame := AtlasTexture.new()
			atlas_frame.atlas = character_atlas
			atlas_frame.region = Rect2(Vector2(frame_index * 16, row * 24), Vector2(16, 24))
			result.add_frame(animation_name, atlas_frame)
	result.add_animation("work")
	result.set_animation_speed("work", 4.0)
	result.set_animation_loop("work", true)
	for frame_index in range(4):
		var work_frame := AtlasTexture.new()
		work_frame.atlas = character_atlas
		work_frame.region = Rect2(Vector2(frame_index * 16, 96), Vector2(16, 24))
		result.add_frame("work", work_frame)
	return result


func _add_npc(node_name: String, cell: Vector2, label_text: String) -> void:
	var npc := Node2D.new()
	npc.name = node_name
	npc.add_to_group("interactable_npc")
	npc.set_script(NPC_MOTION_SCRIPT)
	var patrol_distance: float = 6.0
	var patrol_axis := Vector2.RIGHT
	var work_cycle_enabled: bool = node_name in ["MarketKeeper", "Baker", "Gardener", "Innkeeper", "Scholar", "Fisher"]
	match node_name:
		"VillageResident":
			patrol_distance = 10.0
		"MarketKeeper":
			patrol_distance = 0.0
		"Baker":
			patrol_distance = 3.0
		"Gardener":
			patrol_distance = 4.0
			patrol_axis = Vector2.DOWN
		"Traveler":
			patrol_distance = 14.0
			work_cycle_enabled = false
		"Innkeeper":
			patrol_distance = 0.0
		"Scholar":
			patrol_distance = 3.0
			patrol_axis = Vector2.DOWN
		"Fisher":
			patrol_distance = 5.0
	npc.set("patrol_distance", patrol_distance)
	npc.set("patrol_axis", patrol_axis)
	npc.set("work_cycle_enabled", work_cycle_enabled)
	npc.set("work_interval", 4.2)
	npc.set("work_duration", 1.6)
	npc.set("walk_speed", 12.0)
	npc.position = (cell + Vector2(0.5, 0.5)) * TILE_SIZE + Vector2(0.0, 12.0)
	npc.z_index = roundi(npc.position.y)
	var sprite := AnimatedSprite2D.new()
	sprite.name = "AnimatedSprite2D"
	sprite.sprite_frames = _make_village_npc_frames(_npc_style_index(node_name))
	sprite.animation = "walk_down"
	sprite.frame = 0
	sprite.stop()
	sprite.offset.y = -12.0
	npc.add_child(sprite)
	var label := Label.new()
	label.name = "NameTag"
	label.text = label_text
	label.position = Vector2(-27, -40)
	label.add_theme_font_size_override("font_size", 7)
	label.add_theme_color_override("font_color", Color("#f0dfb6"))
	npc.add_child(label)
	_props.add_child(npc)
func _npc_style_index(node_name: String) -> int:
	match node_name:
		"VillageResident":
			return 0
		"MarketKeeper":
			return 1
		"Baker":
			return 2
		"Gardener":
			return 3
		"Traveler":
			return 4
		"Innkeeper":
			return 5
		"Scholar":
			return 6
		"Fisher":
			return 7
		_:
			return 0


func _add_tree(cell: Vector2i) -> void:
	var tree := AnimatedSprite2D.new()
	tree.name = "Oak_%d_%d" % [cell.x, cell.y]
	tree.set_script(REACTIVE_FOLIAGE_SCRIPT)
	tree.sprite_frames = _make_frames(OAK_SHEET, Vector2i(32, 40), "sway", 4.2)
	tree.animation = "sway"
	tree.frame = _rng.randi_range(0, tree.sprite_frames.get_frame_count("sway") - 1)
	tree.speed_scale = _rng.randf_range(0.84, 1.1)
	tree.position = (Vector2(cell) + Vector2(0.5, 0.5)) * TILE_SIZE + Vector2(0.0, 14.0)
	tree.offset.y = -20.0
	tree.z_index = roundi(tree.position.y)
	_props.add_child(tree)
	tree.play()
func _add_grass(cell: Vector2i) -> void:
	var grass := AnimatedSprite2D.new()
	grass.name = "Grass_%d_%d" % [cell.x, cell.y]
	grass.set_script(REACTIVE_FOLIAGE_SCRIPT)
	grass.sprite_frames = _make_frames(GRASS_SHEET, Vector2i(16, 16), "sway", 4.5)
	grass.animation = "sway"
	grass.frame = _rng.randi_range(0, grass.sprite_frames.get_frame_count("sway") - 1)
	grass.position = (Vector2(cell) + Vector2(0.5, 0.5)) * TILE_SIZE + Vector2(0.0, 8.0)
	grass.offset.y = -8.0
	grass.z_index = roundi(grass.position.y)
	_props.add_child(grass)
	grass.play()
func _add_rock(cell: Vector2i) -> void:
	var rock := Node2D.new()
	rock.name = "Rock_%d_%d" % [cell.x, cell.y]
	rock.position = (Vector2(cell) + Vector2(0.5, 0.5)) * TILE_SIZE
	var shape := Node2D.new()
	shape.name = "RockPixels"
	shape.set_script(LANDMARK_SCRIPT)
	shape.set("landmark_kind", 10)
	shape.set("variant_index", posmod(cell.x + cell.y, 4))
	rock.add_child(shape)
	_props.add_child(rock)


func _add_landmark(node_name: String, cell: Vector2, kind: int) -> void:
	var landmark := Node2D.new()
	landmark.name = node_name
	landmark.position = (cell + Vector2(0.5, 0.5)) * TILE_SIZE
	landmark.z_index = int(landmark.position.y)
	var visual := Node2D.new()
	visual.name = "PixelArt"
	visual.set_script(LANDMARK_SCRIPT)
	visual.set("landmark_kind", kind)
	visual.set("variant_index", posmod(int(cell.x + cell.y), 4))
	landmark.add_child(visual)
	_props.add_child(landmark)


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


func _build_boundaries() -> void:
	_add_wall(Vector2(WORLD_WIDTH * TILE_SIZE * 0.5, -8), Vector2(WORLD_WIDTH * TILE_SIZE, 16))
	_add_wall(Vector2(WORLD_WIDTH * TILE_SIZE * 0.5, WORLD_HEIGHT * TILE_SIZE + 8), Vector2(WORLD_WIDTH * TILE_SIZE, 16))
	# Side walls leave a central road gate at y=24 for connected destinations.
	_add_wall(Vector2(-8, WORLD_HEIGHT * TILE_SIZE * 0.25), Vector2(16, WORLD_HEIGHT * TILE_SIZE * 0.5 - 40))
	_add_wall(Vector2(-8, WORLD_HEIGHT * TILE_SIZE * 0.75 + 20), Vector2(16, WORLD_HEIGHT * TILE_SIZE * 0.5 - 40))
	_add_wall(Vector2(WORLD_WIDTH * TILE_SIZE + 8, WORLD_HEIGHT * TILE_SIZE * 0.25), Vector2(16, WORLD_HEIGHT * TILE_SIZE * 0.5 - 40))
	_add_wall(Vector2(WORLD_WIDTH * TILE_SIZE + 8, WORLD_HEIGHT * TILE_SIZE * 0.75 + 20), Vector2(16, WORLD_HEIGHT * TILE_SIZE * 0.5 - 40))


func _add_wall(center: Vector2, dimensions: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = center
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
