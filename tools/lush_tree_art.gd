extends RefCounted
## Trees of the lush style (P.LUSH_LEAF / LUSH_BARK) into assets/sprites/lush_trees.png, frames
## of FRAME px side by side, feet at the bottom middle: two round broadleaf trees (a canopy of
## clustered leaf clumps lit from the upper left over a rooted trunk) and a pine.
## Called by tools/generate_art.gd.

const P := preload("res://tools/art_palette.gd")
const OUT := "res://assets/sprites/lush_trees.png"
const FRAME := Vector2i(48, 64)
const COUNT := 3

var img: Image


func make_all() -> void:
	img = Image.create_empty(FRAME.x * COUNT, FRAME.y, false, Image.FORMAT_RGBA8)
	_broadleaf(0, 7)
	_broadleaf(1, 19)
	_pine(2)
	img.save_png(OUT)


## A round crown of leaf clumps (discs placed by `seed`) on a short trunk with flared roots.
func _broadleaf(frame: int, seed: int) -> void:
	var ox := frame * FRAME.x
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	_shadow(ox + 24, 61, 15, 3)
	_trunk(ox + 24, 61, 36, 4)
	var blobs: Array = [Vector3(24, 28, 15)]
	for i in 9:
		var a := TAU * i / 9.0 + rng.randf_range(-0.3, 0.3)
		var r := rng.randf_range(6.0, 8.5)
		blobs.append(Vector3(24 + cos(a) * 12.5, 27 + sin(a) * 11.0, r))
	for i in 4:
		blobs.append(Vector3(rng.randf_range(14, 34), rng.randf_range(18, 36), rng.randf_range(5, 7)))
	_crown(ox, blobs, 47)


## A pine: four stacked tiers of drooping boughs, lit on the left, over a thin trunk.
func _pine(frame: int) -> void:
	var ox := frame * FRAME.x
	_shadow(ox + 24, 61, 11, 3)
	_trunk(ox + 24, 61, 50, 3)
	var blobs: Array = []
	for t in 4:
		var y := 14.0 + t * 10.0
		var half := 6.0 + t * 3.5
		for k in range(-2, 3):
			blobs.append(Vector3(24 + k * half / 2.2, y + absf(k) * 1.6, 4.0 + t * 1.1))
	blobs.append(Vector3(24, 8, 4))
	_crown(ox, blobs, 52)


## Paints the crown: each pixel belongs to its highest clump (the one it is deepest in);
## the clump's upper left is lit, its lower right shaded, dark seams between clumps, a dark
## outline, speckled leaves and a cool shade over the lower part of the crown. Rows below
## `bottom` stay clear for the trunk.
func _crown(ox: int, blobs: Array, bottom: int) -> void:
	for y in bottom:
		for x in FRAME.x:
			var best := -9.0
			var second := -9.0
			var lit := 0.0
			for b: Vector3 in blobs:
				var dx := (x + 0.5 - b.x) / b.z
				var dy := (y + 0.5 - b.y) / b.z
				var depth := 1.0 - sqrt(dx * dx + dy * dy)
				if depth > best:
					second = best
					best = depth
					lit = -dx * 0.55 - dy * 0.85
				elif depth > second:
					second = depth
			if best < 0.0:
				continue
			var t := 3.3 + lit * 3.0 - (y / float(bottom)) * 1.4
			if best - second < 0.08 and second > 0.0:
				t -= 1.6 # seam between two clumps
			if (x * 7 + y * 13) % 11 == 0:
				t += 0.8 if lit > 0.0 else -0.8 # leaf speckle
			var c: Color = P.LUSH_LEAF[clampi(roundi(t), 1, 6)]
			if best < 0.1:
				c = P.LUSH_LEAF[0]
			img.set_pixel(ox + x, y, c)
	# Outline wherever the crown meets the clear.
	var edge := img.duplicate() as Image
	for y in bottom:
		for x in FRAME.x:
			if edge.get_pixel(ox + x, y).a > 0.0:
				continue
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var nx: int = x + d.x
				var ny: int = y + d.y
				if nx >= 0 and nx < FRAME.x and ny >= 0 and ny < bottom and edge.get_pixel(ox + nx, ny).a > 0.0 and edge.get_pixel(ox + nx, ny) != P.LUSH_BARK[0]:
					img.set_pixel(ox + x, y, P.LUSH_LEAF[0])
					break


## A trunk `half` px wide each side from the ground `foot` up to `top`, roots flaring at the
## foot, lit on the left, outlined.
func _trunk(cx: int, foot: int, top: int, half: int) -> void:
	for y in range(top - 8, foot):
		var flare := maxi(0, 4 - (foot - y)) # the roots spread over the last rows
		var hw := half + flare
		for x in range(cx - hw - 1, cx + hw + 1):
			var u := x - (cx - hw)
			var c: Color = P.LUSH_BARK[2]
			if x < cx - hw or x >= cx + hw:
				c = P.LUSH_BARK[0]
			elif u <= 1:
				c = P.LUSH_BARK[3]
			elif x >= cx + hw - 2:
				c = P.LUSH_BARK[1]
			elif (u + y / 3) % 4 == 0:
				c = P.LUSH_BARK[1] # bark grooves
			img.set_pixel(x, y, c)


func _shadow(cx: int, cy: int, rx: int, ry: int) -> void:
	for y in range(cy - ry, cy + ry + 1):
		for x in range(cx - rx, cx + rx + 1):
			var dx := float(x - cx) / rx
			var dy := float(y - cy) / ry
			if dx * dx + dy * dy <= 1.0 and y < FRAME.y:
				img.set_pixel(x, y, P.SHADOW)
