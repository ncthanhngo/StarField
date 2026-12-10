extends RefCounted
## The farmhouse room (HouseInterior) for tools/generate_art.gd (through world_art.gd):
## house_room.png, 208x192, a one-room wooden cabin. Striped paper over wood panelling on the
## back wall with a curtained window, plank floor, a double bed with a patchwork quilt and a
## nightstand lamp in the top right, a little TV on a low cabinet and a potted plant in the top
## left, a rug with a round tea table in the middle, the doorway in the middle of the front
## wall. Layout numbers are mirrored in scenes/world/house_interior.gd (FLOOR, FURNITURE).

const P := preload("res://tools/art_palette.gd")
const W := 208
const H := 192
const WALL := 48 # the floor starts below the back wall
const SIDE := 8 # side and front wall thickness
const DOOR_X := 96 # doorway in the front wall, 16 wide

var w # world_art.gd (outline, shade_volume, _img, _save); w.g has the shape helpers
var g


func _init(world) -> void:
	w = world
	g = world.g


func make_all() -> void:
	w._save(_room(), "house_room.png")


func _room() -> Image:
	var img: Image = w._img(W, H)
	img.fill(P.ROOM_VOID)
	_floor(img)
	_back_wall(img)
	_window(img)
	_rug(img)
	_side_walls(img)
	for piece: Callable in [_tv, _plant, _nightstand, _bed, _table]:
		var layer: Image = w._img(W, H)
		piece.call(layer)
		w.shade_volume(layer)
		w.outline(layer)
		_drop_shadow(img, layer)
		img.blend_rect(layer, Rect2i(0, 0, W, H), Vector2i.ZERO)
	return img


## Planks running across the room, 8 px wide, ends staggered, a lit top edge and grain.
func _floor(img: Image) -> void:
	for y in range(WALL, H):
		var row := (y - WALL) / 8
		var within := (y - WALL) % 8
		var off := (row * 29) % 48
		for x in range(SIDE, W - SIDE):
			var board := row * 7 + (x + off) / 48
			var c: Color = P.EARTH[3] if board % 3 else P.EARTH[2].lerp(P.EARTH[3], 0.5)
			if within == 7 or (x + off) % 48 == 0:
				c = P.EARTH[1]
			elif within == 0:
				c = P.EARTH[4]
			elif (x * 5 + board * 11) % 19 == 0 and within in [3, 4]:
				c = c.darkened(0.12) # grain
			img.set_pixel(x, y, c)
	# the back wall's shade on the floor
	for y in range(WALL, WALL + 4):
		for x in range(SIDE, W - SIDE):
			img.set_pixel(x, y, img.get_pixel(x, y).lerp(P.OUTLINE, 0.32 - (y - WALL) * 0.07))


## Wall cap, striped paper, a chair rail, vertical wood panelling and a skirting board.
func _back_wall(img: Image) -> void:
	for x in range(SIDE, W - SIDE):
		for y in range(0, WALL):
			var c: Color
			if y < 5:
				c = P.WOOD_DARK if y < 4 else P.WOOD
			elif y < 30:
				c = P.SAND[3] if (x / 4) % 2 else P.SAND[2]
				if (x / 4) % 2 == 0 and (x + y * 3) % 12 == 0:
					c = P.DIRT[3] # little flowers in the darker stripes
				if y < 7:
					c = c.darkened(0.25)
			elif y < 33:
				c = P.WOOD_HI if y == 30 else P.WOOD
			elif y < 45:
				c = P.WOOD.darkened(0.08)
				if x % 8 == 0:
					c = P.WOOD_DARK
				elif x % 8 == 1:
					c = P.WOOD_HI.darkened(0.1)
			else:
				c = P.WOOD_DARK
			img.set_pixel(x, y, c)


## A two-pane window with a sill and red curtains, and its light falling on the floor.
func _window(img: Image) -> void:
	g._rect(img, 86, 8, 36, 26, P.WOOD_DARK)
	g._rect(img, 88, 10, 32, 22, P.WOOD_HI)
	g._rect(img, 90, 12, 28, 18, P.GLASS[2])
	for k in 6:
		g._px(img, 92 + k, 22 - k, P.GLASS[3])
		g._px(img, 107 + k, 26 - k, P.GLASS[3])
	g._rect(img, 103, 12, 2, 18, P.WOOD_HI)
	g._rect(img, 90, 20, 28, 1, P.WOOD_HI)
	g._rect(img, 84, 32, 40, 3, P.TRIM)
	g._rect(img, 84, 35, 40, 1, P.WOOD_DARK)
	for side in [82, 118]:
		g._rect(img, side, 6, 8, 26, P.ROOF[2])
		for y in range(6, 32):
			g._px(img, side + 3, y, P.ROOF[1])
			g._px(img, side + 6, y, P.ROOF[3])
		g._rect(img, side, 6, 8, 2, P.ROOF[1])
	for y in range(WALL, WALL + 40):
		var shift := (y - WALL) / 2
		for x in range(90 + shift, 118 + shift):
			if x < W - SIDE:
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(P.TRIM, 0.18))


