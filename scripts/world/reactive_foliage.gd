extends AnimatedSprite2D

## Subtle pixel-art foliage response when the player moves close by.
## The low-frequency proximity check keeps the effect inexpensive on Android.

const PLAYER_GROUP: StringName = &"player"
const REACTION_RADIUS: float = 22.0
const REACTION_INTERVAL: float = 0.2
const MAX_LEAN_RADIANS: float = 0.14

var _player: CharacterBody2D
var _scan_remaining: float = 0.0
var _rest_rotation: float = 0.0
var _target_rotation: float = 0.0


func _ready() -> void:
	add_to_group("reactive_foliage")
	_rest_rotation = rotation
	_target_rotation = rotation


func _process(delta: float) -> void:
	_scan_remaining -= delta
	if _scan_remaining <= 0.0:
		_scan_remaining = REACTION_INTERVAL
		_update_reaction_target()
	rotation = lerp_angle(rotation, _target_rotation, clampf(delta * 9.0, 0.0, 1.0))


func _update_reaction_target() -> void:
	_target_rotation = _rest_rotation
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(PLAYER_GROUP) as CharacterBody2D
	if not is_instance_valid(_player):
		return
	if _player.velocity.length_squared() < 100.0:
		return
	var offset := global_position - _player.global_position
	var distance_squared := offset.length_squared()
	if distance_squared <= 1.0 or distance_squared >= REACTION_RADIUS * REACTION_RADIUS:
		return
	var proximity := 1.0 - sqrt(distance_squared) / REACTION_RADIUS
	var direction: Vector2 = _player.velocity.normalized()
	var lean := clampf(-direction.x * MAX_LEAN_RADIANS + direction.y * 0.05, -MAX_LEAN_RADIANS, MAX_LEAN_RADIANS)
	_target_rotation = _rest_rotation + lean * proximity
