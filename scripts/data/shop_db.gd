class_name ShopDB
extends RefCounted
## The shops: the seed stall on the farm and the five shops in town. Each sells items
## (bought at ItemDB "price") and possibly services listed in SERVICES.
## hours: [open, close) in game hours; no hours = always open.

## Seeds are only on sale in their season (stock_for).
const SMITH_DISCOUNT := 0.25 # off tool upgrades once the đình's Gian Lò Rèn is restored
const SEEDS := ["turnip_seed", "potato_seed", "strawberry_seed", "tomato_seed", "corn_seed", "melon_seed",
	"pumpkin_seed", "eggplant_seed", "green_bean_seed", "bok_choy_seed", "garlic_seed", "cauliflower_seed",
	"chili_seed", "cucumber_seed", "bitter_melon_seed", "peanut_seed", "sweet_potato_seed", "gourd_seed",
	"sugarcane_seed", "napa_cabbage_seed"]
const SHOPS := {
	"seeds": {"name": "Quầy hạt giống", "stock": SEEDS},
	"general": {"name": "Tạp hóa Cô Mai", "hours": [9, 17], "stock": ["backpack", "big_backpack"] + SEEDS + ["phi_lao_seed", "bread", "ginger_tea", "com_nam"]
		+ OrchardDB.SAPLINGS + ["hom_thanh_long", "day_thung"]},
	"blacksmith": {"name": "Lò rèn Ông Lực", "hours": [9, 16],
		"stock": ["upgrade_axe", "upgrade_axe_iron", "upgrade_axe_gold", "upgrade_pickaxe", "upgrade_pickaxe_iron",
			"upgrade_pickaxe_gold", "upgrade_hoe", "upgrade_hoe_iron", "upgrade_hoe_gold", "upgrade_can",
			"upgrade_can_iron", "upgrade_can_gold", "upgrade_sword", "upgrade_sword_iron", "upgrade_sword_gold",
			"upgrade_axe_tinh_kim", "upgrade_pickaxe_tinh_kim", "upgrade_hoe_tinh_kim", "upgrade_can_tinh_kim",
			"upgrade_sword_tinh_kim", "kiem_thep", "kiem_lam", "kiem_hac_thiet", "ao_da", "dao_gam_dong", "bua_go_lim", "forge_giap_tinh_kim", "coal", "copper_ore", "hop_doi", "den_dat_2", "bo_ban_ghe"]},
	"herbal": {"name": "Quầy thuốc Lan Anh", "hours": [8, 18], "stock": ["thuoc_bo", "dau_gio", "cao_sam"]},
	"carpenter": {"name": "Xưởng mộc nhà Đạt", "hours": [9, 17], "stock": ["wood", "stone", "sap", "go_lim", "fix_greenhouse", "upgrade_coop", "build_barn",
		"house1", "house2", "house3"]},
	"ranch": {"name": "Trại gà Bà Thào", "hours": [9, 16], "stock": ["hen", "duck", "cow", "goat", "fiber"]},
	"fish": {"name": "Tiệm cá Ông Năm", "hours": [6, 12], "stock": ["rod_training", "fishing_rod", "rod_fiberglass", "rod_tinh_kim", "fish_rice", "moi_ra_khoi"]},
	"diner": {"name": "Quán Tùng", "hours": [10, 23], "stock": ["ginger_tea", "bread", "fish_rice"]},
	# Thị trấn Long Hải (LongHaiServices): every seed and sapling in any season, dearer by "mult".
	"cho_huyen": {"name": "Chợ huyện Long Hải", "hours": [6, 13], "mult": 1.25, "any_season": true,
		"stock": SEEDS + OrchardDB.SAPLINGS + ["hom_thanh_long"]},
	# Ready-made machines and torches, each listed once its recipe is known (CraftDB.known).
	"dien_may": {"name": "Điện máy Long Hải", "hours": [8, 18],
		"stock": ["lo_say", "noi_duong", "chum_mam", "vo_ruou", "may_pho_mai", "thung_u", "torch"]},
}

