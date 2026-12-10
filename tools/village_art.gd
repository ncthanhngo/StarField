extends RefCounted
## The village's shops and houses for tools/generate_art.gd (through world_art.gd), drawn the
## way the farmhouse is (tools/farmhouse_art.gd): shingle or thatch roofs lit on the left and
## shaded on the right, front gables with boards and trim, textured walls on a stone footing,
## framed windows with flower boxes, a door under a hood on a stone step, and each house's own
## things out front; rim light, outline and a baked shadow.
## - town_shops.png: general, blacksmith, carpenter, ranch, diner (TownArea.SHOP_FRAMES);
## - town_buildings.png: clinic, school, Ông Năm's and Cô Hạnh's houses (TownArea.BUILDINGS).
## 80x80 frames; the door's bottom centre is the frame's bottom centre (the door cell's
## corner in TownArea). Window glass sits at WINDOWS (TownArea lights them at night), the
## blacksmith's forge mouth at FORGE.

const P := preload("res://tools/art_palette.gd")
const S := 80
const CX := 40
const WALL_L := 9
const WALL_R := 71
const WALL_TOP := 40
const WALL_BOTTOM := 72
const EAVE := 42
const RIDGE := 6
const DOOR_TOP := 52
const DOOR_BOTTOM := 74
## Window glass rects (10x8) left and right of the door.
const WINDOWS: Array[Rect2i] = [Rect2i(14, 48, 10, 8), Rect2i(56, 48, 10, 8)]
const FORGE := Rect2i(57, 61, 10, 9)
## The shops' big signboard across the roof front: the shop's picture on the left, the
## lettered part (BOARD_TEXT, blank: TownArea writes the shop's name on it) on the right.
const BOARD := Rect2i(10, 23, 60, 16)
const BOARD_TEXT := Rect2i(28, 25, 40, 12)

var w # world_art.gd: outline, shade_volume, bake_shadow, _planks, _rock_fill, draw_icon
var g # the generator's shape helpers
var rng := RandomNumberGenerator.new()


func _init(world) -> void:
	w = world
	g = world.g
	rng.seed = 2207


func make_all() -> void:
	var shops := [_general(), _blacksmith(), _carpenter(), _ranch(), _diner()]
	w._save(_strip(shops), "town_shops.png")
	var homes := [_clinic(), _school(), _nam_house(), _hanh_house()]
	w._save(_strip(homes), "town_buildings.png")


func _strip(frames: Array) -> Image:
	var img: Image = w._img(S * frames.size(), S)
	for i in frames.size():
		img.blit_rect(frames[i], Rect2i(0, 0, S, S), Vector2i(i * S, 0))
	return img


# --- the shops -------------------------------------------------------------------------

## Cô Mai's general store: cream planks, blue shingles over a front gable with the sign,
## striped awnings over the windows, crates and sacks by the door.
func _general() -> Image:
	var img: Image = w._img(S, S)
	_planks_wall(img, P.PLASTER_CREAM, 4)
	_corner_posts(img, P.WOOD)
	_hip_roof(img, P.ROOF_BLUE)
	_gable(img, P.ROOF_BLUE, P.WOOD_HI)
	_footing(img)
	_windows(img, true)
	for r in WINDOWS:
		_awning(img, r.position.x - 3, r.position.y - 6, 16, P.ROOF_BLUE[2], P.TRIM)
	_door(img, P.ROOF_BLUE)
	_board(img, 3)
	_crates(img, 12, 66)
	_sack(img, 26, 69)
	return _finish(img)


## Ông Lực's forge: rough stone walls, a slate hip roof, a broad chimney, the glowing forge
## mouth on the right with the anvil and a quench barrel out front.
func _blacksmith() -> Image:
	var img: Image = w._img(S, S)
	w._rock_fill(img, Rect2i(WALL_L, WALL_TOP, WALL_R - WALL_L, WALL_BOTTOM - WALL_TOP), P.STONE, 21)
	_stone_courses(img)
	_chimney(img, 52, 0, 13, 34)
	_hip_roof(img, P.ROOF_SLATE)
	_footing(img)
	_windows(img, false, [1]) # the forge takes the right-hand wall
	# Forge mouth: dark arch, coals, glow.
	g._rect(img, FORGE.position.x - 2, FORGE.position.y - 3, FORGE.size.x + 4, FORGE.size.y + 4, P.STONE_DARK)
	g._rect(img, FORGE.position.x, FORGE.position.y, FORGE.size.x, FORGE.size.y, Color(P.WOOD_DARK, 1.0).darkened(0.5))
	g._rect(img, FORGE.position.x + 1, FORGE.position.y + 4, FORGE.size.x - 2, 5, P.ROOF[2])
	g._rect(img, FORGE.position.x + 3, FORGE.position.y + 5, FORGE.size.x - 6, 3, P.GOLD)
	_door(img, P.ROOF_SLATE)
	_board(img, 17)
	_anvil(img, 14, 68)
	_barrel(img, 69, 66)
	return _finish(img)


