extends RefCounted
## Art of the deep mine for tools/generate_art.gd (through world_art.gd):
## - mine_tiles.png: one row per region (MineDB.REGIONS.row), TILE_COLS columns of 16x16:
##   3 floor variants, 16 walls by neighbour mask (bit set = that neighbour is wall too:
##   N 1, E 2, S 4, W 8), the region's feature (ice / lava / ancient pillar) and two decals.
## - monsters.png: 8 x 4 grid of 16x16, two frames per creature (MineDB.MONSTERS.sprite).
## - mine_bosses.png: the three deep bosses, two 32x32 frames each (Chằn Tinh keeps chan_tinh.png).
## - mine_big_veins.png: the 2x1 big veins (iron, gold, tinh kim), 32x16 each.
## - mine_rope.png (rope ladder up, 16x32), mine_chest.png (closed / open, 2 x 16x16),
##   mine_spring.png (full / used, 2 x 16x16), mine_torch.png (wall torch 16x16).

const P := preload("res://tools/art_palette.gd")
const FLOOR_COL := 0
const WALL_COL := 3
const FEATURE_COL := 19
const DECAL_COL := 20
const TILE_COLS := 22
## Per region: wall dark, wall mid, wall light, floor a, floor b, accent.
const PALETTES := [
	["4a2420", "8a3e28", "c86a3a", "6e3a28", "7a4430", "e8a040"], # Đá Ong: laterite red, warm light
	["2e3e58", "4a6a8e", "9ac8e8", "4a5a70", "52647a", "d8f4ff"],
	["3a1e1e", "6a2e24", "b05030", "4a3030", "553634", "ff8a3a"],
	["2e2a40", "4e4868", "8a80b0", "403c52", "48445c", "e0d0ff"],
]

var w # world_art.gd: _img, _save, outline, shade_volume; w.g has the shape helpers
var g
var rng := RandomNumberGenerator.new()


func _init(world) -> void:
	w = world
	g = world.g
	rng.seed = 1000


func make_all() -> void:
	w._save(_tiles(), "mine_tiles.png")
	w._save(_monsters(), "monsters.png")
	w._save(_bosses(), "mine_bosses.png")
	w._save(_big_veins(), "mine_big_veins.png")
	w._save(_rope(), "mine_rope.png")
	w._save(_chest(), "mine_chest.png")
	w._save(_spring(), "mine_spring.png")
	w._save(_torch(), "mine_torch.png")


# --- tiles ---------------------------------------------------------------------

func _tiles() -> Image:
	var img: Image = w._img(TILE_COLS * 16, 64)
	for r in 4:
		var pal: Array = PALETTES[r].map(func(h: String) -> Color: return Color(h))
		var oy := r * 16
		for v in 3:
			_floor(img, (FLOOR_COL + v) * 16, oy, pal, v)
		for mask in 16:
			_wall(img, (WALL_COL + mask) * 16, oy, pal, mask)
		_feature(img, FEATURE_COL * 16, oy, pal, r)
		_decal(img, DECAL_COL * 16, oy, pal, r, 0)
		_decal(img, (DECAL_COL + 1) * 16, oy, pal, r, 1)
	return img


func _floor(img: Image, ox: int, oy: int, pal: Array, v: int) -> void:
	for y in 16:
		for x in 16:
			var c: Color = pal[3] if (x / 4 + y / 4 + v) % 3 != 0 else pal[4]
			if rng.randf() < 0.07:
				c = (pal[4] as Color).lightened(0.08)
			img.set_pixel(ox + x, oy + y, c)
	if v == 1:
		g._rect(img, ox + 4, oy + 9, 2, 1, (pal[3] as Color).darkened(0.25))
		g._rect(img, ox + 10, oy + 4, 1, 1, (pal[3] as Color).darkened(0.25))
	elif v == 2:
		g._px(img, ox + 6, oy + 6, (pal[2] as Color).darkened(0.2))
		g._px(img, ox + 11, oy + 12, (pal[2] as Color).darkened(0.2))


