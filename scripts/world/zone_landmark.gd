extends Node2D

## Original small pixel landmarks that help each destination feel distinct.
## Props stay decorative until their matching gameplay systems are implemented.

@export_range(0, 10, 1) var landmark_kind: int = 0
@export_range(0, 3, 1) var variant_index: int = 0


func _draw() -> void:
	match landmark_kind:
		0:
			_draw_market_stall()
		1:
			_draw_notice_sign()
		2:
			_draw_well()
		3:
			_draw_bench()
		4:
			_draw_plant()
		5:
			_draw_dock()
		6:
			_draw_boat()
		7:
			_draw_cave()
		8:
			_draw_cart()
		9:
			_draw_crates()
		10:
			_draw_rock()


func _draw_market_stall() -> void:
	draw_rect(Rect2(Vector2(-12, 3), Vector2(24, 3)), Color("#65432f"))
	draw_rect(Rect2(Vector2(-10, -4), Vector2(2, 7)), Color("#80563a"))
	draw_rect(Rect2(Vector2(8, -4), Vector2(2, 7)), Color("#80563a"))
	draw_rect(Rect2(Vector2(-13, -9), Vector2(26, 6)), Color("#9d5244"))
	draw_rect(Rect2(Vector2(-13, -9), Vector2(6, 6)), Color("#dec18a"))
	draw_rect(Rect2(Vector2(-1, -9), Vector2(6, 6)), Color("#dec18a"))
	draw_rect(Rect2(Vector2(-12, -11), Vector2(24, 2)), Color("#e1c795"))
	draw_rect(Rect2(Vector2(-9, 4), Vector2(18, 5)), Color("#8a603d"))


func _draw_notice_sign() -> void:
	draw_rect(Rect2(Vector2(-2, -2), Vector2(4, 16)), Color("#66452f"))
	draw_rect(Rect2(Vector2(-9, -11), Vector2(18, 12)), Color("#825737"))
	draw_rect(Rect2(Vector2(-7, -9), Vector2(14, 8)), Color("#e0c28b"))
	draw_rect(Rect2(Vector2(-5, -7), Vector2(10, 1)), Color("#8d6440"))
	draw_rect(Rect2(Vector2(-5, -3), Vector2(7, 1)), Color("#a27a4c"))
	draw_rect(Rect2(Vector2(-1, 0), Vector2(2, 2)), Color("#e9d6a8"))


func _draw_well() -> void:
	draw_rect(Rect2(Vector2(-10, -2), Vector2(20, 10)), Color("#75604b"))
	draw_rect(Rect2(Vector2(-8, 0), Vector2(16, 6)), Color("#586f77"))
	draw_rect(Rect2(Vector2(-12, -5), Vector2(24, 4)), Color("#a58c66"))
	draw_rect(Rect2(Vector2(-7, -14), Vector2(3, 10)), Color("#704b33"))
	draw_rect(Rect2(Vector2(4, -14), Vector2(3, 10)), Color("#704b33"))
	draw_rect(Rect2(Vector2(-9, -16), Vector2(18, 3)), Color("#7c5134"))


func _draw_bench() -> void:
	draw_rect(Rect2(Vector2(-12, -4), Vector2(24, 5)), Color("#a36e42"))
	draw_rect(Rect2(Vector2(-10, -8), Vector2(20, 3)), Color("#c18a50"))
	draw_rect(Rect2(Vector2(-9, 1), Vector2(3, 7)), Color("#694731"))
	draw_rect(Rect2(Vector2(6, 1), Vector2(3, 7)), Color("#694731"))


func _draw_plant() -> void:
	draw_rect(Rect2(Vector2(-6, 3), Vector2(12, 5)), Color("#a05d42"))
	draw_rect(Rect2(Vector2(-7, 2), Vector2(14, 2)), Color("#cf9563"))
	draw_rect(Rect2(Vector2(-1, -7), Vector2(2, 11)), Color("#587b45"))
	draw_rect(Rect2(Vector2(-7, -5), Vector2(7, 3)), Color("#79964d"))
	draw_rect(Rect2(Vector2(1, -9), Vector2(7, 3)), Color("#8ca45a"))
	draw_rect(Rect2(Vector2(-2, -10), Vector2(4, 3)), Color("#b4bd71"))


func _draw_dock() -> void:
	draw_rect(Rect2(Vector2(-19, -7), Vector2(38, 14)), Color("#7d5538"))
	for x in range(-17, 18, 6):
		draw_rect(Rect2(Vector2(x, -6), Vector2(2, 12)), Color("#b07b4d"))
	draw_rect(Rect2(Vector2(-22, -8), Vector2(44, 2)), Color("#d1a36c"))
	draw_rect(Rect2(Vector2(-22, 6), Vector2(44, 2)), Color("#d1a36c"))


func _draw_boat() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12, -4), Vector2(12, -4), Vector2(7, 5), Vector2(-7, 5)
	]), Color("#8b5536"))
	draw_rect(Rect2(Vector2(-2, -12), Vector2(2, 10)), Color("#61422f"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, -11), Vector2(9, -5), Vector2(0, -3)
	]), Color("#e1c894"))


func _draw_cave() -> void:
	draw_rect(Rect2(Vector2(-19, -14), Vector2(38, 27)), Color("#78604d"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-16, 11), Vector2(-13, -4), Vector2(-5, -15),
		Vector2(7, -15), Vector2(15, -4), Vector2(18, 11)
	]), Color("#554338"))
	draw_rect(Rect2(Vector2(-9, 2), Vector2(18, 9)), Color("#292d2d"))
	draw_rect(Rect2(Vector2(-5, -4), Vector2(10, 4)), Color("#363b38"))
	draw_rect(Rect2(Vector2(-17, 11), Vector2(34, 3)), Color("#91745a"))


func _draw_cart() -> void:
	draw_rect(Rect2(Vector2(-10, -6), Vector2(20, 11)), Color("#8b5b39"))
	draw_rect(Rect2(Vector2(-8, -9), Vector2(16, 4)), Color("#c09158"))
	draw_rect(Rect2(Vector2(-8, 5), Vector2(4, 4)), Color("#4e4238"))
	draw_rect(Rect2(Vector2(5, 5), Vector2(4, 4)), Color("#4e4238"))
	draw_rect(Rect2(Vector2(-4, -4), Vector2(8, 5)), Color("#a16d43"))


func _draw_crates() -> void:
	var offset: int = variant_index % 2
	draw_rect(Rect2(Vector2(-10 + offset, -8), Vector2(16, 16)), Color("#9b6a42"))
	draw_rect(Rect2(Vector2(-8 + offset, -6), Vector2(12, 12)), Color("#c08b55"))
	draw_rect(Rect2(Vector2(-10 + offset, -1), Vector2(16, 2)), Color("#7d5237"))
	draw_rect(Rect2(Vector2(-3 + offset, -8), Vector2(2, 16)), Color("#7d5237"))


func _draw_rock() -> void:
	var shift: int = variant_index % 2
	draw_rect(Rect2(Vector2(-8 + shift, -5), Vector2(16, 10)), Color("#64645b"))
	draw_rect(Rect2(Vector2(-6 + shift, -8), Vector2(12, 3)), Color("#89887d"))
	draw_rect(Rect2(Vector2(-9 + shift, -1), Vector2(18, 5)), Color("#77776e"))
	draw_rect(Rect2(Vector2(-5 + shift, -3), Vector2(4, 2)), Color("#a2a094"))
	draw_rect(Rect2(Vector2(2 + shift, 3), Vector2(5, 2)), Color("#4e534f"))
