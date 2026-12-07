# Navigation and dynamic depth sorting

## Region navigation

`ZoneRoutePlanner` uses Godot's `AStar2D` over the real connected-region graph.
Edge weights are measured from the same map-space points used by the parchment
map. `WorldManager.get_zone_route()` returns a complete route between valid
regions. `get_next_exploration_route()` restricts traversal to discovered regions
and selects the lowest-distance adjacent undiscovered frontier. The world map
highlights that suggestion; it never draws a route through an unknown intermediate
region. Adding a region requires adding its stable ID, map point and real exits to
the planner, then wiring the corresponding transition in `main.gd`.

## Actor depth ordering

`DepthSort2D` converts the actor's world-space foot Y coordinate into the clamped
CanvasItem z-index. The player, moving village NPCs and roaming hens all use this
same rule. Static world props keep their authored depth values. NPCs and animals
update depth after movement so crossing vertically behind a tree or prop changes
render order without requiring per-character special cases.

## Validation

`tests/zone_smoke.gd` covers route validity, shortest route selection, frontier
restriction and the map's highlighted route. `tests/time_audio_npc_smoke.gd` and
`tests/asset_smoke.gd` exercise dynamic depth updates on the player, a moving NPC
and roaming livestock. All checks are part of the Godot 4.7 CI workflow.
