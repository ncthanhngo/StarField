extends RefCounted
## Thị trấn Long Hải art for tools/generate_art.gd (through world_art.gd): the bus stop
## (trạm xe buýt, 48x48), the same sprite at both ends of the line, and long_hai_buildings.png,
## a strip of 80x80 frames drawn with the village's helpers (tools/village_art.gd; the door's
## bottom centre is the frame's bottom centre, as in TownArea): 0 the district market, 1 the
## electronics shop, 2 the post office.

const P := preload("res://tools/art_palette.gd")

var w # world_art.gd; w.g is the generator with the shape helpers
var v # village_art.gd, for its walls, roofs, boards and props


func _init(world) -> void:
	w = world
	v = load("res://tools/village_art.gd").new(world)


func make_all() -> void:
	w._save(_bus_stop(), "bus_stop.png")
	w._save(v._strip([_market(), _dien_may(), _buu_dien()]), "long_hai_buildings.png")


## Chợ huyện: a dark open hall under a clay roof, striped awnings along the whole front,
## produce crates and sacks on both sides of the way in, a turnip on the sign.
func _market() -> Image:
	var img: Image = w._img(v.S, v.S)
	v._planks_wall(img, P.WOOD.darkened(0.35), 5)
	v._corner_posts(img, P.WOOD)
	v._hip_roof(img, P.ROOF_CLAY)
	v._footing(img)
	# the open front: a dark hall with a counter, left and right of the way in
	_rect(img, 14, 50, 52, 22, P.WOOD_DARK.darkened(0.3))
	_rect(img, 14, 62, 20, 4, P.WOOD)
	_rect(img, 14, 62, 20, 1, P.WOOD_HI)
	_rect(img, 46, 62, 20, 4, P.WOOD)
	_rect(img, 46, 62, 20, 1, P.WOOD_HI)
	for i in 4:
		_rect(img, 16 + i * 5, 59, 4, 3, P.PRODUCE[i])
		_rect(img, 48 + i * 5, 59, 4, 3, P.PRODUCE[3 - i])
	v._awning(img, 12, 44, 28, P.LANTERN_RED, P.TRIM)
	v._awning(img, 40, 44, 28, P.LANTERN_RED, P.TRIM)
	v._board(img, 8)
	v._crates(img, 9, 67)
	v._sack(img, 66, 69)
	v._sack(img, 70, 70)
	return v._finish(img)


## Điện máy: white plaster under a slate roof, two pale lit shop windows with a machine on each
## sill, a lamp (the torch) on the sign, machine crates and a barrel out front.
func _dien_may() -> Image:
	var img: Image = w._img(v.S, v.S)
	v._plaster_wall(img, P.PLASTER_WHITE)
	v._corner_posts(img, P.STONE)
	v._hip_roof(img, P.ROOF_SLATE)
	v._footing(img)
	v._windows(img, false)
	for r: Rect2i in v.WINDOWS:
		_rect(img, r.position.x, r.position.y, r.size.x, r.size.y, P.GLASS[2])
		_rect(img, r.position.x, r.position.y, r.size.x, 2, P.GLASS[3])
		_rect(img, r.position.x + r.size.x / 2, r.position.y, 1, r.size.y, P.TRIM)
		_rect(img, r.position.x + 2, r.end.y - 3, 6, 3, P.STONE_DARK)
	v._door(img, P.ROOF_SLATE)
	v._board(img, 59)
	for i in 2:
		_rect(img, 12 + i * 8, 68 - i * 3, 8, 8, P.STONE_HI)
		_rect(img, 12 + i * 8, 68 - i * 3, 8, 1, P.TRIM)
		_rect(img, 14 + i * 8, 70 - i * 3, 4, 3, P.ROOF_SLATE[1])
	v._barrel(img, 66, 66)
	return v._finish(img)


## Bưu điện: yellow plaster under a clay roof, a red letter box beside the door, a stack of
## parcels, a letter on the sign.
func _buu_dien() -> Image:
	var img: Image = w._img(v.S, v.S)
	v._plaster_wall(img, P.PLASTER_YELLOW)
	v._corner_posts(img, P.TRIM)
	v._hip_roof(img, P.ROOF_CLAY)
	v._footing(img)
	v._windows(img, true)
	v._door(img, P.ROOF_CLAY)
	v._board(img, 20)
	# the red letter box on a post
	_rect(img, 62, 64, 2, 10, P.WOOD_DARK)
	_rect(img, 58, 56, 10, 9, P.LANTERN_RED)
	_rect(img, 58, 56, 10, 2, P.ROOF[3])
	_rect(img, 60, 60, 6, 1, P.WOOD_DARK)
	# parcels
	_rect(img, 12, 68, 10, 7, P.WOOD_HI)
	_rect(img, 16, 68, 2, 7, P.TRIM)
	_rect(img, 14, 62, 8, 6, P.SAND[2])
	_rect(img, 17, 62, 2, 6, P.TRIM)
	return v._finish(img)


func _rect(img: Image, x: int, y: int, rw: int, rh: int, c: Color) -> void:
	w.g._rect(img, x, y, rw, rh, c)


## A shelter under a blue roof on two stone-grey posts, a plank bench under it, and a blue
## sign plate on a pole at the right with a white bus (no text).
func _bus_stop() -> Image:
	var img: Image = w._img(48, 48)
	var g = w.g
	# roof: a slab with a lit top edge and a ribbed face
	g._rect(img, 2, 12, 34, 7, P.ROOF_BLUE[2])
	g._rect(img, 2, 12, 34, 2, P.ROOF_BLUE[3])
	g._rect(img, 2, 17, 34, 2, P.ROOF_BLUE[1])
	for x in range(5, 35, 4):
		g._rect(img, x, 14, 1, 3, P.ROOF_BLUE[1])
	# back panel and posts
	g._rect(img, 4, 19, 30, 17, P.GLASS_DARK)
	g._rect(img, 5, 20, 28, 15, P.GLASS[0])
	g._rect(img, 5, 20, 28, 3, P.GLASS[1])
	g._rect(img, 3, 19, 3, 27, P.STONE_DARK)
	g._rect(img, 32, 19, 3, 27, P.STONE_DARK)
	g._rect(img, 3, 19, 1, 27, P.STONE)
	g._rect(img, 32, 19, 1, 27, P.STONE)
	# bench
	g._rect(img, 9, 35, 22, 3, P.WOOD_HI)
	g._rect(img, 9, 38, 22, 1, P.WOOD)
	g._rect(img, 10, 39, 2, 6, P.WOOD_DARK)
	g._rect(img, 28, 39, 2, 6, P.WOOD_DARK)
	# sign pole and plate with a white bus
	g._rect(img, 41, 18, 2, 28, P.STONE_DARK)
	g._rect(img, 37, 6, 10, 12, P.ROOF_BLUE[0])
	g._rect(img, 38, 7, 8, 10, P.ROOF_BLUE[2])
	g._rect(img, 39, 9, 6, 4, P.PLASTER_WHITE)
	g._rect(img, 39, 10, 6, 1, P.ROOF_BLUE[2])
	g._rect(img, 39, 13, 6, 1, P.STONE)
	g._px(img, 40, 14, P.STONE_DARK)
	g._px(img, 43, 14, P.STONE_DARK)
	w.shade_volume(img)
	w.outline(img)
	w.bake_shadow(img, Vector2i(4, 2))
	return img
