extends Node2D

## A compact walkable farmhouse room. Furniture is drawn in native pixels;
## solid boundaries keep movement inside, with a clear southern doorway.

const FLOOR := Color("#b58b5c")
const FLOOR_LIGHT := Color("#c69c69")
const FLOOR_DARK := Color("#9a704a")
const WALL := Color("#674733")
const WALL_LIGHT := Color("#8d6244")
const DARK := Color("#45342b")
const CREAM := Color("#f0dfb6")
const RED := Color("#a95243")
const GREEN := Color("#65784a")
const BARREL_TEXTURE: Texture2D = preload("res://assets/village_props/barrel.png")
const CRATE_TEXTURE: Texture2D = preload("res://assets/village_props/crate.png")
const BENCH_TEXTURE: Texture2D = preload("res://assets/village_props/bench.png")
const FLOWER_POT_TEXTURE: Texture2D = preload("res://assets/village_props/flower_pot.png")
const WOODPILE_TEXTURE: Texture2D = preload("res://assets/village_props/woodpile.png")

var _fire_clock: float = 0.0
var _ambient_clock: float = 0.0


func _ready() -> void:
	z_index = 2
	_build_room_boundaries()
	_build_room_props()
	queue_redraw()


func _process(delta: float) -> void:
	_fire_clock += delta
	_ambient_clock += delta
	if _ambient_clock >= 0.14:
		_ambient_clock = 0.0
		queue_redraw()


func _build_room_props() -> void:
	# CC0 Pixemith village props, reused at a consistent 2x pixel scale.
	_add_room_prop("IndoorBench", BENCH_TEXTURE, Vector2(262, 180), 1.0, Vector2(32, 10))
	_add_room_prop("StorageBarrel", BARREL_TEXTURE, Vector2(150, 287), 1.0, Vector2(16, 16))
	_add_room_prop("StorageCrate", CRATE_TEXTURE, Vector2(190, 288), 1.0, Vector2(16, 16))
	_add_room_prop("FirewoodStack", WOODPILE_TEXTURE, Vector2(111, 292), 1.0, Vector2(16, 8))
	_add_room_prop("WindowPlanter", FLOWER_POT_TEXTURE, Vector2(370, 177), 1.0, Vector2(16, 12))
	_add_room_prop("BedsideCrate", CRATE_TEXTURE, Vector2(548, 250), 1.0, Vector2(16, 16))


func _add_room_prop(
	node_name: String,
	texture: Texture2D,
	center: Vector2,
	pixel_scale: float,
	blocker_size: Vector2
) -> void:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = center
	sprite.scale = Vector2.ONE * pixel_scale
	sprite.z_index = int(center.y)
	add_child(sprite)

	if blocker_size.x <= 0.0 or blocker_size.y <= 0.0:
		return
	var body := StaticBody2D.new()
	body.name = node_name + "Collision"
	body.position = center + Vector2(0, 5)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = blocker_size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)



func get_bed_interaction_position() -> Vector2:
	# Stand at the foot of the bed; the mattress itself has collision.
	return Vector2(481, 203)


func _build_room_boundaries() -> void:
	_add_wall(Vector2(320, 88), Vector2(520, 14))
	_add_wall(Vector2(58, 220), Vector2(14, 260))
	_add_wall(Vector2(582, 220), Vector2(14, 260))
	# Two lower wall segments leave a wide automatic exit doorway.
	_add_wall(Vector2(174, 350), Vector2(232, 14))
	_add_wall(Vector2(466, 350), Vector2(232, 14))
	# Furniture blockers make the room feel solid, not like a background image.
	_add_wall(Vector2(176, 174), Vector2(104, 48))
	_add_wall(Vector2(423, 230), Vector2(74, 34))
	_add_wall(Vector2(500, 143), Vector2(56, 26))
	_add_wall(Vector2(481, 153), Vector2(98, 70))


