extends RefCounted
## Item icons from index FIRST on, after the deep mine's: the forty artifacts of the Nhà
## truyền thống (HeritageDB), clay, the lucky ring and bronze statue, the dig spot drawn on the
## ground, the fruit trees' young trees and fruit (OrchardDB), the beehive, and the barn and
## duck produce, the processing machines and their goods (MachineDB). One table row per icon: a shape and two colours. Called by
## tools/item_art_extra.gd after tools/mine_item_art.gd.

const P := preload("res://tools/art_palette.gd")
const FIRST := 205
## [shape, main colour, accent colour] in ItemDB icon order from FIRST.
const ICONS := [
	["drum", "7a8a5a", "c8b070"], # manh_trong_dong
	["coin", "8a7a4a", "c8b878"], # tien_dong_co
	["seal", "8a5a34", "e0a060"], # an_go
	["vase", "e8ecf0", "3a5aa8"], # binh_gom_lam
	["figure", "5e3434", "a8703f"], # tuong_go
	["plow", "6a6a78", "a8a8b8"], # luoi_cay
	["arrow", "a07838", "e0c070"], # mui_ten_dong
	["axe_stone", "7a7a80", "b8b8c0"], # riu_da
	["axe_bronze", "a07838", "e0c070"], # riu_dong
	["bowl", "7ab8a0", "c8ecd8"], # bat_men_ngoc
	["bell", "a07838", "e8c870"], # chuong_dong
	["lamp", "b0683c", "f2c230"], # den_dau
	["comb", "4a3a34", "8a7060"], # luoc_sung
	["hairpin", "c8ccd8", "f2c230"], # tram_bac
	["mirror", "b08a48", "f0e0a8"], # guong_dong
	["pipe", "a8803c", "e0c070"], # dieu_cay
	["fan", "d8b870", "c44a3a"], # quat_nan
	["jar", "6e4526", "a8703f"], # hu_sanh
	["stamp", "c0703c", "e0a060"], # con_dau
	["tablet", "8a8a90", "c8c8d0"], # manh_bia_da
	["tile", "a8503a", "d87a50"], # ngoi_am_duong
	["calf", "b8683a", "e09860"], # nghe_dat_nung
	["elephant", "8a6040", "c09060"], # voi_gom
	["censer", "a07838", "e8c870"], # lu_huong
	["shuttle", "a8703f", "e0a060"], # thoi_det
	["pot3", "a07838", "e0c070"], # noi_dong
	["beads", "b03a30", "f08070"], # chuoi_ma_nao
	["earring", "4aa870", "a8e8c0"], # khuyen_tai_da
	["dagger", "a07838", "e0c070"], # dao_dong_co
	["compass", "8a5a34", "e04040"], # la_ban
	["cup", "d8d0b0", "6a6050"], # chen_men_ran
	["teapot", "8a4a34", "c07050"], # am_dat
	["woodblock", "8a5a34", "3a3a50"], # ban_khac_go
	["anchor", "7a7a80", "b0b0b8"], # mo_neo_da
	["sinkers", "6a6a78", "a8a8b8"], # chi_luoi
	["coins", "8a9098", "c8ccd0"], # tien_kem
	["bangle", "6ab890", "c8f0d8"], # vong_ngoc
	["dragon", "8a8a90", "d0d0d8"], # dau_rong_da
	["tube", "b02a2a", "f2c230"], # ong_sac_phong
	["box", "3a2a30", "c8e0e8"], # hop_trau
	["clay", "a8603a", "d08860"], # dat_set
	["ring", "f2c230", "4aa870"], # nhan_may_man
	["statue", "a07838", "e8c870"], # tuong_dong
	["dig", "6e4526", "a8703f"], # the dig spot on the ground (not an item)
	["sapling", "c43a4a", "5cb83a"], # cay_vai
	["sapling", "c8a868", "5cb83a"], # cay_nhan
	["sapling", "f2c230", "4aa83a"], # cay_xoai
	["sapling", "a8d050", "3f8f2f"], # cay_buoi
	["sapling", "f08030", "5cb83a"], # cay_hong
	["sapling", "f8a020", "2f7a2a"], # cay_quat
	["lychee", "d83a48", "f8a0a0"], # vai
	["longan", "c8a868", "f0e0b0"], # nhan
	["mango", "f2c230", "8cc96a"], # xoai
	["pomelo", "a8d050", "e8f0a0"], # buoi
	["persimmon", "f08030", "f8c070"], # hong
	["kumquat", "f8a020", "ffe080"], # quat
	["hive", "d8a850", "6e4526"], # to_ong
	["milk", "f4f4f0", "4a8ad0"], # sua_bo
	["milk", "f4f0e0", "8ab048"], # sua_de
	["egg", "d8e8e0", "a8c8b8"], # trung_vit
	["feather", "f4f4f0", "c8d0d8"], # long_vit
	["bottle", "a05a20", "e8d8a8"], # nuoc_mam
	["bottle", "b03050", "f0d0a0"], # ruou_trai
	["bottle", "e8d8a0", "8a6a3a"], # ruou_bap
	["sugar", "a8662c", "d89a58"], # duong_thot_not
	["dried_fish", "b08a58", "6e4526"], # ca_kho
	["dried_fruit", "e8902c", "a85a20"], # trai_say
	["dried_mushroom", "8a6a4a", "c8a878"], # nam_say
	["cheese", "f2d060", "c8a030"], # pho_mai
	["cheese", "f4f0e0", "c8c0a0"], # pho_mai_de
	["urn", "8a5a34", "c8a070"], # chum_mam
	["wine_jar", "6e4526", "d83a48"], # vo_ruou
	["pot", "5a5a68", "a8a8b8"], # noi_duong
	["kiln", "a0503a", "f8a020"], # lo_say
	["press", "a8743c", "f4f0e0"], # may_pho_mai
	["cask", "8a5a34", "5a5a68"], # thung_u
	["log", "8a3a2c", "c8704a"], # go_lim
	["claypot", "6e4526", "a05a20"], # ca_kho_to
	["flan", "f2c860", "8a4a20"], # banh_flan
	["bowl", "e8d8a8", "c8a868"], # che_nhan
	["salad", "f4f4f0", "f08a7a"], # goi_buoi
	["jam_tray", "c44a3a", "f2c230"], # mut_tet
	["fish", "5a5a48", "c8c0a0", {"rx": 6.5, "ry": 2.6, "marks": ["spots", "whiskers"]}], # fish_chien
	["fish", "8a9aa8", "e8eef2", {"rx": 4.5, "ry": 2.4, "marks": ["red_fins"]}], # fish_mat
	["fish", "3a8a6a", "c8e8d0", {"rx": 5.0, "ry": 2.8, "marks": ["dorsal"]}], # fish_dam_xanh
	["tea", "3f8f2f", "c8e8b0"], # che_shan
	["root", "e8c890", "8a6a3a"], # sam_nui
	["bottle", "6a8a3a", "f4ecd0"], # thuoc_bo
	["vial", "5cb83a", "e8e0c0"], # dau_gio
	["urn", "4a3020", "f2c230"], # cao_sam
	["vase", "8a5a34", "c8823a"], # binh_gom
	["planter", "b05a3a", "5cb83a"], # chau_gom
	["buffalo", "a0503a", "6e3a20"], # tuong_gom
	["rod", "5a8ac8", "e04a3a"], # rod_training
	["rod", "3aa898", "f2c230"], # rod_fiberglass
	["rod", "8a5ac8", "f2c230"], # rod_tinh_kim
	["helmet", "c8a040", "5e3434"], # mu_tho_mo
	["notebook", "6e4526", "e8dcc0"], # so_tay_1
	["notebook", "3a5a6e", "e8dcc0"], # so_tay_2
	["photo", "e8dcc0", "8a7a66"], # anh_cu
	["letter", "e8dcc0", "c44a3a"], # thu_ong_bay
	["blueprint", "3a5aa8", "d4f0f6"], # ban_ve_mo
	["bait", "e8885a", "c8a868"], # moi_ra_khoi
	["kite", "e04a3a", "f2c230"], # dieu_giay
	["seedbag", "c8a868", "6e4526"], # phi_lao_seed
	["sapling", "2f6a2a", "8a5a34"], # cay_phi_lao
	["batbox", "8a5a34", "3a2a20"], # hop_doi
	["guano", "6a5a48", "4a3e30"], # phan_doi
	["guano", "4a4a30", "c8a040"], # phan_doi_tot
	["lamp", "c8a040", "f8e070"], # den_dat_2
	["desk", "8a5a34", "6a6a78"], # bo_ban_ghe
	["cutting", "4aa850", "e04a8a"], # hom_thanh_long
	["dragonfruit", "e04a8a", "6ac050"], # thanh_long
	["fish", "c8c0a8", "f2eee0", {"rx": 4.5, "ry": 1.8}], # fish_duc
	["fish", "4a7a9a", "d8e4ea", {"rx": 4.5, "ry": 2.2, "marks": ["stripes"]}], # fish_nuc
	["fish", "5a8a7a", "d0e0d8", {"rx": 5.0, "ry": 2.4, "marks": ["dorsal"]}], # fish_song
	["fish", "8a9aa0", "e8ecee", {"rx": 6.0, "ry": 3.4, "marks": ["dorsal"]}], # fish_be
	["fish", "3ab0a0", "f0a0b8", {"rx": 5.0, "ry": 3.2, "marks": ["spots"]}], # fish_mo
	["fish", "3a3e48", "b0b4bc", {"rx": 6.8, "ry": 2.8, "marks": ["stripes"]}], # fish_bop
	["fish", "9aa0a8", "e8eaee", {"rx": 6.0, "ry": 2.4, "marks": ["whiskers"]}], # fish_dua
	["fish", "b0a060", "e8e0b8", {"rx": 3.8, "ry": 2.4, "marks": ["spots"]}], # fish_kinh
	["fish", "d8c890", "f4ecd0", {"rx": 3.5, "ry": 1.6}], # fish_bong_cat
	["fish", "6a7a70", "d8e0d8", {"rx": 6.2, "ry": 3.0, "marks": ["dorsal"]}], # fish_chem
	["fish", "4a5a2a", "e8d870", {"shape": "eel", "len": 14}], # fish_chinh_bong
	["rope", "c8a868", "8a6a44"], # day_thung
	["fish", "c8ccd8", "f4f2e8", {"rx": 5.5, "ry": 5.0, "marks": ["dorsal"]}], # fish_mat_trang
	["ingot", "c87a3a", "f0b070"], # copper_bar
	["ingot", "8a96a4", "d8e0e8"], # iron_bar
	["ingot", "d8a830", "fff0a0"], # gold_bar
	["kiln", "6a6a78", "f86020"], # lo_nung
	["banh_tet", "3f8a52", "e8dca0"], # banh_tet
	["paper_lantern", "d83a2a", "f2c230"], # den_long
	["fish", "e8c050", "f8e8a0", {"rx": 6.5, "ry": 3.0, "marks": ["spots"]}], # fish_mu_vang
	["fish", "c8d0d8", "f4f0e6", {"rx": 7.0, "ry": 2.4, "marks": ["stripes"]}], # fish_bop_bac
	["fish", "4a5a6a", "a6dcec", {"rx": 7.0, "ry": 2.8, "marks": ["whiskers"]}], # fish_tra_dau_bien
	["fish", "a6dcec", "f4f0e6", {"rx": 5.0, "ry": 4.0, "marks": ["dorsal"]}], # fish_mat_trang_ran
	["fish", "2a3a58", "e8c050", {"rx": 7.5, "ry": 1.8, "marks": ["spots"]}], # fish_chinh_bong_sau
]