## Items the smith only sells once the mine is reached this deep (Progress.stats.mine_depth),
## and only one of each ever (Progress.stats "bought_<id>").
const GATED := {"ao_da": 10, "dao_gam_dong": 30, "bua_go_lim": 30, "kiem_thep": 0, "kiem_lam": 40,
	"kiem_hac_thiet": 70, "den_dat_2": 0}
const BUILD_DAYS := 3 # a building ordered from the carpenter stands this many days later
const TINH_KIM := {"price": 10000, "ore": 5, "ore_item": "tinh_kim_ore", "power": 5}

## Things sold once at a time that are not bag items.
## Tool upgrades: tool, power (the tier it reaches, one step at a time: copper 2, iron 3,
## gold 4; each hit counts `power` times; the sword's damage is ItemDB.SWORD_TIERS), ore: how many of ore_item it also takes.
const SERVICES := {
	"hen": {"name": "Gà mái", "icon": "egg", "price": 400, "info": "Về ở chuồng gà của bạn"},
	"backpack": {"name": "Ba lô lớn", "icon": "fiber", "price": 2000, "info": "Túi đồ lên 24 ô"},
	"big_backpack": {"name": "Ba lô da", "icon": "fiber", "price": 10000, "info": "Túi đồ lên 36 ô (sau Ba lô lớn)"},
	# Animals (Progress.animals): ducks share the coop's nests, cows and goats need the big barn.
	"duck": {"name": "Vịt", "icon": "trung_vit", "price": 800, "animal": "duck", "needs_building": "coop2",
		"info": "Về chuồng gà đã nâng cấp; đẻ trứng vịt"},
	"cow": {"name": "Bò sữa", "icon": "sua_bo", "price": 1500, "animal": "cow", "needs_building": "barn",
		"info": "Về chuồng lớn; lớn sau 10 ngày thì cho sữa mỗi ngày"},
	"goat": {"name": "Dê", "icon": "sua_de", "price": 2000, "animal": "goat", "needs_building": "barn",
		"info": "Về chuồng lớn; lớn sau 10 ngày thì cho sữa cách ngày"},
	# Buildings (Progress.buildings): on sale once story chapter "chapter" is done (none: from the start).
	"fix_greenhouse": {"name": "Sửa nhà kính", "icon": "tomato_seed", "price": 10000, "materials": {"wood": 200, "stone": 100},
		"building": "greenhouse", "info": "Lắp kính, thay khung: trồng được mọi mùa. Xong sau 3 ngày"},
	"upgrade_coop": {"name": "Nâng cấp chuồng gà", "icon": "egg", "price": 8000, "materials": {"wood": 150},
		"building": "coop2", "chapter": 1, "info": "8 ổ đẻ, nuôi thêm được vịt. Xong sau 3 ngày"},
	"build_barn": {"name": "Xây chuồng lớn", "icon": "sua_bo", "price": 12000, "materials": {"wood": 300, "stone": 100},
		"building": "barn", "chapter": 2, "info": "Ở góc Tây Bắc, dưới chân vách. Nuôi 8 con bò, dê. Xong sau 3 ngày"},
	"house1": {"name": "Nâng cấp nhà: bếp", "icon": "fish_rice", "price": 20000, "materials": {"wood": 300},
		"building": "house1", "chapter": 2, "info": "Gian bếp: nấu được món mới, bấm vào bếp để mở Món ăn. Xong sau 3 ngày"},
	"house2": {"name": "Nâng cấp nhà: hầm và gian thờ", "icon": "thung_u", "price": 60000, "materials": {"go_lim": 150},
		"building": "house2", "needs_building": "house1", "chapter": 6,
		"info": "Hầm ủ (thùng ủ lên tới Hảo hạng) và bàn thờ thắp nhang mỗi ngày. Xong sau 3 ngày"},
	"house3": {"name": "Nâng cấp nhà: nhà ngói", "icon": "tuong_dong", "price": 120000,
		"building": "house3", "needs_building": "house2", "chapter": 8,
		"info": "Nhà ngói tường vôi, có chỗ treo bằng khen. Xong sau 3 ngày"},
	"upgrade_axe": {"name": "Rìu đồng", "icon": "axe", "price": 1000, "ore": 5, "ore_item": "copper_ore",
		"tool": "axe", "power": 2, "info": "Nâng cấp: mỗi nhát rìu tính 2"},
	"upgrade_pickaxe": {"name": "Cuốc chim đồng", "icon": "pickaxe", "price": 1000, "ore": 5, "ore_item": "copper_ore",
		"tool": "pickaxe", "power": 2, "info": "Nâng cấp: mỗi nhát cuốc chim tính 2"},
	"upgrade_axe_iron": {"name": "Rìu sắt", "icon": "axe", "price": 3000, "ore": 5, "ore_item": "iron_ore",
		"tool": "axe", "power": 3, "info": "Cần rìu đồng: mỗi nhát rìu tính 3"},
	"upgrade_pickaxe_iron": {"name": "Cuốc chim sắt", "icon": "pickaxe", "price": 3000, "ore": 5, "ore_item": "iron_ore",
		"tool": "pickaxe", "power": 3, "info": "Cần cuốc chim đồng: mỗi nhát tính 3"},
	"upgrade_axe_gold": {"name": "Rìu vàng", "icon": "axe", "price": 8000, "ore": 5, "ore_item": "gold_ore",
		"tool": "axe", "power": 4, "info": "Cần rìu sắt: mỗi nhát rìu tính 4"},
	"upgrade_pickaxe_gold": {"name": "Cuốc chim vàng", "icon": "pickaxe", "price": 8000, "ore": 5, "ore_item": "gold_ore",
		"tool": "pickaxe", "power": 4, "info": "Cần cuốc chim sắt: mỗi nhát tính 4"},
	"upgrade_hoe": {"name": "Cuốc đồng", "icon": "hoe", "price": 1000, "ore": 5, "ore_item": "copper_ore",
		"tool": "hoe", "power": 2, "info": "Nâng cấp: cuốc 3 ô thẳng hàng một lần"},
	"upgrade_hoe_iron": {"name": "Cuốc sắt", "icon": "hoe", "price": 3000, "ore": 5, "ore_item": "iron_ore",
		"tool": "hoe", "power": 3, "info": "Cần cuốc đồng: cuốc 5 ô một lần"},
	"upgrade_hoe_gold": {"name": "Cuốc vàng", "icon": "hoe", "price": 8000, "ore": 5, "ore_item": "gold_ore",
		"tool": "hoe", "power": 4, "info": "Cần cuốc sắt: cuốc 7 ô một lần"},
	"upgrade_can": {"name": "Bình tưới đồng", "icon": "watering_can", "price": 1000, "ore": 5, "ore_item": "copper_ore",
		"tool": "watering_can", "power": 2, "info": "Nâng cấp: tưới 3 ô, chứa gấp đôi nước"},
	"upgrade_can_iron": {"name": "Bình tưới sắt", "icon": "watering_can", "price": 3000, "ore": 5, "ore_item": "iron_ore",
		"tool": "watering_can", "power": 3, "info": "Cần bình đồng: tưới 5 ô, chứa gấp ba"},
	"upgrade_can_gold": {"name": "Bình tưới vàng", "icon": "watering_can", "price": 8000, "ore": 5, "ore_item": "gold_ore",
		"tool": "watering_can", "power": 4, "info": "Cần bình sắt: tưới 7 ô, chứa gấp bốn"},
	"upgrade_sword": {"name": "Rèn kiếm đồng", "icon": "kiem", "price": 1600, "ore": 5, "ore_item": "copper_ore",
		"tool": "kiem", "power": 2, "info": "Kiếm rỉ thành kiếm đồng: mỗi nhát trừ 5 máu"},
	"upgrade_sword_iron": {"name": "Rèn kiếm sắt", "icon": "kiem", "price": 4000, "ore": 5, "ore_item": "iron_ore",
		"tool": "kiem", "power": 3, "info": "Cần kiếm đồng: mỗi nhát trừ 8 máu"},
	"upgrade_sword_gold": {"name": "Rèn kiếm vàng", "icon": "kiem", "price": 10000, "ore": 5, "ore_item": "gold_ore",
		"tool": "kiem", "power": 4, "info": "Cần kiếm sắt: mỗi nhát trừ 12 máu"},
	# Tier 5, tinh kim (ore from the Hang Cổ): each hit counts 5; the can waters 3x3.
	"upgrade_axe_tinh_kim": {"name": "Rìu tinh kim", "icon": "axe", "price": 20000, "ore": 5,
		"ore_item": "tinh_kim_ore", "tool": "axe", "power": 5, "info": "Cần rìu vàng: mỗi nhát rìu tính 5"},
	"upgrade_pickaxe_tinh_kim": {"name": "Cuốc chim tinh kim", "icon": "pickaxe", "price": 20000, "ore": 5,
		"ore_item": "tinh_kim_ore", "tool": "pickaxe", "power": 5, "info": "Cần cuốc chim vàng: mỗi nhát tính 5"},
	"upgrade_hoe_tinh_kim": {"name": "Cuốc tinh kim", "icon": "hoe", "price": 20000, "ore": 5,
		"ore_item": "tinh_kim_ore", "tool": "hoe", "power": 5, "info": "Cần cuốc vàng: cuốc 9 ô một lần"},
	"upgrade_can_tinh_kim": {"name": "Bình tưới tinh kim", "icon": "watering_can", "price": 20000, "ore": 5,
		"ore_item": "tinh_kim_ore", "tool": "watering_can", "power": 5, "info": "Cần bình vàng: tưới vùng 3x3, chứa gấp năm"},
	"upgrade_sword_tinh_kim": {"name": "Rèn kiếm tinh kim", "icon": "kiem", "price": 20000, "ore": 5,
		"ore_item": "tinh_kim_ore", "tool": "kiem", "power": 5, "info": "Cần kiếm vàng: mỗi nhát trừ 22 máu"},
	"forge_giap_tinh_kim": {"name": "Rèn giáp tinh kim", "icon": "giap_tinh_kim", "price": 5000, "ore": 10,
		"ore_item": "tinh_kim_ore", "gives": "giap_tinh_kim", "info": "Giáp phòng thủ 14"},
}


