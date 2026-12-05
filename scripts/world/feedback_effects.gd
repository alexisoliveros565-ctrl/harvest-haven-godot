extends Node2D

## World-space pickup/action feedback. Tiny square particles and short labels
## make farming and gathering actions readable without large screen effects.

var _effects: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	z_index = 100
	_rng.seed = 20261207


func spawn_feedback(cell: Vector2i, message: String, tint: Color) -> void:
	var particles: Array[Dictionary] = []
	for index in range(7):
		var angle: float = TAU * float(index) / 7.0
		var speed: float = _rng.randf_range(12.0, 24.0)
		particles.append({
			"offset": Vector2.ZERO,
			"velocity": Vector2(cos(angle), sin(angle)) * speed + Vector2(0.0, -12.0),
			"size": _rng.randi_range(1, 2)
		})
	_effects.append({
		"position": (Vector2(cell) + Vector2(0.5, 0.5)) * 16.0,
		"message": message,
		"tint": tint,
		"elapsed": 0.0,
		"particles": particles
	})
	queue_redraw()


func get_effect_count() -> int:
	return _effects.size()


func _process(delta: float) -> void:
	for effect_index in range(_effects.size() - 1, -1, -1):
		var effect: Dictionary = _effects[effect_index]
		var elapsed: float = float(effect["elapsed"]) + delta
		effect["elapsed"] = elapsed
		var particles: Array = effect["particles"]
		for particle_index in range(particles.size()):
			var particle: Dictionary = particles[particle_index]
			var particle_offset: Vector2 = particle["offset"]
			var particle_velocity: Vector2 = particle["velocity"]
			particle_offset += particle_velocity * delta
			particle_velocity.y += 24.0 * delta
			particle["offset"] = particle_offset
			particle["velocity"] = particle_velocity
			particles[particle_index] = particle
		effect["particles"] = particles
		_effects[effect_index] = effect
		if elapsed >= 0.82:
			_effects.remove_at(effect_index)
	queue_redraw()


func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	for effect in _effects:
		var elapsed: float = float(effect["elapsed"])
		var alpha: float = clampf(1.0 - elapsed / 0.82, 0.0, 1.0)
		var origin: Vector2 = effect["position"] + Vector2(0.0, -12.0 - elapsed * 10.0)
		var message: String = str(effect["message"])
		var text_width: float = font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		var text_position := Vector2(origin.x - text_width * 0.5, origin.y - 8.0)
		var shadow := Color(0.09, 0.13, 0.09, alpha)
		draw_string(font, text_position + Vector2(1.0, 1.0), message, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 9, shadow)

		var text_tint: Color = effect["tint"]
		text_tint.a *= alpha
		draw_string(font, text_position, message, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 9, text_tint)

		var particles: Array = effect["particles"]
		for particle in particles:
			var particle_tint: Color = effect["tint"]
			particle_tint.a *= alpha
			var particle_position: Vector2 = origin + particle["offset"]
			var particle_size: int = int(particle["size"])
			draw_rect(Rect2(particle_position, Vector2(particle_size, particle_size)), particle_tint)
