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
	"banh_bap": {"needs": {"bot_bap": 2, "egg": 1}, "count": 1}, # corn flour from the water mill
}
const RECIPE_ORDER: Array[String] = ["chest", "torch", "wood_fence", "stone_path", "banh_bap"]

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
}
const CHEST_SIZE := 27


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
