extends Node2D

## Developer-only isometric farm composition preview.
## This scene is intentionally separate from the live game world.

const GRID_ORIGIN: Vector2 = Vector2(256.0, 32.0)
const MAP_COLUMNS: int = 12
const MAP_ROWS: int = 7
const TILE_SIZE: Vector2 = Vector2(64.0, 32.0)
const GROUND_ATLAS: Texture2D = preload("res://assets/third_party/screaming_brain_isometric/terrain1_flat_64x32.png")

const WATER_ATLAS: Texture2D = preload("res://assets/third_party/screaming_brain_isometric/river_water_64x32.png")
const FOREST_SKY: Texture2D = preload("res://assets/third_party/spritepilot_backgrounds/forest_sky.png")
const FOREST_FAR: Texture2D = preload("res://assets/third_party/spritepilot_backgrounds/forest_far.png")
const FOREST_MIDDLE: Texture2D = preload("res://assets/third_party/spritepilot_backgrounds/forest_middle.png")
const WATER_STRIP: Texture2D = preload("res://assets/third_party/spritepilot_environment/water_32px_strip8.png")
const TALL_GRASS_STRIP: Texture2D = preload("res://assets/third_party/spritepilot_environment/tall_grass_32px_strip12.png")
const WALL_SE_PLAIN: Texture2D = preload("res://assets/third_party/screaming_brain_isometric/wall_se_plain.png")
const WALL_SW_PLAIN: Texture2D = preload("res://assets/third_party/screaming_brain_isometric/wall_sw_plain.png")
const WALL_SE_WINDOW: Texture2D = preload("res://assets/third_party/screaming_brain_isometric/wall_se_window.png")
const THATCHED_ROOF: Texture2D = preload("res://assets/third_party/screaming_brain_isometric/thatched_roof_144x92.png")
const WOOD_CRATE: Texture2D = preload("res://assets/third_party/screaming_brain_isometric/wood_crate_64x64.png")

const WATER_TILE_CELLS: Array[Vector2i] = [
    Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1),
    Vector2i(3, 1), Vector2i(4, 1), Vector2i(4, 2),
    Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2),
    Vector2i(7, 3), Vector2i(8, 3), Vector2i(8, 4),
    Vector2i(8, 5), Vector2i(9, 5), Vector2i(9, 6)
]

const PATH_TILE_CELLS: Array[Vector2i] = [
    Vector2i(1, 6), Vector2i(2, 6), Vector2i(2, 5),
    Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5),
    Vector2i(5, 4), Vector2i(6, 4), Vector2i(7, 4),
    Vector2i(8, 4), Vector2i(9, 4), Vector2i(10, 4)
]

const STREAM_CELLS: Array[Vector2i] = [
    Vector2i(0, 1),
    Vector2i(2, 1),
    Vector2i(4, 2),
    Vector2i(6, 2),
    Vector2i(7, 3),
    Vector2i(8, 4),
    Vector2i(8, 5),
    Vector2i(9, 6)
]

const PATH_CELLS: Array[Vector2i] = [
    Vector2i(1, 6),
    Vector2i(2, 5),
    Vector2i(3, 5),
    Vector2i(4, 5),
    Vector2i(5, 4),
    Vector2i(6, 4),
    Vector2i(7, 4),
    Vector2i(8, 4),
    Vector2i(9, 4),
    Vector2i(10, 4)
]

const GRASS_PATCH_CELLS: Array[Vector2i] = [
    Vector2i(2, 2), Vector2i(3, 2), Vector2i(2, 3),
    Vector2i(9, 1), Vector2i(10, 1), Vector2i(9, 2)
]

const SOFT_GRASS_CELLS: Array[Vector2i] = [
    Vector2i(4, 6), Vector2i(5, 6), Vector2i(10, 5), Vector2i(11, 5)
]

var _grid: IsoGrid2D = IsoGrid2D.new()
var _ground_source_id: int = 0

