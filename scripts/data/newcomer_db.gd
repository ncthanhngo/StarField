class_name NewcomerDB
extends RefCounted
## What the second-year newcomers (TownDB.NEWCOMERS) do besides talk: Lan Anh's medicine stall
## (thay_luc) and her season's request for a rare herb, Khuê's kiln (chi_thoa: buys clay, swaps
## artifacts the đình already holds for pottery) and the offerings table before the mountain
## pagoda, kept by Ông Từ Kha (su_tinh).

## Lan Anh asks for one herb each season: [item, count]; bringing it pays HERB_REWARD.
const HERB_REQUESTS := {"spring": ["rau_ma", 5], "summer": ["sim_rung", 4], "fall": ["nam_linh_chi", 2], "winter": ["sam_nui", 1]}
const HERB_REWARD := {"gold": 1200, "cao_sam": 1}
const HERB_FRIENDSHIP := 100
const CLAY_PRICE := 25
const POTTERY: Array[String] = ["binh_gom", "chau_gom", "tuong_gom"]
## The pagoda's offerings table: [what is offered {item: count}, what comes back [item, count]].
const ALTAR_TRADES := [
	[{"wood": 50, "stone": 50}, ["go_lim", 10]],
	[{"nam_linh_chi": 3}, ["sam_nui", 1]],
	[{"gold_ore": 10}, ["cao_sam", 3]],
	[{"che_shan": 10}, ["hoa_mai", 3]],
]
## The road up to the pagoda is mended once chapter 7's three offerings of wood, stone and
## ore are given at the đình.
const ROAD_TASKS: Array[String] = ["give_wood", "give_stone", "give_tinh_kim"]


static func trade_text(i: int) -> String:
	var t: Array = ALTAR_TRADES[i]
	var parts: Array[String] = []
	for id: String in t[0]:
		parts.append("%d %s" % [t[0][id], ItemDB.get_item_name(id)])
	return "%s → %d %s" % [" + ".join(parts), t[1][1], ItemDB.get_item_name(t[1][0])]