## A wall cell. Where the neighbour below is floor, the rock shows its cliff face; edges
## toward floor get the outline and a rim of light.
func _wall(img: Image, ox: int, oy: int, pal: Array, mask: int) -> void:
	var dark: Color = pal[0]
	var mid: Color = pal[1]
	var light: Color = pal[2]
	for y in 16:
		for x in 16:
			img.set_pixel(ox + x, oy + y, dark if rng.randf() > 0.1 else dark.lightened(0.08))
	var n := mask & 1 != 0
	var e := mask & 2 != 0
	var s := mask & 4 != 0
	var wst := mask & 8 != 0
	if not s: # cliff face toward the floor below
		g._rect(img, ox, oy + 8, 16, 8, mid)
		for y in [10, 13]:
			for x in range(0, 16, 5):
				g._rect(img, ox + x + (y % 3), oy + y, 3, 1, mid.darkened(0.2))
		g._rect(img, ox, oy + 8, 16, 1, light)
		g._rect(img, ox, oy + 15, 16, 1, P.OUTLINE)
	if not n:
		g._rect(img, ox, oy, 16, 1, P.OUTLINE)
		g._rect(img, ox, oy + 1, 16, 1, light.darkened(0.2))
	if not wst:
		g._rect(img, ox, oy, 1, 16, P.OUTLINE)
		g._rect(img, ox + 1, oy + 1, 1, 14, mid)
	if not e:
		g._rect(img, ox + 15, oy, 1, 16, P.OUTLINE)


func _feature(img: Image, ox: int, oy: int, pal: Array, r: int) -> void:
	match r:
		0: # earth: a crack with roots (decorative; the earth caves have no feature)
			_floor(img, ox, oy, pal, 0)
			g._line(img, ox + 3, oy + 4, ox + 12, oy + 11, (pal[3] as Color).darkened(0.35))
		1: # ice: a slippery sheet
			g._rect(img, ox, oy, 16, 16, Color("9ad0ec"))
			for k in 4:
				g._line(img, ox + k * 4, oy + 15, ox + k * 4 + 6, oy + 9, Color("d8f4ff"))
			g._px(img, ox + 4, oy + 4, Color.WHITE)
			g._px(img, ox + 11, oy + 6, Color.WHITE)
		2: # fire: molten lava
			g._rect(img, ox, oy, 16, 16, Color("c83a1a"))
			for k in 5:
				g._ellipse(img, ox + 2 + k * 3, oy + 4 + (k * 5) % 9, 2.5, 1.5, Color("ff8a2a"))
			g._px(img, ox + 6, oy + 7, Color("ffe080"))
			g._px(img, ox + 12, oy + 3, Color("ffe080"))
		3: # ancient: the foot of a carved pillar
			_floor(img, ox, oy, pal, 1)
			g._rect(img, ox + 2, oy + 1, 12, 14, Color("6a6488"))
			g._rect(img, ox + 3, oy + 1, 10, 3, Color("9a92c0"))
			for y in [6, 10]:
				g._rect(img, ox + 4, oy + y, 8, 1, Color("4e4868"))
			g._px(img, ox + 7, oy + 8, Color("e0d0ff"))
			w.outline(img, Rect2i(ox, oy, 16, 16))


## Loose things on the floor: crystals, embers or bones, and pebbles.
func _decal(img: Image, ox: int, oy: int, pal: Array, r: int, k: int) -> void:
	var acc: Color = pal[5]
	if k == 0:
		match r:
			0, 3:
				g._ellipse(img, ox + 8, oy + 11, 4, 1.5, Color("e8e0c8"))
				g._disc(img, ox + 4, oy + 10, 1.5, Color("e8e0c8"))
				g._disc(img, ox + 12, oy + 12, 1.5, Color("e8e0c8"))
			1:
				for i in 3:
					g._line(img, ox + 5 + i * 3, oy + 13, ox + 4 + i * 3 + i, oy + 6 + i, acc)
			2:
				g._disc(img, ox + 6, oy + 11, 1.5, acc)
				g._disc(img, ox + 10, oy + 9, 1, Color("ffe080"))
	else:
		for p in [Vector2i(4, 11), Vector2i(9, 12), Vector2i(12, 8)]:
			g._ellipse(img, ox + p.x, oy + p.y, 1.8, 1.2, (pal[1] as Color).lightened(0.1))
	w.outline(img, Rect2i(ox, oy, 16, 16))


