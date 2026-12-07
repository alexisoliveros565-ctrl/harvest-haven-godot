extends SceneTree

## Ensures source-library archives never enter the Android game package.
## Run with: godot --headless --path . --script res://tests/developer_asset_library_smoke.gd

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    var preset := ConfigFile.new()
    var result: Error = preset.load("res://export_presets.cfg")
    _expect("Android export preset can be read", result == OK)
    if result != OK:
        _finish()
        return

    _expect("Android preset exports the game resources", str(preset.get_value("preset.0", "export_filter", "")) == "all_resources")
    var exclude_filter: String = str(preset.get_value("preset.0", "exclude_filter", ""))
    var patterns: PackedStringArray = exclude_filter.split(",", false)
    _expect("Android preset excludes developer_asset_library recursively", patterns.has("developer_asset_library/*"))
    _expect("Android preset excludes the isolated preview scene", patterns.has("scenes/dev/*"))
    _expect("Android preset excludes isolated preview scripts", patterns.has("scripts/dev/*"))
    _expect("Android preset excludes preview-only terrain atlas", patterns.has("assets/third_party/screaming_brain_isometric/*"))
    _expect("developer gallery has a Godot import ignore marker", FileAccess.file_exists("res://developer_asset_library/.gdignore"))
    _expect("developer gallery remains outside runtime assets", not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://assets/developer_asset_library")))

    var catalog: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://developer_asset_library/catalog.json"))
    _expect("developer gallery catalog parses", catalog is Dictionary)
    if catalog is Dictionary:
        _expect("developer gallery marks itself non-runtime", not bool(catalog.get("runtime_export", true)))

    _finish()


func _expect(label: String, condition: bool) -> void:
    if condition:
        passed += 1
        print("PASS: " + label)
    else:
        failed += 1
        push_error("FAIL: " + label)


func _finish() -> void:
    print("Developer asset gallery export tests: %d passed, %d failed." % [passed, failed])
    quit(0 if failed == 0 else 1)
