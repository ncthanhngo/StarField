extends RefCounted
## Paints the farm's ground art from its layout (scripts/data/farm_layout.gd) into
## assets/sprites/farm_terrain.png, one picture over the whole map (grass stays clear so the
## grass tiles show through): water, sand and dirt paths with smooth, slightly ragged edges,
## rock faces under every plateau (waterfalls where a stream drops), stone stairs, earth
## banks, and ledges along plateau edges. Called by tools/world_art.gd; rerun generate_art
## after editing the layout pictures.

const P := preload("res://tools/art_palette.gd")
const DF := preload("res://tools/distance_field.gd")
const TILE := 16
const OUT := "res://assets/sprites/farm_terrain.png"
enum { CLEAR, WATER, SAND, PATH, ROCK, FALLS, STAIRS, RED }
## Zones laid out like the farm (assets/maps/<zone>_kind.png): each gets <zone>_terrain.png.
const ZONES: Array[String] = ["farm", "town", "ferry", "forest", "mountain", "bai_da", "bai_nam", "cua_lach", "hang_ong", "thac", "long_hai"]
const BANK := 6 # most px of the scalloped earth lip under grass seen across water
const SUNK := 8 # most px of the submerged bank seen through the water under the lip
const SIDE_SUNK := 5 # px of submerged stones beside a bank's east and west edges
const RIM := 4 # px of earth ledge round grass where it meets water at the sides or above
## Boulder rows in a cliff and a bank (width, height), top first; the last row repeats.
const CLIFF_ROWS: Array = [Vector2i(22, 12), Vector2i(13, 8), Vector2i(9, 6)]
const BANK_ROWS: Array = [Vector2i(13, 6), Vector2i(8, 5)]
const CLIFF_ROUND := 4 # px from a cliff end that get its edge shading

var L # the layout script (FarmLayout), loaded: --script cannot use class_name
var lay # the layout
var w: int
var h: int
var px := PackedByteArray() # class of each pixel
var img: Image
var noise := FastNoiseLite.new()
var rng := RandomNumberGenerator.new()
var bank_top := PackedInt32Array() # per water pixel under an earth bank: y of the dry pixel above
## Zones painted in the lush style (P.LUSH_*): grass painted in, foam shores, no earth banks.
const LUSH_ZONES: Array[String] = ["thac"]
var lush := false
var water: Array[Color] = P.WATER
var cliff: Array[Color] = P.CLIFF
var dirt: Array[Color] = P.DIRT
var earth: Array[Color] = P.EARTH
var grass: Array[Color] = P.GRASS


func make_all() -> void:
	for zone in ZONES:
		if zone == "farm" or ResourceLoader.exists("res://assets/maps/%s_kind.png" % zone):
			make_zone(zone)


func make_zone(zone: String) -> void:
	L = load("res://scripts/data/farm_layout.gd")
	lay = L.load_zone(zone)
	lush = zone in LUSH_ZONES
	water = P.LUSH_WATER if lush else P.WATER
	cliff = P.LUSH_CLIFF if lush else P.CLIFF
	dirt = P.LUSH_DIRT if lush else P.DIRT
	earth = P.LUSH_CLIFF if lush else P.EARTH
	grass = P.LUSH_GRASS if lush else P.GRASS
	w = lay.size.x * TILE
	h = lay.size.y * TILE
	noise.seed = 11
	noise.frequency = 0.06
	rng.seed = 5
	img = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	px.resize(w * h)
	px.fill(CLEAR) # a previous zone may have left its classes here
	_classify()
	for y in h:
		for x in w:
			match px[y * w + x]:
				ROCK, FALLS:
					pass # painted per face run below
				STAIRS:
					_stairs(x, y)
				SAND:
					if lush:
						_path(x, y) # a dirt track, not a beach
					else:
						_sand(x, y)
				PATH:
					_path(x, y)
				RED:
					_red_soil(x, y)
	if lush:
		_grass()
	_faces()
	_water()
	if not lush:
		_shore_distance() # lush shores are dirt and grass: no surf rolls in
		_rims()
	_ledges()
	_coast_tint()
	img.save_png(OUT if zone == "farm" else "res://assets/sprites/%s_terrain.png" % zone)