@onready var _backdrop: Node2D = $Backdrop
@onready var _ground: TileMapLayer = $Ground
@onready var _river: Node2D = $River
@onready var _path: Node2D = $Path
@onready var _props: Node2D = $Props


func _ready() -> void:
    y_sort_enabled = true
    _backdrop.y_sort_enabled = false
    _ground.y_sort_enabled = true
    _river.y_sort_enabled = false
    _path.y_sort_enabled = false
    _props.y_sort_enabled = true
    _river.z_index = 1
    _path.z_index = 2
    _props.z_index = 3
    _build_backdrop()
    _build_ground()
    _build_river()
    _build_path()
    _build_props()


func get_ground_tile_count() -> int:
    return _ground.get_used_cells().size()


func get_stream_point_count() -> int:
    return STREAM_CELLS.size()


func get_path_point_count() -> int:
    return PATH_CELLS.size()


func get_prop_count() -> int:
    return _props.get_child_count()


func _build_backdrop() -> void:
    _add_backdrop_sprite("ForestSky", FOREST_SKY, -3)
    _add_backdrop_sprite("ForestFar", FOREST_FAR, -2)
    _add_backdrop_sprite("ForestMiddle", FOREST_MIDDLE, -1)


func _add_backdrop_sprite(
    node_name: String,
    texture: Texture2D,
    layer_z_index: int
) -> Sprite2D:
    var sprite: Sprite2D = Sprite2D.new()
    sprite.name = node_name
    sprite.texture = texture
    sprite.centered = false
    sprite.position = Vector2.ZERO
    sprite.scale = Vector2(
        640.0 / float(texture.get_width()),
        360.0 / float(texture.get_height())
    )
    sprite.z_index = layer_z_index
    sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    _backdrop.add_child(sprite)
    return sprite


func _make_isometric_tile_set(texture: Texture2D) -> TileSet:
    var tile_set: TileSet = TileSet.new()
    tile_set.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
    tile_set.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
    tile_set.tile_size = Vector2i(64, 32)

    var atlas_source: TileSetAtlasSource = TileSetAtlasSource.new()
    atlas_source.texture = texture
    atlas_source.texture_region_size = Vector2i(64, 32)
    var atlas_columns: int = int(texture.get_width() / 64)
    var atlas_rows: int = int(texture.get_height() / 32)
    for atlas_y in range(atlas_rows):
        for atlas_x in range(atlas_columns):
            atlas_source.create_tile(Vector2i(atlas_x, atlas_y))

    var source_id: int = tile_set.add_source(atlas_source, 0)
    if source_id != 0:
        push_error("Isometric preview atlas source must use source ID 0.")
    return tile_set


func _build_ground() -> void:
    _ground.tile_set = _make_isometric_tile_set(GROUND_ATLAS)
    _ground.position = GRID_ORIGIN
    for y in range(MAP_ROWS):
        for x in range(MAP_COLUMNS):
            var cell: Vector2i = Vector2i(x, y)
            var tile_index: int = _ground_tile_index(cell)
            var atlas_coords: Vector2i = Vector2i(tile_index % 3, int(tile_index / 3))
            _ground.set_cell(cell, _ground_source_id, atlas_coords)


func _ground_tile_index(cell: Vector2i) -> int:
    if GRASS_PATCH_CELLS.has(cell):
        return 1
    if SOFT_GRASS_CELLS.has(cell):
        return 2
    return 0


