extends RefCounted
## World art of the content that opens in the two-year story, for tools/generate_art.gd
## (through world_art.gd):
## - fruit_trees.png: a row per OrchardDB tree (32x48 frames): young, growing, grown, in fruit;
## - barn_inside.png: its room (BarnInterior), 224x160, with a trough on the left wall;
## - coop_inside_big.png: the upgraded coop room with eight nest boxes;
## - cow.png, goat.png (2 frames of 32x32), duck.png (2 frames of 16x16);
## - cellar_inside.png: the house's cellar (CellarInterior), 192x144, stairs up in the back wall;
## - house_props.png: 32x32 frames for the upgraded house: kitchen stove, altar, cellar trapdoor,
##   then the village certificate with one to four rice ears (frames 3..6);
## - market_stall.png: 3 frames of 32x32: the Sunday market's stall with baskets (Market), the
##   merchants' stall with cloth under a blue awning, Thầy Lục's herb stall (green awning);
## - chua_nui.png: the mountain pagoda (MountainArea), 96x80, door at the bottom middle;
## - lo_gom.png: Chị Thoa's pottery kiln by the ferry (FerryArea), 64x56.

const P := preload("res://tools/art_palette.gd")
## Fruit colour per tree, in OrchardDB.TREES order (vải, nhãn, xoài, bưởi, hồng, quất), and
## the leaf colour (quất and bưởi darker, xoài long leaves).
const FRUIT := ["d83a48", "c8a868", "f2c230", "a8d050", "f08030", "f8a020", "e04a8a"]
const LEAVES := ["4aa83a", "3f8f2f", "4aa83a", "2f7a2a", "5cb83a", "2f6a2a", "4aa850"]
const DRAGON_ROW := 6 # thanh long climbs a post instead of growing a crown
const FRAME := Color("4a3020")
const LEAF_MID := Color("3f8f2f")

var w # world_art.gd; w.g is the generator with the shape helpers
var g
var rng := RandomNumberGenerator.new()


func _init(world) -> void:
	w = world
	g = world.g
	rng.seed = 1212


func make_all() -> void:
	w._save(_fruit_trees(), "fruit_trees.png")
	w._save(_barn_inside(), "barn_inside.png")
	w._save(_coop_inside_big(), "coop_inside_big.png")
	w._save(_cow(), "cow.png")
	w._save(_goat(), "goat.png")
	w._save(_duck(), "duck.png")
	w._save(_cellar_inside(), "cellar_inside.png")
	w._save(_house_props(), "house_props.png")
	w._save(_market_stall(), "market_stall.png")
	w._save(_pagoda(), "chua_nui.png")
	w._save(_pagoda_restored(), "chua_nui_restored.png")
	w._save(_painting(), "tranh_khue.png")
	w._save(_kiln(), "lo_gom.png")
	w._save(_phi_lao(), "phi_lao.png")
	w._save(_whale_calf(), "whale_calf.png")


# --- fruit trees ---------------------------------------------------------------

func _fruit_trees() -> Image:
	var img: Image = w._img(128, 48 * FRUIT.size())
	for k in FRUIT.size():
		for stage in 4:
			var ox := stage * 32
			var oy := k * 48
			if k == DRAGON_ROW: # drawn without the random crown (leaves rng as the art after it expects)
				_dragon(img, ox, oy, stage, Color(LEAVES[k]), Color(FRUIT[k]))
			else:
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