## A red rug with a cream diamond pattern and fringes at both ends.
func _rug(img: Image) -> void:
	var r := Rect2i(66, 94, 76, 46)
	g._rect(img, r.position.x, r.position.y, r.size.x, r.size.y, P.ROOF[1])
	g._rect(img, r.position.x + 3, r.position.y + 3, r.size.x - 6, r.size.y - 6, P.ROOF[2])
	g._rect(img, r.position.x + 6, r.position.y + 6, r.size.x - 12, r.size.y - 12, P.ROOF[1])
	g._rect(img, r.position.x + 7, r.position.y + 7, r.size.x - 14, r.size.y - 14, P.ROOF[2])
	var c := Vector2i(r.get_center())
	for y in range(r.position.y + 8, r.end.y - 8):
		for x in range(r.position.x + 8, r.end.x - 8):
			var d := absi(x - c.x) / 2 + absi(y - c.y)
			if d % 8 == 0:
				img.set_pixel(x, y, P.SAND[3])
	for y in range(r.position.y, r.end.y, 2):
		g._rect(img, r.position.x - 3, y, 3, 1, P.TRIM)
		g._rect(img, r.end.x, y, 3, 1, P.TRIM)


## Side walls and the front wall seen from above: dark beams with a lit inner edge.
func _side_walls(img: Image) -> void:
	for r: Rect2i in [Rect2i(0, 0, SIDE, H), Rect2i(W - SIDE, 0, SIDE, H), Rect2i(0, H - SIDE, DOOR_X, SIDE),
			Rect2i(DOOR_X + 16, H - SIDE, W - DOOR_X - 16, SIDE)]:
		g._rect(img, r.position.x, r.position.y, r.size.x, r.size.y, P.WOOD_DARK)
	g._rect(img, SIDE - 2, 0, 2, H - SIDE, P.WOOD)
	g._rect(img, W - SIDE, 0, 2, H - SIDE, P.WOOD.darkened(0.2))
	g._rect(img, SIDE - 2, H - SIDE, DOOR_X - SIDE + 2, 2, P.WOOD)
	g._rect(img, DOOR_X + 16, H - SIDE, W - SIDE - DOOR_X - 14, 2, P.WOOD)
	for r: Rect2i in [Rect2i(DOOR_X - 2, H - SIDE, 2, SIDE), Rect2i(DOOR_X + 16, H - SIDE, 2, SIDE)]:
		g._rect(img, r.position.x, r.position.y, r.size.x, r.size.y, P.WOOD_HI) # door posts
	g._rect(img, DOOR_X - 4, H - SIDE - 12, 24, 10, P.DIRT[1]) # doormat
	for x in range(DOOR_X - 3, DOOR_X + 19, 2):
		g._rect(img, x, H - SIDE - 11, 1, 8, P.DIRT[0])


## A small TV with a grey-blue screen and rabbit-ear antennas, on a low two-door cabinet.
func _tv(img: Image) -> void:
	g._rect(img, 22, 38, 36, 4, P.WOOD_HI)
	g._rect(img, 22, 42, 36, 14, P.WOOD)
	g._rect(img, 39, 43, 1, 12, P.WOOD_DARK)
	g._rect(img, 36, 48, 2, 2, P.WOOD_HI)
	g._rect(img, 41, 48, 2, 2, P.WOOD_HI)
	g._rect(img, 23, 56, 3, 3, P.WOOD_DARK)
	g._rect(img, 54, 56, 3, 3, P.WOOD_DARK)
	g._rect(img, 26, 18, 28, 21, P.STONE_DARK)
	g._rect(img, 26, 18, 28, 2, P.STONE)
	g._rect(img, 29, 21, 18, 15, P.GLASS_DARK)
	g._rect(img, 30, 22, 16, 13, P.GLASS[0])
	for k in 4:
		g._px(img, 32 + k, 25 - k / 2, P.GLASS[2])
	g._rect(img, 49, 22, 3, 3, P.STONE_HI)
	g._rect(img, 49, 27, 3, 3, P.STONE_HI)
	g._rect(img, 49, 32, 3, 1, P.OUTLINE)
	g._line(img, 38, 17, 33, 6, P.STONE_DARK)
	g._line(img, 41, 17, 47, 7, P.STONE_DARK)
	g._rect(img, 37, 16, 6, 2, P.STONE_DARK)