static func shop(id: String) -> Dictionary:
	return SHOPS.get(id, {})


## Price of item `id` at shop `shop_id` (its "mult", 1 when it has none or the shop is unknown).
static func price(shop_id: String, id: String) -> int:
	return roundi(ItemDB.get_item(id).price * shop(shop_id).get("mult", 1.0))


## What shop `id` sells today: seeds out of season are left out, and of each tool's
## upgrades only the next tier (none once it is gold).
static func stock_for(id: String, season: String) -> Array:
	var any_season: bool = shop(id).get("any_season", false) # seeds and saplings at any time
	return shop(id).stock.filter(func(item: String) -> bool:
		if SERVICES.get(item, {}).has("tool"):
			return GameState.tool_power(SERVICES[item].tool) == SERVICES[item].power - 1
		if SERVICES.get(item, {}).has("building"):
			var s: Dictionary = SERVICES[item]
			return not Progress.buildings.has(s.building) \
				and (not s.has("needs_building") or Progress.buildings.has(s.needs_building)) # a later chapter's: shown, locked
		if item == "phi_lao_seed": # spare seeds for the windbreak, until it stands
			return GameTime.day >= ProjectDB.project("phi_lao").open_day and not Progress.projects.has("phi_lao")
		if item == "moi_ra_khoi":
			return GameTime.day >= TownDB.festival_day("ra_khoi")
		if item == "day_thung": # year 2: for the storm (MQ27)
			return GameTime.day >= StoryDB.TET_DAY
		if item == "go_lim":
			return Progress.chapter_done.has(4)
		if item == "hop_doi": # one is enough; shown locked from chapter 2 until Hải's survey (MQ09)
			return (Progress.stat_value("bat_survey") > 0 or Progress.chapter_open.has(2)) \
				and Progress.colony.box == 0 and GameState.count_of("hop_doi") == 0
		if item == "den_dat_2": # sold once the fish market stands (MQ08); shown before, locked
			return Progress.stats.get("bought_den_dat_2", 0) == 0
		if item == "bo_ban_ghe": # while the school needs them
			return GameTime.day >= ProjectDB.project("diem_truong").open_day and not Progress.projects.has("diem_truong")
		if ItemDB.is_rod(item): # better rods wait for the Fishing level
			return Progress.level("fishing") >= ItemDB.RODS[item].level
		if CraftDB.RECIPES.has(item): # a ready-made machine, once its recipe shows in the menu
			return CraftDB.known(item)
		if GATED.has(item):
			return Progress.stats.get("mine_depth", 0) >= GATED[item] and Progress.stats.get("bought_" + item, 0) == 0
		var data := ItemDB.get_item(item)
		if data.get("type", "") == ItemDB.TYPE_SAPLING: # from Hải's survey of the bat cave (MQ09)
			return any_season or Progress.stat_value("bat_survey") > 0 or Progress.chapter_done.has(OrchardDB.OPEN_CHAPTER)
		return data.get("type", "") != ItemDB.TYPE_SEED or any_season or ItemDB.in_season(data.crop, season))


