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
		"stock": ["upgrade_axe", "upgrade_axe_iron", "upgrade_axe_gold", "upgrade_pickaxe", "upgrade_pickaxe_iron",
			"upgrade_pickaxe_gold", "upgrade_hoe", "upgrade_hoe_iron", "upgrade_hoe_gold", "upgrade_can",
			"upgrade_can_iron", "upgrade_can_gold", "upgrade_sword", "upgrade_sword_iron", "upgrade_sword_gold",
			"coal", "copper_ore"]},
	"carpenter": {"name": "Xưởng Mộc Gió Tây", "hours": [9, 17], "stock": ["wood", "stone", "sap"]},
	"ranch": {"name": "Trại Gà Đồi Cỏ", "hours": [9, 16], "stock": ["hen", "fiber"]},
	"diner": {"name": "Quán Cơm Ven Sông", "hours": [10, 23], "stock": ["ginger_tea", "bread", "fish_rice"]},
}

## Things sold once at a time that are not bag items.
## Tool upgrades: tool, power (the tier it reaches, one step at a time: copper 2, iron 3,
## gold 4; each hit counts `power` times; the sword's damage is ItemDB.SWORD_TIERS), ore: how many of ore_item it also takes.
const SERVICES := {
	"hen": {"name": "Gà mái", "icon": "egg", "price": 400, "info": "Về ở chuồng gà của bạn"},
	"upgrade_axe": {"name": "Rìu đồng", "icon": "axe", "price": 500, "ore": 5, "ore_item": "copper_ore",
		"tool": "axe", "power": 2, "info": "Nâng cấp: mỗi nhát rìu tính 2"},
	"upgrade_pickaxe": {"name": "Cuốc chim đồng", "icon": "pickaxe", "price": 500, "ore": 5, "ore_item": "copper_ore",
		"tool": "pickaxe", "power": 2, "info": "Nâng cấp: mỗi nhát cuốc chim tính 2"},
	"upgrade_axe_iron": {"name": "Rìu sắt", "icon": "axe", "price": 1500, "ore": 5, "ore_item": "iron_ore",
		"tool": "axe", "power": 3, "info": "Cần rìu đồng: mỗi nhát rìu tính 3"},
	"upgrade_pickaxe_iron": {"name": "Cuốc chim sắt", "icon": "pickaxe", "price": 1500, "ore": 5, "ore_item": "iron_ore",
		"tool": "pickaxe", "power": 3, "info": "Cần cuốc chim đồng: mỗi nhát tính 3"},
	"upgrade_axe_gold": {"name": "Rìu vàng", "icon": "axe", "price": 4000, "ore": 5, "ore_item": "gold_ore",
		"tool": "axe", "power": 4, "info": "Cần rìu sắt: mỗi nhát rìu tính 4"},
	"upgrade_pickaxe_gold": {"name": "Cuốc chim vàng", "icon": "pickaxe", "price": 4000, "ore": 5, "ore_item": "gold_ore",
		"tool": "pickaxe", "power": 4, "info": "Cần cuốc chim sắt: mỗi nhát tính 4"},
	"upgrade_hoe": {"name": "Cuốc đồng", "icon": "hoe", "price": 500, "ore": 5, "ore_item": "copper_ore",
		"tool": "hoe", "power": 2, "info": "Nâng cấp: cuốc 3 ô thẳng hàng một lần"},
	"upgrade_hoe_iron": {"name": "Cuốc sắt", "icon": "hoe", "price": 1500, "ore": 5, "ore_item": "iron_ore",
		"tool": "hoe", "power": 3, "info": "Cần cuốc đồng: cuốc 5 ô một lần"},
	"upgrade_hoe_gold": {"name": "Cuốc vàng", "icon": "hoe", "price": 4000, "ore": 5, "ore_item": "gold_ore",
		"tool": "hoe", "power": 4, "info": "Cần cuốc sắt: cuốc 7 ô một lần"},
	"upgrade_can": {"name": "Bình tưới đồng", "icon": "watering_can", "price": 500, "ore": 5, "ore_item": "copper_ore",
		"tool": "watering_can", "power": 2, "info": "Nâng cấp: tưới 3 ô, chứa gấp đôi nước"},
	"upgrade_can_iron": {"name": "Bình tưới sắt", "icon": "watering_can", "price": 1500, "ore": 5, "ore_item": "iron_ore",
		"tool": "watering_can", "power": 3, "info": "Cần bình đồng: tưới 5 ô, chứa gấp ba"},
	"upgrade_can_gold": {"name": "Bình tưới vàng", "icon": "watering_can", "price": 4000, "ore": 5, "ore_item": "gold_ore",
		"tool": "watering_can", "power": 4, "info": "Cần bình sắt: tưới 7 ô, chứa gấp bốn"},
	"upgrade_sword": {"name": "Rèn kiếm đồng", "icon": "kiem", "price": 800, "ore": 5, "ore_item": "copper_ore",
		"tool": "kiem", "power": 2, "info": "Kiếm rỉ thành kiếm đồng: mỗi nhát trừ 5 máu"},
	"upgrade_sword_iron": {"name": "Rèn kiếm sắt", "icon": "kiem", "price": 2000, "ore": 5, "ore_item": "iron_ore",
		"tool": "kiem", "power": 3, "info": "Cần kiếm đồng: mỗi nhát trừ 8 máu"},
	"upgrade_sword_gold": {"name": "Rèn kiếm vàng", "icon": "kiem", "price": 5000, "ore": 5, "ore_item": "gold_ore",
		"tool": "kiem", "power": 4, "info": "Cần kiếm sắt: mỗi nhát trừ 12 máu"},
}


