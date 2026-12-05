extends Node2D

## Small hand-authored pixel props shared by the farm and Bluebell market.
@export var detail_type: String = "flower_cluster"
@export_range(0, 3, 1) var variant: int = 0

const OUTLINE := Color("#49372b")
const SHADOW := Color("#354a32")
const LEAF := Color("#547542")
const LEAF_LIGHT := Color("#789451")
const WOOD := Color("#805336")
const WOOD_LIGHT := Color("#b17a49")
const CREAM := Color("#ead5a0")
const RED := Color("#c36b50")
const GOLD := Color("#e3bd6e")
const BLUE := Color("#7c9da0")


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-8, 6, 16, 3), Color(0.18, 0.24, 0.16, 0.38))
	match detail_type:
		"flower_cluster":
			_draw_flowers()
		"mushroom_cluster":
			_draw_mushrooms()
		"rock_cluster":
			_draw_rocks()
		"fallen_log":
			_draw_log()
		"stump":
			_draw_stump()
		"produce_basket":
			_draw_produce_basket()
		"market_crate":
			_draw_market_crate()
		"market_flag":
			_draw_market_flag()
		"market_sack":
			_draw_sacks()
		"fence_segment":
			_draw_fence()


func _draw_flowers() -> void:
	var bloom: Color = [GOLD, Color("#d58a78"), Color("#e8d6ad"), BLUE][posmod(variant, 4)]
	for stem in [Vector2(-5, -1), Vector2(1, -5), Vector2(6, -1)]:
		draw_rect(Rect2(stem.x, stem.y + 3, 2, 7), LEAF)
	draw_rect(Rect2(-8, 3, 5, 2), LEAF_LIGHT)
	draw_rect(Rect2(2, 2, 6, 2), LEAF_LIGHT)
	for bloom_pos in [Vector2(-6, -3), Vector2(0, -8), Vector2(5, -4)]:
		draw_rect(Rect2(bloom_pos.x - 2, bloom_pos.y, 6, 3), bloom)
		draw_rect(Rect2(bloom_pos.x, bloom_pos.y - 2, 3, 6), bloom)
		draw_rect(Rect2(bloom_pos.x, bloom_pos.y, 2, 2), CREAM)


func _draw_mushrooms() -> void:
	for offset in [-5, 3]:
		draw_rect(Rect2(offset, 0, 4, 7), CREAM)
		draw_rect(Rect2(offset - 2, -3, 8, 4), RED if variant % 2 == 0 else Color("#c6a16a"))
		draw_rect(Rect2(offset - 1, -4, 5, 1), Color("#e6b89a"))
		draw_rect(Rect2(offset, 1, 1, 2), OUTLINE)
	draw_rect(Rect2(-8, 6, 6, 2), LEAF)
	draw_rect(Rect2(3, 6, 6, 2), LEAF_LIGHT)


func _draw_rocks() -> void:
	draw_rect(Rect2(-8, 1, 9, 7), OUTLINE)
	draw_rect(Rect2(-6, -1, 7, 7), Color("#858b7b"))
	draw_rect(Rect2(-5, 0, 4, 2), Color("#bdc0a7"))
	draw_rect(Rect2(0, 3, 8, 6), OUTLINE)
	draw_rect(Rect2(2, 1, 6, 6), Color("#777f76"))
	draw_rect(Rect2(3, 2, 3, 2), Color("#b1b6a1"))


func _draw_log() -> void:
	draw_rect(Rect2(-12, -2, 24, 10), OUTLINE)
	draw_rect(Rect2(-10, -1, 20, 7), WOOD)
	draw_rect(Rect2(-8, 0, 15, 2), WOOD_LIGHT)
	draw_rect(Rect2(-12, -1, 4, 8), Color("#d0a06d"))
	draw_rect(Rect2(-11, 1, 2, 3), WOOD)
	draw_rect(Rect2(8, -1, 4, 8), Color("#d0a06d"))
	draw_rect(Rect2(9, 1, 2, 3), WOOD)
	for mark_x in [-5, 1, 5]:
		draw_rect(Rect2(mark_x, 3, 3, 1), Color("#624431"))


func _draw_stump() -> void:
	draw_rect(Rect2(-7, -1, 14, 10), OUTLINE)
	draw_rect(Rect2(-5, -2, 10, 8), WOOD)
	draw_rect(Rect2(-5, -3, 10, 3), WOOD_LIGHT)
	draw_rect(Rect2(-3, -2, 6, 1), CREAM)
	draw_rect(Rect2(-2, 1, 4, 2), Color("#986643"))
	draw_rect(Rect2(-6, 6, 12, 2), Color("#60422f"))


func _draw_produce_basket() -> void:
	draw_rect(Rect2(-10, 0, 20, 9), OUTLINE)
	draw_rect(Rect2(-8, 1, 16, 6), WOOD_LIGHT)
	draw_rect(Rect2(-9, 0, 18, 2), CREAM)
	draw_rect(Rect2(-7, 3, 3, 3), RED)
	draw_rect(Rect2(-3, 1, 4, 5), GOLD)
	draw_rect(Rect2(2, 2, 4, 4), LEAF_LIGHT)
	draw_rect(Rect2(6, 3, 2, 2), RED)
	draw_rect(Rect2(-6, 7, 12, 1), WOOD)


func _draw_market_crate() -> void:
	draw_rect(Rect2(-9, -2, 18, 13), OUTLINE)
	draw_rect(Rect2(-7, 0, 14, 9), WOOD)
	draw_rect(Rect2(-8, 0, 16, 2), WOOD_LIGHT)
	draw_rect(Rect2(-8, 4, 16, 2), WOOD_LIGHT)
	draw_rect(Rect2(-8, 8, 16, 2), WOOD_LIGHT)
	draw_rect(Rect2(-2, 0, 2, 10), Color("#d0a06d"))
	draw_rect(Rect2(3, -5, 4, 4), LEAF_LIGHT)
	draw_rect(Rect2(-3, -4, 5, 4), RED)


func _draw_market_flag() -> void:
	draw_rect(Rect2(-1, -10, 2, 20), OUTLINE)
	draw_rect(Rect2(1, -9, 10, 7), RED if variant % 2 == 0 else BLUE)
	draw_rect(Rect2(1, -9, 8, 2), CREAM)
	draw_rect(Rect2(3, -6, 3, 2), GOLD)
	draw_rect(Rect2(-4, 9, 8, 2), WOOD)


func _draw_sacks() -> void:
	draw_rect(Rect2(-9, 1, 10, 8), OUTLINE)
	draw_rect(Rect2(-7, 0, 8, 7), Color("#c7b18a"))
	draw_rect(Rect2(0, -2, 10, 10), OUTLINE)
	draw_rect(Rect2(2, -1, 6, 8), Color("#a6a078"))
	draw_rect(Rect2(-6, 2, 4, 2), Color("#e1d1aa"))
	draw_rect(Rect2(3, 1, 4, 2), Color("#d1c18e"))


func _draw_fence() -> void:
	draw_rect(Rect2(-8, -1, 16, 3), OUTLINE)
	draw_rect(Rect2(-8, 0, 16, 1), WOOD_LIGHT)
	draw_rect(Rect2(-7, -7, 3, 15), OUTLINE)
	draw_rect(Rect2(4, -7, 3, 15), OUTLINE)
	draw_rect(Rect2(-6, -6, 1, 11), CREAM)
	draw_rect(Rect2(5, -6, 1, 11), WOOD_LIGHT)