static func is_open(id: String, hour: float) -> bool:
	var h: Array = shop(id).get("hours", [])
	return h.is_empty() or (hour >= h[0] and hour < h[1])


static func hours_text(id: String) -> String:
	var h: Array = shop(id).get("hours", [])
	return "" if h.is_empty() else "%d:00–%d:00" % [h[0], h[1]]


## Buys `n` of item `id`. Returns "" or why not.
## Why an item on the shelf is not for sale yet ("" if it is).
static func item_block(id: String) -> String:
	if id == "den_dat_2" and not Progress.projects.has("cho_ca"):
		return "Bán khi chợ cá đã họp (góp đồ cho Chợ cá sáng ở đình)."
	if id == "hop_doi" and Progress.stat_value("bat_survey") == 0:
		return "Bán sau khi khảo sát cùng Hải: từ Hạ 8, vào Hang dơi ở góc Đông Bắc trang trại."
	return ""


static func buy_item(id: String, n: int, shop_id := "") -> String:
	if item_block(id) != "":
		return item_block(id)
	var cost: int = price(shop_id, id) * n
	if GATED.has(id) and (n != 1 or Progress.stats.get("bought_" + id, 0) > 0):
		return "Món này chỉ bán một chiếc."
	if not GameState.can_fit(id) or ItemDB.get_type(id) == ItemDB.TYPE_TOOL and GameState.slots.count(null) < n:
		return GameState.bag_full_text()
	if not GameState.spend_gold(cost):
		return "Không đủ Gold!"
	GameState.add_item(id, n)
	if GATED.has(id):
		Progress.add_stat("bought_" + id, n)
	return ""


