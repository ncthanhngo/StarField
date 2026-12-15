class_name PlayerLook
extends RefCounted
## Builds the player's sprite sheet from a look (LookDB): the LimeZu Character Generator
## layers stacked in the pack's order (body, eyes, outfit, hair, accessory), cut to the rows
## Player.build_frames uses, with a nón lá drawn over the head when the look has one. Sheets
## are cached per look.

const W := 16
const H := 32
const COLS := 24 # 6 frames x right, up, left, down
const ROWS := 3 # portrait, idle, walk
## The pack's "throw" row (both hands raised over the head, then brought down in front),
## copied in as row ROWS of the built sheet: Player's "chop" animation for digging tools.
const THROW_ROW := 12
const THROW_COLS := 56 # 14 frames x right, up, left, down
## The pack's "sleep" row (the head on a pillow, eyes shut; the bed's quilt is the body),
## copied in as row ROWS + 1: Player's "sleep" animation.
const SLEEP_ROW := 3
const SLEEP_COLS := 6
const OUTLINE := Color("3a3a50")
const STRAW := [Color("f2d890"), Color("dcb868"), Color("b88c44"), Color("8a6630")] # nón lá, light to dark
const HAT_HEIGHT := 6
## Where the front idle frame shows bare arm on every body sheet (for skin_color).
const ARM_PIXEL := Vector2i(18 * W + 1, H + 25)

static var _sheets: Dictionary = {}


## The sheet for `look` (cached).
static func sheet(look: Dictionary) -> Texture2D:
	var lk := LookDB.normalized(look)
	var key := var_to_str(lk)
	if not _sheets.has(key):
		_sheets[key] = ImageTexture.create_from_image(_build(lk))
	return _sheets[key]


## The skin colour of the look's body (drawn arms, e.g. RodPose, match the sprite with it).
static func skin_color(look: Dictionary) -> Color:
	var lk := LookDB.normalized(look)
	return _layer(LookDB.DIR + "body_%d.png" % lk.skin).get_pixelv(ARM_PIXEL)


static func _layer(path: String) -> Image:
	var src := (load(path) as Texture2D).get_image()
	src.convert(Image.FORMAT_RGBA8)
	var img := Image.create(W * THROW_COLS, H * (ROWS + 2), false, Image.FORMAT_RGBA8)
	img.blit_rect(src, Rect2i(0, 0, W * COLS, H * ROWS), Vector2i.ZERO)
	img.blit_rect(src, Rect2i(0, H * THROW_ROW, W * THROW_COLS, H), Vector2i(0, H * ROWS))
	img.blit_rect(src, Rect2i(0, H * SLEEP_ROW, W * SLEEP_COLS, H), Vector2i(0, H * (ROWS + 1)))
	return img


static func _build(look: Dictionary) -> Image:
	var paths := LookDB.layers(look)
	var img := _layer(paths[0])
	for p in paths.slice(1):
		img.blend_rect(_layer(p), Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	if look.acc == "non_la":
		for row in range(1, ROWS + 1):
			for col in (THROW_COLS if row == ROWS else COLS):
				var at := Vector2i(col * W, row * H)
				var f := img.get_region(Rect2i(at, Vector2i(W, H)))
				_hat(f)
				img.blit_rect(f, Rect2i(0, 0, W, H), at)
	return img


## A conical nón lá sitting on the top of the head, the same from every side.
static func _hat(f: Image) -> void:
	var top := -1
	for y in H:
		for x in W:
			if f.get_pixel(x, y).a > 0.5:
				top = y
				break
		if top >= 0:
			break
	if top < 0:
		return
	var left := W
	var right := -1
	for y in range(top, mini(top + 5, H)):
		for x in W:
			if f.get_pixel(x, y).a > 0.5:
				left = mini(left, x)
				right = maxi(right, x)
	var cx := (left + right + 1) / 2.0
	var apex := maxi(top - 3, 0)
	var base := apex + HAT_HEIGHT
	for y in range(apex, base + 1):
		var half := 0.5 + (y - apex) * 1.35
		for x in range(floori(cx - half) - 1, ceili(cx + half) + 1):
			if x < 0 or x >= W:
				continue
			var inside := x >= floori(cx - half) and x < ceili(cx + half)
			if not inside or y == base:
				if f.get_pixel(x, y).a < 0.5 or y == base:
					f.set_pixel(x, y, OUTLINE) # the rim and the slopes' edge
				continue
			var t := (x - (cx - half)) / (half * 2.0) # 0 left .. 1 right
			var c: Color = STRAW[clampi(int(t * 3.0 + (y - apex) * 0.12), 0, 3)]
			if y == base - 1:
				c = STRAW[3] # the band where it sits on the head
			f.set_pixel(x, y, c)
	if apex > 0:
		f.set_pixel(roundi(cx - 0.5), apex - 1, OUTLINE)
