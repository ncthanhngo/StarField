extends RefCounted
## Farm landmarks for tools/generate_art.gd (through world_art.gd): mailbox (flag down /
## up), well, and the old banyan tree (cây đa) with its little incense altar.

const P := preload("res://tools/art_palette.gd")
const WOOD := P.WOOD
const WOOD_HI := P.WOOD_HI
const WOOD_DARK := P.WOOD_DARK
const STONE := P.STONE
const STONE_HI := P.STONE_HI
const STONE_DARK := P.STONE_DARK

var w # world_art.gd (outline, _img, _save); w.g is the generator with the shape helpers
var rng := RandomNumberGenerator.new()


func _init(world) -> void:
	w = world
	rng.seed = 77


func make_all() -> void:
	w._save(_mailbox(), "mailbox.png")
	w._save(_well(), "well.png")
	w._save(_banyan(), "banyan.png")
	w._save(_ladder(), "mine_ladder.png")
	w._save(_lift(), "mine_lift.png")
	w._save(_monsters(), "monsters.png")
	w._save(_chan_tinh(), "chan_tinh.png")


## 64x32: the Chằn Tinh, a hulking cave ogre with horns, tusks and a club; two frames
## (club raised / lowered), facing right.
func _chan_tinh() -> Image:
	var img: Image = w._img(64, 32)
	var g = w.g
	var skin := Color("6a8a5a")
	for f in 2:
		var ox := f * 32
		g._rect(img, ox + 10, 25, 4, 6, skin.darkened(0.3))
		g._rect(img, ox + 18, 25, 4, 6, skin.darkened(0.3))
		g._ellipse(img, ox + 16, 19, 9, 8, skin)
		g._ellipse(img, ox + 16, 21, 6, 4, skin.lightened(0.2))
		g._rect(img, ox + 9, 22, 14, 3, Color("7a3a1a"))
		g._ellipse(img, ox + 16, 9, 6, 5, skin)
		g._line(img, ox + 11, 6, ox + 9, 1, Color("e8e0c8"))
		g._line(img, ox + 21, 6, ox + 23, 1, Color("e8e0c8"))
		g._rect(img, ox + 13, 8, 2, 2, Color("ff3020"))
		g._rect(img, ox + 18, 8, 2, 2, Color("ff3020"))
		g._px(img, ox + 13, 12, Color("f8f0d8"))
		g._px(img, ox + 19, 12, Color("f8f0d8"))
		g._rect(img, ox + 14, 12, 5, 1, Color("2a1a10"))
		# club
		if f == 0:
			g._line(img, ox + 24, 18, ox + 29, 6, Color("5a3a1a"))
			g._ellipse(img, ox + 29, 6, 2.5, 3, Color("7a5a3a"))
		else:
			g._line(img, ox + 24, 18, ox + 30, 22, Color("5a3a1a"))
			g._ellipse(img, ox + 30, 23, 3, 2.5, Color("7a5a3a"))
		w.outline(img, Rect2i(ox, 0, 32, 32))
	return img


## 96x16: two frames each of the cave beetle (bọ hang), the bat (dơi) and the will-o'-wisp
## (ma trơi), all facing right.
func _monsters() -> Image:
	var img: Image = w._img(96, 16)
	var g = w.g
	for f in 2:
		var ox := f * 16
		# beetle: dark shell, legs stepping
		g._ellipse(img, ox + 8, 10, 6, 4, Color("5a7a3a"))
		g._ellipse(img, ox + 7, 9, 4, 2.5, Color("8ab858"))
		g._rect(img, ox + 8, 6, 1, 7, Color("2a3420"))
		g._rect(img, ox + 13, 9, 2, 2, Color("2a3420"))
		g._px(img, ox + 14, 9, Color("e0f060"))
		for x in [4, 8, 11]:
			g._rect(img, ox + x + (f if x == 8 else 1 - f), 13, 1, 2, Color("1a2010"))
		w.outline(img, Rect2i(ox, 0, 16, 16))
		# bat: wings up / down
		ox = 32 + f * 16
		g._ellipse(img, ox + 8, 8, 3, 3, Color("8a6aa8"))
		var wy := 4 if f == 0 else 10
		g._line(img, ox + 5, 8, ox + 1, wy, Color("a888c8"))
		g._line(img, ox + 5, 9, ox + 2, wy + 1, Color("a888c8"))
		g._line(img, ox + 11, 8, ox + 15, wy, Color("a888c8"))
		g._line(img, ox + 11, 9, ox + 14, wy + 1, Color("a888c8"))
		g._px(img, ox + 9, 7, Color("ff5050"))
		w.outline(img, Rect2i(ox, 0, 16, 16))
		# will-o'-wisp: flickering blue-green flame with a pale core
		ox = 64 + f * 16
		g._ellipse(img, ox + 8, 9, 4.5, 4.5, Color(0.4, 0.9, 0.8, 0.55))
		g._ellipse(img, ox + 8, 8 - f, 3, 4, Color("8af0d8"))
		g._ellipse(img, ox + 8, 9, 1.8, 2, Color("f0fff8"))
		g._px(img, ox + 7 + f, 3 + f, Color("8af0d8"))
	return img