## Dragon fruit: a concrete post, the three-winged stems climbing it and arching over the top
## (stages as _tree), pink fruit hanging from the arches at stage 3.
func _dragon(img: Image, ox: int, oy: int, stage: int, leaf: Color, fruit: Color) -> void:
	var base := oy + 46
	var cx := ox + 16
	var post_h: int = [12, 22, 28, 28][stage]
	g._rect(img, cx - 1, base - post_h, 3, post_h, P.STONE)
	g._rect(img, cx - 1, base - post_h, 1, post_h, P.STONE_HI)
	var dark := leaf.darkened(0.3)
	var climb: int = [6, 16, 24, 24][stage]
	for k in climb:
		g._px(img, cx - 2 + (k / 3) % 2 * 5, base - k - 1, leaf if k % 2 else dark)
	if stage < 2:
		return
	var top := base - post_h
	for side in [-1, 1]:
		for t in 10:
			var x: int = cx + side * t
			var y: int = top - 3 + int(pow(t - 4.0, 2) * 0.35)
			g._rect(img, x, y, 2, 2, leaf if t % 2 else dark)
	if stage == 3:
		for p: Vector2i in [Vector2i(-8, 4), Vector2i(7, 3), Vector2i(-4, 0), Vector2i(9, 7)]:
			g._ellipse(img, cx + p.x, top + p.y, 1.5, 2, fruit)
			g._px(img, cx + p.x, top + p.y - 2, leaf)


# --- the big barn (outside: tools/farm_building_art.gd) -------------------------------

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


# --- the upgraded house ----------------------------------------------------------

func _cellar_inside() -> Image:
	var img: Image = w._img(192, 144)
	img.fill(Color("1b1420"))
	# Packed earth floor with a few flat stones.
	g._rect(img, 16, 32, 160, 96, Color("6e5a48"))
	for i in 260:
		g._px(img, rng.randi_range(17, 174), rng.randi_range(33, 126), Color("5a4838") if i % 2 else Color("806a54"))
	for i in 14:
		var p := Vector2i(rng.randi_range(24, 164), rng.randi_range(40, 120))
		g._ellipse(img, p.x, p.y, 4, 2.5, P.STONE.darkened(0.25))
	# Stone walls.
	for r: Rect2i in [Rect2i(16, 0, 160, 32), Rect2i(0, 0, 16, 144), Rect2i(176, 0, 16, 144), Rect2i(16, 128, 160, 16)]:
		g._rect(img, r.position.x, r.position.y, r.size.x, r.size.y, P.STONE_DARK)
		for y in range(r.position.y, r.end.y, 6):
			for x in range(r.position.x + (3 if (y / 6) % 2 else 0), r.end.x, 10):
				g._rect(img, x, y, 8, 4, P.STONE.darkened(rng.randf_range(0.1, 0.3)))
	# Wooden stairs up through the back wall, and a lamp beside them.
	g._rect(img, 80, 4, 32, 28, Color("2a2030"))
	for k in 4:
		g._rect(img, 80, 8 + k * 6, 32, 4, P.WOOD.darkened(0.3 - k * 0.08))
		g._rect(img, 80, 12 + k * 6, 32, 1, P.WOOD_DARK)
	g._rect(img, 120, 12, 4, 6, Color("f8c050"))
	g._rect(img, 119, 11, 6, 1, P.OUTLINE)
	return img