## Đạt's carpentry: a log cabin under a green gable, a stack of sawn boards and a saw horse.
func _carpenter() -> Image:
	var img: Image = w._img(S, S)
	_log_wall(img)
	_hip_roof(img, P.ROOF_GREEN)
	_gable(img, P.ROOF_GREEN, P.WOOD_HI)
	_footing(img)
	_windows(img, true)
	_door(img, P.ROOF_GREEN)
	_board(img, 19)
	_lumber(img, 56, 66)
	_saw_horse(img, 11, 69)
	return _finish(img)


## Bà Thào's ranch: a red board-and-batten barn front, a brown gable with a hay door, a
## cross-braced door, a hay bale and a milk can.
func _ranch() -> Image:
	var img: Image = w._img(S, S)
	_board_and_batten(img, P.BARN_RED)
	_corner_posts(img, P.TRIM)
	_hip_roof(img, P.ROOF_BROWN)
	_gable(img, P.ROOF_BROWN, P.BARN_RED.lightened(0.1))
	# Hay door in the gable instead of a round window.
	g._rect(img, CX - 6, 24, 12, 12, P.TRIM)
	g._rect(img, CX - 4, 26, 8, 8, P.WOOD_DARK)
	g._line(img, CX - 4, 26, CX + 3, 33, P.TRIM)
	_footing(img)
	_windows(img, true)
	_door(img, P.ROOF_BROWN, true)
	_board(img, 24)
	_hay(img, 58, 66)
	_milk_can(img, 15, 67)
	return _finish(img)


## Tùng's eatery: half-timbered yellow walls under a deep thatch, red lanterns at the eaves,
## a low table with stools by the door.
func _diner() -> Image:
	var img: Image = w._img(S, S)
	g._rect(img, WALL_L, WALL_TOP, WALL_R - WALL_L, WALL_BOTTOM - WALL_TOP, P.PLASTER_YELLOW)
	for y in range(WALL_TOP + 4, WALL_BOTTOM, 6):
		g._rect(img, WALL_L, y, WALL_R - WALL_L, 1, P.PLASTER_YELLOW.darkened(0.06))
	for x in [WALL_L, 28, 50, WALL_R - 3]:
		g._rect(img, x, WALL_TOP, 3, WALL_BOTTOM - WALL_TOP, P.WOOD_DARK.lightened(0.15))
	g._rect(img, WALL_L, WALL_TOP + 1, WALL_R - WALL_L, 2, P.WOOD_DARK.lightened(0.15))
	_thatch_roof(img)
	_footing(img)
	_windows(img, true)
	_door(img, P.THATCH)
	_board(img, 29)
	for x in [12, 66]:
		_lantern(img, x, EAVE)
	_table(img, 58, 68)
	return _finish(img)


# --- the third street's buildings ----------------------------------------------------

## The clinic: lime-washed walls, a green hip roof, a white sign with a green cross, potted
## herbs on the step.
func _clinic() -> Image:
	var img: Image = w._img(S, S)
	_plaster_wall(img, P.PLASTER_WHITE)
	_hip_roof(img, P.ROOF_GREEN)
	_footing(img)
	_windows(img, true)
	_door(img, P.ROOF_GREEN)
	g._rect(img, 28, 30, 24, 18, P.WOOD_DARK)
	g._rect(img, 29, 31, 22, 16, P.PLASTER_WHITE)
	g._rect(img, 38, 33, 4, 12, P.HERB_GREEN)
	g._rect(img, 34, 37, 12, 4, P.HERB_GREEN)
	for x in [13, 62]:
		_pot(img, x, 70)
	return _finish(img)