# --- creatures -----------------------------------------------------------------

func _monsters() -> Image:
	var img: Image = w._img(128, 64)
	for f in 2:
		_beetle(img, _cell(0, f), f, Color("5a7a3a"), Color("8ab858"), Color("e0f060"))
		_bat(img, _cell(1, f), f, Color("8a6aa8"), Color("a888c8"), Color("ff5050"))
		_wisp(img, _cell(2, f), f, Color(0.4, 0.9, 0.8, 0.55), Color("8af0d8"))
		_mouse(img, _cell(3, f), f)
		_spider(img, _cell(4, f), f, Color("4a3a3a"), Color("ff5050"))
		_bat(img, _cell(5, f), f, Color("4a7aa8"), Color("9ad0f0"), Color("e8f8ff"))
		_slime(img, _cell(6, f), f)
		_snowman(img, _cell(7, f), f)
		_wisp(img, _cell(8, f), f, Color(0.4, 0.6, 1.0, 0.55), Color("9ac0ff"))
		_beetle(img, _cell(9, f), f, Color("8a2a1a"), Color("e0602a"), Color("ffd040"))
		_bat(img, _cell(10, f), f, Color("8a2a24"), Color("e05a30"), Color("ffe080"))
		_snake(img, _cell(11, f), f, Color("b0402a"), Color("f0a040"))
		_soldier(img, _cell(12, f), f)
		_ghost(img, _cell(13, f), f)
		_spider(img, _cell(14, f), f, Color("4e3a68"), Color("e0d0ff"))
		_eye(img, _cell(15, f), f)
	return img


## Top-left of creature `n`'s frame `f` in the 8-column grid.
func _cell(n: int, f: int) -> Vector2i:
	var i := n * 2 + f
	return Vector2i((i % 8) * 16, (i / 8) * 16)


func _done(img: Image, o: Vector2i) -> void:
	w.outline(img, Rect2i(o.x, o.y, 16, 16))


func _beetle(img: Image, o: Vector2i, f: int, shell: Color, hi: Color, eye: Color) -> void:
	g._ellipse(img, o.x + 8, o.y + 10, 6, 4, shell)
	g._ellipse(img, o.x + 7, o.y + 9, 4, 2.5, hi)
	g._rect(img, o.x + 8, o.y + 6, 1, 7, shell.darkened(0.5))
	g._rect(img, o.x + 13, o.y + 9, 2, 2, shell.darkened(0.5))
	g._px(img, o.x + 14, o.y + 9, eye)
	for x in [4, 8, 11]:
		g._rect(img, o.x + x + (f if x == 8 else 1 - f), o.y + 13, 1, 2, shell.darkened(0.6))
	_done(img, o)


func _bat(img: Image, o: Vector2i, f: int, body: Color, wing: Color, eye: Color) -> void:
	g._ellipse(img, o.x + 8, o.y + 8, 3, 3, body)
	var wy := 4 if f == 0 else 10
	g._line(img, o.x + 5, o.y + 8, o.x + 1, o.y + wy, wing)
	g._line(img, o.x + 5, o.y + 9, o.x + 2, o.y + wy + 1, wing)
	g._line(img, o.x + 11, o.y + 8, o.x + 15, o.y + wy, wing)
	g._line(img, o.x + 11, o.y + 9, o.x + 14, o.y + wy + 1, wing)
	g._px(img, o.x + 9, o.y + 7, eye)
	_done(img, o)


func _wisp(img: Image, o: Vector2i, f: int, glow: Color, flame: Color) -> void:
	g._ellipse(img, o.x + 8, o.y + 9, 4.5, 4.5, glow)
	g._ellipse(img, o.x + 8, o.y + 8 - f, 3, 4, flame)
	g._ellipse(img, o.x + 8, o.y + 9, 1.8, 2, Color("f0fff8"))
	g._px(img, o.x + 7 + f, o.y + 3 + f, flame)


