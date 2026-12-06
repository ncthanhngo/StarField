extends RefCounted
## Sand for the two islands, for tools/generate_art.gd (through world_art.gd): one picture per
## island the size of its zone (islet_sand.png, sea_isle_sand.png), laid over the grass and
## under the water tiles. Soft, slightly noisy edge toward the grass with a darker rim and a
## pale grass lip; the sand runs on under the water so the shore tiles show a beach.

const P := preload("res://tools/art_palette.gd")
const SHAPES := preload("res://scripts/data/isle_shapes.gd")
const TILE := 16

var w # world_art.gd (_save)


func _init(world) -> void:
	w = world


func make_all() -> void:
	w._save(_paint(SHAPES.ISLET_SIZE, SHAPES.islet), "islet_sand.png")
	w._save(_paint(SHAPES.SEA_ISLE_SIZE, SHAPES.sea_isle), "sea_isle_sand.png")


func _paint(size: Vector2i, shape: Callable) -> Image:
	var share: Dictionary = {} # cell -> 1.0 sand or water, 0.0 grass
	for y in range(-1, size.y + 1):
		for x in range(-1, size.x + 1):
			share[Vector2i(x, y)] = 0.0 if shape.call(Vector2i(x, y)) == SHAPES.GRASS else 1.0
	var img := Image.create_empty(size.x * TILE, size.y * TILE, false, Image.FORMAT_RGBA8)
	for py in img.get_height():
		for px in img.get_width():
			var u := px / float(TILE) - 0.5
			var v := py / float(TILE) - 0.5
			var c0 := Vector2i(floori(u), floori(v))
			var fx := u - c0.x
			var fy := v - c0.y
			var s: float = lerpf(lerpf(share[c0], share[c0 + Vector2i.RIGHT], fx),
				lerpf(share[c0 + Vector2i.DOWN], share[c0 + Vector2i.ONE], fx), fy)
			s += (_noise(px * 0.09, py * 0.09) - 0.5) * 0.22
			if s < 0.44:
				continue
			var col: Color
			if s < 0.5:
				col = P.GRASS_LIP
			elif s < 0.56:
				col = P.SAND[0]
			else:
				var n := _hash(px, py)
				col = P.SAND[1] if n < 0.12 else (P.SAND[3] if n > 0.93 else P.SAND[2])
			img.set_pixel(px, py, col)
	return img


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
