extends Node2D

## Pixel ambience and deterministic world clock/weather controller.
## Rain affects crop watering through EventBus; visual particles never own crop data.

signal clock_updated(clock_text: String, weather_name: String)

const WORLD_WIDTH_PIXELS: float = 56.0 * 16.0
const WORLD_HEIGHT_PIXELS: float = 36.0 * 16.0
const REDRAW_INTERVAL: float = 1.0 / 20.0
const RAIN_POOL_SIZE: int = 52

var _time: float = 0.0
var _redraw_timer: float = 0.0
var _wind_timer: float = 0.0
var _wind_direction := Vector2.RIGHT
var _wind_strength: float = 0.0
var _weather: String = "clear"
var _last_game_minute: int = -1
var _motes: Array[Dictionary] = []
var _leaves: Array[Dictionary] = []
var _fireflies: Array[Dictionary] = []
var _rain_particles: Array[Dictionary] = []
var _rain_enabled: bool = false
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	z_index = -5
	_rng.seed = 20261206
	for index in range(22):
		_motes.append({
			"position": Vector2(_rng.randf_range(12.0, WORLD_WIDTH_PIXELS - 12.0), _rng.randf_range(12.0, WORLD_HEIGHT_PIXELS - 12.0)),
			"velocity": Vector2(_rng.randf_range(-2.0, 2.0), _rng.randf_range(-1.3, 1.3)),
			"phase": _rng.randf_range(0.0, TAU),
			"size": _rng.randi_range(1, 2)
		})
	for index in range(7):
		_leaves.append({
			"position": Vector2(_rng.randf_range(3.0 * 16.0, 54.0 * 16.0), _rng.randf_range(2.0 * 16.0, 31.0 * 16.0)),
			"phase": _rng.randf_range(0.0, TAU),
			"speed": _rng.randf_range(4.0, 8.0),
			"size": _rng.randi_range(1, 2)
		})
	for index in range(6):
		_fireflies.append({
			"position": Vector2(_rng.randf_range(28.0 * 16.0, 38.0 * 16.0), _rng.randf_range(12.0 * 16.0, 18.0 * 16.0)),
			"phase": _rng.randf_range(0.0, TAU),
			"velocity": Vector2(_rng.randf_range(-3.0, 3.0), _rng.randf_range(-2.0, 2.0))
		})
	for index in range(RAIN_POOL_SIZE):
		_rain_particles.append({
			"position": Vector2(_rng.randf_range(0.0, WORLD_WIDTH_PIXELS), _rng.randf_range(0.0, WORLD_HEIGHT_PIXELS)),
			"speed": _rng.randf_range(92.0, 138.0),
			"drift": _rng.randf_range(-20.0, -10.0)
		})
	_begin_wind_gust()

	var events := get_node_or_null("/root/EventBus")
	if events != null:
		if not events.is_connected("day_changed", _on_day_changed):
			events.connect("day_changed", _on_day_changed)
		if not events.is_connected("time_changed", _on_time_changed): 
			events.connect("time_changed", _on_time_changed)
	var state := get_node_or_null("/root/GameState")
	var current_day: int = int(state.day) if state != null else 1
	_set_weather_for_day(current_day)
	_apply_daylight_tint()
	_emit_clock_if_changed(true)


func get_particle_count() -> int:
	return _motes.size() + _leaves.size() + _fireflies.size() + get_rain_particle_count()


func get_rain_particle_count() -> int:
	return _rain_particles.size() if _rain_enabled else 0


func get_rain_pool_capacity() -> int:
	return _rain_particles.size()


func get_particle_pool_capacity() -> int:
	return _motes.size() + _leaves.size() + _fireflies.size() + _rain_particles.size()


func get_weather_name() -> String:
	return _weather


func get_clock_text() -> String:
	var state := get_node_or_null("/root/GameState")
	return str(state.call("get_clock_text")) if state != null else "6:00 AM"


func get_daylight_strength() -> float:
	var state := get_node_or_null("/root/GameState")
	return float(state.call("get_daylight_strength")) if state != null else 1.0


