extends RefCounted
## The farm's seed shop for tools/generate_art.gd (through world_art.gd): a warm wooden
## store with a brown shingle roof, a sprout sign in the gable, a striped awning over the
## shop window, a glass door and crates of produce out front.
## 96x92, standing on its bottom centre; the door is at the bottom centre.

const P := preload("res://tools/art_palette.gd")
const W := 96
const H := 92
const CX := 48
const EAVE := 42
const WALL_BOTTOM := 82

var w # world_art.gd
var g
var rng := RandomNumberGenerator.new()


func _init(world) -> void:
	w = world
	g = world.g
	rng.seed = 47


func make_all() -> void:
	var img: Image = w._img(W, H)
	_walls(img)
	_roof(img)
	_sign(img)
	_window(img, 12)
	_window(img, 62)
	_door(img)
	_crates(img)
	w.shade_volume(img)
	w.outline(img)
	w.bake_shadow(img, Vector2i(5, 3))
	w._save(img, "seed_shop.png")


func _walls(img: Image) -> void:
	w._planks(img, Rect2i(8, EAVE - 4, W - 16, WALL_BOTTOM - EAVE + 4), P.WOOD, 5)
	for x in [8, W - 11]: # corner posts
		g._rect(img, x, EAVE - 4, 3, WALL_BOTTOM - EAVE + 4, P.WOOD_DARK)
	g._rect(img, 5, WALL_BOTTOM, W - 10, 6, P.STONE_DARK)
	for x in range(6, W - 6, 6):
		g._rect(img, x, WALL_BOTTOM + 1, 5, 3, P.STONE.lightened(rng.randf_range(-0.04, 0.1)))


## Brown wooden shingles, lit on the left half; a ridge board and eave board.
func _roof(img: Image) -> void:
	for y in range(6, EAVE):
		var half := 18 + (y - 6) * 30 / (EAVE - 6)
		var row := (y - 6) / 4
		for x in range(CX - half, CX + half):
			var lit := x < CX
			var c: Color = P.WOOD if lit else P.WOOD.darkened(0.18)
			if (y - 6) % 4 == 3:
				c = P.WOOD_DARK
			elif (x + row * 3) % 6 == 0:
				c = P.WOOD.darkened(0.3)
			elif lit and (y - 6) % 4 == 0:
				c = P.WOOD_HI
			img.set_pixel(x, y, c)
	g._rect(img, CX - 18, 4, 36, 3, P.WOOD_HI)
	g._rect(img, CX - 49, EAVE - 2, 98, 2, P.WOOD_DARK)


## A cream board on the roof with a green sprout and a seed.
func _sign(img: Image) -> void:
	g._rect(img, CX - 14, 14, 28, 16, P.WOOD_DARK)
	g._rect(img, CX - 13, 15, 26, 14, P.TRIM)
	g._ellipse(img, CX, 25, 4, 2, P.DIRT[1])
	g._rect(img, CX, 18, 1, 7, P.LEAF_DARK)
	g._ellipse(img, CX - 3, 19, 3, 1.6, P.LEAF)
	g._ellipse(img, CX + 4, 20, 3, 1.6, P.LEAF)
	for x in [CX - 9, CX + 8]:
		g._ellipse(img, x, 22, 1.5, 2.2, P.PRODUCE[2])


## 22x16 shop window under a red-and-cream striped awning.
func _window(img: Image, x: int) -> void:
	g._rect(img, x, 54, 22, 18, P.TRIM)
	g._rect(img, x + 2, 56, 18, 14, P.GLASS_DARK)
	g._rect(img, x + 2, 56, 18, 5, P.GLASS_DARK.lightened(0.15))
	g._line(img, x + 4, 68, x + 8, 57, Color(1, 1, 1, 0.5))
	for i in 4: # goods on the sill: seed bags
		g._rect(img, x + 3 + i * 4, 65, 3, 5, P.PRODUCE[i].darkened(0.1))
	for sx in range(x - 2, x + 24):
		var c: Color = P.ROOF[2] if ((sx - x + 2) / 3) % 2 == 0 else P.TRIM
		g._rect(img, sx, 47, 1, 6, c)
		if (sx - x + 2) % 3 == 1:
			g._px(img, sx, 53, c) # scalloped edge
	g._rect(img, x - 2, 46, 26, 1, P.ROOF[0])


func _door(img: Image) -> void:
	g._rect(img, CX - 9, 52, 18, WALL_BOTTOM - 52, P.TRIM)
	g._rect(img, CX - 7, 54, 14, WALL_BOTTOM - 54, P.WOOD_DARK.lightened(0.2))
	g._rect(img, CX - 5, 56, 10, 10, P.GLASS_DARK)
	g._px(img, CX - 3, 57, Color(1, 1, 1, 0.7))
	g._px(img, CX + 4, 72, P.PRODUCE[2])
	g._rect(img, CX - 10, WALL_BOTTOM, 20, 3, P.STONE_HI)
	# A little lantern beside the door.
	g._rect(img, CX + 11, 52, 4, 6, P.WOOD_DARK)
	g._rect(img, CX + 12, 53, 2, 4, P.PRODUCE[2])


## Two crates of produce out front, either side of the door.
func _crates(img: Image) -> void:
	for x in [16, 64]:
		g._rect(img, x, 80, 16, 10, P.WOOD_DARK)
		g._rect(img, x + 1, 81, 14, 8, P.WOOD)
		g._rect(img, x + 1, 84, 14, 1, P.WOOD_DARK)
		var c: Color = P.PRODUCE[0] if x < CX else P.PRODUCE[3]
		for i in 4:
			g._disc(img, x + 3 + i * 3.4, 79, 2.2, c if i % 2 == 0 else c.darkened(0.15))