static func is_service(id: String) -> bool:
	return SERVICES.has(id)


## Why a service cannot be bought right now, or "" if it can.
static func service_block(id: String) -> String:
	var s: Dictionary = SERVICES[id]
	if Visit.is_guest() and not s.has("tool") and id != "backpack" and id != "big_backpack":
		return "Khách không mua cho nhà chủ được"
	if s.has("chapter") and not Progress.chapter_done.has(s.chapter):
		return "Mở khi xong chương %d \"%s\" (xem phím Q)" % [s.chapter, ProgressionDB.chapter(s.chapter).get("name", "")]
	if s.has("tool") and GameState.tool_power(s.tool) >= s.power:
		return "Đã nâng cấp"
	if s.has("tool") and GameState.tool_power(s.tool) < s.power - 1:
		return "Cần nâng cấp bậc trước"
	if s.get("tool", "") == "kiem" and GameState.count_of("kiem") == 0:
		return "Mang kiếm tới mới rèn được"
	if id == "backpack" and GameState.slots.size() >= GameState.BACKPACK_SIZE:
		return "Túi đã đủ rộng"
	if id == "big_backpack" and GameState.slots.size() >= GameState.BIG_BAG_SIZE:
		return "Túi đã đủ rộng"
	if id == "big_backpack" and GameState.slots.size() < GameState.BACKPACK_SIZE:
		return "Cần mua Ba lô lớn trước"
	if s.has("gives") and not GameState.can_fit(s.gives):
		return GameState.bag_full_text()
	if s.has("needs_building") and not Progress.built(s.needs_building):
		return {"barn": "Cần chuồng lớn (Xưởng Mộc)", "coop2": "Cần nâng cấp chuồng gà (Xưởng Mộc)",
			"house1": "Cần nâng cấp nhà lần trước", "house2": "Cần nâng cấp nhà lần trước"}[s.needs_building]
	if (id == "hen" or id == "duck") and GameState.hens + Progress.animals.get("duck", 0) >= Progress.coop_nests():
		return "Chuồng đã đủ %d con" % Progress.coop_nests()
	if (id == "cow" or id == "goat") and Progress.stat_value("barn_animals") >= WorldDB.BARN_MAX:
		return "Chuồng lớn đã đủ %d con" % WorldDB.BARN_MAX
	if s.has("building") and Progress.buildings.has(s.building):
		return "Đã đặt xây"
	for m: String in s.get("materials", {}):
		if GameState.count_of(m) < s.materials[m]:
			return "Cần %d %s" % [s.materials[m], ItemDB.get_item_name(m).to_lower()]
	if GameState.gold < service_price(id):
		return "Không đủ Gold!"
	if s.has("ore") and GameState.count_of(s.ore_item) < s.ore:
		return "Cần %d %s" % [s.ore, ItemDB.get_item_name(s.ore_item).to_lower()]
	return ""


