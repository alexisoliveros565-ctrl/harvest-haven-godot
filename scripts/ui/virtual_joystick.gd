extends Control

## Minimal floating virtual joystick for Android. The active pointer is captured
## on touch-down and ignored when other fingers interact with the UI.

@export var radius: float = 48.0
@export var knob_radius: float = 19.0
@export var activation_left_fraction: float = 0.45
@export var activation_bottom_fraction: float = 0.48

var _active_touch: int = -1
var _active_mouse: bool = false
var _origin := Vector2.ZERO
var _knob := Vector2.ZERO
var _output := Vector2.ZERO


func _ready() -> void:
	add_to_group("virtual_joystick")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func get_output() -> Vector2:
	return _output


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if _active_touch == -1 and _is_joystick_region(touch.position):
				_active_touch = touch.index
				_begin_drag(touch.position)
		elif touch.index == _active_touch:
			_end_drag()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _active_touch:
			_update_drag(drag.position)
	elif event is InputEventMouseButton and not DisplayServer.is_touchscreen_available():
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index == MOUSE_BUTTON_LEFT:
			if mouse_button.pressed and not _active_mouse and _is_joystick_region(mouse_button.position):
				_active_mouse = true
				_begin_drag(mouse_button.position)
			elif not mouse_button.pressed and _active_mouse:
				_active_mouse = false
				_end_drag()
	elif event is InputEventMouseMotion and _active_mouse:
		_update_drag((event as InputEventMouseMotion).position)


func _is_joystick_region(position: Vector2) -> bool:
	var viewport_size := get_viewport_rect().size
	return position.x <= viewport_size.x * activation_left_fraction and position.y >= viewport_size.y * activation_bottom_fraction


func _begin_drag(position: Vector2) -> void:
	_origin = position
	_update_drag(position)


func _update_drag(position: Vector2) -> void:
	var offset := position - _origin
	if offset.length() > radius:
		offset = offset.normalized() * radius
	_knob = _origin + offset
	_output = offset / radius
	queue_redraw()


func _end_drag() -> void:
	_active_touch = -1
	_active_mouse = false
	_output = Vector2.ZERO
	_origin = Vector2.ZERO
	_knob = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	if _active_touch == -1 and not _active_mouse:
		# Resting hint keeps the control discoverable without covering gameplay.
		var viewport_size := get_viewport_rect().size
		var hint_center := Vector2(82, viewport_size.y - 80)
		draw_circle(hint_center, radius, Color(0.10, 0.16, 0.12, 0.22))
		draw_arc(hint_center, radius, 0.0, TAU, 48, Color(0.88, 0.83, 0.68, 0.48), 2.0)
		draw_circle(hint_center, knob_radius, Color(0.86, 0.82, 0.67, 0.28))
	else:
		draw_circle(_origin, radius, Color(0.10, 0.16, 0.12, 0.42))
		draw_arc(_origin, radius, 0.0, TAU, 48, Color(0.94, 0.88, 0.72, 0.78), 2.0)
		draw_circle(_knob, knob_radius, Color(0.91, 0.84, 0.66, 0.88))
		draw_arc(_knob, knob_radius, 0.0, TAU, 36, Color(0.30, 0.37, 0.25, 0.95), 2.0)