func _house_props() -> Image:
	var img: Image = w._img(32 * 7, 32)
	# 0: a clay kitchen stove with a pot and a fire.
	g._rect(img, 4, 14, 24, 16, Color("a0503a"))
	g._rect(img, 4, 14, 24, 2, Color("c86a4a"))
	g._rect(img, 11, 22, 10, 6, Color("2a1a14"))
	g._rect(img, 13, 24, 6, 4, Color("f8a020"))
	g._rect(img, 7, 6, 14, 8, Color("5a5a68"))
	g._rect(img, 6, 6, 16, 2, Color("8a8a98"))
	# 1: the altar: a red and gold table, incense pot, two candles, a framed picture.
	var ox := 32
	g._rect(img, ox + 3, 4, 26, 12, Color("6e4526"))
	g._rect(img, ox + 6, 5, 20, 10, Color("e8c870"))
	g._rect(img, ox + 9, 7, 14, 6, Color("c44a3a"))
	g._rect(img, ox + 2, 16, 28, 4, Color("c44a3a"))
	g._rect(img, ox + 2, 16, 28, 1, Color("f2c230"))
	g._rect(img, ox + 4, 20, 3, 11, Color("8a3a2c"))
	g._rect(img, ox + 25, 20, 3, 11, Color("8a3a2c"))
	g._rect(img, ox + 13, 13, 6, 3, Color("c8a040"))
	for x in [ox + 15, ox + 16]:
		g._rect(img, x, 9, 1, 4, Color("8a3a2c"))
	g._rect(img, ox + 6, 12, 2, 4, Color("f4f0e0"))
	g._rect(img, ox + 24, 12, 2, 4, Color("f4f0e0"))
	# 2: the cellar trapdoor in the floor.
	ox = 64
	g._rect(img, ox + 8, 8, 16, 16, P.WOOD_DARK)
	g._rect(img, ox + 9, 9, 14, 14, P.WOOD)
	for y in [13, 18]:
		g._rect(img, ox + 9, y, 14, 1, P.WOOD_DARK)
	g._rect(img, ox + 18, 14, 3, 3, P.STONE_DARK)
	# 3..6: the certificate in a red frame, with one to four golden rice ears.
	for n in 4:
		ox = 96 + n * 32
		g._rect(img, ox + 6, 4, 20, 24, Color("8a3a2c"))
		g._rect(img, ox + 8, 6, 16, 20, Color("f4ecd0"))
		g._rect(img, ox + 10, 8, 12, 2, Color("c44a3a"))
		for k in n + 1:
			var x := ox + 10 + k * 3
			g._line(img, x, 24, x + 1, 13, Color("8a6a20"))
			g._ellipse(img, x + 1, 14, 1, 2, Color("f2c230"))
	return img


func _market_stall() -> Image:
	var img: Image = w._img(128, 32)
	for f in 4:
		var ox := f * 32
		var awning: Color = [Color("e8c860"), Color("4a8ad0"), Color("5cb83a"), P.GLASS[1]][f]
		for x in [ox + 3, ox + 27]:
			g._rect(img, x, 6, 2, 24, P.WOOD_DARK)
		for x in range(ox + 1, ox + 31, 4):
			g._rect(img, x, 2, mini(4, ox + 31 - x), 6, awning if (x / 4) % 2 == 0 else awning.lightened(0.35))
		g._rect(img, ox + 1, 8, 30, 1, awning.darkened(0.3))
		g._rect(img, ox + 2, 18, 28, 8, P.WOOD)
		g._rect(img, ox + 2, 18, 28, 2, P.WOOD.lightened(0.2))
		if f == 0: # baskets of produce
			for k in 3:
				var bx := ox + 5 + k * 8
				g._ellipse(img, bx + 3, 17, 4, 2.5, Color("c8a040"))
				g._ellipse(img, bx + 3, 15, 3, 1.5, [Color("d83a48"), Color("8cc96a"), Color("f08030")][k])
		elif f == 3: # Ông Năm's fish stall (FishShop): a net hung from the awning, fish in baskets
			for k in 4:
				g._line(img, ox + 6 + k * 3, 9, ox + 8 + k * 3, 16, P.TRIM)
			g._line(img, ox + 6, 12, ox + 17, 12, P.TRIM)
			for k in 2:
				var bx := ox + 19 + k * 6
				g._ellipse(img, bx, 17, 3.5, 2.5, Color("c8a040"))
				g._ellipse(img, bx, 15, 2.5, 1.2, P.STONE_HI if k else P.GLASS[0])
				g._px(img, bx + 2, 14, P.STONE_DARK)
			g._rect(img, ox + 4, 22, 24, 1, P.GLASS[1]) # a blue cloth along the counter
		elif f == 2: # bundles of herbs and medicine jars
			for k in 2:
				g._rect(img, ox + 5 + k * 6, 13, 4, 5, Color("3f8f2f"))
				g._rect(img, ox + 5 + k * 6, 16, 4, 1, Color("8a5a34"))
			for k in 2:
				g._ellipse(img, ox + 19 + k * 6, 16, 2.5, 2.5, Color("8a5a34"))
				g._rect(img, ox + 18 + k * 6, 12, 3, 2, Color("f4ecd0"))
		else: # rolls of cloth and a jar
			for k in 3:
				g._rect(img, ox + 5 + k * 6, 12, 5, 6, [Color("c44a3a"), Color("f2c230"), Color("5cb83a")][k])
			g._ellipse(img, ox + 25, 15, 3, 3, Color("8a5a34"))
	return img


