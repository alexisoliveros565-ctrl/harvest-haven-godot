extends Node

## Version 3 persistence includes shared state, inventory, crops, and gatherable nodes.

const SAVE_SCHEMA_VERSION: int = 3
@export var save_path: String = "user://harvest_haven_save.json"


func save_game() -> bool:
	var service_paths := {
		"game_state": "/root/GameState",
		"inventory": "/root/Inventory",
		"farming": "/root/FarmingSystem",
		"gathering": "/root/GatheringSystem"
	}
	var payload := {"schema_version": SAVE_SCHEMA_VERSION}
	for section in service_paths:
		var service: Node = get_node_or_null(service_paths[section])
		if service == null or not service.has_method("export_save_data"):
			return _fail("A required save service is unavailable: " + section)
		payload[section] = service.call("export_save_data")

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
		var backup_error := DirAccess.rename_absolute(ProjectSettings.globalize_path(save_path), ProjectSettings.globalize_path(backup_path))
		if backup_error != OK:
			_remove_file(temporary_path)
			return _fail("Could not preserve the previous save. Error: %s" % error_string(backup_error))

	var replace_error := DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary_path), ProjectSettings.globalize_path(save_path))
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
	var payload := _read_valid_save(save_path)
	var loaded_path := save_path
	var loaded_backup := false
	if payload.is_empty():
		loaded_path = save_path + ".bak"
		payload = _read_valid_save(loaded_path)
		loaded_backup = true
	if payload.is_empty():
		return _fail("No valid save or recovery backup was found.")

	# All sections are validated before any service mutates live state.
	for section in ["inventory", "farming", "gathering", "game_state"]:
		var service_path := str({
			"inventory": "/root/Inventory",
			"farming": "/root/FarmingSystem",
			"gathering": "/root/GatheringSystem",
			"game_state": "/root/GameState"
		}[section])
		var service := get_node_or_null(service_path)
		if service == null or not service.call("apply_save_data", payload[section]):
			return _fail("The save section could not be restored: " + section)

	if loaded_backup:
		_restore_primary_from_backup(payload)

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
	var raw := file.get_as_text()
	file.close()
	var parser := JSON.new()
	if parser.parse(raw) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return {}
	var payload: Dictionary = parser.data
	var schema_value: Variant = _as_integer(payload.get("schema_version"))
	if schema_value == null or int(schema_value) != SAVE_SCHEMA_VERSION:
		return {}

	var services := {
		"game_state": "/root/GameState",
		"inventory": "/root/Inventory",
		"farming": "/root/FarmingSystem",
		"gathering": "/root/GatheringSystem"
	}
	for section in services:
		var service := get_node_or_null(services[section])
		if service == null or not service.has_method("validate_save_data"):
			return {}
		if not service.call("validate_save_data", payload.get(section)):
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
	var restore_error := DirAccess.rename_absolute(ProjectSettings.globalize_path(restore_path), ProjectSettings.globalize_path(save_path))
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
