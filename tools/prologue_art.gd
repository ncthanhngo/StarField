extends RefCounted
## Art of the opening (MQ00) for tools/generate_art.gd (through world_art.gd), colours from
## art_palette.gd. Rects are room px; ApartmentInterior keeps the same numbers.
## - apartment_inside.png (ROOM_W x ROOM_H): mother's rented flat in Hà Nội, from above like the
##   other rooms: parquet floor, a back wall with an emptied bookshelf, a window onto tiled roofs
##   and power lines, mother's dresser (the drawer with the postcard), a kitchen counter, a bed,
##   the player's desk and laptop, a rug; the right wall has a glass door onto the balcony
##   (BALCONY: tiles, a railing, potted plants), where mother takes her call.
## - apartment_props.png: PROP x PROP frames of the things to pack: 0 books, 1 clothes, 2 bowls.
## - apartment_boxes.png: BOX_W x BOX_H frames, one row per box (0 books, 1 clothes, 2 dishes:
##   its sticker colour), columns: 0 open and empty, 1 half full, 2 taped shut.
## - postcard.png (128x80): the old postcard: a fishing village under a rocky headland, boats
##   drawn up on the beach, a white border and the printed name strip.
## - bus_ride.png (RIDE_W x RIDE_H, tiles left-right): the coast at dawn for the coach ride: sky,
##   sea, white sand, a few casuarinas, the coast road along the bottom.
## - coach.png (56x28): the night coach, side view, facing right.

const P := preload("res://tools/art_palette.gd")
const ROOM_W := 256
const ROOM_H := 176
const FLOOR := Rect2i(16, 40, 200, 120)
const BALCONY := Rect2i(224, 40, 28, 120)
const GLASS_DOOR := Rect2i(216, 70, 8, 52)
const BED := Rect2i(20, 46, 30, 46)
const SHELF := Rect2i(58, 20, 30, 20)
const WINDOW := Rect2i(98, 12, 28, 22)
const DRESSER := Rect2i(140, 26, 32, 22)
const COUNTER := Rect2i(180, 22, 34, 22)
const DESK := Rect2i(20, 122, 36, 24)
const PROP := 16
const BOX_W := 24
const BOX_H := 20
const STICKERS: Array[Color] = [Color("324a88"), Color("c44a3a"), Color("2f7a2a")] # = ROOF_BLUE[1], ROOF[2], LEAF_DARK
const RIDE_W := 640
const RIDE_H := 180

var w # world_art.gd
var g # the generator's shape helpers
var rng := RandomNumberGenerator.new()


func _init(world) -> void:
	w = world
	g = world.g
	rng.seed = 1100


func make_all() -> void:
	w._save(_room(), "apartment_inside.png")
	w._save(_props(), "apartment_props.png")
	w._save(_boxes(), "apartment_boxes.png")
	w._save(_postcard(), "postcard.png")
	w._save(_ride(), "bus_ride.png")
	w._save(_coach(), "coach.png")


