extends Node2D

## Developer-only isometric farm composition preview.
## This scene is intentionally separate from the live game world.

const GRID_ORIGIN: Vector2 = Vector2(256.0, 32.0)
const MAP_COLUMNS: int = 12
const MAP_ROWS: int = 7
const TILE_SIZE: Vector2 = Vector2(64.0, 32.0)
const GROUND_ATLAS: Texture2D = preload("res://assets/third_party/screaming_brain_isometric/terrain1_flat_64x32.png")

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

@onready var _backdrop: Node2D = $Backdrop
@onready var _ground: TileMapLayer = $Ground
@onready var _river: Node2D = $River
@onready var _path: Node2D = $Path
@onready var _props: Node2D = $Props


func _ready() -> void:
    y_sort_enabled = true
    _backdrop.y_sort_enabled = true
    _ground.y_sort_enabled = true
    _river.y_sort_enabled = true
    _path.y_sort_enabled = true
    _props.y_sort_enabled = true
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
    _add_polygon(
        _backdrop,
        "Sky",
        PackedVector2Array([
            Vector2(0.0, 0.0), Vector2(640.0, 0.0),
            Vector2(640.0, 360.0), Vector2(0.0, 360.0)
        ]),
        Color(0.66, 0.77, 0.74)
    )
    _add_polygon(
        _backdrop,
        "FarMountainRidge",
        PackedVector2Array([
            Vector2(-24.0, 150.0), Vector2(42.0, 85.0),
            Vector2(104.0, 126.0), Vector2(186.0, 55.0),
            Vector2(260.0, 116.0), Vector2(343.0, 49.0),
            Vector2(426.0, 118.0), Vector2(520.0, 70.0),
            Vector2(664.0, 145.0), Vector2(664.0, 205.0),
            Vector2(-24.0, 205.0)
        ]),
        Color(0.47, 0.60, 0.56)
    )
    _add_polygon(
        _backdrop,
        "NearHillRidge",
        PackedVector2Array([
            Vector2(-20.0, 196.0), Vector2(58.0, 148.0),
            Vector2(148.0, 177.0), Vector2(245.0, 126.0),
            Vector2(340.0, 174.0), Vector2(436.0, 133.0),
            Vector2(540.0, 181.0), Vector2(660.0, 150.0),
            Vector2(660.0, 270.0), Vector2(-20.0, 270.0)
        ]),
        Color(0.55, 0.66, 0.53)
    )


func _build_ground() -> void:
    var tile_set: TileSet = TileSet.new()
    tile_set.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
    tile_set.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
    tile_set.tile_size = Vector2i(64, 32)

    var atlas_source: TileSetAtlasSource = TileSetAtlasSource.new()
    atlas_source.texture = GROUND_ATLAS
    atlas_source.texture_region_size = Vector2i(64, 32)
    for atlas_y in range(6):
        for atlas_x in range(3):
            atlas_source.create_tile(Vector2i(atlas_x, atlas_y))

    var source_id: int = tile_set.add_source(atlas_source, 0)
    if source_id < 0:
        push_error("Isometric preview could not register its ground atlas source.")
        return

    _ground.tile_set = tile_set
    _ground.position = GRID_ORIGIN
    for y in range(MAP_ROWS):
        for x in range(MAP_COLUMNS):
            var cell: Vector2i = Vector2i(x, y)
            var tile_index: int = _ground_tile_index(cell)
            var atlas_coords: Vector2i = Vector2i(tile_index % 3, int(tile_index / 3))
            _ground.set_cell(cell, source_id, atlas_coords)


func _ground_tile_index(cell: Vector2i) -> int:
    if GRASS_PATCH_CELLS.has(cell):
        return 1
    if SOFT_GRASS_CELLS.has(cell):
        return 2
    return 0