# --- which pixel is what ----------------------------------------------------------

## Smooth outlines: each kind's share of the four nearest cell centres (bilinear), with a
## little noise on the threshold. Rock faces are drawn the same way, so cliff lines curve,
## steps become slopes and ends round off; waterfalls and stairs keep hard cell edges.
func _classify() -> void:
	var cw: int = lay.size.x
	var ch: int = lay.size.y
	var wet := _share(func(c: Vector2i) -> bool: return lay.is_wet(c) or lay.kind(c) == L.BRIDGE)
	var sand := _share(func(c: Vector2i) -> bool: return lay.kind(c) in [L.SAND, L.WET_SAND])
	var red := _share(func(c: Vector2i) -> bool: return lay.kind(c) == L.RED_SOIL)
	var dirt := _share(func(c: Vector2i) -> bool: return lay.kind(c) in [L.PATH, L.STAIRS])
	var rock := PackedFloat32Array()
	for cy in ch:
		for cx in cw:
			var c := Vector2i(cx, cy)
			rock.append(1.0 if lay.kind(c) == L.ROCK or (lay.kind(c) == L.FACE and not lay.is_wet(lay.face_source(c))) else 0.0)
	for y in h:
		for x in w:
			var cell := Vector2i(x / TILE, y / TILE)
			var k: int = lay.kind(cell)
			var i := y * w + x
			if k == L.FACE and lay.is_wet(lay.face_source(cell)):
				px[i] = FALLS
				continue
			if k == L.STAIRS:
				px[i] = STAIRS
				continue
			var fx := (x + 0.5) / TILE - 0.5
			var fy := (y + 0.5) / TILE - 0.5
			var n := noise.get_noise_2d(x, y) * 0.18
			if not lay.is_wet(cell) and k != L.BRIDGE and _sample(rock, fx, fy, cw, ch) > 0.5 + n * 1.6:
				px[i] = ROCK
			elif _sample(wet, fx, fy, cw, ch) > 0.5 + n:
				px[i] = WATER
			elif _sample(dirt, fx, fy, cw, ch) > 0.5 + n:
				px[i] = PATH
			elif _sample(sand, fx, fy, cw, ch) > 0.5 + n:
				px[i] = SAND
			elif _sample(red, fx, fy, cw, ch) > 0.5 + n:
				px[i] = RED


## Per cell: 1.0 where `test` holds. A face counts as the ground at its foot (so water or
## sand runs right up under the cliff).
func _share(test: Callable) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for y in lay.size.y:
		for x in lay.size.x:
			var c := Vector2i(x, y)
			while lay.kind(c) == L.FACE and c.y < lay.size.y - 1:
				c.y += 1
			out.append(1.0 if test.call(c) else 0.0)
	return out


func _sample(a: PackedFloat32Array, fx: float, fy: float, cw: int, ch: int) -> float:
	var x0 := clampi(floori(fx), 0, cw - 1)
	var y0 := clampi(floori(fy), 0, ch - 1)
	var x1 := clampi(x0 + 1, 0, cw - 1)
	var y1 := clampi(y0 + 1, 0, ch - 1)
	var tx := clampf(fx - floorf(fx), 0.0, 1.0) if fx >= 0.0 else 0.0
	var ty := clampf(fy - floorf(fy), 0.0, 1.0) if fy >= 0.0 else 0.0
	var top := lerpf(a[y0 * cw + x0], a[y0 * cw + x1], tx)
	var bottom := lerpf(a[y1 * cw + x0], a[y1 * cw + x1], tx)
	return lerpf(top, bottom, ty)


func _cls(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= w or y >= h:
		return px[clampi(y, 0, h - 1) * w + clampi(x, 0, w - 1)]
	return px[y * w + x]


# --- ground -----------------------------------------------------------------------

func _sand(x: int, y: int) -> void:
	var v := noise.get_noise_2d(x * 3.1, y * 3.1)
	var c: Color = P.SAND[2]
	if v > 0.45:
		c = P.SAND[3]
	elif v < -0.5:
		c = P.SAND[1]
	for d in [Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 3)]:
		if _cls(x + d.x, y + d.y) == WATER:
			c = P.SAND[0] # wet sand at the water's edge
			break
	if rng.randf() < 0.012:
		c = P.STONE_HI
	img.set_pixel(x, y, c)


