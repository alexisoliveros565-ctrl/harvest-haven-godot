extends CharacterBody2D

const GameRules = preload("res://scripts/core/game_rules.gd")
const DepthSort2D = preload("res://scripts/world/depth_sort_2d.gd")

## Four-direction top-down character controller. Keyboard and touch joystick
## feed the same movement vector.

signal interaction_requested(cell: Vector2i)

@export var move_speed: float = GameRules.PLAYER_MOVE_SPEED
const TILE_SIZE: float = GameRules.TILE_SIZE
const FOOTSTEP_INTERVAL: float = 0.36
const INTERACTION_BUFFER_SECONDS: float = 0.24
const CAMERA_LOOK_AHEAD_DISTANCE: float = 8.0
const CAMERA_LOOK_AHEAD_SMOOTHING: float = 7.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _camera: Camera2D = $Camera2D
var facing: String = "walk_down"
var _footstep_timer: float = 0.0
var _interaction_cooldown_remaining: float = 0.0
var _interaction_buffer_remaining: float = 0.0
var _idle_clock: float = 0.0
var z_index_origin_offset: float = -12.0


func _ready() -> void:
	add_to_group("player")
	animated_sprite.play(facing)
	animated_sprite.stop()
	animated_sprite.frame = 0


func _process(delta: float) -> void:
	_interaction_cooldown_remaining = maxf(0.0, _interaction_cooldown_remaining - delta)
	if Input.is_action_just_pressed("interact"):
		queue_interaction_request()
	elif _interaction_buffer_remaining > 0.0:
		_interaction_buffer_remaining = maxf(0.0, _interaction_buffer_remaining - delta)
		_try_consume_interaction_buffer()


func _physics_process(delta: float) -> void:
	var movement := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var joystick := get_tree().get_first_node_in_group("virtual_joystick")
	if joystick != null and joystick.has_method("get_output"):
		var touch_direction: Vector2 = joystick.call("get_output")
		if touch_direction.length_squared() > 0.01:
			movement = touch_direction

	if movement.length_squared() > 1.0:
		movement = movement.normalized()

	if movement.length_squared() > 0.001:
		if absf(movement.x) > absf(movement.y):
			facing = "walk_right" if movement.x > 0.0 else "walk_left"
		else:
			facing = "walk_down" if movement.y > 0.0 else "walk_up"
		velocity = movement * move_speed
		if animated_sprite.animation != facing or not animated_sprite.is_playing():
			animated_sprite.play(facing)
		animated_sprite.position = Vector2.ZERO
		_idle_clock = 0.0
		_footstep_timer -= delta
		if _footstep_timer <= 0.0:
			_play_footstep()
			_footstep_timer = FOOTSTEP_INTERVAL
	else:
		velocity = Vector2.ZERO
		animated_sprite.stop()
		animated_sprite.frame = 0
		_idle_clock += delta
		var idle_bob := -1.0 if sin(_idle_clock * 3.4) > 0.0 else 0.0
		animated_sprite.position = Vector2(0.0, idle_bob)
		_footstep_timer = 0.0

	_update_camera_look_ahead(movement, delta)
	move_and_slide()
	DepthSort2D.apply(self, global_position, z_index_origin_offset)


func queue_interaction_request() -> void:
	_interaction_buffer_remaining = INTERACTION_BUFFER_SECONDS
	_try_consume_interaction_buffer()


func _try_consume_interaction_buffer() -> void:
	if _interaction_buffer_remaining <= 0.0 or _interaction_cooldown_remaining > 0.0:
		return
	_interaction_buffer_remaining = 0.0
	request_interaction()


func has_buffered_interaction() -> bool:
	return _interaction_buffer_remaining > 0.0


func request_interaction() -> void:
	if _interaction_cooldown_remaining > 0.0:
		return
	_interaction_cooldown_remaining = GameRules.INTERACTION_COOLDOWN_SECONDS
	interaction_requested.emit(get_interaction_cell())


func _update_camera_look_ahead(movement: Vector2, delta: float) -> void:
	if _camera == null:
		return
	var target_offset := Vector2.ZERO
	if movement.length_squared() > 0.001:
		target_offset = movement.normalized() * CAMERA_LOOK_AHEAD_DISTANCE
	var blend := clampf(delta * CAMERA_LOOK_AHEAD_SMOOTHING, 0.0, 1.0)
	_camera.offset = _camera.offset.lerp(target_offset, blend)


func reset_camera_look_ahead() -> void:
	if _camera != null:
		_camera.offset = Vector2.ZERO


func get_interaction_cell() -> Vector2i:
	var target_position := global_position + _facing_vector() * TILE_SIZE * GameRules.INTERACTION_RANGE_TILES
	return Vector2i(floori(target_position.x / TILE_SIZE), floori(target_position.y / TILE_SIZE))


func _facing_vector() -> Vector2:
	match facing:
		"walk_left":
			return Vector2.LEFT
		"walk_right":
			return Vector2.RIGHT
		"walk_up":
			return Vector2.UP
		_:
			return Vector2.DOWN


func _play_footstep() -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method("play_sfx"):
		audio.call("play_sfx", "footstep")
