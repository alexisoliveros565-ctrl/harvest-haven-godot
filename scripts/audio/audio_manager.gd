extends Node

## Small original sound palette generated as PCM at runtime.
## No external audio files or copyrighted samples are required.

const SAMPLE_RATE: int = 22050
const PLAYER_COUNT: int = 4

var enabled: bool = true
var master_volume_db: float = -8.0
var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _next_player: int = 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 20261205
	for index in range(PLAYER_COUNT):
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer%d" % index
		player.volume_db = master_volume_db
		add_child(player)
		_players.append(player)

	_streams = {
		"ui": _make_tone(880.0, 650.0, 0.055, 0.16, 0.0),
		"till": _make_tone(155.0, 88.0, 0.115, 0.24, 0.22),
		"plant": _make_tone(470.0, 760.0, 0.12, 0.17, 0.04),
		"water": _make_tone(390.0, 125.0, 0.18, 0.22, 0.52),
		"harvest": _make_tone(660.0, 1120.0, 0.22, 0.22, 0.02),
		"chop": _make_tone(210.0, 74.0, 0.14, 0.23, 0.32),
		"coin": _make_tone(760.0, 1260.0, 0.17, 0.18, 0.0),
		"sleep": _make_tone(330.0, 520.0, 0.36, 0.18, 0.01),
		"footstep": _make_tone(105.0, 72.0, 0.05, 0.075, 0.36)
	}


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
