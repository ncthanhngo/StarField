extends RefCounted
## Art for the farm's buildings and resources that no asset pack covers: greenhouse, coop,
## cliff with a cave mouth, boulders, cave rocks, signpost, chicken, the three interiors and
## the icons of the new tools and materials. Called by tools/generate_art.gd (uses its
## drawing helpers). Deterministic: its own seeded rng.

const OUT := "res://assets/sprites/"
const P := preload("res://tools/art_palette.gd")
const OUTLINE := P.OUTLINE
const SHADOW := P.SHADOW
const WOOD := P.WOOD
const WOOD_HI := P.WOOD_HI
const WOOD_DARK := P.WOOD_DARK
const STONE := P.STONE
const STONE_HI := P.STONE_HI
const STONE_DARK := P.STONE_DARK
const GLASS := Color(0.66, 0.88, 0.94, 0.9)
const FRAME := Color("eeeae0")
const LEAF := P.LEAF
const LEAF_DARK := P.LEAF_DARK

var g # the generator (tools/generate_art.gd), untyped: --script cannot use class_name
var rng := RandomNumberGenerator.new()


func _init(generator) -> void:
	g = generator
	rng.seed = 2026


func make_all() -> void:
	_save(_greenhouse(), "greenhouse.png")
	_save(_cliff(), "cliff.png")
	_save(_cave_mouth(), "cave_mouth.png")
	_save(_boulder(), "boulder.png")
	_save(_cave_rocks(), "cave_rocks.png")
	_save(_signpost(), "signpost.png")
	_save(_chicken(), "chicken.png")
	_save(_greenhouse_inside(), "greenhouse_inside.png")
	_save(_coop_inside(), "coop_inside.png")
	_save(_shop_insides(), "shop_inside.png")
	_save(_cave_inside(), "cave_inside.png")
	_save(_town_shops(), "town_shops.png")
	_save(_fountain(), "fountain.png")
	_save(_bench(), "bench.png")
	_save(_cobble(), "cobble.png")
	_save(_twig(), "twig.png")
	_save(_bunting(), "bunting.png")
	_save(_placeables(), "placeables.png")
	_save(_lantern(), "lantern.png")
	_save(_bug(), "bug.png")
	_save(_stall(), "stall.png")
	_save(_ice(), "ice.png")
	_save(_large_stump(), "large_stump.png")
	load("res://tools/farm_props_art.gd").new(self).make_all()
	load("res://tools/house_room_art.gd").new(self).make_all()
	load("res://tools/bat_cave_art.gd").new(self).make_all()
	load("res://tools/mine_art.gd").new(self).make_all()
	load("res://tools/town_buildings_art.gd").new(self).make_all()
	load("res://tools/ferry_art.gd").new(self).make_all()
	load("res://tools/forest_art.gd").new(self).make_all()
	load("res://tools/farmhouse_art.gd").new(self).make_all()
	load("res://tools/landmark_art.gd").new(self).make_all()
	load("res://tools/isle_sand_art.gd").new(self).make_all()
	load("res://tools/year2_world_art.gd").new(self).make_all()
	load("res://tools/farm_building_art.gd").new(self).make_all()
	load("res://tools/farm_terrain_art.gd").new().make_all()


func _save(img: Image, file: String) -> void:
	img.save_png(OUT + file)


func _img(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)


## Dark 1px outline around opaque pixels of the whole image (or of one frame strip).
func outline(img: Image, area := Rect2i()) -> void:
	if not area.has_area():
		area = Rect2i(0, 0, img.get_width(), img.get_height())
	var marks: Array[Vector2i] = []
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			if img.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var n: Vector2i = Vector2i(x, y) + d
				if area.has_point(n) and img.get_pixelv(n).a > 0.5:
					marks.append(Vector2i(x, y))
					break
	for m in marks:
		img.set_pixelv(m, OUTLINE)


## Volume (docs/art-bible.md, 2.3): a warm rim light on the edges facing the sun (top,
## left) and a cool shade two pixels deep on the edges facing away (bottom, right), so a
## flat-filled shape reads as a lit solid. Call before outline().
func shade_volume(img: Image, area := Rect2i()) -> void:
	if not area.has_area():
		area = Rect2i(0, 0, img.get_width(), img.get_height())
	var lit: Array[Vector2i] = []
	var shade: Array[Vector2i] = []
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			if img.get_pixel(x, y).a < 0.5:
				continue
			if _clear(img, area, x + 1, y) or _clear(img, area, x, y + 1) or _clear(img, area, x, y + 2):
				shade.append(Vector2i(x, y))
			elif _clear(img, area, x - 1, y) or _clear(img, area, x, y - 1):
				lit.append(Vector2i(x, y))
	for p in lit:
		_blend(img, p.x, p.y, Color(P.RIM_LIGHT, 0.45))
	for p in shade:
		_blend(img, p.x, p.y, Color(P.COOL_SHADE, 0.38))


func _clear(img: Image, area: Rect2i, x: int, y: int) -> bool:
	return not area.has_point(Vector2i(x, y)) or img.get_pixel(x, y).a < 0.5


## Drop shadow baked into a building sprite, as the LimeZu buildings have it: the light comes
## from the top left, so the silhouette is swept `reach` px to the right and down onto the
## empty pixels, in the shared shadow colour (docs/art-bible.md, 3.2).
func bake_shadow(img: Image, reach: Vector2i) -> void:
	var steps := maxi(reach.x, reach.y)
	var marks: Array[Vector2i] = []
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0:
				continue
			for k in range(1, steps + 1):
				var src := Vector2i(x - roundi(reach.x * k / float(steps)), y - roundi(reach.y * k / float(steps)))
				if src.x >= 0 and src.y >= 0 and img.get_pixelv(src).a > 0.5:
					marks.append(Vector2i(x, y))
					break
	for m in marks:
		img.set_pixelv(m, SHADOW)