func _build_river() -> void:
    var river_tiles: TileMapLayer = TileMapLayer.new()
    river_tiles.name = "RiverTiles"
    river_tiles.tile_set = _make_isometric_tile_set(WATER_ATLAS)
    river_tiles.position = GRID_ORIGIN
    river_tiles.y_sort_enabled = true
    for tile_index in range(WATER_TILE_CELLS.size()):
        var cell: Vector2i = WATER_TILE_CELLS[tile_index]
        var atlas_coords: Vector2i = Vector2i(0, tile_index % 2)
        river_tiles.set_cell(cell, 0, atlas_coords)
    _river.add_child(river_tiles)

    var shimmer: AnimatedSprite2D = _make_looping_sprite(
        "WaterShimmer", WATER_STRIP, Vector2i(32, 32), 8, 8.0
    )
    shimmer.position = GRID_ORIGIN + _grid.cell_to_local(Vector2i(7, 3))
    shimmer.scale = Vector2(0.65, 0.65)
    shimmer.z_index = 2
    _river.add_child(shimmer)


func _build_path() -> void:
    var path_tiles: TileMapLayer = TileMapLayer.new()
    path_tiles.name = "PathTiles"
    path_tiles.tile_set = _ground.tile_set
    path_tiles.position = GRID_ORIGIN
    path_tiles.y_sort_enabled = true
    for cell in PATH_TILE_CELLS:
        path_tiles.set_cell(cell, _ground_source_id, Vector2i(0, 5))
    _path.add_child(path_tiles)


func _build_props() -> void:
    _build_tree("NorthWestTree", Vector2i(1, 1), 0)
    _build_tree("NorthEastTree", Vector2i(10, 1), 1)
    _build_tree("SouthWestTree", Vector2i(1, 5), 2)
    _build_rock("StreamsideRock", Vector2i(10, 5))
    _build_farmhouse("Farmhouse", Vector2i(2, 3))
    _build_wood_crate(Vector2i(4, 4))
    _build_tall_grass("TallGrass01", Vector2i(4, 6))
    _build_tall_grass("TallGrass02", Vector2i(10, 1))
    _build_bridge()


func _build_tree(node_name: String, cell: Vector2i, variant: int) -> void:
    var tree: Node2D = Node2D.new()
    tree.name = node_name
    tree.position = GRID_ORIGIN + _grid.cell_to_local(cell)
    _props.add_child(tree)

    _add_polygon(
        tree,
        "Shadow",
        PackedVector2Array([
            Vector2(-18.0, 2.0), Vector2(0.0, -7.0),
            Vector2(19.0, 2.0), Vector2(0.0, 10.0)
        ]),
        Color(0.16, 0.23, 0.16, 0.42)
    )
    _add_polygon(
        tree,
        "Trunk",
        PackedVector2Array([
            Vector2(-4.0, -18.0), Vector2(4.0, -20.0),
            Vector2(5.0, 7.0), Vector2(-4.0, 8.0)
        ]),
        Color(0.34, 0.23, 0.16)
    )
    var crown_color: Color = Color(0.18, 0.34, 0.25)
    var light_color: Color = Color(0.34, 0.49, 0.30)
    if variant == 1:
        crown_color = Color(0.20, 0.36, 0.27)
        light_color = Color(0.42, 0.53, 0.34)
    elif variant == 2:
        crown_color = Color(0.22, 0.33, 0.24)
        light_color = Color(0.47, 0.54, 0.34)
    _add_polygon(
        tree,
        "CanopyOuter",
        PackedVector2Array([
            Vector2(-19.0, -25.0), Vector2(-15.0, -39.0),
            Vector2(-5.0, -49.0), Vector2(7.0, -47.0),
            Vector2(18.0, -36.0), Vector2(19.0, -23.0),
            Vector2(12.0, -13.0), Vector2(-9.0, -12.0)
        ]),
        crown_color
    )
    _add_polygon(
        tree,
        "CanopyLight",
        PackedVector2Array([
            Vector2(-10.0, -33.0), Vector2(-6.0, -43.0),
            Vector2(5.0, -42.0), Vector2(12.0, -33.0),
            Vector2(7.0, -25.0), Vector2(-5.0, -24.0)
        ]),
        light_color
    )
    _add_polygon(
        tree,
        "CanopyPixelHighlight",
        PackedVector2Array([
            Vector2(-7.0, -37.0), Vector2(-2.0, -41.0),
            Vector2(2.0, -38.0), Vector2(-2.0, -34.0)
        ]),
        Color(0.62, 0.67, 0.42)
    )


