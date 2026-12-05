extends Control

## Original 16x16 pixel icons for Harvest Haven's farm inventory.
## These are drawn at native pixel scale to keep the project's art crisp.

@export var item_id: String = "turnip_seed"
@export_range(1.0, 5.0, 0.5) var render_scale: float = 1.0

var _origin := Vector2.ZERO

const INK := Color("#493d30")
const CREAM := Color("#f2e4bd")
const LEAF := Color("#648d48")
const LEAF_LIGHT := Color("#a5bd61")
const LEAF_DARK := Color("#395b3d")
const WOOD := Color("#9c6840")
const WOOD_LIGHT := Color("#c28a55")
const WOOD_DARK := Color("#69452f")
const STONE := Color("#8d9a97")
const STONE_LIGHT := Color("#c2c9b7")
const STONE_DARK := Color("#596c6a")
const BLUE := Color("#557fb1")
const BLUE_DARK := Color("#385b83")
const BLUE_LIGHT := Color("#8db8d1")
const BERRY := Color("#526ba4")
const BERRY_LIGHT := Color("#94b5cf")
const PURPLE := Color("#7d6395")
const WHITE := Color("#fff1d4")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _draw() -> void:
	var drawn_size := Vector2(16.0, 16.0) * render_scale
	_origin = Vector2(floor((size.x - drawn_size.x) * 0.5), floor((size.y - drawn_size.y) * 0.5))
	match item_id:
		"turnip_seed":
			_draw_seed_sack()
		"turnip":
			_draw_turnip()
		"turnip_plant":
			_draw_turnip_plant()
		"wood":
			_draw_wood()
		"stone":
			_draw_stone()
		"blueberry":
			_draw_blueberry()
		"wild_herb":
			_draw_herb()
		"lake_fish":
			_draw_fish()
		_:
			_pixel(5, 5, 6, 6, STONE_DARK)
			_pixel(6, 4, 4, 1, STONE_LIGHT)


func _pixel(x: int, y: int, width: int, height: int, tint: Color) -> void:
	draw_rect(Rect2(_origin + Vector2(x, y) * render_scale, Vector2(width, height) * render_scale), tint)


func _draw_seed_sack() -> void:
	_pixel(5, 2, 6, 2, WOOD_DARK)
	_pixel(4, 4, 8, 9, WOOD)
	_pixel(5, 5, 6, 7, WOOD_LIGHT)
	_pixel(6, 6, 3, 2, CREAM)
	_pixel(10, 6, 1, 5, WOOD_DARK)
	_pixel(5, 12, 7, 2, WOOD_DARK)
	_pixel(7, 3, 2, 1, LEAF)


func _draw_turnip_plant() -> void:
	_pixel(1, 13, 14, 2, WOOD_DARK)
	_pixel(3, 12, 10, 1, WOOD)
	_pixel(7, 9, 2, 4, CREAM)
	_pixel(6, 11, 4, 2, Color("#e8d7b2"))
	_pixel(8, 3, 2, 7, LEAF_DARK)
	_pixel(3, 3, 6, 3, LEAF)
	_pixel(2, 2, 5, 2, LEAF_LIGHT)
	_pixel(4, 1, 3, 2, LEAF)
	_pixel(9, 2, 5, 3, LEAF)
	_pixel(11, 1, 3, 2, LEAF_LIGHT)
	_pixel(9, 5, 4, 2, LEAF_DARK)
	_pixel(5, 5, 4, 2, LEAF_LIGHT)
	_pixel(7, 7, 4, 2, CREAM)


func _draw_turnip() -> void:
	_pixel(6, 2, 2, 3, LEAF_DARK)
	_pixel(8, 1, 2, 4, LEAF)
	_pixel(9, 3, 3, 2, LEAF_LIGHT)
	_pixel(4, 5, 8, 2, CREAM)
	_pixel(3, 7, 10, 4, CREAM)
	_pixel(4, 11, 8, 2, Color("#dfb6a0"))
	_pixel(6, 13, 4, 1, Color("#c98b7d"))
	_pixel(7, 7, 2, 2, WHITE)
	_pixel(5, 8, 1, 2, Color("#e8d3ae"))


func _draw_wood() -> void:
	_pixel(2, 5, 11, 7, WOOD_DARK)
	_pixel(3, 4, 10, 7, WOOD)
	_pixel(4, 5, 8, 5, WOOD_LIGHT)
	_pixel(12, 5, 2, 7, WOOD_DARK)
	_pixel(12, 6, 1, 5, Color("#e1ad70"))
	_pixel(6, 6, 1, 3, WOOD_DARK)
	_pixel(7, 6, 1, 3, WOOD_LIGHT)
	_pixel(4, 11, 10, 2, WOOD_DARK)


func _draw_stone() -> void:
	_pixel(4, 7, 8, 6, STONE_DARK)
	_pixel(5, 5, 7, 7, STONE)
	_pixel(7, 4, 4, 2, STONE_LIGHT)
	_pixel(6, 6, 5, 2, STONE_LIGHT)
	_pixel(10, 8, 2, 3, STONE_DARK)
	_pixel(3, 10, 2, 2, STONE_DARK)


func _draw_blueberry() -> void:
	_pixel(6, 3, 3, 2, LEAF)
	_pixel(9, 4, 3, 2, LEAF_LIGHT)
	_pixel(4, 7, 5, 5, BERRY)
	_pixel(8, 6, 5, 6, BERRY)
	_pixel(6, 8, 6, 5, BLUE)
	_pixel(5, 8, 2, 2, BERRY_LIGHT)
	_pixel(10, 7, 2, 2, BERRY_LIGHT)


func _draw_herb() -> void:
	_pixel(7, 5, 2, 9, LEAF_DARK)
	_pixel(4, 5, 4, 2, LEAF)
	_pixel(3, 4, 3, 2, LEAF_LIGHT)
	_pixel(8, 7, 4, 2, LEAF)
	_pixel(10, 6, 3, 2, LEAF_LIGHT)
	_pixel(4, 9, 4, 2, LEAF)
	_pixel(2, 8, 3, 2, LEAF_LIGHT)
	_pixel(8, 11, 4, 2, LEAF_LIGHT)
	_pixel(5, 13, 7, 1, WOOD)


func _draw_fish() -> void:
	_pixel(2, 7, 3, 3, BLUE_DARK)
	_pixel(4, 5, 7, 7, BLUE)
	_pixel(6, 6, 5, 4, BLUE_LIGHT)
	_pixel(10, 7, 3, 4, BLUE)
	_pixel(12, 6, 2, 6, BLUE_DARK)
	_pixel(6, 4, 3, 2, BLUE_LIGHT)
	_pixel(6, 8, 1, 1, INK)
	_pixel(7, 8, 1, 1, WHITE)
	_pixel(5, 11, 4, 1, BLUE_DARK)