## Red sandy soil of the hill farm: mottled, with pale grains blown in from the beach.
func _red_soil(x: int, y: int) -> void:
	var v := noise.get_noise_2d(x * 2.7 + 90.0, y * 2.7)
	var c: Color = P.RED_SOIL[2]
	if v > 0.4:
		c = P.RED_SOIL[3]
	elif v < -0.45:
		c = P.RED_SOIL[1]
	if rng.randf() < 0.015:
		c = P.SAND[3]
	img.set_pixel(x, y, c)


## The open sea and the reef read darker than streams; the headland's rock is grey, not the
## farm's brown earth. Shades map one to one, so the painted light and shadow stay.
func _coast_tint() -> void:
	for y in h:
		for x in w:
			var k: int = lay.kind(Vector2i(x / TILE, y / TILE))
			var c := _cls(x, y)
			if c == WATER and k in [L.SEA, L.REEF]:
				var i := _nearest(water, img.get_pixel(x, y))
				if i < 4: # keep the foam
					var shade: int = i
					if k == L.REEF and noise.get_noise_2d(x * 1.7, y * 1.7 + 300.0) > 0.25:
						shade = maxi(i - 1, 0) # rock heads under the water
					img.set_pixel(x, y, P.SEA[shade])
			elif c == ROCK and k == L.ROCK:
				img.set_pixel(x, y, P.HEADLAND[mini(_nearest(cliff, img.get_pixel(x, y)), 3)])


func _nearest(colors: Array, c: Color) -> int:
	var best := 0
	var dist := 99.0
	for i in colors.size():
		var o: Color = colors[i]
		var d := Vector3(o.r - c.r, o.g - c.g, o.b - c.b).length_squared()
		if d < dist:
			dist = d
			best = i
	return best


func _path(x: int, y: int) -> void:
	var v := noise.get_noise_2d(x * 2.3 + 40.0, y * 2.3)
	var c: Color = dirt[2]
	if v > 0.4:
		c = dirt[3]
	elif v < -0.45:
		c = dirt[1]
	# Darker rim where the path meets grass, lighter where it is trodden in the middle.
	for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if _cls(x + d.x, y + d.y) == CLEAR:
			c = dirt[0]
			break
	if rng.randf() < 0.01:
		c = P.STONE_HI
	img.set_pixel(x, y, c)


func _stairs(x: int, y: int) -> void:
	var lx := x % TILE
	var ly := y % TILE
	var c: Color = cliff[3]
	match ly % 4:
		0: c = cliff[4]
		3: c = cliff[1]
	var left: bool = _cls(x - lx - 1, y) != STAIRS
	var right: bool = _cls(x - lx + TILE, y) != STAIRS
	if (left and lx < 2) or (right and lx > TILE - 3):
		c = cliff[0]
	if (left and lx == 0) or (right and lx == TILE - 1):
		c = P.OUTLINE
	img.set_pixel(x, y, c)


# --- cliffs -----------------------------------------------------------------------

## Each column run of face pixels: a grass lip hanging over layered rock, darker toward the
## foot; or, under a stream, a waterfall with foam at the bottom.
func _faces() -> void:
	for x in w:
		var y := 0
		while y < h:
			var c := _cls(x, y)
			if c != ROCK and c != FALLS:
				y += 1
				continue
			var top := y
			while y < h and _cls(x, y) == c:
				y += 1
			if c == ROCK:
				_rock_run(x, top, y)
			else:
				_falls_run(x, top, y)