func _set_weather_for_day(day_number: int) -> void:
	if day_number <= 1:
		_weather = "clear"
	else:
		var daily_rng := RandomNumberGenerator.new()
		daily_rng.seed = 20261205 + day_number * 104729
		var roll: float = daily_rng.randf()
		if roll < 0.18:
			_weather = "rain"
		elif roll < 0.46:
			_weather = "cloudy"
		else:
			_weather = "clear"

	_rain_enabled = _weather == "rain"
	if _rain_enabled:
		for index in range(_rain_particles.size()):
			var drop: Dictionary = _rain_particles[index]
			drop["position"] = Vector2(_rng.randf_range(0.0, WORLD_WIDTH_PIXELS), _rng.randf_range(0.0, WORLD_HEIGHT_PIXELS))
			_rain_particles[index] = drop
	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.emit_signal("weather_changed", _weather)
	_emit_clock_if_changed(true)


func _on_day_changed(new_day: int, _previous_day: int) -> void:
	_last_game_minute = -1
	_set_weather_for_day(new_day)
	_apply_daylight_tint()
	queue_redraw()


func _begin_wind_gust() -> void:
	_wind_direction = Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-0.28, 0.28)).normalized()
	_wind_strength = _rng.randf_range(0.35, 1.0)
	_wind_timer = _rng.randf_range(3.8, 6.5)


func _process(delta: float) -> void:
	_time += delta
	_apply_daylight_tint()
	_emit_clock_if_changed()

	_redraw_timer += delta
	_wind_timer -= delta
	if _wind_timer <= 0.0:
		_begin_wind_gust()

	for index in range(_motes.size()):
		var mote: Dictionary = _motes[index]
		var position: Vector2 = mote["position"]
		var velocity: Vector2 = mote["velocity"]
		position += (velocity + _wind_direction * _wind_strength * 2.0) * delta
		if position.x < 4.0:
			position.x = WORLD_WIDTH_PIXELS - 4.0
		elif position.x > WORLD_WIDTH_PIXELS - 4.0:
			position.x = 4.0
		if position.y < 4.0:
			position.y = WORLD_HEIGHT_PIXELS - 4.0
		elif position.y > WORLD_HEIGHT_PIXELS - 4.0:
			position.y = 4.0
		mote["position"] = position
		mote["phase"] = float(mote["phase"]) + delta * 1.35
		_motes[index] = mote

	for index in range(_leaves.size()):
		var leaf: Dictionary = _leaves[index]
		var position: Vector2 = leaf["position"]
		var phase: float = float(leaf["phase"]) + delta * 1.8
		var drift: float = sin(phase) * 2.2
		var speed: float = float(leaf["speed"])
		position += Vector2(_wind_direction.x * speed * _wind_strength + drift, speed * 0.24) * delta
		if position.y > WORLD_HEIGHT_PIXELS or position.x < 8.0 or position.x > WORLD_WIDTH_PIXELS - 8.0:
			position = Vector2(_rng.randf_range(3.0 * 16.0, 53.0 * 16.0), _rng.randf_range(-24.0, -4.0))
		leaf["position"] = position
		leaf["phase"] = phase
		_leaves[index] = leaf

	for index in range(_fireflies.size()):
		var fly: Dictionary = _fireflies[index]
		var position: Vector2 = fly["position"]
		var velocity: Vector2 = fly["velocity"]
		var phase: float = float(fly["phase"]) + delta * 1.7
		position += (velocity + Vector2(sin(phase) * 2.0, cos(phase * 0.7) * 1.5)) * delta
		if position.x < 27.0 * 16.0 or position.x > 39.0 * 16.0:
			velocity.x *= -1.0
		if position.y < 11.0 * 16.0 or position.y > 19.0 * 16.0:
			velocity.y *= -1.0
		fly["position"] = position
		fly["velocity"] = velocity
		fly["phase"] = phase
		_fireflies[index] = fly

	if _rain_enabled:
		for index in range(_rain_particles.size()):
			var drop: Dictionary = _rain_particles[index]
			var position: Vector2 = drop["position"]
			position += Vector2(float(drop["drift"]), float(drop["speed"])) * delta
			if position.y > WORLD_HEIGHT_PIXELS + 4.0 or position.x < -4.0:
				position = Vector2(_rng.randf_range(0.0, WORLD_WIDTH_PIXELS), _rng.randf_range(-24.0, -4.0))
			drop["position"] = position
			_rain_particles[index] = drop

	if _redraw_timer >= REDRAW_INTERVAL:
		_redraw_timer = fposmod(_redraw_timer, REDRAW_INTERVAL)
		queue_redraw()


func _get_game_minutes() -> int:
	var state := get_node_or_null("/root/GameState")
	return int(state.clock_minutes) if state != null else 6 * 60


