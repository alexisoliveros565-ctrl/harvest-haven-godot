extends CanvasModulate

## Shared day/night ambient tint with a few warm pixel lights.
## Real-time shadows and per-sprite normal maps are intentionally omitted on mobile.

const MAX_LIGHTS: int = 4
const LIGHT_TEXTURE_SIZE: int = 32

var _lights: Array[PointLight2D] = []
var _light_texture: Texture2D
var _current_world: Node2D


func _ready() -> void:
	_light_texture = _make_light_texture()
	var events := get_node_or_null("/root/EventBus")
	if events != null and events.has_signal("time_changed") and not events.is_connected("time_changed", _on_time_changed):
		events.connect("time_changed", _on_time_changed)
	_sync_night_lights()


func set_world(world: Node2D) -> void:
	_current_world = world
	_lights.clear()
	if not is_instance_valid(_current_world):
		return
	var candidates := _current_world.find_children("*", "AnimatedSprite2D", true, false)
	for candidate in candidates:
		var sprite := candidate as AnimatedSprite2D
		if sprite == null or not _is_light_source(sprite):
			continue
		var existing := sprite.get_node_or_null("PixelGlow") as PointLight2D
		if existing != null:
			_lights.append(existing)
		else:
			var light := PointLight2D.new()
			light.name = "PixelGlow"
			light.texture = _light_texture
			light.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			light.texture_scale = 3.25
			light.color = Color(1.0, 0.72, 0.43, 1.0)
			light.energy = 0.62
			light.shadow_enabled = false
			light.position = Vector2.ZERO
			sprite.add_child(light)
			_lights.append(light)
		if _lights.size() >= MAX_LIGHTS:
			break
	_sync_night_lights()


func set_ambient_tint(tint: Color) -> void:
	color = tint


func get_light_count() -> int:
	return _lights.size()


func get_active_light_count() -> int:
	var active := 0
	for light in _lights:
		if is_instance_valid(light) and light.enabled:
			active += 1
	return active


func _is_light_source(sprite: AnimatedSprite2D) -> bool:
	var source_name := str(sprite.name).to_lower()
	if sprite.get_parent() != null:
		source_name += " " + str(sprite.get_parent().name).to_lower()
	return source_name.contains("torch") or source_name.contains("campfire") or source_name.contains("lamp") or source_name.contains("lantern")


func _make_light_texture() -> Texture2D:
	var image := Image.create(LIGHT_TEXTURE_SIZE, LIGHT_TEXTURE_SIZE, false, Image.FORMAT_RGBA8)
	var center := Vector2((LIGHT_TEXTURE_SIZE - 1) * 0.5, (LIGHT_TEXTURE_SIZE - 1) * 0.5)
	var radius: float = center.length()
	for y in range(LIGHT_TEXTURE_SIZE):
		for x in range(LIGHT_TEXTURE_SIZE):
			var distance: float = Vector2(float(x), float(y)).distance_to(center) / radius
			var falloff := clampf(1.0 - distance, 0.0, 1.0)
			var alpha := pow(falloff, 1.7) * 0.82
			image.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	return ImageTexture.create_from_image(image)


func _sync_night_lights() -> void:
	var state := get_node_or_null("/root/GameState")
	var night := bool(state.call("is_night")) if state != null else false
	for light in _lights:
		if is_instance_valid(light):
			light.enabled = night


func _on_time_changed(_minutes: int, _clock_text: String, _night: bool) -> void:
	_sync_night_lights()
