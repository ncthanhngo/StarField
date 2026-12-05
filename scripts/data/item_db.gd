class_name ItemDB
extends RefCounted
## Static game data: items, crops and fish. Icons come from items.png (16x16, 8 per row).

const ICON_SHEET: Texture2D = preload("res://assets/sprites/items.png")

const TYPE_TOOL := "tool"
const TYPE_SEED := "seed"
const TYPE_CROP := "crop"
const TYPE_FISH := "fish"

const MAX_STACK := 99

const ITEMS := {
	"hoe": {"name": "Cuốc", "type": TYPE_TOOL, "icon": 0},
	"watering_can": {"name": "Bình tưới", "type": TYPE_TOOL, "icon": 1},
	"fishing_rod": {"name": "Cần câu", "type": TYPE_TOOL, "icon": 2},

	"turnip_seed": {"name": "Hạt củ cải", "type": TYPE_SEED, "icon": 3, "price": 20, "sell": 10, "crop": "turnip"},
	"potato_seed": {"name": "Hạt khoai tây", "type": TYPE_SEED, "icon": 4, "price": 30, "sell": 15, "crop": "potato"},
	"strawberry_seed": {"name": "Hạt dâu tây", "type": TYPE_SEED, "icon": 5, "price": 60, "sell": 30, "crop": "strawberry"},
	"tomato_seed": {"name": "Hạt cà chua", "type": TYPE_SEED, "icon": 6, "price": 40, "sell": 20, "crop": "tomato"},

	"turnip": {"name": "Củ cải", "type": TYPE_CROP, "icon": 8, "sell": 40},
	"potato": {"name": "Khoai tây", "type": TYPE_CROP, "icon": 9, "sell": 70},
	"strawberry": {"name": "Dâu tây", "type": TYPE_CROP, "icon": 10, "sell": 45},
	"tomato": {"name": "Cà chua", "type": TYPE_CROP, "icon": 11, "sell": 35},

	"fish_perch": {"name": "Cá rô", "type": TYPE_FISH, "icon": 12, "sell": 30},
	"fish_carp": {"name": "Cá chép", "type": TYPE_FISH, "icon": 13, "sell": 45},
	"fish_catfish": {"name": "Cá trê", "type": TYPE_FISH, "icon": 14, "sell": 65},
	"fish_snakehead": {"name": "Cá lóc", "type": TYPE_FISH, "icon": 15, "sell": 90},
	"fish_golden": {"name": "Cá tầm vàng", "type": TYPE_FISH, "icon": 16, "sell": 200},
}

## days: watered days from seed to ripe. regrow: days to ripen again after harvest (0 = single harvest).
## row: row in crops.png (columns are stages: seed, sprout, growing, ripe).
const CROPS := {
	"turnip": {"days": 3, "regrow": 0, "produce": "turnip", "yield": 1, "row": 0},
	"potato": {"days": 4, "regrow": 0, "produce": "potato", "yield": 2, "row": 1},
	"strawberry": {"days": 4, "regrow": 2, "produce": "strawberry", "yield": 1, "row": 2},
	"tomato": {"days": 5, "regrow": 3, "produce": "tomato", "yield": 2, "row": 3},
}

## weight: relative chance. difficulty: 0..1 (fish speed and progress loss).
## motion: smooth (drifts), dart (sudden jumps), sinker (stays low, bursts up).
const FISH := [
	{"id": "fish_perch", "weight": 40, "difficulty": 0.25, "motion": "smooth"},
	{"id": "fish_carp", "weight": 30, "difficulty": 0.4, "motion": "smooth"},
	{"id": "fish_catfish", "weight": 15, "difficulty": 0.55, "motion": "sinker"},
	{"id": "fish_snakehead", "weight": 10, "difficulty": 0.7, "motion": "dart"},
	{"id": "fish_golden", "weight": 5, "difficulty": 0.9, "motion": "dart"},
]

const SHOP_STOCK := ["turnip_seed", "potato_seed", "strawberry_seed", "tomato_seed"]

static var _icons: Dictionary = {}


static func get_item(id: String) -> Dictionary:
	return ITEMS.get(id, {})


static func get_item_name(id: String) -> String:
	return get_item(id).get("name", id)


static func get_type(id: String) -> String:
	return get_item(id).get("type", "")


static func sell_price(id: String) -> int:
	return get_item(id).get("sell", 0)


static func is_stackable(id: String) -> bool:
	return get_type(id) != TYPE_TOOL


static func get_icon(id: String) -> Texture2D:
	if not _icons.has(id):
		var idx: int = get_item(id).get("icon", 0)
		var tex := AtlasTexture.new()
		tex.atlas = ICON_SHEET
		tex.region = Rect2((idx % 8) * 16, (idx / 8) * 16, 16, 16)
		_icons[id] = tex
	return _icons[id]


static func roll_fish(rng: RandomNumberGenerator) -> Dictionary:
	var total := 0
	for f in FISH:
		total += f.weight
	var roll := rng.randi_range(1, total)
	for f in FISH:
		roll -= f.weight
		if roll <= 0:
			return f
	return FISH[0]
