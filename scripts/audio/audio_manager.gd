extends Node

## Generated gameplay sound palette plus a curated CC0 Kenney UI sound subset.
## Procedural music and gameplay fallback sounds remain local to this project.

const SAMPLE_RATE: int = 22050
const MUSIC_SAMPLE_RATE: int = 11025
const MUSIC_BPM: float = 80.0
const PLAYER_COUNT: int = 4

const KENNEY_UI_SFX: Dictionary = {
	"ui": preload("res://assets/third_party/kenney_interface_sounds/click_001.wav"),
	"ui_open": preload("res://assets/third_party/kenney_interface_sounds/open_001.wav"),
	"ui_cancel": preload("res://assets/third_party/kenney_interface_sounds/back_001.wav"),
	"ui_hover": preload("res://assets/third_party/kenney_interface_sounds/select_007.wav"),
	"ui_close": preload("res://assets/third_party/kenney_interface_sounds/close_001.wav"),
	"ui_confirm": preload("res://assets/third_party/kenney_interface_sounds/confirmation_001.wav"),
	"ui_error": preload("res://assets/third_party/kenney_interface_sounds/error_001.wav"),
	"ui_toggle": preload("res://assets/third_party/kenney_interface_sounds/toggle_001.wav")
}


var enabled: bool = true
var master_volume_db: float = -8.0
var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _next_player: int = 0
var _rng := RandomNumberGenerator.new()
var music_enabled: bool = true
var music_volume_db: float = -13.0
var _music_player: AudioStreamPlayer
var _music_streams: Dictionary = {}
var _current_music_track: String = ""
var _music_tween: Tween


func _ready() -> void:
	_rng.seed = 20261205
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
	for effect_name in KENNEY_UI_SFX:
		var external_stream := KENNEY_UI_SFX[effect_name] as AudioStream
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
	play_music("night" if night else "day", 1.6)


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
