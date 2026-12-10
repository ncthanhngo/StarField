extends RefCounted
## The rooms inside the village's five shops (ShopInterior) for tools/generate_art.gd
## (through world_art.gd), drawn like the farmhouse room (tools/house_room_art.gd): a back
## wall with its own finish and a curtained window throwing light on the floor, a textured
## floor, furniture with rim light, outline and a soft shadow.
## shop_inside.png: five 192x144 rooms in TownArea.SHOP_FRAMES order (general, blacksmith,
## carpenter, ranch, diner). Layout numbers are mirrored in scenes/world/shop_interior.gd:
## back wall 0..WALL, side walls SIDE wide, the counter across the room (COUNTER, the cash
## box on its right half), the door gap at the bottom middle, and each shop's corner piece
## in CORNER (solid in the room).

const P := preload("res://tools/art_palette.gd")
const W := 192
const H := 144
const WALL := 32
const SIDE := 16
const DOOR := Rect2i(80, 128, 32, 16)
const COUNTER := Rect2i(48, 64, 96, 16)
const CORNER := Rect2i(146, 90, 26, 26)

var w # world_art.gd (outline, shade_volume, _planks, _rock_fill, _img, _save)
var g
var rng := RandomNumberGenerator.new()


func _init(world) -> void:
	w = world
	g = world.g
	rng.seed = 6061


func make_all() -> void:
	var img: Image = w._img(W * 5, H)
	var rooms := [_general(), _blacksmith(), _carpenter(), _ranch(), _diner()]
	for i in rooms.size():
		img.blit_rect(rooms[i], Rect2i(0, 0, W, H), Vector2i(i * W, 0))
	w._save(img, "shop_inside.png")


# --- the five rooms ----------------------------------------------------------------------

## Cô Mai's store: striped paper over panelling, plank floor, shelves of jars and seed packets,
## a rice barrel and sacks in the corner, scales on the counter.
func _general() -> Image:
	var img := _base()
	_plank_floor(img, P.EARTH)
	_papered_wall(img, P.SAND[3], P.SAND[2], P.WOOD)
	_window(img, 84, P.ROOF_BLUE)
	_rug(img, P.ROOF_BLUE)
	_walls_around(img, P.WOOD_DARK)
	_furnish(img, [
		func(l: Image) -> void: _shelf(l, 22, [P.PRODUCE[0], P.PRODUCE[1], P.PRODUCE[2], P.PRODUCE[3], P.GLASS[2]]),
		func(l: Image) -> void: _shelf(l, 126, [P.SAND[2], P.ROOF_BLUE[2], P.LANTERN_RED, P.LEAF, P.GOLD]),
		func(l: Image) -> void: _counter(l, P.WOOD, P.WOOD_HI); _scales(l, 64, 58); _cash_box(l),
		func(l: Image) -> void: _barrel(l, 150, 92, P.TRIM); _sack(l, 164, 104); _sack(l, 148, 108),
	])
	return img


## Ông Lực's forge: stone walls and flagstones, the forge glowing under its hood, tools racked
## on the wall, an anvil and the quench tub in the corner.
func _blacksmith() -> Image:
	var img := _base()
	_flag_floor(img)
	w._rock_fill(img, Rect2i(SIDE, 0, W - SIDE * 2, WALL), P.STONE.darkened(0.1), 33)
	g._rect(img, SIDE, WALL - 3, W - SIDE * 2, 3, P.STONE_DARK)
	_window(img, 112, P.ROOF_SLATE)
	_walls_around(img, P.STONE_DARK)
	_furnish(img, [
		func(l: Image) -> void: _forge(l, 22, 4),
		func(l: Image) -> void: _tool_rack(l, 60, 6),
		func(l: Image) -> void: _counter(l, P.STONE_DARK.lightened(0.2), P.STONE); _ingots(l, 60, 59); _cash_box(l),
		func(l: Image) -> void: _anvil(l, 148, 96); _barrel(l, 160, 104, P.GLASS[1]),
	])
	# The forge's glow on the floor in front of it.
	for y in range(WALL, WALL + 22):
		for x in range(18, 66):
			var d := Vector2(x - 40, (y - WALL) * 1.6).length()
			if d < 26.0:
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(P.ROOF[3], 0.25 * (1.0 - d / 26.0)))
	return img