## Earth cliff, one pixel column: a ragged grass lip on top, then warm brown rock blocks
## (_rock_px), darker toward the foot.
func _rock_run(x: int, top: int, bottom: int) -> void:
	var run := bottom - top
	var mid := top + run / 2
	var lip := 3 + int((noise.get_noise_1d(x * 0.8) + 1.0) * 1.0)
	var to_end := mini(_rock_reach(x, mid, -1), _rock_reach(x, mid, 1))
	var foot := bottom
	lip = mini(lip, maxi(1, run / 3))
	for y in range(top, bottom):
		var fy := y - top
		var c: Color
		if fy < lip:
			c = grass[3] if fy == 0 else grass[2]
		elif fy == lip:
			c = grass[0]
		else:
			c = _rock_px(x, y, fy - lip - 1)
			var depth := clampf(float(fy - lip) / maxf(1.0, run - lip), 0.0, 1.0)
			c = c.lerp(cliff[0], depth * 0.45)
		if to_end <= 1 and fy > lip:
			c = cliff[0] if _rock_reach(x, mid, 1) <= 1 else c.lerp(cliff[4], 0.25)
		img.set_pixel(x, y, c)
	# Contact shadow, then loose pebbles and crumbs of earth on the ground below the foot.
	for k in 4:
		var yy := foot + k
		if yy >= h or _cls(x, yy) not in [CLEAR, SAND, PATH]:
			break
		if k == 0:
			_shade(x, yy, Color(P.OUTLINE, 0.4))
		elif _hash(x, yy) % (3 + k * 2) == 0:
			img.set_pixel(x, yy, cliff[1] if _hash(yy, x) % 2 == 0 else cliff[3])


## Rock of a cliff or bank: rows of rounded boulders, big flat-topped ones along the top
## and smaller cobbles below them (`rows`: width and height of a boulder in each row, the last
## row repeating). Each is lit on its upper left and shaded below, with dark gaps between them
## and moss on a few lower ones.
func _rock_px(x: int, y: int, ry: int, rows: Array = CLIFF_ROWS) -> Color:
	if ry < 0:
		return cliff[4]
	var band := 0
	var top := 0
	while band < rows.size() - 1 and ry >= top + rows[band].y:
		top += rows[band].y
		band += 1
	var size: Vector2i = rows[band]
	if band == rows.size() - 1:
		top += (ry - top) / size.y * size.y # the last row repeats
	var sx := float(size.x)
	var sy := float(size.y)
	var shift := _hash(band, 7) % size.x
	var col := floori(float(x + shift) / sx)
	var best := 9.0
	var second := 9.0
	var lit := 0.0
	var id := 0
	for c in range(col - 1, col + 2):
		var hsh := _hash(c, band * 31 + top)
		var cx := c * sx - shift + sx / 2.0 + float(hsh % 5 - 2)
		var cy := top + sy / 2.0 + float(hsh / 5 % 3 - 1) * 0.5
		var dx := (x - cx) / (sx * 0.56)
		var dy := (ry - cy) / (sy * 0.52)
		var d := sqrt(dx * dx + dy * dy)
		if d < best:
			second = best
			best = d
			lit = -dx * 0.45 - dy * 0.95
			id = hsh
		elif d < second:
			second = d
	if second - best < 0.16 or best > 1.0:
		return cliff[0] # gap between boulders
	var t := 2.0 + lit * 1.7 + (id % 3 - 1) * 0.3 - best * 0.4 - band * 0.25
	var c: Color = cliff[clampi(roundi(t), 1, 4)]
	if second - best < 0.3 or best > 0.86:
		c = c.lerp(cliff[0], 0.45) # rounded edge
	if band == 0 and lit > 0.55 and best < 0.8:
		c = cliff[4].lerp(P.RIM_LIGHT, 0.2) # sun on the top of a big boulder
	if band > 0 and id % 4 == 0 and lit < -0.1:
		c = c.lerp(grass[0], 0.3) # moss
	return c


func _hash(a: int, b: int) -> int:
	return absi((a * 73856093) ^ (b * 19349663)) % 997


## How many rock-face pixels lie from x to the end of the cliff in direction `dx` (counting
## x), up to CLIFF_ROUND; a waterfall next to it is not an end.
func _rock_reach(x: int, y: int, dx: int) -> int:
	for k in range(1, CLIFF_ROUND + 1):
		if _cls(x + dx * k, y) not in [ROCK, FALLS]:
			return k
	return CLIFF_ROUND


