extends RefCounted
## Landmarks for tools/generate_art.gd (through world_art.gd): the lighthouse on Hòn Đảo Xa
## (SeaIsleArea), the water mill at the ferry (FerryArea) and the farm's rowing boat. Each
## stands on its bottom centre.

const P := preload("res://tools/art_palette.gd")

var w # world_art.gd (outline, shade_volume, bake_shadow, _planks, _img, _save); w.g draws shapes
var g
var rng := RandomNumberGenerator.new()


func _init(world) -> void:
	w = world
	g = world.g
	rng.seed = 61


func make_all() -> void:
	w._save(_finish(_lighthouse()), "lighthouse.png")
	w._save(_finish(_watermill()), "watermill.png")
	w._save(_boat(), "boat.png")


func _finish(img: Image) -> Image:
	w.shade_volume(img)
	w.outline(img)
	w.bake_shadow(img, Vector2i(4, 2))
	return img


func _stone_base(img: Image, x: int, y: int, width: int, h: int) -> void:
	g._rect(img, x, y, width, h, P.STONE_DARK)
	for py in range(y + 1, y + h - 1, 3):
		for px in range(x + 1 + (py / 3 % 2) * 2, x + width - 2, 5):
			g._rect(img, px, py, 4, 2, P.STONE.lightened(rng.randf_range(-0.05, 0.1)))


## 40x88: white tower with red bands, a lantern room with a warm light and a red cap.
func _lighthouse() -> Image:
	var img: Image = w._img(40, 88)
	var cx := 18
	_stone_base(img, cx - 12, 78, 24, 8)
	for y in range(24, 78):
		var half := 7 + (y - 24) / 9
		var band := ((y - 24) / 10) % 2 == 1
		var c: Color = Color("c44a3a") if band else P.TRIM
		g._rect(img, cx - half, y, half * 2, 1, c)
	g._rect(img, cx - 3, 66, 6, 12, P.WOOD_DARK)
	g._rect(img, cx - 2, 44, 4, 5, P.GLASS_DARK)
	g._rect(img, cx - 10, 22, 20, 3, P.STONE_DARK) # gallery
	g._rect(img, cx - 6, 12, 12, 10, Color("ffe08a"))
	g._rect(img, cx - 1, 12, 2, 10, P.STONE_DARK)
	g._px(img, cx - 4, 14, Color.WHITE)
	for y in range(3, 12):
		var half := (y - 3) * 7 / 9 + 1
		g._rect(img, cx - half, y, half * 2, 1, Color("9a3634") if y > 6 else Color("c44a3a"))
	g._rect(img, cx - 1, 0, 2, 3, P.STONE_DARK)
	return img


## 72x64: a mill house on the river bank with a big paddle wheel at its side.
func _watermill() -> Image:
	var img: Image = w._img(72, 64)
	_stone_base(img, 4, 52, 44, 10)
	w._planks(img, Rect2i(6, 28, 40, 24), P.WOOD, 4)
	for y in range(8, 30):
		var half := (y - 8) + 4
		g._rect(img, maxi(26 - half, 2), y, mini(half * 2, 48), 1, Color("44506e") if y % 3 else Color("2e3048"))
	g._rect(img, 22, 40, 8, 12, P.WOOD_DARK)
	g._rect(img, 10, 34, 8, 6, P.TRIM)
	g._rect(img, 11, 35, 6, 4, P.GLASS_DARK)
	g._rect(img, 34, 34, 8, 6, P.TRIM)
	g._rect(img, 35, 35, 6, 4, P.GLASS_DARK)
	# The wheel: rim, spokes and paddles, half in the water.
	var c := Vector2(56, 44)
	for k in 360:
		var a := deg_to_rad(k)
		g._px(img, roundi(c.x + cos(a) * 13), roundi(c.y + sin(a) * 13), P.WOOD_DARK)
		g._px(img, roundi(c.x + cos(a) * 12), roundi(c.y + sin(a) * 12), P.WOOD)
	for k in 8:
		var a := k * TAU / 8.0
		g._line(img, roundi(c.x), roundi(c.y), roundi(c.x + cos(a) * 12), roundi(c.y + sin(a) * 12), P.WOOD_DARK)
		g._rect(img, roundi(c.x + cos(a) * 13) - 1, roundi(c.y + sin(a) * 13) - 1, 3, 3, P.WOOD_HI)
	g._disc(img, c.x, c.y, 2.5, P.STONE_DARK)
	return img


## 36x16: a rowing boat seen from above, lying on the water.
func _boat() -> Image:
	var img: Image = w._img(36, 16)
	g._ellipse(img, 18, 8, 16, 6, P.WOOD_DARK)
	g._ellipse(img, 18, 8, 14, 4.5, P.WOOD)
	g._ellipse(img, 18, 8, 11, 3, P.WOOD_HI.darkened(0.15))
	for x in [12, 24]:
		g._rect(img, x, 4, 2, 9, P.WOOD_DARK)
	w.outline(img)
	return img
