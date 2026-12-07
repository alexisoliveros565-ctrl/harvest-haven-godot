extends Node

## Generated gameplay sound palette plus a curated CC0 Kenney UI sound subset.
## Procedural music and gameplay fallback sounds remain local to this project.

const SAMPLE_RATE: int = 22050
const MUSIC_SAMPLE_RATE: int = 11025
const MUSIC_BPM: float = 80.0
const PLAYER_COUNT: int = 4
const AMBIENCE_SAMPLE_RATE: int = 8000
const AMBIENCE_LOOP_SECONDS: float = 4.0
const AMBIENCE_FADE_DB: float = -44.0
const VALID_WORLD_ZONES: Array[String] = ["harvest_farm", "bluebell_village", "whispering_woods", "bluebell_lake", "stonefall_mine"]

const KENNEY_UI_SFX_PATHS: Dictionary = {
	"ui": "res://assets/third_party/kenney_interface_sounds/click_001.wav",
	"ui_open": "res://assets/third_party/kenney_interface_sounds/open_001.wav",
	"ui_cancel": "res://assets/third_party/kenney_interface_sounds/back_001.wav",
	"ui_hover": "res://assets/third_party/kenney_interface_sounds/select_007.wav",
	"ui_close": "res://assets/third_party/kenney_interface_sounds/close_001.wav",
	"ui_confirm": "res://assets/third_party/kenney_interface_sounds/confirmation_001.wav",
	"ui_error": "res://assets/third_party/kenney_interface_sounds/error_001.wav",
	"ui_toggle": "res://assets/third_party/kenney_interface_sounds/toggle_001.wav"
}


var enabled: bool = true
var master_volume_db: float = -8.0
var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _kenney_ui_sfx: Dictionary = {}
var _next_player: int = 0
var _rng := RandomNumberGenerator.new()
var music_enabled: bool = true
var music_volume_db: float = -13.0
var _music_player: AudioStreamPlayer
var _music_streams: Dictionary = {}
var _current_music_track: String = ""
var _music_tween: Tween
var ambience_enabled: bool = true
var _ambience_wind_player: AudioStreamPlayer
var _ambience_detail_player: AudioStreamPlayer
var _ambience_rain_player: AudioStreamPlayer
var _ambience_streams: Dictionary = {}
var _ambience_tweens: Dictionary = {}
var _current_zone_id: String = ""
var _current_weather_name: String = "clear"
var _current_night: bool = false


func _load_kenney_ui_sfx() -> void:
	_kenney_ui_sfx.clear()
	for sound_name in KENNEY_UI_SFX_PATHS:
		var stream := load(str(KENNEY_UI_SFX_PATHS[sound_name])) as AudioStream
		if stream != null:
			_kenney_ui_sfx[str(sound_name)] = stream


func _ready() -> void:
	_rng.seed = 20261205
	_load_kenney_ui_sfx()
	for index in range(PLAYER_COUNT):
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer%d" % index
		player.volume_db = master_volume_db
		add_child(player)
		_players.append(player)

	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.volume_db = -40.0
	add_child(_music_player)
	_music_streams = {}
	_ambience_wind_player = AudioStreamPlayer.new()
	_ambience_wind_player.name = "AmbienceWindPlayer"
	_ambience_wind_player.volume_db = AMBIENCE_FADE_DB
	add_child(_ambience_wind_player)
	_ambience_detail_player = AudioStreamPlayer.new()
	_ambience_detail_player.name = "AmbienceDetailPlayer"
	_ambience_detail_player.volume_db = AMBIENCE_FADE_DB
	add_child(_ambience_detail_player)
	_ambience_rain_player = AudioStreamPlayer.new()
	_ambience_rain_player.name = "AmbienceRainPlayer"
	_ambience_rain_player.volume_db = AMBIENCE_FADE_DB
	add_child(_ambience_rain_player)
	var events := get_node_or_null("/root/EventBus")
	if events != null and not events.is_connected("time_changed", _on_time_changed):
		events.connect("time_changed", _on_time_changed)

	_streams = {
		"ui": _make_tone(880.0, 650.0, 0.055, 0.16, 0.0),
		"ui_open": _make_tone(440.0, 720.0, 0.105, 0.13, 0.0),
		"ui_cancel": _make_tone(560.0, 330.0, 0.095, 0.12, 0.0),
		"ui_hover": _make_tone(1180.0, 1420.0, 0.030, 0.055, 0.0),
		"till": _make_tone(155.0, 88.0, 0.115, 0.24, 0.22),
		"plant": _make_tone(470.0, 760.0, 0.12, 0.17, 0.04),
		"water": _make_tone(390.0, 125.0, 0.18, 0.22, 0.52),
		"harvest": _make_tone(660.0, 1120.0, 0.22, 0.22, 0.02),
		"chop": _make_tone(210.0, 74.0, 0.14, 0.23, 0.32),
		"coin": _make_tone(760.0, 1260.0, 0.17, 0.18, 0.0),
		"sleep": _make_tone(330.0, 520.0, 0.36, 0.18, 0.01),
		"footstep": _make_tone(105.0, 72.0, 0.05, 0.075, 0.36)
	}
	for effect_name in _kenney_ui_sfx:
		var external_stream := _kenney_ui_sfx[effect_name] as AudioStream
		if external_stream != null:
			_streams[effect_name] = external_stream



