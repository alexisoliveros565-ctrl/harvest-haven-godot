extends SceneTree

## Regression guard for Stonefall Mine smoke-test assertion helpers.

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    var source := FileAccess.get_file_as_string("res://tests/mining_smoke.gd")
    _expect("mining smoke source is readable", not source.is_empty())
    _expect("mining smoke reports a skip when service is absent", source.contains("print(\"SKIP: MiningSystem is not part of this build; integration test deferred.\")"))
    _expect("undefined legacy _expect helper is not called", not source.contains("_expect("))
    _expect("true assertions put label first", _calls_put_label_first(source, "_expect_true"))
    _expect("false assertions put label first", _calls_put_label_first(source, "_expect_false"))
    _expect("true helper signature is label-first", source.contains("func _expect_true(label: String, condition: bool)"))
    _expect("false helper signature is label-first", source.contains("func _expect_false(label: String, condition: bool)"))
    _expect("false helper delegation is label-first", source.contains("_expect_true(label, not condition)"))
    _expect("equality helper delegation is label-first", source.contains("_expect_true(label, actual == expected)"))
    print("Mining harness contract tests: %d passed, %d failed." % [passed, failed])
    quit(0 if failed == 0 else 1)


func _calls_put_label_first(source: String, helper_name: String) -> bool:
    for raw_line in source.split("\n"):
        var line: String = str(raw_line).strip_edges()
        if not line.begins_with(helper_name + "("):
            continue
        var arguments := line.substr(helper_name.length() + 1).split(",", false, 1)
        if arguments.is_empty():
            return false
        var first_argument: String = str(arguments[0]).strip_edges()
        if not first_argument.begins_with("\"") and first_argument != "label":
            return false
    return true


func _expect(label: String, condition: bool) -> void:
    if condition:
        passed += 1
        print("PASS: " + label)
    else:
        failed += 1
        push_error("FAIL: " + label)