func _falls_run(x: int, top: int, bottom: int) -> void:
	if lush:
		_lush_falls_run(x, top, bottom)
		return
	for y in range(top, bottom):
		var streak := (x * 7 + int(y * 0.25) * 3) % 5
		var c: Color = [water[4], water[3], water[2], water[3], water[2]][streak]
		if y >= bottom - 3:
			c = water[4] if (x + y) % 2 == 0 else Color.WHITE
		if _cls(x - 1, y) not in [FALLS] or _cls(x + 1, y) not in [FALLS]:
			c = water[1]
		img.set_pixel(x, y, c)


## Lush waterfall, one column: tiers of scalloped white crests sliding down over bright
## blue, darker at the rock on either side, a wide white curtain of foam at the foot.
func _lush_falls_run(x: int, top: int, bottom: int) -> void:
	var edge := mini(_falls_reach(x, top, -1), _falls_reach(x, top, 1))
	for y in range(top, bottom):
		var ry := y - top + int(round(sin(x * 0.55) * 1.6))
		var tier := posmod(ry, 11)
		var c: Color = water[2] if (x / 2) % 3 else water[3]
		if tier == 0:
			c = water[4]
		elif tier == 1:
			c = water[3] if x % 2 else water[4]
		elif tier >= 9:
			c = water[1]
		if y >= bottom - 5:
			c = water[4] if (y >= bottom - 3 or _hash(x, y) % 3 != 0) else water[3]
		if edge <= 1:
			c = water[0]
		elif edge == 2 and y < bottom - 5:
			c = water[1]
		img.set_pixel(x, y, c)


## Px of water from (x, y) to the shore going `dx`, up to 8.
func _water_reach(x: int, y: int, dx: int) -> int:
	for k in range(1, 8):
		if _cls(x + dx * k, y) != WATER:
			return k
	return 8


func _falls_reach(x: int, y: int, dx: int) -> int:
	for k in range(1, 4):
		if _cls(x + dx * k, y) != FALLS:
			return k
	return 4


## Fresh grass painted over the whole zone (lush style): soft light and dark patches, little
## tufts (a dark blade under a light one), a dark edge along water and cliffs, and clusters
## of wildflowers.
func _grass() -> void:
	var patch := FastNoiseLite.new()
	patch.seed = 23
	patch.frequency = 0.035
	for y in h:
		for x in w:
			if px[y * w + x] != CLEAR:
				continue
			var n := patch.get_noise_2d(x, y) + noise.get_noise_2d(x * 3.0, y * 3.0) * 0.25
			var c: Color = grass[2]
			if n > 0.32:
				c = grass[3]
			elif n < -0.3:
				c = grass[1]
			var r := _hash(x, y)
			if r % 29 == 0:
				c = grass[4] if n > -0.1 else grass[3] # the light tip of a tuft
			elif _hash(x, y - 1) % 29 == 0 or _hash(x - 1, y - 1) % 29 == 0:
				c = grass[0] if n < 0.3 else grass[1] # its shaded blade below
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP]:
				var k := _cls(x + d.x, y + d.y)
				if k == WATER or k == FALLS or k == ROCK:
					c = grass[0]
			img.set_pixel(x, y, c)
	# Wildflowers: a few clusters of 3 to 5 blooms, each a petal cross round a yellow eye.
	var frng := RandomNumberGenerator.new()
	frng.seed = 31
	for i in w * h / 2600:
		var cx := frng.randi_range(10, w - 11)
		var cy := frng.randi_range(10, h - 11)
		var petal: Color = P.LUSH_FLOWERS[frng.randi() % 3]
		for b in frng.randi_range(3, 5):
			var fx := cx + frng.randi_range(-5, 5)
			var fy := cy + frng.randi_range(-4, 4)
			if not _all_clear(fx, fy):
				continue
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				img.set_pixel(fx + d.x, fy + d.y, petal)
			img.set_pixel(fx, fy, P.LUSH_FLOWERS[3])
			img.set_pixel(fx, fy + 2, grass[0])


