extends RefCounted
## Chamfer distance over a pixel grid, for the ground art tools (isle_sand_art.gd,
## farm_terrain_art.gd). No class_name: tools run with --script and preload it.

## Per pixel: distance (5 a side, 7 a diagonal: 5 per pixel) to the nearest pixel where
## `kind` is 2, travelling only over pixels where it is 1 (0 blocks; stays 9999 if unreached).
static func chamfer(kind: PackedByteArray, w: int, h: int) -> PackedInt32Array:
	var d := PackedInt32Array()
	d.resize(w * h)
	for i in w * h:
		d[i] = 0 if kind[i] == 2 else 9999
	for y in h:
		for x in w:
			var i := y * w + x
			if kind[i] != 1:
				continue
			if x > 0:
				d[i] = mini(d[i], d[i - 1] + 5)
			if y > 0:
				d[i] = mini(d[i], d[i - w] + 5)
				if x > 0:
					d[i] = mini(d[i], d[i - w - 1] + 7)
				if x < w - 1:
					d[i] = mini(d[i], d[i - w + 1] + 7)
	for y in range(h - 1, -1, -1):
		for x in range(w - 1, -1, -1):
			var i := y * w + x
			if kind[i] != 1:
				continue
			if x < w - 1:
				d[i] = mini(d[i], d[i + 1] + 5)
			if y < h - 1:
				d[i] = mini(d[i], d[i + w] + 5)
				if x < w - 1:
					d[i] = mini(d[i], d[i + w + 1] + 7)
				if x > 0:
					d[i] = mini(d[i], d[i + w - 1] + 7)
	return d


## Alpha that carries a water pixel's distance (px) from the beach to the wave shader
## (scenes/fx/water_shimmer.gdshader): 1 - px / 150 up to 50 px, else 1 (no shore waves).
static func shore_alpha(chamfer_units: int) -> float:
	var px := chamfer_units / 5.0
	return 1.0 if px >= 50.0 else 1.0 - px / 150.0