func play_music(track_name: String, fade_seconds: float = 0.75) -> void:
	if not music_enabled or _music_player == null:
		return
	if not _music_streams.has(track_name):
		if not ["title", "day", "night"].has(track_name):
			return
		_music_streams[track_name] = _make_music_stream(track_name)
	if _current_music_track == track_name and _music_player.playing:
		return
	_current_music_track = track_name
	if _music_tween != null and _music_tween.is_running():
		_music_tween.kill()
	if _music_player.playing and fade_seconds > 0.0:
		_music_tween = create_tween()
		_music_tween.tween_property(_music_player, "volume_db", -36.0, fade_seconds * 0.5)
		_music_tween.tween_callback(func() -> void:
			_music_player.stop()
			_music_player.stream = _music_streams[track_name] as AudioStream
			_music_player.volume_db = -36.0
			_music_player.play()
		)
		_music_tween.tween_property(_music_player, "volume_db", music_volume_db, fade_seconds * 0.5)
	else:
		_music_player.stop()
		_music_player.stream = _music_streams[track_name] as AudioStream
		_music_player.volume_db = music_volume_db
		_music_player.play()


func set_music_enabled(value: bool) -> void:
	music_enabled = value
	if not music_enabled and _music_player != null:
		_music_player.stop()
	elif music_enabled and not _current_music_track.is_empty():
		play_music(_current_music_track)


func set_music_volume_db(value: float) -> void:
	music_volume_db = clampf(value, -40.0, 0.0)
	if _music_player != null and _music_player.playing:
		_music_player.volume_db = music_volume_db


func _on_time_changed(_minutes: int, _clock_text: String, night: bool) -> void:
	_current_night = night
	play_music("night" if night else "day", 1.6)
	_refresh_ambience(1.2)


func set_world_context(zone_id: String, night: bool, weather_name: String = "clear", fade_seconds: float = 1.0) -> void:
	if not VALID_WORLD_ZONES.has(zone_id):
		return
	_current_zone_id = zone_id
	_current_night = night
	_current_weather_name = weather_name if ["clear", "cloudy", "rain"].has(weather_name) else "clear"
	_refresh_ambience(fade_seconds)


func set_weather_context(weather_name: String, fade_seconds: float = 0.8) -> void:
	_current_weather_name = weather_name if ["clear", "cloudy", "rain"].has(weather_name) else "clear"
	_refresh_ambience(fade_seconds)


func set_ambience_enabled(value: bool, fade_seconds: float = 0.5) -> void:
	ambience_enabled = value
	_refresh_ambience(fade_seconds)


func get_ambience_state() -> Dictionary:
	return {
		"zone_id": _current_zone_id,
		"weather": _current_weather_name,
		"night": _current_night,
		"wind_playing": _ambience_wind_player != null and _ambience_wind_player.playing,
		"detail_playing": _ambience_detail_player != null and _ambience_detail_player.playing,
		"rain_playing": _ambience_rain_player != null and _ambience_rain_player.playing,
		"layer_count": get_ambience_layer_count()
	}


func get_ambience_layer_count() -> int:
	var count: int = 0
	for player in [_ambience_wind_player, _ambience_detail_player, _ambience_rain_player]:
		if player != null and player.playing:
			count += 1
	return count


