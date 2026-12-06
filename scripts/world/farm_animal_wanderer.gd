extends Node2D

## Lightweight decorative farm animal. It wanders inside its assigned pasture
## and deliberately has no collision, inventory, hunger or save-state behavior.

@export var wander_bounds: Rect2 = Rect2(Vector2.ZERO, Vector2(96.0, 64.0))
@export var move_speed: float = 9.0
@export var idle_time_min: float = 1.2
@export var idle_time_max: float = 3.0

@onready var sprite: Sprite2D = get_node_or_null("Sprite") as Sprite2D

var _rng := RandomNumberGenerator.new()
var _target := Vector2.ZERO
var _idle_remaining := 0.0


func _ready() -> void:
	add_to_group("farm_animals")
	_rng.randomize()
	if sprite == null:
		set_process(false)
		push_warning("FarmAnimalWanderer requires a Sprite child.")
		return
	_choose_next_target()


func _process(delta: float) -> void:
	if sprite == null:
		return
	if _idle_remaining > 0.0:
		_idle_remaining = maxf(0.0, _idle_remaining - delta)
		return

	var offset := _target - position
	if offset.length_squared() <= 1.0:
		var idle_min := maxf(0.0, idle_time_min)
		var idle_max := maxf(idle_min, idle_time_max)
		_idle_remaining = _rng.randf_range(idle_min, idle_max)
		_choose_next_target()
		return

	sprite.flip_h = offset.x < 0.0
	position = position.move_toward(_target, maxf(0.0, move_speed) * delta)


func _choose_next_target() -> void:
	var min_x := minf(wander_bounds.position.x, wander_bounds.end.x)
	var max_x := maxf(wander_bounds.position.x, wander_bounds.end.x)
	var min_y := minf(wander_bounds.position.y, wander_bounds.end.y)
	var max_y := maxf(wander_bounds.position.y, wander_bounds.end.y)
	_target = Vector2(
		_rng.randf_range(min_x, max_x),
		_rng.randf_range(min_y, max_y)
	)