func _blend(img: Image, x: int, y: int, c: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	img.set_pixel(x, y, img.get_pixel(x, y).blend(c))


func _blend_rect(img: Image, r: Rect2i, c: Color) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			_blend(img, x, y, c)


## Horizontal planks with seams and light top edges.
func _planks(img: Image, r: Rect2i, base: Color, plank_h := 4) -> void:
	for y in range(r.position.y, r.end.y):
		var row := (y - r.position.y) / plank_h
		var shade := base.darkened(0.06 * (row % 2))
		for x in range(r.position.x, r.end.x):
			var c := shade
			if (y - r.position.y) % plank_h == 0:
				c = base.lightened(0.12)
			elif (y - r.position.y) % plank_h == plank_h - 1:
				c = base.darkened(0.22)
			elif (x + row * 7) % 19 == 0:
				c = base.darkened(0.3)
			img.set_pixel(x, y, c)


## Rough stone texture with darker cracks.
func _rock_fill(img: Image, r: Rect2i, base: Color, seed_value: int) -> void:
	var n := FastNoiseLite.new()
	n.seed = seed_value
	n.frequency = 0.12
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var v := n.get_noise_2d(x, y)
			var c := base
			if v > 0.35:
				c = base.lightened(0.14)
			elif v < -0.4:
				c = base.darkened(0.25)
			elif absf(v) < 0.025:
				c = base.darkened(0.4)
			img.set_pixel(x, y, c)


# --- buildings --------------------------------------------------------------

## 112x96 (7x6 tiles): glass gable roof, glass walls with white frames, stone footing,
## door bottom-centre at (56, 88); body x 8..103, baked shadow to the right and below.
## Door of the greenhouse picture (also boarded up on the ruin, tools/farm_building_art.gd).
const GH_DOOR := Rect2i(46, 84, 20, 30)
const GH_SIZE := Vector2i(112, 124)


## The greenhouse seen from the front-left: a tall glass gable facing south with a double
## door, the east wall and roof slope going back on the right, white frames, sky in the
## glass and plants behind it, a stone footing and planters by the door.
func _greenhouse() -> Image:
	var img := _img(GH_SIZE.x, GH_SIZE.y)
	var gl: Array[Color] = P.GLASS
	var l := 16 # front wall, x 16..94
	var r := 94
	var cx := (l + r) / 2
	var eave := 62 # top of the front wall, where the gable starts
	var base := 112 # top of the footing
	var apex := 20
	var depth := Vector2i(14, -9) # the building's length, seen going back to the right
	# Roof slope on the right going back: glass panes between white glazing bars.
	var roof := PackedVector2Array([Vector2(cx, apex), Vector2(cx + depth.x, apex + depth.y),
		Vector2(r + depth.x, eave + depth.y), Vector2(r, eave)])
	_fill_poly(img, roof, gl[2])
	for t in range(1, 6):
		var a := Vector2(cx, apex).lerp(Vector2(r, eave), t / 6.0)
		g._line(img, int(a.x), int(a.y), int(a.x) + depth.x, int(a.y) + depth.y, FRAME.darkened(0.1))
	for k in 2: # sky glinting on the slope
		var a := Vector2(cx, apex).lerp(Vector2(r, eave), 0.25 + k * 0.4)
		g._line(img, int(a.x) + 3, int(a.y) - 1, int(a.x) + depth.x - 2, int(a.y) + depth.y + 1, gl[3])
	g._line(img, cx, apex, cx + depth.x, apex + depth.y, FRAME) # ridge
	g._line(img, cx + depth.x, apex + depth.y, r + depth.x, eave + depth.y, FRAME)
	# East wall going back.
	_fill_poly(img, PackedVector2Array([Vector2(r, eave), Vector2(r + depth.x, eave + depth.y),
		Vector2(r + depth.x, base + depth.y), Vector2(r, base)]), gl[0])
	for x in range(r + 4, r + depth.x, 5):
		var dy := int((x - r) * float(depth.y) / depth.x)
		g._rect(img, x, eave + dy, 1, base - eave, FRAME.darkened(0.25))
	g._rect(img, r, eave, 1, base - eave, FRAME.darkened(0.15))
	# Front: plants behind the lower glass, sky in the upper glass, the gable above.
	for y in range(apex, base):
		var half := (r - l) / 2.0 * clampf(float(y - apex) / (eave - apex), 0.0, 1.0)
		for x in range(int(cx - half), int(cx + half)):
			var t := float(y - apex) / (base - apex)
			img.set_pixel(x, y, gl[3].lerp(gl[1], t))
	for i in 12:
		var px := l + 4 + i * 6 + rng.randi_range(-1, 1)
		var py := rng.randi_range(88, 100)
		g._ellipse(img, px, py, 4, 6, LEAF_DARK)
		g._ellipse(img, px - 1, py - 2, 2.5, 4, LEAF)
		if i % 3 == 1:
			g._disc(img, px + 1, py - 3, 1.2, P.ROOF[2])
		elif i % 3 == 2:
			g._disc(img, px, py - 4, 1.0, Color("ffd84a"))
	_blend_rect(img, Rect2i(l, 82, r - l, base - 82), Color(gl[2], 0.35))
	# Glare: light diagonal streaks across the glass.
	for k in 3:
		var sx := l + 8 + k * 24
		for d in 18:
			for wdt in 2 - (k % 2):
				var x := sx + d + wdt
				var y := 80 - d * 2
				if y > apex and x < r and img.get_pixel(x, y).a > 0.5:
					_blend(img, x, y, Color(1, 1, 1, 0.55))
	# Glazing bars: mullions every 13 px, rails at the eave and mid wall, the gable's edges.
	for x in range(l, r + 1, 13):
		for y in range(apex, base):
			var half := (r - l) / 2.0 * clampf(float(y - apex) / (eave - apex), 0.0, 1.0)
			if x >= cx - half - 1 and x <= cx + half:
				g._px(img, x, y, FRAME)
				g._px(img, x + 1, y, FRAME.darkened(0.2))
	g._rect(img, l, eave, r - l, 2, FRAME)
	g._rect(img, l, 82, r - l, 2, FRAME)
	for y in range(apex, eave + 1):
		var half := int((r - l) / 2.0 * float(y - apex) / (eave - apex))
		g._rect(img, cx - half - 2, y, 3, 1, FRAME)
		g._rect(img, cx + half - 1, y, 3, 1, FRAME)
	g._rect(img, l - 1, eave, 2, base - eave, FRAME)
	g._rect(img, cx - 1, apex - 4, 2, 5, FRAME) # finial
	g._disc(img, cx, apex - 5, 1.5, FRAME)
	# Double door: red frame, glazed top, panelled bottom, brass handles, a stone step.
	var d := GH_DOOR
	g._rect(img, d.position.x - 2, d.position.y - 2, d.size.x + 4, d.size.y + 2, P.ROOF[1])
	g._rect(img, d.position.x, d.position.y, d.size.x, d.size.y, P.ROOF[2])
	for k in 2:
		var dx := d.position.x + 1 + k * 10
		g._rect(img, dx, d.position.y + 2, 8, 12, gl[2])
		g._px(img, dx + 1, d.position.y + 3, gl[3])
		g._rect(img, dx + 1, d.position.y + 17, 6, 10, P.ROOF[1])
	g._rect(img, cx - 1, d.position.y, 2, d.size.y, P.ROOF[0])
	g._px(img, cx - 3, d.position.y + 16, Color("e0b040"))
	g._px(img, cx + 2, d.position.y + 16, Color("e0b040"))
	# Stone footing round the front and the east wall.
	g._rect(img, l - 3, base, r - l + 6, 8, STONE_DARK)
	for x in range(l - 2, r + 2, 7):
		g._rect(img, x, base + 1, 6, 3, STONE.lightened(rng.randf_range(-0.05, 0.08)))
		g._rect(img, x + 3, base + 4, 6, 3, STONE.darkened(rng.randf_range(0.0, 0.1)))
	_fill_poly(img, PackedVector2Array([Vector2(r + 3, base), Vector2(r + depth.x, base + depth.y),
		Vector2(r + depth.x, base + depth.y + 6), Vector2(r + 3, base + 8)]), STONE.darkened(0.2))
	g._rect(img, cx - 12, base + 1, 24, 4, STONE.lightened(0.1)) # step
	# Planters by the door.
	for px in [l + 4, r - 22]:
		g._rect(img, px, base - 6, 18, 7, P.WOOD_DARK)
		g._rect(img, px + 1, base - 5, 16, 2, P.WOOD)
		for k in 4:
			g._disc(img, px + 3 + k * 4, base - 8, 2.2, LEAF)
			g._px(img, px + 3 + k * 4, base - 10, [P.ROOF[2], Color("ffd84a"), Color("f0a0c0"), FRAME][k])
	outline(img)
	bake_shadow(img, Vector2i(6, 3))
	return img


## Fills a convex polygon (pixel centres inside).
func _fill_poly(img: Image, poly: PackedVector2Array, c: Color) -> void:
	var box := Rect2(poly[0], Vector2.ZERO)
	for v in poly:
		box = box.expand(v)
	for y in range(int(box.position.y), int(box.end.y) + 1):
		for x in range(int(box.position.x), int(box.end.x) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), poly):
				g._px(img, x, y, c)


## 32x80 cliff face that tiles horizontally: grass lip, layered rock, dark foot.
func _cliff() -> Image:
	var img := _img(32, 80)
	for y in 80:
		for x in 32:
			var band := (y + int(3.0 * sin(x * TAU / 32.0))) / 9
			# Warm stone, lit from above: lighter toward the top, cooler toward the foot.
			var c := STONE.darkened(0.08 * (band % 3)).lerp(P.STONE_HI, clampf((24 - y) / 40.0, 0.0, 0.35))
			var h := sin(x * TAU / 16.0 + y * 0.7) * cos(y * 0.9 + x * TAU / 32.0 * 2.0)
			if h > 0.75:
				c = c.lightened(0.15)
			elif h < -0.8:
				c = c.darkened(0.3)
			if (y + int(3.0 * sin(x * TAU / 32.0))) % 9 == 0:
				c = STONE_DARK
			img.set_pixel(x, y, c)
	# Shading: lighter near the top, a dark foot where it meets the grass.
	for y in range(66, 80):
		for x in 32:
			_blend(img, x, y, Color(P.COOL_SHADE, (y - 66) / 20.0))
	for x in 32:
		var lip := 7 + int(2.0 * sin(x * TAU / 32.0 * 3.0))
		for y in lip:
			img.set_pixel(x, y, P.GRASS[3] if y == 0 else (P.GRASS[2] if y < lip - 2 else P.GRASS[1]))
		if x % 5 == 2:
			g._rect(img, x, lip, 1, 3, P.GRASS[0])
	return img


## 48x56: dark opening with timber supports and a hanging lantern.
func _cave_mouth() -> Image:
	var img := _img(48, 56)
	for y in range(10, 56):
		for x in range(8, 40):
			var dx := (x - 23.5) / 16.0
			var top := 10 + int(14.0 * dx * dx)
			if y >= top:
				var depth := clampf((y - top) / 30.0, 0.0, 1.0)
				img.set_pixel(x, y, Color("0d0a0e").lerp(Color("231a1c"), depth * 0.7))
	# Timber frame: two posts and a lintel.
	for x0 in [5, 39]:
		g._rect(img, x0, 12, 4, 44, WOOD_DARK)
		g._rect(img, x0 + 1, 12, 2, 44, WOOD)
		g._rect(img, x0 + 1, 12, 1, 44, WOOD_HI)
	g._rect(img, 2, 7, 44, 6, WOOD_DARK)
	g._rect(img, 3, 8, 42, 4, WOOD)
	g._rect(img, 3, 8, 42, 1, WOOD_HI)
	for x in [8, 38]:
		g._px(img, x, 10, Color("c8c8d0"))
	# Lantern hanging from the lintel.
	g._rect(img, 33, 13, 1, 4, Color("23232b"))
	g._rect(img, 31, 17, 5, 7, Color("23232b"))
	g._rect(img, 32, 18, 3, 5, Color("ffd27a"))
	g._px(img, 33, 20, Color("fff6d8"))
	outline(img)
	return img