## The school: yellow walls, a clay-tile gable with a little bell turret, a book on the sign.
func _school() -> Image:
	var img: Image = w._img(S, S)
	_plaster_wall(img, P.PLASTER_YELLOW)
	_corner_posts(img, P.TRIM)
	_hip_roof(img, P.ROOF_CLAY)
	_gable(img, P.ROOF_CLAY, P.PLASTER_YELLOW.lightened(0.1))
	# Bell turret on the ridge.
	g._rect(img, CX - 5, 0, 10, 2, P.ROOF_CLAY[0])
	g._rect(img, CX - 4, 2, 8, 9, P.WOOD)
	g._rect(img, CX - 2, 4, 4, 5, P.WOOD_DARK)
	g._ellipse(img, CX, 7, 1.8, 2, P.GOLD)
	_footing(img)
	_windows(img, true)
	_door(img, P.ROOF_CLAY)
	_sign(img, 27, 21, 55)
	g._rect(img, 32, 24, 16, 10, P.TRIM)
	g._rect(img, 33, 25, 6, 8, P.ROOF_BLUE[2])
	g._rect(img, 41, 25, 6, 8, P.ROOF_BLUE[2])
	g._rect(img, 39, 24, 2, 10, P.WOOD_DARK)
	return _finish(img)


## Ông Năm's house: weathered boards under a thatch gable, a fishing net hung to dry and a
## fish basket.
func _nam_house() -> Image:
	var img: Image = w._img(S, S)
	_planks_wall(img, P.WOOD.darkened(0.12), 5)
	_corner_posts(img, P.WOOD_DARK.lightened(0.2))
	_thatch_roof(img)
	_footing(img)
	_windows(img, true)
	_door(img, P.THATCH)
	_net(img, 54, 44)
	_basket(img, 14, 68)
	return _finish(img)


## Cô Hạnh's house: pale blue plaster, a clay hip roof, a chimney, flower boxes and pots.
func _hanh_house() -> Image:
	var img: Image = w._img(S, S)
	_plaster_wall(img, P.PLASTER_BLUE)
	_chimney(img, 56, 4, 8, 26)
	_hip_roof(img, P.ROOF_CLAY)
	_footing(img)
	_windows(img, true)
	_door(img, P.ROOF_CLAY)
	for x in [12, 63]:
		_pot(img, x, 70)
	return _finish(img)


# --- walls -----------------------------------------------------------------------------

func _planks_wall(img: Image, base: Color, plank_h: int) -> void:
	w._planks(img, Rect2i(WALL_L, WALL_TOP, WALL_R - WALL_L, WALL_BOTTOM - WALL_TOP), base, plank_h)


## Logs with round ends at the corners, as on the farmhouse.
func _log_wall(img: Image) -> void:
	_planks_wall(img, P.WOOD, 5)
	for y in range(WALL_TOP + 2, WALL_BOTTOM, 5):
		for x in [WALL_L - 1, WALL_R - 4]:
			g._ellipse(img, x + 2.5, y + 0.5, 3, 2.5, P.WOOD_HI)
			g._px(img, x + 2, y, P.WOOD)
			g._px(img, x + 3, y + 1, P.WOOD_DARK)


func _plaster_wall(img: Image, base: Color) -> void:
	g._rect(img, WALL_L, WALL_TOP, WALL_R - WALL_L, WALL_BOTTOM - WALL_TOP, base)
	for i in 26: # worn patches of the wash
		var x := rng.randi_range(WALL_L + 1, WALL_R - 4)
		var y := rng.randi_range(WALL_TOP + 2, WALL_BOTTOM - 3)
		g._rect(img, x, y, rng.randi_range(2, 4), 1, base.darkened(0.07))
	g._rect(img, WALL_L, WALL_BOTTOM - 5, WALL_R - WALL_L, 5, base.darkened(0.12)) # damp skirting


func _board_and_batten(img: Image, base: Color) -> void:
	g._rect(img, WALL_L, WALL_TOP, WALL_R - WALL_L, WALL_BOTTOM - WALL_TOP, base)
	for x in range(WALL_L + 2, WALL_R, 5):
		g._rect(img, x, WALL_TOP, 1, WALL_BOTTOM - WALL_TOP, base.darkened(0.28))
		g._rect(img, x + 1, WALL_TOP, 1, WALL_BOTTOM - WALL_TOP, base.lightened(0.12))


