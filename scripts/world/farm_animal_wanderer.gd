extends Node2D

const DepthSort2D = preload("res://scripts/world/depth_sort_2d.gd")

## Decorative livestock controller for single-frame pixel sprites.
## Movement, idle bob and pecking are visual-only: no collision, inventory,
## hunger, production, feeding or saved livestock state is introduced here.

@export var definition: Resource
@export var wander_bounds: Rect2 = Rect2(Vector2.ZERO, Vector2(96.0, 64.0))
@export var move_speed: float = 9.0
@export var idle_time_min: float = 1.2
@export var idle_time_max: float = 3.0
@export var wander_seed: int = 0
@export var peck_interval_min: float = 2.0
@export var peck_interval_max: float = 4.0
@export var peck_duration: float = 0.22

@onready var sprite: Sprite2D = get_node_or_null("Sprite") as Sprite2D

var _rng := RandomNumberGenerator.new()
var _target := Vector2.ZERO
var _idle_remaining := 0.0
var _peck_remaining := 0.0
var _next_peck_in := 2.0
var _animation_phase := 0.0


func _ready() -> void:
	_apply_definition()
	add_to_group("farm_animals")
	if wander_seed != 0:
		_rng.seed = wander_seed
	else:
		_rng.randomize()
	if sprite == null:
		set_process(false)
		push_warning("FarmAnimalWanderer requires a Sprite child.")
		return
	_next_peck_in = _roll_next_peck_delay()
	_choose_next_target()
	DepthSort2D.apply(self, global_position)


func _process(delta: float) -> void:
	if sprite == null:
		return
	DepthSort2D.apply(self, global_position)
	var safe_delta := maxf(0.0, delta)
	_animation_phase += safe_delta

	if _idle_remaining > 0.0:
		_idle_remaining = maxf(0.0, _idle_remaining - safe_delta)
		_update_idle_animation(safe_delta)
		return

	var offset := _target - position
	if offset.length_squared() <= 1.0:
		var idle_min := maxf(0.0, idle_time_min)
		var idle_max := maxf(idle_min, idle_time_max)
		_idle_remaining = _rng.randf_range(idle_min, idle_max)
		_next_peck_in = _roll_next_peck_delay()
		sprite.position = Vector2.ZERO
		_choose_next_target()
		return

	sprite.flip_h = offset.x < 0.0
	position = position.move_toward(_target, maxf(0.0, move_speed) * safe_delta)
	DepthSort2D.apply(self, global_position)
	# The source is one frame, so keep the gait intentionally subtle and pixel-snapped.
	sprite.position = Vector2(0.0, -1.0 if sin(_animation_phase * 9.0) > 0.35 else 0.0)


func _update_idle_animation(delta: float) -> void:
	_next_peck_in = maxf(0.0, _next_peck_in - delta)
	if _peck_remaining > 0.0:
		_peck_remaining = maxf(0.0, _peck_remaining - delta)
	elif _next_peck_in <= 0.0:
		_peck_remaining = maxf(0.06, peck_duration)
		_next_peck_in = _roll_next_peck_delay()
	# A one-pixel dip reads as a peck without rotating or filtering the pixel art.
	if _peck_remaining > 0.0:
		var safe_peck_duration := maxf(0.06, peck_duration)
		sprite.position = Vector2(0.0, 1.0 if _peck_remaining < safe_peck_duration * 0.55 else 0.0)
	else:
		sprite.position = Vector2.ZERO


func _roll_next_peck_delay() -> float:
	var min_delay := maxf(0.4, peck_interval_min)
	var max_delay := maxf(min_delay, peck_interval_max)
	return _rng.randf_range(min_delay, max_delay)


func _choose_next_target() -> void:
	var min_x := minf(wander_bounds.position.x, wander_bounds.end.x)
	var max_x := maxf(wander_bounds.position.x, wander_bounds.end.x)
	var min_y := minf(wander_bounds.position.y, wander_bounds.end.y)
	var max_y := maxf(wander_bounds.position.y, wander_bounds.end.y)
	_target = Vector2(
		_rng.randf_range(min_x, max_x),
		_rng.randf_range(min_y, max_y)
	)


func _apply_definition() -> void:
	if definition == null:
		return
	if not definition.has_method("is_valid_definition") or not bool(definition.call("is_valid_definition")):
		push_warning("FarmAnimalWanderer received an invalid animal definition.")
		definition = null
		return
	move_speed = maxf(0.0, float(definition.get("move_speed")))
	idle_time_min = maxf(0.0, float(definition.get("idle_time_min")))
	idle_time_max = maxf(idle_time_min, float(definition.get("idle_time_max")))
	peck_interval_min = maxf(0.4, float(definition.get("peck_interval_min")))
	peck_interval_max = maxf(peck_interval_min, float(definition.get("peck_interval_max")))
	peck_duration = maxf(0.06, float(definition.get("peck_duration")))
