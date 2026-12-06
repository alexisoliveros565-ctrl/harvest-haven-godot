extends Node2D

## World-space pickup/action feedback with a fixed, reusable pixel-particle pool.

const MAX_EFFECTS: int = 12
const PARTICLES_PER_EFFECT: int = 7
const EFFECT_LIFETIME: float = 0.82
const PARTICLE_GRAVITY: float = 24.0

var _effects: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	z_index = 100
	_rng.seed = 20261207
	for effect_index in range(MAX_EFFECTS):
		var offsets: Array[Vector2] = []
		offsets.resize(PARTICLES_PER_EFFECT)
		var velocities: Array[Vector2] = []
		velocities.resize(PARTICLES_PER_EFFECT)
		var sizes: Array[int] = []
		sizes.resize(PARTICLES_PER_EFFECT)
		_effects.append({
			"active": false,
			"position": Vector2.ZERO,
			"message": "",
			"tint": Color.WHITE,
			"elapsed": 0.0,
			"offsets": offsets,
			"velocities": velocities,
			"sizes": sizes
		})


func spawn_feedback(cell: Vector2i, message: String, tint: Color) -> void:
	if _effects.is_empty():
		return
	var slot_index: int = _find_reusable_slot()
	var effect: Dictionary = _effects[slot_index]
	var offsets: Array = effect["offsets"]
	var velocities: Array = effect["velocities"]
	var sizes: Array = effect["sizes"]
	for particle_index in range(PARTICLES_PER_EFFECT):
		var angle: float = TAU * float(particle_index) / float(PARTICLES_PER_EFFECT)
		var speed: float = _rng.randf_range(12.0, 24.0)
		offsets[particle_index] = Vector2.ZERO
		velocities[particle_index] = Vector2(cos(angle), sin(angle)) * speed + Vector2(0.0, -12.0)
		sizes[particle_index] = _rng.randi_range(1, 2)
	effect["active"] = true
	effect["position"] = (Vector2(cell) + Vector2(0.5, 0.5)) * 16.0
	effect["message"] = message
	effect["tint"] = tint
	effect["elapsed"] = 0.0
	_effects[slot_index] = effect
	queue_redraw()


func _find_reusable_slot() -> int:
	var oldest_index: int = 0
	var oldest_elapsed: float = -1.0
	for index in range(_effects.size()):
		var effect: Dictionary = _effects[index]
		if not bool(effect["active"]):
			return index
		var elapsed: float = float(effect["elapsed"])
		if elapsed > oldest_elapsed:
			oldest_elapsed = elapsed
			oldest_index = index
	return oldest_index


func get_effect_count() -> int:
	var active_count: int = 0
	for effect in _effects:
		if bool(effect["active"]):
			active_count += 1
	return active_count


func get_pool_capacity() -> int:
	return _effects.size()


func get_active_particle_count() -> int:
	return get_effect_count() * PARTICLES_PER_EFFECT


func _process(delta: float) -> void:
	var had_active_effect: bool = false
	for effect_index in range(_effects.size() - 1, -1, -1):
		var effect: Dictionary = _effects[effect_index]
		if not bool(effect["active"]):
			continue
		had_active_effect = true
		var elapsed: float = float(effect["elapsed"]) + delta
		if elapsed >= EFFECT_LIFETIME:
			effect["active"] = false
			effect["elapsed"] = 0.0
			_effects[effect_index] = effect
			continue
		effect["elapsed"] = elapsed
		var offsets: Array = effect["offsets"]
		var velocities: Array = effect["velocities"]
		for particle_index in range(PARTICLES_PER_EFFECT):
			var particle_offset: Vector2 = offsets[particle_index]
			var particle_velocity: Vector2 = velocities[particle_index]
			particle_offset += particle_velocity * delta
			particle_velocity.y += PARTICLE_GRAVITY * delta
			offsets[particle_index] = particle_offset
			velocities[particle_index] = particle_velocity
		_effects[effect_index] = effect
	if had_active_effect:
		queue_redraw()


func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	for effect in _effects:
		if not bool(effect["active"]):
			continue
		var elapsed: float = float(effect["elapsed"])
		var alpha: float = clampf(1.0 - elapsed / EFFECT_LIFETIME, 0.0, 1.0)
		var origin: Vector2 = effect["position"] + Vector2(0.0, -12.0 - elapsed * 10.0)
		var message: String = str(effect["message"])
		var text_width: float = font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		var text_position := Vector2(origin.x - text_width * 0.5, origin.y - 8.0)
		var shadow := Color(0.09, 0.13, 0.09, alpha)
		draw_string(font, text_position + Vector2(1.0, 1.0), message, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 9, shadow)
		var text_tint: Color = effect["tint"]
		text_tint.a *= alpha
		draw_string(font, text_position, message, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 9, text_tint)
		var offsets: Array = effect["offsets"]
		var sizes: Array = effect["sizes"]
		for particle_index in range(PARTICLES_PER_EFFECT):
			var particle_tint: Color = effect["tint"]
			particle_tint.a *= alpha
			var particle_position: Vector2 = origin + offsets[particle_index]
			var particle_size: int = int(sizes[particle_index])
			draw_rect(Rect2(particle_position, Vector2(particle_size, particle_size)), particle_tint)