## Đạt's workshop: log walls, a workbench along the back wall with saws and planes, sawdust
## on the planks, a stack of boards in the corner.
func _carpenter() -> Image:
	var img := _base()
	_plank_floor(img, P.EARTH)
	for i in 70: # sawdust
		g._px(img, rng.randi_range(SIDE, W - SIDE - 1), rng.randi_range(WALL + 2, H - SIDE - 1), P.SAND[3])
	_log_wall(img)
	_window(img, 136, P.ROOF_GREEN)
	_walls_around(img, P.WOOD_DARK)
	_furnish(img, [
		func(l: Image) -> void: _workbench(l, 20, 8),
		func(l: Image) -> void: _counter(l, P.WOOD, P.WOOD_HI); _plane(l, 62, 58); _cash_box(l),
		func(l: Image) -> void: _boards(l, 148, 92),
	])
	return img


## Bà Thào's ranch shop: red boards and white trim, straw on the floor, baskets of eggs on the
## shelves, feed sacks and a hay bale in the corner.
func _ranch() -> Image:
	var img := _base()
	_plank_floor(img, P.EARTH)
	for i in 120: # straw
		var x := rng.randi_range(SIDE, W - SIDE - 3)
		var y := rng.randi_range(WALL + 2, H - SIDE - 1)
		g._rect(img, x, y, 3, 1, P.THATCH[rng.randi_range(2, 3)])
	for x in range(SIDE, W - SIDE):
		for y in range(0, WALL):
			var c := P.BARN_RED if (x % 6) else P.BARN_RED.darkened(0.3)
			if y < 4 or y >= WALL - 4:
				c = P.TRIM if y >= WALL - 4 else P.WOOD_DARK
			img.set_pixel(x, y, c)
	_window(img, 84, P.ROOF_BROWN)
	_walls_around(img, P.WOOD_DARK)
	_furnish(img, [
		func(l: Image) -> void: _shelf(l, 22, [P.TRIM, P.SAND[3], P.TRIM, P.SAND[2], P.TRIM], true),
		func(l: Image) -> void: _shelf(l, 126, [P.THATCH[2], P.STONE_HI, P.THATCH[3], P.TRIM, P.THATCH[2]]),
		func(l: Image) -> void: _counter(l, P.WOOD, P.WOOD_HI); _egg_basket(l, 62, 58); _cash_box(l),
		func(l: Image) -> void: _hay(l, 148, 94); _sack(l, 166, 110),
	])
	return img


## Tùng's eatery: warm plaster with red lanterns, a checked tile floor, a shelf of bowls and
## pots, a steaming pot on the counter, a table with stools in the corner.
func _diner() -> Image:
	var img := _base()
	for y in range(WALL, H):
		for x in range(SIDE, W - SIDE):
			var c: Color = P.ROOF_CLAY[2] if ((x / 8) + (y / 8)) % 2 else P.SAND[3]
			if x % 8 == 0 or y % 8 == 0:
				c = c.darkened(0.12)
			img.set_pixel(x, y, c)
	_papered_wall(img, P.PLASTER_YELLOW, P.PLASTER_YELLOW.darkened(0.05), P.WOOD_DARK.lightened(0.15))
	_window(img, 136, P.ROOF_CLAY)
	_rug(img, P.ROOF_CLAY)
	_walls_around(img, P.WOOD_DARK)
	_furnish(img, [
		func(l: Image) -> void: _shelf(l, 22, [P.TRIM, P.ROOF_BLUE[3], P.TRIM, P.ROOF_CLAY[2], P.TRIM]),
		func(l: Image) -> void: _menu_board(l, 76, 6),
		func(l: Image) -> void: _counter(l, P.WOOD, P.WOOD_HI); _pot(l, 66, 56); _cash_box(l),
		func(l: Image) -> void: _table(l, 148, 96),
	])
	for x in [40, 108, 150]:
		_lantern(img, x, 0)
	_steam(img, 70, 44)
	return img


# --- room shell ----------------------------------------------------------------------------

func _base() -> Image:
	var img: Image = w._img(W, H)
	img.fill(P.ROOM_VOID)
	return img


