class_name MarketDB
extends RefCounted
## The Sunday market on the village square, once the fish market (ProjectDB "cho_ca", story
## MQ08) is rebuilt; older saves: once story chapter OPEN_CHAPTER is done.
## The player's stall takes up to STALL_SLOTS stacks; every SALE_MINUTES between HOURS a
## villager buys one thing, paying MARKET_MULT of its price, LIKE_MULT if it is something
## they like or love. Two travelling merchants each bring one rare thing a week.

const OPEN_CHAPTER := 4
const HOURS := [8, 14]
const STALL_SLOTS := 6
const SALE_MINUTES := 30
const MARKET_MULT := 1.1
const LIKE_MULT := 1.3
const MERCHANTS: Array[String] = ["Lái buôn phương Nam", "Bà hàng xén làng bên"]


static func is_market_day(day: int) -> bool:
	return OrderDB.weekday(day) == 6 and (Progress.projects.has("cho_ca") or Progress.chapter_done.has(OPEN_CHAPTER))


static func is_open(day: int, hour: float) -> bool:
	return is_market_day(day) and hour >= HOURS[0] and hour < HOURS[1]


## What `villager` pays for one `id` of quality `q` at the stall.
static func sale_price(villager: String, id: String, q: int) -> int:
	var liked := TownDB.taste(villager, id) in ["love", "like"]
	return roundi(ItemDB.sell_price(id, q) * (LIKE_MULT if liked else MARKET_MULT))


## The merchants' wares this week: [[merchant index, item id, price]]. The southern trader
## brings a young fruit tree or seed out of season; the peddler an artifact the house lacks
## (once it is open), else something rare from the forest.
static func wares(week: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["market", week])
	var season: String = GameTime.SEASONS[(week * 7 / GameTime.DAYS_PER_SEASON) % GameTime.SEASONS.size()]
	var south: Array = OrchardDB.SAPLINGS.duplicate()
	for id: String in ItemDB.ITEMS:
		var it: Dictionary = ItemDB.ITEMS[id]
		if it.type == ItemDB.TYPE_SEED and not ItemDB.in_season(it.crop, season):
			south.append(id)
	var a: String = south[rng.randi_range(0, south.size() - 1)]
	var b := "nam_linh_chi"
	if Progress.heritage_open():
		var missing := HeritageDB.ids().filter(func(id: String) -> bool: return not Progress.heritage.has(id))
		if not missing.is_empty():
			b = missing[rng.randi_range(0, missing.size() - 1)]
	return [[0, a, price(a)], [1, b, price(b)]]


static func price(id: String) -> int:
	var it := ItemDB.get_item(id)
	return roundi(it.price * 1.5) if it.has("price") else it.get("sell", 0) * 6
