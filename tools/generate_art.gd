extends SceneTree
## Generates the art no asset pack covers: crop growth stages, item icons and a few
## props (shipping bin, chimney, lamp post, lily pads, weeds); buildings, resources and
## interiors come from tools/world_art.gd. Tilled soil is drawn at runtime by
## scenes/world/soil_renderer.gd.
## Output is deterministic and fully original.
## Run: $GODOT --headless --path . --script res://tools/generate_art.gd

const OUT_CROPS := "res://assets/sprites/crops.png"
const OUT_ITEMS := "res://assets/sprites/items.png"
const OUT_BIN := "res://assets/sprites/shipping_bin.png" # 2 frames 32x32: closed, open
const OUT_CHIMNEY := "res://assets/sprites/chimney.png" # 16x24
const OUT_LAMP := "res://assets/sprites/lamp_post.png" # 2 frames 16x32: off, on
const OUT_LILY := "res://assets/sprites/lily_pads.png" # 3 frames 16x16
const OUT_WEEDS := "res://assets/sprites/weeds.png" # 3 frames 16x16

const P := preload("res://tools/art_palette.gd")
const OUTLINE := P.OUTLINE
const LEAF := P.LEAF
const LEAF_DARK := P.LEAF_DARK
const STEM := Color("3f8f2f")
const WOOD := P.WOOD

var rng := RandomNumberGenerator.new()
var _world: RefCounted
var _extra: RefCounted


## Icons from 88 on (fish, crops, forage, gems), drawn from parameter tables.
func _extra_art() -> RefCounted:
	if _extra == null:
		_extra = load("res://tools/item_art_extra.gd").new(self)
	return _extra


func _world_art() -> RefCounted:
	if _world == null:
		_world = load("res://tools/world_art.gd").new(self)
	return _world


func _init() -> void:
	rng.seed = 42
	_make_crops()
	_make_items()
	_make_props()
	_world_art().make_all()
	load("res://tools/lush_tree_art.gd").new().make_all()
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


# --- crops: row = crop, column = stage (seed, sprout, growing, ripe) --------

const CROPS := ["turnip", "potato", "strawberry", "tomato", "corn", "melon", "pumpkin", "eggplant",
	"green_bean", "bok_choy", "garlic", "cauliflower", "chili", "cucumber", "bitter_melon", "peanut",
	"sweet_potato", "gourd", "sugarcane", "napa_cabbage", "phi_lao"]


func _make_crops() -> void:
	var img := Image.create_empty(64, 16 * CROPS.size(), false, Image.FORMAT_RGBA8)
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
	if _extra_art().has_crop(crop):
		_extra_art().draw_crop(c, crop, stage)
		return
	match crop:
		"phi_lao": # a casuarina seedling: a thin stem with drooping sprays of needles
			var tall := 5 if stage == 2 else 8
			_line(c, 8, 14, 8, 14 - tall - 2, WOOD)
			for k in tall / 2:
				var y := 14 - tall + k * 2
				_line(c, 8, y, 5 - k / 2, y + 3, LEAF_DARK)
				_line(c, 8, y, 11 + k / 2, y + 3, LEAF)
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
		"corn":
			var tall := 2 if stage == 3 else 5
			_line(c, 8, tall, 8, 15, STEM)
			for y in range(tall + 2, 14, 3):
				_line(c, 8, y, 4, y + 2, LEAF)
				_line(c, 8, y + 1, 12, y + 3, LEAF_DARK)
			if stage == 3:
				_ellipse(c, 10, 7, 1.6, 3, Color("f2d04a"))
				_line(c, 11, 4, 12, 3, Color("c8a050"))
				_ellipse(c, 6, 9, 1.4, 2.6, Color("f2d04a"))
		"melon":
			_ellipse(c, 5, 10, 3, 2, LEAF_DARK)
			_ellipse(c, 11, 9, 3, 2, LEAF)
			_line(c, 3, 13, 13, 12, STEM)
			if stage == 3:
				_ellipse(c, 8, 11, 5.5, 4, Color("3f8a3a"))
				for x in [5, 8, 11]:
					_line(c, x, 8, x, 14, Color("2a5e28"))
				_px(c, 6, 9, Color("8ad07a"))
		"pumpkin":
			_ellipse(c, 4, 8, 3, 2.5, LEAF_DARK)
			_ellipse(c, 12, 8, 3, 2.5, LEAF)
			_line(c, 2, 12, 14, 11, STEM)
			if stage == 3:
				_ellipse(c, 8, 11, 6, 4, Color("e07a24"))
				for x in [5, 8, 11]:
					_line(c, x, 8, x, 14, Color("b85a14"))
				_rect(c, 8, 6, 1, 2, Color("6a4a20"))
		"eggplant":
			_line(c, 8, 4, 8, 15, STEM)
			for y in [5, 8, 11]:
				_ellipse(c, 5, y, 2.4, 1.4, LEAF_DARK)
				_ellipse(c, 11, y + 1, 2.4, 1.4, LEAF)
			if stage == 3:
				_ellipse(c, 6, 11, 1.8, 3, Color("6a2a8a"))
				_ellipse(c, 11, 12, 1.8, 2.8, Color("6a2a8a"))
				_px(c, 6, 8, Color("4a8a3a"))