func _room() -> Image:
	var img: Image = w._img(ROOM_W, ROOM_H)
	img.fill(P.ROOM_VOID)
	# parquet floor
	g._rect(img, FLOOR.position.x, FLOOR.position.y, FLOOR.size.x, FLOOR.size.y, P.WOOD)
	for y in range(FLOOR.position.y, FLOOR.end.y, 6):
		g._rect(img, FLOOR.position.x, y, FLOOR.size.x, 1, P.WOOD.darkened(0.2))
		for x in range(FLOOR.position.x + (12 if (y / 6) % 2 else 0), FLOOR.end.x, 24):
			g._rect(img, x, y, 1, 6, P.WOOD.darkened(0.2))
	# walls
	g._rect(img, 16, 8, 200, 32, P.PLASTER_CREAM)
	g._rect(img, 16, 8, 200, 3, P.PLASTER_WHITE)
	g._rect(img, 16, 38, 200, 2, P.WOOD_DARK)
	for r: Rect2i in [Rect2i(8, 8, 8, 160), Rect2i(216, 8, 8, 160), Rect2i(8, 160, 216, 8)]:
		g._rect(img, r.position.x, r.position.y, r.size.x, r.size.y, P.STONE)
	g._rect(img, 120, 12, 6, 4, P.STONE_DARK) # a calendar
	g._rect(img, 120, 16, 6, 6, P.PLASTER_WHITE)
	g._rect(img, 121, 18, 4, 1, P.LANTERN_RED)
	# the balcony beyond the glass door: grey tiles, a railing, potted plants
	g._rect(img, BALCONY.position.x, BALCONY.position.y - 8, BALCONY.size.x, BALCONY.size.y + 16, P.STONE_HI)
	for y in range(BALCONY.position.y - 8, BALCONY.end.y + 8, 8):
		g._rect(img, BALCONY.position.x, y, BALCONY.size.x, 1, P.STONE)
	g._rect(img, BALCONY.end.x - 2, BALCONY.position.y - 8, 2, BALCONY.size.y + 16, P.STONE_DARK)
	for y in range(BALCONY.position.y - 6, BALCONY.end.y + 8, 5):
		g._rect(img, BALCONY.end.x - 4, y, 4, 1, P.STONE_DARK)
	for py in [BALCONY.position.y + 6, BALCONY.end.y - 10]:
		g._rect(img, BALCONY.position.x + 4, py, 8, 7, P.BARN_RED)
		g._disc(img, BALCONY.position.x + 8, py - 2, 5, P.LEAF)
	g._rect(img, GLASS_DOOR.position.x, GLASS_DOOR.position.y, GLASS_DOOR.size.x, GLASS_DOOR.size.y, P.GLASS[1])
	g._rect(img, GLASS_DOOR.position.x, GLASS_DOOR.position.y + GLASS_DOOR.size.y / 2, GLASS_DOOR.size.x, 1, P.STONE_DARK)
	g._rect(img, GLASS_DOOR.position.x + 1, GLASS_DOOR.position.y + 2, 1, GLASS_DOOR.size.y - 4, P.GLASS[2])
	# the window: tiled roofs, a power-line tangle, a night sky
	g._rect(img, WINDOW.position.x - 1, WINDOW.position.y - 1, WINDOW.size.x + 2, WINDOW.size.y + 2, P.WOOD_DARK)
	g._rect(img, WINDOW.position.x, WINDOW.position.y, WINDOW.size.x, WINDOW.size.y, P.GLASS_DARK)
	g._rect(img, WINDOW.position.x, WINDOW.position.y + 13, WINDOW.size.x, 9, P.ROOF[0])
	g._rect(img, WINDOW.position.x + 7, WINDOW.position.y + 9, 9, 13, P.ROOF_CLAY[0])
	g._px(img, WINDOW.position.x + 10, WINDOW.position.y + 12, P.PLASTER_YELLOW)
	g._px(img, WINDOW.position.x + 20, WINDOW.position.y + 16, P.PLASTER_YELLOW)
	g._line(img, WINDOW.position.x, WINDOW.position.y + 6, WINDOW.end.x - 1, WINDOW.position.y + 9, P.OUTLINE)
	g._line(img, WINDOW.position.x, WINDOW.position.y + 8, WINDOW.end.x - 1, WINDOW.position.y + 5, P.OUTLINE)
	g._rect(img, WINDOW.position.x + 13, WINDOW.position.y, 1, WINDOW.size.y, P.WOOD_DARK)
	# the emptied bookshelf
	g._rect(img, SHELF.position.x, SHELF.position.y, SHELF.size.x, SHELF.size.y, P.WOOD_DARK)
	for y in [SHELF.position.y + 6, SHELF.position.y + 13]:
		g._rect(img, SHELF.position.x + 2, y, SHELF.size.x - 4, 1, P.WOOD)
	g._rect(img, SHELF.position.x + 3, SHELF.position.y + 2, 3, 4, P.GLASS[0]) # one book left behind
	# mother's dresser: two drawers, a mirror, a framed photo
	g._rect(img, DRESSER.position.x, DRESSER.position.y, DRESSER.size.x, DRESSER.size.y, P.WOOD_DARK)
	for k in 2:
		var dy := DRESSER.position.y + 8 + k * 7
		g._rect(img, DRESSER.position.x + 2, dy, DRESSER.size.x - 4, 6, P.WOOD)
		g._rect(img, DRESSER.position.x + 14, dy + 2, 4, 1, P.GOLD)
	g._rect(img, DRESSER.position.x + 4, DRESSER.position.y - 10, 12, 12, P.WOOD_DARK)
	g._rect(img, DRESSER.position.x + 5, DRESSER.position.y - 9, 10, 10, P.GLASS[2])
	g._rect(img, DRESSER.position.x + 22, DRESSER.position.y + 1, 6, 5, P.GOLD)
	g._rect(img, DRESSER.position.x + 23, DRESSER.position.y + 2, 4, 3, P.SEA[2])
	# the kitchen counter: a sink, a rice cooker
	g._rect(img, COUNTER.position.x, COUNTER.position.y, COUNTER.size.x, COUNTER.size.y, P.PLASTER_WHITE)
	g._rect(img, COUNTER.position.x, COUNTER.end.y - 3, COUNTER.size.x, 3, P.STONE)
	g._rect(img, COUNTER.position.x + 3, COUNTER.position.y + 4, 10, 7, P.STONE)
	g._rect(img, COUNTER.position.x + 4, COUNTER.position.y + 5, 8, 5, P.GLASS[0])
	g._ellipse(img, COUNTER.end.x - 7, COUNTER.position.y + 8, 4, 4, P.LANTERN_RED.darkened(0.2))
	# the bed, its blanket thrown back
	g._rect(img, BED.position.x, BED.position.y, BED.size.x, BED.size.y, P.WOOD_DARK)
	g._rect(img, BED.position.x + 2, BED.position.y + 2, BED.size.x - 4, BED.size.y - 4, P.PLASTER_BLUE)
	g._rect(img, BED.position.x + 4, BED.position.y + 4, BED.size.x - 8, 8, P.PLASTER_WHITE)
	g._rect(img, BED.position.x + 2, BED.position.y + 26, BED.size.x - 4, 16, P.GLASS[0])
	# the player's desk, the laptop's glow, a chair
	g._rect(img, DESK.position.x, DESK.position.y, DESK.size.x, DESK.size.y, P.WOOD)
	g._rect(img, DESK.position.x, DESK.end.y - 2, DESK.size.x, 2, P.WOOD_DARK)
	g._rect(img, DESK.position.x + 10, DESK.position.y + 3, 16, 10, P.STONE_DARK)
	g._rect(img, DESK.position.x + 11, DESK.position.y + 4, 14, 8, P.GLASS[1])
	g._rect(img, DESK.position.x + 9, DESK.position.y + 13, 18, 3, P.STONE)
	g._rect(img, DESK.position.x + 28, DESK.position.y + 4, 4, 5, P.PLASTER_WHITE) # a cold coffee
	g._rect(img, DESK.end.x + 2, DESK.position.y + 6, 9, 10, P.WOOD_DARK)
	# a rug
	g._ellipse(img, 116, 92, 22, 11, P.LANTERN_RED.darkened(0.25))
	g._ellipse(img, 116, 92, 18, 8, P.LANTERN_RED)
	w.outline(img)
	return img