func _build_rock(node_name: String, cell: Vector2i) -> void:
    var rock: Node2D = Node2D.new()
    rock.name = node_name
    rock.position = GRID_ORIGIN + _grid.cell_to_local(cell)
    _props.add_child(rock)
    _add_polygon(
        rock,
        "Shadow",
        PackedVector2Array([
            Vector2(-19.0, 1.0), Vector2(0.0, -7.0),
            Vector2(18.0, 2.0), Vector2(0.0, 9.0)
        ]),
        Color(0.15, 0.21, 0.18, 0.38)
    )
    _add_polygon(
        rock,
        "Stone",
        PackedVector2Array([
            Vector2(-15.0, -7.0), Vector2(-10.0, -18.0),
            Vector2(2.0, -22.0), Vector2(15.0, -13.0),
            Vector2(17.0, -2.0), Vector2(7.0, 6.0),
            Vector2(-8.0, 5.0), Vector2(-17.0, -1.0)
        ]),
        Color(0.39, 0.46, 0.42)
    )
    _add_polygon(
        rock,
        "StoneHighlight",
        PackedVector2Array([
            Vector2(-9.0, -10.0), Vector2(-5.0, -17.0),
            Vector2(2.0, -18.0), Vector2(7.0, -12.0),
            Vector2(0.0, -8.0)
        ]),
        Color(0.57, 0.62, 0.52)
    )


func _build_farmhouse(node_name: String, cell: Vector2i) -> void:
    var farmhouse: Node2D = Node2D.new()
    farmhouse.name = node_name
    farmhouse.position = GRID_ORIGIN + _grid.cell_to_local(cell) + Vector2(0.0, -16.0)
    farmhouse.y_sort_enabled = true
    _props.add_child(farmhouse)

    _add_wall_sprite("WallNorthWest", WALL_SE_PLAIN, Vector2(-32.0, -16.0), false, farmhouse)
    _add_wall_sprite("WallNorthEast", WALL_SW_PLAIN, Vector2(32.0, -16.0), true, farmhouse)
    _add_wall_sprite("WallSouthEast", WALL_SE_WINDOW, Vector2(32.0, 16.0), false, farmhouse)
    _add_wall_sprite("WallSouthWest", WALL_SW_PLAIN, Vector2(-32.0, 16.0), true, farmhouse)

    var roof: Sprite2D = Sprite2D.new()
    roof.name = "ThatchedRoof"
    roof.texture = THATCHED_ROOF
    roof.position = Vector2(0.0, -58.0)
    roof.z_index = 5
    roof.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    farmhouse.add_child(roof)


func _add_wall_sprite(
    node_name: String,
    texture: Texture2D,
    wall_position: Vector2,
    horizontal_flip: bool,
    parent: Node2D
) -> Sprite2D:
    var wall: Sprite2D = Sprite2D.new()
    wall.name = node_name
    wall.texture = texture
    wall.centered = false
    wall.offset = Vector2(-32.0, -79.0)
    wall.position = wall_position
    wall.flip_h = horizontal_flip
    wall.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    parent.add_child(wall)
    return wall


func _build_wood_crate(cell: Vector2i) -> void:
    var crate: Sprite2D = Sprite2D.new()
    crate.name = "WoodCrate"
    crate.texture = WOOD_CRATE
    crate.centered = false
    crate.offset = Vector2(-32.0, -63.0)
    crate.position = GRID_ORIGIN + _grid.cell_to_local(cell)
    crate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    _props.add_child(crate)


func _build_tall_grass(node_name: String, cell: Vector2i) -> void:
    var grass: AnimatedSprite2D = _make_looping_sprite(
        node_name, TALL_GRASS_STRIP, Vector2i(32, 32), 12, 10.0
    )
    grass.position = GRID_ORIGIN + _grid.cell_to_local(cell)
    grass.offset = Vector2(0.0, -16.0)
    _props.add_child(grass)