func _add_wall(center: Vector2, dimensions: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = center
	body.collision_layer = 1
	body.collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _draw() -> void:
	# Background outside the house walls.
	draw_rect(Rect2(Vector2(-24, -24), Vector2(688, 410)), Color("#453a30"))
	# Wooden plank floor.
	draw_rect(Rect2(Vector2(65, 94), Vector2(510, 255)), FLOOR)
	for row in range(16):
		var y: float = 100.0 + float(row) * 16.0
		draw_rect(Rect2(Vector2(66, y), Vector2(508, 1)), FLOOR_DARK)
		for col in range(16):
			var x: float = 70.0 + float(col) * 32.0
			var offset: float = 0.0 if row % 2 == 0 else 16.0
			draw_rect(Rect2(Vector2(x + offset, y + 5), Vector2(1, 8)), Color("#a77d51", 0.52))

	# Upper wood wall with beams, windows and trim.
	draw_rect(Rect2(Vector2(65, 32), Vector2(510, 60)), WALL)
	draw_rect(Rect2(Vector2(65, 82), Vector2(510, 8)), WALL_LIGHT)
	for x in [82, 208, 338, 468, 558]:
		draw_rect(Rect2(Vector2(x, 34), Vector2(6, 50)), DARK)
		draw_rect(Rect2(Vector2(x + 1, 38), Vector2(2, 40)), WALL_LIGHT)
	# Window and curtains.
	draw_rect(Rect2(Vector2(262, 42), Vector2(92, 37)), DARK)
	var game_state := get_node_or_null("/root/GameState")
	var night: bool = bool(game_state.call("is_night")) if game_state != null else false
	var window_sky := Color("#263d5a") if night else Color("#8eb8b4")
	draw_rect(Rect2(Vector2(268, 47), Vector2(80, 27)), window_sky)
	if night:
		draw_rect(Rect2(Vector2(285, 54), Vector2(3, 3)), Color("#f5e8b7"))
		draw_rect(Rect2(Vector2(325, 61), Vector2(2, 2)), Color("#e7e2c0"))
		draw_rect(Rect2(Vector2(312, 51), Vector2(8, 9)), Color("#e8d69e"))
		draw_rect(Rect2(Vector2(315, 49), Vector2(8, 9)), window_sky)
	else:
		draw_rect(Rect2(Vector2(327, 50), Vector2(10, 10)), Color("#f0d183"))
		draw_rect(Rect2(Vector2(269, 65), Vector2(78, 9)), Color("#708b68"))
		draw_rect(Rect2(Vector2(268, 47), Vector2(80, 4)), Color("#c9ddc7"))
	draw_rect(Rect2(Vector2(306, 47), Vector2(4, 27)), Color("#6d6650"))
	draw_rect(Rect2(Vector2(260, 40), Vector2(10, 42)), RED)
	draw_rect(Rect2(Vector2(346, 40), Vector2(10, 42)), RED)
	draw_rect(Rect2(Vector2(254, 78), Vector2(104, 5)), DARK)

	# Framed valley painting and a small wooden wall clock.
	draw_rect(Rect2(Vector2(381, 40), Vector2(48, 38)), DARK)
	draw_rect(Rect2(Vector2(385, 44), Vector2(40, 30)), Color("#d5b77e"))
	draw_rect(Rect2(Vector2(389, 48), Vector2(32, 22)), Color("#8db1a1"))
	draw_rect(Rect2(Vector2(389, 61), Vector2(32, 9)), Color("#687e56"))
	draw_rect(Rect2(Vector2(396, 56), Vector2(10, 5)), Color("#f0d08b"))
	draw_rect(Rect2(Vector2(183, 44), Vector2(28, 28)), DARK)
	draw_rect(Rect2(Vector2(187, 48), Vector2(20, 20)), Color("#e4ce9e"))
	draw_rect(Rect2(Vector2(196, 52), Vector2(2, 7)), Color("#674833"))
	draw_rect(Rect2(Vector2(196, 58), Vector2(6, 2)), Color("#674833"))
	# Wall shelf with books and jars.
	draw_rect(Rect2(Vector2(376, 87), Vector2(76, 5)), DARK)
	draw_rect(Rect2(Vector2(382, 76), Vector2(8, 11)), Color("#a65343"))
	draw_rect(Rect2(Vector2(392, 73), Vector2(9, 14)), Color("#597a63"))
	draw_rect(Rect2(Vector2(404, 78), Vector2(10, 9)), Color("#d1b079"))
	draw_rect(Rect2(Vector2(420, 74), Vector2(10, 13)), Color("#6b7786"))
	draw_rect(Rect2(Vector2(434, 78), Vector2(8, 9)), Color("#b08a54"))

	# Hearth on the left side.
	draw_rect(Rect2(Vector2(92, 103), Vector2(74, 64)), Color("#80604a"))
	draw_rect(Rect2(Vector2(99, 110), Vector2(60, 49)), DARK)
	draw_rect(Rect2(Vector2(109, 139), Vector2(40, 20)), Color("#a45c3d"))
	draw_rect(Rect2(Vector2(119, 130), Vector2(21, 22)), Color("#d58a43"))
	draw_rect(Rect2(Vector2(125, 123), Vector2(10, 16)), Color("#f1c46c"))
	var fire_frame: int = int(floor(_fire_clock * 7.0)) % 3
	var flame_x: int = 116 + fire_frame * 3
	draw_rect(Rect2(Vector2(flame_x, 119 - (fire_frame % 2) * 3), Vector2(8, 18 + (fire_frame % 2) * 3)), Color("#e99b45"))
	draw_rect(Rect2(Vector2(flame_x + 2, 126), Vector2(4, 10)), Color("#ffe09a"))
	draw_rect(Rect2(Vector2(87, 163), Vector2(84, 7)), Color("#5b4334"))
	# Fire light patch.
	draw_rect(Rect2(Vector2(104, 171), Vector2(61, 2)), Color("#d8a35c", 0.36))

	# Bed and quilt on the right.
	draw_rect(Rect2(Vector2(426, 104), Vector2(112, 87)), DARK)
	draw_rect(Rect2(Vector2(431, 108), Vector2(102, 77)), Color("#d9c49a"))
	draw_rect(Rect2(Vector2(435, 112), Vector2(42, 31)), CREAM)
	draw_rect(Rect2(Vector2(439, 116), Vector2(34, 22)), Color("#f5e9ca"))
	draw_rect(Rect2(Vector2(443, 121), Vector2(24, 2)), Color("#d5c29f"))
	draw_rect(Rect2(Vector2(481, 112), Vector2(48, 69)), RED)
	draw_rect(Rect2(Vector2(487, 120), Vector2(34, 51)), Color("#bd6850"))
	for stitch_y in [131, 144, 157, 170]:
		draw_rect(Rect2(Vector2(489, stitch_y), Vector2(30, 2)), Color("#d78c66"))
	draw_rect(Rect2(Vector2(499, 136), Vector2(7, 7)), Color("#ecc18a"))
	draw_rect(Rect2(Vector2(495, 140), Vector2(15, 2)), Color("#ecc18a"))
	draw_rect(Rect2(Vector2(430, 184), Vector2(104, 8)), Color("#785038"))
	draw_rect(Rect2(Vector2(437, 193), Vector2(8, 12)), DARK)
	draw_rect(Rect2(Vector2(521, 193), Vector2(8, 12)), DARK)

	# Rug in the centre of the room.
	draw_rect(Rect2(Vector2(221, 213), Vector2(159, 84)), Color("#786047"))
	draw_rect(Rect2(Vector2(228, 220), Vector2(145, 70)), Color("#b66a4d"))
	draw_rect(Rect2(Vector2(238, 230), Vector2(125, 50)), Color("#d0a06d"))
	draw_rect(Rect2(Vector2(246, 237), Vector2(109, 35)), Color("#a95842"))
	for x in [235, 368]:
		draw_rect(Rect2(Vector2(x, 226), Vector2(4, 6)), CREAM)
		draw_rect(Rect2(Vector2(x, 278), Vector2(4, 6)), CREAM)

	# Table, stools, bookshelf and storage chest.
	draw_rect(Rect2(Vector2(385, 220), Vector2(78, 25)), Color("#704b34"))
	draw_rect(Rect2(Vector2(391, 245), Vector2(7, 24)), DARK)
	draw_rect(Rect2(Vector2(450, 245), Vector2(7, 24)), DARK)
	draw_rect(Rect2(Vector2(402, 207), Vector2(17, 12)), Color("#d0b27d"))
	draw_rect(Rect2(Vector2(407, 210), Vector2(7, 6)), GREEN)
	draw_rect(Rect2(Vector2(493, 110), Vector2(56, 24)), Color("#704a33"))
	draw_rect(Rect2(Vector2(497, 115), Vector2(48, 4)), Color("#c08d58"))
	draw_rect(Rect2(Vector2(497, 124), Vector2(48, 4)), Color("#c08d58"))
	draw_rect(Rect2(Vector2(518, 136), Vector2(48, 34)), Color("#8a5a37"))
	draw_rect(Rect2(Vector2(522, 140), Vector2(40, 26)), Color("#b07a47"))
	draw_rect(Rect2(Vector2(539, 148), Vector2(7, 5)), Color("#e1bd76"))

	# Floor lamp and potted plant.
	draw_rect(Rect2(Vector2(535, 277), Vector2(5, 32)), DARK)
	draw_rect(Rect2(Vector2(524, 267), Vector2(26, 14)), Color("#d4ae72"))
	draw_rect(Rect2(Vector2(527, 261), Vector2(20, 8)), Color("#f0cf87"))
	draw_rect(Rect2(Vector2(108, 277), Vector2(30, 14)), Color("#995f43"))
	draw_rect(Rect2(Vector2(114, 260), Vector2(4, 19)), GREEN)
	draw_rect(Rect2(Vector2(126, 253), Vector2(4, 27)), GREEN)
	draw_rect(Rect2(Vector2(104, 256), Vector2(13, 7)), Color("#789152"))
	draw_rect(Rect2(Vector2(126, 250), Vector2(12, 8)), Color("#789152"))

	# Southern threshold and clear doorway.
	draw_rect(Rect2(Vector2(286, 341), Vector2(68, 6)), Color("#e0bd82"))
	draw_rect(Rect2(Vector2(293, 334), Vector2(54, 5)), Color("#8d6849"))
	draw_rect(Rect2(Vector2(311, 336), Vector2(18, 2)), Color("#e9d0a4"))

	# Warm firelight spill and quiet dust motes give the room movement without clutter.
	draw_rect(Rect2(Vector2(91, 169), Vector2(78, 3)), Color("#d58a43", 0.14 + 0.05 * sin(_fire_clock * 5.0)))
	for mote_index in range(7):
		var mote_x: float = 92.0 + fposmod(float(mote_index * 53) + _fire_clock * 11.0, 430.0)
		var mote_y: float = 108.0 + fposmod(float(mote_index * 31) + _fire_clock * 5.0, 178.0)
		draw_rect(Rect2(Vector2(mote_x, mote_y), Vector2(2, 2)), Color("#f4e3b7", 0.24))

	# Small pixel labels drawn in UI child controls below.