func _all_clear(x: int, y: int) -> bool:
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			if _cls(x + dx, y + dy) != CLEAR:
				return false
	return true


## Darkens a pixel with a see-through shade over whatever is painted there.
func _shade(x: int, y: int, c: Color) -> void:
	img.set_pixel(x, y, img.get_pixel(x, y).blend(c))


# --- water ------------------------------------------------------------------------

## Column by column: the water run above and below each pixel picks its shade. Under grass or
## a path the bank shows an earth face (3/4 view); under sand, rock or falls only foam.
func _water() -> void:
	var below := PackedInt32Array()
	below.resize(h)
	var up_run := PackedInt32Array()
	var down_run := PackedInt32Array()
	var above_kind := PackedByteArray()
	up_run.resize(w * h)
	down_run.resize(w * h)
	above_kind.resize(w * h)
	bank_top.resize(w * h)
	bank_top.fill(-1)
	for x in w:
		var next_dry := h + 200 # the sea runs on past the south edge
		for y in range(h - 1, -1, -1):
			if px[y * w + x] == WATER:
				below[y] = next_dry - y
			else:
				next_dry = y
		var last_dry := -200 # streams run on past the north edge
		var dry_kind := CLEAR
		for y in h:
			var c := px[y * w + x]
			if c != WATER:
				last_dry = y
				dry_kind = c
				if lay.kind(Vector2i(x / TILE, y / TILE)) == L.SAND:
					dry_kind = SAND # a beach: no earth bank even where grass pokes through
				continue
			up_run[y * w + x] = y - last_dry
			down_run[y * w + x] = below[y]
			above_kind[y * w + x] = dry_kind if last_dry >= 0 else WATER
			if (dry_kind == CLEAR or dry_kind == PATH) and last_dry >= 0 and y - last_dry <= BANK + SUNK:
				bank_top[y * w + x] = last_dry
	for y in h:
		for x in w:
			if px[y * w + x] == WATER:
				_water_px(x, y, up_run[y * w + x], down_run[y * w + x], above_kind[y * w + x])


func _water_px(x: int, y: int, up: int, down: int, above: int) -> void:
	if lush:
		_lush_water_px(x, y, up, down, above)
		return
	var banked := above == CLEAR or above == PATH
	if banked and up <= BANK + SUNK:
		# A light river bank: a thin lip of rounded earth lumps under the grass, then the
		# bank's foot showing grey through the shallow water, fading out with depth.
		# The bank changes slowly along its length: thick dark earth in places, a thin light
		# lip in others, the stones under it wider or narrower.
		var dd := maxi(1, _bank_depth(x, y))
		var top := y - up + 1
		var t := _tone(x, top, 0)
		var lip := _lip(x, t)
		if up <= lip:
			img.set_pixel(x, y, _earth_px(up, lip, t))
			if up == 1 and y > 0 and lip >= 5:
				img.set_pixel(x, y - 1, _earth_px(1, lip, t)) # a thick lump bulges into the grass
			return
		var sy := up - lip
		if sy <= 3 + roundi((t * 0.6 + _tone(x, top, 1) * 0.4) * 5.0):
			img.set_pixel(x, y, _sunk_px(x, y, dd - 1, sy).lerp(water[2], (1.0 - t) * 0.35))
			return
	var shore := up - ((BANK + SUNK) if banked else 0)
	var side_earth := mini(_side_earth(x, y, -1), _side_earth(x, y, 1))
	if side_earth <= SIDE_SUNK and shore > 0:
		# The same submerged stones along a bank's sides, lined up down the bank.
		img.set_pixel(x, y, _sunk_px(y, x, side_earth + 1, side_earth + 1))
		return
	var side := mini(_side(x, y, -1), _side(x, y, 1))
	var c: Color = water[2]
	if shore == 1:
		c = water[3] if banked or (x + y) % 3 == 0 else water[4] # foam line, none off a bank
	elif down == 1 or side == 1:
		c = water[4].lerp(water[3], 0.4)
	elif down <= 3 or side <= 2 or shore <= 3:
		c = water[3]
	elif shore > 40 and down > 24:
		c = water[0] if shore > 44 or (x + y) % 2 == 0 else water[1]
	elif shore > 14 and down > 10:
		c = water[1] if shore > 16 or (x + y) % 2 == 0 else water[2]
	img.set_pixel(x, y, c)
	if down == 1 and y + 1 < h and px[(y + 1) * w + x] == CLEAR:
		_shade(x, y + 1, Color(P.OUTLINE, 0.45))


