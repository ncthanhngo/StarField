extends RefCounted
## World art of the content that opens in the two-year story, for tools/generate_art.gd
## (through world_art.gd):
## - fruit_trees.png: a row per OrchardDB tree (32x48 frames): young, growing, grown, in fruit;
## - barn.png: the big barn (Livestock, farm_structures.gd), 128x96, door at the bottom middle;
## - barn_inside.png: its room (BarnInterior), 224x160, with a trough on the left wall;
## - coop_inside_big.png: the upgraded coop room with eight nest boxes;
## - cow.png, goat.png (2 frames of 32x32), duck.png (2 frames of 16x16).

const P := preload("res://tools/art_palette.gd")
## Fruit colour per tree, in OrchardDB.TREES order (vải, nhãn, xoài, bưởi, hồng, quất), and
## the leaf colour (quất and bưởi darker, xoài long leaves).
const FRUIT := ["d83a48", "c8a868", "f2c230", "a8d050", "f08030", "f8a020"]
const LEAVES := ["4aa83a", "3f8f2f", "4aa83a", "2f7a2a", "5cb83a", "2f6a2a"]
const FRAME := Color("4a3020")

var w # world_art.gd; w.g is the generator with the shape helpers
var g
var rng := RandomNumberGenerator.new()


func _init(world) -> void:
	w = world
	g = world.g
	rng.seed = 1212


func make_all() -> void:
	w._save(_fruit_trees(), "fruit_trees.png")
	w._save(_barn(), "barn.png")
	w._save(_barn_inside(), "barn_inside.png")
	w._save(_coop_inside_big(), "coop_inside_big.png")
	w._save(_cow(), "cow.png")
	w._save(_goat(), "goat.png")
	w._save(_duck(), "duck.png")


# --- fruit trees ---------------------------------------------------------------

func _fruit_trees() -> Image:
	var img: Image = w._img(128, 48 * FRUIT.size())
	for k in FRUIT.size():
		for stage in 4:
			var ox := stage * 32
			var oy := k * 48
			rng.seed = 300 + k # the same crown in every stage of a tree
			_tree(img, ox, oy, stage, Color(LEAVES[k]), Color(FRUIT[k]))
			var area := Rect2i(ox, oy, 32, 48)
			w.shade_volume(img, area)
			w.outline(img, area)
	return img


## A tree standing on the bottom middle of its 32x48 frame: 0 a stick with a few leaves, 1 a
## small crown, 2 grown, 3 grown with fruit.
func _tree(img: Image, ox: int, oy: int, stage: int, leaf: Color, fruit: Color) -> void:
	var base := oy + 46
	var cx := ox + 16
	var trunk_h: int = [10, 16, 20, 20][stage]
	var trunk_w: int = [2, 2, 4, 4][stage]
	g._rect(img, cx - trunk_w / 2, base - trunk_h, trunk_w, trunk_h, P.WOOD)
	g._rect(img, cx - trunk_w / 2, base - trunk_h, 1, trunk_h, P.WOOD_HI)
	if stage == 0:
		for p: Vector2i in [Vector2i(-3, -10), Vector2i(3, -8), Vector2i(0, -12)]:
			g._ellipse(img, cx + p.x, base + p.y, 2.5, 1.5, leaf)
		return
	var r := 7.0 if stage == 1 else 12.0
	var cy := base - trunk_h - r * 0.6
	var dark := leaf.darkened(0.3)
	var hi := leaf.lightened(0.25)
	for i in (6 if stage == 1 else 12):
		var a := rng.randf() * TAU
		var d := rng.randf() * r * 0.55
		g._disc(img, cx + cos(a) * d * 1.2, cy + sin(a) * d * 0.8, r * rng.randf_range(0.45, 0.6), dark)
	for i in (5 if stage == 1 else 10):
		var a := rng.randf() * TAU
		var d := rng.randf() * r * 0.45
		g._disc(img, cx + cos(a) * d * 1.2 - 1, cy + sin(a) * d * 0.8 - 1, r * rng.randf_range(0.35, 0.5), leaf)
	for i in (3 if stage == 1 else 7):
		g._px(img, int(cx + rng.randf_range(-r, r) * 0.8), int(cy + rng.randf_range(-r, 0) * 0.7), hi)
	if stage == 3:
		for i in 9:
			var fx := int(cx + rng.randf_range(-r, r) * 0.85)
			var fy := int(cy + rng.randf_range(-r * 0.5, r * 0.8) * 0.85)
			g._rect(img, fx, fy, 2, 2, fruit)
			g._px(img, fx, fy, fruit.lightened(0.4))


# --- the big barn ----------------------------------------------------------------