static func shop(id: String) -> Dictionary:
	return SHOPS.get(id, {})


## What shop `id` sells today: seeds out of season are left out, and of each tool's
## upgrades only the next tier (none once it is gold).
static func stock_for(id: String, season: String) -> Array:
	return shop(id).stock.filter(func(item: String) -> bool:
		if SERVICES.get(item, {}).has("tool"):
			return GameState.tool_power(SERVICES[item].tool) == SERVICES[item].power - 1
		var data := ItemDB.get_item(item)
		return data.get("type", "") != ItemDB.TYPE_SEED or ItemDB.in_season(data.crop, season))


static func is_open(id: String, hour: float) -> bool:
	var h: Array = shop(id).get("hours", [])
	return h.is_empty() or (hour >= h[0] and hour < h[1])


static func hours_text(id: String) -> String:
	var h: Array = shop(id).get("hours", [])
	return "" if h.is_empty() else "%d:00–%d:00" % [h[0], h[1]]


## Buys `n` of item `id`. Returns "" or why not.
static func buy_item(id: String, n: int) -> String:
	var cost: int = ItemDB.get_item(id).price * n
	if not GameState.can_fit(id):
		return "Túi đồ đã đầy!"
	if not GameState.spend_gold(cost):
		return "Không đủ Gold!"
	GameState.add_item(id, n)
	return ""


static func is_service(id: String) -> bool:
	return SERVICES.has(id)


## Why a service cannot be bought right now, or "" if it can.
static func service_block(id: String) -> String:
	var s: Dictionary = SERVICES[id]
	if s.has("tool") and GameState.tool_power(s.tool) >= s.power:
		return "Đã nâng cấp"
	if s.has("tool") and GameState.tool_power(s.tool) < s.power - 1:
		return "Cần nâng cấp bậc trước"
	if s.get("tool", "") == "kiem" and GameState.count_of("kiem") == 0:
		return "Mang kiếm tới mới rèn được"
	if id == "hen" and GameState.hens >= WorldDB.MAX_HENS:
		return "Chuồng đã đủ %d con" % WorldDB.MAX_HENS
	if GameState.gold < s.price:
		return "Không đủ Gold!"
	if s.has("ore") and GameState.count_of(s.ore_item) < s.ore:
		return "Cần %d %s" % [s.ore, ItemDB.get_item_name(s.ore_item).to_lower()]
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
		GameState.remove_item(s.ore_item, s.ore)
	if s.has("tool"):
		GameState.upgrade_tool(s.tool, s.power)
		if s.tool == "kiem":
			GameState.notify("Rèn xong %s: mỗi nhát trừ %d máu." % [ItemDB.get_item_name("kiem").to_lower(),
				ItemDB.weapon_damage("kiem")])
		else:
			GameState.notify("%s xong! Mỗi nhát giờ tính %d." % [s.name, s.power])
	elif id == "hen":
		GameState.hens += 1
		Progress.check_achievements()
		GameState.notify("Một con gà mái mới đã về chuồng của bạn.")
	return true