func _refresh_ambience(fade_seconds: float) -> void:
	if _ambience_wind_player == null or _ambience_detail_player == null or _ambience_rain_player == null:
		return
	if not ambience_enabled or _current_zone_id.is_empty():
		_fade_ambience_layer("wind", _ambience_wind_player, null, AMBIENCE_FADE_DB, fade_seconds)
		_fade_ambience_layer("detail", _ambience_detail_player, null, AMBIENCE_FADE_DB, fade_seconds)
		_fade_ambience_layer("rain", _ambience_rain_player, null, AMBIENCE_FADE_DB, fade_seconds)
		return
	var wind_stream := _get_ambience_stream("wind", "", false)
	var detail_stream := _get_ambience_stream("detail", _current_zone_id, _current_night)
	var rain_stream: AudioStreamWAV = _get_ambience_stream("rain", "", false) if _current_weather_name == "rain" else null
	_fade_ambience_layer("wind", _ambience_wind_player, wind_stream, -27.0, fade_seconds)
	_fade_ambience_layer("detail", _ambience_detail_player, detail_stream, -31.0, fade_seconds)
	_fade_ambience_layer("rain", _ambience_rain_player, rain_stream, -28.0, fade_seconds)


func _fade_ambience_layer(key: String, player: AudioStreamPlayer, stream: AudioStream, target_db: float, fade_seconds: float) -> void:
	var previous_tween := _ambience_tweens.get(key) as Tween
	if previous_tween != null and previous_tween.is_running():
		previous_tween.kill()
	if stream == null:
		if not player.playing:
			player.volume_db = AMBIENCE_FADE_DB
			return
		if fade_seconds <= 0.0:
			player.stop()
			player.volume_db = AMBIENCE_FADE_DB
			return
		var stop_tween := create_tween()
		_ambience_tweens[key] = stop_tween
		stop_tween.tween_property(player, "volume_db", AMBIENCE_FADE_DB, fade_seconds)
		stop_tween.tween_callback(func() -> void:
			player.stop()
		)
		return
	if player.playing and player.stream == stream:
		if fade_seconds <= 0.0:
			player.volume_db = target_db
		else:
			var adjust_tween := create_tween()
			_ambience_tweens[key] = adjust_tween
			adjust_tween.tween_property(player, "volume_db", target_db, fade_seconds)
		return
	var tween := create_tween()
	_ambience_tweens[key] = tween
	if player.playing and fade_seconds > 0.0:
		tween.tween_property(player, "volume_db", AMBIENCE_FADE_DB, fade_seconds * 0.5)
		tween.tween_callback(func() -> void:
			player.stop()
			player.stream = stream
			player.volume_db = AMBIENCE_FADE_DB
			player.play()
		)
		tween.tween_property(player, "volume_db", target_db, fade_seconds * 0.5)
	else:
		player.stop()
		player.stream = stream
		player.volume_db = AMBIENCE_FADE_DB if fade_seconds > 0.0 else target_db
		player.play()
		if fade_seconds > 0.0:
			tween.tween_property(player, "volume_db", target_db, fade_seconds)


func _get_ambience_stream(layer_name: String, zone_id: String, night: bool) -> AudioStreamWAV:
	var key: String = "%s|%s|%s" % [layer_name, zone_id, "night" if night else "day"]
	if not _ambience_streams.has(key):
		_ambience_streams[key] = _make_ambience_stream(layer_name, zone_id, night, key)
	return _ambience_streams[key] as AudioStreamWAV


