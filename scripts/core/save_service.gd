extends Node

## Versioned JSON persistence with a temporary write and one rolling backup.
## A malformed or unsupported save is rejected; it is never silently replaced.

const SAVE_SCHEMA_VERSION: int = 1
const MAX_COINS: int = 999_999_999
const MAX_DAY: int = 2_147_483_647
const MAX_ENERGY: int = 100

@export var save_path: String = "user://harvest_haven_save.json"


func save_game() -> bool:
	var state := get_node_or_null("/root/GameState")
	if state == null or not state.has_method("export_save_data"):
		return _fail("GameState service is unavailable.")

	var payload := {
		"schema_version": SAVE_SCHEMA_VERSION,
		"game_state": state.call("export_save_data")
	}
	var temporary_path := save_path + ".tmp"
	var backup_path := save_path + ".bak"

	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return _fail("Could not open the temporary save file. Error: %s" % error_string(FileAccess.get_open_error()))

	file.store_string(JSON.stringify(payload))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		_remove_file(temporary_path)
		return _fail("Could not write the complete save file. Error: %s" % error_string(write_error))

	if FileAccess.file_exists(save_path):
		if FileAccess.file_exists(backup_path):
			var remove_error := DirAccess.remove_absolute(ProjectSettings.globalize_path(backup_path))
			if remove_error != OK:
				_remove_file(temporary_path)
				return _fail("Could not rotate the previous backup. Error: %s" % error_string(remove_error))

		var backup_error := DirAccess.rename_absolute(
			ProjectSettings.globalize_path(save_path),
			ProjectSettings.globalize_path(backup_path)
		)
		if backup_error != OK:
			_remove_file(temporary_path)
			return _fail("Could not preserve the previous save. Error: %s" % error_string(backup_error))

	var replace_error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temporary_path),
		ProjectSettings.globalize_path(save_path)
	)
	if replace_error != OK:
		if FileAccess.file_exists(backup_path):
			DirAccess.rename_absolute(
				ProjectSettings.globalize_path(backup_path),
				ProjectSettings.globalize_path(save_path)
			)
		_remove_file(temporary_path)
		return _fail("Could not finalize the new save. Error: %s" % error_string(replace_error))

	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.emit_signal("save_succeeded", save_path)
	return true


func load_game() -> bool:
	var primary_data := _read_valid_save(save_path)
	var loaded_path := save_path
	var loaded_backup := false

	if primary_data.is_empty():
		var backup_path := save_path + ".bak"
		var backup_data := _read_valid_save(backup_path)
		if backup_data.is_empty():
			return _fail("No valid save or recovery backup was found.")
		primary_data = backup_data
		loaded_path = backup_path
		loaded_backup = true

	var state := get_node_or_null("/root/GameState")
	if state == null or not state.has_method("apply_save_data"):
		return _fail("GameState service is unavailable.")

	var applied: bool = state.call("apply_save_data", primary_data["game_state"])
	if not applied:
		return _fail("The save data failed GameState validation.")

	if loaded_backup:
		_restore_primary_from_backup(primary_data)

	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.emit_signal("save_loaded", loaded_path)
	return true


func _read_valid_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}

	var text := file.get_as_text()
	file.close()

	var parser := JSON.new()
	if parser.parse(text) != OK:
		return {}
	if typeof(parser.data) != TYPE_DICTIONARY:
		return {}

	var payload: Dictionary = parser.data
	var schema_version: Variant = _as_integer(payload.get("schema_version"))
	if schema_version == null or int(schema_version) != SAVE_SCHEMA_VERSION:
		return {}
	if typeof(payload.get("game_state")) != TYPE_DICTIONARY:
		return {}

	var state_data: Dictionary = payload["game_state"]
	if not _has_valid_state_fields(state_data):
		return {}
	return payload


func _has_valid_state_fields(data: Dictionary) -> bool:
	var coins_value: Variant = _as_integer(data.get("coins"))
	var day_value: Variant = _as_integer(data.get("day"))
	var energy_value: Variant = _as_integer(data.get("energy"))

	if coins_value == null or day_value == null or energy_value == null:
		return false

	var coins: int = int(coins_value)
	var day: int = int(day_value)
	var energy: int = int(energy_value)

	if coins < 0 or coins > MAX_COINS:
		return false
	if day < 1 or day > MAX_DAY:
		return false
	if energy < 0 or energy > MAX_ENERGY:
		return false
	return true


func _as_integer(value: Variant) -> Variant:
	if typeof(value) == TYPE_INT:
		return value
	if typeof(value) != TYPE_FLOAT:
		return null

	var number: float = float(value)
	if not is_finite(number) or number != floor(number):
		return null
	return int(number)


func _restore_primary_from_backup(payload: Dictionary) -> void:
	# Rebuild primary from the validated backup so the next save cannot rotate
	# a damaged primary over the only known-good backup.
	var restore_path := save_path + ".restore"
	var file := FileAccess.open(restore_path, FileAccess.WRITE)
	if file == null:
		_fail("Loaded the backup, but could not stage primary-save recovery.")
		return

	file.store_string(JSON.stringify(payload))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		_remove_file(restore_path)
		_fail("Loaded the backup, but could not write the recovery file.")
		return

	if FileAccess.file_exists(save_path):
		var remove_error := DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
		if remove_error != OK:
			_remove_file(restore_path)
			_fail("Loaded the backup, but could not replace the damaged primary save.")
			return

	var restore_error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(restore_path),
		ProjectSettings.globalize_path(save_path)
	)
	if restore_error != OK:
		_remove_file(restore_path)
		_fail("Loaded the backup, but could not finalize primary-save recovery.")


func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fail(reason: String) -> bool:
	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.emit_signal("save_failed", reason)
	push_warning("Harvest Haven save service: " + reason)
	return false
