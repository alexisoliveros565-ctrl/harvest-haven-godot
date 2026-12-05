extends Node2D

## Handmade 16px forage models in Harvest Haven's warm natural palette.
## Variants alter leaf clusters while preserving silhouette and readability.

@export_enum("blueberry_bush", "wild_herb_patch") var resource_kind: String = "blueberry_bush"
@export_range(0, 3, 1) var variant_index: int = 0

var _time: float = 0.0
var _tick: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	_tick += delta
	if _tick >= 0.12:
		_tick = fposmod(_tick, 0.12)
		queue_redraw()


func _draw() -> void:
	if resource_kind == "blueberry_bush":
		_draw_blueberry_bush()
	else:
		_draw_wild_herbs()


func _draw_blueberry_bush() -> void:
	var sway: int = int(round(sin(_time * 1.1 + float(variant_index)) * 1.0))
	draw_rect(Rect2(Vector2(-7, 5), Vector2(14, 3)), Color("#3e5639", 0.48))
	draw_rect(Rect2(Vector2(-5, 1), Vector2(10, 6)), Color("#35583a"))
	draw_rect(Rect2(Vector2(-7 + sway, -2), Vector2(6, 7)), Color("#527c43"))
	draw_rect(Rect2(Vector2(1 + sway, -3), Vector2(6, 8)), Color("#648d49"))
	draw_rect(Rect2(Vector2(-3 + sway, -5), Vector2(7, 6)), Color("#78a24e"))
	draw_rect(Rect2(Vector2(-5 + sway, -2), Vector2(3, 3)), Color("#94b75c"))
	draw_rect(Rect2(Vector2(3 + sway, -1), Vector2(3, 3)), Color("#8eae55"))
	var berry_shift: int = variant_index % 2
	draw_rect(Rect2(Vector2(-5, 3 + berry_shift), Vector2(2, 2)), Color("#425b93"))
	draw_rect(Rect2(Vector2(-4, 3 + berry_shift), Vector2(1, 1)), Color("#b2c9da"))
	draw_rect(Rect2(Vector2(1, 2), Vector2(2, 2)), Color("#546aa0"))
	draw_rect(Rect2(Vector2(2, 2), Vector2(1, 1)), Color("#c0d0dc"))
	draw_rect(Rect2(Vector2(4, 4 - berry_shift), Vector2(2, 2)), Color("#46598c"))
	draw_rect(Rect2(Vector2(5, 4 - berry_shift), Vector2(1, 1)), Color("#a8c0d4"))


func _draw_wild_herbs() -> void:
	var sway: int = int(round(sin(_time * 1.5 + float(variant_index) * 1.7)))
	draw_rect(Rect2(Vector2(-5, 6), Vector2(10, 2)), Color("#3d593b", 0.45))
	draw_rect(Rect2(Vector2(-1, -4), Vector2(1, 11)), Color("#527b45"))
	draw_rect(Rect2(Vector2(-5 + sway, 0), Vector2(5, 2)), Color("#6f9850"))
	draw_rect(Rect2(Vector2(-6 + sway, -1), Vector2(2, 2)), Color("#a0b966"))
	draw_rect(Rect2(Vector2(0, -2), Vector2(1, 9)), Color("#5f8748"))
	draw_rect(Rect2(Vector2(0, 1), Vector2(5, 2)), Color("#759c4f"))
	draw_rect(Rect2(Vector2(3, 0), Vector2(2, 2)), Color("#a7bf68"))
	draw_rect(Rect2(Vector2(-4, -5 - sway), Vector2(1, 7)), Color("#648d48"))
	draw_rect(Rect2(Vector2(-7, -4 - sway), Vector2(4, 2)), Color("#81a85a"))
	draw_rect(Rect2(Vector2(-6, -5 - sway), Vector2(2, 1)), Color("#b4c873"))
	draw_rect(Rect2(Vector2(2, -6 + sway), Vector2(1, 8)), Color("#557f45"))
	draw_rect(Rect2(Vector2(2, -5 + sway), Vector2(4, 2)), Color("#88ad58"))
	draw_rect(Rect2(Vector2(5, -6 + sway), Vector2(2, 1)), Color("#b7ca78"))