func _stone_courses(img: Image) -> void:
	for y in range(WALL_TOP + 5, WALL_BOTTOM, 7):
		g._rect(img, WALL_L, y, WALL_R - WALL_L, 1, P.STONE_DARK.lightened(0.15))
		for x in range(WALL_L + (y / 7 % 2) * 5, WALL_R, 10):
			g._rect(img, x, y - 6, 1, 6, P.STONE_DARK.lightened(0.15))


func _corner_posts(img: Image, c: Color) -> void:
	for x in [WALL_L, WALL_R - 3]:
		g._rect(img, x, WALL_TOP, 3, WALL_BOTTOM - WALL_TOP, c)
		g._rect(img, x, WALL_TOP, 1, WALL_BOTTOM - WALL_TOP, c.lightened(0.15))


## Stones under the walls, one course out front.
func _footing(img: Image) -> void:
	g._rect(img, WALL_L - 3, WALL_BOTTOM, WALL_R - WALL_L + 6, 6, P.STONE_DARK)
	for x in range(WALL_L - 2, WALL_R + 3, 6):
		g._rect(img, x, WALL_BOTTOM + 1, 5, 2, P.STONE.lightened(rng.randf_range(-0.04, 0.1)))
		g._rect(img, x + 3, WALL_BOTTOM + 3, 5, 2, P.STONE.darkened(rng.randf_range(0.0, 0.1)))


# --- roofs -----------------------------------------------------------------------------

## A hipped roof from the ridge down past the walls: shingle rows, the left half lit, the
## right half shaded, a ridge cap and an eave board. `ramp` is dark to light.
func _hip_roof(img: Image, ramp: Array) -> void:
	for y in range(RIDGE, EAVE):
		var half := 13 + int((y - RIDGE) * 0.72)
		var row := (y - RIDGE) / 4
		for x in range(CX - half, CX + half):
			if x < 0 or x >= S:
				continue
			var lit := x < CX - (y - RIDGE) / 6
			var c: Color = ramp[2] if lit else ramp[1]
			if (y - RIDGE) % 4 == 3:
				c = ramp[0]
			elif (x + row * 3) % 7 == 0:
				c = ramp[1] if lit else ramp[0]
			elif lit and (y - RIDGE) % 4 == 0:
				c = ramp[3]
			img.set_pixel(x, y, c)
	g._rect(img, CX - 13, RIDGE - 2, 26, 3, ramp[3])
	g._rect(img, CX - 13, RIDGE + 1, 26, 1, ramp[0])
	g._rect(img, 1, EAVE - 2, S - 2, 2, ramp[0])


## Thatch: layered straw, ragged at the eave, a bound ridge.
func _thatch_roof(img: Image) -> void:
	var t: Array = P.THATCH
	for y in range(RIDGE - 1, EAVE + 2):
		var half := 12 + int((y - RIDGE) * 0.76)
		var layer := (y - RIDGE) / 5
		for x in range(CX - half, CX + half):
			if x < 0 or x >= S:
				continue
			if y >= EAVE and (x * 7 + y) % 5 < 2:
				continue # ragged straw ends
			var lit := x < CX - (y - RIDGE) / 6
			var c: Color = t[2] if lit else t[1]
			if (y - RIDGE) % 5 == 4:
				c = t[0]
			elif (x * 3 + y) % 7 == 0:
				c = t[3] if lit else t[2]
			img.set_pixel(x, y, c)
	g._rect(img, CX - 12, RIDGE - 3, 24, 4, t[0])
	for x in range(CX - 11, CX + 12, 4):
		g._rect(img, x, RIDGE - 3, 1, 4, t[3])


## A front gable over the door, like the farmhouse's: boards between trim, a round window.
func _gable(img: Image, ramp: Array, boards: Color) -> void:
	var top := 14
	for y in range(top, WALL_TOP):
		var half := int((y - top) * 0.92)
		for x in range(CX - half, CX + half):
			img.set_pixel(x, y, boards if (x - CX) % 4 != 0 else boards.darkened(0.18))
		for d in [1, 2]:
			g._px(img, CX - half - d, y, P.TRIM)
			g._px(img, CX + half + d - 1, y, P.TRIM)
		g._px(img, CX - half - 3, y, ramp[0])
		g._px(img, CX + half + 2, y, ramp[0])
	g._rect(img, CX - 26, WALL_TOP - 1, 52, 2, P.TRIM)


