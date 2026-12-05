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
## size: length range in cm and rarity label, shown in the catch popup only.
const FISH := [
	{"id": "fish_perch", "weight": 40, "difficulty": 0.25, "motion": "smooth", "size": [12, 28], "rarity": 0},
	{"id": "fish_carp", "weight": 30, "difficulty": 0.4, "motion": "smooth", "size": [25, 60], "rarity": 0},
	{"id": "fish_catfish", "weight": 15, "difficulty": 0.55, "motion": "sinker", "size": [30, 80], "rarity": 1},
	{"id": "fish_snakehead", "weight": 10, "difficulty": 0.7, "motion": "dart", "size": [35, 90], "rarity": 1},
	{"id": "fish_golden", "weight": 5, "difficulty": 0.9, "motion": "dart", "size": [60, 140], "rarity": 2},
]
const RARITY_NAMES := ["Thường", "Hiếm", "Huyền thoại"]
const RARITY_COLORS := [Color("e9d3a4"), Color("7ec8ff"), Color("ffd24a")]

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


## reach 0..1: how far out the bobber landed. Far casts make rarer fish more likely
## (uncommon x2, rare x3 at full reach).
static func roll_fish(rng: RandomNumberGenerator, reach := 0.0) -> Dictionary:
	var total := 0.0
	for f in FISH:
		total += _fish_weight(f, reach)
	var roll := rng.randf() * total
	for f in FISH:
		roll -= _fish_weight(f, reach)
		if roll <= 0.0:
			return f
	return FISH[0]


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