## A small two-tier pagoda: plastered walls on a stone base, dark tiled roofs with curled
## corners, a red door and a round window; a bell frame on the right.
func _pagoda() -> Image:
	var img: Image = w._img(96, 80)
	var roof := [Color("2e3048"), Color("44506e"), Color("5a6a8a")]
	g._rect(img, 14, 68, 68, 10, P.STONE_DARK)
	g._rect(img, 14, 68, 68, 2, P.STONE)
	g._rect(img, 20, 42, 56, 26, Color("f2e2b8"))
	for x in [20, 44, 72]:
		g._rect(img, x, 42, 4, 26, Color("8a3a2c"))
	g._rect(img, 40, 50, 16, 18, Color("c44a3a"))
	g._rect(img, 47, 50, 2, 18, Color("8a3a2c"))
	g._disc(img, 32, 54, 4, Color("6e4526"))
	g._disc(img, 32, 54, 3, Color("f2c230"))
	g._disc(img, 64, 54, 4, Color("6e4526"))
	g._disc(img, 64, 54, 3, Color("f2c230"))
	for tier in 2:
		var top := 26 - tier * 20
		var half := 40 - tier * 12
		for y in range(top, top + 16):
			var hw := half - (top + 16 - y) * 2 / 3
			g._rect(img, 48 - hw, y, hw * 2, 1, roof[1] if y % 3 else roof[0])
		g._rect(img, 48 - half - 2, top + 14, half * 2 + 4, 3, roof[0])
		for s in [-1, 1]:
			g._rect(img, 48 + s * (half + 2) - 2, top + 10, 4, 5, roof[0])
		if tier == 1:
			g._rect(img, 30, top + 16, 36, 6, Color("f2e2b8"))
	g._rect(img, 46, 0, 4, 8, Color("f2c230"))
	g._rect(img, 84, 52, 2, 16, P.WOOD_DARK)
	g._rect(img, 92, 52, 2, 16, P.WOOD_DARK)
	g._rect(img, 83, 52, 12, 2, P.WOOD_DARK)
	g._ellipse(img, 89, 59, 3, 4, Color("c8a040"))
	w.outline(img)
	w.bake_shadow(img, Vector2i(4, 2))
	return img


