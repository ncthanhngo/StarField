extends SceneTree
## Generates the art no asset pack covers: tilled soil tiles, crop growth stages
## and item icons. Output is deterministic and fully original.
## Run: $GODOT --headless --path . --script res://tools/generate_art.gd

const OUT_TILES := "res://assets/tilesets/farm_tiles.png"
const OUT_CROPS := "res://assets/sprites/crops.png"
const OUT_ITEMS := "res://assets/sprites/items.png"

const OUTLINE := Color(0.13, 0.1, 0.08)
const LEAF := Color("5cb83a")
const LEAF_DARK := Color("2f7a2a")
const STEM := Color("3f8f2f")
const WOOD := Color("8b5a2b")

var rng := RandomNumberGenerator.new()


func _init() -> void:
	rng.seed = 42
	_make_tiles()
	_make_crops()
	_make_items()
	print("Art generated.")
	quit()


# --- drawing helpers -------------------------------------------------------

func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h), c)


func _ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for y in range(floori(cy - ry), ceili(cy + ry) + 1):
		for x in range(floori(cx - rx), ceili(cx + rx) + 1):
			var dx := (x + 0.5 - cx) / rx
			var dy := (y + 0.5 - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				_px(img, x, y, c)


func _disc(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	_ellipse(img, cx, cy, r, r, c)


func _line(img: Image, x0: int, y0: int, x1: int, y1: int, c: Color) -> void:
	var dx := absi(x1 - x0)
	var dy := -absi(y1 - y0)
	var sx := 1 if x0 < x1 else -1
	var sy := 1 if y0 < y1 else -1
	var err := dx + dy
	while true:
		_px(img, x0, y0, c)
		if x0 == x1 and y0 == y1:
			return
		var e2 := 2 * err
		if e2 >= dy:
			err += dy
			x0 += sx
		if e2 <= dx:
			err += dx
			y0 += sy


func _speckle(img: Image, ox: int, oy: int, base: Color, speck: Color, chance: float) -> void:
	for y in 16:
		for x in 16:
			img.set_pixel(ox + x, oy + y, speck if rng.randf() < chance else base)


## Adds a dark 1px outline around opaque pixels inside one 16x16 cell.
func _outline(img: Image, ox: int, oy: int) -> void:
	var marks: Array[Vector2i] = []
	for y in 16:
		for x in 16:
			if img.get_pixel(ox + x, oy + y).a > 0.0:
				continue
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var n: Vector2i = Vector2i(x, y) + d
				if n.x < 0 or n.y < 0 or n.x > 15 or n.y > 15:
					continue
				if img.get_pixel(ox + n.x, oy + n.y).a > 0.0:
					marks.append(Vector2i(ox + x, oy + y))
					break
	for m in marks:
		img.set_pixelv(m, OUTLINE)


# --- tiles: 0 tilled dry, 1 tilled wet ------------------------------------

func _make_tiles() -> void:
	var img := Image.create_empty(32, 16, false, Image.FORMAT_RGBA8)
	_tilled(img, 0, Color("7a4f2c"), Color("5e3b1f"), Color("8c5d36"))
	_tilled(img, 16, Color("4f3320"), Color("3a2416"), Color("5c3c26"))
	img.save_png(OUT_TILES)


func _tilled(img: Image, ox: int, base: Color, furrow: Color, ridge: Color) -> void:
	_speckle(img, ox, 0, base, base.darkened(0.08), 0.15)
	for y in [3, 7, 11, 15]:
		_rect(img, ox, y, 16, 1, furrow)
		_rect(img, ox, y - 1, 16, 1, ridge)


# --- crops: row = crop, column = stage (seed, sprout, growing, ripe) --------

const CROPS := ["turnip", "potato", "strawberry", "tomato"]


func _make_crops() -> void:
	var img := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for row in CROPS.size():
		for stage in 4:
			var ox := stage * 16
			var oy := row * 16
			var cell := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
			_draw_crop(cell, CROPS[row], stage)
			img.blit_rect(cell, Rect2i(0, 0, 16, 16), Vector2i(ox, oy))
			_outline(img, ox, oy)
	img.save_png(OUT_CROPS)


func _draw_crop(c: Image, crop: String, stage: int) -> void:
	if stage == 0:
		_ellipse(c, 8, 13, 4, 2, Color("6b4428"))
		for p in [Vector2i(6, 12), Vector2i(9, 13), Vector2i(8, 11)]:
			_px(c, p.x, p.y, Color("ead9a2"))
		return
	if stage == 1:
		_line(c, 8, 14, 8, 10, STEM)
		_ellipse(c, 6, 10, 2, 1.2, LEAF)
		_ellipse(c, 10, 9, 2, 1.2, LEAF)
		return
	match crop:
		"turnip":
			_ellipse(c, 5, 7, 2, 4, LEAF_DARK)
			_ellipse(c, 11, 7, 2, 4, LEAF_DARK)
			_ellipse(c, 8, 6, 2, 5, LEAF)
			if stage == 3:
				_disc(c, 8, 12, 3.5, Color("a05ab4"))
				_ellipse(c, 8, 13.5, 3.5, 2, Color("f0ece0"))
		"potato":
			_disc(c, 8, 8, 5.5, LEAF_DARK)
			_disc(c, 7, 7, 4, LEAF)
			for p in [Vector2i(5, 6), Vector2i(10, 9), Vector2i(8, 4)]:
				_px(c, p.x, p.y, LEAF_DARK)
			if stage == 3:
				_ellipse(c, 4, 13, 2.5, 2, Color("b98a4e"))
				_ellipse(c, 12, 13.5, 2.5, 2, Color("b98a4e"))
				_px(c, 4, 13, Color("8a6236"))
		"strawberry":
			_ellipse(c, 5, 10, 3, 2.5, LEAF_DARK)
			_ellipse(c, 11, 10, 3, 2.5, LEAF_DARK)
			_ellipse(c, 8, 8, 3, 3, LEAF)
			_px(c, 6, 7, Color.WHITE)
			_px(c, 10, 8, Color.WHITE)
			if stage == 3:
				for p in [Vector2(4.5, 12), Vector2(10, 13), Vector2(12, 9.5)]:
					_disc(c, p.x, p.y, 1.8, Color("e03c3c"))
		"tomato":
			_line(c, 12, 2, 12, 15, Color("a07040"))
			_line(c, 8, 3, 8, 15, STEM)
			for y in [4, 7, 10]:
				_ellipse(c, 6, y, 2.2, 1.3, LEAF)
				_ellipse(c, 10, y + 1, 2.2, 1.3, LEAF_DARK)
			if stage == 3:
				_disc(c, 6, 8, 2, Color("e0402a"))
				_disc(c, 10, 11, 2, Color("e0402a"))
				_disc(c, 6, 13, 1.8, Color("e0402a"))


# --- item icons (8 per row) ------------------------------------------------
# 0 hoe, 1 watering can, 2 fishing rod, 3-6 seeds, 8-11 produce, 12-16 fish

const PRODUCE_COLORS := [Color("a05ab4"), Color("b98a4e"), Color("e03c3c"), Color("e0402a")]
const FISH_COLORS := [Color("8a9a4a"), Color("d89a3a"), Color("6a5e54"), Color("4a6a5a"), Color("f0c030")]


func _make_items() -> void:
	var img := Image.create_empty(128, 48, false, Image.FORMAT_RGBA8)
	for idx in 17:
		if idx == 7:
			continue
		var cell := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
		_draw_item(cell, idx)
		var o := Vector2i((idx % 8) * 16, (idx / 8) * 16)
		img.blit_rect(cell, Rect2i(0, 0, 16, 16), o)
		_outline(img, o.x, o.y)
	img.save_png(OUT_ITEMS)


func _draw_item(c: Image, idx: int) -> void:
	match idx:
		0: # hoe
			_line(c, 3, 14, 11, 6, WOOD)
			_line(c, 4, 14, 12, 6, Color("a8753d"))
			_rect(c, 9, 3, 6, 2, Color("b8c0c8"))
			_rect(c, 13, 3, 2, 5, Color("8e98a2"))
		1: # watering can
			_rect(c, 3, 7, 8, 7, Color("4a8fc8"))
			_rect(c, 3, 12, 8, 2, Color("356fa0"))
			_rect(c, 4, 4, 6, 1, Color("356fa0"))
			_rect(c, 4, 4, 1, 3, Color("356fa0"))
			_rect(c, 9, 4, 1, 3, Color("356fa0"))
			_line(c, 11, 10, 14, 6, Color("4a8fc8"))
			_line(c, 11, 11, 14, 7, Color("356fa0"))
			_disc(c, 14.5, 5.5, 1.3, Color("6aaee0"))
		2: # fishing rod
			_line(c, 2, 14, 13, 2, WOOD)
			_disc(c, 5, 11, 1.6, Color("9aa4ae"))
			_line(c, 13, 3, 13, 10, Color("e0e0e0"))
			_disc(c, 13, 11.5, 1.6, Color("e03c3c"))
			_px(c, 13, 12, Color.WHITE)
		3, 4, 5, 6: # seed packets
			var col: Color = Color("f06a9a") if idx == 5 else PRODUCE_COLORS[idx - 3]
			_rect(c, 3, 2, 10, 12, Color("e8d9b0"))
			_rect(c, 3, 2, 10, 2, col)
			_disc(c, 8, 9, 3, col)
			_px(c, 7, 8, col.lightened(0.4))
		8: # turnip
			_disc(c, 8, 9.5, 4.5, PRODUCE_COLORS[0])
			_ellipse(c, 8, 11.5, 4, 2.5, Color("f0ece0"))
			_ellipse(c, 6, 3.5, 1.5, 2.5, LEAF)
			_ellipse(c, 10, 3.5, 1.5, 2.5, LEAF_DARK)
			_px(c, 8, 15, Color("f0ece0"))
		9: # potato
			_ellipse(c, 8, 9, 6, 4.5, PRODUCE_COLORS[1])
			for p in [Vector2i(5, 8), Vector2i(10, 7), Vector2i(8, 11)]:
				_px(c, p.x, p.y, Color("8a6236"))
		10: # strawberry
			_disc(c, 8, 8.5, 4.5, PRODUCE_COLORS[2])
			_disc(c, 8, 11.5, 3, PRODUCE_COLORS[2])
			for p in [Vector2i(6, 8), Vector2i(10, 9), Vector2i(8, 11)]:
				_px(c, p.x, p.y, Color("ffe080"))
			_ellipse(c, 8, 4, 3.5, 1.5, LEAF)
		11: # tomato
			_disc(c, 8, 9.5, 5, PRODUCE_COLORS[3])
			_px(c, 6, 7, Color("ff9a7a"))
			_rect(c, 7, 4, 3, 1, LEAF_DARK)
			_rect(c, 8, 3, 1, 3, LEAF_DARK)
		_: # fish
			var col: Color = FISH_COLORS[idx - 12]
			var big := 0.5 if idx == 15 else 0.0
			_ellipse(c, 7, 8, 5 + big, 3 + big, col)
			_ellipse(c, 7, 9.5, 4, 1.3, col.lightened(0.35))
			for x in range(11, 15):
				var h := x - 10
				_rect(c, x, 8 - h, 1, h * 2 + 1, col.darkened(0.15))
			_px(c, 4, 7, Color.BLACK)
			_rect(c, 6, 5, 3, 1, col.darkened(0.3))
			if idx == 16:
				_px(c, 8, 7, Color.WHITE)
				_px(c, 9, 7, Color.WHITE)
