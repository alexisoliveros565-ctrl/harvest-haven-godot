extends Node2D

## Small, native-pixel embers and layered square glow for animated fire props.
## Cosmetic only; deliberately sparse to avoid hiding nearby sprites.

@export var glow_color: Color = Color(1.0, 0.60, 0.28, 1.0)

const PARTICLE_COUNT: int = 5
const UPDATE_STEP: float = 1.0 / 15.0

var _particles: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()
var _time: float = 0.0
var _update_timer: float = 0.0


func _ready() -> void:
	_rng.randomize()
	for index in range(PARTICLE_COUNT):
		_particles.append({
			"position": Vector2(_rng.randf_range(-4.0, 4.0), _rng.randf_range(-2.0, 5.0)),
			"speed": _rng.randf_range(5.0, 10.0),
			"phase": _rng.randf_range(0.0, TAU),
			"size": _rng.randi_range(1, 2)
		})
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_update_timer += delta
	for index in range(_particles.size()):
		var particle: Dictionary = _particles[index]
		var position: Vector2 = particle["position"]
		var phase: float = float(particle["phase"]) + delta * 2.1
		position.y -= float(particle["speed"]) * delta
		position.x += sin(phase) * 2.0 * delta
		if position.y < -11.0:
			position = Vector2(_rng.randf_range(-4.0, 4.0), _rng.randf_range(1.0, 7.0))
		particle["position"] = position
		particle["phase"] = phase
		_particles[index] = particle
	if _update_timer >= UPDATE_STEP:
		_update_timer = fposmod(_update_timer, UPDATE_STEP)
		queue_redraw()


func _draw() -> void:
	var pulse: float = 0.82 + 0.18 * sin(_time * 4.0)
	var glow := glow_color
	glow.a = 0.10 * pulse
	draw_rect(Rect2(Vector2(-6.0, -3.0), Vector2(12.0, 9.0)), glow)
	glow.a = 0.09 * pulse
	draw_rect(Rect2(Vector2(-4.0, -5.0), Vector2(8.0, 10.0)), glow)
	glow.a = 0.16 * pulse
	draw_rect(Rect2(Vector2(-2.0, -3.0), Vector2(4.0, 6.0)), glow)
	for particle in _particles:
		var position: Vector2 = particle["position"]
		var alpha: float = clampf(1.0 - absf(position.y + 2.0) / 12.0, 0.12, 0.72)
		var tint := glow_color
		tint.a = alpha
		var size: int = int(particle["size"])
		draw_rect(Rect2(position, Vector2(size, size)), tint)