func _format_clock(total_minutes: int) -> String:
	var hour24: int = int(total_minutes / 60)
	var minute: int = total_minutes % 60
	var hour12: int = hour24 % 12
	if hour12 == 0:
		hour12 = 12
	var suffix: String = "AM" if hour24 < 12 else "PM"
	return "%d:%02d %s" % [hour12, minute, suffix]


func _daylight_at_hour(hour: float) -> float:
	if hour < 5.0:
		return 0.0
	if hour < 8.0:
		return smoothstep(5.0, 8.0, hour)
	if hour < 17.0:
		return 1.0
	if hour < 20.0:
		return 1.0 - smoothstep(17.0, 20.0, hour)
	return 0.0


func _apply_daylight_tint() -> void:
	var hour: float = float(_get_game_minutes()) / 60.0
	var night := Color(0.62, 0.68, 0.82, 1.0)
	var dawn := Color(1.0, 0.90, 0.77, 1.0)
	var dusk := Color(0.91, 0.70, 0.58, 1.0)
	var tint: Color = Color.WHITE
	if hour < 5.0:
		tint = night
	elif hour < 8.0:
		tint = night.lerp(dawn, smoothstep(5.0, 8.0, hour))
	elif hour < 17.0:
		tint = Color.WHITE
	elif hour < 20.0:
		tint = Color.WHITE.lerp(dusk, smoothstep(17.0, 20.0, hour))
	else:
		tint = dusk.lerp(night, smoothstep(20.0, 24.0, hour))

	var main_root := get_parent().get_parent() if get_parent() != null else null
	if main_root != null and main_root.has_method("apply_daylight_tint"):
		main_root.call("apply_daylight_tint")
	else:
		var world_root := get_parent() as CanvasItem
		if world_root != null:
			world_root.modulate = tint



func _on_time_changed(_minutes: int, _clock_text: String, _night: bool) -> void:
	_apply_daylight_tint()
	_emit_clock_if_changed()
	queue_redraw()


func _emit_clock_if_changed(force: bool = false) -> void:
	var current_minute := _get_game_minutes()
	if not force and current_minute == _last_game_minute:
		return
	_last_game_minute = current_minute
	clock_updated.emit(get_clock_text(), _weather)


func _draw() -> void:
	_draw_ground_details()
	_draw_cloud_shadows()
	_draw_water_ripples()
	_draw_flowers()
	_draw_leaves()
	_draw_motes()
	_draw_fireflies()
	_draw_rain()


func _draw_ground_details() -> void:
	var pebble_spots: Array[Vector2i] = [
		Vector2i(3, 11), Vector2i(17, 13), Vector2i(22, 22), Vector2i(26, 30),
		Vector2i(37, 23), Vector2i(45, 26), Vector2i(51, 19), Vector2i(8, 32),
		Vector2i(16, 29), Vector2i(42, 6), Vector2i(54, 27)
	]
	for cell in pebble_spots:
		var origin := Vector2(cell) * 16.0
		draw_rect(Rect2(origin + Vector2(5, 10), Vector2(4, 2)), Color("#596c60"))
		draw_rect(Rect2(origin + Vector2(6, 9), Vector2(2, 1)), Color("#aab39a"))
		draw_rect(Rect2(origin + Vector2(10, 11), Vector2(2, 1)), Color("#7f927b"))


func _draw_cloud_shadows() -> void:
	if _weather == "clear":
		return
	var alpha: float = 0.055 if _weather == "cloudy" else 0.075
	for index in range(3):
		var phase: float = fposmod(_time * 4.0 + float(index) * 230.0, WORLD_WIDTH_PIXELS + 160.0)
		var x: float = phase - 80.0
		var y: float = 4.0 * 16.0 + float(index) * 120.0
		var shadow := Color(0.18, 0.25, 0.28, alpha)
		draw_rect(Rect2(Vector2(x, y), Vector2(78, 17)), shadow)
		draw_rect(Rect2(Vector2(x + 13, y - 5), Vector2(48, 23)), shadow)
		draw_rect(Rect2(Vector2(x + 24, y + 17), Vector2(34, 6)), shadow)


