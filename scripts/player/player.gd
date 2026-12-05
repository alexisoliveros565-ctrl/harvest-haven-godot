extends CharacterBody2D

## Four-direction top-down character controller. Keyboard and touch joystick
## feed the same movement vector so gameplay behaves identically on both.

@export var move_speed: float = 92.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
var facing: String = "walk_down"


func _ready() -> void:
	animated_sprite.play(facing)
	animated_sprite.stop()
	animated_sprite.frame = 0


func _physics_process(_delta: float) -> void:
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
	else:
		velocity = Vector2.ZERO
		animated_sprite.stop()
		animated_sprite.frame = 0

	z_index = int(global_position.y)
	move_and_slide()