func _make_looping_sprite(
    node_name: String,
    strip: Texture2D,
    frame_size: Vector2i,
    frame_count: int,
    frames_per_second: float
) -> AnimatedSprite2D:
    var sprite_frames: SpriteFrames = SpriteFrames.new()
    sprite_frames.add_animation("loop")
    sprite_frames.set_animation_loop("loop", true)
    sprite_frames.set_animation_speed("loop", frames_per_second)
    for frame_index in range(frame_count):
        var atlas_frame: AtlasTexture = AtlasTexture.new()
        atlas_frame.atlas = strip
        atlas_frame.region = Rect2(
            Vector2(frame_index * frame_size.x, 0.0),
            Vector2(frame_size)
        )
        sprite_frames.add_frame("loop", atlas_frame)

    var animated_sprite: AnimatedSprite2D = AnimatedSprite2D.new()
    animated_sprite.name = node_name
    animated_sprite.sprite_frames = sprite_frames
    animated_sprite.animation = "loop"
    animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    animated_sprite.play("loop")
    return animated_sprite


func _build_bridge() -> void:
    var bridge: Node2D = Node2D.new()
    bridge.name = "Bridge"
    bridge.position = GRID_ORIGIN + _grid.cell_to_local(Vector2i(8, 4))
    _props.add_child(bridge)

    var axis: Vector2 = Vector2(2.0, 1.0).normalized()
    var across: Vector2 = Vector2(-1.0, 2.0).normalized()
    var deck_points: PackedVector2Array = PackedVector2Array([
        axis * 27.0 + across * 13.0,
        -axis * 27.0 + across * 13.0,
        -axis * 27.0 - across * 13.0,
        axis * 27.0 - across * 13.0
    ])
    _add_polygon(bridge, "DeckShadow", deck_points, Color(0.17, 0.20, 0.17, 0.45))
    _add_polygon(
        bridge,
        "WoodDeck",
        PackedVector2Array([
            axis * 24.0 + across * 10.0,
            -axis * 24.0 + across * 10.0,
            -axis * 24.0 - across * 10.0,
            axis * 24.0 - across * 10.0
        ]),
        Color(0.45, 0.32, 0.22)
    )
    for plank_index in range(-1, 2):
        var plank_offset: Vector2 = axis * float(plank_index) * 11.0
        var plank_points: PackedVector2Array = PackedVector2Array([
            plank_offset - across * 8.0,
            plank_offset + across * 8.0
        ])
        bridge.add_child(_make_line(
            "Plank_%d" % (plank_index + 1),
            plank_points,
            2.0,
            Color(0.72, 0.55, 0.36)
        ))


func _cells_to_points(cells: Array[Vector2i]) -> PackedVector2Array:
    var points: PackedVector2Array = PackedVector2Array()
    for cell in cells:
        points.append(GRID_ORIGIN + _grid.cell_to_local(cell))
    return points


func _make_line(
    node_name: String,
    points: PackedVector2Array,
    line_width: float,
    tint: Color
) -> Line2D:
    var line: Line2D = Line2D.new()
    line.name = node_name
    line.points = points
    line.width = line_width
    line.default_color = tint
    line.joint_mode = Line2D.LINE_JOINT_ROUND
    line.begin_cap_mode = Line2D.LINE_CAP_ROUND
    line.end_cap_mode = Line2D.LINE_CAP_ROUND
    line.antialiased = false
    return line


func _add_polygon(
    parent: Node2D,
    node_name: String,
    vertices: PackedVector2Array,
    tint: Color
) -> Polygon2D:
    var polygon: Polygon2D = Polygon2D.new()
    polygon.name = node_name
    polygon.polygon = vertices
    polygon.color = tint
    parent.add_child(polygon)
    return polygon