## Planks across the room, ends staggered, a lit top edge and grain; the back wall's shade.
func _plank_floor(img: Image, ramp: Array) -> void:
	for y in range(WALL, H):
		var row := (y - WALL) / 8
		var within := (y - WALL) % 8
		var off := (row * 29) % 48
		for x in range(SIDE, W - SIDE):
			var board := row * 7 + (x + off) / 48
			var c: Color = ramp[3] if board % 3 else ramp[2].lerp(ramp[3], 0.5)
			if within == 7 or (x + off) % 48 == 0:
				c = ramp[1]
			elif within == 0:
				c = ramp[4]
			elif (x * 5 + board * 11) % 19 == 0 and within in [3, 4]:
				c = c.darkened(0.12)
			img.set_pixel(x, y, c)
	_wall_shade(img)


## Big flagstones in staggered courses.
func _flag_floor(img: Image) -> void:
	for y in range(WALL, H):
		var row := (y - WALL) / 12
		for x in range(SIDE, W - SIDE):
			var col := (x + row * 9) / 16
			var c: Color = P.STONE.darkened(0.04 * ((col + row) % 3))
			if (y - WALL) % 12 == 0 or (x + row * 9) % 16 == 0:
				c = P.STONE_DARK
			elif (y - WALL) % 12 == 1:
				c = P.STONE_HI
			img.set_pixel(x, y, c)
	_wall_shade(img)


func _wall_shade(img: Image) -> void:
	for y in range(WALL, WALL + 4):
		for x in range(SIDE, W - SIDE):
			img.set_pixel(x, y, img.get_pixel(x, y).lerp(P.OUTLINE, 0.32 - (y - WALL) * 0.07))


## Wall cap, paper in two-tone stripes, a chair rail, panelling and a skirting board.
func _papered_wall(img: Image, a: Color, b: Color, wood: Color) -> void:
	for x in range(SIDE, W - SIDE):
		for y in range(0, WALL):
			var c: Color
			if y < 4:
				c = P.WOOD_DARK
			elif y < 18:
				c = a if (x / 4) % 2 else b
				if y < 6:
					c = c.darkened(0.25)
			elif y < 20:
				c = wood.lightened(0.2) if y == 18 else wood
			elif y < WALL - 2:
				c = wood.darkened(0.08)
				if x % 8 == 0:
					c = wood.darkened(0.35)
				elif x % 8 == 1:
					c = wood.lightened(0.15)
			else:
				c = P.WOOD_DARK
			img.set_pixel(x, y, c)


func _log_wall(img: Image) -> void:
	w._planks(img, Rect2i(SIDE, 0, W - SIDE * 2, WALL), P.WOOD, 6)
	g._rect(img, SIDE, 0, W - SIDE * 2, 3, P.WOOD_DARK)
	g._rect(img, SIDE, WALL - 2, W - SIDE * 2, 2, P.WOOD_DARK)


## A two-pane window at `x` with curtains in `ramp`, and its light on the floor.
func _window(img: Image, x: int, ramp: Array) -> void:
	g._rect(img, x, 3, 26, 22, P.WOOD_DARK)
	g._rect(img, x + 2, 5, 22, 18, P.WOOD_HI)
	g._rect(img, x + 4, 7, 18, 14, P.GLASS[2])
	for k in 5:
		g._px(img, x + 6 + k, 15 - k, P.GLASS[3])
	g._rect(img, x + 12, 7, 2, 14, P.WOOD_HI)
	g._rect(img, x - 2, 23, 30, 3, P.TRIM)
	for side in [x - 4, x + 24]:
		g._rect(img, side, 2, 6, 21, ramp[2])
		for y in range(2, 23):
			g._px(img, side + 2, y, ramp[1])
			g._px(img, side + 4, y, ramp[3])
	for y in range(WALL, WALL + 30):
		var shift := (y - WALL) / 2
		for xx in range(x + 4 + shift, x + 22 + shift):
			if xx < W - SIDE:
				img.set_pixel(xx, y, img.get_pixel(xx, y).lerp(P.TRIM, 0.16))