func _mouse(img: Image, o: Vector2i, f: int) -> void:
	var fur := Color("8a6a4a")
	g._ellipse(img, o.x + 7, o.y + 10, 5, 3.5, fur)
	g._disc(img, o.x + 12, o.y + 9, 2.5, fur)
	g._disc(img, o.x + 11, o.y + 6, 1.5, Color("c89a7a"))
	g._px(img, o.x + 13, o.y + 8, Color("1a1010"))
	g._px(img, o.x + 15, o.y + 10, Color("e08a8a"))
	g._line(img, o.x + 2, o.y + 10, o.x, o.y + 7 + f * 2, Color("c89a7a"))
	for x in [5, 9]:
		g._rect(img, o.x + x + f, o.y + 13, 1, 2, fur.darkened(0.4))
	_done(img, o)


func _spider(img: Image, o: Vector2i, f: int, body: Color, eye: Color) -> void:
	for k in 4:
		var dx := 2 + k * 3
		var lift := (k + f) % 2
		g._line(img, o.x + 8, o.y + 9, o.x + dx - 1, o.y + 5 + lift, body.darkened(0.3))
		g._line(img, o.x + 8, o.y + 10, o.x + dx - 1, o.y + 14 - lift, body.darkened(0.3))
	g._ellipse(img, o.x + 7, o.y + 9.5, 4, 3.5, body)
	g._disc(img, o.x + 11, o.y + 9.5, 2.2, body.lightened(0.15))
	g._px(img, o.x + 12, o.y + 8, eye)
	g._px(img, o.x + 12, o.y + 10, eye)
	_done(img, o)


func _slime(img: Image, o: Vector2i, f: int) -> void:
	var body := Color("6ac8e0")
	var squash := 1.0 if f == 0 else 0.0
	g._ellipse(img, o.x + 8, o.y + 11 - squash, 6 + squash, 4 - squash, body)
	g._ellipse(img, o.x + 8, o.y + 8, 4 - squash, 4, body)
	g._ellipse(img, o.x + 6, o.y + 7, 1.5, 1.5, Color("e0fbff"))
	g._px(img, o.x + 10, o.y + 9, Color("1a3a50"))
	g._px(img, o.x + 7, o.y + 9, Color("1a3a50"))
	_done(img, o)


func _snowman(img: Image, o: Vector2i, f: int) -> void:
	var stone := Color("b8c4d0")
	g._disc(img, o.x + 8, o.y + 11, 4.5, stone)
	g._disc(img, o.x + 8, o.y + 5, 3.2, stone.lightened(0.15))
	g._line(img, o.x + 4, o.y + 9, o.x + 1, o.y + 6 + f * 2, Color("6a7480"))
	g._line(img, o.x + 12, o.y + 9, o.x + 15, o.y + 6 + (1 - f) * 2, Color("6a7480"))
	g._px(img, o.x + 7, o.y + 4, Color("2a3a50"))
	g._px(img, o.x + 9, o.y + 4, Color("2a3a50"))
	g._rect(img, o.x + 6, o.y + 1, 4, 1, Color("9ad0ec"))
	_done(img, o)


func _snake(img: Image, o: Vector2i, f: int, body: Color, belly: Color) -> void:
	for x in range(2, 12):
		var y := 11 + roundi(sin((x + f * 2) * 0.9) * 2.0)
		g._rect(img, o.x + x, o.y + y - 1, 1, 3, body)
		g._px(img, o.x + x, o.y + y + 1, belly)
	g._ellipse(img, o.x + 13, o.y + 8, 2.5, 2, body)
	g._px(img, o.x + 14, o.y + 7, Color("ffe080"))
	g._px(img, o.x + 15, o.y + 9, Color("ff4040"))
	_done(img, o)


