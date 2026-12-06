extends RefCounted
## Rừng Thông art for tools/generate_art.gd (through world_art.gd): the waterfall (thác)
## pouring down a mossy rock face into the forest pool, 4 animation frames of 96x64.

const ROCK := Color("6e6a62")
const ROCK_HI := Color("948e82")
const ROCK_DARK := Color("47433e")
const MOSS := Color("4f8a34")
const MOSS_HI := Color("78b048")
const WATER := Color("5aa8e0")
const WATER_HI := Color("bfe6ff")
const FOAM := Color("f2fbff")

var w # world_art.gd; w.g is the generator with the shape helpers
var rng := RandomNumberGenerator.new()


func _init(world) -> void:
	w = world
	rng.seed = 909


func make_all() -> void:
	w._save(_waterfall(), "waterfall.png")


func _waterfall() -> Image:
	var img: Image = w._img(384, 64)
	var g = w.g
	for f in 4:
		var ox := f * 96
		rng.seed = 909 # the same rock face in every frame
		# rock face: stacked boulders, moss along the top
		g._rect(img, ox, 8, 96, 54, ROCK_DARK)
		for i in 26:
			var cx := ox + rng.randi_range(4, 92)
			var cy := rng.randi_range(14, 56)
			g._ellipse(img, cx, cy, rng.randf_range(6, 11), rng.randf_range(4, 7), ROCK)
			g._ellipse(img, cx - 2, cy - 2, 3, 2, ROCK_HI)
		for x in 96:
			var h := 6 + int(sin(x * 0.4) * 2.0 + sin(x * 1.3))
			g._rect(img, ox + x, 4, 1, h, MOSS)
			g._px(img, ox + x, 4, MOSS_HI)
		for i in 10:
			g._ellipse(img, ox + rng.randi_range(4, 92), rng.randi_range(18, 54), 3, 1.5, MOSS)
		# the falling water: a column with streaks sliding down each frame
		g._rect(img, ox + 32, 2, 32, 60, WATER)
		g._rect(img, ox + 30, 4, 2, 56, WATER.darkened(0.15))
		g._rect(img, ox + 64, 4, 2, 56, WATER.darkened(0.15))
		for col in range(33, 63, 3):
			var phase := (col * 7 + f * 8) % 16
			for y in range(phase - 16, 62, 16):
				g._rect(img, ox + col, maxi(y, 2), 1, clampi(y + 7, 2, 62) - maxi(y, 2), WATER_HI)
		# foam where it lands
		for i in 14:
			var fx := ox + 30 + rng.randi_range(0, 36)
			g._ellipse(img, fx, 60 - (i + f) % 3, rng.randf_range(2, 4), 2, FOAM)
	return img
