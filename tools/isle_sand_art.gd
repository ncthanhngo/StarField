extends RefCounted
## Ground for the two islands, for tools/generate_art.gd (through world_art.gd): one picture
## per island the size of its zone (islet_sand.png, sea_isle_sand.png), laid over the grass.
## Soft, slightly noisy edge toward the grass with a darker rim and a pale grass lip; the
## water round the island is painted too (the zones lay no water tiles), the way the farm's
## is (farm_terrain_art.gd): wet sand, a foam line, then shallows deepening out to sea.

const P := preload("res://tools/art_palette.gd")
const SHAPES := preload("res://scripts/data/isle_shapes.gd")
const TILE := 16
enum { GRASS, LIP, RIM, SAND, WATER }

var w # world_art.gd (_save)


func _init(world) -> void:
	w = world


func make_all() -> void:
	w._save(_paint(SHAPES.ISLET_SIZE, SHAPES.islet_d, SHAPES.ISLET_SAND, SHAPES.ISLET_CENTER),
		"islet_sand.png")
	w._save(_paint(SHAPES.SEA_ISLE_SIZE, SHAPES.sea_isle_d, SHAPES.SEA_ISLE_SAND, SHAPES.SEA_ISLE_CENTER),
		"sea_isle_sand.png")


## The outline follows the island's shape (`dist`: 0 middle, 1 shore) pixel by pixel, so
## it stays round; the game's cells take the same shape at their centres.
func _paint(size: Vector2i, dist: Callable, sand_edge: float, center: Vector2) -> Image:
	var pw := size.x * TILE
	var ph := size.y * TILE
	var cls := PackedByteArray()
	cls.resize(pw * ph)
	for py in ph:
		for px in pw:
			var p := Vector2(px + 0.5, py + 0.5) / TILE
			var d: float = dist.call(p)
			var r := (p - center).length() * TILE / maxf(d, 0.01) # px from middle to shore this way
			var n := (_noise(px * 0.09, py * 0.09) - 0.5) * 4.0
			var k := GRASS
			if (d - 1.0) * r > n:
				k = WATER
			else:
				var g := (d - sand_edge) * r - n # px into the sand
				k = GRASS if g < -1.0 else (LIP if g < 0.0 else (RIM if g < 1.0 else SAND))
			cls[py * pw + px] = k
	var to_land := _distance(cls, pw, ph, func(k: int) -> bool: return k != WATER)
	var to_water := _distance(cls, pw, ph, func(k: int) -> bool: return k == WATER)
	var img := Image.create_empty(pw, ph, false, Image.FORMAT_RGBA8)
	for py in ph:
		for px in pw:
			var i := py * pw + px
			match cls[i]:
				LIP:
					img.set_pixel(px, py, P.GRASS_LIP)
				RIM:
					img.set_pixel(px, py, P.SAND[0])
				SAND:
					var h := _hash(px, py)
					var c: Color = P.SAND[1] if h < 0.12 else (P.SAND[3] if h > 0.93 else P.SAND[2])
					if to_water[i] <= 10:
						c = P.SAND[0] # wet sand at the water's edge
					img.set_pixel(px, py, c)
				WATER:
					img.set_pixel(px, py, _water(px, py, to_land[i]))
	return img


## Water by its distance from the shore (chamfer units, 5 a pixel): foam, shallows, then
## deeper and darker, the deep bands wavering a little.
func _water(x: int, y: int, dist: int) -> Color:
	if dist <= 5:
		return P.WATER[4] if (x + y) % 3 != 0 else P.WATER[3]
	var d := roundi(dist / 5.0 + (_noise(x * 0.05 + 30.0, y * 0.05) - 0.5) * minf(dist / 5.0, 10.0))
	if d <= 1:
		return P.WATER[4] if (x + y) % 3 != 0 else P.WATER[3]
	if d == 2:
		return P.WATER[4].lerp(P.WATER[3], 0.4)
	if d <= 6:
		return P.WATER[3]
	if d <= 9:
		return P.WATER[3] if (x + y) % 2 == 0 else P.WATER[2]
	if d <= 22:
		return P.WATER[2]
	if d <= 26:
		return P.WATER[2] if (x + y) % 2 == 0 else P.WATER[1]
	if d <= 44:
		return P.WATER[1]
	if d <= 48:
		return P.WATER[1] if (x + y) % 2 == 0 else P.WATER[0]
	return P.WATER[0]


## Per pixel: chamfer distance (5 a side, 7 a diagonal) to the nearest pixel whose class
## passes `target`; 5 next to it.
func _distance(cls: PackedByteArray, pw: int, ph: int, target: Callable) -> PackedInt32Array:
	var d := PackedInt32Array()
	d.resize(pw * ph)
	for i in pw * ph:
		d[i] = 0 if target.call(cls[i]) else 9999
	for py in ph:
		for px in pw:
			var i := py * pw + px
			if px > 0:
				d[i] = mini(d[i], d[i - 1] + 5)
			if py > 0:
				d[i] = mini(d[i], d[i - pw] + 5)
				if px > 0:
					d[i] = mini(d[i], d[i - pw - 1] + 7)
				if px < pw - 1:
					d[i] = mini(d[i], d[i - pw + 1] + 7)
	for py in range(ph - 1, -1, -1):
		for px in range(pw - 1, -1, -1):
			var i := py * pw + px
			if px < pw - 1:
				d[i] = mini(d[i], d[i + 1] + 5)
			if py < ph - 1:
				d[i] = mini(d[i], d[i + pw] + 5)
				if px < pw - 1:
					d[i] = mini(d[i], d[i + pw + 1] + 7)
				if px > 0:
					d[i] = mini(d[i], d[i + pw - 1] + 7)
	return d


## Smooth value noise in 0..1.
func _noise(x: float, y: float) -> float:
	var ix := floori(x)
	var iy := floori(y)
	var fx := smoothstep(0.0, 1.0, x - ix)
	var fy := smoothstep(0.0, 1.0, y - iy)
	return lerpf(lerpf(_hash(ix, iy), _hash(ix + 1, iy), fx), lerpf(_hash(ix, iy + 1), _hash(ix + 1, iy + 1), fx), fy)


func _hash(x: int, y: int) -> float:
	var h := (x * 374761393 + y * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float(h & 0xffff) / 65535.0