func _props() -> Image:
	var img: Image = w._img(PROP * 3, PROP)
	# 0: a stack of books
	for k in 4:
		var c: Color = [P.GLASS[0], P.BARN_RED, P.GOLD, P.LEAF_DARK][k]
		g._rect(img, 3 + k % 2, 12 - k * 3, 10, 3, c)
		g._rect(img, 3 + k % 2, 12 - k * 3, 10, 1, c.lightened(0.3))
		g._rect(img, 11 + k % 2, 12 - k * 3, 2, 3, P.PLASTER_WHITE)
	# 1: folded clothes
	g._rect(img, PROP + 2, 9, 12, 5, P.PLASTER_BLUE)
	g._rect(img, PROP + 3, 5, 10, 4, P.LANTERN_RED.darkened(0.15))
	g._rect(img, PROP + 4, 2, 8, 3, P.STONE_HI)
	g._rect(img, PROP + 7, 5, 2, 4, P.LANTERN_RED.darkened(0.35))
	# 2: bowls and plates
	g._ellipse(img, PROP * 2 + 8, 12, 6, 2.5, P.PLASTER_WHITE)
	g._ellipse(img, PROP * 2 + 8, 9, 5, 2.5, P.GLASS[1])
	g._ellipse(img, PROP * 2 + 8, 6, 4, 2.5, P.PLASTER_WHITE)
	g._rect(img, PROP * 2 + 6, 6, 4, 1, P.SEA[2])
	w.outline(img)
	w.bake_shadow(img, Vector2i(1, 1))
	return img