## 32x32: two 16x32 frames, flag down / flag up (a letter is waiting).
func _mailbox() -> Image:
	var img: Image = w._img(32, 32)
	var g = w.g
	for f in 2:
		var ox := f * 16
		g._rect(img, ox + 7, 18, 2, 13, WOOD)
		g._rect(img, ox + 3, 11, 10, 8, Color("3f6fb0"))
		g._rect(img, ox + 3, 11, 10, 2, Color("5f8fd0"))
		g._rect(img, ox + 4, 14, 6, 1, Color("2a4a80"))
		if f == 1:
			g._rect(img, ox + 13, 6, 1, 8, WOOD_DARK)
			g._rect(img, ox + 13, 6, 3, 3, Color("e04040"))
		else:
			g._rect(img, ox + 13, 13, 3, 1, Color("e04040"))
		w.outline(img, Rect2i(ox, 0, 16, 32))
	return img


## 32x40 stone well with a little tiled roof on two posts.
func _well() -> Image:
	var img: Image = w._img(32, 40)
	var g = w.g
	g._rect(img, 5, 6, 2, 22, WOOD)
	g._rect(img, 25, 6, 2, 22, WOOD)
	for i in 6:
		g._rect(img, 2 + i, 6 - i, 28 - i * 2, 1, Color("a0442c") if i % 2 == 0 else Color("c05a3a"))
	g._rect(img, 2, 6, 28, 2, Color("7a3020"))
	g._rect(img, 7, 12, 18, 1, WOOD_DARK)
	g._rect(img, 15, 13, 2, 6, Color("8a6a40"))
	g._rect(img, 13, 18, 6, 4, WOOD)
	g._ellipse(img, 16, 26, 13, 5, STONE_DARK)
	g._rect(img, 3, 26, 26, 11, STONE)
	g._ellipse(img, 16, 37, 13, 2.5, STONE)
	for y in [29, 33]:
		for x in range(4, 29, 6):
			g._rect(img, x + (y % 2) * 3, y, 1, 3, STONE_DARK)
	g._rect(img, 3, 26, 26, 1, STONE_HI)
	g._ellipse(img, 16, 25, 10, 3, Color("1d3a52"))
	w.shade_volume(img)
	w.outline(img)
	return img


## 16x32 mine lift: timber frame, rope, a small cage with a lever.
func _lift() -> Image:
	var img: Image = w._img(16, 32)
	var g = w.g
	g._rect(img, 1, 2, 2, 29, WOOD)
	g._rect(img, 13, 2, 2, 29, WOOD)
	g._rect(img, 1, 2, 14, 2, WOOD_HI)
	g._rect(img, 7, 4, 1, 12, Color("c8b080"))
	g._rect(img, 3, 16, 10, 12, Color("5a4a3a"))
	for x in [4, 7, 10]:
		g._rect(img, x, 16, 1, 12, STONE)
	g._rect(img, 3, 16, 10, 1, STONE_HI)
	g._rect(img, 2, 28, 12, 3, STONE_DARK)
	w.outline(img)
	return img


## 16x16 hole in the mine floor with the top of a ladder.
func _ladder() -> Image:
	var img: Image = w._img(16, 16)
	var g = w.g
	g._ellipse(img, 8, 9, 7, 5.5, Color("120e14"))
	g._rect(img, 4, 3, 2, 11, WOOD)
	g._rect(img, 10, 3, 2, 11, WOOD)
	for y in [5, 8, 11]:
		g._rect(img, 4, y, 8, 1, WOOD_HI)
	w.outline(img)
	return img


## 112x112 old banyan: wide dark canopy, hanging aerial roots, buttressed trunk with red
## prayer ribbons, a small stone altar with incense at the foot.
func _banyan() -> Image:
	var img: Image = w._img(112, 112)
	var g = w.g
	var bark := Color("6a5644")
	var bark_hi := Color("8c7660")
	# trunk + buttress roots
	g._rect(img, 46, 54, 20, 50, bark)
	g._ellipse(img, 56, 104, 22, 6, bark)
	for x in [48, 53, 59, 63]:
		g._rect(img, x, 56, 1, 46, bark_hi)
	g._rect(img, 46, 76, 20, 3, Color("c02828"))
	g._rect(img, 52, 79, 2, 6, Color("c02828"))
	# canopy: layered blobs, dark below, light on top
	var blobs := [[56, 40, 52, 30], [28, 46, 26, 18], [84, 46, 26, 18], [40, 26, 26, 20], [72, 26, 26, 20], [56, 16, 26, 16]]
	for b in blobs:
		g._ellipse(img, b[0], b[1], b[2], b[3], Color("2c5a24"))
	for b in blobs:
		g._ellipse(img, b[0], b[1] - 3, b[2] - 4, b[3] - 4, Color("3f7a30"))
	for i in 90:
		var x := rng.randi_range(8, 104)
		var y := rng.randi_range(4, 60)
		if img.get_pixel(x, y).a > 0.0:
			g._disc(img, x, y, rng.randf_range(1.5, 3.0), Color("5a9a3e") if y < 40 else Color("356a2a"))
	# aerial roots hanging from the lower canopy
	for i in 16:
		var x := rng.randi_range(12, 100)
		if x > 42 and x < 70:
			continue
		var top := 50 + rng.randi_range(0, 10)
		g._rect(img, x, top, 1, rng.randi_range(14, 40), Color("7a6650"))
	w.outline(img)
	# altar: grey stone block with a red incense pot and three sticks
	g._rect(img, 72, 96, 14, 9, STONE)
	g._rect(img, 72, 96, 14, 2, STONE_HI)
	g._rect(img, 76, 92, 6, 4, Color("b03020"))
	for x in [77, 79, 81]:
		g._rect(img, x, 86, 1, 6, Color("d8a050"))
	w.outline(img, Rect2i(70, 84, 18, 24))
	return img