func _chimney(img: Image, x: int, y: int, cw: int, ch: int) -> void:
	g._rect(img, x, y, cw, ch, P.STONE_DARK)
	for yy in range(y + 1, y + ch, 4):
		for xx in range(x + 1, x + cw - 2, 4):
			g._rect(img, xx + (2 if (yy / 4) % 2 == 0 else 0), yy, 3, 3, P.STONE.lightened(rng.randf_range(-0.05, 0.1)))
	g._rect(img, x - 1, y, cw + 2, 2, P.STONE_HI)


# --- openings --------------------------------------------------------------------------

## Framed windows over flower boxes; `skip` lists window indexes left out.
func _windows(img: Image, boxes: bool, skip: Array = []) -> void:
	for i in WINDOWS.size():
		if skip.has(i):
			continue
		var r: Rect2i = WINDOWS[i]
		g._rect(img, r.position.x - 2, r.position.y - 2, r.size.x + 4, r.size.y + 4, P.TRIM)
		g._rect(img, r.position.x, r.position.y, r.size.x, r.size.y, P.GLASS_DARK)
		g._rect(img, r.position.x, r.position.y, r.size.x, 3, P.GLASS_DARK.lightened(0.15))
		g._rect(img, r.position.x + r.size.x / 2 - 1, r.position.y, 1, r.size.y, P.TRIM)
		g._line(img, r.position.x + 1, r.end.y - 2, r.position.x + 3, r.position.y + 1, Color(P.RIM_LIGHT, 0.55))
		if boxes:
			var by := r.end.y + 2
			g._rect(img, r.position.x - 3, by, r.size.x + 6, 4, P.WOOD_DARK)
			g._rect(img, r.position.x - 3, by, r.size.x + 6, 1, P.WOOD)
			var flowers := [P.ROOF[3], P.GOLD, P.TRIM, P.LANTERN_RED]
			for k in 6:
				var fx := r.position.x - 2 + k * 2 + rng.randi_range(0, 1)
				g._px(img, fx, by - 1, P.LEAF_DARK)
				g._px(img, fx + (k % 2), by - 2, flowers[(k + i) % flowers.size()])


## A door under a little hood (the roof's colours), on a stone step; `braced` adds the
## barn's white cross bracing.
func _door(img: Image, ramp: Array, braced := false) -> void:
	g._rect(img, CX - 11, DOOR_TOP - 4, 22, 3, ramp[1])
	g._rect(img, CX - 11, DOOR_TOP - 4, 22, 1, ramp[3])
	g._rect(img, CX - 9, DOOR_TOP - 1, 18, DOOR_BOTTOM - DOOR_TOP + 1, P.TRIM)
	g._rect(img, CX - 7, DOOR_TOP + 1, 14, DOOR_BOTTOM - DOOR_TOP - 1, P.WOOD_DARK.lightened(0.25))
	for py in range(DOOR_TOP + 3, DOOR_BOTTOM - 1, 5):
		g._rect(img, CX - 6, py, 5, 3, P.WOOD_DARK.lightened(0.12))
		g._rect(img, CX + 1, py, 5, 3, P.WOOD_DARK.lightened(0.12))
	g._rect(img, CX, DOOR_TOP + 1, 1, DOOR_BOTTOM - DOOR_TOP - 1, P.WOOD_DARK)
	if braced:
		g._line(img, CX - 7, DOOR_TOP + 1, CX + 6, DOOR_BOTTOM - 1, P.TRIM)
		g._line(img, CX + 6, DOOR_TOP + 1, CX - 7, DOOR_BOTTOM - 1, P.TRIM)
	g._px(img, CX + 3, DOOR_TOP + 12, P.GOLD)
	g._rect(img, CX - 11, DOOR_BOTTOM, 22, 3, P.STONE)
	g._rect(img, CX - 11, DOOR_BOTTOM, 22, 1, P.STONE_HI)
	g._rect(img, CX - 12, DOOR_BOTTOM + 3, 24, 3, P.STONE_DARK)