# --- item icons (8 per row) ------------------------------------------------
# 0 hoe, 1 watering can, 2 fishing rod, 3-6 seeds, 8-11 produce, 12-16 fish;
# 88 on: tools/item_art_extra.gd. 7 and 17-87 (tools, materials, food, new seeds and crops, forage, festival items, keepsakes, fish, ores, mine drops, swords, the ogre fang, golden bow, corn flour, sea fish, honey, corn cake) are drawn by tools/world_art.gd

const PRODUCE_COLORS := [Color("a05ab4"), Color("b98a4e"), Color("e03c3c"), Color("e0402a")]
const FISH_COLORS := [Color("8a9a4a"), Color("d89a3a"), Color("6a5e54"), Color("4a6a5a"), Color("f0c030")]


func _make_items() -> void:
	var total: int = _extra_art().count()
	var img := Image.create_empty(128, 16 * ceili(total / 8.0), false, Image.FORMAT_RGBA8)
	for idx in total:
		var cell := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
		_draw_item(cell, idx)
		var o := Vector2i((idx % 8) * 16, (idx / 8) * 16)
		img.blit_rect(cell, Rect2i(0, 0, 16, 16), o)
		_outline(img, o.x, o.y)
	img.save_png(OUT_ITEMS)


func _draw_item(c: Image, idx: int) -> void:
	if idx >= _extra_art().FIRST:
		_extra_art().draw_icon(c, idx)
		return
	if idx == 7 or idx >= 17:
		_world_art().draw_icon(c, idx)
		return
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


# --- props -----------------------------------------------------------------

func _make_props() -> void:
	_make_shipping_bin()
	_make_chimney()
	_make_lamp_post()
	_make_lily_pads()
	_make_weeds()


func _make_shipping_bin() -> void:
	var img := Image.create_empty(64, 32, false, Image.FORMAT_RGBA8)
	var dark := Color("3b2614")
	var plank := Color("9a6533")
	var plank_hi := Color("b67c42")
	var metal := Color("6f7480")
	for f in 2:
		var ox := f * 32
		# Box body (rows 14..30).
		_rect(img, ox + 2, 14, 28, 17, dark)
		for row in 3:
			var y := 15 + row * 5
			_rect(img, ox + 3, y, 26, 4, plank if row % 2 == 0 else plank.darkened(0.08))
			_rect(img, ox + 3, y, 26, 1, plank_hi)
		_rect(img, ox + 3, 29, 26, 1, plank.darkened(0.3))
		_rect(img, ox + 6, 15, 2, 15, metal)
		_rect(img, ox + 24, 15, 2, 15, metal)
		_rect(img, ox + 6, 15, 1, 15, metal.lightened(0.3))
		_rect(img, ox + 24, 15, 1, 15, metal.lightened(0.3))
		if f == 0:
			# Closed lid sits on top.
			_rect(img, ox + 1, 9, 30, 6, dark)
			_rect(img, ox + 2, 10, 28, 4, plank_hi)
			_rect(img, ox + 2, 13, 28, 1, plank.darkened(0.2))
			_rect(img, ox + 14, 12, 4, 3, Color("e0b040"))
		else:
			# Open: dark inside, lid tilted back.
			_rect(img, ox + 3, 12, 26, 3, Color("24160b"))
			_rect(img, ox + 2, 2, 28, 9, dark)
			_rect(img, ox + 3, 3, 26, 7, plank.darkened(0.12))
			_rect(img, ox + 3, 3, 26, 1, plank_hi)
			_rect(img, ox + 14, 8, 4, 2, Color("e0b040"))
	img.save_png(OUT_BIN)


