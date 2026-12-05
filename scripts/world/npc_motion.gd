extends Node2D

## Small, restrained NPC motion. Shopkeepers idle in place; villagers patrol a
## short deterministic lane, turn occasionally, and return to a relaxed idle.

@export_range(0.0, 28.0, 1.0) var patrol_distance: float = 0.0
@export_range(4.0, 30.0, 1.0) var walk_speed: float = 13.0
@export_range(0.5, 5.0, 0.1) var idle_interval: float = 2.4

var _sprite: AnimatedSprite2D
var _home_position: Vector2
var _sprite_home_offset: Vector2
var _rng := RandomNumberGenerator.new()
var _idle_clock: float = 0.0
var _idle_timer: float = 1.5
var _look_timer: float = 3.0
var _walk_remaining: float = 0.0
var _walk_direction: float = 1.0
var _walking: bool = false
var _idle_face_index: int = 0


func _ready() -> void:
	_home_position = position
	_rng.seed = absi(roundi(position.x * 31.0 + position.y * 17.0)) + name.length() * 101
	_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if _sprite != null:
		_sprite_home_offset = _sprite.position
		_set_idle_pose()
	_idle_timer = _rng.randf_range(1.2, idle_interval)
	_look_timer = _rng.randf_range(2.5, 5.0)


func _process(delta: float) -> void:
	if _sprite == null:
		return
	if _walking:
		_process_walk(delta)
	else:
		_process_idle(delta)


func _process_idle(delta: float) -> void:
	_idle_clock += delta
	_sprite.stop()
	_sprite.frame = 0
	_sprite.position = _sprite_home_offset + Vector2(0.0, sin(_idle_clock * 2.5) * 0.65)
	_idle_timer -= delta
	_look_timer -= delta

	if _look_timer <= 0.0:
		_idle_face_index = _rng.randi_range(0, 3)
		_set_idle_pose()
		_look_timer = _rng.randf_range(2.5, 5.0)

	if patrol_distance > 0.0 and _idle_timer <= 0.0:
		_begin_walk()


func _begin_walk() -> void:
	var offset := position.x - _home_position.x
	if absf(offset) >= patrol_distance * 0.85:
		_walk_direction = -signf(offset)
	else:
		_walk_direction = -1.0 if _rng.randf() < 0.5 else 1.0
	_walk_remaining = minf(patrol_distance, maxf(3.0, patrol_distance - absf(offset)))
	_walking = _walk_remaining > 1.0
	_idle_clock = 0.0
	_sprite.position = _sprite_home_offset
	if _walking:
		_sprite.animation = "walk_right" if _walk_direction > 0.0 else "walk_left"
		_sprite.speed_scale = _rng.randf_range(0.88, 1.08)
		_sprite.play()


func _process_walk(delta: float) -> void:
	var distance_step: float = minf(_walk_remaining, walk_speed * delta)
	position.x += _walk_direction * distance_step
	_walk_remaining -= distance_step
	if _walk_remaining <= 0.05:
		position.x = clampf(position.x, _home_position.x - patrol_distance, _home_position.x + patrol_distance)
		_walking = false
		_set_idle_pose()
		_idle_timer = _rng.randf_range(1.3, idle_interval)
		_look_timer = _rng.randf_range(2.5, 5.0)


func _set_idle_pose() -> void:
	if _sprite == null:
		return
	var poses: Array[String] = ["walk_down", "walk_left", "walk_up", "walk_right"]
	_sprite.animation = poses[_idle_face_index]
	_sprite.stop()
	_sprite.frame = 0
