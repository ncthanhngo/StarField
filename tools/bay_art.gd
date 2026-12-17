extends RefCounted
## Vịnh Vĩnh Hy art for tools/generate_art.gd (through world_art.gd), colours from art_palette.gd:
## - bay_office.png (OFFICE_W x OFFICE_H): the harbour office (nhà điều hành cảng), a modern
##   two-storey block of white plaster and blue glass under a flat roof, a control tower with a
##   glass cab and a radar on the right, a flag on the roof, glass doors under a canopy. The
##   doors' bottom centre is the frame's bottom centre; the sign band (SIGN, blank) carries the
##   name BayArea writes on it.
## - dredge_barrier.png (16x24): one bay of the Biển Vàng site fence on Bãi Nam (choice C):
##   two orange-and-white striped posts and a chain-link panel between them.
## - dredger.png (64x40): the sand dredger moored off Bãi Nam, a rust-red barge with a crane,
##   a yellow pump house and the black pipe trailing to the left. Waterline at row 28.
## - mine_lift_industrial.png (16x32, as mine_lift.png): the company's steel cage lift in the
##   mine lobby, yellow frame, grey mesh, a red lamp on top.
## - bay_boats.png: BOAT_W x BOAT_H frames, side view, waterline at the frame's middle row, bow
##   to the left: 0 thúng chai (basket boat), 1 ghe xanh (blue fishing boat), 2 tàu cá lớn
##   (trawler), 3 tàu du lịch (tour boat with a canopy), 4 ca nô (harbour launch).

const P := preload("res://tools/art_palette.gd")
const OFFICE_W := 112
const OFFICE_H := 96
const CX := 56
const GROUND := 90 # the bottom of the walls
const BLOCK := Rect2i(8, 34, 74, 56) # the two-storey block
const TOWER := Rect2i(82, 14, 22, 76)
## The sign band across the block (frame px); BayArea.OFFICE_SIGN is the same rect from the door.
const SIGN := Rect2i(18, 56, 54, 9)
const BOAT_W := 64
const BOAT_H := 32
const WATERLINE := 20

var w # world_art.gd: outline, shade_volume, bake_shadow
var g # the generator's shape helpers


func _init(world) -> void:
	w = world
	g = world.g


func make_all() -> void:
	w._save(_office(), "bay_office.png")
	var boats := [_basket_boat(), _fishing_boat(), _trawler(), _tour_boat(), _launch()]
	var strip: Image = w._img(BOAT_W * boats.size(), BOAT_H)
	for i in boats.size():
		strip.blit_rect(boats[i], Rect2i(0, 0, BOAT_W, BOAT_H), Vector2i(i * BOAT_W, 0))
	w._save(strip, "bay_boats.png")
	w._save(_barrier(), "dredge_barrier.png")
	w._save(_dredger(), "dredger.png")
	w._save(_industrial_lift(), "mine_lift_industrial.png")


# --- the harbour office ----------------------------------------------------------------