## 96x32: three 32x32 frames of one boulder, more cracked each time.
func _boulder() -> Image:
	var img := _img(96, 32)
	for f in 3:
		var ox := f * 32
		g._ellipse(img, ox + 16, 19, 14.5, 11.5, STONE_DARK)
		g._ellipse(img, ox + 15, 18, 13, 10, STONE)
		g._ellipse(img, ox + 12, 14, 8, 5.5, STONE_HI)
		g._ellipse(img, ox + 11, 12.5, 3.5, 2, P.STONE_GLINT)
		g._ellipse(img, ox + 21, 24, 6, 3, STONE_DARK.lightened(0.05))
		for p in [Vector2i(20, 12), Vector2i(8, 21), Vector2i(17, 26), Vector2i(25, 18)]:
			g._px(img, ox + p.x, p.y, STONE_DARK)
		var crack := STONE_DARK.darkened(0.45)
		if f >= 1:
			g._line(img, ox + 14, 9, ox + 17, 15, crack)
			g._line(img, ox + 17, 15, ox + 15, 21, crack)
			g._line(img, ox + 17, 15, ox + 22, 17, crack)
		if f >= 2:
			g._line(img, ox + 7, 15, ox + 12, 19, crack)
			g._line(img, ox + 12, 19, ox + 11, 26, crack)
			g._line(img, ox + 22, 17, ox + 26, 24, crack)
			g._line(img, ox + 15, 21, ox + 19, 27, crack)
		shade_volume(img, Rect2i(ox, 0, 32, 32))
		outline(img, Rect2i(ox, 0, 32, 32))
	return img


## 144x16: plain cave rock, copper vein, coal seam, quartz, amethyst, iron, gold, gem vein,
## tinh kim vein.
func _cave_rocks() -> Image:
	var img := _img(144, 16)
	var specks := [Color(), Color("e08a3a"), Color("1c1a20"), Color("f0f0ff"), Color("a050e0"), Color("b8603a"),
		Color("f2c230"), Color(), Color("c8b8ff")]
	for f in 9:
		var ox := f * 16
		g._ellipse(img, ox + 8, 10, 7, 5.5, Color("4f4c58"))
		g._ellipse(img, ox + 7.5, 9.5, 6, 4.5, Color("6e6a78"))
		g._ellipse(img, ox + 6, 8, 3, 2, Color("8e8a98"))
		if f == 7: # gem vein: small crystals of several colours
			var gems := [Color("3ac070"), Color("e04050"), Color("4aa8f0"), Color("f2c230")]
			for k in 4:
				var p: Vector2i = [Vector2i(4, 9), Vector2i(8, 6), Vector2i(11, 10), Vector2i(7, 11)][k]
				g._rect(img, ox + p.x, p.y, 2, 2, gems[k])
				g._px(img, ox + p.x, p.y, (gems[k] as Color).lightened(0.5))
		elif f > 0:
			for p in [Vector2i(4, 10), Vector2i(9, 8), Vector2i(11, 11), Vector2i(7, 12), Vector2i(10, 6)]:
				g._px(img, ox + p.x, p.y, specks[f])
				g._px(img, ox + p.x + 1, p.y, (specks[f] as Color).lightened(0.25))
		shade_volume(img, Rect2i(ox, 0, 16, 16))
		outline(img, Rect2i(ox, 0, 16, 16))
	return img


## 16x32 wooden sign with an arrow pointing right (flip for left).
func _signpost() -> Image:
	var img := _img(16, 32)
	g._rect(img, 7, 10, 2, 21, WOOD_DARK)
	g._rect(img, 7, 10, 1, 21, WOOD)
	for y in range(4, 13):
		var w := 12 + (3 - absi(y - 8)) if absi(y - 8) < 4 else 12
		g._rect(img, 1, y, w, 1, WOOD_HI if y < 6 else WOOD)
	g._rect(img, 3, 7, 7, 1, WOOD_DARK)
	g._rect(img, 3, 9, 5, 1, WOOD_DARK)
	g._rect(img, 5, 30, 6, 2, Color(0.2, 0.3, 0.12))
	shade_volume(img)
	outline(img)
	return img


## 32x16: two walking frames of a white hen facing right.
func _chicken() -> Image:
	var img := _img(32, 16)
	for f in 2:
		var ox := f * 16
		var bob := f
		g._ellipse(img, ox + 7, 9 + bob, 5, 3.8, Color("f4f0e6"))
		g._ellipse(img, ox + 6, 10 + bob, 3, 2, Color("dcd6c8"))
		g._disc(img, ox + 11, 5 + bob, 2.4, Color("f4f0e6"))
		g._rect(img, ox + 2, 6 + bob, 2, 3, Color("f4f0e6"))
		g._rect(img, ox + 10, 2 + bob, 2, 1, Color("d83a2a"))
		g._px(img, ox + 11, 1 + bob, Color("d83a2a"))
		g._px(img, ox + 14, 5 + bob, Color("f0a830"))
		g._px(img, ox + 13, 5 + bob, Color("f0a830"))
		g._px(img, ox + 12, 4 + bob, Color.BLACK)
		g._px(img, ox + 12, 7 + bob, Color("d83a2a"))
		var legs := [6, 9] if f == 0 else [7, 8]
		for lx in legs:
			g._rect(img, ox + lx, 13, 1, 2, Color("f0a830"))
		shade_volume(img, Rect2i(ox, 0, 16, 16))
		outline(img, Rect2i(ox, 0, 16, 16))
	return img


# --- interiors (room images; the zone scripts list floor and solid rects) -----

## 224x160: glass back wall, stone floor, two planting beds framed in wood.
func _greenhouse_inside() -> Image:
	var img := _img(224, 160)
	img.fill(Color("26323a"))
	# Floor: grey flagstones.
	for y in range(32, 144):
		for x in range(16, 208):
			var c := Color("a7a39a") if ((x / 16) + (y / 16)) % 2 == 0 else Color("9c988f")
			if x % 16 == 0 or y % 16 == 0:
				c = Color("7d7a72")
			img.set_pixel(x, y, c)
	# Back wall of glass panes showing sky and leaves.
	for y in range(0, 32):
		for x in range(16, 208):
			var sky := Color("9fd8ec").lerp(Color("d8f2fa"), y / 32.0)
			img.set_pixel(x, y, sky)
	for i in 10:
		g._ellipse(img, 22 + i * 20, 26, 9, 5, LEAF_DARK.lightened(0.15))
	for x in range(16, 209, 16):
		g._rect(img, x - 1, 0, 2, 32, FRAME)
	g._rect(img, 16, 0, 192, 2, FRAME)
	g._rect(img, 16, 30, 192, 3, Color("6a6a70"))
	# Side and front walls: glass on a low stone wall.
	for r in [Rect2i(0, 0, 16, 160), Rect2i(208, 0, 16, 160), Rect2i(16, 144, 192, 16)]:
		_rock_fill(img, r, STONE, 5)
		_blend_rect(img, r, Color(0.7, 0.9, 1.0, 0.25))
	g._rect(img, 96, 144, 32, 16, Color("a7a39a"))
	g._rect(img, 96, 156, 32, 4, Color("e8e2c8"))
	# Raised beds (cells x 2..5 and 8..11, rows 3..7 of the room): wooden rims.
	for bx in [32, 128]:
		g._rect(img, bx - 3, 45, 70, 86, WOOD_DARK)
		g._rect(img, bx - 2, 46, 68, 84, WOOD_HI)
		g._rect(img, bx, 48, 64, 80, Color("6b4428"))
	# Potted plants and a water tank in the corners.
	for p in [Vector2(24, 38), Vector2(200, 38)]:
		g._rect(img, int(p.x) - 4, int(p.y) - 2, 8, 6, Color("b0603a"))
		g._disc(img, p.x, p.y - 6, 5, LEAF)
		g._disc(img, p.x - 1, p.y - 7, 3, LEAF.lightened(0.2))
	g._rect(img, 186, 120, 16, 20, Color("4a7aa8"))
	g._rect(img, 186, 120, 16, 3, Color("8ab8e0"))
	return img


## 192x144: plank coop with nest boxes, hay, a feed trough on the left wall.
func _coop_inside() -> Image:
	var img := _img(192, 144)
	img.fill(Color("1b1420"))
	_planks(img, Rect2i(16, 32, 160, 96), Color("a07848"), 8)
	# Straw scattered on the floor.
	for i in 260:
		var x := rng.randi_range(18, 172)
		var y := rng.randi_range(34, 125)
		g._px(img, x, y, Color("e8c860") if i % 3 else Color("c8a040"))
	_planks(img, Rect2i(16, 0, 160, 32), Color("8a3a2c"), 6)
	for x in range(16, 176, 12):
		g._rect(img, x, 0, 1, 32, Color("5a2018"))
	_planks(img, Rect2i(0, 0, 16, 144), Color("6a2a20"), 6)
	_planks(img, Rect2i(176, 0, 16, 144), Color("6a2a20"), 6)
	_planks(img, Rect2i(16, 128, 160, 16), Color("6a2a20"), 6)
	g._rect(img, 80, 128, 32, 16, Color("a07848"))
	g._rect(img, 80, 140, 32, 4, Color("e8d8b0"))
	# Nest boxes along the back wall (in front of cells x 3, 5, 7, 9).
	for i in 4:
		var x := 48 + i * 32
		g._rect(img, x - 1, 14, 18, 18, WOOD_DARK)
		g._rect(img, x, 15, 16, 16, WOOD)
		g._rect(img, x + 2, 19, 12, 10, Color("e8c860"))
		g._rect(img, x + 2, 26, 12, 3, Color("c8a040"))
	# Feed trough along the left wall (cells x 1, rows 3..5).
	g._rect(img, 17, 48, 14, 48, WOOD_DARK)
	g._rect(img, 18, 49, 12, 46, WOOD)
	g._rect(img, 20, 51, 8, 42, Color("3a2614"))
	# Hay bales in the right corner.
	for p in [Vector2i(146, 98), Vector2i(156, 108), Vector2i(144, 112)]:
		g._rect(img, p.x, p.y, 16, 12, Color("c8a040"))
		g._rect(img, p.x, p.y, 16, 2, Color("e8c860"))
		g._rect(img, p.x + 4, p.y, 1, 12, Color("8a6a20"))
		g._rect(img, p.x + 11, p.y, 1, 12, Color("8a6a20"))
	# Window on the back wall.
	g._rect(img, 18, 6, 22, 16, FRAME)
	g._rect(img, 20, 8, 18, 12, Color("9fd8ec"))
	g._rect(img, 28, 8, 1, 12, FRAME)
	return img


