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
enum { CLEAR, WATER, SAND, PATH, ROCK, FALLS, STAIRS }
const BANK := 10 # px of earth face under grass seen across water
const SUNK := 8 # px of the bank's foot seen through the water under it
const RIM := 5 # px of earth ledge round grass where it meets water at the sides or above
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


func make_all() -> void:
	L = load("res://scripts/data/farm_layout.gd")
	lay = L.load_farm()
	w = lay.size.x * TILE
	h = lay.size.y * TILE
	noise.seed = 11
	noise.frequency = 0.06
	rng.seed = 5
	img = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	px.resize(w * h)
	_classify()
	for y in h:
		for x in w:
			match px[y * w + x]:
				ROCK, FALLS:
					pass # painted per face run below
				STAIRS:
					_stairs(x, y)
				SAND:
					_sand(x, y)
				PATH:
					_path(x, y)
	_faces()
	_water()
	_shore_distance()
	_rims()
	_ledges()
	img.save_png(OUT)


# --- which pixel is what ----------------------------------------------------------

## Smooth outlines: each kind's share of the four nearest cell centres (bilinear), with a
## little noise on the threshold. Rock faces are drawn the same way, so cliff lines curve,
## steps become slopes and ends round off; waterfalls and stairs keep hard cell edges.
func _classify() -> void:
	var cw: int = lay.size.x
	var ch: int = lay.size.y
	var wet := _share(func(c: Vector2i) -> bool: return lay.kind(c) in [L.WATER, L.BRIDGE])
	var sand := _share(func(c: Vector2i) -> bool: return lay.kind(c) == L.SAND)
	var dirt := _share(func(c: Vector2i) -> bool: return lay.kind(c) in [L.PATH, L.STAIRS])
	var rock := PackedFloat32Array()
	for cy in ch:
		for cx in cw:
			var c := Vector2i(cx, cy)
			rock.append(1.0 if lay.kind(c) == L.FACE and lay.kind(lay.face_source(c)) != L.WATER else 0.0)
	for y in h:
		for x in w:
			var cell := Vector2i(x / TILE, y / TILE)
			var k: int = lay.kind(cell)
			var i := y * w + x
			if k == L.FACE and lay.kind(lay.face_source(cell)) == L.WATER:
				px[i] = FALLS
				continue
			if k == L.STAIRS:
				px[i] = STAIRS
				continue
			var fx := (x + 0.5) / TILE - 0.5
			var fy := (y + 0.5) / TILE - 0.5
			var n := noise.get_noise_2d(x, y) * 0.18
			if k not in [L.WATER, L.BRIDGE] and _sample(rock, fx, fy, cw, ch) > 0.5 + n * 1.6:
				px[i] = ROCK
			elif _sample(wet, fx, fy, cw, ch) > 0.5 + n:
				px[i] = WATER
			elif _sample(dirt, fx, fy, cw, ch) > 0.5 + n:
				px[i] = PATH
			elif _sample(sand, fx, fy, cw, ch) > 0.5 + n:
				px[i] = SAND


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


func _path(x: int, y: int) -> void:
	var v := noise.get_noise_2d(x * 2.3 + 40.0, y * 2.3)
	var c: Color = P.DIRT[2]
	if v > 0.4:
		c = P.DIRT[3]
	elif v < -0.45:
		c = P.DIRT[1]
	# Darker rim where the path meets grass, lighter where it is trodden in the middle.
	for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if _cls(x + d.x, y + d.y) == CLEAR:
			c = P.DIRT[0]
			break
	if rng.randf() < 0.01:
		c = P.STONE_HI
	img.set_pixel(x, y, c)


func _stairs(x: int, y: int) -> void:
	var lx := x % TILE
	var ly := y % TILE
	var c: Color = P.CLIFF[3]
	match ly % 4:
		0: c = P.CLIFF[4]
		3: c = P.CLIFF[1]
	var left: bool = _cls(x - lx - 1, y) != STAIRS
	var right: bool = _cls(x - lx + TILE, y) != STAIRS
	if (left and lx < 2) or (right and lx > TILE - 3):
		c = P.CLIFF[0]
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
			c = P.GRASS[3] if fy == 0 else P.GRASS[2]
		elif fy == lip:
			c = P.GRASS[0]
		else:
			c = _rock_px(x, y, fy - lip - 1)
			var depth := clampf(float(fy - lip) / maxf(1.0, run - lip), 0.0, 1.0)
			c = c.lerp(P.CLIFF[0], depth * 0.45)
		if to_end <= 1 and fy > lip:
			c = P.CLIFF[0] if _rock_reach(x, mid, 1) <= 1 else c.lerp(P.CLIFF[4], 0.25)
		img.set_pixel(x, y, c)
	# Contact shadow, then loose pebbles and crumbs of earth on the ground below the foot.
	for k in 4:
		var yy := foot + k
		if yy >= h or _cls(x, yy) not in [CLEAR, SAND, PATH]:
			break
		if k == 0:
			img.set_pixel(x, yy, Color(P.OUTLINE, 0.4))
		elif _hash(x, yy) % (3 + k * 2) == 0:
			img.set_pixel(x, yy, P.CLIFF[1] if _hash(yy, x) % 2 == 0 else P.CLIFF[3])


