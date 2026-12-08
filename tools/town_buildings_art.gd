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
	var img: Image = w._img(320, 80)
	var frames := [_clinic(), _school(), _cottage(Color("e8d8b0"), Color("a0442c")), _cottage(Color("c8dce8"), Color("4a5a7a"))]
	for i in frames.size():
		img.blit_rect(frames[i], Rect2i(0, 0, 80, 80), Vector2i(i * 80, 0))
	w._save(img, "town_buildings.png")
	w._save(_dinh(), "dinh.png")
	w._save(_dinh(true), "dinh_restored.png")


func _clinic() -> Image:
	var img: Image = w._img(80, 80)
	w._shop_front(img, [Color("f2f2ee"), Color("3a8a5a"), 55, "clinic"])
	var g = w.g
	g._rect(img, 27, 27, 26, 18, Color("f8f8f8"))
	g._rect(img, 37, 29, 6, 14, Color("2aa050"))
	g._rect(img, 33, 33, 14, 6, Color("2aa050"))
	return img


func _school() -> Image:
	var img: Image = w._img(80, 80)
	w._shop_front(img, [Color("f0d870"), Color("b04a30"), 55, "school"])
	var g = w.g
	# little bell under the eaves on the right
	g._rect(img, 63, 37, 1, 3, WOOD_DARK)
	g._ellipse(img, 63.5, 42, 3, 3, Color("d8a830"))
	g._px(img, 63, 45, WOOD_DARK)
	return img


## Tiled-roof cottage: plain walls, a door, two windows with flower boxes.
func _cottage(wall: Color, roof: Color) -> Image:
	var img: Image = w._img(80, 80)
	var g = w.g
	g._rect(img, 10, 40, 60, 36, wall)
	for y in range(42, 76, 6):
		g._rect(img, 10, y, 60, 1, wall.darkened(0.07))
	for y in range(14, 42):
		var half := 22 + int((y - 14) * 0.6)
		for x in range(40 - half, 40 + half):
			var row := (y - 14) / 4
			var c := roof if row % 2 == 0 else roof.darkened(0.1)
			if (y - 14) % 4 == 3:
				c = roof.darkened(0.35)
			img.set_pixel(x, y, c)
	g._rect(img, 18, 13, 44, 2, roof.lightened(0.2))
	g._rect(img, 52, 4, 8, 12, STONE_DARK)
	g._rect(img, 53, 5, 6, 11, STONE)
	for wx in [16, 52]:
		g._rect(img, wx, 48, 12, 11, FRAME)
		g._rect(img, wx + 2, 50, 8, 7, Color("2a3440"))
		g._rect(img, wx + 2, 50, 3, 2, Color("6a8aa8"))
		g._rect(img, wx - 1, 59, 14, 3, WOOD)
		for fx in [wx + 1, wx + 5, wx + 9]:
			g._px(img, fx, 58, Color("e05a7a"))
	g._rect(img, 32, 52, 16, 24, FRAME)
	g._rect(img, 34, 54, 12, 22, WOOD)
	g._px(img, 43, 65, Color("e0b040"))
	g._rect(img, 8, 76, 64, 4, STONE_DARK)
	g._rect(img, 30, 75, 20, 3, STONE_HI)
	w.outline(img)
	return img


## Communal hall: stone plinth, red columns, dark wooden walls, a heavy tiled roof with
## upturned corners and a ridge ornament, wide double doors in the middle.
## `restored`: after the đình's restoration (dinh_restored.png, same frame): new brighter
## tiles, freshly painted columns with gold couplets, a gilded name board and red lanterns.
func _dinh(restored := false) -> Image:
	var img: Image = w._img(128, 96)
	var g = w.g
	var roof := Color("9a4630") if restored else Color("7a3a28")
	g._rect(img, 4, 82, 120, 14, STONE)
	g._rect(img, 4, 82, 120, 2, STONE_HI)
	g._rect(img, 48, 88, 32, 8, STONE_HI)
	g._rect(img, 14, 46, 100, 36, Color("5a3a22"))
	for x in range(14, 114, 5):
		g._rect(img, x, 46, 1, 36, Color("4a2e1a"))
	for x in [16, 40, 84, 108]:
		g._rect(img, x, 44, 5, 38, Color("b02a20"))
		g._rect(img, x, 44, 1, 38, Color("d04a3a"))
	g._rect(img, 52, 54, 24, 28, Color("8a2a1a"))
	g._rect(img, 63, 54, 2, 28, Color("5a1a10"))
	for y in [60, 70]:
		g._px(img, 61, y, Color("e0b040"))
		g._px(img, 66, y, Color("e0b040"))
	for wx in [26, 92]:
		g._rect(img, wx, 56, 10, 12, Color("2a1a10"))
		for x in range(wx + 1, wx + 10, 3):
			g._rect(img, x, 56, 1, 12, Color("c89850"))
	# roof: lower eave band and the main roof, both curling up at the ends
	for y in range(14, 46):
		var t := (y - 14) / 32.0
		var half := int(40 + t * 22)
		for x in range(64 - half, 64 + half):
			var c := roof if ((y - 14) / 4) % 2 == 0 else roof.darkened(0.12)
			if (x + (y / 4) * 3) % 7 == 0:
				c = roof.darkened(0.3)
			img.set_pixel(x, y, c)
	g._rect(img, 0, 42, 128, 4, roof.darkened(0.4))
	for side in [-1, 1]:
		for i in 6:
			var x: int = 64 + side * (60 + i / 2)
			g._rect(img, clampi(x, 0, 127), 41 - i, 2, 2, Color("d8b048"))
	g._rect(img, 20, 12, 88, 3, Color("d8b048"))
	g._disc(img, 64, 8, 4, Color("e8c050"))
	g._disc(img, 64, 8, 2, Color("c83a20"))
	for side in [-1, 1]:
		g._rect(img, 64 + side * 8 - 2, 8, 4, 4, Color("d8b048"))
	if restored:
		_dinh_restoration(img)
	w.outline(img)
	return img


func _dinh_restoration(img: Image) -> void:
	var g = w.g
	var gold := Color("e8c050")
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