func _boxes() -> Image:
	var img: Image = w._img(BOX_W * 3, BOX_H * 3)
	var card: Color = P.EARTH[2]
	for row in 3:
		for col in 3:
			var x := col * BOX_W + 2
			var y := row * BOX_H + 4
			g._rect(img, x, y, BOX_W - 4, BOX_H - 6, card)
			g._rect(img, x, y, BOX_W - 4, 2, card.lightened(0.25))
			g._rect(img, x + 2, y + 6, 6, 5, STICKERS[row])
			if col == 2: # taped shut
				g._rect(img, x + (BOX_W - 4) / 2 - 1, y, 3, BOX_H - 6, P.STONE_HI)
			else: # open flaps, and what is in it
				g._rect(img, x - 2, y - 2, 5, 3, card.darkened(0.15))
				g._rect(img, x + BOX_W - 7, y - 2, 5, 3, card.darkened(0.15))
				g._rect(img, x + 2, y + 1, BOX_W - 8, 3, P.ROOM_VOID)
				if col == 1:
					g._rect(img, x + 4, y, BOX_W - 12, 3, STICKERS[row].lightened(0.3))
	w.outline(img)
	w.bake_shadow(img, Vector2i(1, 1))
	return img


func _postcard() -> Image:
	var img: Image = w._img(128, 80)
	img.fill(P.PLASTER_CREAM)
	var pic := Rect2i(6, 6, 116, 58)
	g._rect(img, pic.position.x, pic.position.y, pic.size.x, 30, P.GLASS[2]) # sky
	g._ellipse(img, 98, 16, 6, 6, P.PLASTER_YELLOW) # sun
	g._rect(img, pic.position.x, 36, pic.size.x, 18, P.SEA[2]) # sea
	for x in range(10, 120, 9):
		g._rect(img, x, 40 + (x / 9) % 3 * 4, 4, 1, P.SEA[3])
	# the rocky headland running out into the sea on the left, the hills behind
	g._ellipse(img, 30, 36, 30, 14, P.HEADLAND[1])
	g._ellipse(img, 24, 32, 18, 10, P.HEADLAND[2])
	g._rect(img, 6, 36, 40, 6, P.HEADLAND[0])
	g._ellipse(img, 86, 34, 40, 8, P.GRASS[1])
	# the village: houses under the hill, the beach, boats drawn up
	g._rect(img, pic.position.x, 52, pic.size.x, 12, P.SAND[2])
	for i in 7:
		var hx := 48 + i * 10
		g._rect(img, hx, 44, 8, 6, P.PLASTER_WHITE if i % 2 else P.PLASTER_YELLOW)
		g._rect(img, hx - 1, 41, 10, 3, P.ROOF[2] if i % 3 else P.ROOF_BLUE[1])
	for bx in [30, 52, 70, 96]:
		g._ellipse(img, bx, 57, 6, 2, P.ROOF_BLUE[1])
		g._rect(img, bx - 4, 55, 8, 1, P.WOOD_DARK)
	for bx in [62, 84]: # round basket boats
		g._disc(img, bx, 59, 2, P.WOOD)
	# the border (trims what ran over the picture), the printed name strip, age stains
	for r: Rect2i in [Rect2i(0, 0, 128, 6), Rect2i(0, 0, 6, 80), Rect2i(122, 0, 6, 80), Rect2i(0, 64, 128, 16)]:
		g._rect(img, r.position.x, r.position.y, r.size.x, r.size.y, P.PLASTER_CREAM)
	g._rect(img, 6, 66, 116, 8, P.PLASTER_WHITE)
	g._rect(img, 40, 68, 48, 4, P.SEA[1])
	for i in 40:
		g._px(img, rng.randi_range(0, 127), rng.randi_range(0, 79), P.SAND[1])
	w.outline(img)
	return img