func _office() -> Image:
	var img: Image = w._img(OFFICE_W, OFFICE_H)
	var b := BLOCK
	# flat roof seen from above: a pale slab with a parapet, a rooftop unit and the flag
	g._rect(img, b.position.x - 1, b.position.y - 10, b.size.x + 2, 10, P.STONE_HI)
	g._rect(img, b.position.x - 1, b.position.y - 10, b.size.x + 2, 2, P.PLASTER_WHITE)
	g._rect(img, b.position.x + 2, b.position.y - 7, b.size.x - 4, 6, P.STONE)
	g._rect(img, b.position.x + 8, b.position.y - 9, 12, 6, P.STONE_DARK.lightened(0.3))
	g._rect(img, b.position.x + 9, b.position.y - 8, 10, 1, P.STONE_HI)
	for x in range(b.position.x + 10, b.position.x + 19, 3):
		g._rect(img, x, b.position.y - 6, 1, 2, P.STONE_DARK)
	_flag(img, b.position.x + 30, b.position.y - 26)
	# walls: white plaster, a blue band under the parapet and between the floors
	g._rect(img, b.position.x, b.position.y, b.size.x, b.size.y, P.PLASTER_WHITE)
	g._rect(img, b.position.x, b.position.y, b.size.x, 3, P.ROOF_BLUE[2])
	g._rect(img, b.position.x, b.position.y + 3, b.size.x, 1, P.ROOF_BLUE[0])
	# upper floor: a ribbon of tall windows
	for i in 6:
		_glass(img, Rect2i(b.position.x + 4 + i * 12, b.position.y + 7, 9, 12))
	# the sign band and a canopy over the ground floor
	g._rect(img, SIGN.position.x - 1, SIGN.position.y - 1, SIGN.size.x + 2, SIGN.size.y + 2, P.ROOF_BLUE[1])
	g._rect(img, SIGN.position.x, SIGN.position.y, SIGN.size.x, SIGN.size.y, P.PLASTER_WHITE)
	g._rect(img, SIGN.position.x, SIGN.end.y - 1, SIGN.size.x, 1, P.STONE_HI)
	g._rect(img, b.position.x - 2, 66, b.size.x + 4, 3, P.ROOF_BLUE[1])
	g._rect(img, b.position.x - 2, 66, b.size.x + 4, 1, P.ROOF_BLUE[3])
	# ground floor: a glass front, the glass doors in the middle under a deeper canopy
	_glass(img, Rect2i(b.position.x + 3, 70, 30, 17))
	_glass(img, Rect2i(CX + 9, 70, b.end.x - CX - 12, 17))
	g._rect(img, CX - 11, 63, 22, 4, P.ROOF_BLUE[2])
	g._rect(img, CX - 11, 63, 22, 1, P.ROOF_BLUE[3])
	g._rect(img, CX - 8, 69, 16, GROUND - 69, P.STONE_DARK)
	g._rect(img, CX - 7, 70, 7, GROUND - 70, P.GLASS[1])
	g._rect(img, CX + 1, 70, 6, GROUND - 70, P.GLASS[1])
	g._rect(img, CX - 7, 70, 7, 3, P.GLASS[3])
	g._rect(img, CX + 1, 70, 6, 3, P.GLASS[3])
	g._rect(img, CX - 2, 78, 1, 4, P.STONE_DARK)
	g._rect(img, CX + 2, 78, 1, 4, P.STONE_DARK)
	# the control tower: a white shaft with slit windows, a glass cab and a radar on top
	var t := TOWER
	g._rect(img, t.position.x, t.position.y + 14, t.size.x, t.size.y - 14, P.PLASTER_WHITE)
	g._rect(img, t.end.x - 4, t.position.y + 14, 4, t.size.y - 14, P.STONE_HI)
	for y in range(t.position.y + 24, GROUND - 8, 9):
		_glass(img, Rect2i(t.position.x + 7, y, 8, 5))
	g._rect(img, t.position.x - 3, t.position.y + 11, t.size.x + 6, 3, P.ROOF_BLUE[1])
	_glass(img, Rect2i(t.position.x - 2, t.position.y + 3, t.size.x + 4, 8))
	for x in range(t.position.x + 3, t.end.x, 6):
		g._rect(img, x, t.position.y + 3, 1, 8, P.STONE_DARK)
	g._rect(img, t.position.x - 3, t.position.y, t.size.x + 6, 3, P.ROOF_BLUE[2])
	g._rect(img, t.position.x - 3, t.position.y, t.size.x + 6, 1, P.ROOF_BLUE[3])
	var mx := t.position.x + t.size.x / 2
	g._rect(img, mx, t.position.y - 9, 1, 9, P.STONE_DARK)
	g._rect(img, mx - 7, t.position.y - 11, 15, 2, P.STONE_HI)
	g._rect(img, mx - 7, t.position.y - 10, 15, 1, P.STONE_DARK)
	g._px(img, mx, t.position.y - 13, P.LANTERN_RED)
	g._px(img, mx, t.position.y - 12, P.STONE_DARK)
	# footing, steps and two potted palms by the doors
	g._rect(img, b.position.x - 3, GROUND, t.end.x - b.position.x + 6, 4, P.STONE_DARK)
	g._rect(img, b.position.x - 3, GROUND, t.end.x - b.position.x + 6, 1, P.STONE)
	g._rect(img, CX - 11, GROUND, 22, 3, P.STONE_HI)
	g._rect(img, CX - 12, GROUND + 3, 24, 2, P.STONE)
	for px in [CX - 17, CX + 15]:
		_potted_palm(img, px, GROUND - 1)
	w.shade_volume(img)
	w.outline(img)
	w.bake_shadow(img, Vector2i(4, 2))
	return img


