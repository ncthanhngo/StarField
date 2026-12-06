extends RefCounted
## Bến đò art for tools/generate_art.gd (through world_art.gd): the moored ferry boat
## (đò, 64x32, the ferryman at the stern) and the thatched riverside tea hut (quán nước, 64x64).

const P := preload("res://tools/art_palette.gd")
const WOOD := P.WOOD
const WOOD_HI := P.WOOD_HI
const WOOD_DARK := P.WOOD_DARK
const THATCH := Color("c8a050")

var w # world_art.gd; w.g is the generator with the shape helpers


func _init(world) -> void:
	w = world


func make_all() -> void:
	w._save(_boat(), "ferry_boat.png")
	w._save(_hut(), "tea_hut.png")
	w._save(_shrine(), "islet_shrine.png")


## 32x32: the little islet shrine (miếu): curled red-tiled roof, yellow walls, an incense
## bowl on the step.
func _shrine() -> Image:
	var img: Image = w._img(32, 32)
	var g = w.g
	g._rect(img, 4, 26, 24, 5, Color("9a948a"))
	g._rect(img, 4, 26, 24, 1, Color("c8c2b6"))
	g._rect(img, 8, 14, 16, 12, Color("e8c870"))
	g._rect(img, 13, 17, 6, 9, Color("7a2a1a"))
	g._rect(img, 14, 18, 4, 3, Color("f2c230"))
	for y in range(6, 14):
		var half := 6 + (y - 6) * 1.3
		g._rect(img, int(16 - half), y, int(half * 2), 1, Color("b8402a") if y % 2 == 0 else Color("983020"))
	g._rect(img, 2, 12, 3, 2, Color("b8402a"))
	g._rect(img, 27, 12, 3, 2, Color("b8402a"))
	g._px(img, 2, 11, Color("b8402a"))
	g._px(img, 29, 11, Color("b8402a"))
	g._rect(img, 14, 4, 4, 2, Color("f2c230"))
	g._rect(img, 13, 27, 6, 2, Color("6a6058"))
	for x in [14, 16, 18]:
		g._rect(img, x, 23, 1, 4, Color("c83020"))
		g._px(img, x, 22, Color("ffb040"))
	w.outline(img)
	return img


## Long wooden sampan with a curved woven roof (mui) in the middle and an oar at the back.
func _boat() -> Image:
	var img: Image = w._img(64, 32)
	var g = w.g
	for x in range(2, 62):
		var t := absf(x - 32) / 30.0
		var top := 20 + int(t * t * -6) + int(t * 2)
		var bottom := 27 - int(t * t * 6)
		g._rect(img, x, top, 1, bottom - top, WOOD)
		g._px(img, x, top, WOOD_HI)
	g._rect(img, 6, 26, 52, 1, WOOD_DARK)
	# curved woven roof
	for x in range(20, 44):
		var h := int(sqrt(maxf(0.0, 144.0 - pow(x - 32, 2))) * 0.75)
		g._rect(img, x, 20 - h, 1, h + 1, Color("8a6a3a"))
		if x % 3 == 0:
			g._rect(img, x, 20 - h, 1, h + 1, Color("6a4e28"))
	g._rect(img, 21, 20, 22, 2, Color("2a1a10"))
	# oar, and the ferryman (người lái đò) at the stern in a conical hat
	g._line(img, 54, 10, 62, 28, WOOD_DARK)
	g._rect(img, 49, 13, 5, 8, Color("3a4a6a"))
	g._rect(img, 50, 10, 3, 3, Color("e0b890"))
	for y in 3:
		g._rect(img, 47 + y * 2 - 1, 9 - y, 9 - y * 4 + 2, 1, Color("e8d8a0") if y < 2 else Color("f4ecc0"))
	g._rect(img, 52, 14, 3, 1, Color("e0b890"))
	w.outline(img)
	return img


## Open thatched hut on four posts, a counter with a teapot and cups, a bench in front.
func _hut() -> Image:
	var img: Image = w._img(64, 64)
	var g = w.g
	for x in [8, 54]:
		g._rect(img, x, 26, 3, 34, WOOD)
	g._rect(img, 6, 44, 52, 4, WOOD_HI)
	g._rect(img, 6, 48, 52, 10, WOOD)
	g._rect(img, 18, 39, 8, 5, Color("e8e0d0"))
	g._rect(img, 25, 40, 2, 2, Color("e8e0d0"))
	for x in [34, 40, 46]:
		g._rect(img, x, 41, 3, 3, Color("a8d8a0"))
	for y in range(6, 30):
		var half := 14 + int((y - 6) * 0.85)
		for x in range(32 - half, 32 + half):
			var c := THATCH if (x + y / 2) % 5 != 0 else THATCH.darkened(0.2)
			img.set_pixel(clampi(x, 0, 63), y, c)
	g._rect(img, 10, 29, 44, 2, THATCH.darkened(0.35))
	g._rect(img, 4, 60, 56, 3, WOOD_DARK)
	w.outline(img)
	return img
