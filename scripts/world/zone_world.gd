extends Node2D

## Seeded 72x48 connected destinations using the existing 16px Pixemith atlas.
## These are exploration spaces: each has landmarks, a route and a return gate.
## Resource gathering/fishing/mining are added as separate tested systems later.

const WORLD_WIDTH: int = 72
const WORLD_HEIGHT: int = 48
const TILE_SIZE: int = 16

const NATURE_TILESET: TileSet = preload("res://assets/tilesets/nature_tileset.tres")
const HOUSE_TEXTURE: Texture2D = preload("res://assets/buildings/house_red.png")
const SHOP_TEXTURE: Texture2D = preload("res://assets/buildings/shop.png")
const MAGE_FRAMES: SpriteFrames = preload("res://assets/characters/mage_frames.tres")
const OAK_SHEET: Texture2D = preload("res://assets/props/oak_tree_sheet.png")
const GRASS_SHEET: Texture2D = preload("res://assets/props/tall_grass_sheet.png")
const LANDMARK_SCRIPT: Script = preload("res://scripts/world/zone_landmark.gd")

var zone_id: String = "bluebell_village"
var world_seed: int = 20261205

var _rng := RandomNumberGenerator.new()
var _ground: TileMapLayer
var _props: Node2D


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
	# Stone market square, road running between the western and woodland gates.
	for y in range(18, 31):
		for x in range(25, 48):
			_ground.set_cell(Vector2i(x, y), 0, Vector2i(7, 0))
	_paint_path(0, 24, 71, 24, 3)
	_paint_path(36, 0, 36, 47, 2)
	_paint_path(36, 24, 52, 24, 2)

	_add_building("Cottage_West", HOUSE_TEXTURE, Vector2(15, 15))
	_add_building("Cottage_East", HOUSE_TEXTURE, Vector2(56, 15))
	_add_building("VillageShop", SHOP_TEXTURE, Vector2(50, 34))
	_add_building("Tavern", HOUSE_TEXTURE, Vector2(17, 34))
	_add_landmark("MarketStall", Vector2(29, 22), 0)
	_add_landmark("NoticeBoard", Vector2(41, 19), 1)
	_add_landmark("VillageWell", Vector2(36, 29), 2)
	_add_landmark("Bench", Vector2(25, 34), 3)
	_add_landmark("FlowerPlanter", Vector2(46, 31), 4)
	_add_npc("VillageResident", Vector2(34, 22), "Mabel's neighbour")
	_add_npc("MarketKeeper", Vector2(47, 22), "Market keeper")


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
	_add_landmark("ForestSign", Vector2(35, 20), 1)
	_add_landmark("ForestCamp", Vector2(16, 16), 2)
	_add_landmark("OldStump", Vector2(59, 32), 3)
	_add_landmark("MushroomRing", Vector2(24, 34), 4)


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
	_add_landmark("LakeSign", Vector2(23, 21), 1)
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
	_add_landmark("MineSign", Vector2(35, 19), 1)
	for index in range(18):
		var cell := Vector2i(_rng.randi_range(5, 66), _rng.randi_range(3, 44))
		if abs(cell.x - 35) < 4 or cell.y > 40:
			continue
		_add_rock(cell)


func _add_building(node_name: String, texture: Texture2D, cell: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = texture
	sprite.position = (cell + Vector2(0.5, 0.5)) * TILE_SIZE
	sprite.z_index = int(sprite.position.y)
	_props.add_child(sprite)


func _add_npc(node_name: String, cell: Vector2, label_text: String) -> void:
	var npc := Node2D.new()
	npc.name = node_name
	npc.position = (cell + Vector2(0.5, 0.5)) * TILE_SIZE
	npc.z_index = int(npc.position.y)
	var sprite := AnimatedSprite2D.new()
	sprite.name = "AnimatedSprite2D"
	sprite.sprite_frames = MAGE_FRAMES
	sprite.animation = "walk_down"
	sprite.frame = 0
	sprite.stop()
	npc.add_child(sprite)
	var label := Label.new()
	label.name = "NameTag"
	label.text = label_text
	label.position = Vector2(-27, -28)
	label.add_theme_font_size_override("font_size", 7)
	label.add_theme_color_override("font_color", Color("#f0dfb6"))
	npc.add_child(label)
	_props.add_child(npc)


func _add_tree(cell: Vector2i) -> void:
	var tree := AnimatedSprite2D.new()
	tree.name = "Oak_%d_%d" % [cell.x, cell.y]
	tree.sprite_frames = _make_frames(OAK_SHEET, Vector2i(32, 40), "sway", 4.2)
	tree.animation = "sway"
	tree.frame = _rng.randi_range(0, tree.sprite_frames.get_frame_count("sway") - 1)
	tree.speed_scale = _rng.randf_range(0.84, 1.1)
	tree.position = (Vector2(cell) + Vector2(0.5, 0.5)) * TILE_SIZE + Vector2(0, -6)
	tree.z_index = int(tree.position.y)
	_props.add_child(tree)
	tree.play()


func _add_grass(cell: Vector2i) -> void:
	var grass := AnimatedSprite2D.new()
	grass.name = "Grass_%d_%d" % [cell.x, cell.y]
	grass.sprite_frames = _make_frames(GRASS_SHEET, Vector2i(16, 16), "sway", 4.5)
	grass.animation = "sway"
	grass.frame = _rng.randi_range(0, grass.sprite_frames.get_frame_count("sway") - 1)
	grass.position = (Vector2(cell) + Vector2(0.5, 0.5)) * TILE_SIZE
	grass.z_index = int(grass.position.y)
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