## A long timber barn with a thatched roof (rơm), big double door in the middle, an animal
## gate on the left. 128x96; the door's bottom middle is at (64, 92).
func _barn() -> Image:
	var img: Image = w._img(128, 96)
	var wall := Color("8a5a34")
	var l := 8
	var wd := 112
	var cx := l + wd / 2
	w._planks(img, Rect2i(l, 44, wd, 48), wall, 5)
	for x in range(l, l + wd, 8):
		g._rect(img, x, 44, 1, 48, wall.darkened(0.25))
	g._rect(img, l, 44, 3, 48, FRAME)
	g._rect(img, l + wd - 3, 44, 3, 48, FRAME)
	# Thatch roof: straw rows, darker at each layer's edge.
	for y in range(6, 48):
		var half := 40 + int((y - 6) * 0.55)
		for x in range(cx - half, cx + half):
			var layer := (y - 6) / 6
			var c := Color("c8a050") if layer % 2 == 0 else Color("b89040")
			if (y - 6) % 6 == 5:
				c = Color("7a5a24")
			elif (x * 3 + y) % 7 == 0:
				c = Color("e0c070")
			img.set_pixel(x, y, c)
	g._rect(img, cx - 36, 4, 72, 3, Color("8a6a30"))
	# Big double door.
	g._rect(img, cx - 16, 56, 32, 36, FRAME)
	w._planks(img, Rect2i(cx - 14, 58, 13, 34), P.WOOD, 6)
	w._planks(img, Rect2i(cx + 1, 58, 13, 34), P.WOOD, 6)
	g._line(img, cx - 14, 58, cx - 2, 91, FRAME)
	g._line(img, cx + 13, 58, cx + 1, 91, FRAME)
	g._px(img, cx - 3, 74, Color("e0b040"))
	g._px(img, cx + 2, 74, Color("e0b040"))
	# Animal gate on the left, a hay window up high on the right.
	g._rect(img, l + 8, 70, 18, 22, FRAME)
	g._rect(img, l + 10, 72, 14, 20, Color("2a1a12"))
	g._rect(img, l + wd - 30, 52, 16, 12, FRAME)
	g._rect(img, l + wd - 28, 54, 12, 8, Color("c8a040"))
	# Stone footing.
	g._rect(img, l - 2, 90, wd + 4, 5, P.STONE_DARK)
	for x in range(l - 1, l + wd + 1, 6):
		g._rect(img, x, 91, 5, 3, P.STONE)
	w.shade_volume(img)
	w.outline(img)
	return img


## 224x160 room: plank walls, straw floor, a long feed trough on the left wall (cells x 1,
## rows 3-7), a hay pile in the right corner, the door gap at the bottom middle.
func _barn_inside() -> Image:
	var img: Image = w._img(224, 160)
	img.fill(Color("1b1420"))
	w._planks(img, Rect2i(16, 32, 192, 112), Color("9a7044"), 8)
	for i in 380:
		g._px(img, rng.randi_range(18, 204), rng.randi_range(34, 141), Color("e8c860") if i % 3 else Color("c8a040"))
	w._planks(img, Rect2i(16, 0, 192, 32), Color("7a4a2c"), 6)
	for x in range(16, 208, 16):
		g._rect(img, x, 0, 1, 32, Color("4a2a18"))
	w._planks(img, Rect2i(0, 0, 16, 160), Color("5a3420"), 6)
	w._planks(img, Rect2i(208, 0, 16, 160), Color("5a3420"), 6)
	w._planks(img, Rect2i(16, 144, 192, 16), Color("5a3420"), 6)
	g._rect(img, 96, 144, 32, 16, Color("9a7044"))
	g._rect(img, 96, 156, 32, 4, Color("e8d8b0"))
	# Stall posts along the back wall.
	for x in range(40, 200, 32):
		g._rect(img, x, 20, 3, 24, FRAME)
	# The trough.
	g._rect(img, 17, 48, 14, 80, P.WOOD_DARK)
	g._rect(img, 18, 49, 12, 78, P.WOOD)
	g._rect(img, 20, 51, 8, 74, Color("3a2614"))
	# Hay pile.
	for p in [Vector2i(176, 112), Vector2i(186, 120), Vector2i(172, 126)]:
		g._rect(img, p.x, p.y, 18, 12, Color("c8a040"))
		g._rect(img, p.x, p.y, 18, 2, Color("e8c860"))
		g._rect(img, p.x + 5, p.y, 1, 12, Color("8a6a20"))
		g._rect(img, p.x + 12, p.y, 1, 12, Color("8a6a20"))
	return img