## Five 192x144 shop rooms side by side (TownArea.SHOP_FRAMES order: general, blacksmith,
## carpenter, ranch, diner): back wall with shelves, a counter across the middle
## (Rect 48,64 96x16) with the keeper's side behind it, the door gap at the bottom.
func _shop_insides() -> Image:
	var img := _img(960, 144)
	var themes := [
		{"floor": Color("b08a5a"), "wall": Color("d8c49a"), "goods": [Color("e8c860"), Color("c84a3a"), Color("6ab83a")]},
		{"floor": Color("6a6670"), "wall": Color("8a6a5a"), "goods": [Color("9aa4ae"), Color("c8d0d8"), Color("d87a3a")]},
		{"floor": Color("c09a62"), "wall": Color("b8a07a"), "goods": [Color("8b5a2b"), Color("b67c42"), Color("6a4a2a")]},
		{"floor": Color("a07848"), "wall": Color("c8b080"), "goods": [Color("e8c860"), Color("f4f0e6"), Color("c8a040")]},
		{"floor": Color("9a5a3a"), "wall": Color("e0c8a0"), "goods": [Color("e85a3a"), Color("f4f0e6"), Color("4e9a48")]},
	]
	for i in 5:
		var room := _img(192, 144)
		_shop_room(room, i, themes[i])
		img.blit_rect(room, Rect2i(0, 0, 192, 144), Vector2i(i * 192, 0))
	return img


func _shop_room(img: Image, kind: int, t: Dictionary) -> void:
	img.fill(Color("1b1420"))
	_planks(img, Rect2i(16, 32, 160, 96), t.floor, 8)
	_planks(img, Rect2i(16, 0, 160, 32), t.wall, 8)
	g._rect(img, 16, 30, 160, 2, t.wall.darkened(0.35))
	_planks(img, Rect2i(0, 0, 16, 144), t.wall.darkened(0.4), 8)
	_planks(img, Rect2i(176, 0, 16, 144), t.wall.darkened(0.4), 8)
	_planks(img, Rect2i(16, 128, 160, 16), t.wall.darkened(0.4), 8)
	g._rect(img, 80, 128, 32, 16, t.floor)
	g._rect(img, 80, 140, 32, 4, Color("e8d8b0"))
	# Shelves on the back wall with goods in the theme's colours.
	for sx in [24, 128]:
		g._rect(img, sx, 4, 40, 26, WOOD_DARK)
		for row in 3:
			var y := 6 + row * 8
			g._rect(img, sx + 1, y + 6, 38, 2, WOOD)
			for k in 5:
				var col: Color = t.goods[(k + row + kind) % 3]
				g._rect(img, sx + 3 + k * 7, y + 1, 5, 5, col)
				g._px(img, sx + 3 + k * 7, y + 1, col.lightened(0.3))
	# A window between the shelves.
	g._rect(img, 80, 6, 32, 18, FRAME)
	g._rect(img, 82, 8, 28, 14, Color("9fd8ec"))
	g._rect(img, 95, 8, 2, 14, FRAME)
	# Counter: wooden top, darker front; a cash box on the right half.
	g._rect(img, 48, 64, 96, 16, WOOD_DARK)
	g._rect(img, 49, 65, 94, 5, WOOD_HI)
	_planks(img, Rect2i(49, 70, 94, 9), WOOD, 3)
	g._rect(img, 116, 58, 14, 8, Color("5a3a20"))
	g._rect(img, 118, 59, 10, 3, Color("e8c860"))
	# A rug by the door and a theme prop in the front-right corner.
	g._rect(img, 72, 104, 48, 18, Color("8a3a4a"))
	g._rect(img, 74, 106, 44, 14, Color("b85a5a"))
	match kind:
		1: # blacksmith: anvil and a glowing forge
			g._rect(img, 148, 92, 20, 8, Color("4a4a52"))
			g._rect(img, 152, 100, 12, 10, Color("3a3a42"))
			g._rect(img, 24, 36, 18, 16, Color("5a4a4a"))
			g._rect(img, 27, 40, 12, 8, Color("f08a3a"))
		3: # ranch: hay bales
			for p in [Vector2i(146, 98), Vector2i(156, 108)]:
				g._rect(img, p.x, p.y, 16, 12, Color("c8a040"))
				g._rect(img, p.x, p.y, 16, 2, Color("e8c860"))
		4: # diner: a little table with stools
			g._rect(img, 140, 96, 24, 14, WOOD)
			g._rect(img, 140, 96, 24, 3, WOOD_HI)
			g._rect(img, 144, 112, 6, 6, WOOD_DARK)
			g._rect(img, 156, 112, 6, 6, WOOD_DARK)
		_: # crates
			g._rect(img, 148, 96, 18, 16, WOOD)
			g._rect(img, 148, 96, 18, 2, WOOD_HI)
			g._line(img, 148, 96, 165, 111, WOOD_DARK)


## 256x192: rough rock walls, dark floor, timber supports, daylight at the exit.
func _cave_inside() -> Image:
	var img := _img(256, 192)
	_rock_fill(img, Rect2i(0, 0, 256, 192), Color("3e3640"), 9)
	var floor_noise := FastNoiseLite.new()
	floor_noise.seed = 31
	floor_noise.frequency = 0.08
	for y in range(40, 176):
		for x in range(16, 240):
			var v := floor_noise.get_noise_2d(x, y)
			var c := Color("5a5048") if v > 0.0 else Color("524840")
			if v > 0.45:
				c = Color("6a6056")
			if rng.randf() < 0.012:
				c = Color("3a322e")
			img.set_pixel(x, y, c)
	# Back wall gets a lighter rock face and timber supports.
	_rock_fill(img, Rect2i(16, 8, 224, 32), Color("5e5462"), 13)
	for x in [40, 120, 200]:
		g._rect(img, x, 8, 6, 34, WOOD_DARK)
		g._rect(img, x + 1, 8, 4, 34, WOOD)
	g._rect(img, 16, 6, 224, 4, WOOD_DARK)
	g._rect(img, 16, 7, 224, 2, WOOD)
	# Lanterns hung on the supports (scenes/world/cave_interior.gd lights them).
	for x in [43, 123, 203]:
		g._rect(img, x - 3, 30, 6, 8, Color("23232b"))
		g._rect(img, x - 2, 31, 4, 6, Color("ffd27a"))
		g._px(img, x - 1, 33, Color("fff6d8"))
		g._rect(img, x, 26, 1, 4, Color("23232b"))
	# Exit tunnel with daylight spilling in.
	for y in range(176, 192):
		for x in range(112, 144):
			img.set_pixel(x, y, Color("5a5048").lerp(Color("e8dcb0"), (y - 176) / 16.0))
	return img


# --- town -------------------------------------------------------------------

## Order of the frames in town_shops.png (scenes/world/town_area.gd uses the same ids).
const SHOP_STYLES := [
	# [wall, roof, sign icon, kind]
	[Color("efe0bd"), Color("3c5d9c"), 3, "general"],
	[Color("8d8a92"), Color("45434f"), 17, "blacksmith"],
	[Color("9a6533"), Color("3f7a48"), 19, "carpenter"],
	[Color("b0683a"), Color("6a4030"), 24, "ranch"],
	[Color("f2d28a"), Color("b23a2e"), 29, "diner"],
]


## 400x80: five shop fronts (80x80 each), door at the bottom centre.
func _town_shops() -> Image:
	var img := _img(400, 80)
	for f in SHOP_STYLES.size():
		var shop := _img(80, 80)
		_shop_front(shop, SHOP_STYLES[f])
		img.blit_rect(shop, Rect2i(0, 0, 80, 80), Vector2i(f * 80, 0))
	return img


