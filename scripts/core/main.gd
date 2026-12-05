extends Node2D

## Main entry point. Autoload services are registered in project.godot.

func _ready() -> void:
	var required_services := ["/root/EventBus", "/root/GameState", "/root/SaveService"]
	for service_path in required_services:
		if get_node_or_null(service_path) == null:
			push_error("Harvest Haven startup error: missing service %s" % service_path)
			return

	print("Harvest Haven foundation booted. Core services are online.")