## Lăng Ông after the restoration (project lang_ong, MQ34): the same 96x80 frame and door as
## chua_nui.png, the roofs relaid in glazed green tiles with gold ridges and curled dragon ends,
## fresh lime-washed walls on red lacquered columns, red lanterns at the eaves, new stone steps.
func _pagoda_restored() -> Image:
	var img: Image = w._img(96, 80)
	var roof: Array = P.ROOF_GREEN
	g._rect(img, 12, 68, 72, 10, P.STONE)
	g._rect(img, 12, 68, 72, 2, P.STONE_HI)
	for x in range(14, 82, 8):
		g._rect(img, x, 71, 7, 1, P.STONE_DARK.lightened(0.2))
	g._rect(img, 20, 42, 56, 26, P.PLASTER_CREAM)
	g._rect(img, 20, 42, 56, 2, P.PLASTER_WHITE)
	for x in [20, 44, 72]:
		g._rect(img, x, 42, 4, 26, P.BARN_RED)
		g._rect(img, x, 42, 1, 26, P.LANTERN_RED)
	g._rect(img, 40, 50, 16, 18, P.LANTERN_RED)
	g._rect(img, 40, 50, 16, 2, P.GOLD)
	g._rect(img, 47, 52, 2, 16, P.BARN_RED)
	for cx in [32, 64]: # round windows with gold frames
		g._disc(img, cx, 54, 4, P.GOLD)
		g._disc(img, cx, 54, 3, P.GLASS_DARK)
		g._rect(img, cx - 3, 54, 7, 1, P.GOLD)
	for tier in 2:
		var top := 26 - tier * 20
		var half := 40 - tier * 12
		for y in range(top, top + 16):
			var hw := half - (top + 16 - y) * 2 / 3
			g._rect(img, 48 - hw, y, hw * 2, 1, roof[2] if y % 3 else roof[1])
			g._px(img, 48 - hw, y, roof[3])
		g._rect(img, 48 - half - 2, top + 14, half * 2 + 4, 3, roof[0])
		g._rect(img, 48 - half - 2, top + 14, half * 2 + 4, 1, P.GOLD)
		for s in [-1, 1]: # the curled dragon ends of the eaves
			var ex: int = 48 + s * (half + 2)
			g._rect(img, ex - 2, top + 8, 4, 7, P.GOLD)
			g._px(img, ex + s * 2, top + 7, P.GOLD)
			g._px(img, ex + s * 3, top + 6, P.GOLD)
		if tier == 1:
			g._rect(img, 30, top + 16, 36, 6, P.PLASTER_CREAM)
			g._rect(img, 40, top + 17, 16, 4, P.LANTERN_RED) # the name board
			g._rect(img, 42, top + 18, 12, 2, P.GOLD)
	g._rect(img, 44, 0, 8, 3, P.GOLD) # the pearl on the ridge
	g._disc(img, 48, 3, 3, P.GOLD)
	for lx in [26, 70]: # lanterns at the lower eave
		g._rect(img, lx, 43, 1, 3, P.WOOD_DARK)
		g._ellipse(img, lx, 48, 2.5, 3, P.LANTERN_RED)
		g._rect(img, lx - 1, 51, 3, 1, P.GOLD)
	g._rect(img, 84, 52, 2, 16, P.WOOD_DARK)
	g._rect(img, 92, 52, 2, 16, P.WOOD_DARK)
	g._rect(img, 83, 52, 12, 2, P.WOOD_DARK)
	g._ellipse(img, 89, 59, 3, 4, P.GOLD)
	w.outline(img)
	w.bake_shadow(img, Vector2i(4, 2))
	return img


## Khuê's painting of the day the whales came back (MQ38), 24x32 on a wooden easel: the sea, the
## mother whale's back and spout, the calf beside her, the village's red lanterns along the shore.
func _painting() -> Image:
	var img: Image = w._img(24, 32)
	g._line(img, 5, 31, 9, 12, P.WOOD_DARK) # easel legs
	g._line(img, 18, 31, 14, 12, P.WOOD_DARK)
	g._line(img, 12, 31, 12, 20, P.WOOD)
	g._rect(img, 2, 2, 20, 16, P.WOOD)
	g._rect(img, 3, 3, 18, 14, P.SEA[2])
	g._rect(img, 3, 3, 18, 5, P.GLASS[2]) # the sky
	g._rect(img, 3, 8, 18, 1, P.SEA[3])
	g._ellipse(img, 10, 12, 5, 2, P.STONE_DARK) # the mother's back
	g._ellipse(img, 17, 13, 2.5, 1.2, P.STONE_DARK) # the calf
	g._rect(img, 9, 5, 1, 5, P.PLASTER_WHITE) # the spout
	g._px(img, 8, 5, P.PLASTER_WHITE)
	g._px(img, 10, 5, P.PLASTER_WHITE)
	for x in [4, 7, 13, 16, 19]: # lanterns along the shore
		g._px(img, x, 16, P.LANTERN_RED)
	g._rect(img, 1, 18, 22, 2, P.WOOD_DARK) # the ledge
	w.outline(img)
	w.bake_shadow(img, Vector2i(2, 1))
	return img


