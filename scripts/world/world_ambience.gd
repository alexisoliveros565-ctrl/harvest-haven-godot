extends Node2D

## Lightweight world-space ambience: slow pollen motes and tiny pond glints.
## All particles are drawn as whole pixels to preserve the game's art style.

const WORLD_WIDTH_PIXELS: float = 56.0 * 16.0
const WORLD_HEIGHT_PIXELS: float = 36.0 * 16.0

var _time: float = 0.0
var _motes: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	z_index = -5
	_rng.seed = 20261206
	for index in range(30):
		_motes.append({
			"position": Vector2(
				_rng.randf_range(12.0, WORLD_WIDTH_PIXELS - 12.0),
				_rng.randf_range(12.0, WORLD_HEIGHT_PIXELS - 12.0)
			),
			"velocity": Vector2(
				_rng.randf_range(-2.6, 2.6),
				_rng.randf_range(-1.8, 1.8)
			),
			"phase": _rng.randf_range(0.0, TAU),
			"size": _rng.randi_range(1, 2)
		})


func _process(delta: float) -> void:
	_time += delta
	for index in range(_motes.size()):
		var mote: Dictionary = _motes[index]
		var mote_position: Vector2 = mote["position"]
		var velocity: Vector2 = mote["velocity"]
		mote_position += velocity * delta
		if mote_position.x < 4.0:
			mote_position.x = WORLD_WIDTH_PIXELS - 4.0
		elif mote_position.x > WORLD_WIDTH_PIXELS - 4.0:
			mote_position.x = 4.0
		if mote_position.y < 4.0:
			mote_position.y = WORLD_HEIGHT_PIXELS - 4.0
		elif mote_position.y > WORLD_HEIGHT_PIXELS - 4.0:
			mote_position.y = 4.0
		mote["position"] = mote_position
		mote["phase"] = float(mote["phase"]) + delta * 1.4
		_motes[index] = mote
	queue_redraw()


func _draw() -> void:
	for index in range(4):
		var shimmer_phase: float = fposmod(_time * 10.0 + float(index) * 27.0, 104.0)
		var shimmer_x: float = 29.0 * 16.0 + shimmer_phase
		var shimmer_y: float = 8.0 * 16.0 + float(index % 3) * 15.0
		var shimmer_alpha: float = 0.25 + 0.25 * (0.5 + 0.5 * sin(_time * 2.0 + float(index)))
		draw_rect(
			Rect2(Vector2(shimmer_x, shimmer_y), Vector2(5.0, 1.0)),
			Color(0.74, 0.91, 0.87, shimmer_alpha)
		)
		if int(_time * 2.0 + float(index)) % 3 == 0:
			draw_rect(
				Rect2(Vector2(shimmer_x + 2.0, shimmer_y - 1.0), Vector2(1.0, 1.0)),
				Color(0.92, 0.96, 0.78, shimmer_alpha)
			)

	for mote in _motes:
		var mote_position: Vector2 = mote["position"]
		var phase: float = float(mote["phase"])
		var mote_alpha: float = 0.18 + 0.34 * (0.5 + 0.5 * sin(phase))
		var mote_color := Color(0.91, 0.84, 0.52, mote_alpha)
		if int(phase * 2.0) % 5 == 0:
			mote_color = Color(0.70, 0.86, 0.68, mote_alpha)
		var pixel_size: int = int(mote["size"])
		draw_rect(Rect2(mote_position, Vector2(pixel_size, pixel_size)), mote_color)