func _plant(img: Image) -> void:
	g._rect(img, 69, 42, 10, 10, P.DIRT[1])
	g._rect(img, 68, 42, 12, 2, P.DIRT[2])
	var leaf: Array[Color] = P.TREE_LEAF
	for b in [[74, 36, 6], [70, 32, 4], [78, 31, 4], [74, 27, 4]]:
		g._disc(img, b[0], b[1], b[2], leaf[2])
		g._disc(img, b[0] - 1, b[1] - 1, b[2] - 2, leaf[4])


## Nightstand with a drawer and a lamp with a cream shade.
func _nightstand(img: Image) -> void:
	g._rect(img, 132, 38, 16, 4, P.WOOD_HI)
	g._rect(img, 132, 42, 16, 12, P.WOOD)
	g._rect(img, 133, 46, 14, 1, P.WOOD_DARK)
	g._rect(img, 139, 48, 2, 2, P.WOOD_HI)
	g._rect(img, 138, 30, 4, 8, P.STONE)
	g._rect(img, 134, 21, 12, 9, P.SAND[3])
	g._rect(img, 134, 28, 12, 2, P.DIRT[2])
	g._rect(img, 135, 21, 2, 7, P.TRIM)


## Double bed against the wall: headboard, two pillows, a folded sheet and a patchwork quilt.
func _bed(img: Image) -> void:
	g._rect(img, 150, 20, 44, 18, P.WOOD)
	g._rect(img, 150, 20, 44, 2, P.WOOD_HI)
	for x in [150, 190]:
		g._rect(img, x, 18, 4, 22, P.WOOD_DARK)
	for x in range(156, 190, 6):
		g._rect(img, x, 24, 2, 12, P.WOOD_DARK)
	g._rect(img, 153, 34, 38, 42, P.TRIM)
	for x in [156, 173]:
		g._rect(img, x, 36, 15, 9, P.TRIM)
		g._rect(img, x, 43, 15, 2, P.SAND[2])
		g._rect(img, x + 1, 37, 5, 2, P.RIM_LIGHT)
	g._rect(img, 153, 47, 38, 4, P.SAND[3])
	g._rect(img, 153, 50, 38, 1, P.SAND[1])
	for y in range(51, 75):
		for x in range(153, 191):
			var patch := ((x - 153) / 8 + (y - 51) / 8) % 3
			var c: Color = [P.ROOF[2], P.ROOF[3], P.DIRT[3]][patch]
			if (x - 153) % 8 == 0 or (y - 51) % 8 == 0:
				c = P.ROOF[1]
			img.set_pixel(x, y, c)
	g._rect(img, 150, 74, 44, 6, P.WOOD)
	g._rect(img, 150, 74, 44, 1, P.WOOD_HI)
	g._rect(img, 150, 74, 4, 8, P.WOOD_DARK)
	g._rect(img, 190, 74, 4, 8, P.WOOD_DARK)


## Round tea table with a teapot and two cups, and a stool on each side.
func _table(img: Image) -> void:
	for x in [78, 124]:
		g._ellipse(img, x + 4, 116, 5, 3, P.WOOD_HI)
		g._rect(img, x + 1, 117, 2, 5, P.WOOD_DARK)
		g._rect(img, x + 6, 117, 2, 5, P.WOOD_DARK)
	g._rect(img, 93, 112, 3, 10, P.WOOD_DARK)
	g._rect(img, 112, 112, 3, 10, P.WOOD_DARK)
	g._ellipse(img, 104, 110, 16, 7, P.WOOD)
	g._ellipse(img, 104, 109, 15, 5, P.WOOD_HI)
	g._ellipse(img, 101, 106, 4, 3, P.STONE_HI)
	g._rect(img, 104, 105, 3, 1, P.STONE_HI)
	g._rect(img, 100, 103, 2, 1, P.STONE)
	g._rect(img, 109, 107, 3, 2, P.TRIM)
	g._rect(img, 113, 108, 3, 2, P.TRIM)


## Furniture throws a soft shadow down and to the right (light from the upper left).
func _drop_shadow(img: Image, layer: Image) -> void:
	for y in range(H - 2):
		for x in range(W - 2):
			if layer.get_pixel(x, y).a > 0.5 and layer.get_pixel(x + 2, y + 2).a < 0.5 and y + 2 >= WALL:
				img.set_pixel(x + 2, y + 2, img.get_pixel(x + 2, y + 2).lerp(P.OUTLINE, 0.3))
