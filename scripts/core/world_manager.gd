extends Node

## Owns the list of player-created worlds and routes the save service to the
## selected world. Existing pre-menu saves are surfaced as "Old Farm".

const WORLDS_ROOT: String = "user://worlds"
const LEGACY_SAVE_PATH: String = "user://harvest_haven_save.json"
const WORLD_FORMAT_VERSION: int = 1

var current_world_id: String = ""
var current_world_name: String = ""
var current_world_seed: int = 20261205


func _ready() -> void:
	randomize()
	_ensure_world_directory()
	_migrate_legacy_save()


func _ensure_world_directory() -> bool:
	var absolute_path := ProjectSettings.globalize_path(WORLDS_ROOT)
	var error := DirAccess.make_dir_recursive_absolute(absolute_path)
	return error == OK or error == ERR_ALREADY_EXISTS


func list_worlds() -> Array[Dictionary]:
	_ensure_world_directory()
	_migrate_legacy_save()
	var worlds: Array[Dictionary] = []
	var directory := DirAccess.open(WORLDS_ROOT)
	if directory == null:
		return worlds

	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if directory.current_is_dir() and not entry.begins_with("."):
			var metadata := _read_world_metadata(entry)
			if not metadata.is_empty():
				worlds.append(metadata)
		entry = directory.get_next()
	directory.list_dir_end()

	worlds.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("created_unix", 0)) > int(b.get("created_unix", 0))
	)
	return worlds


func create_world(world_name: String, seed_value: int = 0) -> String:
	var clean_name := world_name.strip_edges()
	if clean_name.is_empty() or clean_name.length() > 24:
		return ""
	for forbidden in ["/", "\\", ":", "*", "?", "\"", "<", ">", "|"]:
		if clean_name.contains(forbidden):
			return ""

	if not _ensure_world_directory():
		return ""
	var world_id := "world_%d_%06d" % [
		int(Time.get_unix_time_from_system()),
		randi_range(0, 999999)
	]
	while DirAccess.dir_exists_absolute(
		ProjectSettings.globalize_path(WORLDS_ROOT.path_join(world_id))
	):
		world_id = "world_%d_%06d" % [
			int(Time.get_unix_time_from_system()),
			randi_range(0, 999999)
		]

	var folder := WORLDS_ROOT.path_join(world_id)
	var error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	if error != OK and error != ERR_ALREADY_EXISTS:
		return ""

	var chosen_seed := seed_value if seed_value > 0 else randi_range(100000, 999999999)
	var metadata := {
		"format_version": WORLD_FORMAT_VERSION,
		"id": world_id,
		"name": clean_name,
		"seed": chosen_seed,
		"created_unix": int(Time.get_unix_time_from_system()),
		"last_played_unix": int(Time.get_unix_time_from_system())
	}
	if not _write_world_metadata(world_id, metadata):
		return ""
	select_world(world_id)
	return world_id


func select_world(world_id: String) -> bool:
	var metadata := _read_world_metadata(world_id)
	if metadata.is_empty():
		return false

	current_world_id = world_id
	current_world_name = str(metadata.get("name", "Harvest Farm"))
	current_world_seed = int(metadata.get("seed", 20261205))

	var save_service := get_node_or_null("/root/SaveService")
	if save_service != null:
		save_service.save_path = get_save_path(world_id)

	metadata["last_played_unix"] = int(Time.get_unix_time_from_system())
	_write_world_metadata(world_id, metadata)
	return true


func get_save_path(world_id: String) -> String:
	if world_id == "legacy_farm":
		return LEGACY_SAVE_PATH
	return WORLDS_ROOT.path_join(world_id).path_join("save.json")


func has_save(world_id: String) -> bool:
	var path := get_save_path(world_id)
	return FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak")


func get_current_world_data() -> Dictionary:
	if current_world_id.is_empty():
		return {}
	return _read_world_metadata(current_world_id)


func _migrate_legacy_save() -> void:
	if not FileAccess.file_exists(LEGACY_SAVE_PATH):
		return
	var existing := WORLDS_ROOT.path_join("legacy_farm").path_join("world.json")
	if FileAccess.file_exists(existing):
		return
	var folder := WORLDS_ROOT.path_join("legacy_farm")
	var error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	if error != OK and error != ERR_ALREADY_EXISTS:
		return
	var metadata := {
		"format_version": WORLD_FORMAT_VERSION,
		"id": "legacy_farm",
		"name": "Old Farm",
		"seed": 20261205,
		"created_unix": int(Time.get_unix_time_from_system()),
		"last_played_unix": int(Time.get_unix_time_from_system()),
		"legacy_save": true
	}
	_write_world_metadata("legacy_farm", metadata)


func _read_world_metadata(world_id: String) -> Dictionary:
	if world_id.is_empty() or world_id.contains("/") or world_id.contains("\\"):
		return {}
	var metadata_path := WORLDS_ROOT.path_join(world_id).path_join("world.json")
	if not FileAccess.file_exists(metadata_path):
		return {}
	var file := FileAccess.open(metadata_path, FileAccess.READ)
	if file == null:
		return {}
	var parser := JSON.new()
	var parse_error := parser.parse(file.get_as_text())
	file.close()
	if parse_error != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return {}
	var metadata: Dictionary = parser.data
	if str(metadata.get("id", "")) != world_id:
		return {}
	if int(metadata.get("format_version", 0)) != WORLD_FORMAT_VERSION:
		return {}
	if str(metadata.get("name", "")).strip_edges().is_empty():
		return {}
	return metadata


func _write_world_metadata(world_id: String, metadata: Dictionary) -> bool:
	var folder := WORLDS_ROOT.path_join(world_id)
	var error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	if error != OK and error != ERR_ALREADY_EXISTS:
		return false
	var path := folder.path_join("world.json")
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(metadata))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		_remove_file(path + ".tmp")
		return false
	if FileAccess.file_exists(path):
		var remove_error := DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if remove_error != OK:
			_remove_file(path + ".tmp")
			return false
	var move_error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(path + ".tmp"),
		ProjectSettings.globalize_path(path)
	)
	return move_error == OK


func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