## A blue-tinted pane with a lit top edge, a mullion and a glint.
func _barrier() -> Image:
	var img: Image = w._img(16, 24)
	var orange: Color = P.PRODUCE[0]
	for x in [1, 13]:
		g._rect(img, x, 4, 2, 19, P.PLASTER_WHITE)
		for y in range(4, 23, 6):
			g._rect(img, x, y, 2, 3, orange)
	g._rect(img, 3, 6, 10, 14, P.STONE_DARK.lightened(0.15))
	for y in range(6, 20, 2): # the chain link
		for x in range(3 + (y / 2) % 2, 13, 2):
			g._px(img, x, y, P.STONE)
	g._rect(img, 3, 6, 10, 1, P.STONE_HI)
	g._rect(img, 3, 12, 10, 1, orange)
	w.outline(img)
	w.bake_shadow(img, Vector2i(2, 1))
	return img


func _dredger() -> Image:
	var img: Image = w._img(64, 40)
	var rust: Color = P.BARN_RED.darkened(0.2)
	g._rect(img, 8, 24, 52, 8, rust)
	g._rect(img, 8, 24, 52, 1, P.BARN_RED)
	g._rect(img, 10, 30, 48, 2, P.STONE_DARK)
	g._rect(img, 34, 12, 18, 12, P.PLASTER_YELLOW) # the pump house
	g._rect(img, 36, 15, 5, 4, P.GLASS_DARK)
	g._rect(img, 44, 15, 5, 4, P.GLASS_DARK)
	g._rect(img, 34, 11, 18, 2, P.STONE_DARK)
	g._rect(img, 48, 4, 2, 8, P.STONE_DARK) # the exhaust
	g._line(img, 18, 24, 30, 4, P.PLASTER_YELLOW) # the crane
	g._line(img, 19, 24, 31, 4, P.PLASTER_YELLOW)
	g._line(img, 30, 4, 12, 18, P.STONE_DARK)
	g._rect(img, 0, 26, 10, 3, P.OUTLINE) # the pipe into the water
	g._rect(img, 0, 27, 10, 1, P.STONE_DARK)
	w.outline(img)
	return img


func _industrial_lift() -> Image:
	var img: Image = w._img(16, 32)
	var yellow: Color = P.PLASTER_YELLOW
	g._rect(img, 1, 4, 14, 27, P.STONE_DARK)
	for y in range(6, 30, 2):
		for x in range(3 + (y / 2) % 2, 14, 2):
			g._px(img, x, y, P.STONE)
	for x in [1, 14]:
		g._rect(img, x, 4, 1, 27, yellow)
	g._rect(img, 1, 4, 14, 2, yellow)
	g._rect(img, 1, 17, 14, 1, yellow)
	g._rect(img, 1, 30, 14, 1, yellow)
	g._rect(img, 6, 0, 4, 4, P.STONE_DARK)
	g._rect(img, 7, 1, 2, 2, P.LANTERN_RED)
	w.outline(img)
	w.bake_shadow(img, Vector2i(2, 1))
	return img


func _glass(img: Image, r: Rect2i) -> void:
	g._rect(img, r.position.x - 1, r.position.y - 1, r.size.x + 2, r.size.y + 2, P.STONE_DARK)
	g._rect(img, r.position.x, r.position.y, r.size.x, r.size.y, P.GLASS[0])
	g._rect(img, r.position.x, r.position.y, r.size.x, maxi(2, r.size.y / 4), P.GLASS[2])
	g._line(img, r.position.x + 1, r.end.y - 2, r.position.x + mini(5, r.size.x - 1), r.position.y + 1,
		Color(P.RIM_LIGHT, 0.6))
	if r.size.x > 12:
		for x in range(r.position.x + 10, r.end.x - 2, 10):
			g._rect(img, x, r.position.y, 1, r.size.y, P.STONE_DARK)