func _draw_water_ripples() -> void:
	for index in range(5):
		var phase: float = fposmod(_time * (7.0 + float(index) * 0.4) + float(index) * 19.0, 58.0)
		var x: float = 29.0 * 16.0 + phase
		var y: float = 8.0 * 16.0 + float(index % 3) * 15.0
		var pulse: float = 0.20 + 0.24 * (0.5 + 0.5 * sin(_time * 1.6 + float(index)))
		draw_rect(Rect2(Vector2(x, y), Vector2(4, 1)), Color(0.74, 0.91, 0.87, pulse))
		draw_rect(Rect2(Vector2(x + 1, y - 1), Vector2(2, 1)), Color(0.92, 0.96, 0.78, pulse * 0.55))


func _draw_flowers() -> void:
	var flower_spots: Array[Vector2i] = [
		Vector2i(5, 15), Vector2i(18, 11), Vector2i(23, 12), Vector2i(27, 22),
		Vector2i(38, 25), Vector2i(44, 24), Vector2i(49, 16), Vector2i(7, 31),
		Vector2i(14, 33), Vector2i(31, 30)
	]
	for index in range(flower_spots.size()):
		var cell: Vector2i = flower_spots[index]
		var base := Vector2(cell) * 16.0
		var sway: int = int(round(sin(_time * 1.3 + float(index) * 1.7)))
		var petal := Color("#e6c77c") if index % 3 == 0 else (Color("#d9a6a0") if index % 3 == 1 else Color("#c7c9a0"))
		draw_rect(Rect2(base + Vector2(7, 8), Vector2(1, 6)), Color("#486b42"))
		draw_rect(Rect2(base + Vector2(4 + sway, 9), Vector2(3, 2)), Color("#6f9850"))
		draw_rect(Rect2(base + Vector2(8 + sway, 10), Vector2(3, 2)), Color("#82a856"))
		draw_rect(Rect2(base + Vector2(6 + sway, 5), Vector2(3, 2)), petal)
		draw_rect(Rect2(base + Vector2(5 + sway, 6), Vector2(1, 2)), petal.lightened(0.12))
		draw_rect(Rect2(base + Vector2(8 + sway, 6), Vector2(2, 2)), Color("#f5e3a9"))


func _draw_leaves() -> void:
	for leaf in _leaves:
		var position: Vector2 = leaf["position"]
		var phase: float = float(leaf["phase"])
		var sway: int = int(round(sin(phase) * 2.0))
		var leaf_color := Color("#a2b96a", 0.62)
		draw_rect(Rect2(position + Vector2(sway, 0), Vector2(2, 2)), leaf_color)
		draw_rect(Rect2(position + Vector2(sway + 1, 1), Vector2(2, 1)), Color("#d0bd79", 0.52))


func _draw_motes() -> void:
	var daylight: float = get_daylight_strength()
	for mote in _motes:
		var position: Vector2 = mote["position"]
		var phase: float = float(mote["phase"])
		var alpha: float = (0.12 + 0.26 * (0.5 + 0.5 * sin(phase))) * (0.25 + 0.75 * daylight)
		var tint := Color(0.91, 0.84, 0.52, alpha)
		if int(phase * 2.0) % 5 == 0:
			tint = Color(0.70, 0.86, 0.68, alpha)
		var pixel_size: int = int(mote["size"])
		draw_rect(Rect2(position, Vector2(pixel_size, pixel_size)), tint)


func _draw_fireflies() -> void:
	var night_strength: float = 1.0 - get_daylight_strength()
	if night_strength <= 0.05:
		return
	for fly in _fireflies:
		var position: Vector2 = fly["position"]
		var phase: float = float(fly["phase"])
		var alpha: float = (0.08 + 0.35 * (0.5 + 0.5 * sin(phase))) * night_strength
		draw_rect(Rect2(position - Vector2(2, 1), Vector2(5, 3)), Color(0.77, 0.86, 0.49, alpha * 0.16))
		draw_rect(Rect2(position, Vector2(2, 2)), Color(0.96, 0.89, 0.51, alpha))
		draw_rect(Rect2(position + Vector2(1, 0), Vector2(1, 1)), Color(1.0, 0.98, 0.77, alpha))


func _draw_rain() -> void:
	if not _rain_enabled:
		return
	for drop in _rain_particles:
		var position: Vector2 = drop["position"]
		draw_rect(Rect2(position, Vector2(1, 3)), Color(0.67, 0.82, 0.91, 0.62))
		draw_rect(Rect2(position + Vector2(-1, 2), Vector2(1, 1)), Color(0.82, 0.91, 0.94, 0.40))
