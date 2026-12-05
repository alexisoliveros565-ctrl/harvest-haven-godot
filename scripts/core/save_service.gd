extends Node

## Version 2 persistence includes shared state, inventory, and farm plots.
## A malformed or unsupported save is rejected; it is never silently replaced.

const SAVE_SCHEMA_VERSION: int = 2

@export var save_path: String = "user://harvest_haven_save.json"


func save_game() -> bool:
	var state := get_node_or_null("/root/GameState")
	var inventory := get_node_or_null("/root/Inventory")
	var farming := get_node_or_null("/root/FarmingSystem")
	if state == null or inventory == null or farming == null:
		return _fail("A required save service is unavailable.")

	var payload := {
		"schema_version": SAVE_SCHEMA_VERSION,
		"game_state": state.call("export_save_data"),
		"inventory": inventory.call("export_save_data"),
		"farming": farming.call("export_save_data")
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
			DirAccess.rename_absolute(ProjectSettings.globalize_path(backup_path), ProjectSettings.globalize_path(save_path))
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
	var inventory := get_node_or_null("/root/Inventory")
	var farming := get_node_or_null("/root/FarmingSystem")
	if state == null or inventory == null or farming == null:
		return _fail("A required load service is unavailable.")

	# All payload sections are validated before any live state changes.
	if not inventory.call("apply_save_data", primary_data["inventory"]):
		return _fail("Inventory rejected previously validated save data.")
	if not farming.call("apply_save_data", primary_data["farming"]):
		return _fail("Farming rejected previously validated save data.")
	if not state.call("apply_save_data", primary_data["game_state"]):
		return _fail("GameState rejected previously validated save data.")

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
	if parser.parse(text) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return {}
	var payload: Dictionary = parser.data
	var schema_value: Variant = _as_integer(payload.get("schema_version"))
	if schema_value == null or int(schema_value) != SAVE_SCHEMA_VERSION:
		return {}

	var state := get_node_or_null("/root/GameState")
	var inventory := get_node_or_null("/root/Inventory")
	var farming := get_node_or_null("/root/FarmingSystem")
	if state == null or inventory == null or farming == null:
		return {}
	if not state.call("validate_save_data", payload.get("game_state")):
		return {}
	if not inventory.call("validate_save_data", payload.get("inventory")):
		return {}
	if not farming.call("validate_save_data", payload.get("farming")):
		return {}
	return payload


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
