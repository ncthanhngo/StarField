class_name ShopDB
extends RefCounted
## The shops: the seed stall on the farm and the five shops in town. Each sells items
## (bought at ItemDB "price") and possibly services listed in SERVICES.
## hours: [open, close) in game hours; no hours = always open.

## Seeds are only on sale in their season (stock_for).
const SEEDS := ["turnip_seed", "potato_seed", "strawberry_seed", "tomato_seed", "corn_seed", "melon_seed",
	"pumpkin_seed", "eggplant_seed"]
const SHOPS := {
	"seeds": {"name": "Quầy hạt giống", "stock": SEEDS},
	"general": {"name": "Tạp Hóa Bà Sáu", "hours": [9, 17], "stock": SEEDS + ["bread", "ginger_tea"]},
	"blacksmith": {"name": "Lò Rèn Đá Đỏ", "hours": [9, 16],
		"stock": ["upgrade_axe", "upgrade_pickaxe", "coal", "copper_ore"]},
	"carpenter": {"name": "Xưởng Mộc Gió Tây", "hours": [9, 17], "stock": ["wood", "stone", "sap"]},
	"ranch": {"name": "Trại Gà Đồi Cỏ", "hours": [9, 16], "stock": ["hen", "fiber"]},
	"diner": {"name": "Quán Cơm Ven Sông", "hours": [10, 23], "stock": ["ginger_tea", "bread", "fish_rice"]},
}

## Things sold once at a time that are not bag items.
## ore: copper ore also needed. tool: the upgrade makes that tool hit twice as hard.
const SERVICES := {
	"hen": {"name": "Gà mái", "icon": "egg", "price": 400, "info": "Về ở chuồng gà của bạn"},
	"upgrade_axe": {"name": "Rìu đồng", "icon": "axe", "price": 500, "ore": 5, "tool": "axe",
		"info": "Nâng cấp: mỗi nhát rìu tính 2"},
	"upgrade_pickaxe": {"name": "Cuốc chim đồng", "icon": "pickaxe", "price": 500, "ore": 5, "tool": "pickaxe",
		"info": "Nâng cấp: mỗi nhát cuốc chim tính 2"},
}


static func shop(id: String) -> Dictionary:
	return SHOPS.get(id, {})


## What shop `id` sells today: seeds out of season are left out.
static func stock_for(id: String, season: String) -> Array:
	return shop(id).stock.filter(func(item: String) -> bool:
		var data := ItemDB.get_item(item)
		return data.get("type", "") != ItemDB.TYPE_SEED or ItemDB.in_season(data.crop, season))


static func is_open(id: String, hour: float) -> bool:
	var h: Array = shop(id).get("hours", [])
	return h.is_empty() or (hour >= h[0] and hour < h[1])


static func hours_text(id: String) -> String:
	var h: Array = shop(id).get("hours", [])
	return "" if h.is_empty() else "%d:00–%d:00" % [h[0], h[1]]


static func is_service(id: String) -> bool:
	return SERVICES.has(id)


## Why a service cannot be bought right now, or "" if it can.
static func service_block(id: String) -> String:
	var s: Dictionary = SERVICES[id]
	if s.has("tool") and GameState.tool_power(s.tool) > 1:
		return "Đã nâng cấp"
	if id == "hen" and GameState.hens >= WorldDB.MAX_HENS:
		return "Chuồng đã đủ %d con" % WorldDB.MAX_HENS
	if GameState.gold < s.price:
		return "Không đủ Gold!"
	if GameState.count_of("copper_ore") < s.get("ore", 0):
		return "Cần %d quặng đồng" % s.ore
	return ""


## Charges for a service and applies it. Returns false (with a message) if blocked.
static func buy_service(id: String) -> bool:
	var why := service_block(id)
	if why != "":
		GameState.notify(why)
		return false
	var s: Dictionary = SERVICES[id]
	GameState.spend_gold(s.price)
	if s.has("ore"):
		GameState.remove_item("copper_ore", s.ore)
	if s.has("tool"):
		GameState.upgrade_tool(s.tool)
		GameState.notify("%s xong! Mỗi nhát giờ tính gấp đôi." % s.name)
	elif id == "hen":
		GameState.hens += 1
		Progress.check_achievements()
		GameState.notify("Một con gà mái mới đã về chuồng của bạn.")
	return true
