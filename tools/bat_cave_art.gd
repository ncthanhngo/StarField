extends RefCounted
## The bat cave in the farm's headland (BatCaveInterior) for tools/generate_art.gd (through
## world_art.gd): bat_cave.png, 224x176, a low grey-rock cave: a craggy back wall with a dark
## crack in the roof where the bats roost, stalactites, a packed-earth floor with guano and
## loose stones, a dark niche in the top right (the iron box of the story waits there), the
## way out in the middle of the front. bat.png: one bat, two frames (wings up, down), 16x8 each.
## Layout numbers are mirrored in scenes/world/bat_cave_interior.gd.

const P := preload("res://tools/art_palette.gd")
const W := 224
const H := 176
const WALL := 40 # the floor starts below the back wall
const SIDE := 12
const DOOR_X := 104 # way out in the front, 16 wide
const ROOST := Rect2i(56, 6, 112, 10) # the crack in the roof
const NICHE := Rect2i(176, 18, 24, 22)

var w # world_art.gd
var g


func _init(world) -> void:
	w = world
	g = world.g


func make_all() -> void:
	w._save(_room(), "bat_cave.png")
	w._save(_bat(), "bat.png")


func _room() -> Image:
	var img: Image = w._img(W, H)
	img.fill(P.ROOM_VOID)
	var noise := FastNoiseLite.new()
	noise.seed = 31
	noise.frequency = 0.09
	# Floor: packed earth, darker toward the walls.
	for y in range(WALL - 4, H - 8):
		for x in range(SIDE, W - SIDE):
			var v := noise.get_noise_2d(x, y)
			var c: Color = P.EARTH[1].lerp(P.EARTH[2], 0.5 + v * 0.6)
			var edge := mini(mini(x - SIDE, W - SIDE - 1 - x), y - WALL + 4)
			if edge < 6:
				c = c.darkened(0.25 - edge * 0.04)
			img.set_pixel(x, y, c)
	for x in range(DOOR_X, DOOR_X + 16): # the way out
		for y in range(H - 8, H):
			img.set_pixel(x, y, P.EARTH[1])
	# Guano under the roost, a few loose stones.
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for i in 60:
		var x := rng.randi_range(ROOST.position.x, ROOST.end.x)
		var y := rng.randi_range(WALL + 2, WALL + 40)
		img.set_pixel(x, y, P.TRIM.darkened(0.35))
	for i in 9:
		var cx := rng.randi_range(SIDE + 8, W - SIDE - 8)
		var cy := rng.randi_range(WALL + 50, H - 20)
		if absi(cx - DOOR_X - 8) > 14:
			g._ellipse(img, cx, cy, 3, 2, P.HEADLAND[2])
			g._px(img, cx - 1, cy - 1, P.HEADLAND[3])
	_walls(img, noise)
	return img


## Grey rock round the room: rounded boulders packed along the walls (lit top-left, shaded
## bottom-right, outlined), the roost crack in the roof, the niche, stalactites.
func _walls(img: Image, _noise: FastNoiseLite) -> void:
	for y in H:
		for x in W:
			var inside := y >= WALL - 4 and y < H - 8 and x >= SIDE and x < W - SIDE
			var door := y >= H - 8 and x >= DOOR_X and x < DOOR_X + 16
			if not inside and not door:
				img.set_pixel(x, y, P.HEADLAND[0])
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var rows := [[4, 7], [16, 8], [29, 7]] # back wall: [centre y, radius]
	for r in rows:
		var x := SIDE - 6 + rng.randi_range(0, 6)
		while x < W:
			var rx := rng.randi_range(r[1], r[1] + 4)
			_boulder(img, x, r[0] + rng.randi_range(-2, 2), rx, r[1] - 1)
			x += rx * 2 - 3
	for side in [SIDE / 2 - 2, W - SIDE / 2 + 1]: # side walls
		var y := WALL
		while y < H:
			_boulder(img, side + rng.randi_range(-1, 1), y, 7, 9)
			y += 15
	for x0 in [0, DOOR_X + 18]: # front wall either side of the way out
		var x: int = x0 + 4
		while x < (DOOR_X - 2 if x0 == 0 else W):
			_boulder(img, x, H - 3, 9, 6)
			x += 15
	for y in range(ROOST.position.y, ROOST.end.y): # the roost: a dark crack
		for x in range(ROOST.position.x, ROOST.end.x):
			var t := absf(float(y - ROOST.get_center().y)) / (ROOST.size.y * 0.5)
			if t < 0.7 + 0.3 * sin(x * 0.4):
				img.set_pixel(x, y, P.ROOM_VOID)
	g._ellipse(img, NICHE.get_center().x, NICHE.get_center().y, NICHE.size.x / 2, NICHE.size.y / 2, P.ROOM_VOID)
	for i in 12: # stalactites from the lowest row of boulders
		var x := rng.randi_range(SIDE + 6, W - SIDE - 6)
		var n := rng.randi_range(4, 9)
		for k in n:
			var half := int((n - k) / 4.0)
			for dx in range(-half, half + 1):
				img.set_pixel(clampi(x + dx, 0, W - 1), WALL - 4 + k, P.HEADLAND[1] if dx < 0 else P.HEADLAND[2])


## One rounded rock: base tone, a lit cap toward the top-left, a shaded belly, an outline.
func _boulder(img: Image, cx: int, cy: int, rx: int, ry: int) -> void:
	for y in range(cy - ry - 1, cy + ry + 2):
		for x in range(cx - rx - 1, cx + rx + 2):
			if x < 0 or y < 0 or x >= W or y >= H:
				continue
			var dx := float(x - cx) / rx
			var dy := float(y - cy) / ry
			var d := dx * dx + dy * dy
			if d > 1.0:
				continue
			var c: Color = P.HEADLAND[2]
			if d > 0.78:
				c = P.OUTLINE
			elif dx + dy < -0.55:
				c = P.HEADLAND[3]
			elif dx + dy > 0.6:
				c = P.HEADLAND[1]
			img.set_pixel(x, y, c)


func _bat() -> Image:
	var img: Image = w._img(32, 8)
	for f in 2:
		var ox := f * 16
		g._ellipse(img, ox + 8, 4, 2, 2, P.OUTLINE)
		g._px(img, ox + 7, 3, P.ROOF[2])
		g._px(img, ox + 9, 3, P.ROOF[2])
		var wy := 1 if f == 0 else 6
		g._line(img, ox + 6, 4, ox + 2, wy, P.OUTLINE)
		g._line(img, ox + 10, 4, ox + 14, wy, P.OUTLINE)
		g._line(img, ox + 5, 4, ox + 3, wy, P.STONE_DARK)
		g._line(img, ox + 11, 4, ox + 13, wy, P.STONE_DARK)
	return img
