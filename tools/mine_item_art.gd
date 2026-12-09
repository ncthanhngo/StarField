extends RefCounted
## Item icons of the deep mine from index FIRST on (MineDB, ItemDB): new ore and creature
## loot, boss trophies, the stone heart, weapons, armour, rings, the cooking and the buff
## symbols. One table row per icon: a shape and its colours. Called by tools/item_art_extra.gd.

const P := preload("res://tools/art_palette.gd")
const FIRST := 158
## [shape, main colour, accent colour] in ItemDB icon order from FIRST.
const ICONS := [
	["ore", "8a7ab8", "d8d0f8"], # tinh_kim_ore
	["thread", "e8e4f0", "b8b0c8"], # to_nhen
	["slime", "7ad8e8", "d8f8ff"], # chat_nhon
	["scale", "c8502a", "f0a060"], # vay_ran
	["essence", "a890e8", "f0e8ff"], # tinh_chat_ma
	["scale", "5aa8d8", "c8ecff"], # vay_thuong_luong
	["fang", "f08040", "fff0c8"], # nanh_hoa_xa
	["orb", "f070b0", "fff0f8"], # ngoc_ho_ly
	["heart", "a08c80", "e05a5a"], # tim_da
	["sword", "a898e0", "e8e0ff"], # kiem tinh kim (sword tier 5)
	["sword", "f2c230", "fff4b0"], # kiem_thach_sanh
	["dagger", "e08a3a", "f8c890"], # dao_gam_dong
	["dagger", "8ad0f0", "e8f8ff"], # dao_gam_bang
	["dagger", "e04050", "ffb0a0"], # dao_gam_hoa_ngoc
	["hammer", "8a5a34", "c08a55"], # bua_go_lim
	["hammer", "7ab8e0", "d8f0ff"], # bua_da_bang
	["hammer", "d04a2a", "f8a040"], # bua_nham_thach
	["armor", "a8703f", "d8a070"], # ao_da
	["armor", "e08a3a", "f8c890"], # ao_vay_dong
	["armor", "6ab0e0", "d0f0ff"], # giap_vay_bang
	["armor", "c04a2a", "f09050"], # giap_nham
	["armor", "8a7ab8", "e0d8ff"], # giap_tinh_kim
	["ring", "f2c230", "f8f070"], # nhan_dom_dom
	["ring", "a8a8b8", "e04040"], # nhan_nam_cham
	["ring", "f2c230", "6ad86a"], # nhan_hoi_suc
	["ring", "c8c8d0", "e04050"], # nhan_chien_binh
	["ring", "f2c230", "f07030"], # nhan_hoa_xa
	["ring", "f2c230", "1e9a4a"], # nhan_luc_bao
	["bowl", "6cc04a", "e8f0d8"], # canh_rau_ma
	["plate", "8a5a34", "e0a060"], # ca_loc_nuong
	["pot", "a8a8b0", "e8c070"], # lau_ca_linh
	["plate", "c86030", "f0c060"], # ga_nuong
	["bowl", "8ac86a", "f0e0a0"], # che_dau_xanh
	["bowl", "a0603a", "f0e0c8"], # chao_linh_chi
	["plate", "6aa0c8", "f0a8a0"], # goi_ca_thu
	["rice", "f4f0e6", "3a3a50"], # com_nam
	["buff_attack", "e04040", "ffd0c0"],
	["buff_defense", "6a8ab8", "d8e8ff"],
	["buff_speed", "5cb83a", "e0f8c8"],
	["buff_mining", "a08c80", "f2c230"],
	["buff_luck", "f2c230", "fff4b0"],
	["sword", "6a5040", "c89a6a"], # kiem_dong_den
	["sword", "8ad0f0", "e8f8ff"], # kiem_bang_ngoc
	["sword", "e04a2a", "f8c060"], # kiem_hoa_long
	["sword", "a8b0c0", "eef2f8"], # kiem_thep
	["sword", "4a7ab8", "b8d8f8"], # kiem_lam
	["sword", "3a3a50", "8a8aa8"], # kiem_hac_thiet
]

var g # the generator (tools/generate_art.gd)


func _init(generator) -> void:
	g = generator


func count() -> int:
	return ICONS.size()


