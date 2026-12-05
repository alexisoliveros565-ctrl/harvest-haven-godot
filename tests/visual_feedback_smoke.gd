extends SceneTree

## Checks the first visual/audio polish pass through the real main scene.

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	_expect(packed != null, "main scene loads")
	if packed == null:
		quit(1)
		return

	var game: Node = packed.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	var world := game.get_node_or_null("HarvestFarmWorld")
	_expect(world != null, "farm world exists")
	if world != null:
		_expect(world.get_node_or_null("WorldAmbience") != null, "world ambience node exists")
		var feedback := world.get_node_or_null("FeedbackEffects")
		_expect(feedback != null, "item feedback node exists")
		if feedback != null:
			feedback.call("spawn_feedback", Vector2i(12, 23), "+1 TURNIP", Color(1.0, 0.84, 0.43))
			_expect_equal("feedback effect is queued", feedback.call("get_effect_count"), 1)

	var audio := root.get_node_or_null("AudioManager")
	_expect(audio != null, "audio manager autoload exists")
	if audio != null:
		_expect(audio.call("has_sfx", "ui"), "UI sound is available")
		_expect(audio.call("has_sfx", "harvest"), "harvest sound is available")
		_expect(audio.call("has_sfx", "water"), "watering sound is available")

	var hud := game.get_node_or_null("GameHUD")
	_expect(hud != null, "HUD exists")
	if hud != null:
		_expect(hud.get_node_or_null("HUDRoot/StatusCard") != null, "redesigned status card exists")
		_expect(hud.get_node_or_null("HUDRoot/Hotbar") != null, "inventory hotbar exists")
		_expect(hud.get_node_or_null("HUDRoot/MessageToast") != null, "message toast exists")

	var player := game.get_node_or_null("Player")
	if player != null:
		player.call("request_interaction")
		await process_frame
		var farming := root.get_node_or_null("FarmingSystem")
		_expect(
			farming != null and farming.get_plot_state(Vector2i(12, 23)) == "tilled",
			"real farm interaction still works with feedback enabled"
		)

	print("Harvest Haven visual feedback tests: %d passed, %d failed." % [passed, failed])
	quit(0 if failed == 0 else 1)


func _expect(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS: " + label)
	else:
		failed += 1
		push_error("FAIL: " + label)


func _expect_equal(label: String, actual: Variant, expected: Variant) -> void:
	_expect(actual == expected, label)
