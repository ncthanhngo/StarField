extends RefCounted
## The farm's outbuildings, for tools/generate_art.gd (through world_art.gd). Unlike the
## farmhouse (seen square on, door to the south), they stand turned: drawn from a corner, the
## long front wall faces south and one gable end shows at the side, with the door in it.
## - coop.png: the red chicken coop, door in the east gable (FarmStructures.COOP_*);
## - barn.png: the big thatched barn, double door in the west gable (FarmStructures.BARN_*);
## - greenhouse_ruin.png: the greenhouse before it is repaired: broken panes, rotten frames,
##   creepers, the door boarded up. Same size and foot as greenhouse.png.
## Each building's foot (sprite bottom centre) and door point are listed with its function.

const P := preload("res://tools/art_palette.gd")
const FRAME := Color("4a3020")

var w # world_art.gd; w.g is the generator with the shape helpers
var g
var rng := RandomNumberGenerator.new()


func _init(world) -> void:
	w = world
	g = world.g
	rng.seed = 4407


func make_all() -> void:
	w._save(_coop(), "coop.png")
	w._save(_barn(), "barn.png")
	w._save(_greenhouse_ruin(), "greenhouse_ruin.png")


# --- a building seen from its corner -------------------------------------------------

## Draws into `img` a building whose front wall is `fw` px wide and `wh` high, standing on the
## line y = `base`; its gable end runs `sw` px back (rising half as much) on the right, or on
## the left when `left` (the image is drawn mirrored). The ridge runs along the front, `rh`
## above the eaves. `wall`/`roof`/`gable` are Callables (x, y) -> Color in unmirrored
## coordinates; `m` is the margin left of the front wall.
class Oblique:
	var img: Image
	var left := false
	var m := 6
	var fw := 64
	var sw := 32
	var wh := 32
	var rh := 24
	var base := 80

	func _init(image: Image, mirrored: bool) -> void:
		img = image
		left = mirrored

	func put(x: int, y: int, c: Color) -> void:
		var px := img.get_width() - 1 - x if left else x
		if px >= 0 and y >= 0 and px < img.get_width() and y < img.get_height() and c.a > 0.0:
			img.set_pixel(px, y, c if c.a >= 1.0 else img.get_pixel(px, y).blend(c))

	func poly(pts: PackedVector2Array, paint: Callable) -> void:
		var r := Rect2(pts[0], Vector2.ZERO)
		for p in pts:
			r = r.expand(p)
		for y in range(floori(r.position.y), ceili(r.end.y) + 1):
			for x in range(floori(r.position.x), ceili(r.end.x) + 1):
				if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), pts):
					put(x, y, paint.call(x, y))

	## Eave line of the front wall, and the corner between front and side.
	func top() -> int:
		return base - wh

	func corner_x() -> int:
		return m + fw

	## The point `t` px back along the side wall, `h` px above the ground.
	func side(t: float, h: float) -> Vector2:
		return Vector2(m + fw + t, base - t * 0.5 - h)

	func ridge_y() -> float:
		return top() - sw * 0.25 - rh

	func draw(wall: Callable, side_wall: Callable, roof: Callable, roof_back: Callable) -> void:
		var t := float(top())
		var rl := Vector2(m + sw * 0.5 - 3, ridge_y())
		var rr := Vector2(m + fw + sw * 0.5, ridge_y())
		# Back slope (seen only past the gable's peak), then the walls, then the front slope.
		poly(PackedVector2Array([rl, rr, Vector2(m + fw + sw + 2, t - sw * 0.5 + 1), Vector2(m + sw - 3, t - sw * 0.5 + 1)]), roof_back)
		poly(PackedVector2Array([Vector2(m, t), Vector2(m + fw, t), Vector2(m + fw, base), Vector2(m, base)]), wall)
		poly(PackedVector2Array([side(0, wh), side(sw * 0.5, wh + sw * 0.25 + rh), side(sw, wh), side(sw, 0), side(0, 0)]), side_wall)
		poly(PackedVector2Array([Vector2(m - 4, t + 3), Vector2(m + fw + 1, t + 3), rr, rl]), roof)

	## A rectangle on the side wall: `t0`..`t0 + tw` back, `h0`..`h0 + th` up.
	func side_rect(t0: float, tw: float, h0: float, th: float, paint: Callable) -> void:
		poly(PackedVector2Array([side(t0, h0), side(t0 + tw, h0), side(t0 + tw, h0 + th), side(t0, h0 + th)]), paint)


func _planks_paint(base: Color, plank_h: int, seam_every: int) -> Callable:
	return func(x: int, y: int) -> Color:
		var row := y / plank_h
		var c := base.darkened(0.06 * (row % 2))
		if y % plank_h == 0:
			c = base.lightened(0.12)
		elif y % plank_h == plank_h - 1:
			c = base.darkened(0.22)
		elif (x + row * 7) % seam_every == 0:
			c = base.darkened(0.3)
		return c


