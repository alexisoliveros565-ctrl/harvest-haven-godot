extends Node2D

const DepthSort2D = preload("res://scripts/world/depth_sort_2d.gd")

## Deterministic village routines: residents patrol short lanes and workers pause
## for compact profession loops. All movement is visual and stays mobile-light.

@export_range(0.0, 28.0, 1.0) var patrol_distance: float = 0.0
@export_range(4.0, 30.0, 1.0) var walk_speed: float = 13.0
@export_range(0.5, 5.0, 0.1) var idle_interval: float = 2.4
@export var patrol_axis: Vector2 = Vector2.RIGHT
@export var work_cycle_enabled: bool = false
@export_range(1.0, 8.0, 0.1) var work_interval: float = 4.2
@export_range(0.4, 3.0, 0.1) var work_duration: float = 1.6

var _sprite: AnimatedSprite2D
var _home_position: Vector2
var _sprite_home_offset: Vector2
var _walk_axis: Vector2 = Vector2.RIGHT
var _rng := RandomNumberGenerator.new()
var _idle_clock: float = 0.0
var _idle_timer: float = 1.5
var _look_timer: float = 3.0
var _walk_remaining: float = 0.0
var _walk_direction: float = 1.0
var _work_remaining: float = 0.0
var _walking: bool = false
var _working: bool = false
var _idle_face_index: int = 0


func _ready() -> void:
	_home_position = position
	_walk_axis = patrol_axis.normalized()
	if _walk_axis.is_zero_approx():
		_walk_axis = Vector2.RIGHT
	_rng.seed = absi(roundi(position.x * 31.0 + position.y * 17.0)) + name.length() * 101
	_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if _sprite != null:
		_sprite_home_offset = _sprite.position
		_set_idle_pose()
	_idle_timer = _rng.randf_range(1.0, idle_interval)
	_look_timer = _rng.randf_range(2.5, 5.0)
	DepthSort2D.apply(self, global_position)


func _process(delta: float) -> void:
	if _sprite == null:
		return
	if _working:
		_process_work(delta)
	elif _walking:
		_process_walk(delta)
	else:
		_process_idle(delta)
	DepthSort2D.apply(self, global_position)


func _process_idle(delta: float) -> void:
	_idle_clock += delta
	_sprite.stop()
	_sprite.frame = 0
	var idle_bob := -1.0 if sin(_idle_clock * 2.5) > 0.0 else 0.0
	_sprite.position = _sprite_home_offset + Vector2(0.0, idle_bob)
	_idle_timer -= delta
	_look_timer -= delta

	if _look_timer <= 0.0:
		_idle_face_index = _rng.randi_range(0, 3)
		_set_idle_pose()
		_look_timer = _rng.randf_range(2.5, 5.0)

	if _idle_timer <= 0.0:
		if work_cycle_enabled and (patrol_distance <= 0.0 or _rng.randf() < 0.62):
			_begin_work()
		elif patrol_distance > 0.0:
			_begin_walk()
		else:
			_idle_timer = _rng.randf_range(work_interval * 0.75, work_interval * 1.15)


func _begin_walk() -> void:
	var offset: float = (position - _home_position).dot(_walk_axis)
	if absf(offset) >= patrol_distance * 0.85:
		_walk_direction = -signf(offset)
	else:
		_walk_direction = -1.0 if _rng.randf() < 0.5 else 1.0
	_walk_remaining = minf(patrol_distance, maxf(3.0, patrol_distance - absf(offset)))
	_walking = _walk_remaining > 1.0
	_idle_clock = 0.0
	_sprite.position = _sprite_home_offset
	if absf(_walk_axis.x) >= absf(_walk_axis.y):
		_idle_face_index = 3 if _walk_direction > 0.0 else 1
		_sprite.animation = "walk_right" if _walk_direction > 0.0 else "walk_left"
	else:
		_idle_face_index = 0 if _walk_direction > 0.0 else 2
		_sprite.animation = "walk_down" if _walk_direction > 0.0 else "walk_up"
	if _walking:
		_sprite.speed_scale = _rng.randf_range(0.88, 1.08)
		_sprite.play()


func _process_walk(delta: float) -> void:
	var distance_step: float = minf(_walk_remaining, walk_speed * delta)
	position += _walk_axis * _walk_direction * distance_step
	_walk_remaining -= distance_step
	if _walk_remaining <= 0.05:
		var offset: float = (position - _home_position).dot(_walk_axis)
		position = _home_position + _walk_axis * clampf(offset, -patrol_distance, patrol_distance)
		_walking = false
		_set_idle_pose()
		_idle_timer = _rng.randf_range(1.3, idle_interval)
		_look_timer = _rng.randf_range(2.5, 5.0)


func _begin_work() -> void:
	_working = true
	_work_remaining = work_duration
	_idle_clock = 0.0
	_sprite.position = _sprite_home_offset
	_sprite.animation = "work"
	_sprite.speed_scale = _rng.randf_range(0.88, 1.08)
	_sprite.play()


func _process_work(delta: float) -> void:
	_work_remaining -= delta
	if _work_remaining <= 0.0:
		_working = false
		_idle_face_index = 0
		_set_idle_pose()
		_idle_timer = _rng.randf_range(work_interval * 0.75, work_interval * 1.15)
		_look_timer = _rng.randf_range(2.5, 5.0)


func _set_idle_pose() -> void:
	if _sprite == null:
		return
	var poses: Array[String] = ["walk_down", "walk_left", "walk_up", "walk_right"]
	_sprite.animation = poses[_idle_face_index]
	_sprite.speed_scale = 1.0
	_sprite.stop()
	_sprite.frame = 0
