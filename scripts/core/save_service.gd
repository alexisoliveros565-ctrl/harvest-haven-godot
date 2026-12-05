extends Node

## Versioned JSON persistence with a temporary write and one rolling backup.
## A malformed or unsupported save is rejected; it is never silently replaced.

const SAVE_SCHEMA_VERSION: int = 1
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
	file.close()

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

	if primary_data.is_empty():
		var backup_path := save_path + ".bak"
		var backup_data := _read_valid_save(backup_path)
		if backup_data.is_empty():
			return _fail("No valid save or recovery backup was found.")
		primary_data = backup_data
		loaded_path = backup_path

	var state := get_node_or_null("/root/GameState")
	if state == null or not state.has_method("apply_save_data"):
		return _fail("GameState service is unavailable.")

	var applied: bool = state.call("apply_save_data", primary_data["game_state"])
	if not applied:
		return _fail("The save data failed GameState validation.")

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
	if typeof(payload.get("schema_version")) != TYPE_INT:
		return {}
	if payload["schema_version"] != SAVE_SCHEMA_VERSION:
		return {}
	if typeof(payload.get("game_state")) != TYPE_DICTIONARY:
		return {}

	var state_data: Dictionary = payload["game_state"]
	if not _has_valid_state_fields(state_data):
		return {}
	return payload


func _has_valid_state_fields(data: Dictionary) -> bool:
	var coins: Variant = data.get("coins")
	var day: Variant = data.get("day")
	var energy: Variant = data.get("energy")

	if typeof(coins) != TYPE_INT or typeof(day) != TYPE_INT or typeof(energy) != TYPE_INT:
		return false
	if coins < 0 or coins > 999_999_999:
		return false
	if day < 1 or day > 2_147_483_647:
		return false
	if energy < 0 or energy > 100:
		return false
	return true


func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fail(reason: String) -> bool:
	var events := get_node_or_null("/root/EventBus")
	if events != null:
		events.emit_signal("save_failed", reason)
	push_warning("Harvest Haven save service: " + reason)
	return false
