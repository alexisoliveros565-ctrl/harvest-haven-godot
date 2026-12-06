extends Node2D

## Small, deterministic zone ambience rendered behind actors and props.
## Uses a limited number of native pixel motes/leaves/fireflies and redraws
## at 20 Hz to keep the effect inexpensive on mobile.

const WORLD_SIZE := Vector2(72.0 * 16.0, 48.0 * 16.0)

@export var zone_id: String = "bluebell_village"
@export var world_seed: int = 20261205

var _rng := RandomNumberGenerator.new()
var _motes: Array[Dictionary] = []
var _leaves: Array[Dictionary] = []
var _fireflies: Array[Dictionary] = []
var _clock: float = 0.0
var _redraw_clock: float = 0.0
var _night: bool = false


func _ready() -> void:
	z_index = -10
	_rng.seed = absi(world_seed + zone_id.hash()) + 1
	for index in range(22):
		_motes.append({
			"position": Vector2(_rng.randf_range(8.0, WORLD_SIZE.x - 8.0), _rng.randf_range(8.0, WORLD_SIZE.y - 8.0)),
			"velocity": Vector2(_rng.randf_range(-3.0, 3.0), _rng.randf_range(-2.0, 2.0)),
			"phase": _rng.randf_range(0.0, TAU),
			"size": 1 if index % 4 != 0 else 2
		})
	var leaf_count: int = 10 if zone_id == "whispering_woods" else (8 if zone_id in ["bluebell_village", "bluebell_lake"] else 0)
	for index in range(leaf_count):
		_leaves.append({
			"position": Vector2(_rng.randf_range(0.0, WORLD_SIZE.x), _rng.randf_range(0.0, WORLD_SIZE.y)),
			"speed": _rng.randf_range(5.0, 10.0),
			"phase": _rng.randf_range(0.0, TAU),
			"size": 2 if index % 2 == 0 else 3
		})
	var firefly_count: int = 8 if zone_id in ["whispering_woods", "bluebell_lake"] else (4 if zone_id == "bluebell_village" else 0)
	for index in range(firefly_count):
		_fireflies.append({
			"position": Vector2(_rng.randf_range(420.0, 730.0), _rng.randf_range(120.0, 380.0)),
			"velocity": Vector2(_rng.randf_range(-4.0, 4.0), _rng.randf_range(-3.0, 3.0)),
			"phase": _rng.randf_range(0.0, TAU)
		})
	_update_time_state()


func _process(delta: float) -> void:
	_clock += delta
	_redraw_clock += delta
	var wind := Vector2(sin(_clock * 0.23) * 2.8, 0.35)

	for index in range(_motes.size()):
		var mote := _motes[index]
		var position: Vector2 = mote["position"]
		var velocity: Vector2 = mote["velocity"]
		var phase: float = float(mote["phase"]) + delta * 1.4
		position += (velocity + wind) * delta
		if position.x < 0.0:
			position.x = WORLD_SIZE.x
		elif position.x > WORLD_SIZE.x:
			position.x = 0.0
		if position.y < 0.0:
			position.y = WORLD_SIZE.y
		elif position.y > WORLD_SIZE.y:
			position.y = 0.0
		mote["position"] = position
		mote["phase"] = phase
		_motes[index] = mote

	for index in range(_leaves.size()):
		var leaf := _leaves[index]
		var position: Vector2 = leaf["position"]
		var phase: float = float(leaf["phase"]) + delta * 1.8
		position += Vector2(wind.x * 1.8 + sin(phase) * 3.0, float(leaf["speed"]) * 0.55) * delta
		if position.y > WORLD_SIZE.y + 4.0:
			position = Vector2(_rng.randf_range(0.0, WORLD_SIZE.x), _rng.randf_range(-30.0, -4.0))
		if position.x < -4.0:
			position.x = WORLD_SIZE.x
		elif position.x > WORLD_SIZE.x + 4.0:
			position.x = 0.0
		leaf["position"] = position
		leaf["phase"] = phase
		_leaves[index] = leaf

	for index in range(_fireflies.size()):
		var fly := _fireflies[index]
		var position: Vector2 = fly["position"]
		var velocity: Vector2 = fly["velocity"]
		var phase: float = float(fly["phase"]) + delta * 1.6
		position += (velocity + Vector2(sin(phase) * 2.0, cos(phase * 0.8) * 1.5)) * delta
		if position.x < 400.0 or position.x > 760.0:
			velocity.x *= -1.0
		if position.y < 110.0 or position.y > 410.0:
			velocity.y *= -1.0
		fly["position"] = position
		fly["velocity"] = velocity
		fly["phase"] = phase
		_fireflies[index] = fly

	if _redraw_clock >= 0.05:
		_redraw_clock = fposmod(_redraw_clock, 0.05)
		_update_time_state()
		queue_redraw()


func _update_time_state() -> void:
	var state := get_node_or_null("/root/GameState")
	_night = bool(state.call("is_night")) if state != null else false


func get_particle_count() -> int:
	return _motes.size() + _leaves.size() + _fireflies.size()


func _draw() -> void:
	for mote in _motes:
		var position: Vector2 = mote["position"]
		var phase: float = float(mote["phase"])
		var alpha: float = 0.12 + 0.12 * (0.5 + 0.5 * sin(phase))
		draw_rect(Rect2(position, Vector2.ONE * int(mote["size"])), Color("#f2e1b8", alpha))

	for leaf in _leaves:
		var position: Vector2 = leaf["position"]
		var phase: float = float(leaf["phase"])
		var color := Color("#78894f", 0.38) if int(phase * 2.0) % 2 == 0 else Color("#b08d50", 0.32)
		draw_rect(Rect2(position, Vector2(float(leaf["size"]), 1.0)), color)

	if zone_id == "bluebell_lake":
		for glint_index in range(6):
			var glint_x: float = 430.0 + fposmod(float(glint_index * 71) + _clock * (8.0 + float(glint_index % 3)), 620.0)
			var glint_y: float = 290.0 + float((glint_index * 29) % 220)
			var glint_alpha: float = 0.10 + 0.16 * (0.5 + 0.5 * sin(_clock * 1.8 + float(glint_index)))
			draw_rect(Rect2(Vector2(glint_x, glint_y), Vector2(4, 1)), Color("#d4ead5", glint_alpha))

	if _night:
		for fly in _fireflies:
			var position: Vector2 = fly["position"]
			var phase: float = float(fly["phase"])
			var alpha: float = 0.10 + 0.32 * (0.5 + 0.5 * sin(phase))
			draw_rect(Rect2(position - Vector2(2, 1), Vector2(5, 3)), Color(0.77, 0.86, 0.49, alpha * 0.16))
			draw_rect(Rect2(position, Vector2(2, 2)), Color(0.96, 0.89, 0.51, alpha))