func _shop_front(img: Image, style: Array) -> void:
	var wall: Color = style[0]
	var roof: Color = style[1]
	var kind: String = style[3]
	match kind:
		"blacksmith":
			_rock_fill(img, Rect2i(6, 34, 68, 42), wall, 21)
		"carpenter":
			_planks(img, Rect2i(6, 34, 68, 42), wall, 5)
		"ranch":
			_planks(img, Rect2i(6, 34, 68, 42), wall, 4)
			for x in range(6, 74, 6):
				g._rect(img, x, 34, 1, 42, wall.darkened(0.25))
		_:
			g._rect(img, 6, 34, 68, 42, wall)
			for y in range(36, 76, 8):
				g._rect(img, 6, y, 68, 1, wall.darkened(0.08))
	g._rect(img, 6, 34, 2, 42, FRAME)
	g._rect(img, 72, 34, 2, 42, FRAME)
	if kind == "blacksmith":
		# Chimney with a glowing forge mouth beside the door.
		g._rect(img, 58, 0, 10, 20, STONE_DARK)
		g._rect(img, 59, 1, 8, 19, STONE)
		g._rect(img, 56, 60, 12, 10, Color("2a1a14"))
		g._rect(img, 58, 63, 8, 7, Color("ff9a30"))
		g._rect(img, 60, 65, 4, 4, Color("ffe080"))
	# Roof with rows of tiles getting wider toward the eaves.
	for y in range(6, 36):
		var half := 28 + int((y - 6) * 0.42)
		for x in range(40 - half, 40 + half):
			var row := (y - 6) / 5
			var c := roof if row % 2 == 0 else roof.darkened(0.08)
			if (y - 6) % 5 == 4 or (x + row * 4) % 9 == 0:
				c = roof.darkened(0.35)
			img.set_pixel(x, y, c)
	g._rect(img, 14, 5, 52, 2, roof.lightened(0.2))
	g._rect(img, 2, 35, 76, 2, roof.darkened(0.45))
	# Windows.
	for wx in [12, 54]:
		if kind == "blacksmith" and wx == 54:
			continue
		g._rect(img, wx, 46, 14, 12, FRAME)
		g._rect(img, wx + 2, 48, 10, 8, Color("2a3440"))
		g._rect(img, wx + 6, 48, 1, 8, FRAME)
		g._rect(img, wx + 2, 48, 3, 2, Color("6a8aa8"))
	if kind == "diner":
		# Striped awning over the windows.
		for x in range(8, 72):
			var c := Color("e8e0d0") if (x / 4) % 2 == 0 else Color("c83a2e")
			g._rect(img, x, 40, 1, 5, c)
		for x in range(8, 72, 4):
			g._px(img, x + 1, 45, Color("c83a2e"))
	# Door.
	g._rect(img, 30, 50, 20, 26, FRAME)
	g._rect(img, 32, 52, 16, 24, WOOD)
	_planks(img, Rect2i(32, 52, 16, 24), WOOD, 6)
	g._rect(img, 34, 55, 12, 7, Color("6a8aa8"))
	g._px(img, 45, 65, Color("e0b040"))
	# Sign board with the shop's emblem.
	g._rect(img, 26, 26, 28, 20, WOOD_DARK)
	g._rect(img, 27, 27, 26, 18, Color("d8b880"))
	var icon := _img(16, 16)
	if style[2] < 17:
		g._draw_item(icon, style[2])
	else:
		draw_icon(icon, style[2])
	img.blend_rect(icon, Rect2i(0, 0, 16, 16), Vector2i(32, 28))
	# Step and stone footing.
	g._rect(img, 4, 76, 72, 4, STONE_DARK)
	g._rect(img, 28, 75, 24, 3, STONE_HI)
	outline(img)


## 48x40 round stone fountain with a spout.
func _fountain() -> Image:
	var img := _img(48, 40)
	g._ellipse(img, 24, 28, 23, 11, STONE_DARK)
	g._ellipse(img, 24, 27, 21, 9.5, STONE_HI)
	g._ellipse(img, 24, 27, 17, 7, Color("3f8fc8"))
	g._ellipse(img, 22, 26, 9, 3, Color("6ab4e8"))
	g._rect(img, 21, 8, 6, 20, STONE)
	g._rect(img, 21, 8, 2, 20, STONE_HI)
	g._ellipse(img, 24, 8, 7, 3, STONE_HI)
	g._ellipse(img, 24, 7.5, 5, 2, Color("6ab4e8"))
	for p in [Vector2i(17, 12), Vector2i(31, 12), Vector2i(15, 18), Vector2i(33, 18)]:
		g._px(img, p.x, p.y, Color("cfeeff"))
	g._disc(img, 24, 3, 2, Color("cfeeff"))
	outline(img)
	return img


func _bench() -> Image:
	var img := _img(32, 16)
	g._rect(img, 2, 4, 28, 3, WOOD)
	g._rect(img, 2, 4, 28, 1, WOOD_HI)
	g._rect(img, 2, 9, 28, 3, WOOD)
	g._rect(img, 2, 9, 28, 1, WOOD_HI)
	for x in [4, 26]:
		g._rect(img, x, 7, 2, 9, Color("3a3a42"))
	outline(img)
	return img


## 32x32 tileable cobblestones for the town square.
func _cobble() -> Image:
	var img := _img(32, 32)
	img.fill(Color("7a7266"))
	for row in 4:
		var shift := 4 if row % 2 else 0
		for col in 4:
			var x := (col * 8 + shift) % 32
			var c := Color("b4aa98").lightened(rng.randf_range(-0.08, 0.08))
			for yy in range(1, 7):
				for xx in range(1, 7):
					img.set_pixel((x + xx) % 32, row * 8 + yy, c)
			img.set_pixel((x + 2) % 32, row * 8 + 2, c.lightened(0.15))
	return img


# --- festivals and winter --------------------------------------------------------

## 64x32: two poles with a sagging string of little flags between them.
func _bunting() -> Image:
	var img := _img(64, 32)
	for x in [1, 61]:
		g._rect(img, x, 4, 2, 28, WOOD_DARK)
		g._rect(img, x, 4, 1, 28, WOOD)
	var colors := [Color("e04a4a"), Color("f2c94c"), Color("4a9ae0"), Color("6ccf4a"), Color("e86a9a")]
	for x in range(3, 61):
		var t := (x - 3) / 58.0
		var y := 6 + roundi(sin(t * PI) * 7.0)
		g._px(img, x, y, Color("5a4030"))
		if (x - 3) % 6 == 2:
			var c: Color = colors[((x - 3) / 6) % colors.size()]
			for dy in 5:
				for dx in range(-2 + dy / 2, 3 - dy / 2):
					g._px(img, x + dx, y + 1 + dy, c)
	outline(img)
	return img


## Ground sprites of crafted things, 16x32 frames: chest (closed, open), torch, fence post
## (joins left/right drawn by the post itself), stone path.
func _placeables() -> Image:
	var img := _img(80, 32)
	# chest closed (0) and open (1)
	for f in 2:
		var ox := f * 16
		g._rect(img, ox + 1, 18, 14, 13, WOOD_DARK)
		g._rect(img, ox + 2, 19, 12, 11, WOOD)
		g._rect(img, ox + 2, 24, 12, 1, WOOD_DARK)
		if f == 0:
			g._rect(img, ox + 2, 19, 12, 5, WOOD_HI)
			g._rect(img, ox + 7, 22, 2, 4, Color("e8c860"))
		else:
			g._rect(img, ox + 2, 13, 12, 6, WOOD_HI)
			g._rect(img, ox + 3, 19, 10, 4, Color("3a2614"))
	# torch (2)
	g._rect(img, 32 + 7, 16, 2, 15, WOOD)
	g._rect(img, 32 + 6, 14, 4, 3, WOOD_DARK)
	g._disc(img, 32 + 8, 11, 3, Color("ff9a30"))
	g._disc(img, 32 + 8, 10.5, 1.6, Color("ffe080"))
	# fence (3)
	g._rect(img, 48 + 6, 16, 4, 15, WOOD)
	g._rect(img, 48 + 6, 16, 4, 2, WOOD_HI)
	g._rect(img, 48 + 0, 20, 16, 2, WOOD_HI)
	g._rect(img, 48 + 0, 26, 16, 2, WOOD_HI)
	outline(img, Rect2i(0, 0, 64, 32))
	# stone path (4): flat stones filling the tile's lower half
	for p in [Vector3(68, 20, 3.5), Vector3(75, 22, 3.2), Vector3(70, 27, 3.5), Vector3(76, 28, 2.8)]:
		g._ellipse(img, p.x, p.y, p.z, p.z * 0.8, Color("a8a4a0"))
		g._px(img, int(p.x) - 1, int(p.y) - 1, Color("c8c4c0"))
	return img


## 12x20 red paper lantern hanging from a short string (Mid-Autumn riddles).
func _lantern() -> Image:
	var img := _img(12, 20)
	g._rect(img, 6, 0, 1, 5, Color("5a4030"))
	g._ellipse(img, 6, 11, 5, 5.5, Color("d83a2a"))
	g._ellipse(img, 5, 10, 2.5, 3.5, Color("f06a4a"))
	g._rect(img, 3, 5, 7, 1, Color("e8b83a"))
	g._rect(img, 3, 16, 7, 1, Color("e8b83a"))
	g._rect(img, 6, 17, 1, 3, Color("e8b83a"))
	outline(img)
	return img


## 10x6 green caterpillar (Đoan Ngọ bug hunt).
func _bug() -> Image:
	var img := _img(10, 6)
	for i in 4:
		g._disc(img, 2 + i * 2, 3, 1.8, Color("6ab83a") if i % 2 == 0 else Color("4e9a2a"))
	g._px(img, 8, 2, Color.BLACK)
	g._px(img, 9, 1, Color("3a2a1a"))
	outline(img)
	return img