## Side planks follow the wall's slope (they run back, rising half a pixel per pixel).
func _side_planks_paint(bld: Oblique, base: Color, plank_h: int) -> Callable:
	return func(x: int, y: int) -> Color:
		var t := x - bld.corner_x()
		var h := bld.base - t * 0.5 - y
		var row := int(h) / plank_h
		var col := base.darkened(0.06 * (row % 2))
		if int(h) % plank_h == plank_h - 1:
			col = base.lightened(0.08)
		elif int(h) % plank_h == 0:
			col = base.darkened(0.22)
		return col


func _shingles_paint(bld: Oblique, light: Color, dark: Color, seam: Color, step: int) -> Callable:
	return func(x: int, y: int) -> Color:
		var d := bld.top() + 3 - y # rows up from the eave
		var row := d / step
		var col := light if row % 2 == 0 else dark
		if d % step == 0 or (x + row * 3) % 8 == 0:
			col = seam
		return col


func _thatch_paint(bld: Oblique) -> Callable:
	return func(x: int, y: int) -> Color:
		var d := bld.top() + 3 - y
		var layer := d / 6
		var col := Color("c8a050") if layer % 2 == 0 else Color("b89040")
		if d % 6 == 0:
			col = Color("7a5a24")
		elif (x * 3 + y) % 7 == 0:
			col = Color("e0c070")
		return col


func _flat(col: Color) -> Callable:
	return func(_x: int, _y: int) -> Color: return col


## Stone footing along the front and the side.
func _footing(bld: Oblique) -> void:
	for x in range(bld.m - 1, bld.m + bld.fw):
		for k in 4:
			var col := P.STONE_DARK if k == 0 or k == 3 else (P.STONE if (x + k) % 5 else P.STONE_DARK)
			bld.put(x, bld.base - 3 + k, col)
	for t in range(0, bld.sw + 1):
		for k in 4:
			var p := bld.side(t, 0)
			var col := P.STONE_DARK if k == 0 or k == 3 else (P.STONE.darkened(0.15) if (t + k) % 5 else P.STONE_DARK)
			bld.put(int(p.x), int(p.y) - 3 + k, col)


func _finish(img: Image) -> Image:
	w.shade_volume(img)
	w.outline(img)
	w.bake_shadow(img, Vector2i(5, 3))
	return img


## 104x76: red plank coop, shingle roof, the door in its east gable, a window and the hens'
## hatch (with a ramp) on the front. Foot (52, 76); door bottom at (+31, -13) from the foot.
func _coop() -> Image:
	var img: Image = w._img(104, 76)
	var c := Oblique.new(img, false)
	c.m = 8
	c.fw = 58
	c.sw = 30
	c.wh = 30
	c.rh = 20
	c.base = 70
	var red := Color("b0402f")
	c.draw(_planks_paint(red, 4, 6), _side_planks_paint(c, red.darkened(0.18), 4),
		_shingles_paint(c, Color("5a3a30"), Color("664436"), Color("3a241c"), 4),
		_shingles_paint(c, Color("4a2e26"), Color("54382c"), Color("2e1c16"), 4))
	# Oblique posts and the eave board.
	for y in range(c.top(), c.base):
		c.put(c.m, y, FRAME)
		c.put(c.corner_x(), y, FRAME)
	# Window on the front (lit at night by the day cycle).
	g._rect(img, c.m + 30, c.top() + 8, 14, 11, FRAME)
	g._rect(img, c.m + 32, c.top() + 10, 10, 7, Color("2a3440"))
	g._rect(img, c.m + 36, c.top() + 10, 1, 7, FRAME)
	# Hens' hatch with a little ramp, at the front's left.
	g._rect(img, c.m + 6, c.base - 14, 12, 12, FRAME)
	g._rect(img, c.m + 8, c.base - 12, 8, 10, Color("2a1a12"))
	g._rect(img, c.m + 6, c.base - 2, 12, 3, P.WOOD_HI)
	# The door in the gable: frame, planks, a cross brace, a brass latch.
	c.side_rect(8, 14, 1, 22, _flat(FRAME))
	c.side_rect(10, 10, 1, 20, _side_planks_paint(c, P.WOOD.darkened(0.1), 5))
	for k in 10:
		var p := c.side(10 + k, 2 + k * 1.8)
		c.put(int(p.x), int(p.y), FRAME)
	var latch := c.side(18, 11)
	c.put(int(latch.x), int(latch.y), Color("e0b040"))
	# A little round vent high in the gable.
	var vent := c.side(c.sw * 0.5, c.wh + 8)
	g._disc(img, int(vent.x), int(vent.y), 2.5, FRAME)
	g._disc(img, int(vent.x), int(vent.y), 1.5, Color("2a1a12"))
	_footing(c)
	return _finish(img)


