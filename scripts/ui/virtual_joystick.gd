extends Control

## Floating mobile joystick using squared pixel-art rings instead of smooth circles.

@export var radius: float = 48.0
@export var knob_radius: float = 19.0
@export var activation_left_fraction: float = 0.25
@export var activation_bottom_fraction: float = 0.52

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
		var viewport_size := get_viewport_rect().size
		var hint_center := Vector2(82.0, viewport_size.y - 80.0)
		_draw_pixel_pad(hint_center, 0.22)
		_draw_pixel_knob(hint_center, 0.24)
	else:
		_draw_pixel_pad(_origin, 0.46)
		_draw_pixel_knob(_knob, 0.88)


func _draw_pixel_pad(center: Vector2, alpha: float) -> void:
	var outer := Rect2(center - Vector2(radius, radius), Vector2(radius * 2.0, radius * 2.0))
	var inner := outer.grow(-4.0)
	draw_rect(outer, Color(0.08, 0.13, 0.10, alpha))
	draw_rect(inner, Color(0.20, 0.28, 0.19, alpha * 0.78))
	draw_rect(outer, Color(0.88, 0.82, 0.65, alpha), false, 2.0)
	draw_rect(Rect2(center - Vector2(1.0, radius - 8.0), Vector2(2.0, 7.0)), Color(0.88, 0.82, 0.65, alpha * 0.75))
	draw_rect(Rect2(center + Vector2(-1.0, radius - 15.0), Vector2(2.0, 7.0)), Color(0.88, 0.82, 0.65, alpha * 0.75))
	draw_rect(Rect2(center - Vector2(radius - 8.0, 1.0), Vector2(7.0, 2.0)), Color(0.88, 0.82, 0.65, alpha * 0.75))
	draw_rect(Rect2(center + Vector2(radius - 15.0, -1.0), Vector2(7.0, 2.0)), Color(0.88, 0.82, 0.65, alpha * 0.75))


func _draw_pixel_knob(center: Vector2, alpha: float) -> void:
	var knob_rect := Rect2(center - Vector2(knob_radius, knob_radius), Vector2(knob_radius * 2.0, knob_radius * 2.0))
	draw_rect(knob_rect, Color(0.82, 0.78, 0.61, alpha))
	draw_rect(knob_rect.grow(-4.0), Color(0.93, 0.88, 0.72, alpha))
	draw_rect(knob_rect, Color(0.26, 0.34, 0.23, alpha), false, 2.0)