## 32x24 game stall: a table with a red cloth and the six-picture board.
func _stall() -> Image:
	var img := _img(32, 24)
	g._rect(img, 2, 10, 28, 10, Color("c83a2a"))
	g._rect(img, 2, 10, 28, 2, Color("e85a4a"))
	g._rect(img, 3, 20, 2, 4, WOOD_DARK)
	g._rect(img, 27, 20, 2, 4, WOOD_DARK)
	g._rect(img, 6, 2, 20, 9, Color("f0e0b0"))
	var cols := [Color("e8b83a"), Color("c84a3a"), Color("3a8ac8"), Color("e07a5a"), Color("4a9a4a"), Color("8a5aa8")]
	for i in 6:
		g._disc(img, 9 + (i % 3) * 7, 4.5 + (i / 3) * 4, 1.6, cols[i])
	outline(img)
	return img


## 16x16 tileable creek ice: pale blue with white streaks and a few cracks.
func _ice() -> Image:
	var img := _img(16, 16)
	img.fill(Color("bcdcf0"))
	for i in 6:
		var y := rng.randi_range(0, 15)
		var x := rng.randi_range(0, 10)
		g._line(img, x, y, x + rng.randi_range(3, 6), y, Color("e8f4fc"))
	g._line(img, 3, 12, 7, 9, Color("94bcd8"))
	g._line(img, 7, 9, 9, 10, Color("94bcd8"))
	g._line(img, 11, 3, 13, 6, Color("94bcd8"))
	return img


# --- farm debris --------------------------------------------------------------

## 16x16 fallen branch with a forked twig.
func _twig() -> Image:
	var img := _img(16, 16)
	g._line(img, 2, 13, 13, 10, WOOD_DARK)
	g._line(img, 2, 12, 13, 9, WOOD)
	g._line(img, 3, 11, 12, 9, WOOD_HI)
	g._line(img, 8, 10, 6, 6, WOOD)
	g._line(img, 11, 9, 13, 6, WOOD)
	g._px(img, 6, 5, LEAF_DARK)
	g._px(img, 13, 5, LEAF)
	outline(img)
	return img


## 32x32 wide old stump with roots, rings on top and moss.
func _large_stump() -> Image:
	var img := _img(32, 32)
	g._ellipse(img, 16, 26, 14, 4.5, WOOD_DARK) # roots
	for rx in [3, 28]:
		g._rect(img, rx - 1, 23, 3, 5, WOOD_DARK)
	g._rect(img, 4, 12, 24, 15, WOOD)
	for x in range(5, 28, 4):
		g._rect(img, x, 13, 1, 14, WOOD_DARK)
		g._rect(img, x + 1, 14, 1, 10, WOOD_HI)
	g._ellipse(img, 16, 12, 12, 5, Color("d9a86a"))
	g._ellipse(img, 16, 12, 8.5, 3.4, Color("c4884a"))
	g._ellipse(img, 16, 12, 5, 2, Color("d9a86a"))
	g._ellipse(img, 16, 12, 2, 1, Color("a86e38"))
	g._line(img, 16, 8, 19, 15, WOOD_DARK) # crack
	for p in [Vector2i(5, 20), Vector2i(6, 19), Vector2i(7, 21), Vector2i(24, 24), Vector2i(25, 23)]:
		g._px(img, p.x, p.y, LEAF)
	shade_volume(img)
	outline(img)
	return img


# --- icons (called from generate_art.gd's _draw_item) -----------------------