## A rug by the door with a border and a diamond pattern.
func _rug(img: Image, ramp: Array) -> void:
	var r := Rect2i(70, 100, 52, 22)
	g._rect(img, r.position.x, r.position.y, r.size.x, r.size.y, ramp[1])
	g._rect(img, r.position.x + 2, r.position.y + 2, r.size.x - 4, r.size.y - 4, ramp[2])
	var c := Vector2i(r.get_center())
	for y in range(r.position.y + 4, r.end.y - 4):
		for x in range(r.position.x + 4, r.end.x - 4):
			if (absi(x - c.x) / 2 + absi(y - c.y)) % 6 == 0:
				img.set_pixel(x, y, P.SAND[3])
	for y in range(r.position.y, r.end.y, 2):
		g._rect(img, r.position.x - 2, y, 2, 1, P.TRIM)
		g._rect(img, r.end.x, y, 2, 1, P.TRIM)


## Side walls and the front wall seen from above, the doorway open with a mat inside it.
func _walls_around(img: Image, c: Color) -> void:
	for r: Rect2i in [Rect2i(0, 0, SIDE, H), Rect2i(W - SIDE, 0, SIDE, H), Rect2i(0, H - SIDE, DOOR.position.x, SIDE),
			Rect2i(DOOR.end.x, H - SIDE, W - DOOR.end.x, SIDE)]:
		g._rect(img, r.position.x, r.position.y, r.size.x, r.size.y, c)
	g._rect(img, SIDE - 2, 0, 2, H - SIDE, c.lightened(0.25))
	g._rect(img, W - SIDE, 0, 2, H - SIDE, c.darkened(0.2))
	g._rect(img, SIDE - 2, H - SIDE, DOOR.position.x - SIDE + 2, 2, c.lightened(0.25))
	g._rect(img, DOOR.end.x, H - SIDE, W - SIDE - DOOR.end.x + 2, 2, c.lightened(0.25))
	for x in [DOOR.position.x - 2, DOOR.end.x]:
		g._rect(img, x, H - SIDE, 2, SIDE, P.WOOD_HI)
	g._rect(img, DOOR.position.x + 4, H - SIDE - 10, DOOR.size.x - 8, 8, P.DIRT[1])
	for x in range(DOOR.position.x + 5, DOOR.end.x - 4, 2):
		g._rect(img, x, H - SIDE - 9, 1, 6, P.DIRT[0])


## Each piece on its own layer: rim light, outline, a soft shadow down-right, then onto the room.
func _furnish(img: Image, pieces: Array) -> void:
	for piece: Callable in pieces:
		var layer: Image = w._img(W, H)
		piece.call(layer)
		w.shade_volume(layer)
		w.outline(layer)
		for y in range(H - 2):
			for x in range(W - 2):
				if layer.get_pixel(x, y).a > 0.5 and layer.get_pixel(x + 2, y + 2).a < 0.5 and y + 2 >= WALL:
					img.set_pixel(x + 2, y + 2, img.get_pixel(x + 2, y + 2).lerp(P.OUTLINE, 0.3))
		img.blend_rect(layer, Rect2i(0, 0, W, H), Vector2i.ZERO)


# --- furniture ---------------------------------------------------------------------------

## The counter across the room: a top lit along its front edge and a panelled front.
func _counter(l: Image, body: Color, top: Color) -> void:
	var r := COUNTER
	g._rect(l, r.position.x, r.position.y, r.size.x, 6, top)
	g._rect(l, r.position.x, r.position.y + 5, r.size.x, 1, top.darkened(0.2))
	g._rect(l, r.position.x, r.position.y + 6, r.size.x, r.size.y - 6, body)
	for x in range(r.position.x + 2, r.end.x - 2, 12):
		g._rect(l, x, r.position.y + 8, 10, r.size.y - 10, body.darkened(0.12))
		g._rect(l, x, r.position.y + 8, 10, 1, body.lightened(0.12))


## The cash box on the right half of the counter (ShopInterior's register).
func _cash_box(l: Image) -> void:
	g._rect(l, 118, 56, 16, 10, P.WOOD_DARK)
	g._rect(l, 119, 57, 14, 4, P.GOLD)
	g._rect(l, 119, 61, 14, 1, P.WOOD_DARK)
	g._rect(l, 124, 63, 4, 2, P.GOLD)


