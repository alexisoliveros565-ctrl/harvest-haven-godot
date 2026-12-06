extends Control

const ZoneRoutePlanner = preload("res://scripts/core/zone_route_planner.gd")

## Discovered-area route map, styled as a hand-inked valley field map.
var discovered_zones: Array[String] = ["harvest_farm"]
var current_zone: String = "harvest_farm"
var exploration_route: Array[String] = []

const PAPER := Color("#e8d6ad")
const INK := Color("#49392d")
const PATH := Color("#ae9166")
const GREEN := Color("#63764a")
const BLUE := Color("#708d91")
const GOLD := Color("#b28a50")


func set_map_data(discovered: Array, active_zone: String) -> void:
	discovered_zones.clear()
	for value in discovered:
		discovered_zones.append(str(value))
	if not discovered_zones.has("harvest_farm"):
		discovered_zones.append("harvest_farm")
	current_zone = active_zone
	exploration_route = ZoneRoutePlanner.find_next_discovery_route(current_zone, discovered_zones)
	queue_redraw()


func get_suggested_route() -> Array[String]:
	return exploration_route.duplicate()


func _draw() -> void:
	var map_size := size
	draw_rect(Rect2(Vector2.ZERO, map_size), Color("#9a7954"))
	draw_rect(Rect2(Vector2(2, 2), map_size - Vector2(4, 4)), Color("#d0b98f"))
	draw_rect(Rect2(Vector2(5, 5), map_size - Vector2(10, 10)), PAPER)
	draw_rect(Rect2(Vector2(8, 8), map_size - Vector2(16, 16)), Color("#e4d1a9"))

	# Light topographic grain keeps the parchment from looking like a flat card.
	for row in range(7):
		for col in range(22):
			if (row * 13 + col * 7) % 5 == 0:
				draw_rect(Rect2(12 + col * 15, 12 + row * 25, 2, 1), Color("#b9a47f", 0.32))

	# Valley regions: orchard fields, woodland, lake shore and the mine ridge.
	draw_rect(Rect2(14, 45, 60, 42), Color("#a4b17d", 0.62))
	draw_rect(Rect2(15, 51, 50, 27), Color("#8da06b", 0.38))
	draw_rect(Rect2(153, 12, 91, 65), Color("#82936a", 0.54))
	draw_rect(Rect2(185, 78, 67, 48), Color("#86aeb0", 0.62))
	draw_rect(Rect2(190, 86, 56, 32), Color("#6f9da3", 0.72))
	draw_rect(Rect2(143, 102, 52, 51), Color("#a29a83", 0.48))

	for tree in [Vector2(163, 25), Vector2(177, 41), Vector2(216, 29), Vector2(226, 53), Vector2(184, 58)]:
		draw_rect(Rect2(tree, Vector2(6, 6)), Color("#405e3c"))
		draw_rect(Rect2(tree + Vector2(2, 2), Vector2(2, 2)), Color("#91a16c"))
	for rock in [Vector2(151, 116), Vector2(164, 129), Vector2(181, 119)]:
		draw_rect(Rect2(rock, Vector2(5, 4)), Color("#7d8074"))
		draw_rect(Rect2(rock + Vector2(1, 1), Vector2(2, 1)), Color("#c3b99b"))
	draw_rect(Rect2(105, 50, 9, 50), Color("#7da6a5", 0.6))
	draw_rect(Rect2(109, 50, 2, 50), Color("#d2e0c5", 0.7))

	var points := {
		"harvest_farm": Vector2(34, 75),
		"bluebell_village": Vector2(112, 75),
		"whispering_woods": Vector2(193, 37),
		"bluebell_lake": Vector2(236, 103),
		"stonefall_mine": Vector2(174, 113)
	}
	var connections: Array[Array] = [
		["harvest_farm", "bluebell_village"],
		["bluebell_village", "whispering_woods"],
		["whispering_woods", "bluebell_lake"],
		["whispering_woods", "stonefall_mine"]
	]
	for connection in connections:
		var from_id: String = connection[0]
		var to_id: String = connection[1]
		_draw_dotted_route(points[from_id], points[to_id], _is_suggested_connection(from_id, to_id))

	for zone_id in points:
		var point: Vector2 = points[zone_id]
		var discovered := discovered_zones.has(zone_id)
		var fill := GREEN if discovered else Color("#99907b")
		if zone_id == "bluebell_lake":
			fill = BLUE if discovered else Color("#99907b")
		if zone_id == "stonefall_mine":
			fill = Color("#88887b") if discovered else Color("#99907b")
		if zone_id == current_zone:
			draw_rect(Rect2(point - Vector2(10, 10), Vector2(20, 20)), GOLD)
			draw_rect(Rect2(point - Vector2(8, 8), Vector2(16, 16)), Color("#f2dfa9"))
		draw_rect(Rect2(point - Vector2(6, 6), Vector2(12, 12)), INK)
		draw_rect(Rect2(point - Vector2(4, 4), Vector2(8, 8)), fill)
		if zone_id == "bluebell_village" and discovered:
			draw_rect(Rect2(point - Vector2(2, 2), Vector2(4, 2)), Color("#d58a68"))
		elif zone_id == "harvest_farm" and discovered:
			draw_rect(Rect2(point - Vector2(2, 2), Vector2(4, 4)), Color("#e0c68d"))
		elif zone_id == "whispering_woods" and discovered:
			draw_rect(Rect2(point - Vector2(1, 2), Vector2(5, 5)), Color("#35553b"))
		elif zone_id == "bluebell_lake" and discovered:
			draw_rect(Rect2(point - Vector2(2, 1), Vector2(5, 2)), Color("#c3dddd"))
		elif zone_id == "stonefall_mine" and discovered:
			draw_rect(Rect2(point - Vector2(2, 1), Vector2(4, 3)), Color("#c0b99e"))
		var label := _short_name(zone_id) if discovered else "???"
		draw_string(ThemeDB.fallback_font, point + Vector2(-23, 19), label, HORIZONTAL_ALIGNMENT_LEFT, 76, 8, INK)
		if zone_id == current_zone:
			draw_string(ThemeDB.fallback_font, point + Vector2(-17, -12), "YOU", HORIZONTAL_ALIGNMENT_LEFT, 34, 7, Color("#8a6039"))

	draw_string(ThemeDB.fallback_font, Vector2(map_size.x - 20, 18), "N", HORIZONTAL_ALIGNMENT_LEFT, 12, 8, INK)
	draw_line(Vector2(map_size.x - 16, 23), Vector2(map_size.x - 16, 32), INK, 1.0)
	draw_rect(Rect2(12, map_size.y - 17, 6, 6), GREEN)
	draw_string(ThemeDB.fallback_font, Vector2(21, map_size.y - 11), "KNOWN", HORIZONTAL_ALIGNMENT_LEFT, 42, 7, INK)
	draw_rect(Rect2(72, map_size.y - 17, 6, 6), Color("#99907b"))
	draw_string(ThemeDB.fallback_font, Vector2(81, map_size.y - 11), "UNDISCOVERED", HORIZONTAL_ALIGNMENT_LEFT, 85, 7, INK)


