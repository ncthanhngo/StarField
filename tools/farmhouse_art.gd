extends RefCounted
## The farmhouse for tools/generate_art.gd (through world_art.gd): a small log cabin with a
## steep red shingle roof, a front gable with a round attic window, two windows with flower
## boxes, a double door under a little hood and a stone chimney.
## 104x104; door bottom-centre at (52, 96); baked shadow to the right and below.
## Measurements used by the map are in MapBuilder (HOUSE_*).

const P := preload("res://tools/art_palette.gd")
const W := 104
const H := 104
const CX := 52
const EAVE := 56 # bottom of the roof
const WALL_TOP := 50
const WALL_BOTTOM := 90
const DOOR_BOTTOM := 96

var roof: Array = P.ROOF
var plaster := false # the tiled house of the third upgrade: lime-washed walls, curled roof ends
var w # world_art.gd (outline, shade_volume, bake_shadow, _planks, _img, _save); w.g draws shapes
var rng := RandomNumberGenerator.new()


func _init(world) -> void:
	w = world
	rng.seed = 38


func make_all() -> void:
	w._save(_farmhouse(), "farmhouse.png")
	roof = P.ROOF_SLATE # the neighbour's cabin (scenery): same house, slate roof
	w._save(_farmhouse(), "cabin.png")
	roof = P.ROOF
	plaster = true
	w._save(_farmhouse(), "farmhouse_tile.png")
	plaster = false


func _farmhouse() -> Image:
	var img: Image = w._img(W, H)
	var g = w.g
	_walls(img, g)
	_roof(img, g)
	_gable(img, g)
	# Stone chimney rising from the right slope.
	g._rect(img, CX + 18, 8, 10, 26, P.STONE_DARK)
	for y in range(9, 34, 4):
		for x in range(CX + 19, CX + 27, 4):
			g._rect(img, x + (2 if (y / 4) % 2 == 0 else 0), y, 3, 3, P.STONE.lightened(rng.randf_range(-0.05, 0.1)))
	g._rect(img, CX + 16, 6, 14, 3, P.STONE_HI)
	_window(img, g, CX - 30)
	_window(img, g, CX + 16)
	_door(img, g)
	w.shade_volume(img)
	w.outline(img)
	w.bake_shadow(img, Vector2i(5, 3))
	return img


## Log walls on a stone footing, with round log ends at the corners.
func _walls(img: Image, g) -> void:
	var l := CX - 36
	var r := CX + 36
	if plaster:
		g._rect(img, l, WALL_TOP, r - l, WALL_BOTTOM - WALL_TOP, Color("f2e2b8"))
		for y in range(WALL_TOP + 3, WALL_BOTTOM, 7):
			g._rect(img, l, y, r - l, 1, Color("e2cc98"))
		for x in [l, r - 5, CX - 22, CX + 17]: # brick pillars between the bays
			g._rect(img, x, WALL_TOP, 5, WALL_BOTTOM - WALL_TOP, Color("b05a3a"))
			for y in range(WALL_TOP + 1, WALL_BOTTOM, 4):
				g._rect(img, x, y, 5, 1, Color("8a3a2c"))
	else:
		w._planks(img, Rect2i(l, WALL_TOP, r - l, WALL_BOTTOM - WALL_TOP), P.WOOD, 5)
	for y in (range(WALL_TOP + 2, WALL_BOTTOM, 5) if not plaster else []):
		for x in [l - 1, r - 4]:
			g._ellipse(img, x + 2.5, y + 0.5, 3, 2.5, P.WOOD_HI)
			g._px(img, x + 2, y, P.WOOD)
			g._px(img, x + 3, y + 1, P.WOOD_DARK)
	g._rect(img, l - 3, WALL_BOTTOM, r - l + 6, 7, P.STONE_DARK)
	for x in range(l - 2, r + 3, 6):
		g._rect(img, x, WALL_BOTTOM + 1, 5, 3, P.STONE.lightened(rng.randf_range(-0.04, 0.1)))
		g._rect(img, x + 3, WALL_BOTTOM + 4, 5, 2, P.STONE.darkened(rng.randf_range(0.0, 0.1)))