var g # the generator (tools/generate_art.gd)
var _extra # tools/item_art_extra.gd, for its fish drawing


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
		"fish": # the fish drawing of item_art_extra.gd, with this row's colours and shape
			if _extra == null:
				_extra = load("res://tools/item_art_extra.gd").new(g)
			var f: Dictionary = row[3].duplicate()
			f.body = row[1]
			f.belly = row[2]
			_extra._fish(c, f)
		"rod": # a slim painted rod with a reel, its line and a red float
			g._line(c, 2, 14, 13, 3, a)
			g._line(c, 2, 14, 4, 12, d)
			g._disc(c, 5, 11, 1.5, P.STONE)
			g._line(c, 13, 3, 13, 10, P.TRIM)
			g._disc(c, 13, 11, 1.5, b)
		"helmet": # an old miner's helmet, dented, with its lamp and the letters B.T.
			g._ellipse(c, 8, 9, 6, 5, a)
			g._rect(c, 1, 10, 14, 2, d)
			g._rect(c, 2, 12, 12, 2, Color(0, 0, 0, 0))
			g._disc(c, 8, 6, 1.5, P.STONE_HI)
			g._px(c, 6, 9, b)
			g._px(c, 10, 9, b)
			g._px(c, 5, 6, a.lightened(0.35))
		"notebook": # a worn notebook with a strap
			g._rect(c, 3, 2, 10, 13, a)
			g._rect(c, 4, 3, 8, 11, a.lightened(0.12))
			g._rect(c, 12, 3, 1, 11, b)
			g._line(c, 3, 8, 13, 8, d)
			g._px(c, 6, 5, b)
			g._px(c, 8, 5, b)
		"photo": # a faded photo: two figures before a house
			g._rect(c, 2, 3, 12, 11, a)
			g._rect(c, 3, 4, 10, 9, b.lightened(0.3))
			g._rect(c, 5, 6, 6, 3, b)
			g._line(c, 4, 6, 8, 4, b.darkened(0.2))
			g._line(c, 8, 4, 12, 6, b.darkened(0.2))
			g._rect(c, 5, 9, 1, 4, d)
			g._rect(c, 10, 9, 1, 4, d)
		"letter": # a folded letter with a red seal
			g._rect(c, 2, 4, 12, 9, a)
			g._line(c, 2, 4, 8, 9, P.STONE)
			g._line(c, 13, 4, 8, 9, P.STONE)
			g._disc(c, 8, 9, 1.5, b)
		"blueprint": # a rolled mine plan, half open
			g._rect(c, 3, 3, 10, 10, a)
			g._line(c, 4, 5, 11, 5, b)
			g._line(c, 6, 5, 6, 11, b)
			g._line(c, 6, 9, 11, 9, b)
			g._rect(c, 2, 3, 2, 10, a.darkened(0.25))
			g._rect(c, 12, 3, 2, 10, a.darkened(0.25))
		"bait": # a paper twist of dried shrimp
			g._rect(c, 3, 5, 10, 9, b)
			g._line(c, 3, 5, 8, 2, b.darkened(0.2))
			g._line(c, 12, 5, 8, 2, b.darkened(0.2))
			for k in 3:
				g._ellipse(c, 5 + k * 3, 9 + (k % 2), 1.5, 1, a)
				g._px(c, 4 + k * 3, 8 + (k % 2), a.lightened(0.3))
		"kite": # a diamond paper kite with a cross frame and a tail of bows
			for y in range(1, 10):
				var w := 4 - absi(y - 5) if y > 5 else y - 1
				for x in range(8 - w, 9 + w):
					g._px(c, x, y, a if (x < 8) == (y < 5) else a.lightened(0.25))
			g._line(c, 8, 1, 8, 9, d)
			g._line(c, 4, 5, 12, 5, d)
			g._line(c, 8, 9, 10, 15, P.STONE)
			g._px(c, 9, 12, b)
			g._px(c, 10, 14, b)
		"seedbag": # a little cloth bag of seeds, tied at the neck
			g._ellipse(c, 8, 10, 5, 4.5, a)
			g._rect(c, 6, 3, 4, 3, a.lightened(0.1))
			g._line(c, 5, 6, 11, 6, b)
			for p: Vector2i in [Vector2i(6, 10), Vector2i(9, 9), Vector2i(10, 12), Vector2i(7, 12)]:
				g._px(c, p.x, p.y, b)
		"batbox": # a wooden bat box: a pitched roof, planks, the slot underneath
			g._rect(c, 4, 4, 8, 10, a)
			g._line(c, 3, 5, 8, 1, d)
			g._line(c, 13, 5, 8, 1, d)
			g._line(c, 4, 8, 11, 8, d)
			g._line(c, 4, 11, 11, 11, d)
			g._rect(c, 5, 13, 6, 1, b)
			g._px(c, 6, 6, a.lightened(0.3))
		"guano": # a paper sack of bat guano, a dark heap spilling out
			g._rect(c, 3, 5, 10, 10, Color("c8b08a"))
			g._line(c, 3, 5, 12, 5, Color("a08a68"))
			g._ellipse(c, 8, 5, 4, 2, a)
			g._px(c, 7, 4, b)
			g._px(c, 9, 5, b.lightened(0.3))
			g._ellipse(c, 8, 11, 2, 1.5, a)
		"lamp": # a miner's carbide lamp with a bright flame
			g._rect(c, 6, 7, 5, 7, a)
			g._rect(c, 5, 13, 7, 2, d)
			g._line(c, 11, 8, 13, 6, d)
			g._disc(c, 13, 4, 2, b)
			g._px(c, 13, 3, Color.WHITE)
			g._line(c, 8, 7, 8, 4, d)
		"desk": # a school desk and bench: wooden top on iron legs
			g._rect(c, 2, 5, 12, 2, a)
			g._line(c, 3, 7, 3, 13, b)
			g._line(c, 12, 7, 12, 13, b)
			g._rect(c, 4, 10, 8, 1, a.darkened(0.15))
			g._px(c, 4, 5, a.lightened(0.3))
		"cutting": # a dragon fruit cutting: a three-winged green stem, a pink bud
			g._rect(c, 7, 4, 3, 11, a)
			g._line(c, 6, 5, 6, 14, a.darkened(0.25))
			g._line(c, 10, 5, 10, 14, a.lightened(0.2))
			g._ellipse(c, 8, 3, 2, 2, b)
		"dragonfruit": # a pink dragon fruit with green-tipped scales
			g._ellipse(c, 8, 9, 5, 5.5, a)
			for p: Vector2i in [Vector2i(4, 6), Vector2i(12, 7), Vector2i(6, 13), Vector2i(11, 12), Vector2i(8, 4)]:
				g._px(c, p.x, p.y, b)
			g._px(c, 6, 7, a.lightened(0.35))
		"sapling": # a casuarina seedling: a thin stem and drooping needle sprays
			g._line(c, 8, 15, 8, 3, b)
			for k in 4:
				var y := 3 + k * 3
				g._line(c, 8, y, 4 - k / 2, y + 3, a)
				g._line(c, 8, y, 12 + k / 2, y + 3, a.lightened(0.15))
		"rope": # a coil of rope, its loose end hanging down
			for r in [5.5, 4.0, 2.5]:
				for k in 24:
					var t := k * TAU / 24.0
					g._px(c, roundi(8 + cos(t) * r), roundi(7 + sin(t) * r * 0.8), a if k % 3 else b)
			g._line(c, 13, 8, 14, 14, a)
			g._px(c, 14, 15, b)
		"tea": # a sprig of downy tea leaves
			g._line(c, 8, 14, 8, 3, P.WOOD_DARK)
			for k in 4:
				var y := 4 + k * 3
				g._ellipse(c, 6 if k % 2 else 10, y, 2.5, 1.5, a)
				g._px(c, 6 if k % 2 else 10, y - 1, b)
		"root": # a forked ginseng root with leaves
			g._ellipse(c, 8, 9, 2.5, 4, a)
			g._line(c, 7, 12, 4, 15, a)
			g._line(c, 9, 12, 12, 15, a)
			g._line(c, 8, 5, 8, 2, P.LEAF_DARK)
			g._ellipse(c, 6, 2, 2, 1, P.LEAF)
			g._ellipse(c, 10, 2, 2, 1, P.LEAF)
			g._px(c, 8, 9, b)
		"vial": # a tiny green oil bottle
			g._rect(c, 6, 6, 4, 8, a)
			g._rect(c, 7, 3, 2, 3, b)
			g._rect(c, 6, 9, 4, 2, b)
		"vase": # a brown glazed vase
			g._ellipse(c, 8, 10, 5, 4.5, a)
			g._rect(c, 6, 3, 4, 4, a)
			g._rect(c, 5, 2, 6, 1, d)
			g._line(c, 4, 10, 12, 10, b)
			g._px(c, 6, 8, a.lightened(0.35))
		"planter": # a terracotta pot with a small plant
			g._rect(c, 4, 9, 8, 6, a)
			g._rect(c, 3, 8, 10, 2, a.lightened(0.15))
			for x in [6, 8, 10]:
				g._line(c, x, 8, x + (x - 8), 3, b)
		"buffalo": # a little clay buffalo with curved horns
			g._ellipse(c, 8, 10, 5, 3, a)
			g._rect(c, 4, 12, 2, 3, b)
			g._rect(c, 10, 12, 2, 3, b)
			g._disc(c, 12, 8, 2.5, a)
			g._line(c, 11, 5, 14, 6, Color("f4ecd0"))
			g._px(c, 13, 8, P.OUTLINE)
		"drum": # a broken drum face: rings, a sun, a notch out of the rim
			g._disc(c, 8, 8, 6, d)
			g._disc(c, 8, 8, 5, a)
			g._disc(c, 8, 8, 3, d)
			g._disc(c, 8, 8, 1.5, b)
			for k in 8:
				var v := Vector2.from_angle(k * PI / 4.0) * 4.0
				g._px(c, int(8 + v.x), int(8 + v.y), b)
			g._rect(c, 11, 2, 4, 5, Color(0, 0, 0, 0))
		"coin":
			g._disc(c, 8, 8, 5.5, d)
			g._disc(c, 8, 8, 4.5, a)
			g._rect(c, 7, 7, 2, 2, Color(0, 0, 0, 0))
			g._px(c, 5, 6, b)
			g._px(c, 10, 10, b)
		"seal":
			g._rect(c, 4, 8, 8, 6, a)
			g._rect(c, 4, 12, 8, 2, d)
			g._rect(c, 6, 3, 4, 5, b)
			g._rect(c, 7, 2, 2, 1, b)
		"vase":
			g._ellipse(c, 8, 10, 4.5, 4, a)
			g._rect(c, 6, 3, 4, 4, a)
			g._rect(c, 5, 2, 6, 1, a)
			g._line(c, 5, 10, 11, 10, b)
			g._px(c, 7, 8, b)
			g._px(c, 9, 12, b)
		"figure":
			g._disc(c, 8, 4, 2, b)
			g._rect(c, 6, 6, 4, 7, a)
			g._rect(c, 5, 13, 6, 1, d)
			g._line(c, 11, 6, 11, 13, d)
		"plow":
			for y in 8:
				g._rect(c, 4 + y / 2, 4 + y, 8 - y, 1, a if y > 0 else b)
			g._line(c, 8, 12, 12, 14, d)
		"arrow":
			for y in 6:
				g._rect(c, 8 - y / 2, 2 + y, y + 1, 1, a)
			g._rect(c, 7, 8, 2, 6, P.WOOD)
			g._px(c, 8, 3, b)
		"axe_stone":
			g._ellipse(c, 8, 8, 4, 6, a)
			g._line(c, 6, 3, 6, 12, b)
		"axe_bronze":
			g._ellipse(c, 8, 11, 6, 3, a)
			g._rect(c, 6, 3, 4, 8, a)
			g._rect(c, 7, 5, 2, 2, Color(0, 0, 0, 0))
			g._line(c, 3, 12, 13, 12, b)
		"bowl":
			g._ellipse(c, 8, 9, 6, 4, a)
			g._rect(c, 2, 5, 12, 4, Color(0, 0, 0, 0))
			g._rect(c, 2, 8, 12, 1, b)
			g._rect(c, 6, 13, 4, 1, d)
		"bell":
			g._ellipse(c, 8, 9, 4.5, 5, a)
			g._rect(c, 3, 12, 10, 2, a)
			g._rect(c, 7, 2, 2, 2, d)
			g._px(c, 6, 7, b)
			g._px(c, 8, 14, d)
		"lamp":
			g._ellipse(c, 8, 11, 5, 3, a)
			g._rect(c, 11, 9, 3, 2, a)
			g._ellipse(c, 13, 6, 1.5, 2.5, b)
		"comb":
			g._rect(c, 3, 5, 10, 3, a)
			for x in range(3, 13, 2):
				g._rect(c, x, 8, 1, 5, a)
			g._line(c, 3, 5, 12, 5, b)
		"hairpin":
			g._line(c, 3, 13, 11, 5, a)
			g._disc(c, 11, 4, 2.5, b)
			g._px(c, 11, 4, d)
		"mirror":
			g._disc(c, 8, 7, 5, a)
			g._disc(c, 8, 7, 3.5, b)
			g._rect(c, 7, 12, 2, 3, d)
		"pipe":
			g._rect(c, 6, 2, 4, 12, a)
			g._rect(c, 10, 9, 3, 2, d)
			g._line(c, 7, 4, 7, 12, b)
		"fan":
			for k in 7:
				var to := Vector2(8, 13) + Vector2.from_angle(PI + 0.4 + k * 0.38) * 8.0
				g._line(c, 8, 13, int(to.x), int(to.y), a if k % 2 == 0 else a.darkened(0.15))
			g._px(c, 8, 7, b)
			g._px(c, 5, 8, b)
		"jar":
			g._ellipse(c, 8, 9, 5, 5, a)
			g._rect(c, 6, 3, 4, 2, d)
			g._line(c, 4, 9, 12, 9, b)
		"stamp":
			g._rect(c, 4, 4, 8, 8, a)
			g._rect(c, 5, 5, 6, 6, b)
			g._line(c, 6, 8, 10, 8, d)
			g._px(c, 10, 7, d)
		"tablet":
			g._rect(c, 4, 3, 8, 11, a)
			g._rect(c, 4, 3, 8, 1, b)
			for y in range(5, 13, 2):
				g._rect(c, 6, y, 4, 1, d)
			g._rect(c, 10, 2, 3, 4, Color(0, 0, 0, 0))
		"tile":
			g._ellipse(c, 8, 9, 6, 4, a)
			g._ellipse(c, 8, 8, 4, 2.5, d)
			g._line(c, 3, 7, 12, 7, b)
		"calf":
			g._ellipse(c, 7, 10, 5, 3, a)
			g._disc(c, 12, 7, 2.5, a)
			g._px(c, 13, 6, d)
			g._px(c, 11, 4, b)
			g._px(c, 13, 4, b)
		"elephant":
			g._ellipse(c, 7, 9, 5, 3.5, a)
			g._disc(c, 12, 8, 2.5, a)
			g._line(c, 14, 9, 14, 13, a)
			g._rect(c, 5, 5, 4, 2, b)
			g._rect(c, 4, 12, 2, 2, d)
			g._rect(c, 9, 12, 2, 2, d)
		"censer":
			g._ellipse(c, 8, 8, 5, 3.5, a)
			g._rect(c, 3, 5, 10, 1, b)
			g._px(c, 2, 7, b)
			g._px(c, 13, 7, b)
			for x in [4, 8, 12]:
				g._rect(c, x, 11, 1, 3, d)
		"shuttle":
			g._ellipse(c, 8, 8, 6.5, 2.5, a)
			g._rect(c, 6, 7, 4, 2, d)
			g._line(c, 6, 8, 10, 8, b)
		"pot3":
			g._ellipse(c, 8, 8, 5.5, 4, a)
			g._rect(c, 3, 4, 10, 1, b)
			for x in [4, 8, 12]:
				g._line(c, x, 11, x, 14, d)
		"beads":
			for k in 9:
				var v := Vector2(8, 8) + Vector2.from_angle(k * TAU / 9.0) * 4.5
				g._disc(c, v.x, v.y, 1.4, a if k % 3 else b)
		"earring":
			g._disc(c, 6, 9, 3.5, a)
			g._disc(c, 6, 9, 1.5, Color(0, 0, 0, 0))
			g._disc(c, 11, 7, 3, b)
			g._disc(c, 11, 7, 1.2, Color(0, 0, 0, 0))
		"dagger":
			g._line(c, 4, 12, 11, 5, b)
			g._line(c, 5, 12, 12, 5, a)
			g._disc(c, 4, 12, 2, d)
			g._px(c, 3, 13, b)
		"compass":
			g._rect(c, 3, 3, 10, 10, a)
			g._disc(c, 8, 8, 4, Color("f0e0c0"))
			g._line(c, 8, 4, 8, 8, b)
			g._line(c, 8, 8, 8, 12, P.OUTLINE)
		"cup":
			g._ellipse(c, 8, 9, 5, 4, a)
			g._rect(c, 3, 5, 10, 3, Color(0, 0, 0, 0))
			g._rect(c, 3, 8, 10, 1, a.lightened(0.2))
			g._line(c, 5, 10, 7, 12, b)
			g._line(c, 9, 9, 11, 11, b)
		"teapot":
			g._ellipse(c, 8, 10, 4.5, 3.5, a)
			g._rect(c, 7, 5, 2, 2, d)
			g._line(c, 12, 9, 14, 7, a)
			g._line(c, 3, 9, 4, 11, d)
			g._px(c, 6, 9, b)
		"woodblock":
			g._rect(c, 3, 3, 10, 10, a)
			g._ellipse(c, 8, 9, 3.5, 2, b)
			g._px(c, 11, 8, b)
			g._rect(c, 5, 11, 1, 1, b)
			g._rect(c, 10, 11, 1, 1, b)
		"anchor":
			g._ellipse(c, 8, 9, 5, 5, a)
			g._disc(c, 8, 5, 1.5, Color(0, 0, 0, 0))
			g._line(c, 4, 10, 12, 10, b)
		"sinkers":
			for k in 4:
				g._ellipse(c, 4 + k * 3, 6 + (k % 2) * 4, 1.5, 2.5, a)
				g._px(c, 4 + k * 3, 5 + (k % 2) * 4, b)
			g._line(c, 2, 4, 14, 4, P.WOOD)
		"coins":
			for k in 5:
				g._ellipse(c, 4 + k * 2, 4 + k * 2, 2.5, 1.5, a if k % 2 else b)
		"bangle":
			g._ellipse(c, 8, 8, 6, 5, a)
			g._ellipse(c, 8, 8, 4, 3, Color(0, 0, 0, 0))
			g._px(c, 4, 6, b)
		"dragon":
			g._ellipse(c, 8, 9, 5, 4, a)
			g._rect(c, 11, 9, 4, 3, a)
			g._px(c, 9, 7, P.OUTLINE)
			g._line(c, 5, 4, 8, 6, b)
			g._line(c, 4, 6, 7, 7, b)
		"tube":
			g._rect(c, 6, 2, 4, 12, a)
			g._rect(c, 6, 2, 4, 2, b)
			g._rect(c, 6, 12, 4, 2, b)
		"box":
			g._rect(c, 3, 5, 10, 8, a)
			g._rect(c, 3, 5, 10, 2, a.lightened(0.15))
			g._px(c, 6, 9, b)
			g._px(c, 9, 10, b)
			g._px(c, 7, 11, b)
		"clay":
			g._ellipse(c, 8, 9, 6, 4, a)
			g._ellipse(c, 7, 8, 3, 2, b)
		"ring":
			g._ellipse(c, 8, 10, 4.5, 3.5, a)
			g._ellipse(c, 8, 10, 3, 2, Color(0, 0, 0, 0))
			g._disc(c, 8, 5, 2.5, b)
			g._px(c, 7, 4, Color.WHITE)
		"statue":
			g._rect(c, 4, 12, 8, 2, d)
			g._rect(c, 6, 6, 4, 6, a)
			g._disc(c, 8, 4, 2, a)
			g._line(c, 10, 7, 12, 10, b)
			g._rect(c, 6, 3, 4, 1, b)
		"dig": # three worm-like squiggles of turned earth
			for p: Vector2i in [Vector2i(3, 7), Vector2i(8, 4), Vector2i(9, 10)]:
				g._line(c, p.x, p.y, p.x + 3, p.y + 1, a)
				g._line(c, p.x + 1, p.y - 1, p.x + 3, p.y, b)
		"sapling": # a sack-wrapped root ball and a young tree, fruit in its colour
			g._rect(c, 5, 11, 6, 4, Color("c8a870"))
			g._rect(c, 5, 11, 6, 1, Color("a88850"))
			g._rect(c, 7, 6, 2, 5, P.WOOD)
			g._ellipse(c, 8, 5, 5, 3.5, b)
			g._px(c, 6, 4, b.lightened(0.3))
			g._px(c, 10, 6, a)
		"lychee":
			for p: Vector2 in [Vector2(6, 9), Vector2(10, 9), Vector2(8, 12)]:
				g._disc(c, p.x, p.y, 2.8, a)
				g._px(c, int(p.x) - 1, int(p.y) - 1, b)
				g._px(c, int(p.x) + 1, int(p.y) + 1, d)
			g._line(c, 8, 3, 8, 7, P.WOOD)
		"longan":
			for p: Vector2 in [Vector2(5, 9), Vector2(9, 8), Vector2(11, 12), Vector2(7, 12)]:
				g._disc(c, p.x, p.y, 2.2, a)
				g._px(c, int(p.x) - 1, int(p.y) - 1, b)
			g._line(c, 8, 3, 8, 7, P.WOOD)
		"mango":
			g._ellipse(c, 8, 9, 4, 5.5, a)
			g._ellipse(c, 6, 6, 2, 2, b)
			g._px(c, 9, 3, P.WOOD)
			g._px(c, 7, 7, a.lightened(0.3))
		"pomelo":
			g._disc(c, 8, 9, 5.5, a)
			g._disc(c, 8, 4, 1.5, a)
			g._px(c, 6, 7, b)
			g._rect(c, 8, 1, 1, 2, P.WOOD)
			g._ellipse(c, 10, 2, 2, 1, P.LEAF)
		"persimmon":
			g._ellipse(c, 8, 9, 5.5, 4.5, a)
			g._rect(c, 5, 4, 6, 2, P.LEAF_DARK)
			g._px(c, 6, 8, b)
		"kumquat":
			for p: Vector2 in [Vector2(6, 10), Vector2(11, 9)]:
				g._disc(c, p.x, p.y, 3, a)
				g._px(c, int(p.x) - 1, int(p.y) - 1, b)
			g._ellipse(c, 9, 5, 3, 1.5, P.LEAF)
		"hive": # a woven straw hive on a stand
			g._ellipse(c, 8, 8, 5, 5.5, a)
			for y in range(4, 13, 2):
				g._rect(c, 4, y, 8, 1, a.darkened(0.15))
			g._rect(c, 7, 10, 2, 2, b)
			g._rect(c, 4, 13, 8, 2, P.WOOD)
		"milk":
			g._rect(c, 5, 5, 6, 9, a)
			g._rect(c, 6, 2, 4, 3, a)
			g._rect(c, 6, 1, 4, 1, b)
			g._rect(c, 5, 8, 6, 3, b)
		"egg":
			g._ellipse(c, 8, 9, 4, 5, a)
			g._px(c, 6, 7, Color.WHITE)
			g._px(c, 10, 11, b)
		"bottle": # a glass bottle, cork, label
			g._rect(c, 5, 6, 6, 9, a)
			g._rect(c, 7, 2, 2, 4, a)
			g._rect(c, 7, 1, 2, 1, P.WOOD)
			g._rect(c, 5, 9, 6, 3, b)
			g._px(c, 6, 7, a.lightened(0.4))
		"sugar": # three round palm sugar cakes
			for p: Vector2 in [Vector2(5, 10), Vector2(11, 10), Vector2(8, 6)]:
				g._disc(c, p.x, p.y, 3.5, a)
				g._disc(c, p.x, p.y, 1.5, b)
		"dried_fish": # a flat fish on a string
			g._ellipse(c, 8, 9, 6, 3, a)
			g._rect(c, 2, 7, 2, 5, a)
			g._line(c, 5, 9, 12, 9, b)
			g._px(c, 12, 8, P.OUTLINE)
			g._line(c, 8, 2, 8, 6, P.WOOD)
		"dried_fruit": # chewy slices in a paper cone
			for k in 3:
				g._ellipse(c, 5 + k * 3, 7 + (k % 2) * 2, 2.5, 2, a if k % 2 == 0 else b)
			g._rect(c, 4, 11, 9, 4, Color("e8d8a8"))
		"dried_mushroom":
			for p: Vector2 in [Vector2(5, 8), Vector2(11, 9)]:
				g._ellipse(c, p.x, p.y, 3.5, 2, a)
				g._rect(c, int(p.x) - 1, int(p.y) + 1, 2, 4, b)
		"cheese": # a wedge with holes
			for y in range(6, 14):
				g._rect(c, 3, y, 2 + (y - 6) * 3 / 2, 1, a)
			g._rect(c, 3, 13, 12, 1, b)
			g._px(c, 5, 10, b)
			g._px(c, 8, 12, b)
		"urn": # a fat clay jar, lid on
			g._ellipse(c, 8, 9, 6, 5.5, a)
			g._rect(c, 5, 2, 6, 2, b)
			g._rect(c, 4, 4, 8, 1, d)
			g._px(c, 5, 7, a.lightened(0.3))
		"wine_jar": # a jar with a red cloth over the mouth
			g._ellipse(c, 8, 10, 5.5, 4.5, a)
			g._rect(c, 6, 3, 4, 3, a)
			g._ellipse(c, 8, 4, 4, 2, b)
			g._px(c, 6, 9, a.lightened(0.3))
		"pot": # a wide pot on three stones, fire under
			g._rect(c, 3, 5, 10, 6, a)
			g._rect(c, 2, 5, 12, 1, b)
			g._rect(c, 3, 12, 2, 2, P.STONE)
			g._rect(c, 11, 12, 2, 2, P.STONE)
			g._rect(c, 6, 12, 4, 2, Color("f8a020"))
		"paper_lantern": # a round red lantern on a cord, gold caps and a tassel
			g._rect(c, 7, 1, 2, 3, d)
			g._rect(c, 5, 4, 6, 1, b)
			g._ellipse(c, 8, 8.5, 5, 4.5, a)
			g._ellipse(c, 7, 7.5, 2, 2, a.lightened(0.3))
			for x in [5, 8, 11]:
				g._rect(c, x, 5, 1, 8, d)
			g._rect(c, 5, 12, 6, 1, b)
			g._rect(c, 8, 13, 1, 3, b)
		"banh_tet": # a log of sticky rice in banana leaf, tied with three strings, one end cut
			g._rect(c, 2, 6, 11, 6, a)
			g._rect(c, 2, 6, 11, 1, a.lightened(0.25))
			g._rect(c, 2, 11, 11, 1, d)
			g._ellipse(c, 13, 9, 2, 3, b)
			g._disc(c, 13, 9, 1, Color("c8a050"))
			for x in [4, 7, 10]:
				g._rect(c, x, 5, 1, 8, P.TRIM)
		"ingot": # a cast bar seen from the front, its top face lit
			g._rect(c, 2, 8, 12, 5, d)
			g._rect(c, 3, 6, 10, 3, a)
			g._rect(c, 3, 6, 10, 1, b)
			g._rect(c, 2, 9, 12, 3, a)
			g._rect(c, 3, 10, 4, 1, b)
		"kiln": # a brick dome with a glowing mouth
			g._ellipse(c, 8, 9, 6, 6, a)
			g._rect(c, 2, 9, 12, 6, a)
			g._rect(c, 6, 10, 4, 4, b)
			for y in [8, 11, 14]:
				g._rect(c, 2, y, 12, 1, d)
		"press": # a wooden box mould with a white cheese inside
			g._rect(c, 3, 6, 10, 8, a)
			g._rect(c, 5, 8, 6, 4, b)
			g._rect(c, 7, 2, 2, 4, d)
			g._rect(c, 4, 2, 8, 1, d)
		"cask": # a barrel with iron bands
			g._ellipse(c, 8, 8, 5.5, 7, a)
			for y in [3, 8, 13]:
				g._rect(c, 3, y, 10, 1, b)
			g._px(c, 6, 6, a.lightened(0.3))
		"log": # a heavy red-brown hardwood log, end grain showing
			g._rect(c, 2, 6, 11, 6, a)
			g._rect(c, 2, 6, 11, 1, b)
			g._ellipse(c, 13, 9, 2.5, 3, b)
			g._px(c, 13, 9, d)
			g._line(c, 4, 9, 10, 9, d)
		"claypot": # a clay pot with braised fish showing, lid aside
			g._ellipse(c, 8, 10, 6, 4.5, a)
			g._ellipse(c, 8, 7, 5, 1.5, b)
			g._rect(c, 5, 6, 6, 2, Color("c8823a"))
			g._px(c, 7, 6, Color("f4e0b0"))
		"flan": # a caramel custard on a small plate
			g._ellipse(c, 8, 12, 6, 2, Color("f4f4f0"))
			g._rect(c, 4, 6, 8, 6, a)
			g._rect(c, 4, 5, 8, 2, b)
			g._px(c, 5, 8, a.lightened(0.3))
		"bowl": # a bowl of sweet soup with longan
			g._ellipse(c, 8, 10, 6, 4, a)
			g._ellipse(c, 8, 8, 5, 1.5, Color("f8e8c0"))
			for x in [6, 9]:
				g._disc(c, x, 8, 1, b)
			g._rect(c, 6, 13, 4, 1, d)
		"salad": # pomelo salad on a plate: pink flesh, herbs
			g._ellipse(c, 8, 10, 7, 4, a)
			g._ellipse(c, 8, 9, 4.5, 2.5, b)
			for p: Vector2i in [Vector2i(6, 8), Vector2i(10, 9), Vector2i(8, 10)]:
				g._px(c, p.x, p.y, P.LEAF)
		"jam_tray": # a round red lacquer tray of candied fruit
			g._disc(c, 8, 9, 6.5, a)
			g._disc(c, 8, 9, 5, b.darkened(0.5))
			for p: Vector2i in [Vector2i(6, 7), Vector2i(10, 7), Vector2i(8, 11), Vector2i(5, 10), Vector2i(11, 10)]:
				g._disc(c, p.x, p.y, 1.3, b if (p.x + p.y) % 2 else Color("f4f0e0"))
		"feather":
			g._line(c, 4, 13, 11, 3, P.STONE)
			for k in 7:
				g._line(c, 5 + k, 11 - k, 9 + k, 12 - k * 1, a if k % 2 else b)
