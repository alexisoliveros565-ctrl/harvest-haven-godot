extends Node2D

## Tiny pixel-art attention marker for the daily request board.
var _clock: float = 0.0
var _redraw_clock: float = 0.0

const OUTLINE := Color("#49362a")
const GOLD := Color("#e8bd68")
const LIGHT := Color("#f6dfa2")


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()


func _process(delta: float) -> void:
	_clock += delta
	_redraw_clock += delta
	if _redraw_clock >= 0.12:
		_redraw_clock = fposmod(_redraw_clock, 0.12)
		queue_redraw()


func _draw() -> void:
	var bob := int(round(sin(_clock * 3.1) * 1.0))
	draw_rect(Rect2(-6, -8 + bob, 12, 13), OUTLINE)
	draw_rect(Rect2(-5, -7 + bob, 10, 11), GOLD)
	draw_rect(Rect2(-3, -6 + bob, 5, 2), LIGHT)
	draw_rect(Rect2(-1, -3 + bob, 2, 5), OUTLINE)
	draw_rect(Rect2(-1, 3 + bob, 2, 2), OUTLINE)
	draw_rect(Rect2(-4, 6 + bob, 8, 2), Color(0.17, 0.20, 0.15, 0.35))
