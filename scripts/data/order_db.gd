class_name OrderDB
extends RefCounted
## The order board at the đình (open once story chapter OPEN_CHAPTER is done): every Monday
## three villagers post what they need, chosen from what grows, swims or is made that season.
## Bring it before the week ends for gold (ORDER_PAY times what it sells for) and their
## friendship. The orders of a week come from a fixed seed, so only what was done is saved
## (Progress.orders_done).

const OPEN_CHAPTER := 1
const PER_WEEK := 3
const ORDER_PAY := 2.0
const ORDER_FRIENDSHIP := 60
const WEEKDAYS: Array[String] = ["Thứ Hai", "Thứ Ba", "Thứ Tư", "Thứ Năm", "Thứ Sáu", "Thứ Bảy", "Chủ nhật"]


static func week_of(day: int) -> int:
	return (day - 1) / 7


static func weekday(day: int) -> int:
	return (day - 1) % 7


## The week's orders: [{"villager", "item", "count", "q", "gold"}].
static func orders(week: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["orders", week])
	var day := week * 7 + 1
	var season: String = GameTime.SEASONS[((day - 1) / GameTime.DAYS_PER_SEASON) % GameTime.SEASONS.size()]
	var year := (day - 1) / (GameTime.DAYS_PER_SEASON * GameTime.SEASONS.size()) + 1
	var pool := _pool(season)
	var people := TownDB.VILLAGER_ORDER.duplicate()
	var out: Array = []
	for i in PER_WEEK:
		var who: String = people.pop_at(rng.randi_range(0, people.size() - 1))
		var item: String = pool[rng.randi_range(0, pool.size() - 1)]
		var cheap: bool = ItemDB.get_item(item).get("sell", 0) < 120
		var count := rng.randi_range(3, 8) if cheap else rng.randi_range(1, 3)
		var q := 1 if year >= 2 and ItemDB.has_quality(item) and rng.randf() < 0.4 else 0
		out.append({"villager": who, "item": item, "count": count, "q": q,
			"gold": roundi(ItemDB.get_item(item).get("sell", 0) * ItemDB.QUALITY_MULT[q] * count * ORDER_PAY) + 50})
	return out


## "Cô Lan cần 5 Cà chua (Bạc)".
static func text(o: Dictionary) -> String:
	return "%s cần %d %s%s" % [TownDB.VILLAGERS[o.villager].name, o.count, ItemDB.get_item_name(o.item),
		" (%s trở lên)" % ItemDB.QUALITY_NAMES[o.q] if o.q > 0 else ""]


## What may be asked for in `season`: crops of the season, its forage, common fish, eggs, and
## (once the story has opened them) milk and processed goods.
static func _pool(season: String) -> Array:
	var out: Array = ["egg"]
	for c: String in ItemDB.CROPS:
		if season in ItemDB.CROPS[c].seasons:
			out.append(ItemDB.CROPS[c].produce)
	for e: Array in ItemDB.forage_pool("farm", season):
		out.append(e[0])
	for f: Dictionary in ItemDB.FISH:
		if f.rarity == 0 and ItemDB.fish_active(f, season, "", -1.0):
			out.append(f.id)
	if Progress.chapter_done.has(3):
		out += ["nuoc_mam", "duong_thot_not"]
	if Progress.built("barn"):
		out.append("sua_bo")
	return out
