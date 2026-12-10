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


## 112x112 old banyan (cây đa) drawn like the LimeZu trees around it: a wide canopy of round
## leaf clusters lit from the upper left, aerial roots hanging under it (a few reach the ground
## as pillars), a thick fluted trunk with roots spreading at the foot and a red cloth round it,
## and a small stone altar with incense.
func _banyan() -> Image:
	var img: Image = w._img(112, 112)
	var g = w.g
	var bark: Array[Color] = P.TREE_BARK
	# aerial roots first, so the canopy hides where they start
	for i in 18:
		var x := rng.randi_range(8, 104)
		if x > 40 and x < 72:
			continue
		var pillar := i % 6 == 0
		var top := 54 + rng.randi_range(0, 8)
		var bottom := 104 if pillar else top + rng.randi_range(10, 34)
		var phase := rng.randf() * TAU
		for y in range(top, bottom):
			var xx := x + roundi(sin((y - top) * 0.22 + phase) * 0.8)
			img.set_pixel(xx, y, bark[1])
			if pillar:
				img.set_pixel(xx - 1, y, bark[3])
	# trunk: fluted, light on the left, spreading into roots at the foot
	for y in range(50, 106):
		var t := clampf(float(y - 82) / 24.0, 0.0, 1.0)
		var half := 10.0 + t * t * 13.0
		for x in range(int(56 - half), int(56 + half) + 1):
			var u := (x - (56.0 - half)) / (2.0 * half)
			var flute := sin(u * PI * 5.0)
			if y >= 99 and sin(u * PI * 7.0) < -0.4:
				continue # gaps between the spreading roots
			var k := 2 if u < 0.35 else (1 if u < 0.75 else 0)
			if flute < -0.6:
				k = maxi(0, k - 1)
			elif flute > 0.8 and u < 0.6:
				k = mini(3, k + 1)
			img.set_pixel(x, y, bark[k])
	for x in range(46, 67):
		var red: Color = P.ROOF[2] if x < 60 else P.ROOF[1]
		for y in range(74, 77):
			img.set_pixel(x, y, red if y > 74 else P.ROOF[3])
	g._rect(img, 52, 77, 2, 6, P.ROOF[1]) # the cloth's knot
	# canopy: rows of leaf clusters, top rows first so lower ones overlap them
	var spans := [22, 34, 42, 44, 44, 40]
	var counts := [3, 5, 6, 7, 7, 6]
	for row in spans.size():
		for i in counts[row]:
			var cx: float = 56.0 - spans[row] + 2.0 * spans[row] * (i + 0.5) / counts[row] + rng.randf_range(-3.0, 3.0)
			var cy := 12.0 + row * 9.0 + rng.randf_range(-2.0, 2.0)
			_leaf_cluster(img, cx, cy, rng.randf_range(9.0, 12.0), row * 0.12)
	w.outline(img)
	# altar: grey stone block with a red incense pot and three sticks
	g._rect(img, 72, 96, 14, 9, STONE)
	g._rect(img, 72, 96, 14, 2, STONE_HI)
	g._rect(img, 76, 92, 6, 4, Color("b03020"))
	for x in [77, 79, 81]:
		g._rect(img, x, 86, 1, 6, Color("d8a050"))
	w.outline(img, Rect2i(70, 84, 18, 24))
	return img


## One round, bumpy cluster of leaves: bright on its upper left, dark in the crease below and
## along its lower rim, with a scatter of leaf flecks; `shade` darkens clusters low in the
## canopy.
func _leaf_cluster(img: Image, cx: float, cy: float, r: float, shade: float) -> void:
	var leaf: Array[Color] = P.TREE_LEAF
	for y in range(int(cy - r - 2), int(cy + r + 2)):
		for x in range(int(cx - r - 2), int(cx + r + 2)):
			if x < 1 or y < 1 or x > img.get_width() - 2 or y > img.get_height() - 2:
				continue
			var dx := (x - cx) / r
			var dy := (y - cy) / r
			var bump := 1.0 + 0.12 * sin(atan2(dy, dx) * 7.0 + cx)
			var d := sqrt(dx * dx + dy * dy) / bump
			if d > 1.0:
				continue
			var light := -dx * 0.55 - dy * 0.85 - shade
			var k := 0
			if d > 0.86 and light < 0.3:
				k = 0
			elif light > 0.8:
				k = 5
			elif light > 0.55:
				k = 4
			elif light > 0.25:
				k = 3
			elif light > -0.1:
				k = 2
			elif light > -0.5:
				k = 1
			if k > 0 and (x * 7 + y * 13) % 11 == 0:
				k = clampi(k + (1 if light > 0.2 else -1), 1, 5) # leaf flecks
			img.set_pixel(x, y, leaf[k])