## Gold a service costs now: the smith's tool and sword work is 25% cheaper once the đình's
## Gian Lò Rèn is restored (the ore stays the same). Shown and charged through this.
static func service_price(id: String) -> int:
	var s: Dictionary = SERVICES[id]
	if (s.has("tool") or s.has("gives")) and Progress.room_unlocked("lo_ren"):
		return roundi(s.price * (1.0 - SMITH_DISCOUNT))
	return s.price


## Charges for a service and applies it. Returns false (with a message) if blocked.
static func buy_service(id: String) -> bool:
	var why := service_block(id)
	if why != "":
		GameState.notify(why)
		return false
	var s: Dictionary = SERVICES[id]
	GameState.spend_gold(service_price(id))
	if s.has("ore"):
		GameState.remove_item(s.ore_item, s.ore)
	for m: String in s.get("materials", {}):
		GameState.remove_item(m, s.materials[m])
	if s.has("tool"):
		GameState.upgrade_tool(s.tool, s.power)
		if s.tool == "kiem":
			GameState.notify("Rèn xong %s: mỗi nhát trừ %d máu." % [ItemDB.get_item_name("kiem").to_lower(),
				ItemDB.weapon_damage("kiem")])
		else:
			GameState.notify("Ông Lực rèn xong %s! %s." % [ItemDB.get_item_name(s.tool).to_lower(), ItemDB.tool_text(s.tool)])
	elif s.has("gives"):
		GameState.add_item(s.gives, 1)
		GameState.notify("Ông Lực rèn xong %s!" % ItemDB.get_item_name(s.gives))
	elif id == "backpack" or id == "big_backpack":
		GameState.backpack = true
		GameState.big_backpack = GameState.big_backpack or id == "big_backpack"
		GameState.fit_bag()
		GameState.notify("Ba lô mới: túi đồ giờ có %d ô." % GameState.slots.size())
	elif id == "hen":
		GameState.hens += 1
		Progress.check_achievements()
		GameState.notify("Một con gà mái mới đã về chuồng của bạn.")
	elif s.has("animal"):
		Progress.animals[s.animal] = Progress.animals.get(s.animal, 0) + 1
		Progress.check_achievements()
		GameState.notify("%s đã về %s của bạn." % [s.name, "chuồng gà" if s.animal == "duck" else "chuồng lớn"])
	elif s.has("building"):
		Progress.buildings[s.building] = GameTime.day
		GameState.notify("Đạt nhận việc: %s xong sau %d ngày." % [s.name.to_lower(), BUILD_DAYS])
	return true
