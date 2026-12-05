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


func _ready() -> void:
	z_index = 2
	_build_room_boundaries()
	queue_redraw()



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
	draw_rect(Rect2(Vector2(268, 47), Vector2(80, 27)), Color("#9fbdad"))
	draw_rect(Rect2(Vector2(268, 47), Vector2(80, 4)), Color("#c9ddc7"))
	draw_rect(Rect2(Vector2(306, 47), Vector2(4, 27)), Color("#6d6650"))
	draw_rect(Rect2(Vector2(260, 40), Vector2(10, 42)), RED)
	draw_rect(Rect2(Vector2(346, 40), Vector2(10, 42)), RED)
	draw_rect(Rect2(Vector2(254, 78), Vector2(104, 5)), DARK)

	# Hearth on the left side.
	draw_rect(Rect2(Vector2(92, 103), Vector2(74, 64)), Color("#80604a"))
	draw_rect(Rect2(Vector2(99, 110), Vector2(60, 49)), DARK)
	draw_rect(Rect2(Vector2(109, 139), Vector2(40, 20)), Color("#a45c3d"))
	draw_rect(Rect2(Vector2(119, 130), Vector2(21, 22)), Color("#d58a43"))
	draw_rect(Rect2(Vector2(125, 123), Vector2(10, 16)), Color("#f1c46c"))
	draw_rect(Rect2(Vector2(87, 163), Vector2(84, 7)), Color("#5b4334"))
	# Fire light patch.
	draw_rect(Rect2(Vector2(104, 171), Vector2(61, 2)), Color("#d8a35c", 0.36))

	# Bed and quilt on the right.
	draw_rect(Rect2(Vector2(426, 104), Vector2(112, 87)), DARK)
	draw_rect(Rect2(Vector2(431, 108), Vector2(102, 77)), Color("#d9c49a"))
	draw_rect(Rect2(Vector2(435, 112), Vector2(42, 31)), CREAM)
	draw_rect(Rect2(Vector2(481, 112), Vector2(48, 69)), RED)
	draw_rect(Rect2(Vector2(487, 120), Vector2(34, 51)), Color("#bd6850"))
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

	# Small pixel labels drawn in UI child controls below.