## Red shingles from the ridge down to the eaves: lit on the left slope, shaded on the right.
func _roof(img: Image, g) -> void:
	for y in range(4, EAVE):
		var half := int((y - 4) * 0.9) + 2
		var row := (y - 4) / 4
		for x in range(CX - half, CX + half):
			if x < 0 or x >= W:
				continue
			var lit := x < CX
			var c: Color = roof[2] if lit else roof[1]
			if (y - 4) % 4 == 3:
				c = roof[0]
			elif (x + row * 3) % 7 == 0:
				c = roof[1] if lit else roof[0]
			elif lit and (y - 4) % 4 == 0:
				c = roof[3]
			img.set_pixel(x, y, c)
	# Ridge cap and the eave board.
	g._rect(img, CX - 2, 2, 4, 4, roof[3])
	g._rect(img, CX - 49, EAVE - 2, 98, 2, roof[0])
	if plaster: # the ridge and eave ends curl up
		g._rect(img, CX - 8, 1, 16, 3, roof[0])
		for s in [-1, 1]:
			g._rect(img, CX + s * 9 - (1 if s < 0 else 0), 0, 2, 2, roof[0])
			g._rect(img, CX + s * 50 - (2 if s < 0 else 0), EAVE - 6, 3, 4, roof[0])


## The front gable under the roof: vertical boards, cream trim, a round attic window.
func _gable(img: Image, g) -> void:
	for y in range(18, WALL_TOP):
		var half := int((y - 18) * 0.9)
		for x in range(CX - half, CX + half):
			var c: Color = P.WOOD_HI if (x - CX) % 5 != 0 else P.WOOD
			img.set_pixel(x, y, c)
		g._px(img, CX - half - 1, y, P.TRIM)
		g._px(img, CX + half, y, P.TRIM)
		g._px(img, CX - half - 2, y, P.TRIM)
		g._px(img, CX + half + 1, y, P.TRIM)
	g._rect(img, CX - 30, WALL_TOP - 1, 60, 2, P.TRIM)
	g._disc(img, CX, 36, 6, P.TRIM)
	g._disc(img, CX, 36, 4.5, P.GLASS_DARK)
	g._rect(img, CX - 4, 36, 9, 1, P.TRIM)
	g._rect(img, CX, 32, 1, 9, P.TRIM)
	g._px(img, CX - 2, 34, Color(1, 1, 1, 0.8))


## 14x12 window with a cream frame and a flower box below it.
func _window(img: Image, g, x: int) -> void:
	g._rect(img, x, 60, 14, 13, P.TRIM)
	g._rect(img, x + 2, 62, 10, 9, P.GLASS_DARK)
	g._rect(img, x + 2, 62, 10, 4, P.GLASS_DARK.lightened(0.15))
	g._rect(img, x + 6, 62, 2, 9, P.TRIM)
	g._rect(img, x + 2, 66, 10, 1, P.TRIM)
	g._line(img, x + 3, 69, x + 5, 63, Color(1, 1, 1, 0.55))
	g._rect(img, x - 1, 73, 16, 5, P.WOOD_DARK)
	g._rect(img, x - 1, 73, 16, 1, P.WOOD)
	var flowers := [Color("f07890"), Color("ffd84a"), Color("ffffff"), Color("e04a3a")]
	for i in 6:
		var fx := x + 1 + i * 2 + rng.randi_range(0, 1)
		g._px(img, fx, 72, P.LEAF_DARK)
		g._px(img, fx, 71, P.LEAF)
		g._px(img, fx + (i % 2), 70, flowers[(i + x) % flowers.size()])


## Double door under a small shingle hood, a stone step in front.
func _door(img: Image, g) -> void:
	g._rect(img, CX - 10, 63, 20, 3, roof[1])
	g._rect(img, CX - 10, 63, 20, 1, roof[3])
	g._rect(img, CX - 9, 66, 18, DOOR_BOTTOM - 4 - 66, P.TRIM)
	for i in 2:
		var x := CX - 7 + i * 7
		g._rect(img, x, 68, 7, DOOR_BOTTOM - 4 - 68, P.WOOD_DARK.lightened(0.25))
		for py in range(70, DOOR_BOTTOM - 4, 6):
			g._rect(img, x + 1, py, 5, 4, P.WOOD_DARK.lightened(0.12))
		g._rect(img, x + 1, 70, 5, 4, P.GLASS_DARK)
	g._rect(img, CX, 68, 1, DOOR_BOTTOM - 4 - 68, P.WOOD_DARK)
	g._px(img, CX - 2, 80, Color("e0b040"))
	g._px(img, CX + 2, 80, Color("e0b040"))
	g._rect(img, CX - 11, DOOR_BOTTOM - 4, 22, 4, P.STONE)
	g._rect(img, CX - 11, DOOR_BOTTOM - 4, 22, 1, P.STONE_HI)
	g._rect(img, CX - 12, DOOR_BOTTOM, 24, 3, P.STONE_DARK)