func draw(c: Image, i: int) -> void:
	var row: Array = ICONS[i]
	var a := Color(row[1])
	var b := Color(row[2])
	var d := a.darkened(0.35)
	match row[0]:
		"ore":
			g._ellipse(c, 8, 9, 6, 5, Color("5e5468"))
			g._ellipse(c, 7.5, 8.5, 5, 4, Color("8e8a98"))
			for p in [Vector2i(5, 7), Vector2i(9, 6), Vector2i(10, 10), Vector2i(6, 11)]:
				g._rect(c, p.x, p.y, 2, 2, a)
				g._px(c, p.x, p.y, b)
		"thread":
			g._disc(c, 8, 8, 5.5, a)
			for k in 4:
				g._line(c, 3 + k * 2, 4, 12 - k, 13, b)
			g._px(c, 6, 6, Color.WHITE)
		"slime":
			g._ellipse(c, 8, 10, 6, 4.5, a)
			g._ellipse(c, 8, 7, 4, 4, a)
			g._ellipse(c, 6.5, 6.5, 1.5, 1.5, b)
			g._px(c, 10, 9, d)
		"scale":
			for k in 3:
				g._ellipse(c, 5 + k * 3, 6 + k * 2, 3.5, 3, d)
				g._ellipse(c, 5 + k * 3, 5.5 + k * 2, 2.8, 2.2, a)
				g._px(c, 4 + k * 3, 5 + k * 2, b)
		"essence":
			g._ellipse(c, 8, 9, 4, 5, Color(a, 0.7))
			g._ellipse(c, 8, 9, 2.5, 3.5, a)
			g._ellipse(c, 8, 9, 1.2, 1.8, b)
			g._px(c, 7, 3, a)
			g._px(c, 9, 2, b)
		"fang":
			for y in 11:
				var w := maxi(5 - y / 2, 1)
				g._rect(c, 7 - w / 2 + y / 4, 2 + y, w, 1, a if y > 2 else b)
		"orb":
			g._disc(c, 8, 8, 5.5, d)
			g._disc(c, 8, 8, 4.5, a)
			g._disc(c, 6.5, 6.5, 1.6, b)
		"heart":
			g._disc(c, 5.5, 6.5, 3.5, a)
			g._disc(c, 10.5, 6.5, 3.5, a)
			for y in 6:
				g._rect(c, 2 + y, 7 + y, 12 - y * 2, 1, a)
			g._disc(c, 5.5, 6.5, 2, b)
			g._px(c, 4, 5, Color.WHITE)
			g._line(c, 8, 4, 9, 9, d)
		"sword":
			g._line(c, 3, 12, 12, 3, a)
			g._line(c, 4, 12, 13, 3, b)
			g._line(c, 3, 9, 6, 12, Color("5e3434"))
			g._rect(c, 2, 12, 2, 2, Color("b0683c"))
		"dagger":
			g._line(c, 4, 11, 10, 5, a)
			g._line(c, 5, 11, 11, 5, b)
			g._line(c, 3, 9, 6, 12, Color("5e3434"))
			g._rect(c, 2, 12, 2, 2, Color("b0683c"))
		"hammer":
			g._line(c, 4, 13, 9, 8, Color("8a5a34"))
			g._rect(c, 6, 2, 8, 6, d)
			g._rect(c, 6, 2, 8, 4, a)
			g._rect(c, 7, 2, 6, 1, b)
		"armor":
			g._rect(c, 4, 3, 8, 11, a)
			g._rect(c, 2, 3, 3, 5, a)
			g._rect(c, 11, 3, 3, 5, a)
			g._rect(c, 6, 3, 4, 2, d)
			for y in [7, 10]:
				g._rect(c, 5, y, 6, 1, b)
			g._rect(c, 4, 13, 8, 1, d)
		"ring":
			g._disc(c, 8, 10, 4.5, a)
			g._disc(c, 8, 10, 2.5, Color(0, 0, 0, 0))
			g._ellipse(c, 8, 4.5, 2.5, 2, b)
			g._px(c, 7, 4, Color.WHITE)
		"bowl":
			g._ellipse(c, 8, 8, 6, 2, b)
			g._ellipse(c, 8, 8, 5, 1.5, a)
			for y in 4:
				g._rect(c, 2 + y, 9 + y, 12 - y * 2, 1, Color("c05a3a") if y < 3 else Color("5e2430"))
		"plate":
			g._ellipse(c, 8, 10, 7, 3, Color("e8ecef"))
			g._ellipse(c, 8, 9, 5, 2.5, a)
			g._ellipse(c, 7, 8.5, 3, 1.5, b)
		"pot":
			g._rect(c, 3, 7, 10, 6, a)
			g._rect(c, 2, 6, 12, 2, a.lightened(0.2))
			g._ellipse(c, 8, 6, 5, 1.5, b)
			g._rect(c, 5, 2, 1, 3, Color(1, 1, 1, 0.6))
			g._rect(c, 9, 1, 1, 3, Color(1, 1, 1, 0.6))
		"rice":
			for y in 10:
				var w := 2 + y
				g._rect(c, 8 - w / 2, 3 + y, w, 1, a)
			g._rect(c, 4, 10, 8, 3, b)
			for p in [Vector2i(6, 6), Vector2i(9, 8), Vector2i(7, 9)]:
				g._px(c, p.x, p.y, Color("3a3a50"))
		"buff_attack":
			g._line(c, 3, 12, 12, 3, b)
			g._line(c, 3, 3, 12, 12, b)
			g._disc(c, 8, 8, 2.5, a)
		"buff_defense":
			for y in 11:
				var w := 10 - maxi(y - 5, 0) * 2
				g._rect(c, 8 - w / 2, 3 + y, w, 1, a)
			g._rect(c, 7, 4, 2, 7, b)
		"buff_speed":
			for k in 3:
				g._line(c, 3 + k * 3, 4, 7 + k * 3, 8, a)
				g._line(c, 7 + k * 3, 8, 3 + k * 3, 12, a)
			g._px(c, 10, 8, b)
		"buff_mining":
			g._line(c, 4, 13, 11, 6, Color("8a5a34"))
			g._line(c, 6, 3, 14, 7, a)
			g._line(c, 6, 4, 13, 7, a)
			g._px(c, 13, 6, b)
		"buff_luck":
			for k in 4:
				var p: Vector2 = Vector2(8, 8) + Vector2.from_angle(k * PI / 2.0) * 3.0
				g._disc(c, p.x, p.y, 2.6, a)
			g._disc(c, 8, 8, 1.5, b)
			g._line(c, 8, 10, 10, 14, Color("2f7a2a"))
