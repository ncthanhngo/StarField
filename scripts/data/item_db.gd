class_name ItemDB
extends RefCounted
## Static game data: items, crops and fish. Icons come from items.png (16x16, 8 per row).
## World resources (trees, rocks) and layout live in world_db.gd.

const ICON_SHEET: Texture2D = preload("res://assets/sprites/items.png")

const TYPE_TOOL := "tool"
const TYPE_SEED := "seed"
const TYPE_CROP := "crop"
const TYPE_FISH := "fish"
const TYPE_MATERIAL := "material"
const TYPE_FOOD := "food" # eaten from the hotbar: restores `energy`
const TYPE_FORAGE := "forage" # picked up off the ground; edible ones also have `energy`

const MAX_STACK := 99

const ITEMS := {
	"hoe": {"name": "Cuốc", "type": TYPE_TOOL, "icon": 0},
	"watering_can": {"name": "Bình tưới", "type": TYPE_TOOL, "icon": 1},
	"fishing_rod": {"name": "Cần câu", "type": TYPE_TOOL, "icon": 2},
	"axe": {"name": "Rìu", "type": TYPE_TOOL, "icon": 7},
	"pickaxe": {"name": "Cuốc chim", "type": TYPE_TOOL, "icon": 17},
	"scythe": {"name": "Liềm", "type": TYPE_TOOL, "icon": 18},
	# The sword, given at the mine on the first visit; the smith upgrades it (SWORD_TIERS).
	"kiem": {"name": "Kiếm rỉ", "type": TYPE_TOOL, "icon": 74},
	# Thạch Sanh's golden bow, from the first win over the Chằn Tinh: hits the first creature
	# up to `range` cells ahead, weaker than any sword.
	"cung_vang": {"name": "Cung vàng", "type": TYPE_TOOL, "icon": 79, "damage": 2, "range": 5},

	"turnip_seed": {"name": "Hạt củ cải", "type": TYPE_SEED, "icon": 3, "price": 20, "sell": 10, "crop": "turnip"},
	"potato_seed": {"name": "Hạt khoai tây", "type": TYPE_SEED, "icon": 4, "price": 30, "sell": 15, "crop": "potato"},
	"strawberry_seed": {"name": "Hạt dâu tây", "type": TYPE_SEED, "icon": 5, "price": 60, "sell": 30, "crop": "strawberry"},
	"tomato_seed": {"name": "Hạt cà chua", "type": TYPE_SEED, "icon": 6, "price": 40, "sell": 20, "crop": "tomato"},
	"corn_seed": {"name": "Hạt bắp", "type": TYPE_SEED, "icon": 30, "price": 75, "sell": 35, "crop": "corn"},
	"melon_seed": {"name": "Hạt dưa hấu", "type": TYPE_SEED, "icon": 31, "price": 80, "sell": 40, "crop": "melon"},
	"pumpkin_seed": {"name": "Hạt bí đỏ", "type": TYPE_SEED, "icon": 32, "price": 100, "sell": 50, "crop": "pumpkin"},
	"eggplant_seed": {"name": "Hạt cà tím", "type": TYPE_SEED, "icon": 33, "price": 40, "sell": 20, "crop": "eggplant"},

	"turnip": {"name": "Củ cải", "type": TYPE_CROP, "icon": 8, "sell": 40},
	"potato": {"name": "Khoai tây", "type": TYPE_CROP, "icon": 9, "sell": 70},
	"strawberry": {"name": "Dâu tây", "type": TYPE_CROP, "icon": 10, "sell": 45},
	"tomato": {"name": "Cà chua", "type": TYPE_CROP, "icon": 11, "sell": 35},
	"corn": {"name": "Bắp", "type": TYPE_CROP, "icon": 34, "sell": 50},
	"melon": {"name": "Dưa hấu", "type": TYPE_CROP, "icon": 35, "sell": 250},
	"pumpkin": {"name": "Bí đỏ", "type": TYPE_CROP, "icon": 36, "sell": 320},
	"eggplant": {"name": "Cà tím", "type": TYPE_CROP, "icon": 37, "sell": 60},
	"bot_bap": {"name": "Bột bắp", "type": TYPE_MATERIAL, "icon": 80, "sell": 80}, # from the water mill
	"banh_bap": {"name": "Bánh bắp", "type": TYPE_FOOD, "icon": 85, "sell": 240, "energy": 120}, # 2 corn flour + 1 egg (CraftDB)

	"wild_leek": {"name": "Hành dại", "type": TYPE_FORAGE, "icon": 38, "sell": 60, "energy": 40},
	"wild_daisy": {"name": "Cúc dại", "type": TYPE_FORAGE, "icon": 39, "sell": 30},
	"wild_berry": {"name": "Mâm xôi", "type": TYPE_FORAGE, "icon": 40, "sell": 20, "energy": 25},
	"forest_mushroom": {"name": "Nấm rừng", "type": TYPE_FORAGE, "icon": 41, "sell": 40, "energy": 45},
	"chestnut": {"name": "Hạt dẻ", "type": TYPE_FORAGE, "icon": 42, "sell": 50, "energy": 30},
	"wild_yam": {"name": "Củ từ", "type": TYPE_FORAGE, "icon": 43, "sell": 60, "energy": 50},

	"fish_perch": {"name": "Cá rô", "type": TYPE_FISH, "icon": 12, "sell": 30},
	"fish_carp": {"name": "Cá chép", "type": TYPE_FISH, "icon": 13, "sell": 45},
	"fish_catfish": {"name": "Cá trê", "type": TYPE_FISH, "icon": 14, "sell": 65},
	"fish_snakehead": {"name": "Cá lóc", "type": TYPE_FISH, "icon": 15, "sell": 90},
	"fish_golden": {"name": "Cá tầm vàng", "type": TYPE_FISH, "icon": 16, "sell": 200},
	"fish_diec": {"name": "Cá diếc", "type": TYPE_FISH, "icon": 56, "sell": 35},
	"fish_tram": {"name": "Cá trắm", "type": TYPE_FISH, "icon": 57, "sell": 80},
	"fish_bong": {"name": "Cá bống suối", "type": TYPE_FISH, "icon": 68, "sell": 40},
	"fish_anh_vu": {"name": "Cá anh vũ", "type": TYPE_FISH, "icon": 69, "sell": 260},
	"fish_bong_lau": {"name": "Cá bông lau", "type": TYPE_FISH, "icon": 70, "sell": 120},
	"fish_thu": {"name": "Cá thu", "type": TYPE_FISH, "icon": 81, "sell": 80},
	"fish_muc": {"name": "Mực", "type": TYPE_FISH, "icon": 82, "sell": 110},
	"fish_mu": {"name": "Cá mú", "type": TYPE_FISH, "icon": 83, "sell": 260},

	"wood": {"name": "Gỗ", "type": TYPE_MATERIAL, "icon": 19, "sell": 2, "price": 10},
	"stone": {"name": "Đá", "type": TYPE_MATERIAL, "icon": 20, "sell": 2, "price": 10},
	"fiber": {"name": "Xơ cỏ", "type": TYPE_MATERIAL, "icon": 21, "sell": 1, "price": 5},
	"sap": {"name": "Nhựa cây", "type": TYPE_MATERIAL, "icon": 22, "sell": 3, "price": 15},
	"pine_cone": {"name": "Quả thông", "type": TYPE_MATERIAL, "icon": 23, "sell": 8},
	"egg": {"name": "Trứng gà", "type": TYPE_MATERIAL, "icon": 24, "sell": 50},
	"copper_ore": {"name": "Quặng đồng", "type": TYPE_MATERIAL, "icon": 25, "sell": 6, "price": 40},
	"coal": {"name": "Than", "type": TYPE_MATERIAL, "icon": 26, "sell": 15, "price": 60},
	"quartz": {"name": "Thạch anh", "type": TYPE_MATERIAL, "icon": 62, "sell": 50},
	"amethyst": {"name": "Thạch anh tím", "type": TYPE_MATERIAL, "icon": 63, "sell": 120},
	"iron_ore": {"name": "Quặng sắt", "type": TYPE_MATERIAL, "icon": 66, "sell": 12},
	"gold_ore": {"name": "Quặng vàng", "type": TYPE_MATERIAL, "icon": 67, "sell": 30},
	# Dropped by the mine's creatures (WorldDB.MONSTERS).
	"vo_bo": {"name": "Vỏ bọ cứng", "type": TYPE_MATERIAL, "icon": 71, "sell": 15},
	"canh_doi": {"name": "Cánh dơi", "type": TYPE_MATERIAL, "icon": 72, "sell": 30},
	"lan_tinh": {"name": "Lân tinh", "type": TYPE_MATERIAL, "icon": 73, "sell": 60},
	# The Chằn Tinh's fang: first win over the mine's guardian; a trophy to set down at home.
	"nanh_chan_tinh": {"name": "Nanh Chằn Tinh", "type": TYPE_MATERIAL, "icon": 77, "sell": 1},
	# Picked up on the sand at the ferry landing (Forage).
	"vo_so": {"name": "Vỏ sò", "type": TYPE_MATERIAL, "icon": 64, "sell": 25},
	"con_hen": {"name": "Con hến", "type": TYPE_MATERIAL, "icon": 65, "sell": 35},

	"ginger_tea": {"name": "Trà gừng", "type": TYPE_FOOD, "icon": 27, "sell": 10, "price": 30, "energy": 75},
	"bread": {"name": "Bánh mì", "type": TYPE_FOOD, "icon": 28, "sell": 20, "price": 60, "energy": 150},
	"fish_rice": {"name": "Cơm cá kho", "type": TYPE_FOOD, "icon": 29, "sell": 50, "price": 150, "energy": 350},
	# Festival food (TownDB): not sold in shops.
	"banh_chung": {"name": "Bánh chưng", "type": TYPE_FOOD, "icon": 44, "sell": 120, "energy": 300},
	"banh_troi": {"name": "Bánh trôi", "type": TYPE_FOOD, "icon": 45, "sell": 40, "energy": 100},
	"ruou_nep": {"name": "Rượu nếp", "type": TYPE_FOOD, "icon": 46, "sell": 60, "energy": 125},
	"banh_trung_thu": {"name": "Bánh trung thu", "type": TYPE_FOOD, "icon": 47, "sell": 100, "energy": 250},
	# Vu Lan: released on the farm's river (FestivalGames.release_lantern).
	"hoa_dang": {"name": "Đèn hoa đăng", "type": TYPE_MATERIAL, "icon": 48, "sell": 5},
	# Gifts from the villagers' 6-heart scenes (TownDB.HEART_GIFTS).
	"non_la": {"name": "Nón lá của làng", "type": TYPE_MATERIAL, "icon": 49, "sell": 1},
	"keo_lac": {"name": "Kẹo lạc", "type": TYPE_FOOD, "icon": 50, "sell": 15, "energy": 60},
	"mat_ong": {"name": "Mật ong", "type": TYPE_FOOD, "icon": 84, "sell": 90, "energy": 80}, # from Chị Mai
	"canh_chua": {"name": "Canh chua vườn sông", "type": TYPE_FOOD, "icon": 51, "sell": 80, "energy": 250},
	"hop_go": {"name": "Hộp gỗ khắc cá", "type": TYPE_MATERIAL, "icon": 52, "sell": 1},
	"buc_tranh": {"name": "Tranh của Bé Na", "type": TYPE_MATERIAL, "icon": 53, "sell": 1},
	"luoi_cau_dong": {"name": "Lưỡi câu đồng", "type": TYPE_MATERIAL, "icon": 54, "sell": 1,
		"info": "Mang trong túi: dễ câu được cá hiếm hơn."},
	"so_tay": {"name": "Sổ tay hoa cúc", "type": TYPE_MATERIAL, "icon": 55, "sell": 1},
	# Crafted (CraftDB) and set down on the ground (Placeables).
	"chest": {"name": "Rương gỗ", "type": TYPE_MATERIAL, "icon": 58, "sell": 0},
	"torch": {"name": "Đuốc", "type": TYPE_MATERIAL, "icon": 59, "sell": 1},
	"wood_fence": {"name": "Hàng rào gỗ", "type": TYPE_MATERIAL, "icon": 60, "sell": 1},
	"stone_path": {"name": "Lối đá", "type": TYPE_MATERIAL, "icon": 61, "sell": 0},
}