func _make_ambience_stream(layer_name: String, zone_id: String, night: bool, seed_key: String) -> AudioStreamWAV:
	var sample_count: int = roundi(float(AMBIENCE_SAMPLE_RATE) * AMBIENCE_LOOP_SECONDS)
	var samples := PackedFloat32Array()
	samples.resize(sample_count)
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(seed_key.hash()) + 913
	var filtered_noise: float = 0.0
	var phase_offset: float = rng.randf_range(0.0, TAU)
	var noise_filter: float = 0.14 if layer_name == "wind" else (0.62 if layer_name == "rain" else 0.12)
	for index in range(sample_count):
		var time_value: float = float(index) / float(AMBIENCE_SAMPLE_RATE)
		var noise_value: float = rng.randf_range(-1.0, 1.0)
		filtered_noise = lerpf(filtered_noise, noise_value, noise_filter)
		var sample: float = 0.0
		match layer_name:
			"wind":
				sample = filtered_noise * 0.13
				sample += sin(TAU * 0.31 * time_value + phase_offset) * 0.035
				sample += sin(TAU * 0.53 * time_value + phase_offset * 0.6) * 0.022
			"rain":
				var ripple: float = 0.5 + 0.5 * sin(TAU * 0.19 * time_value + phase_offset)
				sample = filtered_noise * 0.19
				sample += sin(TAU * 390.0 * time_value + sin(time_value * 1.4)) * (0.008 + ripple * 0.007)
			"detail":
				match zone_id:
					"harvest_farm":
						var bird_phase: float = fposmod(time_value * (0.58 if not night else 0.34) + phase_offset, 1.0)
						var bird_envelope: float = exp(-absf(bird_phase - 0.16) * 26.0) + exp(-absf(bird_phase - 0.25) * 34.0)
						var bird_frequency: float = 1560.0 if not night else 920.0
						sample = sin(TAU * (bird_frequency + bird_phase * 480.0) * time_value) * bird_envelope * (0.045 if not night else 0.025)
						sample += filtered_noise * 0.025
					"bluebell_village":
						var bustle: float = 0.5 + 0.5 * sin(TAU * 0.28 * time_value + phase_offset)
						sample = sin(TAU * 196.0 * time_value) * 0.018
						sample += sin(TAU * 247.0 * time_value + 0.4) * 0.013
						sample += filtered_noise * (0.025 + bustle * 0.012)
					"whispering_woods":
						var insect_pulse: float = pow(maxf(0.0, sin(TAU * (3.1 if night else 2.0) * time_value)), 7.0)
						var insect_frequency: float = 1880.0 if night else 1420.0
						sample = sin(TAU * insect_frequency * time_value) * insect_pulse * (0.035 if night else 0.018)
						sample += filtered_noise * 0.03
					"bluebell_lake":
						var water_swell: float = 0.5 + 0.5 * sin(TAU * 0.17 * time_value + phase_offset)
						sample = sin(TAU * 122.0 * time_value) * (0.028 + water_swell * 0.012)
						sample += sin(TAU * 244.0 * time_value + 0.8) * 0.012
						sample += filtered_noise * 0.04
					"stonefall_mine":
						var rumble: float = 0.5 + 0.5 * sin(TAU * 0.11 * time_value + phase_offset)
						sample = sin(TAU * 54.0 * time_value) * 0.045
						sample += sin(TAU * 82.0 * time_value + 0.7) * 0.022
						sample += filtered_noise * (0.04 + rumble * 0.015)
					_:
						sample = filtered_noise * 0.02
		var fade_in: float = clampf(time_value / 0.18, 0.0, 1.0)
		var fade_out: float = clampf((AMBIENCE_LOOP_SECONDS - time_value) / 0.18, 0.0, 1.0)
		samples[index] = clampf(sample * minf(fade_in, fade_out), -0.85, 0.85)
	var crossfade_samples: int = mini(900, int(sample_count / 8))
	for index in range(crossfade_samples):
		var blend: float = smoothstep(0.0, 1.0, float(index) / float(maxi(1, crossfade_samples - 1)))
		var tail_index: int = sample_count - crossfade_samples + index
		var joined_sample: float = lerpf(samples[tail_index], samples[index], blend)
		samples[tail_index] = joined_sample
		samples[index] = joined_sample
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for index in range(sample_count):
		var pcm: int = clampi(roundi(samples[index] * 20000.0), -32768, 32767)
		var unsigned_pcm: int = pcm if pcm >= 0 else 65536 + pcm
		bytes[index * 2] = unsigned_pcm & 0xff
		bytes[index * 2 + 1] = (unsigned_pcm >> 8) & 0xff
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = AMBIENCE_SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = sample_count
	return stream


