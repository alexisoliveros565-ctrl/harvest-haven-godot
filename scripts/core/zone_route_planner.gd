extends RefCounted

## A* routes for the connected Harvest Haven regions. The graph is deliberately
## small and explicit: a new area must have a real world exit before it is added.

const ZONE_IDS: Array[String] = [
    "harvest_farm",
    "bluebell_village",
    "whispering_woods",
    "bluebell_lake",
    "stonefall_mine"
]

const ZONE_MAP_POINTS: Dictionary = {
    "harvest_farm": Vector2(34, 75),
    "bluebell_village": Vector2(112, 75),
    "whispering_woods": Vector2(193, 37),
    "bluebell_lake": Vector2(236, 103),
    "stonefall_mine": Vector2(174, 113)
}

const CONNECTIONS: Array[Array] = [
    ["harvest_farm", "bluebell_village"],
    ["bluebell_village", "whispering_woods"],
    ["whispering_woods", "bluebell_lake"],
    ["whispering_woods", "stonefall_mine"]
]


static func find_route(start_zone: String, target_zone: String) -> Array[String]:
    if not ZONE_IDS.has(start_zone) or not ZONE_IDS.has(target_zone):
        return []
    if start_zone == target_zone:
        return [start_zone]
    var graph := _build_graph(ZONE_IDS)
    var path_ids: PackedInt64Array = graph.get_id_path(ZONE_IDS.find(start_zone), ZONE_IDS.find(target_zone))
    return _path_to_names(path_ids)


static func find_next_discovery_route(start_zone: String, discovered_zones: Array[String]) -> Array[String]:
    if not ZONE_IDS.has(start_zone) or not discovered_zones.has(start_zone):
        return []

    var known_zones: Array[String] = []
    for zone_id in ZONE_IDS:
        if discovered_zones.has(zone_id):
            known_zones.append(zone_id)
    var graph := _build_graph(known_zones)
    var start_id: int = ZONE_IDS.find(start_zone)
    if not graph.has_point(start_id):
        return []

    var best_route: Array[String] = []
    var best_cost: float = INF
    var best_target_order: int = 2147483647
    for connection in CONNECTIONS:
        var first_zone := str(connection[0])
        var second_zone := str(connection[1])
        var first_known := known_zones.has(first_zone)
        var second_known := known_zones.has(second_zone)
        if first_known == second_known:
            continue

        var anchor_zone := first_zone if first_known else second_zone
        var target_zone := second_zone if first_known else first_zone
        var anchor_id: int = ZONE_IDS.find(anchor_zone)
        var path_ids: PackedInt64Array = graph.get_id_path(start_id, anchor_id)
        if path_ids.is_empty():
            continue

        var route_cost: float = 0.0
        for index in range(1, path_ids.size()):
            var previous_zone: String = ZONE_IDS[int(path_ids[index - 1])]
            var next_zone: String = ZONE_IDS[int(path_ids[index])]
            route_cost += (ZONE_MAP_POINTS[previous_zone] as Vector2).distance_to(ZONE_MAP_POINTS[next_zone])
        route_cost += (ZONE_MAP_POINTS[anchor_zone] as Vector2).distance_to(ZONE_MAP_POINTS[target_zone])

        var target_order: int = ZONE_IDS.find(target_zone)
        if route_cost < best_cost - 0.001 or (absf(route_cost - best_cost) <= 0.001 and target_order < best_target_order):
            best_cost = route_cost
            best_target_order = target_order
            best_route = _path_to_names(path_ids)
            best_route.append(target_zone)

    return best_route


static func _build_graph(allowed_zones: Array[String]) -> AStar2D:
    var graph := AStar2D.new()
    for zone_id in ZONE_IDS:
        if allowed_zones.has(zone_id):
            graph.add_point(ZONE_IDS.find(zone_id), ZONE_MAP_POINTS[zone_id])
    for connection in CONNECTIONS:
        var first_id: int = ZONE_IDS.find(str(connection[0]))
        var second_id: int = ZONE_IDS.find(str(connection[1]))
        if graph.has_point(first_id) and graph.has_point(second_id):
            graph.connect_points(first_id, second_id, true)
    return graph


static func _path_to_names(path_ids: PackedInt64Array) -> Array[String]:
    var route: Array[String] = []
    for point_id in path_ids:
        route.append(ZONE_IDS[int(point_id)])
    return route