## days: watered days from seed to ripe. regrow: days to ripen again after harvest (0 = single harvest).
## row: row in crops.png (columns are stages: seed, sprout, growing, ripe).
## seasons: when it grows outdoors (GameTime.SEASONS); the greenhouse grows anything.
const CROPS := {
	"turnip": {"days": 3, "regrow": 0, "produce": "turnip", "yield": 1, "row": 0, "seasons": ["spring"]},
	"potato": {"days": 4, "regrow": 0, "produce": "potato", "yield": 2, "row": 1, "seasons": ["spring"]},
	"strawberry": {"days": 4, "regrow": 2, "produce": "strawberry", "yield": 1, "row": 2, "seasons": ["spring"]},
	"tomato": {"days": 5, "regrow": 3, "produce": "tomato", "yield": 2, "row": 3, "seasons": ["summer"]},
	"corn": {"days": 7, "regrow": 4, "produce": "corn", "yield": 1, "row": 4, "seasons": ["summer", "fall"]},
	"melon": {"days": 8, "regrow": 0, "produce": "melon", "yield": 1, "row": 5, "seasons": ["summer"]},
	"pumpkin": {"days": 9, "regrow": 0, "produce": "pumpkin", "yield": 1, "row": 6, "seasons": ["fall"]},
	"eggplant": {"days": 5, "regrow": 3, "produce": "eggplant", "yield": 1, "row": 7, "seasons": ["fall"]},
}
## Forage that turns up in the forest and on the farm meadow, by season.
const FORAGE := {
	"spring": ["wild_leek", "wild_daisy"],
	"summer": ["wild_berry", "wild_daisy"],
	"fall": ["forest_mushroom", "chestnut"],
	"winter": ["wild_yam", "pine_cone"],
}