## Rock of a cliff or bank: rows of rounded boulders, big flat-topped ones along the top
## and smaller cobbles below them (`rows`: width and height of a boulder in each row, the last
## row repeating). Each is lit on its upper left and shaded below, with dark gaps between them
## and moss on a few lower ones.
func _rock_px(x: int, y: int, ry: int, rows: Array = CLIFF_ROWS) -> Color:
	if ry < 0:
		return P.CLIFF[4]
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
		return P.CLIFF[0] # gap between boulders
	var t := 2.0 + lit * 1.7 + (id % 3 - 1) * 0.3 - best * 0.4 - band * 0.25
	var c: Color = P.CLIFF[clampi(roundi(t), 1, 4)]
	if second - best < 0.3 or best > 0.86:
		c = c.lerp(P.CLIFF[0], 0.45) # rounded edge
	if band == 0 and lit > 0.55 and best < 0.8:
		c = P.CLIFF[4].lerp(P.RIM_LIGHT, 0.2) # sun on the top of a big boulder
	if band > 0 and id % 4 == 0 and lit < -0.1:
		c = c.lerp(P.GRASS[0], 0.3) # moss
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
	for y in range(top, bottom):
		var streak := (x * 7 + int(y * 0.25) * 3) % 5
		var c: Color = [P.WATER[4], P.WATER[3], P.WATER[2], P.WATER[3], P.WATER[2]][streak]
		if y >= bottom - 3:
			c = P.WATER[4] if (x + y) % 2 == 0 else Color.WHITE
		if _cls(x - 1, y) not in [FALLS] or _cls(x + 1, y) not in [FALLS]:
			c = P.WATER[1]
		img.set_pixel(x, y, c)


# --- water ------------------------------------------------------------------------

## Column by column: the water run above and below each pixel picks its shade. Under grass or
## a path the bank shows an earth face (3/4 view); under sand, rock or falls only foam.
func _water() -> void:
	var below := PackedInt32Array()
	below.resize(h)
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
			_water_px(x, y, y - last_dry, below[y], dry_kind if last_dry >= 0 else WATER)


func _water_px(x: int, y: int, up: int, down: int, above: int) -> void:
	var earth := above == CLEAR or above == PATH
	if earth and up <= BANK:
		# The same earth blocks as the cliffs: a sunlit golden edge under the grass, darker
		# toward the waterline.
		var c: Color = P.CLIFF[4].lerp(P.RIM_LIGHT, 0.3)
		if up > 1:
			c = _rock_px(x, y, up - 2, BANK_ROWS).lerp(P.CLIFF[0], float(up) / BANK * 0.3)
		img.set_pixel(x, y, c)
		if up == 1 and y > 0:
			img.set_pixel(x, y - 1, P.GRASS_LIP)
		return
	if earth and up <= BANK + SUNK:
		# The bank's foot under the water: grey stone blocks seen through it, fading into the
		# water with depth, under a pale waterline.
		var sy := up - BANK
		var c: Color = P.STONE_HI.lerp(P.WATER[4], 0.3)
		if sy > 1:
			var seam := _rock_px(x, y, BANK + sy - 2, BANK_ROWS) == P.CLIFF[0]
			c = (P.STONE_DARK if seam else P.STONE).lerp(P.WATER[0], 0.25 + 0.07 * sy)
		img.set_pixel(x, y, c)
		return
	var shore := up - ((BANK + SUNK) if earth else 0)
	var side := mini(_side(x, y, -1), _side(x, y, 1))
	var c: Color = P.WATER[2]
	if shore == 1:
		c = P.WATER[4] if (x + y) % 3 != 0 else P.WATER[3] # foam line
	elif down == 1 or side == 1:
		c = P.WATER[4].lerp(P.WATER[3], 0.4)
	elif down <= 3 or side <= 2 or shore <= 3:
		c = P.WATER[3]
	elif shore > 40 and down > 24:
		c = P.WATER[0] if shore > 44 or (x + y) % 2 == 0 else P.WATER[1]
	elif shore > 14 and down > 10:
		c = P.WATER[1] if shore > 16 or (x + y) % 2 == 0 else P.WATER[2]
	img.set_pixel(x, y, c)
	if down == 1 and y + 1 < h and px[(y + 1) * w + x] == CLEAR:
		img.set_pixel(x, y + 1, Color(P.OUTLINE, 0.45))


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
			elif px[i] == WATER and img.get_pixel(x, y) in P.WATER:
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
## as one raised ledge of earth joined to the faces under it: golden on top, dark at the water.
func _rims() -> void:
	for y in h:
		for x in w:
			var c := px[y * w + x]
			if c != CLEAR and c != PATH:
				continue
			var d := RIM + 1
			var reach := RIM - 1 + int((noise.get_noise_2d(x * 2.0, y * 2.0) + 1.0) * 1.2) # ragged
			for k in range(1, reach + 1):
				if _cls(x - k, y) == WATER or _cls(x + k, y) == WATER or _cls(x, y - k) == WATER:
					d = k
					break
			if d > reach:
				continue
			# Tops of the bank's boulders seen from above: lumpy, lit, grass at the inner edge.
			var col: Color = _rock_px(x, y, y % 9 + 2).lerp(P.CLIFF[4], 0.35)
			if d == 1:
				col = P.CLIFF[1]
			elif d == reach:
				col = P.GRASS_LIP if (x + y) % 3 else col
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
			if lay.kind(cell) in [L.FACE, L.STAIRS, L.WATER]:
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
						var c: Color = [P.OUTLINE, P.CLIFF[0], P.CLIFF[2]][k] if d > 0 else [P.OUTLINE, P.CLIFF[2], P.CLIFF[4]][k]
						img.set_pixel(edge - d * k, y, c)