## Lush water: flat sky blue, a white foam line hugging every shore, a churning band of foam
## under a waterfall, a pale band near the shore and short light dashes out in the open.
func _lush_water_px(x: int, y: int, up: int, down: int, above: int) -> void:
	var side := mini(_water_reach(x, y, -1), _water_reach(x, y, 1))
	var near := mini(mini(up, down), side)
	var wob := _hash(x / 3, y / 3) % 3
	var c: Color = water[2]
	if above == FALLS and up <= 5 + wob:
		c = water[4] if up <= 2 + wob or _hash(x, y) % 3 == 0 else water[3]
	elif near <= 1:
		c = water[4]
	elif near == 2:
		c = water[1] # a thin blue shadow line under the foam
	elif near <= 5:
		c = water[3] if (x + y * 3) % 7 != 0 else water[2]
	elif (x + y * 11) % 53 < 4 and y % 6 == 0:
		c = water[3] # a dash of light on the open water
	img.set_pixel(x, y, c)
	if down == 1 and y + 1 < h and px[(y + 1) * w + x] == CLEAR:
		_shade(x, y + 1, Color(P.OUTLINE, 0.35))


## The bank's foot seen through shallow water: rounded grey stones (the boulder pattern,
## `along` the bank and `depth` into it), a cool shadow right under the lip, fading into the
## water `sy` px out.
func _sunk_px(along: int, across: int, depth: int, sy: int) -> Color:
	if sy <= 1:
		return P.STONE_DARK.lerp(water[1], 0.35)
	var seam := _rock_px(along, across, depth, BANK_ROWS) == cliff[0]
	var lit := not seam and _rock_px(along, across, depth - 1, BANK_ROWS) == cliff[0]
	var c: Color = P.STONE_DARK if seam else (P.STONE_HI if lit else P.STONE)
	return c.lerp(water[2], 0.3 + 0.07 * sy)


## Water px from (x, y) to the nearest grass or path in direction `dx`, up to SIDE_SUNK + 1.
func _side_earth(x: int, y: int, dx: int) -> int:
	for k in range(1, SIDE_SUNK + 1):
		var c := _cls(x + dx * k, y)
		if c == CLEAR or c == PATH:
			return k
		if c != WATER:
			break
	return SIDE_SUNK + 1


## How thick and dark the bank is around (x, y), 0 (thin, light) to 1 (thick, dark): slow
## noise along the bank; `salt` picks an independent field.
func _tone(x: int, y: int, salt: int) -> float:
	return clampf((noise.get_noise_2d(x * 0.25 + salt * 517, y * 0.25) * 2.6 + 1.0) / 2.0, 0.0, 1.0)


## Height of the bank's lip at column x: rounded lumps 8 px wide, a few a little lower, all of
## them taller where the bank is thick (`t`).
func _lip(x: int, t: float) -> int:
	var lump := (x + 3) / 8
	var u := (x + 3) % 8
	var hgt := float([3, 4, 5, 5, 5, 5, 4, 3][u] - (1 if _hash(lump, 3) % 3 == 0 else 0))
	return maxi(2, roundi(hgt * (0.45 + 0.8 * t)))


## Earth of a bank's lip, `d` px down a lip `lip` px tall: lit on top, shaded underneath;
## browner and deeper where the bank is dark (`t`), paler where it is light.
func _earth_px(d: int, lip: int, t: float) -> Color:
	var c: Color = dirt[2].lerp(earth[2], t * 0.8)
	if d == lip:
		c = dirt[0].lerp(earth[1], 0.1 + 0.8 * t)
	elif d == lip - 1:
		c = dirt[1].lerp(earth[1], t * 0.6)
	elif d <= 2:
		c = dirt[3].lerp(earth[3], t * 0.6)
	return c.lerp(P.SAND[3], (1.0 - t) * 0.35)