## weight: relative chance. difficulty: 0..1 (fish speed and progress loss).
## motion: smooth (drifts), dart (sudden jumps), sinker (stays low, bursts up).
## size: length range in cm and rarity label, shown in the catch popup only.
const FISH := [
	{"id": "fish_perch", "weight": 40, "difficulty": 0.25, "motion": "smooth", "size": [12, 28], "rarity": 0,
		"where": ["river", "pond", "falls"]},
	{"id": "fish_carp", "weight": 30, "difficulty": 0.4, "motion": "smooth", "size": [25, 60], "rarity": 0, "where": ["river"]},
	{"id": "fish_catfish", "weight": 15, "difficulty": 0.55, "motion": "sinker", "size": [30, 80], "rarity": 1},
	{"id": "fish_snakehead", "weight": 10, "difficulty": 0.7, "motion": "dart", "size": [35, 90], "rarity": 1},
	{"id": "fish_golden", "weight": 5, "difficulty": 0.9, "motion": "dart", "size": [60, 140], "rarity": 2, "where": ["river"]},
	{"id": "fish_diec", "weight": 35, "difficulty": 0.3, "motion": "smooth", "size": [10, 25], "rarity": 0, "where": ["pond"]},
	{"id": "fish_tram", "weight": 12, "difficulty": 0.6, "motion": "sinker", "size": [40, 100], "rarity": 1, "where": ["pond"]},
	{"id": "fish_bong", "weight": 40, "difficulty": 0.35, "motion": "dart", "size": [8, 18], "rarity": 0, "where": ["falls"]},
	{"id": "fish_anh_vu", "weight": 6, "difficulty": 0.95, "motion": "dart", "size": [30, 70], "rarity": 2, "where": ["falls"]},
	{"id": "fish_bong_lau", "weight": 14, "difficulty": 0.7, "motion": "sinker", "size": [40, 110], "rarity": 1, "where": ["islet"]},
	{"id": "fish_thu", "weight": 40, "difficulty": 0.45, "motion": "smooth", "size": [30, 70], "rarity": 0, "where": ["sea"]},
	{"id": "fish_muc", "weight": 25, "difficulty": 0.6, "motion": "sinker", "size": [15, 40], "rarity": 1, "where": ["sea"]},
	{"id": "fish_mu", "weight": 8, "difficulty": 0.9, "motion": "dart", "size": [40, 120], "rarity": 2, "where": ["sea"]},
]
## "where": the waters a fish lives in: "river" (farm and ferry), "pond" (village pond),
## "falls" (the pool under the forest waterfall), "sea" (round Hòn Đảo Xa), "islet" (round the islet; every river fish
## lives there too). Default: river and pond.
## The sword by tier (GameState.tool_power("kiem")): name, icon, damage per hit on the
## mine's creatures.
const SWORD_TIERS := [["Kiếm rỉ", 74, 3], ["Kiếm đồng", 75, 5], ["Kiếm sắt", 76, 8], ["Kiếm vàng", 78, 12]]

