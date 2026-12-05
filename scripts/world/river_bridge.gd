extends Node2D

## Compact wooden crossing for the new Bluebell Village river.

func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	# Drop shadow, wooden deck and pixel plank seams.
	draw_rect(Rect2(-29, -34, 58, 70), Color("#263d3a", 0.48))
	draw_rect(Rect2(-26, -34, 52, 68), Color("#59412f"))
	draw_rect(Rect2(-23, -32, 46, 64), Color("#9b7045"))
	for y in range(-28, 32, 8):
		draw_rect(Rect2(-23, y, 46, 2), Color("#69492f"))
		draw_rect(Rect2(-21, y + 3, 42, 1), Color("#c3935b"))
	for x in [-19, -8, 5, 17]:
		draw_rect(Rect2(x, -31, 2, 60), Color("#b17f4c", 0.78))
	# Strong side rails and short posts, all in the same warm wood palette.
	draw_rect(Rect2(-27, -33, 4, 66), Color("#5a402c"))
	draw_rect(Rect2(23, -33, 4, 66), Color("#5a402c"))
	for post_y in [-29, -5, 19, 29]:
		draw_rect(Rect2(-29, post_y, 7, 5), Color("#c49359"))
		draw_rect(Rect2(22, post_y, 7, 5), Color("#c49359"))
	draw_rect(Rect2(-16, -30, 32, 2), Color("#dec087"))