func _ride() -> Image:
	var img: Image = w._img(RIDE_W, RIDE_H)
	for y in 80: # a dawn sky, pink to blue
		g._rect(img, 0, y, RIDE_W, 1, P.PLASTER_YELLOW.lerp(P.GLASS[1], y / 80.0))
	for i in 6: # far headlands, half under the horizon
		var hx := 40 + i * 110
		g._ellipse(img, hx, 82, 34, 10, P.HEADLAND[2])
		g._ellipse(img, hx - 6, 80, 16, 8, P.HEADLAND[1])
	g._rect(img, 0, 80, RIDE_W, 50, P.SEA[2])
	for i in 120:
		var x := rng.randi_range(0, RIDE_W - 6)
		g._rect(img, x, rng.randi_range(84, 126), rng.randi_range(3, 6), 1, P.SEA[3])
	g._rect(img, 0, 126, RIDE_W, 20, P.SAND[2])
	for i in 80:
		g._px(img, rng.randi_range(0, RIDE_W - 1), rng.randi_range(127, 144), P.SAND[1])
	for i in 9: # casuarinas along the road
		var tx := 20 + i * 71
		g._rect(img, tx, 132, 2, 14, P.TREE_BARK[1])
		for k in 4:
			g._ellipse(img, tx + 1, 124 + k * 4, 5 + k, 3, P.TREE_LEAF[1 + k % 2])
	for i in 4: # basket boats on the sand
		g._disc(img, 60 + i * 160, 138, 4, P.WOOD)
		g._disc(img, 60 + i * 160, 137, 2, P.WOOD_DARK)
	g._rect(img, 0, 146, RIDE_W, 34, P.STONE_DARK) # the road
	g._rect(img, 0, 146, RIDE_W, 2, P.STONE)
	for x in range(0, RIDE_W, 32):
		g._rect(img, x, 162, 14, 2, P.PLASTER_WHITE)
	return img


func _coach() -> Image:
	var img: Image = w._img(56, 28)
	g._rect(img, 2, 4, 52, 18, P.PLASTER_WHITE)
	g._rect(img, 2, 15, 52, 3, P.SEA[1])
	g._rect(img, 2, 18, 52, 2, P.LANTERN_RED)
	for x in range(6, 44, 8):
		g._rect(img, x, 7, 6, 6, P.GLASS_DARK)
		g._rect(img, x, 7, 6, 1, P.GLASS[1])
	g._rect(img, 46, 6, 8, 8, P.GLASS[1]) # the windscreen
	g._rect(img, 52, 16, 2, 2, P.PLASTER_YELLOW) # headlight
	for wx in [12, 42]:
		g._disc(img, wx, 22, 4, P.OUTLINE)
		g._disc(img, wx, 22, 2, P.STONE)
	w.outline(img)
	return img