func _soldier(img: Image, o: Vector2i, f: int) -> void:
	var stone := Color("8a849a")
	g._rect(img, o.x + 5, o.y + 6, 6, 7, stone)
	g._rect(img, o.x + 5, o.y + 13, 2, 2 - f, stone.darkened(0.3))
	g._rect(img, o.x + 9, o.y + 13, 2, 1 + f, stone.darkened(0.3))
	g._disc(img, o.x + 8, o.y + 4, 2.6, stone.lightened(0.15))
	g._rect(img, o.x + 5, o.y + 1, 6, 2, Color("6a6488"))
	g._px(img, o.x + 9, o.y + 4, Color("e0d0ff"))
	g._line(img, o.x + 13, o.y + 1 + f, o.x + 13, o.y + 14, Color("5e3434"))
	g._rect(img, o.x + 12, o.y + f, 3, 2, Color("c8c8d0"))
	_done(img, o)


func _ghost(img: Image, o: Vector2i, f: int) -> void:
	var sheet := Color(0.8, 0.78, 1.0, 0.75)
	g._ellipse(img, o.x + 8, o.y + 7, 5, 5, sheet)
	g._rect(img, o.x + 3, o.y + 7, 10, 5, sheet)
	for k in 3:
		g._disc(img, o.x + 4 + k * 4 + f, o.y + 12, 1.6, sheet)
	g._rect(img, o.x + 6, o.y + 6, 1, 2, Color("2e2a40"))
	g._rect(img, o.x + 9, o.y + 6, 1, 2, Color("2e2a40"))


func _eye(img: Image, o: Vector2i, f: int) -> void:
	g._disc(img, o.x + 8, o.y + 8, 6, Color("6a6488"))
	g._disc(img, o.x + 8, o.y + 8, 4.5, Color("f0ece0"))
	g._disc(img, o.x + 8 + f, o.y + 8, 2.2, Color("e0a030"))
	g._disc(img, o.x + 8 + f, o.y + 8, 1, Color("1a1010"))
	for k in 4:
		var p: Vector2 = Vector2(8, 8) + Vector2.from_angle(k * PI / 2.0 + PI / 4.0) * 6.5
		g._px(img, o.x + roundi(p.x), o.y + roundi(p.y), Color("9a92c0"))
	_done(img, o)


# --- bosses --------------------------------------------------------------------

func _bosses() -> Image:
	var img: Image = w._img(192, 32)
	for f in 2:
		_serpent(img, f * 32, f, Color("5aa8d8"), Color("c8ecff"), Color("e8f8ff"))
		_serpent(img, 64 + f * 32, f, Color("c8402a"), Color("f8a040"), Color("ffe080"))
		_fox(img, 128 + f * 32, f)
	return img


## A coiled serpent (thuồng luồng, hỏa xà): a body of discs in an S, a horned head.
func _serpent(img: Image, ox: int, f: int, body: Color, belly: Color, crest: Color) -> void:
	for i in 14:
		var t := i / 13.0
		var x := 4.0 + t * 18.0
		var y := 24.0 - t * 10.0 + sin(t * TAU + f * 0.8) * 4.0
		g._disc(img, ox + x, y, 3.6 - t * 0.8, body)
		g._px(img, ox + roundi(x), roundi(y + 2), belly)
	g._ellipse(img, ox + 25, 10, 5, 4, body)
	g._ellipse(img, ox + 26, 12, 3, 1.5 + f, belly)
	g._line(img, ox + 22, 7, ox + 20, 2, crest)
	g._line(img, ox + 25, 6, ox + 25, 1, crest)
	g._px(img, ox + 27, 9, Color("ff3020"))
	w.shade_volume(img, Rect2i(ox, 0, 32, 32))
	w.outline(img, Rect2i(ox, 0, 32, 32))