## The minerals and mine loot on the collection page ("Khoáng & chiến lợi phẩm"):
## where each comes from. Finds are counted in Progress.found.
const MINERALS := [
	{"id": "copper_ore", "from": "Mạch đồng, mỏ tầng 1+"},
	{"id": "coal", "from": "Vỉa than, mỏ tầng 1+"},
	{"id": "quartz", "from": "Đá thạch anh, tầng 4+"},
	{"id": "iron_ore", "from": "Mạch sắt, tầng 6+"},
	{"id": "amethyst", "from": "Mạch thạch anh tím, tầng 8+"},
	{"id": "gold_ore", "from": "Mạch vàng, tầng 12+"},
	{"id": "vo_bo", "from": "Bọ hang, tầng 2+"},
	{"id": "canh_doi", "from": "Dơi, tầng 8+"},
	{"id": "lan_tinh", "from": "Ma trơi, tầng 14+"},
	{"id": "nanh_chan_tinh", "from": "Chằn Tinh, đáy mỏ (tầng 20)"},
]
const RARITY_NAMES := ["Thường", "Hiếm", "Huyền thoại"]
const RARITY_COLORS := [Color("e9d3a4"), Color("7ec8ff"), Color("ffd24a")]


static var _icons: Dictionary = {}


static func get_item(id: String) -> Dictionary:
	return ITEMS.get(id, {})