func draw_icon(c: Image, idx: int) -> void:
	match idx:
		7: # axe
			g._line(c, 3, 14, 11, 4, WOOD)
			g._line(c, 4, 14, 12, 4, WOOD_HI)
			g._ellipse(c, 11, 5, 3.5, 3, Color("9aa4ae"))
			g._rect(c, 12, 2, 3, 6, Color("c8d0d8"))
		17: # pickaxe
			g._line(c, 3, 14, 11, 5, WOOD)
			g._line(c, 4, 14, 12, 5, WOOD_HI)
			g._line(c, 5, 3, 10, 4, Color("9aa4ae"))
			g._line(c, 10, 4, 14, 9, Color("9aa4ae"))
			g._line(c, 5, 2, 10, 3, Color("c8d0d8"))
			g._line(c, 11, 3, 15, 8, Color("c8d0d8"))
		18: # scythe
			g._line(c, 4, 15, 8, 3, WOOD)
			g._line(c, 5, 15, 9, 3, WOOD_HI)
			for i in 7:
				g._px(c, 8 + i, 3 + int(i * 0.5), Color("c8d0d8"))
				g._px(c, 8 + i, 4 + int(i * 0.5), Color("9aa4ae"))
		19: # wood
			g._rect(c, 2, 6, 12, 5, WOOD)
			g._rect(c, 2, 6, 12, 1, WOOD_HI)
			g._disc(c, 13, 8.5, 2.6, Color("d8b080"))
			g._px(c, 13, 8, WOOD)
			g._rect(c, 4, 10, 10, 4, WOOD.darkened(0.1))
			g._disc(c, 13.5, 12, 2.2, Color("d8b080"))
		20: # stone
			g._ellipse(c, 8, 9.5, 6, 4.5, STONE)
			g._ellipse(c, 7, 8, 3.5, 2.2, STONE_HI)
			g._px(c, 11, 11, STONE_DARK)
		21: # fiber
			for i in 5:
				g._line(c, 4 + i * 2, 14, 6 + i, 2 + (i % 2) * 2, LEAF if i % 2 else LEAF_DARK)
			g._rect(c, 4, 9, 9, 2, Color("c8a040"))
		22: # sap
			g._ellipse(c, 8, 10, 4.5, 4.5, Color("b8742a"))
			g._ellipse(c, 8, 5.5, 2, 3, Color("b8742a"))
			g._px(c, 6, 9, Color("f0c070"))
			g._px(c, 7, 8, Color("f0c070"))
		23: # pine cone (tree seed)
			g._ellipse(c, 8, 9, 4.5, 6, Color("8a5a30"))
			for y in range(4, 15, 3):
				g._rect(c, 5, y, 7, 1, Color("5a3a1c"))
			g._rect(c, 7, 1, 2, 3, LEAF_DARK)
		24: # egg
			g._ellipse(c, 8, 9, 4.5, 5.5, Color("f6f0e2"))
			g._ellipse(c, 6.5, 7, 1.5, 2, Color.WHITE)
			g._px(c, 10, 12, Color("d8cdb6"))
		25: # copper ore
			g._ellipse(c, 8, 9.5, 6, 4.5, Color("6e6a78"))
			for p in [Vector2i(5, 9), Vector2i(9, 8), Vector2i(10, 11), Vector2i(7, 11)]:
				g._rect(c, p.x, p.y, 2, 1, Color("e08a3a"))
		26: # coal
			g._ellipse(c, 8, 9.5, 5.5, 4.5, Color("1c1a20"))
			g._px(c, 6, 8, Color("5a5868"))
			g._px(c, 9, 10, Color("5a5868"))
		30, 31, 32, 33: # seed packets: corn, melon, pumpkin, eggplant
			var col: Color = [Color("f2d04a"), Color("3f8a3a"), Color("e07a24"), Color("6a2a8a")][idx - 30]
			g._rect(c, 3, 2, 10, 12, Color("e8d9b0"))
			g._rect(c, 3, 2, 10, 2, col)
			g._disc(c, 8, 9, 3, col)
			g._px(c, 7, 8, col.lightened(0.4))
		34: # corn
			g._ellipse(c, 8, 8, 3, 6, Color("f2d04a"))
			for y in range(4, 13, 2):
				g._px(c, 7, y, Color("d8b030"))
				g._px(c, 9, y + 1, Color("d8b030"))
			g._line(c, 4, 14, 7, 6, LEAF)
			g._line(c, 12, 14, 9, 6, LEAF_DARK)
		35: # melon
			g._disc(c, 8, 9, 6, Color("3f8a3a"))
			for x in [4, 7, 10, 13]:
				g._line(c, x, 4, x - 1, 14, Color("2a5e28"))
			g._px(c, 6, 6, Color("8ad07a"))
		36: # pumpkin
			g._ellipse(c, 8, 10, 6.5, 4.5, Color("e07a24"))
			for x in [5, 8, 11]:
				g._line(c, x, 6, x, 14, Color("b85a14"))
			g._rect(c, 7, 3, 2, 3, Color("6a4a20"))
			g._px(c, 6, 8, Color("f8a858"))
		37: # eggplant
			g._ellipse(c, 8, 10, 3.5, 5, Color("6a2a8a"))
			g._ellipse(c, 8, 4.5, 3, 1.5, LEAF)
			g._px(c, 7, 9, Color("9a5aba"))
		38: # wild leek
			g._rect(c, 6, 9, 4, 6, Color("f0ece0"))
			g._line(c, 7, 9, 4, 1, LEAF)
			g._line(c, 8, 9, 9, 1, LEAF_DARK)
			g._line(c, 9, 9, 13, 2, LEAF)
			g._px(c, 8, 15, Color("c8b890"))
		39: # wild daisy
			g._line(c, 8, 9, 8, 15, LEAF_DARK)
			for a in 8:
				var v := Vector2.RIGHT.rotated(a * PI / 4.0) * 3.5
				g._disc(c, 8 + v.x, 6 + v.y, 1.5, Color("f6f2e6"))
			g._disc(c, 8, 6, 1.8, Color("f2c030"))
		40: # wild berries
			for p in [Vector2(6, 9), Vector2(10, 8), Vector2(8, 12), Vector2(11, 12)]:
				g._disc(c, p.x, p.y, 2.2, Color("4a2a6a"))
				g._px(c, int(p.x) - 1, int(p.y) - 1, Color("8a6aaa"))
			g._ellipse(c, 8, 4, 3, 1.4, LEAF)
		41: # forest mushroom
			g._rect(c, 7, 8, 3, 6, Color("efe6d0"))
			g._ellipse(c, 8, 7, 6, 3.5, Color("b8643a"))
			g._px(c, 5, 6, Color("efe6d0"))
			g._px(c, 10, 5, Color("efe6d0"))
		42: # chestnut
			g._ellipse(c, 8, 10, 5, 4.5, Color("7a4424"))
			g._ellipse(c, 8, 6.5, 3.5, 1.5, Color("c8a070"))
			g._px(c, 6, 9, Color("a8643a"))
		43: # wild yam
			g._ellipse(c, 8, 10, 6, 3.5, Color("8a5a3a"))
			g._ellipse(c, 8, 9.5, 4.5, 2, Color("a87048"))
			g._line(c, 13, 8, 15, 5, LEAF_DARK)
			g._px(c, 5, 10, Color("6a4028"))
		44: # bánh chưng: square, leaf-green, tied with bamboo strings
			g._rect(c, 2, 3, 12, 11, Color("3a7a3a"))
			g._rect(c, 3, 4, 10, 9, Color("4e9a48"))
			g._rect(c, 2, 8, 12, 1, Color("e8d8a0"))
			g._rect(c, 7, 3, 1, 11, Color("e8d8a0"))
			g._px(c, 4, 5, Color("6ab85a"))
		45: # bánh trôi: three white balls on a little plate
			g._ellipse(c, 8, 13, 6.5, 2, Color("c8d8e8"))
			for p in [Vector2(5, 10), Vector2(11, 10), Vector2(8, 7)]:
				g._disc(c, p.x, p.y, 3, Color("f4f0e6"))
				g._px(c, int(p.x) - 1, int(p.y) - 1, Color.WHITE)
			g._px(c, 8, 6, Color("b88a3a"))
		46: # rượu nếp: a clay jar
			g._ellipse(c, 8, 10, 5, 4.5, Color("a8643a"))
			g._rect(c, 6, 3, 4, 4, Color("8a4a28"))
			g._rect(c, 5, 2, 6, 2, Color("e8d8a0"))
			g._px(c, 6, 9, Color("c88a5a"))
		47: # bánh trung thu: a golden mooncake with a pattern
			g._disc(c, 8, 8.5, 6, Color("c88a3a"))
			g._disc(c, 8, 8.5, 4.5, Color("e0a850"))
			g._rect(c, 6, 8, 5, 1, Color("a86a28"))
			g._rect(c, 8, 6, 1, 5, Color("a86a28"))
			g._px(c, 5, 5, Color("f4c878"))
		48: # đèn hoa đăng: a pink paper lotus with a candle
			g._ellipse(c, 8, 12, 6.5, 2.5, Color("5aa04a"))
			for p in [Vector2(4, 9), Vector2(12, 9), Vector2(8, 8)]:
				g._ellipse(c, p.x, p.y, 2.5, 3.5, Color("f08aa8"))
			g._ellipse(c, 8, 10, 3, 2.5, Color("f8b8c8"))
			g._rect(c, 7, 4, 2, 4, Color("f4f0e6"))
			g._px(c, 7, 2, Color("ffd040"))
			g._px(c, 8, 3, Color("ff9a30"))
		49: # nón lá: a conical leaf hat
			for y in range(4, 12):
				var hw := (y - 3) * 0.85
				g._rect(c, roundi(8 - hw), y, roundi(hw * 2), 1, Color("e8d8a0") if y % 2 else Color("d8c488"))
			g._rect(c, 1, 12, 14, 1, Color("b8a068"))
			g._line(c, 5, 12, 8, 15, Color("c84a3a"))
		50: # kẹo lạc: peanut brittle bars in paper
			g._rect(c, 2, 6, 12, 7, Color("f0e8d0"))
			g._rect(c, 3, 7, 10, 5, Color("c8883a"))
			for p in [Vector2i(5, 8), Vector2i(8, 9), Vector2i(11, 8), Vector2i(6, 10)]:
				g._px(c, p.x, p.y, Color("f0d090"))
		51: # canh chua: a bowl of sour soup
			g._ellipse(c, 8, 10, 6.5, 4, Color("f4f0e6"))
			g._ellipse(c, 8, 8.5, 5.5, 2, Color("e89a3a"))
			g._px(c, 6, 8, Color("e04a3a"))
			g._px(c, 10, 8, Color("4e9a48"))
			g._px(c, 7, 4, Color(1, 1, 1, 0.6))
			g._px(c, 10, 3, Color(1, 1, 1, 0.6))
		52: # hộp gỗ khắc cá: a small carved box
			g._rect(c, 2, 5, 12, 9, WOOD)
			g._rect(c, 2, 5, 12, 3, WOOD_HI)
			g._ellipse(c, 7, 11, 3, 1.5, WOOD_DARK)
			g._px(c, 11, 11, WOOD_DARK)
		53: # bức tranh của Bé Na: a child's drawing
			g._rect(c, 2, 2, 12, 12, Color("f4f0e6"))
			g._rect(c, 2, 11, 12, 3, Color("6ab83a"))
			g._disc(c, 11, 5, 2, Color("f2c94c"))
			g._rect(c, 4, 7, 4, 4, Color("e04a4a"))
			g._px(c, 5, 6, Color("e04a4a"))
		54: # lưỡi câu đồng: a copper fish hook
			g._line(c, 9, 2, 9, 11, Color("d88a4a"))
			g._line(c, 9, 11, 6, 13, Color("d88a4a"))
			g._line(c, 6, 13, 4, 10, Color("d88a4a"))
			g._px(c, 9, 2, Color("f0b070"))
			g._px(c, 4, 9, Color("f0b070"))
		55: # sổ tay hoa cúc: a notebook with a daisy
			g._rect(c, 3, 2, 10, 12, Color("4a7ab8"))
			g._rect(c, 3, 2, 2, 12, Color("2a4a7a"))
			g._disc(c, 9, 8, 2.2, Color("f4f0e6"))
			g._px(c, 9, 8, Color("f2c94c"))
		56, 57: # pond fish: cá diếc (silver), cá trắm (olive, long)
			var col: Color = Color("b8c0b0") if idx == 56 else Color("6a7a4a")
			var long := 1.0 if idx == 57 else 0.0
			g._ellipse(c, 7, 8, 5 + long, 3 - long * 0.5, col)
			g._ellipse(c, 7, 9.5, 4 + long, 1.2, col.lightened(0.35))
			for x in range(11 + int(long), 15):
				var h := x - 10 - int(long)
				g._rect(c, x, 8 - h, 1, h * 2 + 1, col.darkened(0.15))
			g._px(c, 3 - int(long), 7, Color.BLACK)
			g._rect(c, 6, 5, 3, 1, col.darkened(0.3))
		66, 67: # iron ore (rusty specks), gold ore (gold nuggets)
			g._ellipse(c, 8, 9.5, 6, 4.5, Color("6e6a78"))
			var ore: Color = Color("b8603a") if idx == 66 else Color("f2c230")
			for p in [Vector2i(5, 9), Vector2i(9, 8), Vector2i(10, 11), Vector2i(7, 11), Vector2i(6, 7)]:
				g._rect(c, p.x, p.y, 2, 1, ore)
				g._px(c, p.x, p.y - 1, ore.lightened(0.3))
		68, 69, 70: # stream goby (small, spotted), anh vũ (red-gold, rare), bông lau (big silver catfish)
			var col: Color = [Color("8a7a5a"), Color("d0603a"), Color("c8ccd4")][idx - 68]
			var rx: float = [4.0, 5.0, 6.0][idx - 68]
			g._ellipse(c, 7, 8, rx, 3, col)
			g._ellipse(c, 7, 9.5, rx - 1, 1.2, col.lightened(0.35))
			for x in range(11, 15):
				var h := x - 10
				g._rect(c, x, 8 - h, 1, h * 2 + 1, col.darkened(0.15))
			g._px(c, 7 - int(rx) + 1, 7, Color.BLACK)
			if idx == 68:
				for p in [Vector2i(6, 7), Vector2i(9, 8), Vector2i(7, 9)]:
					g._px(c, p.x, p.y, col.darkened(0.4))
			elif idx == 69:
				g._rect(c, 5, 5, 4, 1, Color("f2c230"))
				g._ellipse(c, 6, 9, 2, 1, Color("f2c230"))
			else:
				g._line(c, 2, 9, 0, 12, col.darkened(0.4))
				g._line(c, 3, 9, 2, 13, col.darkened(0.4))
		71: # vỏ bọ cứng: a beetle shell
			g._ellipse(c, 8, 9, 5, 4, Color("3a4a2a"))
			g._ellipse(c, 7, 8, 3.5, 2.5, Color("6a8a4a"))
			g._rect(c, 8, 5, 1, 8, Color("2a3420"))
		72: # cánh dơi: a leathery wing
			for i in 3:
				g._line(c, 3, 4, 6 + i * 4, 12 - i, Color("6a4a7a"))
			g._line(c, 3, 4, 14, 6, Color("4a3a5a"))
			g._rect(c, 5, 7, 6, 3, Color("6a4a7a"))
		73: # lân tinh: a glowing vial
			g._rect(c, 6, 4, 4, 2, Color("8b5a2b"))
			g._ellipse(c, 8, 10, 4, 4, Color("d8e8f0"))
			g._ellipse(c, 8, 10.5, 3, 3, Color("8af0d8"))
			g._px(c, 7, 9, Color.WHITE)
		77: # nanh Chằn Tinh: a curved ivory fang on a red cord
			g._line(c, 3, 4, 12, 4, Color("b8402a"))
			for i in 7:
				g._rect(c, 6 + i / 3, 5 + i, 4 - i / 2, 1, Color("f0e8d0"))
			g._px(c, 9, 12, Color("c8b898"))
		79: # cung vàng: Thạch Sanh's golden bow with its string
			for i in 11:
				var a := -1.2 + i * 0.24
				g._px(c, int(4 + cos(a) * 7), int(8 + sin(a) * 6.5), Color("f2c230"))
				g._px(c, int(5 + cos(a) * 7), int(8 + sin(a) * 6.5), Color("c89a20"))
			g._line(c, 7, 2, 7, 14, Color("f4ecc0"))
			g._line(c, 3, 8, 14, 8, Color("8b5a2b"))
			g._px(c, 14, 8, Color("e8e8f0"))
		80: # bột bắp: a cloth sack of corn flour, tied at the top
			g._ellipse(c, 8, 10.5, 5.5, 4.5, P.TRIM)
			g._rect(c, 5, 4, 6, 4, P.TRIM)
			g._rect(c, 6, 5, 4, 1, P.WOOD)
			g._ellipse(c, 8, 10, 2.2, 2.6, P.PRODUCE[2])
			g._px(c, 7, 9, P.PRODUCE[2].lightened(0.3))
			g._ellipse(c, 9.5, 12.5, 3.5, 1.2, P.SAND[0])
		81, 83: # cá thu (blue, striped back) and cá mú (red-brown, spotted, bigger)
			var body: Color = P.WATER[1] if idx == 81 else P.ROOF[1]
			var big := 0.0 if idx == 81 else 0.7
			g._ellipse(c, 7, 8, 5 + big, 3 + big, body)
			g._ellipse(c, 7, 9.5, 4, 1.3, P.WATER[4] if idx == 81 else P.ROOF[3])
			for x in range(11, 15):
				var h := x - 10
				g._rect(c, x, 8 - h, 1, h * 2 + 1, body.darkened(0.15))
			if idx == 81:
				for x in [5, 7, 9]:
					g._line(c, x, 5, x + 1, 7, P.WATER[0])
			else:
				for p: Vector2i in [Vector2i(6, 7), Vector2i(9, 6), Vector2i(8, 9), Vector2i(10, 8)]:
					g._px(c, p.x, p.y, P.ROOF[0])
			g._px(c, 4, 7, P.OUTLINE)
		82: # mực: a squid, mantle up, tentacles down
			g._ellipse(c, 8, 6, 3.5, 4.5, P.SAND[2])
			g._rect(c, 5, 1, 6, 2, P.SAND[1])
			for x in [5, 7, 9, 11]:
				g._line(c, x, 10, x + (x - 8) / 2, 14, P.SAND[1])
			g._px(c, 7, 8, P.OUTLINE)
			g._px(c, 9, 8, P.OUTLINE)
			g._ellipse(c, 7, 5, 1, 2, P.TRIM)
		85: # bánh bắp: a golden corn cake with a browned top
			g._ellipse(c, 8, 10, 6.5, 4.5, P.DIRT[0])
			g._ellipse(c, 8, 9, 6, 4, P.PRODUCE[2])
			g._ellipse(c, 7, 8, 3.5, 2, P.PRODUCE[2].lightened(0.3))
			for p: Vector2i in [Vector2i(5, 9), Vector2i(9, 7), Vector2i(11, 10), Vector2i(7, 11)]:
				g._px(c, p.x, p.y, P.PRODUCE[0])
		84: # mật ong: a jar of honey with a cloth lid
			g._rect(c, 4, 6, 8, 9, P.PRODUCE[0].lightened(0.1))
			g._rect(c, 5, 7, 6, 7, P.PRODUCE[2])
			g._rect(c, 5, 7, 2, 5, P.PRODUCE[2].lightened(0.35))
			g._rect(c, 3, 3, 10, 3, P.ROOF[2])
			g._rect(c, 4, 6, 8, 1, P.WOOD_DARK)
		74, 75, 76, 78: # sword tiers: rusty, copper, iron, gold blades
			var blade: Color = {74: Color("9a6a4a"), 75: Color("e08a3a"), 76: Color("c8d0d8"), 78: Color("f2c230")}[idx]
			g._line(c, 4, 12, 13, 3, blade)
			g._line(c, 5, 12, 14, 3, blade.darkened(0.25))
			g._px(c, 13, 3, blade.lightened(0.4))
			g._line(c, 3, 9, 7, 13, Color("5a3a1a"))
			g._rect(c, 2, 13, 2, 2, Color("5a3a1a"))
		64: # scallop shell
			g._ellipse(c, 8, 8, 6, 5, Color("f0c8a8"))
			g._rect(c, 2, 9, 13, 5, Color(0, 0, 0, 0))
			g._ellipse(c, 8, 9, 6, 2, Color("f0c8a8"))
			for x in [4, 7, 10]:
				g._line(c, 8, 12, x, 4, Color("d09070"))
			g._rect(c, 6, 11, 5, 3, Color("d09070"))
		65: # river clam
			g._ellipse(c, 8, 9, 6, 4.5, Color("5a5040"))
			g._ellipse(c, 8, 8, 5, 3, Color("7a7058"))
			g._rect(c, 4, 9, 9, 1, Color("3a3428"))
		62: # quartz
			g._rect(c, 5, 5, 3, 9, Color("e8e8f8"))
			g._rect(c, 8, 3, 3, 11, Color("ffffff"))
			g._rect(c, 11, 7, 2, 7, Color("d0d0e8"))
			g._rect(c, 4, 13, 10, 2, Color("8e8a98"))
		63: # amethyst
			g._rect(c, 5, 6, 3, 8, Color("8a3ad0"))
			g._rect(c, 8, 3, 3, 11, Color("b070f0"))
			g._rect(c, 11, 7, 2, 7, Color("7030b0"))
			g._rect(c, 4, 13, 10, 2, Color("6e6a78"))
		58: # chest
			g._rect(c, 2, 4, 12, 10, WOOD)
			g._rect(c, 2, 4, 12, 4, WOOD_HI)
			g._rect(c, 2, 8, 12, 1, WOOD_DARK)
			g._rect(c, 7, 7, 2, 3, Color("e8c860"))
		59: # torch
			g._rect(c, 7, 6, 2, 9, WOOD)
			g._disc(c, 8, 4.5, 2.5, Color("ff9a30"))
			g._disc(c, 8, 4, 1.3, Color("ffe080"))
		60: # wooden fence
			g._rect(c, 2, 3, 3, 11, WOOD)
			g._rect(c, 11, 3, 3, 11, WOOD)
			g._rect(c, 2, 6, 12, 2, WOOD_HI)
			g._rect(c, 2, 10, 12, 2, WOOD_HI)
		61: # stone path
			g._ellipse(c, 5, 5, 3.5, 3, Color("a8a4a0"))
			g._ellipse(c, 11, 7, 3.5, 3, Color("989490"))
			g._ellipse(c, 7, 11.5, 4, 3, Color("b0aca8"))
		27: # ginger tea
			g._rect(c, 4, 6, 8, 8, Color("f0ece0"))
			g._rect(c, 5, 7, 6, 3, Color("c88a3a"))
			g._rect(c, 12, 8, 2, 4, Color("f0ece0"))
			g._px(c, 6, 3, Color(1, 1, 1, 0.7))
			g._px(c, 9, 2, Color(1, 1, 1, 0.7))
		28: # bread
			g._ellipse(c, 8, 10, 6.5, 4, Color("c8843a"))
			g._ellipse(c, 8, 9, 5.5, 3, Color("e0a858"))
			for x in [5, 8, 11]:
				g._line(c, x, 8, x + 1, 10, Color("a0642a"))
		29: # fish rice
			g._ellipse(c, 8, 11, 6.5, 3.5, Color("4a7ab8"))
			g._ellipse(c, 8, 8.5, 5.5, 3, Color("f6f2e6"))
			g._ellipse(c, 9, 7.5, 3, 1.4, Color("e8904a"))
			g._px(c, 5, 8, Color("5cb83a"))