## A flag pole on the roof with a red flag and a gold star.
func _flag(img: Image, x: int, y: int) -> void:
	g._rect(img, x, y, 1, 18, P.STONE_DARK)
	g._rect(img, x + 1, y + 1, 11, 7, P.LANTERN_RED)
	g._rect(img, x + 1, y + 1, 11, 1, P.ROOF[3])
	g._px(img, x + 6, y + 3, P.GOLD)
	g._rect(img, x + 5, y + 4, 3, 1, P.GOLD)
	g._px(img, x + 5, y + 5, P.GOLD)
	g._px(img, x + 7, y + 5, P.GOLD)


func _potted_palm(img: Image, x: int, foot: int) -> void:
	g._rect(img, x - 3, foot - 5, 7, 5, P.ROOF_CLAY[2])
	g._rect(img, x - 3, foot - 5, 7, 1, P.ROOF_CLAY[3])
	for d in [[-6, -3], [-4, -6], [0, -8], [4, -6], [6, -3]]:
		g._line(img, x, foot - 6, x + d[0], foot - 6 + d[1], P.LEAF_DARK)
		g._px(img, x + d[0], foot - 6 + d[1], P.LEAF)


# --- the boats -------------------------------------------------------------------------

## A hull from x0 to x1 (bow at x0, raised), deck at `deck`, keel at the waterline + `draft`:
## `top` the topside colour, `stripe` a band under the gunwale, bottom paint below the waterline.
func _hull(img: Image, x0: int, x1: int, deck: int, draft: int, top: Color, stripe: Color, bottom: Color) -> void:
	for x in range(x0, x1):
		var t := float(x - x0) / float(x1 - x0)
		var lift := int(pow(1.0 - t, 2.0) * 5.0) # the bow sweeps up
		var nose := int(pow(1.0 - t, 3.0) * 7.0) # and the keel rises to meet it
		var y0 := deck - lift
		var y1 := WATERLINE + draft - nose
		g._rect(img, x, y0, 1, y1 - y0, top)
		g._px(img, x, y0, top.lightened(0.25))
		g._px(img, x, y0 + 2, stripe)
		if y1 > WATERLINE:
			g._rect(img, x, WATERLINE, 1, y1 - WATERLINE, bottom)
	g._rect(img, x1 - 1, deck, 1, WATERLINE + draft - deck, top.darkened(0.2)) # the transom


## The bow eye (mắt thuyền) painted near the stem.
func _eye(img: Image, x: int, y: int) -> void:
	g._rect(img, x, y, 4, 3, P.PLASTER_WHITE)
	g._rect(img, x + 1, y + 1, 2, 1, P.OUTLINE)


## Thúng chai: a round woven basket boat sitting low, tarred black at the rim, a paddle in it.
func _basket_boat() -> Image:
	var img: Image = w._img(BOAT_W, BOAT_H)
	g._ellipse(img, 32, WATERLINE - 1, 12, 6, P.WOOD_DARK)
	g._ellipse(img, 32, WATERLINE - 2, 11, 4.5, P.THATCH[1])
	g._ellipse(img, 32, WATERLINE - 1, 8, 3, P.THATCH[0])
	for i in 7:
		g._px(img, 23 + i * 3, WATERLINE - 4 + (i % 2), P.THATCH[3])
	g._rect(img, 21, WATERLINE + 1, 22, 2, P.OUTLINE.lightened(0.15)) # the tarred lower half
	g._line(img, 26, WATERLINE - 9, 38, WATERLINE + 1, P.WOOD)
	g._rect(img, 37, WATERLINE, 3, 2, P.WOOD_HI)
	w.outline(img)
	return img