## A tall shelf against the back wall with three rows of goods in `goods`; `eggs` lays eggs
## in baskets instead.
func _shelf(l: Image, x: int, goods: Array, eggs := false) -> void:
	g._rect(l, x, 2, 44, 30, P.WOOD_DARK)
	g._rect(l, x + 2, 4, 40, 26, P.WOOD.darkened(0.3))
	for row in 3:
		var y := 4 + row * 9
		g._rect(l, x + 1, y + 7, 42, 2, P.WOOD_HI)
		for k in 5:
			var cx := x + 4 + k * 8
			var c: Color = goods[(k + row) % goods.size()]
			if eggs:
				g._rect(l, cx - 1, y + 4, 7, 3, P.THATCH[1])
				g._ellipse(l, cx + 1.5, y + 3, 1.5, 2, c)
				g._ellipse(l, cx + 4, y + 3, 1.5, 2, c)
			elif (k + row) % 2 == 0: # a jar
				g._rect(l, cx, y + 1, 5, 6, c)
				g._rect(l, cx, y, 5, 1, P.WOOD_DARK)
				g._px(l, cx + 1, y + 2, c.lightened(0.35))
			else: # a packet
				g._rect(l, cx, y + 1, 5, 6, P.TRIM)
				g._rect(l, cx + 1, y + 3, 3, 3, c)


func _scales(l: Image, x: int, y: int) -> void:
	g._rect(l, x + 4, y, 2, 6, P.STONE_DARK)
	g._rect(l, x, y, 10, 1, P.STONE_DARK)
	g._ellipse(l, x + 1, y + 3, 3, 1.5, P.GOLD)
	g._ellipse(l, x + 9, y + 3, 3, 1.5, P.GOLD)


func _barrel(l: Image, x: int, y: int, top: Color) -> void:
	g._rect(l, x, y, 14, 16, P.WOOD)
	g._rect(l, x + 1, y, 12, 3, top)
	for yy in [y + 4, y + 11]:
		g._rect(l, x, yy, 14, 1, P.STONE_DARK)
	g._rect(l, x + 2, y + 4, 1, 12, P.WOOD_HI)


func _sack(l: Image, x: int, y: int) -> void:
	g._ellipse(l, x + 5, y + 6, 6, 6, P.SAND[2])
	g._ellipse(l, x + 4, y + 5, 4, 4, P.SAND[3])
	g._rect(l, x + 3, y - 1, 4, 2, P.WOOD_DARK)


## The forge: a stone hearth with glowing coals under a hood and its chimney.
func _forge(l: Image, x: int, y: int) -> void:
	g._rect(l, x + 6, y - 4, 22, 14, P.STONE_DARK) # hood
	g._rect(l, x + 12, 0, 10, 6, P.STONE_DARK)
	g._rect(l, x, y + 10, 34, 18, P.STONE)
	g._rect(l, x, y + 10, 34, 2, P.STONE_HI)
	g._rect(l, x + 4, y + 14, 26, 10, P.WOOD_DARK.darkened(0.5))
	for i in 18:
		g._px(l, x + 5 + rng.randi_range(0, 23), y + 17 + rng.randi_range(0, 6), P.ROOF[3] if i % 3 else P.GOLD)
	g._rect(l, x + 6, y + 21, 22, 3, P.ROOF[2])


func _tool_rack(l: Image, x: int, y: int) -> void:
	g._rect(l, x, y, 40, 3, P.WOOD)
	for i in 4:
		var tx := x + 4 + i * 9
		g._rect(l, tx, y + 3, 2, 16, P.WOOD_HI) # handle
		match i % 3:
			0: g._rect(l, tx - 3, y + 3, 8, 3, P.ROOF_SLATE[2]) # pickaxe head
			1: g._rect(l, tx - 2, y + 4, 5, 5, P.ROOF_SLATE[3]) # axe head
			_: g._rect(l, tx - 1, y + 16, 4, 4, P.ROOF_SLATE[1]) # hammer


func _ingots(l: Image, x: int, y: int) -> void:
	for i in 3:
		g._rect(l, x + i * 2, y + 4 - i * 2, 10, 3, [P.ROOF[2], P.STONE_HI, P.GOLD][i])


func _anvil(l: Image, x: int, y: int) -> void:
	g._rect(l, x + 4, y + 6, 8, 10, P.WOOD_DARK)
	g._rect(l, x, y, 16, 6, P.ROOF_SLATE[1])
	g._rect(l, x, y, 16, 2, P.ROOF_SLATE[3])
	g._rect(l, x - 3, y + 1, 4, 3, P.ROOF_SLATE[1])