## 152x100: long timber barn, thatch roof, the big double door in its west gable, a hay
## window on the front. Foot (76, 100); door bottom at (-55, -17) from the foot.
func _barn() -> Image:
	var img: Image = w._img(152, 100)
	var c := Oblique.new(img, true)
	c.m = 8
	c.fw = 96
	c.sw = 38
	c.wh = 40
	c.rh = 24
	c.base = 92
	var wall := Color("8a5a34")
	c.draw(_planks_paint(wall, 5, 8), _side_planks_paint(c, wall.darkened(0.05), 5), _thatch_paint(c),
		_thatch_paint(c))
	for y in range(c.top(), c.base):
		c.put(c.m, y, FRAME)
		c.put(c.corner_x(), y, FRAME)
		c.put(c.m + c.fw / 2, y, FRAME.lightened(0.15))
	# Hay window and two little windows on the front (mirrored with the drawing).
	for wx in [c.m + 14, c.m + 62]:
		c.poly(PackedVector2Array([Vector2(wx, c.top() + 10), Vector2(wx + 16, c.top() + 10),
			Vector2(wx + 16, c.top() + 22), Vector2(wx, c.top() + 22)]), _flat(FRAME))
		c.poly(PackedVector2Array([Vector2(wx + 2, c.top() + 12), Vector2(wx + 14, c.top() + 12),
			Vector2(wx + 14, c.top() + 20), Vector2(wx + 2, c.top() + 20)]), _flat(Color("c8a040")))
	# The double door in the gable, with diagonal braces.
	c.side_rect(6, 26, 1, 30, _flat(FRAME))
	c.side_rect(8, 11, 1, 28, _side_planks_paint(c, P.WOOD, 6))
	c.side_rect(20, 10, 1, 28, _side_planks_paint(c, P.WOOD, 6))
	for k in 11:
		var p := c.side(8 + k, 2 + k * 2.4)
		c.put(int(p.x), int(p.y), FRAME)
		var q := c.side(30 - k, 2 + k * 2.4)
		c.put(int(q.x), int(q.y), FRAME)
	var vent := c.side(c.sw * 0.5, c.wh + 10)
	c.poly(PackedVector2Array([vent + Vector2(-4, -4), vent + Vector2(4, -6), vent + Vector2(4, 2), vent + Vector2(-4, 4)]), _flat(FRAME))
	_footing(c)
	return _finish(img)


## The greenhouse as the player finds it: most panes gone or cracked, grey rotten frames,
## creepers up the walls, planks nailed over the door.
func _greenhouse_ruin() -> Image:
	var img: Image = w._greenhouse()
	var frame := Color("eeeae0")
	var hole := Color("1f2a24")
	# Whole panes (12 px wide, 10 high) knocked out, the rest dulled and grimy; white
	# frames turn to grey rotten wood.
	var broken := {}
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5 or c == P.OUTLINE or c == P.SHADOW:
				continue
			if absf(c.r - frame.r) < 0.12 and absf(c.g - frame.g) < 0.12 and absf(c.b - frame.b) < 0.12:
				img.set_pixel(x, y, Color("8a8478").darkened(0.12 * ((x + y) % 3)))
				continue
			if not (c.b > c.r + 0.1 and c.b > 0.5):
				continue
			var pane := Vector2i((x - 16) / 13, y / 10)
			if not broken.has(pane):
				broken[pane] = rng.randf() < 0.45
			if broken[pane]:
				# A jagged shard stays in the pane's top corner.
				var lx := (x - 16) % 13
				var ly := y % 10
				img.set_pixel(x, y, c.darkened(0.25) if lx + ly < 4 else hole.lerp(Color("2f3d33"), (y % 4) / 4.0))
			else:
				img.set_pixel(x, y, c.lerp(Color("7a8a80"), 0.45))
	# Creepers from the footing up.
	for i in 9:
		var x := 10 + i * 11 + rng.randi_range(-3, 3)
		var top := rng.randi_range(70, 96)
		for y in range(top, 113):
			var xx := x + int(2.0 * sin(y * 0.5 + i))
			g._px(img, xx, y, P.LEAF_DARK)
			if y % 3 == 0:
				g._px(img, xx + 1, y, P.LEAF)
				g._px(img, xx - 1, y - 1, P.LEAF)
	# Planks across the door.
	var d: Rect2i = w.GH_DOOR
	for k in 3:
		var y := d.position.y + 4 + k * 9
		g._rect(img, d.position.x - 2, y, d.size.x + 4, 3, P.WOOD.darkened(0.15))
		g._rect(img, d.position.x - 2, y, d.size.x + 4, 1, P.WOOD_HI)
		g._px(img, d.position.x - 1, y + 1, P.STONE_DARK)
		g._px(img, d.end.x, y + 1, P.STONE_DARK)
	return img