func _build_river() -> void:
    var stream_points: PackedVector2Array = _cells_to_points(STREAM_CELLS)
    _river.add_child(_make_line(
        "ShoreBank",
        stream_points,
        28.0,
        Color(0.43, 0.52, 0.39)
    ))
    _river.add_child(_make_line(
        "MutedWater",
        stream_points,
        18.0,
        Color(0.31, 0.48, 0.49)
    ))
    var glint_points: PackedVector2Array = PackedVector2Array([
        GRID_ORIGIN + _grid.cell_to_local(Vector2i(1, 1)),
        GRID_ORIGIN + _grid.cell_to_local(Vector2i(2, 1)),
        GRID_ORIGIN + _grid.cell_to_local(Vector2i(3, 1))
    ])
    _river.add_child(_make_line(
        "WaterGlint",
        glint_points,
        2.0,
        Color(0.67, 0.77, 0.68, 0.75)
    ))


func _build_path() -> void:
    var dirt_points: PackedVector2Array = _cells_to_points(PATH_CELLS)
    _path.add_child(_make_line(
        "DirtPathEdge",
        dirt_points,
        19.0,
        Color(0.36, 0.31, 0.23)
    ))
    _path.add_child(_make_line(
        "DirtPath",
        dirt_points,
        12.0,
        Color(0.64, 0.50, 0.34)
    ))
    _path.add_child(_make_line(
        "PathHighlight",
        dirt_points,
        2.0,
        Color(0.78, 0.67, 0.48, 0.72)
    ))


func _build_props() -> void:
    _build_tree("NorthWestTree", Vector2i(1, 1), 0)
    _build_tree("NorthEastTree", Vector2i(10, 1), 1)
    _build_tree("SouthWestTree", Vector2i(1, 5), 2)
    _build_rock("StreamsideRock", Vector2i(10, 5))
    _build_shed("FarmShed", Vector2i(2, 3))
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


func _build_shed(node_name: String, cell: Vector2i) -> void:
    var shed: Node2D = Node2D.new()
    shed.name = node_name
    shed.position = GRID_ORIGIN + _grid.cell_to_local(cell)
    _props.add_child(shed)
    _add_polygon(
        shed,
        "Shadow",
        PackedVector2Array([
            Vector2(-25.0, 3.0), Vector2(0.0, -10.0),
            Vector2(25.0, 3.0), Vector2(0.0, 15.0)
        ]),
        Color(0.12, 0.18, 0.14, 0.42)
    )
    _add_polygon(
        shed,
        "LeftWall",
        PackedVector2Array([
            Vector2(-19.0, -27.0), Vector2(0.0, -17.0),
            Vector2(0.0, 8.0), Vector2(-19.0, -2.0)
        ]),
        Color(0.55, 0.39, 0.27)
    )
    _add_polygon(
        shed,
        "RightWall",
        PackedVector2Array([
            Vector2(0.0, -17.0), Vector2(19.0, -27.0),
            Vector2(19.0, -2.0), Vector2(0.0, 8.0)
        ]),
        Color(0.43, 0.29, 0.21)
    )
    _add_polygon(
        shed,
        "Roof",
        PackedVector2Array([
            Vector2(-24.0, -27.0), Vector2(0.0, -45.0),
            Vector2(24.0, -27.0), Vector2(0.0, -10.0)
        ]),
        Color(0.38, 0.26, 0.22)
    )
    _add_polygon(
        shed,
        "RoofLight",
        PackedVector2Array([
            Vector2(-19.0, -28.0), Vector2(0.0, -42.0),
            Vector2(0.0, -35.0), Vector2(-12.0, -25.0)
        ]),
        Color(0.58, 0.39, 0.28)
    )
    _add_polygon(
        shed,
        "Door",
        PackedVector2Array([
            Vector2(-8.0, -1.0), Vector2(-2.0, 2.0),
            Vector2(-2.0, 8.0), Vector2(-8.0, 5.0)
        ]),
        Color(0.24, 0.19, 0.15)
    )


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
