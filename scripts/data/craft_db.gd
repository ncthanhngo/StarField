class_name CraftDB
extends RefCounted
## Crafting recipes (game menu, "Chế tạo" tab) and what placeable items become on the
## ground (Placeables). Most recipes are known from the start; some wait for something
## (`known`): "chapter" (story chapter done), "building" (Progress.built), "heritage"
## (artifacts given to the Nhà truyền thống), "task" (a chapter task given, Progress.chapter_given).

## item id -> {"needs": {material: count}, "count": made}
const RECIPES := {
	"chest": {"needs": {"wood": 50}, "count": 1},
	"torch": {"needs": {"wood": 1, "sap": 2}, "count": 1},
	"wood_fence": {"needs": {"wood": 2}, "count": 1},
	"stone_path": {"needs": {"stone": 1}, "count": 1},
	"to_ong": {"needs": {"wood": 40, "sap": 8, "coal": 1}, "count": 1}, # set down by Orchard, not Placeables
	"banh_bap": {"needs": {"bot_bap": 2, "egg": 1}, "count": 1}, # corn flour from the water mill
	"nhan_luc_bao": {"needs": {"luc_bao": 3, "gold_ore": 2}, "count": 1},
	# Food for the mine (ItemDB "health" and "buff").
	"canh_rau_ma": {"needs": {"rau_ma": 2, "fish_com": 1}, "count": 1},
	"ca_loc_nuong": {"needs": {"fish_snakehead": 1, "garlic": 1}, "count": 1},
	"lau_ca_linh": {"needs": {"fish_linh": 2, "bok_choy": 1}, "count": 1},
	"ga_nuong": {"needs": {"egg": 2, "chili": 1, "garlic": 1}, "count": 1},
	"che_dau_xanh": {"needs": {"green_bean": 2, "sugarcane": 1}, "count": 1},
	"chao_linh_chi": {"needs": {"nam_linh_chi": 1, "sweet_potato": 1}, "count": 1},
	"goi_ca_thu": {"needs": {"fish_thu": 1, "cucumber": 1, "hoa_mai": 1}, "count": 1},
	# Processing machines (MachineDB).
	"chum_mam": {"needs": {"wood": 30, "stone": 20, "iron_ore": 1}, "count": 1, "chapter": 3},
	"vo_ruou": {"needs": {"wood": 20, "copper_ore": 1, "quartz": 1}, "count": 1, "chapter": 3},
	"noi_duong": {"needs": {"stone": 40, "coal": 10}, "count": 1, "chapter": 3},
	"lo_say": {"needs": {"wood": 30, "stone": 30, "coal": 5}, "count": 1, "heritage": 10},
	"lo_nung": {"needs": {"stone": 25, "copper_ore": 10}, "count": 1, "task": "cua_mo"},
	"den_long": {"needs": {"fiber": 3, "wood": 1}, "count": 2, "chapter": 9},
	"may_pho_mai": {"needs": {"wood": 50, "gold_ore": 2}, "count": 1, "building": "barn"},
	"thung_u": {"needs": {"wood": 20, "iron_ore": 1}, "count": 1, "building": "house2"},
	# Dishes cooked in the kitchen of the upgraded house.
	"ca_kho_to": {"needs": {"fish_catfish": 1, "nuoc_mam": 1, "duong_thot_not": 1}, "count": 2, "building": "house1"},
	"banh_flan": {"needs": {"egg": 2, "sua_bo": 1, "duong_thot_not": 1}, "count": 2, "building": "house1"},
	"che_nhan": {"needs": {"nhan": 3, "duong_thot_not": 1}, "count": 2, "building": "house1"},
	"goi_buoi": {"needs": {"buoi": 1, "fish_tram": 1, "nuoc_mam": 1}, "count": 2, "building": "house1"},
}
const RECIPE_ORDER: Array[String] = ["chest", "torch", "wood_fence", "stone_path", "to_ong", "chum_mam", "vo_ruou", "noi_duong",
	"lo_nung", "den_long", "lo_say", "may_pho_mai", "thung_u", "nhan_luc_bao", "banh_bap",
	"canh_rau_ma", "ca_loc_nuong", "lau_ca_linh", "ga_nuong", "che_dau_xanh", "chao_linh_chi", "goi_ca_thu",
	"ca_kho_to", "banh_flan", "che_nhan", "goi_buoi"]

