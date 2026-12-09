class_name CraftDB
extends RefCounted
## Crafting recipes (game menu, "Chế tạo" tab) and what placeable items become on the
## ground (Placeables). Every recipe is known from the start.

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
}
const RECIPE_ORDER: Array[String] = ["chest", "torch", "wood_fence", "stone_path", "to_ong", "nhan_luc_bao", "banh_bap",
	"canh_rau_ma", "ca_loc_nuong", "lau_ca_linh", "ga_nuong", "che_dau_xanh", "chao_linh_chi", "goi_ca_thu"]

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
	"nanh_chan_tinh": {"solid": true},
	"tuong_dong": {"solid": true},
}
const CHEST_SIZE := 27


## The Chế tạo tab's sections: things to make, and dishes ("Món ăn": every food recipe).
static func section_of(id: String) -> String:
	return "food" if ItemDB.get_type(id) == ItemDB.TYPE_FOOD else "craft"


static func can_craft(id: String) -> bool:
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