## A hanging sign board with the item icon `icon` (as the old shop fronts had).
## The big signboard (BOARD) on two posts' worth of brackets, the shop's picture at its left
## end and a pale lettering panel (BOARD_TEXT) for the name.
func _board(img: Image, icon: int) -> void:
	var b := BOARD
	g._rect(img, b.position.x + 6, b.end.y, 2, 3, P.WOOD_DARK) # brackets
	g._rect(img, b.end.x - 8, b.end.y, 2, 3, P.WOOD_DARK)
	g._rect(img, b.position.x, b.position.y, b.size.x, b.size.y, P.WOOD_DARK)
	g._rect(img, b.position.x + 1, b.position.y + 1, b.size.x - 2, b.size.y - 2, P.WOOD)
	g._rect(img, b.position.x + 1, b.position.y + 1, b.size.x - 2, 1, P.WOOD_HI)
	var t := BOARD_TEXT
	g._rect(img, t.position.x, t.position.y, t.size.x, t.size.y, P.SAND[3])
	g._rect(img, t.position.x, t.position.y, t.size.x, 1, P.TRIM)
	g._rect(img, t.position.x, t.end.y - 1, t.size.x, 1, P.SAND[2])
	for c in [Vector2i(b.position.x + 2, b.position.y + 2), Vector2i(b.end.x - 3, b.position.y + 2),
			Vector2i(b.position.x + 2, b.end.y - 3), Vector2i(b.end.x - 3, b.end.y - 3)]:
		g._px(img, c.x, c.y, P.GOLD) # nail heads
	g._rect(img, b.position.x + 3, b.position.y + 1, 14, 14, P.SAND[3])
	var ic: Image = w._img(16, 16)
	if icon < 17:
		g._draw_item(ic, icon)
	else:
		w.draw_icon(ic, icon)
	img.blend_rect(ic, Rect2i(0, 0, 16, 16), Vector2i(b.position.x + 2, b.position.y))


func _sign(img: Image, x: int, y: int, icon: int, sw := 26, sh := 16) -> void:
	g._rect(img, x, y, sw, sh, P.WOOD_DARK)
	g._rect(img, x + 1, y + 1, sw - 2, sh - 2, P.STONE_HI)
	g._rect(img, x + 1, y + 1, sw - 2, 1, P.TRIM)
	var ic: Image = w._img(16, 16)
	if icon < 17:
		g._draw_item(ic, icon)
	else:
		w.draw_icon(ic, icon)
	img.blend_rect(ic, Rect2i(0, 0, 16, 16), Vector2i(x + sw / 2 - 8, y + sh / 2 - 8))


func _awning(img: Image, x: int, y: int, aw: int, c: Color, c2: Color) -> void:
	for xx in range(x, x + aw):
		var col := c if ((xx - x) / 3) % 2 == 0 else c2
		g._rect(img, xx, y, 1, 4, col)
		if (xx - x) % 3 == 1:
			g._px(img, xx, y + 4, col)
	g._rect(img, x, y, aw, 1, c.darkened(0.3))


# --- things out front ------------------------------------------------------------------

func _crates(img: Image, x: int, y: int) -> void:
	for c in [[x, y + 2, 10, 8], [x + 2, y - 5, 8, 7]]:
		g._rect(img, c[0], c[1], c[2], c[3], P.WOOD)
		g._rect(img, c[0], c[1], c[2], 1, P.WOOD_HI)
		g._line(img, c[0], c[1], c[0] + c[2] - 1, c[1] + c[3] - 1, P.WOOD_DARK)
	for i in 4:
		g._px(img, x + 3 + i * 2, y - 6, P.PRODUCE[i])


func _sack(img: Image, x: int, y: int) -> void:
	g._ellipse(img, x + 2.5, y + 4, 3, 4, P.STONE_HI)
	g._rect(img, x + 1, y, 3, 1, P.WOOD_DARK)


func _anvil(img: Image, x: int, y: int) -> void:
	g._rect(img, x + 3, y + 3, 6, 5, P.WOOD_DARK) # block
	g._rect(img, x, y, 13, 3, P.ROOF_SLATE[1])
	g._rect(img, x, y, 13, 1, P.ROOF_SLATE[3])
	g._rect(img, x - 2, y, 3, 2, P.ROOF_SLATE[1])