func _is_suggested_connection(from_zone: String, to_zone: String) -> bool:
	for index in range(exploration_route.size() - 1):
		var first_zone := exploration_route[index]
		var second_zone := exploration_route[index + 1]
		if (first_zone == from_zone and second_zone == to_zone) or (first_zone == to_zone and second_zone == from_zone):
			return true
	return false


func _draw_dotted_route(from_point: Vector2, to_point: Vector2, highlighted: bool = false) -> void:
	var distance := from_point.distance_to(to_point)
	var steps := maxi(1, int(distance / 6.0))
	var dot_color := GOLD if highlighted else Color("#8c704f")
	var center_color := Color("#f2dfa9") if highlighted else Color("#dbc18e")
	for step in range(steps + 1):
		var point := from_point.lerp(to_point, float(step) / float(steps))
		var dot_size := 4.0 if highlighted else 3.0
		draw_rect(Rect2(round(point.x) - dot_size * 0.5, round(point.y) - dot_size * 0.5, dot_size, dot_size), dot_color)
		draw_rect(Rect2(round(point.x), round(point.y), 1, 1), center_color)


func _short_name(zone_id: String) -> String:
	match zone_id:
		"harvest_farm":
			return "FARM"
		"bluebell_village":
			return "VILLAGE"
		"whispering_woods":
			return "WOODS"
		"bluebell_lake":
			return "LAKE"
		"stonefall_mine":
			return "MINE"
		_:
			return "???"
