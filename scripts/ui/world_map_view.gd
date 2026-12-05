extends Control

## A discovered-area route map, rendered in native pixels. Unknown destinations
## remain hidden until visited; routes are clues, not fast-travel buttons.

var discovered_zones: Array[String] = ["harvest_farm"]
var current_zone: String = "harvest_farm"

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
	queue_redraw()


func _draw() -> void:
	var size_value := size
	draw_rect(Rect2(Vector2.ZERO, size_value), Color("#d9c49b"))
	draw_rect(Rect2(Vector2(2, 2), size_value - Vector2(4, 4)), Color("#e8d7b4"))
	draw_rect(Rect2(Vector2(7, 7), size_value - Vector2(14, 14)), Color("#c6b18a", 0.45))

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
		var midpoint: Vector2 = (points[from_id] + points[to_id]) * 0.5
		draw_line(points[from_id], midpoint, PATH, 4.0)
		draw_line(midpoint, points[to_id], PATH, 4.0)
		draw_line(points[from_id], points[to_id], Color("#8a714f", 0.3), 1.0)

	# A few quiet terrain details establish the top-down map silhouette.
	draw_rect(Rect2(Vector2(14, 18), Vector2(38, 14)), Color("#7d9564", 0.32))
	draw_rect(Rect2(Vector2(190, 80), Vector2(58, 16)), Color("#83a2a0", 0.45))
	draw_rect(Rect2(Vector2(70, 20), Vector2(34, 12)), Color("#7d9564", 0.30))
	draw_rect(Rect2(Vector2(144, 20), Vector2(28, 11)), Color("#718453", 0.35))

	for zone_id in points:
		var point: Vector2 = points[zone_id]
		var discovered := discovered_zones.has(zone_id)
		var fill := GREEN if discovered else Color("#908978")
		if zone_id == "bluebell_lake":
			fill = BLUE if discovered else Color("#908978")
		if zone_id == current_zone:
			draw_rect(Rect2(point - Vector2(9, 9), Vector2(18, 18)), GOLD)
		draw_rect(Rect2(point - Vector2(6, 6), Vector2(12, 12)), INK)
		draw_rect(Rect2(point - Vector2(4, 4), Vector2(8, 8)), fill)
		if discovered:
			draw_string(ThemeDB.fallback_font, point + Vector2(-21, 18), _short_name(zone_id), HORIZONTAL_ALIGNMENT_LEFT, 74, 8, INK)
		else:
			draw_string(ThemeDB.fallback_font, point + Vector2(-5, 17), "???", HORIZONTAL_ALIGNMENT_LEFT, 40, 8, INK)

	# Compass and map key.
	draw_string(ThemeDB.fallback_font, Vector2(size_value.x - 18, 18), "N", HORIZONTAL_ALIGNMENT_LEFT, 12, 8, INK)
	draw_line(Vector2(size_value.x - 14, 23), Vector2(size_value.x - 14, 31), INK, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(9, size_value.y - 8), "SOLID MARKERS = DISCOVERED AREAS", HORIZONTAL_ALIGNMENT_LEFT, size_value.x - 18, 7, INK)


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
