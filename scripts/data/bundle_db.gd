class_name BundleDB
extends RefCounted
## The đình's book of offerings (sổ công đức): five halls (gian), each a few bundles of
## things to give. A finished bundle pays its reward; a finished hall turns on a town
## improvement from the next morning (unlock, see Progress.room_unlocked); all five halls
## bring the inauguration. State lives in Progress (bundle_given, rooms_done).
##
## Bundle: items [[id, count], ...] of which `need` must be given (any quality), or
## `gold` for the village fund. reward: {item: count}, "gold" for money.

const ROOM_ORDER: Array[String] = ["ruong_vuon", "song_nuoc", "rung_nui", "lo_ren", "quy_lang"]
const ROOMS := {
	"ruong_vuon": {"name": "Gian Ruộng Vườn", "unlock": "well_channels",
		"bundles": ["spring", "summer", "fall", "produce"],
		"info": "Bà con đào mương từ giếng: mỗi sáng tự tưới ruộng trong vòng 7 ô quanh giếng."},
	"song_nuoc": {"name": "Gian Sông Nước", "unlock": "fishing_tip",
		"bundles": ["river_fish", "still_water", "sea_fish", "rain_night", "rare_fish"],
		"info": "Ông Năm dạy mẹo câu: thanh bắt cá dài thêm 25%."},
	"rung_nui": {"name": "Gian Rừng Núi", "unlock": "forage_guide",
		"bundles": ["wild_spring", "wild_fall", "wood_stone"],
		"info": "Người rừng chỉ chỗ: mỗi sáng đồ hái lượm trên trang trại sáng lên cả ngày."},
	"lo_ren": {"name": "Gian Lò Rèn", "unlock": "smith_discount",
		"bundles": ["ores", "gems", "mine_loot"],
		"info": "Ông Lực rèn công cụ và kiếm rẻ hơn 25% (quặng giữ nguyên)."},
	"quy_lang": {"name": "Gian Quỹ Làng", "unlock": "big_bag",
		"bundles": ["fund_1", "fund_2", "fund_3"],
		"info": "Túi đồ rộng ra 36 ô."},
}
const BUNDLES := {
	"spring": {"name": "Gói Xuân", "need": 4,
		"items": [["turnip", 1], ["potato", 1], ["strawberry", 1], ["cauliflower", 1]], "reward": {"strawberry_seed": 10}},
	"summer": {"name": "Gói Hạ", "need": 4,
		"items": [["tomato", 1], ["corn", 1], ["melon", 1], ["chili", 1]], "reward": {"melon_seed": 5}},
	"fall": {"name": "Gói Thu", "need": 4,
		"items": [["pumpkin", 1], ["eggplant", 1], ["sugarcane", 1], ["sweet_potato", 1]], "reward": {"pumpkin_seed": 5}},
	"produce": {"name": "Gói Sản vật", "need": 2,
		"items": [["egg", 5], ["bot_bap", 5]], "reward": {"banh_bap": 3}},
	"river_fish": {"name": "Cá sông", "need": 4,
		"items": [["fish_perch", 1], ["fish_carp", 1], ["fish_catfish", 1], ["fish_snakehead", 1], ["fish_lang", 1],
			["fish_he", 1]], "reward": {"fish_rice": 3}},
	"still_water": {"name": "Cá ao và thác", "need": 3,
		"items": [["fish_diec", 1], ["fish_tram", 1], ["fish_bong", 1], ["fish_ro_phi", 1]], "reward": {"ginger_tea": 5}},
	"sea_fish": {"name": "Biển và bãi", "need": 4,
		"items": [["fish_thu", 1], ["fish_muc", 1], ["fish_dia", 1], ["fish_com", 1], ["vo_so", 3], ["con_hen", 3]],
		"reward": {"gold": 500}},
	"rain_night": {"name": "Cá mưa, cá đêm", "need": 3,
		"items": [["fish_linh", 1], ["fish_chach", 1], ["fish_basa", 1], ["fish_luon", 1], ["fish_chinh", 1]],
		"reward": {"banh_chung": 2}},
	"rare_fish": {"name": "Cá quý", "need": 1,
		"items": [["fish_golden", 1], ["fish_bong_lau", 1], ["fish_anh_vu", 1]], "reward": {"banh_chung": 2}},
	"wild_spring": {"name": "Lộc Xuân – Hạ", "need": 4,
		"items": [["wild_leek", 1], ["wild_daisy", 1], ["wild_berry", 1], ["mang_tre", 1]], "reward": {"sap": 20}},
	"wild_fall": {"name": "Lộc Thu – Đông", "need": 4,
		"items": [["forest_mushroom", 1], ["chestnut", 1], ["wild_yam", 1], ["hoa_mai", 1]], "reward": {"canh_chua": 3}},
	"wood_stone": {"name": "Gỗ đá", "need": 3,
		"items": [["wood", 99], ["stone", 99], ["sap", 10]], "reward": {"chest": 1}},
	"ores": {"name": "Quặng", "need": 4,
		"items": [["copper_ore", 10], ["iron_ore", 10], ["gold_ore", 5], ["coal", 10]], "reward": {"coal": 10}},
	"gems": {"name": "Đá quý", "need": 3,
		"items": [["quartz", 3], ["amethyst", 2], ["hoang_ngoc", 1], ["ngoc_thach", 1]], "reward": {"gold_ore": 5}},
	"mine_loot": {"name": "Chiến lợi phẩm", "need": 3,
		"items": [["vo_bo", 5], ["canh_doi", 3], ["lan_tinh", 1]], "reward": {"fish_rice": 3}},
	"fund_1": {"name": "Quỹ 2.500G", "gold": 2500, "reward": {"bread": 5}},
	"fund_2": {"name": "Quỹ 5.000G", "gold": 5000, "reward": {"iron_ore": 10}},
	"fund_3": {"name": "Quỹ 10.000G", "gold": 10000, "reward": {"luoi_cau_dong": 1}},
}


static func bundle(id: String) -> Dictionary:
	return BUNDLES.get(id, {})


static func room_of(bundle_id: String) -> String:
	for room: String in ROOMS:
		if bundle_id in ROOMS[room].bundles:
			return room
	return ""


static func is_gold(bundle_id: String) -> bool:
	return BUNDLES[bundle_id].has("gold")


## How many entries a bundle needs (a gold bundle: one payment).
static func need(bundle_id: String) -> int:
	return 1 if is_gold(bundle_id) else BUNDLES[bundle_id].need


## "3 Cơm cá kho, 500G": a reward in words.
static func reward_text(bundle_id: String) -> String:
	var parts: Array[String] = []
	var r: Dictionary = BUNDLES[bundle_id].reward
	for id: String in r:
		parts.append("%dG" % r[id] if id == "gold" else "%d %s" % [r[id], ItemDB.get_item_name(id)])
	return ", ".join(parts)