static func get_item_name(id: String) -> String:
	if id == "kiem":
		return _sword_tier()[0]
	return get_item(id).get("name", id)


## Swords and the bow: what hits the mine's creatures.
static func is_weapon(id: String) -> bool:
	return id == "kiem" or get_item(id).has("damage")


static func weapon_damage(id: String) -> int:
	return _sword_tier()[2] if id == "kiem" else get_item(id).get("damage", 0)


static func _sword_tier() -> Array:
	return SWORD_TIERS[clampi(GameState.tool_power("kiem"), 1, SWORD_TIERS.size()) - 1]


static func get_type(id: String) -> String:
	return get_item(id).get("type", "")


## Sell price with the player's profession bonuses.
static func sell_price(id: String) -> int:
	return roundi(get_item(id).get("sell", 0) * Progress.sell_bonus(id))


static func is_stackable(id: String) -> bool:
	return get_type(id) != TYPE_TOOL


static func in_season(crop: String, season: String) -> bool:
	return season in CROPS[crop].seasons


static func season_names(crop: String) -> String:
	var names: Array[String] = []
	for s: String in CROPS[crop].seasons:
		names.append(GameTime.season_name(s))
	return ", ".join(names)


static func get_icon(id: String) -> Texture2D:
	# The sword's icon follows its tier: cached per icon index.
	var idx: int = _sword_tier()[1] if id == "kiem" else get_item(id).get("icon", 0)
	var key := "kiem:%d" % idx if id == "kiem" else id
	if not _icons.has(key):
		var tex := AtlasTexture.new()
		tex.atlas = ICON_SHEET
		tex.region = Rect2((idx % 8) * 16, (idx / 8) * 16, 16, 16)
		_icons[key] = tex
	return _icons[key]


static func is_mineral(id: String) -> bool:
	return MINERALS.any(func(m: Dictionary) -> bool: return m.id == id)


## reach 0..1: how far out the bobber landed. Far casts make rarer fish more likely
## (uncommon x2, rare x3 at full reach).
static func roll_fish(rng: RandomNumberGenerator, reach := 0.0, place := "river") -> Dictionary:
	var pool := FISH.filter(func(f: Dictionary) -> bool:
		var where: Array = f.get("where", ["river", "pond"])
		return place in where or (place == "islet" and "river" in where))
	var total := 0.0
	for f in pool:
		total += _fish_weight(f, reach)
	var roll := rng.randf() * total
	for f in pool:
		roll -= _fish_weight(f, reach)
		if roll <= 0.0:
			return f
	return pool[0]


static func _fish_weight(f: Dictionary, reach: float) -> float:
	return f.weight * (1.0 + reach * f.rarity)


static func get_fish(id: String) -> Dictionary:
	for f in FISH:
		if f.id == id:
			return f
	return {}


static func roll_fish_size(id: String, rng: RandomNumberGenerator, reach := 0.0) -> int:
	var f := get_fish(id)
	if f.is_empty():
		return 0
	# Bias toward the middle of the range; big ones are rarer. Far casts shift the roll up.
	var t := (rng.randf() + rng.randf()) * 0.5
	t = lerpf(t, 1.0 - (1.0 - t) * (1.0 - t), reach)
	return roundi(lerpf(f.size[0], f.size[1], t))


## Rough weight of a fish of this length (grams ~ 0.012 x cm^3).
static func fish_weight_kg(size_cm: int) -> float:
	return 0.012 * pow(size_cm, 3.0) / 1000.0