func _workbench(l: Image, x: int, y: int) -> void:
	g._rect(l, x, y - 8, 60, 3, P.WOOD) # tool board on the wall
	for i in 5:
		g._rect(l, x + 4 + i * 12, y - 5, 2, 6, P.WOOD_DARK)
		g._rect(l, x + 2 + i * 12, y - 5, 6, 2, P.STONE)
	g._rect(l, x, y + 2, 60, 6, P.WOOD_HI)
	g._rect(l, x, y + 8, 60, 10, P.WOOD)
	g._rect(l, x + 2, y + 18, 4, 6, P.WOOD_DARK)
	g._rect(l, x + 54, y + 18, 4, 6, P.WOOD_DARK)
	g._rect(l, x + 20, y, 14, 3, P.WOOD_DARK) # a plank on the bench
	g._line(l, x + 40, y + 1, x + 50, y - 2, P.STONE_HI) # a saw


func _plane(l: Image, x: int, y: int) -> void:
	g._rect(l, x, y + 2, 12, 4, P.WOOD_HI)
	g._rect(l, x + 4, y, 4, 2, P.WOOD_DARK)


func _boards(l: Image, x: int, y: int) -> void:
	for i in 5:
		g._rect(l, x, y + i * 4, 24 - i * 2, 4, P.WOOD_HI if i % 2 == 0 else P.WOOD)
		g._rect(l, x + 23 - i * 2, y + i * 4, 1, 4, P.WOOD_DARK)


func _hay(l: Image, x: int, y: int) -> void:
	g._rect(l, x, y, 22, 14, P.THATCH[2])
	for yy in range(y + 2, y + 14, 3):
		g._rect(l, x, yy, 22, 1, P.THATCH[1])
	g._rect(l, x + 6, y, 1, 14, P.WOOD_DARK)
	g._rect(l, x + 15, y, 1, 14, P.WOOD_DARK)


func _egg_basket(l: Image, x: int, y: int) -> void:
	g._ellipse(l, x + 6, y + 5, 7, 4, P.THATCH[1])
	for k in 4:
		g._ellipse(l, x + 2 + k * 3, y + 2, 1.5, 2, P.TRIM)


func _menu_board(l: Image, x: int, y: int) -> void:
	g._rect(l, x, y, 40, 20, P.WOOD_DARK)
	g._rect(l, x + 2, y + 2, 36, 16, P.ROOF_SLATE[0])
	for row in 3:
		g._rect(l, x + 5, y + 5 + row * 4, 18 - row * 3, 1, P.TRIM)
		g._rect(l, x + 28, y + 5 + row * 4, 6, 1, P.GOLD)


func _pot(l: Image, x: int, y: int) -> void:
	g._ellipse(l, x + 6, y + 5, 7, 5, P.STONE_DARK)
	g._rect(l, x, y + 1, 12, 2, P.STONE)


func _table(l: Image, x: int, y: int) -> void:
	g._rect(l, x, y, 24, 12, P.WOOD)
	g._rect(l, x, y, 24, 3, P.WOOD_HI)
	g._rect(l, x + 2, y + 12, 3, 6, P.WOOD_DARK)
	g._rect(l, x + 19, y + 12, 3, 6, P.WOOD_DARK)
	g._ellipse(l, x + 7, y + 5, 3, 2, P.TRIM) # bowls
	g._ellipse(l, x + 16, y + 6, 3, 2, P.TRIM)
	for sx in [x - 6, x + 26]:
		g._rect(l, sx, y + 6, 5, 4, P.WOOD_HI)
		g._rect(l, sx + 1, y + 10, 3, 5, P.WOOD_DARK)


func _lantern(img: Image, x: int, y: int) -> void:
	g._rect(img, x, y, 1, 4, P.WOOD_DARK)
	g._ellipse(img, x + 0.5, y + 8, 4, 4.5, P.LANTERN_RED)
	g._rect(img, x - 2, y + 4, 5, 1, P.GOLD)
	g._rect(img, x - 2, y + 12, 5, 1, P.GOLD)
	g._px(img, x - 1, y + 7, P.ROOF[3])


func _steam(img: Image, x: int, y: int) -> void:
	for k in 8:
		g._px(img, x + int(sin(k * 0.9) * 2.0), y + 8 - k, Color(P.TRIM, 0.6))
		g._px(img, x + 4 + int(cos(k * 0.8) * 2.0), y + 7 - k, Color(P.TRIM, 0.5))