## Depth of a bank pixel below the bank's top, measured from the top averaged over nearby
## columns of the same bank, so boulder rows follow a slope instead of shearing at every step.
func _bank_depth(x: int, y: int) -> int:
	var own := bank_top[y * w + x]
	var sum := 0
	var n := 0
	for k in range(-5, 6):
		var xx := x + k
		if xx < 0 or xx >= w:
			continue
		var t := bank_top[y * w + xx]
		if t >= 0 and absi(t - own) <= 8:
			sum += t
			n += 1
	return y - roundi(float(sum) / n)


## Water near a beach carries its distance from the sand in alpha, for the waves that roll
## in to it (DF.shore_alpha, scenes/fx/water_shimmer.gdshader).
func _shore_distance() -> void:
	var kind := PackedByteArray()
	kind.resize(w * h)
	for y in h:
		for x in w:
			var i := y * w + x
			if px[i] == SAND:
				kind[i] = 2
			elif px[i] == WATER and img.get_pixel(x, y) in water:
				kind[i] = 1
	var d := DF.chamfer(kind, w, h)
	for y in h:
		for x in w:
			var i := y * w + x
			if kind[i] == 1 and d[i] < 9999:
				var c := img.get_pixel(x, y)
				c.a = DF.shore_alpha(d[i])
				img.set_pixel(x, y, c)


## Grass meeting water on its sides or its north edge gets an earth rim, so every bank reads
## as one low ledge of earth like the lip under it: light on top, shaded at the water.
func _rims() -> void:
	for y in h:
		for x in w:
			var c := px[y * w + x]
			if c != CLEAR and c != PATH:
				continue
			if _cls(x, y + 1) == WATER or _cls(x, y + 2) == WATER:
				continue # the top of a bank: its lip is drawn with the water (_water_px)
			var d := RIM + 1
			var reach := RIM - 1 + int((noise.get_noise_2d(x * 0.4, y * 0.4) + 1.0) * 0.8) # gently wavy
			for k in range(1, reach + 1):
				if _cls(x - k, y) == WATER or _cls(x + k, y) == WATER or _cls(x, y - k) == WATER:
					d = k
					break
			if d > reach:
				continue
			# A thin earth edge like the lip under the grass: dark at the water, lit inside.
			# The lip turned on its side: the water side is its underside.
			var col := _earth_px(reach + 1 - d, reach, _tone(x, y, 0))
			img.set_pixel(x, y, col)


func _side(x: int, y: int, dx: int) -> int:
	for k in range(1, 4):
		if _cls(x + dx * k, y) != WATER:
			return k
	return 4


# --- ledges -----------------------------------------------------------------------

## Where a walkable cell borders a lower one (no face between): a lit lip on the north edge,
## a narrow rock side on the east and west edges.
func _ledges() -> void:
	for cy in lay.size.y:
		for cx in lay.size.x:
			var cell := Vector2i(cx, cy)
			if lay.kind(cell) in [L.FACE, L.STAIRS, L.ROCK] or lay.is_wet(cell):
				continue
			var hh: int = lay.height(cell)
			var up := cell + Vector2i.UP
			if lay.has(up) and lay.height(up) < hh and lay.kind(up) != L.STAIRS:
				for x in range(cx * TILE, cx * TILE + TILE):
					img.set_pixel(x, cy * TILE, P.OUTLINE)
					img.set_pixel(x, cy * TILE + 1, P.GRASS_LIP)
			for d in [-1, 1]:
				var side := cell + Vector2i(d, 0)
				if not lay.has(side) or lay.height(side) >= hh or lay.kind(side) in [L.FACE, L.STAIRS]:
					continue
				var edge: int = cx * TILE + (0 if d < 0 else TILE - 1)
				for y in range(cy * TILE, cy * TILE + TILE):
					for k in 3:
						var c: Color = [P.OUTLINE, cliff[0], cliff[2]][k] if d > 0 else [P.OUTLINE, cliff[2], cliff[4]][k]
						img.set_pixel(edge - d * k, y, c)