## The coop room after its upgrade: as coop_inside.png but eight nest boxes along the back
## wall (in front of cells x 2..9).
func _coop_inside_big() -> Image:
	var img: Image = w._coop_inside()
	_planks_over(img, Rect2i(16, 0, 160, 32), Color("8a3a2c"))
	for i in 8:
		var x := 32 + i * 16
		g._rect(img, x, 14, 16, 18, P.WOOD_DARK)
		g._rect(img, x + 1, 15, 14, 16, P.WOOD)
		g._rect(img, x + 2, 19, 12, 10, Color("e8c860"))
		g._rect(img, x + 2, 26, 12, 3, Color("c8a040"))
	return img


func _planks_over(img: Image, r: Rect2i, c: Color) -> void:
	w._planks(img, r, c, 6)
	for x in range(r.position.x, r.end.x, 12):
		g._rect(img, x, r.position.y, 1, r.size.y, c.darkened(0.35))


# --- animals -----------------------------------------------------------------------

## A cow facing right, black and white patches; frame 1 steps and lowers the head.
func _cow() -> Image:
	var img: Image = w._img(64, 32)
	for f in 2:
		var ox := f * 32
		var head_y := 12 + f
		g._ellipse(img, ox + 14, 17, 10, 7, Color("f4f0e6"))
		g._ellipse(img, ox + 10, 15, 4, 3, Color("3a3a40"))
		g._ellipse(img, ox + 18, 19, 3, 2.5, Color("3a3a40"))
		g._ellipse(img, ox + 25, head_y, 4.5, 4, Color("f4f0e6"))
		g._rect(img, ox + 26, head_y + 1, 5, 4, Color("e8b0a0"))
		g._px(img, ox + 25, head_y - 1, Color.BLACK)
		g._rect(img, ox + 22, head_y - 5, 1, 2, Color("e8e0c0"))
		g._rect(img, ox + 27, head_y - 5, 1, 2, Color("e8e0c0"))
		g._rect(img, ox + 4, 14, 1, 6, Color("3a3a40"))
		var legs := [7, 11, 17, 21] if f == 0 else [8, 10, 18, 20]
		for lx in legs:
			g._rect(img, ox + lx, 23, 2, 6, Color("e8e0d8"))
			g._rect(img, ox + lx, 28, 2, 1, Color("3a3a40"))
		g._ellipse(img, ox + 14, 22, 3, 1.5, Color("f0a8a0"))
		var area := Rect2i(ox, 0, 32, 32)
		w.shade_volume(img, area)
		w.outline(img, area)
	return img


## A brown goat with a beard and little horns, facing right.
func _goat() -> Image:
	var img: Image = w._img(64, 32)
	var coat := Color("b08050")
	for f in 2:
		var ox := f * 32
		var head_y := 13 + f
		g._ellipse(img, ox + 14, 18, 8, 5.5, coat)
		g._ellipse(img, ox + 13, 16, 5, 2, coat.lightened(0.2))
		g._ellipse(img, ox + 23, head_y, 3.5, 3.5, coat)
		g._rect(img, ox + 24, head_y + 1, 4, 3, coat.lightened(0.15))
		g._px(img, ox + 23, head_y - 1, Color.BLACK)
		g._line(img, ox + 21, head_y - 3, ox + 19, head_y - 7, Color("8a8070"))
		g._line(img, ox + 23, head_y - 3, ox + 22, head_y - 7, Color("8a8070"))
		g._rect(img, ox + 25, head_y + 4, 2, 3, Color("f0e8d8"))
		g._rect(img, ox + 6, 14, 2, 2, coat.lightened(0.2))
		var legs := [8, 11, 16, 19] if f == 0 else [9, 10, 17, 18]
		for lx in legs:
			g._rect(img, ox + lx, 22, 2, 6, coat.darkened(0.2))
			g._rect(img, ox + lx, 27, 2, 1, Color("3a3a40"))
		var area := Rect2i(ox, 0, 32, 32)
		w.shade_volume(img, area)
		w.outline(img, area)
	return img


## A white duck with an orange bill, facing right; frame 1 bobs.
func _duck() -> Image:
	var img: Image = w._img(32, 16)
	for f in 2:
		var ox := f * 16
		var bob := f
		g._ellipse(img, ox + 7, 10 + bob, 5.5, 3.5, Color("f4f4f0"))
		g._rect(img, ox + 2, 8 + bob, 2, 2, Color("f4f4f0"))
		g._disc(img, ox + 11, 5 + bob, 2.4, Color("f4f4f0"))
		g._rect(img, ox + 13, 5 + bob, 3, 2, Color("f08a20"))
		g._px(img, ox + 12, 4 + bob, Color.BLACK)
		g._ellipse(img, ox + 7, 10 + bob, 3, 1.5, Color("dcdcd4"))
		for lx in ([6, 9] if f == 0 else [7, 8]):
			g._rect(img, ox + lx, 14, 2, 1, Color("f08a20"))
		var area := Rect2i(ox, 0, 16, 16)
		w.shade_volume(img, area)
		w.outline(img, area)
	return img
