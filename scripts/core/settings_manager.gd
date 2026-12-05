extends Node

## Persistent audio settings for generated sound effects and original adaptive music.

const SETTINGS_PATH: String = "user://settings.cfg"

var master_volume: float = 0.82
var sfx_volume: float = 0.78
var music_volume: float = 0.64


func _ready() -> void:
	_load_settings()
	_apply_settings()


func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	_apply_settings()
	_save_settings()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	_apply_settings()
	_save_settings()


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	_apply_settings()
	_save_settings()


func _apply_settings() -> void:
	var master_index := AudioServer.get_bus_index("Master")
	if master_index >= 0:
		AudioServer.set_bus_volume_db(master_index, linear_to_db(maxf(master_volume, 0.001)))
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.master_volume_db = linear_to_db(maxf(sfx_volume, 0.001))
		if audio.has_method("set_music_volume_db"):
			audio.call("set_music_volume_db", linear_to_db(maxf(music_volume, 0.001)))


func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	master_volume = clampf(float(config.get_value("audio", "master", master_volume)), 0.0, 1.0)
	sfx_volume = clampf(float(config.get_value("audio", "sfx", sfx_volume)), 0.0, 1.0)
	music_volume = clampf(float(config.get_value("audio", "music", music_volume)), 0.0, 1.0)


func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master", master_volume)
	config.set_value("audio", "sfx", sfx_volume)
	config.set_value("audio", "music", music_volume)
	var error := config.save(SETTINGS_PATH)
	if error != OK:
		push_warning("Harvest Haven settings could not be saved: %s" % error_string(error))