## A brick kiln with a chimney under a thatched lean-to, pots drying beside it.
func _kiln() -> Image:
	var img: Image = w._img(64, 56)
	g._rect(img, 6, 22, 40, 4, Color("c8a040"))
	for x in range(6, 46, 3):
		g._rect(img, x, 22, 1, 4, Color("8a6a20"))
	g._rect(img, 8, 26, 2, 24, P.WOOD_DARK)
	g._rect(img, 42, 26, 2, 24, P.WOOD_DARK)
	g._ellipse(img, 26, 40, 12, 12, Color("a0503a"))
	g._rect(img, 14, 40, 24, 12, Color("a0503a"))
	for y in [32, 38, 44, 50]:
		g._rect(img, 14, y, 24, 1, Color("6e3020"))
	g._rect(img, 22, 42, 8, 8, Color("2a1a14"))
	g._rect(img, 23, 45, 6, 5, Color("f8a020"))
	g._rect(img, 32, 6, 6, 22, Color("8a4030"))
	g._rect(img, 31, 5, 8, 2, Color("6e3020"))
	for p: Vector2i in [Vector2i(50, 46), Vector2i(57, 48), Vector2i(53, 40)]:
		g._ellipse(img, p.x, p.y, 3.5, 4, Color("c8823a"))
		g._rect(img, p.x - 2, p.y - 5, 4, 1, Color("8a5a34"))
	w.outline(img)
	w.bake_shadow(img, Vector2i(3, 2))
	return img


## A young casuarina (phi lao) of the windbreak, 24x40: a slim trunk and layered, drooping
## sprays of needles, darker on the shaded right.
## The stranded whale calf on Bãi Nam (story MQ28): a grey-blue body lying on the sand,
## the pale belly, a flipper, the tail fluke raised, outlined.
func _whale_calf() -> Image:
	var img: Image = w._img(48, 24)
	var body := P.SEA[1].lerp(Color("8a9aa8"), 0.45)
	g._ellipse(img, 22, 14, 17, 7, P.OUTLINE)
	g._ellipse(img, 22, 14, 16, 6, body)
	g._ellipse(img, 22, 17, 13, 3, Color("d8dce0"))
	g._ellipse(img, 18, 11, 10, 2, body.lightened(0.2))
	for k in 7: # the tail, raised to the right
		g._rect(img, 37 + k, 12 - k / 2, 2, 3, body)
	g._ellipse(img, 44, 8, 3.5, 2.5, P.OUTLINE)
	g._ellipse(img, 44, 8, 2.5, 1.5, body)
	g._ellipse(img, 22, 19, 4, 1.5, body.darkened(0.25))
	g._px(img, 9, 13, P.OUTLINE)
	g._line(img, 6, 16, 11, 17, body.darkened(0.35))
	return img


func _phi_lao() -> Image:
	var img: Image = w._img(24, 40)
	g._rect(img, 11, 18, 2, 21, P.WOOD_DARK)
	g._rect(img, 11, 18, 1, 21, P.WOOD)
	for k in 6:
		var y := 4 + k * 5
		var half := 3 + k
		for x in range(12 - half, 12 + half + 1):
			var droop := absi(x - 12) / 3
			var col := P.LEAF_DARK if x > 12 or (x + k) % 3 == 0 else LEAF_MID
			g._px(img, x, y + droop, col)
			g._px(img, x, y + droop + 1, col.darkened(0.15))
			if (x + k) % 2 == 0:
				g._px(img, x, y + droop + 2, P.LEAF_DARK)
	g._rect(img, 11, 1, 2, 4, LEAF_MID)
	w.outline(img)
	w.bake_shadow(img, Vector2i(3, 2))
	return img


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