func _make_music_stream(track_name: String) -> AudioStreamWAV:
	var chords: Array[Array]
	var melody: Array[int]
	match track_name:
		"title":
			chords = [[48, 55, 59, 64], [45, 52, 55, 59], [41, 48, 52, 57], [43, 50, 54, 59]]
			melody = [72, 76, 79, 76, 74, 72, 71, 67, 69, 72, 76, 79, 76, 74, 72, 71]
		"night":
			chords = [[45, 52, 57, 60], [41, 48, 53, 57], [48, 55, 60, 64], [43, 50, 55, 59]]
			melody = [72, 69, 67, 64, 69, 72, 76, 72, 67, 72, 74, 76, 74, 72, 69, 67]
		_:
			chords = [[55, 62, 66, 69], [50, 57, 62, 66], [52, 59, 62, 67], [48, 55, 60, 64]]
			melody = [74, 78, 81, 78, 76, 74, 71, 74, 76, 79, 83, 79, 78, 76, 74, 71]

	var beat_seconds: float = 60.0 / MUSIC_BPM
	var duration: float = beat_seconds * 16.0
	var sample_count: int = roundi(float(MUSIC_SAMPLE_RATE) * duration)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)

	for index in range(sample_count):
		var time_value: float = float(index) / float(MUSIC_SAMPLE_RATE)
		var beat_position: float = time_value / beat_seconds
		var beat_index: int = int(floor(beat_position)) % 16
		var bar_index: int = int(floor(float(beat_index) / 4.0)) % 4
		var chord: Array = chords[bar_index]
		var local_beat: float = fposmod(beat_position, 1.0)
		var local_eighth: float = fposmod(beat_position * 2.0, 1.0)
		var root_frequency: float = _music_frequency(int(chord[0]) - 12)
		var third_frequency: float = _music_frequency(int(chord[1]))
		var fifth_frequency: float = _music_frequency(int(chord[2]))
		var pad: float = sin(TAU * _music_frequency(int(chord[0])) * time_value) * 0.55
		pad += sin(TAU * third_frequency * time_value) * 0.25
		pad += sin(TAU * fifth_frequency * time_value) * 0.20
		var bass_envelope: float = exp(-local_beat * 8.0)
		var bass: float = sin(TAU * root_frequency * time_value) * bass_envelope
		var arp_slot: int = int(floor(beat_position * 2.0)) % 4
		var arp_frequency: float = _music_frequency(int(chord[arp_slot]))
		var arp: float = sin(TAU * arp_frequency * time_value) * exp(-local_eighth * 9.0)
		var lead_frequency: float = _music_frequency(melody[beat_index])
		var lead: float = sin(TAU * lead_frequency * time_value) * exp(-local_beat * (3.8 if track_name != "night" else 2.9))
		lead += sin(TAU * lead_frequency * 2.0 * time_value) * 0.18 * exp(-local_beat * 5.0)
		var sample: float = pad * (0.11 if track_name == "night" else 0.085)
		sample += bass * (0.10 if track_name != "night" else 0.065)
		sample += arp * (0.13 if track_name == "day" else 0.09)
		sample += lead * (0.14 if track_name == "title" else (0.10 if track_name == "day" else 0.07))
		if track_name == "day":
			sample += sin(TAU * _music_frequency(86 + (bar_index % 3) * 2) * time_value) * 0.012 * exp(-local_eighth * 8.0)
		elif track_name == "night":
			sample += sin(TAU * _music_frequency(84 + (bar_index % 2) * 3) * time_value) * 0.009 * exp(-local_eighth * 7.0)
		var fade_in: float = clampf(time_value / 0.08, 0.0, 1.0)
		var fade_out: float = clampf((duration - time_value) / 0.08, 0.0, 1.0)
		sample *= minf(fade_in, fade_out)
		var pcm: int = clampi(roundi(sample * 15000.0), -32768, 32767)
		var unsigned_pcm: int = pcm if pcm >= 0 else 65536 + pcm
		bytes[index * 2] = unsigned_pcm & 0xff
		bytes[index * 2 + 1] = (unsigned_pcm >> 8) & 0xff

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MUSIC_SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = sample_count
	return stream


func _music_frequency(midi_note: int) -> float:
	return 440.0 * pow(2.0, float(midi_note - 69) / 12.0)


func has_sfx(effect_name: String) -> bool:
	return _streams.has(effect_name)


func play_sfx(effect_name: String) -> void:
	if not enabled or not _streams.has(effect_name) or _players.is_empty():
		return
	var player: AudioStreamPlayer = _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	player.stop()
	player.stream = _streams[effect_name] as AudioStream
	player.volume_db = master_volume_db
	player.play()


func set_sound_enabled(value: bool) -> void:
	enabled = value
	if not enabled:
		for player in _players:
			player.stop()


func _make_tone(
	start_frequency: float,
	end_frequency: float,
	duration: float,
	amplitude: float,
	noise_mix: float
) -> AudioStreamWAV:
	var sample_count: int = maxi(1, roundi(float(SAMPLE_RATE) * duration))
	var sample_bytes := PackedByteArray()
	sample_bytes.resize(sample_count * 2)
	for index in range(sample_count):
		var time_ratio: float = float(index) / float(sample_count)
		var phase: float = TAU * duration * (
			start_frequency * time_ratio
			+ (end_frequency - start_frequency) * time_ratio * time_ratio * 0.5
		)
		var tone_sample: float = sin(phase)
		var noise_sample: float = _rng.randf_range(-1.0, 1.0)
		var envelope: float = pow(1.0 - time_ratio, 1.8)
		var sample: float = lerpf(tone_sample, noise_sample, clampf(noise_mix, 0.0, 1.0))
		sample *= envelope * amplitude
		var signed_sample: int = clampi(roundi(sample * 32767.0), -32768, 32767)
		var unsigned_sample: int = signed_sample if signed_sample >= 0 else 65536 + signed_sample
		sample_bytes[index * 2] = unsigned_sample & 0xff
		sample_bytes[index * 2 + 1] = (unsigned_sample >> 8) & 0xff

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = sample_bytes
	return stream