func _barrel(img: Image, x: int, y: int) -> void:
	g._rect(img, x, y, 8, 10, P.WOOD)
	g._rect(img, x, y, 8, 2, P.GLASS[1])
	for yy in [y + 3, y + 7]:
		g._rect(img, x, yy, 8, 1, P.STONE_DARK)


func _lumber(img: Image, x: int, y: int) -> void:
	for i in 4:
		g._rect(img, x, y + i * 3, 14 - i, 3, P.WOOD_HI if i % 2 == 0 else P.WOOD)
		g._px(img, x + 13 - i, y + i * 3 + 1, P.WOOD_DARK)


func _saw_horse(img: Image, x: int, y: int) -> void:
	g._rect(img, x, y, 14, 2, P.WOOD)
	for lx in [x + 1, x + 11]:
		g._line(img, lx, y + 2, lx - 1, y + 7, P.WOOD_DARK)
		g._line(img, lx + 1, y + 2, lx + 2, y + 7, P.WOOD_DARK)


func _hay(img: Image, x: int, y: int) -> void:
	g._rect(img, x, y, 14, 10, P.THATCH[2])
	for yy in range(y + 1, y + 10, 3):
		g._rect(img, x, yy, 14, 1, P.THATCH[1])
	g._rect(img, x + 4, y, 1, 10, P.WOOD_DARK)
	g._rect(img, x + 9, y, 1, 10, P.WOOD_DARK)


func _milk_can(img: Image, x: int, y: int) -> void:
	g._rect(img, x, y + 2, 7, 8, P.STONE_HI)
	g._rect(img, x + 1, y, 5, 2, P.STONE)
	g._rect(img, x, y + 5, 7, 1, P.STONE)


func _lantern(img: Image, x: int, y: int) -> void:
	g._rect(img, x, y, 1, 3, P.WOOD_DARK)
	g._ellipse(img, x + 0.5, y + 6, 3, 3.5, P.LANTERN_RED)
	g._rect(img, x - 1, y + 3, 3, 1, P.GOLD)
	g._rect(img, x - 1, y + 9, 3, 1, P.GOLD)
	g._px(img, x - 1, y + 5, P.ROOF[3])


func _table(img: Image, x: int, y: int) -> void:
	g._rect(img, x, y, 12, 3, P.WOOD)
	g._rect(img, x, y, 12, 1, P.WOOD_HI)
	g._rect(img, x + 1, y + 3, 1, 4, P.WOOD_DARK)
	g._rect(img, x + 10, y + 3, 1, 4, P.WOOD_DARK)
	g._rect(img, x + 4, y - 2, 4, 2, P.TRIM) # a bowl
	g._rect(img, x - 4, y + 3, 3, 4, P.WOOD_DARK) # stool


func _pot(img: Image, x: int, y: int) -> void:
	g._rect(img, x, y + 2, 6, 5, P.ROOF_CLAY[2])
	g._rect(img, x, y + 2, 6, 1, P.ROOF_CLAY[3])
	g._ellipse(img, x + 3, y, 4, 3, P.LEAF)
	g._px(img, x + 2, y - 2, P.LEAF_DARK)
	g._px(img, x + 4, y - 1, P.GOLD)


## A fishing net hung on the wall to dry, floats along its top.
func _net(img: Image, x: int, y: int) -> void:
	for yy in range(y, y + 16, 2):
		for xx in range(x + (yy / 2) % 2, x + 14, 2):
			g._px(img, xx, yy, P.STONE_HI.darkened(0.15))
	for xx in range(x, x + 14, 4):
		g._px(img, xx, y - 1, P.LANTERN_RED)


func _basket(img: Image, x: int, y: int) -> void:
	g._ellipse(img, x + 5, y + 4, 6, 4, P.THATCH[1])
	for xx in range(x, x + 11, 2):
		g._px(img, xx, y + 4, P.THATCH[0])
	g._px(img, x + 3, y + 1, P.GLASS[1])
	g._px(img, x + 6, y + 1, P.GLASS[2])


func _finish(img: Image) -> Image:
	w.shade_volume(img)
	w.outline(img)
	w.bake_shadow(img, Vector2i(4, 2))
	return img
