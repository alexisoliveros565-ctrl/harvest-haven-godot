extends Node2D

const WATER_SHIMMER_SHADER: Shader = preload("res://shaders/pixel_water_shimmer.gdshader")

## Low-cost pixel water highlights for lakes and rivers.
## Draws a small number of crisp, moving bands at 20 Hz.

@export var zone_id: String = "bluebell_village"

var _clock: float = 0.0
var _redraw_clock: float = 0.0
var _ripple_count: int = 0


func _ready() -> void:
	_ripple_count = 14 if zone_id == "bluebell_village" else (10 if zone_id in ["whispering_woods", "bluebell_lake"] else 0)
	_setup_shimmer_material()
	queue_redraw()


func _setup_shimmer_material() -> void:
	var shimmer_material := ShaderMaterial.new()
	shimmer_material.shader = WATER_SHIMMER_SHADER
	shimmer_material.set_shader_parameter(&"shimmer_strength", 0.035)
	shimmer_material.set_shader_parameter(&"shimmer_speed", 0.55)
	shimmer_material.set_shader_parameter(&"pixel_block_size", 4.0)
	material = shimmer_material


func _process(delta: float) -> void:
	_clock += delta
	_redraw_clock += delta
	if _redraw_clock >= 0.05:
		_redraw_clock = fposmod(_redraw_clock, 0.05)
		queue_redraw()


func get_ripple_count() -> int:
	return _ripple_count


func _draw() -> void:
	if zone_id == "bluebell_village":
		_draw_village_river()
	elif zone_id == "whispering_woods":
		_draw_water_region(Rect2(46 * 16, 10 * 16, 13 * 16, 8 * 16), 10)
	elif zone_id == "bluebell_lake":
		_draw_water_region(Rect2(27 * 16, 10 * 16, 40 * 16, 28 * 16), 18)


func _draw_village_river() -> void:
	for index in range(_ripple_count):
		var x := 4 * 16 + int(fposmod(float(index * 79) + _clock * (16.0 + float(index % 4) * 3.0), 64.0 * 16.0))
		var y := (7 + (index * 3) % 4) * 16 + 4 + int(sin(_clock * 1.4 + float(index)) * 2.0)
		_draw_ripple(Vector2(x, y), index)
	# Tiny foam glints collect along the banks.
	for bank_index in range(8):
		var bank_x := 5 * 16 + int(fposmod(float(bank_index * 109) + _clock * 5.0, 62.0 * 16.0))
		draw_rect(Rect2(bank_x, 6 * 16 + (bank_index % 2), 3, 1), Color("#d2dfb8", 0.36))
		draw_rect(Rect2(bank_x + 7, 11 * 16 + (bank_index % 2), 2, 1), Color("#e1d8a9", 0.30))


func _draw_water_region(region: Rect2, count: int) -> void:
	for index in range(count):
		var x := int(region.position.x + fposmod(float(index * 83) + _clock * (8.0 + float(index % 3) * 2.0), region.size.x - 10.0))
		var y := int(region.position.y + 8.0 + float((index * 37) % maxi(1, int(region.size.y - 16.0))))
		_draw_ripple(Vector2(x, y), index)


func _draw_ripple(position: Vector2, index: int) -> void:
	var pulse := 0.24 + 0.24 * (0.5 + 0.5 * sin(_clock * 2.0 + float(index)))
	draw_rect(Rect2(position, Vector2(7 + index % 3, 1)), Color("#b8d9c5", pulse))
	draw_rect(Rect2(position + Vector2(2, -2), Vector2(3, 1)), Color("#e6e6c5", pulse * 0.72))
	draw_rect(Rect2(position + Vector2(4, 2), Vector2(4, 1)), Color("#75adb0", pulse * 0.55))