func _make_chimney() -> void:
	var img := Image.create_empty(16, 24, false, Image.FORMAT_RGBA8)
	var mortar := Color("5a3c34")
	_rect(img, 2, 4, 12, 20, Color("2a1a14"))
	_rect(img, 3, 5, 10, 19, mortar)
	for row in 6:
		var y := 5 + row * 3
		var shift := 0 if row % 2 == 0 else 2
		for col in 3:
			var x := 3 + col * 4 + shift - (2 if shift > 0 and col == 0 else 0)
			_rect(img, x, y, 3, 2, Color("a4503a").lightened(rng.randf_range(-0.08, 0.1)))
	_rect(img, 1, 2, 14, 4, Color("2a1a14"))
	_rect(img, 2, 3, 12, 2, Color("7c7c86"))
	_rect(img, 2, 3, 12, 1, Color("a4a4ae"))
	img.save_png(OUT_CHIMNEY)


func _make_lamp_post() -> void:
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	for f in 2:
		var ox := f * 16
		_rect(img, ox + 7, 8, 3, 24, Color("3b2614"))
		_rect(img, ox + 8, 8, 1, 24, Color("8b5a2b"))
		_rect(img, ox + 5, 30, 7, 2, Color("3b2614"))
		_rect(img, ox + 9, 6, 5, 2, Color("3b2614"))
		# Lantern hanging from the arm.
		_rect(img, ox + 10, 8, 5, 7, Color("23232b"))
		var glass := Color("ffd27a") if f == 1 else Color("8a9aa8")
		_rect(img, ox + 11, 9, 3, 5, glass)
		if f == 1:
			_px(img, ox + 12, 11, Color("fff6d8"))
		_rect(img, ox + 10, 15, 5, 1, Color("23232b"))
	img.save_png(OUT_LAMP)


func _make_lily_pads() -> void:
	var img := Image.create_empty(48, 16, false, Image.FORMAT_RGBA8)
	var pad := Color("4f9a3c")
	for f in 3:
		var ox := f * 16
		var cx := ox + 8.0
		var r := 5.5 if f != 1 else 4.5
		_ellipse(img, cx, 9.0, r, r * 0.7, Color("2d5e2a"))
		_ellipse(img, cx, 8.6, r - 0.8, r * 0.7 - 0.8, pad)
		_ellipse(img, cx - 1.0, 8.0, r * 0.45, r * 0.25, pad.lightened(0.2))
		# Notch cut toward the centre.
		_line(img, int(cx), 9, int(cx + r), 7, Color(0, 0, 0, 0))
		_line(img, int(cx), 9, int(cx + r), 8, Color(0, 0, 0, 0))
		if f == 2:
			_disc(img, cx - 1.0, 7.0, 2.2, Color("f2a6c8"))
			_disc(img, cx - 1.0, 6.5, 1.2, Color("fde0ec"))
			_px(img, int(cx - 1.0), 7, Color("f7d24a"))
	img.save_png(OUT_LILY)


## Weed clumps: spiky blades, a flowering one and a broad-leaf one.
func _make_weeds() -> void:
	var img := Image.create_empty(48, 16, false, Image.FORMAT_RGBA8)
	var dark := Color("2f5e24")
	var mid := Color("4d8a2e")
	var tip := Color("8cc04a")
	for f in 3:
		var ox := f * 16
		var blades := 7 if f != 2 else 4
		for i in blades:
			var x0 := ox + 3 + int(i * 10.0 / blades) + rng.randi_range(0, 1)
			var top := rng.randi_range(3, 8)
			var lean := rng.randi_range(-2, 2)
			_line(img, x0, 15, x0 + lean, top, dark)
			_line(img, x0 + 1, 15, x0 + lean + 1, top + 1, mid)
			_px(img, x0 + lean, top, tip)
		if f == 1:
			for k in 3:
				var fx := ox + rng.randi_range(4, 11)
				var fy := rng.randi_range(4, 8)
				_px(img, fx, fy, Color("f7e05a"))
				_px(img, fx + 1, fy, Color("f2c94c"))
		if f == 2:
			_ellipse(img, ox + 5.5, 11.0, 3.5, 2.2, mid)
			_ellipse(img, ox + 10.5, 10.0, 3.5, 2.2, mid.darkened(0.1))
			_ellipse(img, ox + 8.0, 7.5, 3.0, 2.0, tip.darkened(0.15))
		_rect(img, ox + 3, 15, 10, 1, Color(0.12, 0.2, 0.08, 0.6))
	img.save_png(OUT_WEEDS)