## The nine-tailed fox: tails fanned behind (swaying between frames), a pale body.
func _fox(img: Image, ox: int, f: int) -> void:
	var fur := Color("f4e8f0")
	var tip := Color("f070b0")
	for k in 9:
		var a := PI * (0.55 + k * 0.1) + f * 0.06
		var end := Vector2(11, 20) + Vector2.from_angle(a) * 11.0
		g._line(img, ox + 11, 20, ox + roundi(end.x), roundi(end.y), fur.darkened(0.1))
		g._disc(img, ox + end.x, end.y, 2.0, tip)
	g._ellipse(img, ox + 16, 21, 7, 5, fur)
	g._disc(img, ox + 23, 14, 4.5, fur)
	g._line(img, ox + 20, 10, ox + 20, 6, fur)
	g._line(img, ox + 25, 10, ox + 26, 6, fur)
	g._px(img, ox + 25, 13, Color("c02060"))
	g._px(img, ox + 27, 15, Color("3a3a50"))
	for x in [12, 19]:
		g._rect(img, ox + x + f, 25, 2, 4, fur.darkened(0.15))
	w.shade_volume(img, Rect2i(ox, 0, 32, 32))
	w.outline(img, Rect2i(ox, 0, 32, 32))


# --- props ---------------------------------------------------------------------

func _big_veins() -> Image:
	var img: Image = w._img(96, 16)
	var ores := [Color("b8603a"), Color("f2c230"), Color("a898e0")]
	for k in 3:
		var ox := k * 32
		g._ellipse(img, ox + 16, 10, 14, 5.5, Color("4f4c58"))
		g._ellipse(img, ox + 15.5, 9.5, 13, 4.5, Color("6e6a78"))
		g._ellipse(img, ox + 11, 8, 5, 2, Color("8e8a98"))
		for p in [Vector2i(5, 10), Vector2i(10, 7), Vector2i(14, 11), Vector2i(19, 8), Vector2i(23, 11), Vector2i(26, 8)]:
			g._rect(img, ox + p.x, p.y, 2, 2, ores[k])
			g._px(img, ox + p.x, p.y, (ores[k] as Color).lightened(0.4))
		w.shade_volume(img, Rect2i(ox, 0, 32, 16))
		w.outline(img, Rect2i(ox, 0, 32, 16))
	return img


func _rope() -> Image:
	var img: Image = w._img(16, 32)
	g._rect(img, 3, 0, 1, 30, Color("c8a870"))
	g._rect(img, 12, 0, 1, 30, Color("c8a870"))
	for y in range(3, 30, 4):
		g._rect(img, 3, y, 10, 1, P.WOOD)
	g._ellipse(img, 8, 30, 6, 2, Color(0, 0, 0, 0.35))
	w.outline(img)
	return img


func _chest() -> Image:
	var img: Image = w._img(32, 16)
	for f in 2:
		var ox := f * 16
		g._rect(img, ox + 2, 7, 12, 8, P.WOOD)
		g._rect(img, ox + 2, 10, 12, 1, P.WOOD_DARK)
		if f == 0:
			g._rect(img, ox + 2, 3, 12, 5, P.WOOD_HI)
			g._rect(img, ox + 7, 7, 2, 3, Color("f2c230"))
		else:
			g._rect(img, ox + 2, 1, 12, 3, P.WOOD_HI)
			g._rect(img, ox + 3, 6, 10, 2, Color("2a1a10"))
			g._px(img, ox + 6, 6, Color("f2c230"))
		w.outline(img, Rect2i(ox, 0, 16, 16))
	return img


func _spring() -> Image:
	var img: Image = w._img(32, 16)
	for f in 2:
		var ox := f * 16
		g._ellipse(img, ox + 8, 10, 7, 4.5, P.STONE_DARK)
		g._ellipse(img, ox + 8, 9.5, 5.5, 3.2, Color("3ca3b2") if f == 0 else Color("2a4a58"))
		if f == 0:
			g._px(img, ox + 6, 8, Color("bfe8e6"))
			g._px(img, ox + 10, 10, Color("bfe8e6"))
		w.outline(img, Rect2i(ox, 0, 16, 16))
	return img


func _torch() -> Image:
	var img: Image = w._img(16, 16)
	g._rect(img, 7, 7, 2, 7, P.WOOD_DARK)
	g._ellipse(img, 8, 5, 2.5, 3.5, Color("ff8a3a"))
	g._ellipse(img, 8, 6, 1.2, 1.8, Color("ffe080"))
	w.outline(img)
	return img