## Placeable item -> how it sits on the ground: solid (blocks walking), light (glows at
## night), floor (drawn flat under everything). Keepsakes are decorations too.
const PLACEABLE := {
	"chest": {"solid": true},
	"torch": {"solid": true, "light": true},
	"wood_fence": {"solid": true},
	"stone_path": {"floor": true},
	"non_la": {"solid": false},
	"hop_go": {"solid": true},
	"buc_tranh": {"solid": true},
	"so_tay": {"solid": false},
	"dieu_giay": {"solid": false},
	"nanh_chan_tinh": {"solid": true},
	"tuong_dong": {"solid": true},
	"chum_mam": {"solid": true, "machine": true},
	"vo_ruou": {"solid": true, "machine": true},
	"noi_duong": {"solid": true, "machine": true},
	"lo_nung": {"solid": true, "machine": true},
	"lo_say": {"solid": true, "machine": true},
	"may_pho_mai": {"solid": true, "machine": true},
	"thung_u": {"solid": true, "machine": true},
	"binh_gom": {"solid": true},
	"chau_gom": {"solid": true},
	"tuong_gom": {"solid": true},
}
const CHEST_SIZE := 27


## The Chế tạo tab's sections: things to make, and dishes ("Món ăn": every food recipe).
static func section_of(id: String) -> String:
	return "food" if ItemDB.get_type(id) == ItemDB.TYPE_FOOD else "craft"


## Whether the recipe shows in the menu yet.
static func known(id: String) -> bool:
	var r: Dictionary = RECIPES[id]
	return (not r.has("chapter") or Progress.chapter_done.has(r.chapter)) \
		and (not r.has("building") or Progress.built(r.building)) \
		and Progress.heritage.size() >= r.get("heritage", 0) \
		and (not r.has("task") or Progress.chapter_given.has(r.task))


## What a recipe still waits for, for the menu ("" when known).
static func lock_text(id: String) -> String:
	var r: Dictionary = RECIPES[id]
	if r.has("chapter") and not Progress.chapter_done.has(r.chapter):
		return "Mở khi xong chương %d" % r.chapter
	if r.has("building") and not Progress.built(r.building):
		return {"barn": "Mở khi có chuồng lớn", "house1": "Mở khi nhà có bếp (Xưởng Mộc)",
			"house2": "Mở khi nhà có hầm (Xưởng Mộc)"}.get(r.building, "Cần thêm công trình")
	if Progress.heritage.size() < r.get("heritage", 0):
		return "Mở khi Nhà truyền thống có %d cổ vật" % r.heritage
	if r.has("task") and not Progress.chapter_given.has(r.task):
		return "Mở khi mang quặng đồng cho Ông Lực xem"
	return ""


static func can_craft(id: String) -> bool:
	if not known(id):
		return false
	for m: String in RECIPES[id].needs:
		if GameState.count_of(m) < RECIPES[id].needs[m]:
			return false
	return GameState.can_fit(id)


## Uses up the materials and adds the item. Returns false if something is missing.
static func craft(id: String) -> bool:
	if not can_craft(id):
		return false
	for m: String in RECIPES[id].needs:
		GameState.remove_item(m, RECIPES[id].needs[m])
	GameState.add_item(id, RECIPES[id].count)
	return true


static func needs_text(id: String) -> String:
	var parts: Array[String] = []
	for m: String in RECIPES[id].needs:
		parts.append("%d %s (%d)" % [RECIPES[id].needs[m], ItemDB.get_item_name(m), GameState.count_of(m)])
	return ", ".join(parts)
