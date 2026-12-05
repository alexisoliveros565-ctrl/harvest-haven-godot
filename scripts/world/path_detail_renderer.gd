extends Node2D

## Deterministic pixel flecks and worn edges for the farm's hand-painted dirt route.
@export var world_width: int = 56
@export var tile_size: int = 16
@export var world_seed: int = 20261205

const DIRT_DARK := Color("#79583e")
const DIRT_MID := Color("#98734d")
const DIRT_LIGHT := Color("#d0ad79")
const GRASS := Color("#617a49")
const GRASS_LIGHT := Color("#8b9959")


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed
	for x in range(1, world_width - 1):
		var bend := int(round(sin(float(x) * 0.105) * 1.15 + sin(float(x) * 0.027) * 0.7))
		var path_y := 19 + bend
		for fleck in range(3):
			var px := x * tile_size + rng.randi_range(2, 13)
			var py := (path_y + rng.randi_range(-1, 1)) * tile_size + rng.randi_range(2, 13)
			var tone := DIRT_DARK if fleck == 0 else DIRT_MID if fleck == 1 else DIRT_LIGHT
			draw_rect(Rect2(px, py, 2 if fleck != 2 else 1, 1), tone)
		if x % 7 == 2:
			var side := -2 if x % 2 == 0 else 2
			var grass_x := x * tile_size + rng.randi_range(4, 10)
			var grass_y := (path_y + side) * tile_size + rng.randi_range(4, 11)
			draw_rect(Rect2(grass_x, grass_y, 2, 4), GRASS)
			draw_rect(Rect2(grass_x - 2, grass_y + 1, 2, 2), GRASS_LIGHT)
		if x % 11 == 4:
			var stone_x := x * tile_size + rng.randi_range(4, 10)
			var stone_y := (path_y + 1) * tile_size + rng.randi_range(3, 11)
			draw_rect(Rect2(stone_x, stone_y, 3, 2), Color("#b5a27d"))

	# The branch paths to the house, barn, pond and village get the same subtle wear.
	for y in range(13, 21):
		for column in [10, 25, 29, 39]:
			var fleck_x: int = column * tile_size + rng.randi_range(3, 12)
			var fleck_y: int = y * tile_size + rng.randi_range(3, 12)
			draw_rect(Rect2(fleck_x, fleck_y, 2, 1), DIRT_MID)
			if (y + column) % 4 == 0:
				draw_rect(Rect2(fleck_x + 3, fleck_y + 2, 1, 1), DIRT_LIGHT)