## Ghe xanh: a blue wooden fishing boat with a red stripe, a small cabin aft, nets on deck.
func _fishing_boat() -> Image:
	var img: Image = w._img(BOAT_W, BOAT_H)
	_hull(img, 4, 60, 15, 4, P.ROOF_BLUE[2], P.ROOF[2], P.ROOF[1])
	_eye(img, 9, 12)
	g._rect(img, 42, 6, 14, 9, P.PLASTER_CREAM)
	g._rect(img, 41, 4, 16, 3, P.ROOF_BLUE[1])
	g._rect(img, 41, 4, 16, 1, P.ROOF_BLUE[3])
	g._rect(img, 45, 8, 4, 3, P.GLASS[1])
	g._rect(img, 51, 8, 3, 3, P.GLASS[1])
	g._ellipse(img, 28, 13, 7, 2.5, P.ROOF_GREEN[2]) # a heap of nets
	g._rect(img, 23, 12, 2, 1, P.GOLD)
	g._rect(img, 31, 11, 2, 1, P.GOLD)
	g._rect(img, 18, 3, 1, 12, P.WOOD_DARK) # a short mast with a pennant
	g._rect(img, 19, 3, 5, 2, P.LANTERN_RED)
	w.outline(img)
	return img


## Tàu cá lớn: a big trawler, dark red bottom and blue topsides, a white wheelhouse, a mast
## with lamps and the outrigger booms folded up.
func _trawler() -> Image:
	var img: Image = w._img(BOAT_W, BOAT_H)
	_hull(img, 1, 63, 14, 6, P.ROOF_BLUE[1], P.PLASTER_WHITE, P.ROOF[1])
	_eye(img, 6, 11)
	g._rect(img, 38, 3, 18, 11, P.PLASTER_WHITE)
	g._rect(img, 37, 1, 20, 3, P.ROOF[2])
	g._rect(img, 37, 1, 20, 1, P.ROOF[3])
	for x in [40, 46, 51]:
		g._rect(img, x, 6, 4, 3, P.GLASS[1])
	g._rect(img, 24, 0, 1, 14, P.STONE_DARK)
	g._line(img, 24, 1, 10, 12, P.STONE_DARK)
	g._line(img, 24, 1, 34, 12, P.STONE_DARK)
	for y in [3, 6, 9]:
		g._px(img, 23, y, P.GOLD)
		g._px(img, 25, y, P.GOLD)
	g._rect(img, 12, 11, 6, 3, P.ROOF_CLAY[2]) # fish crates on deck
	g._rect(img, 28, 11, 6, 3, P.ROOF_CLAY[2])
	w.outline(img)
	return img


## Tàu du lịch: a white tour boat with a blue band, rows of seats under a striped canopy on posts.
func _tour_boat() -> Image:
	var img: Image = w._img(BOAT_W, BOAT_H)
	_hull(img, 3, 61, 16, 4, P.PLASTER_WHITE, P.ROOF_BLUE[2], P.ROOF_BLUE[1])
	g._rect(img, 14, 4, 44, 3, P.ROOF_BLUE[2])
	for x in range(14, 58, 6):
		g._rect(img, x, 4, 3, 3, P.PLASTER_WHITE)
	g._rect(img, 14, 7, 44, 1, P.ROOF_BLUE[0])
	for x in [15, 35, 56]:
		g._rect(img, x, 8, 1, 8, P.STONE)
	for x in range(18, 54, 5):
		g._rect(img, x, 11, 3, 4, P.LANTERN_RED.lightened(0.1))
		g._rect(img, x, 11, 3, 1, P.ROOF[3])
	_eye(img, 8, 13)
	w.outline(img)
	return img


## Ca nô: the harbour's white launch, an orange stripe, a windscreen and a fender.
func _launch() -> Image:
	var img: Image = w._img(BOAT_W, BOAT_H)
	_hull(img, 12, 52, 15, 3, P.PLASTER_WHITE, P.PRODUCE[0], P.ROOF_BLUE[0])
	g._rect(img, 30, 9, 9, 6, P.GLASS[2])
	g._rect(img, 30, 9, 9, 1, P.GLASS[3])
	g._rect(img, 40, 11, 8, 4, P.STONE_HI)
	g._rect(img, 44, 6, 1, 5, P.STONE_DARK)
	g._px(img, 44, 5, P.LANTERN_RED)
	g._rect(img, 22, 16, 3, 3, P.PRODUCE[0])
	w.outline(img)
	return img
