extends RefCounted
## Village buildings beyond the shops, for tools/generate_art.gd (through world_art.gd):
## town_buildings.png = clinic, school and two cottages (80x80 frames, door at the bottom
## centre), dinh.png = the communal hall (đình làng), 128x96.

const P := preload("res://tools/art_palette.gd")
const WOOD := P.WOOD
const WOOD_DARK := P.WOOD_DARK
const STONE := P.STONE
const STONE_HI := P.STONE_HI
const STONE_DARK := P.STONE_DARK
const FRAME := Color("eeeae0")

var w # world_art.gd; w.g is the generator with the shape helpers


func _init(world) -> void:
	w = world


func make_all() -> void:
	w._save(_dinh(), "dinh.png")
	w._save(_dinh(true), "dinh_restored.png")


## Communal hall: stone plinth, red columns, dark wooden walls, a heavy tiled roof with
## upturned corners and a ridge ornament, wide double doors in the middle.
## `restored`: after the đình's restoration (dinh_restored.png, same frame): new brighter
## tiles, freshly painted columns with gold couplets, a gilded name board and red lanterns.
func _dinh(restored := false) -> Image:
	var img: Image = w._img(128, 96)
	var g = w.g
	var roof: Array = P.ROOF_CLAY if restored else P.ROOF_BROWN
	var red: Color = P.LANTERN_RED if restored else P.BARN_RED.darkened(0.15)
	# Stone plinth with three steps up to the doors.
	g._rect(img, 6, 78, 116, 12, P.STONE_DARK)
	for x in range(7, 121, 7):
		g._rect(img, x, 79, 6, 4, P.STONE.lightened(0.05 * ((x / 7) % 3)))
		g._rect(img, x + 3, 84, 6, 4, P.STONE.darkened(0.06 * ((x / 7) % 2)))
	for i in 3:
		g._rect(img, 46 - i * 3, 84 + i * 3, 36 + i * 6, 3, P.STONE_HI if i % 2 == 0 else P.STONE)
		g._rect(img, 46 - i * 3, 84 + i * 3, 36 + i * 6, 1, P.STONE_GLINT)
	# Dark timber walls with lattice panels between the columns.
	g._rect(img, 12, 50, 104, 28, P.WOOD_DARK)
	for x in range(13, 115, 4):
		g._rect(img, x, 50, 1, 28, P.WOOD_DARK.darkened(0.25))
	for y in [56, 66]:
		g._rect(img, 12, y, 104, 1, P.WOOD_DARK.lightened(0.18))
	for wx in [26, 92]:
		g._rect(img, wx - 1, 55, 12, 14, P.WOOD)
		g._rect(img, wx, 56, 10, 12, P.WOOD_DARK.darkened(0.4))
		for x in range(wx + 1, wx + 10, 3):
			g._rect(img, x, 56, 1, 12, P.THATCH[2])
		g._rect(img, wx, 61, 10, 1, P.THATCH[2])
	# Red lacquered double doors with gold studs.
	g._rect(img, 50, 54, 28, 24, P.WOOD_DARK.darkened(0.3))
	g._rect(img, 52, 56, 24, 22, red)
	g._rect(img, 63, 56, 2, 22, red.darkened(0.35))
	for y in range(59, 76, 5):
		for x in [55, 59, 68, 72]:
			g._px(img, x, y, P.GOLD)
	# Columns: round red posts, lit on the left.
	for x in [14, 38, 86, 110]:
		g._rect(img, x, 46, 6, 33, red)
		g._rect(img, x, 46, 2, 33, red.lightened(0.2))
		g._rect(img, x + 5, 46, 1, 33, red.darkened(0.3))
		g._rect(img, x - 1, 77, 8, 2, P.STONE_HI)
	# Lower roof: a wide band all round, tiles in rows, curling up at the corners.
	_dinh_roof(img, g, roof, 36, 50, 48, 64)
	# The frieze between the tiers (cổ diêm): dark boards with little panels.
	g._rect(img, 24, 29, 80, 8, P.WOOD_DARK)
	for x in range(26, 102, 6):
		g._rect(img, x, 31, 4, 4, red.darkened(0.2))
	# Upper roof, its ridge with gilded ends and the pearl in the middle.
	_dinh_roof(img, g, roof, 8, 30, 30, 46)
	g._rect(img, 32, 5, 64, 4, roof[0])
	g._rect(img, 32, 5, 64, 1, roof[3])
	for side in [-1, 1]:
		for i in 6: # the dragon tails curling up off the ridge ends
			g._rect(img, 64 + side * (32 + i) - 1, 6 - i / 2, 2, 2, P.GOLD)
		for i in 5: # and off the eave corners
			g._rect(img, 64 + side * (63 - i / 2) - 1, 47 - i, 2, 2, P.GOLD)
			g._rect(img, 64 + side * (46 - i / 2) - 1, 27 - i, 2, 2, P.GOLD)
	g._disc(img, 64, 4, 4, P.GOLD)
	g._disc(img, 64, 4, 2, P.LANTERN_RED)
	if restored:
		_dinh_restoration(img)
	w.shade_volume(img)
	w.outline(img)
	w.bake_shadow(img, Vector2i(4, 2))
	return img


## One tier of the đình's roof from `top` to `bottom`, `half0` wide at the top and `half1`
## at the eave: tile rows, the left lit and the right shaded, a dark eave line.
func _dinh_roof(img: Image, g, ramp: Array, top: int, bottom: int, half0: int, half1: int) -> void:
	for y in range(top, bottom):
		var t := (y - top) / float(bottom - top)
		var half := int(lerpf(half0, half1, t))
		var row := (y - top) / 3
		for x in range(64 - half, 64 + half):
			if x < 0 or x >= 128:
				continue
			var lit := x < 64 - (y - top) / 4
			var c: Color = ramp[2] if lit else ramp[1]
			if (y - top) % 3 == 2:
				c = ramp[0]
			elif (x + row * 2) % 5 == 0:
				c = ramp[1] if lit else ramp[0]
			img.set_pixel(x, y, c)
	g._rect(img, 64 - half1, bottom - 2, half1 * 2, 2, ramp[0])


func _dinh_restoration(img: Image) -> void:
	var g = w.g
	var gold := P.GOLD
	for x in [16, 40, 84, 108]: # couplet boards on the columns
		g._rect(img, x, 50, 5, 26, Color("c8321f"))
		g._rect(img, x + 1, 50, 1, 26, Color("e05a40"))
		for y in range(53, 74, 5):
			g._rect(img, x + 2, y, 1, 2, gold)
	g._rect(img, 50, 47, 28, 6, Color("2a1a10")) # name board above the doors
	g._rect(img, 51, 48, 26, 4, Color("8a2a1a"))
	for x in range(53, 76, 4):
		g._rect(img, x, 49, 2, 2, gold)
	for lx in [30, 98]: # red lanterns under the eave
		g._rect(img, lx, 46, 1, 3, Color("4a2e1a"))
		g._disc(img, lx, 51, 3, Color("d0302a"))
		g._rect(img, lx - 2, 51, 5, 1, gold)
		g._rect(img, lx, 55, 1, 2, gold)
