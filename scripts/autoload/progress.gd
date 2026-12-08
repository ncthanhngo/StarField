extends Node
## The player's long-term progress: skill XP and levels, chosen professions, life-time
## stats, unlocked achievements (data in SkillDB) and friendship with villagers (TownDB). Also answers what the professions
## and levels change: energy costs, sell prices, drops, double harvests.

signal leveled_up(skill: String, level: int)
signal achievement_unlocked(id: String)
## The đình's book of offerings (BundleDB): a bundle filled, a whole hall finished.
signal bundle_completed(bundle: String)
signal room_completed(room: String)

var xp: Dictionary = {} # skill -> total XP
var professions: Array[String] = []
## Levels 5 / 10 reached whose profession is not chosen yet: [[skill, level], ...].
## The choice is offered after the night's sleep.
var pending: Array = []
var stats: Dictionary = {} # counter -> int
var crop_kinds: Dictionary = {} # crop -> true, every crop ever planted
var unlocked: Dictionary = {} # achievement id -> day unlocked
var friendship: Dictionary = {} # villager -> points (0..TownDB max)
var talked: Dictionary = {} # villager -> last day talked to
var gifted: Dictionary = {} # villager -> last day given a gift
var festival_prizes: Dictionary = {} # "festival id:year" -> true
var heart_events: Dictionary = {} # "villager:hearts" -> true, scenes already seen
var fish_log: Dictionary = {} # fish id -> {"count": int, "best": int (cm), "q": best quality}
var found: Dictionary = {} # mineral / mine loot id (ItemDB.MINERALS) -> how many ever found
var mail_seen: Dictionary = {} # letter id -> true, once delivered
var mailbox: Array = [] # letter ids waiting in the mailbox, oldest first
var bundle_given: Dictionary = {} # bundle id -> Array of item indexes given (gold bundles: [0])
var rooms_done: Dictionary = {} # hall id -> day it was finished; its unlock works from the next day
## The mine: boss floor -> day of the first win (its rewards were handed over); rest floor
## chests whose gift was taken (floor -> true) and the day each chest / spring was last used.
var bosses_beaten: Dictionary = {}
var mine_chests: Dictionary = {}
var chest_days: Dictionary = {}
var rest_springs_used: Dictionary = {}
var inauguration_day := 0 # day the inauguration was held (0: not yet); the thanks letter comes next morning
## Rewards that did not fit in the bag, sent by post: letter id "parcel:N" -> {item: count}.
var parcels: Dictionary = {}
var blessed_day := 0 # day incense was lit at the islet shrine (rare fish that day); not saved
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	reset()


func reset() -> void:
	xp.clear()
	for id in SkillDB.SKILL_ORDER:
		xp[id] = 0
	professions.clear()
	pending.clear()
	stats.clear()
	crop_kinds.clear()
	unlocked.clear()
	friendship.clear()
	talked.clear()
	gifted.clear()
	festival_prizes.clear()
	heart_events.clear()
	fish_log.clear()
	found.clear()
	mail_seen.clear()
	mailbox.clear()
	bundle_given.clear()
	rooms_done.clear()
	bosses_beaten.clear()
	mine_chests.clear()
	chest_days.clear()
	rest_springs_used.clear()
	inauguration_day = 0
	parcels.clear()
	blessed_day = 0
	_rng.randomize()


func level(skill: String) -> int:
	return SkillDB.level_for(xp.get(skill, 0))


func add_xp(skill: String, amount: int) -> void:
	var before := level(skill)
	xp[skill] = xp.get(skill, 0) + amount
	var after := level(skill)
	for lv in range(before + 1, after + 1):
		GameState.notify("Lên cấp! %s cấp %d. Công cụ của nghề này tốn ít thể lực hơn." % [
			SkillDB.SKILLS[skill].name, lv])
		if SkillDB.PROFESSION_TIERS[skill].has(lv):
			pending.append([skill, lv])
		leveled_up.emit(skill, lv)
	if after > before:
		_check_achievements()


func has(profession: String) -> bool:
	return profession in professions


func choose(skill: String, lv: int, profession: String) -> void:
	assert(profession in SkillDB.PROFESSION_TIERS[skill][lv])
	professions.append(profession)
	pending = pending.filter(func(p: Array) -> bool: return not (p[0] == skill and p[1] == lv))


# --- effects -----------------------------------------------------------------

## Energy for a tool swing: 3% less per level of its skill, halved by some professions.
func energy_cost(tool: String, base: int) -> int:
	var skill := SkillDB.skill_of_tool(tool)
	var cost := float(base) * (1.0 - SkillDB.ENERGY_PER_LEVEL * level(skill)) if skill != "" else float(base)
	if (tool == "axe" and has("lumberjack")) or (tool == "pickaxe" and has("strongarm")) \
			or (tool == "fishing_rod" and has("patient")):
		cost *= 0.5
	return maxi(roundi(cost), 1)


## Sell price multiplier from professions.
func sell_bonus(id: String) -> float:
	var m := 1.0
	match ItemDB.get_type(id):
		ItemDB.TYPE_CROP:
			m += (0.1 if has("gardener") else 0.0) + (0.15 if has("trader") else 0.0)
		ItemDB.TYPE_FISH:
			m += (0.25 if has("angler") else 0.0) + (0.25 if has("fishmonger") else 0.0)
	if id == "egg" and has("poultry"):
		m += 0.2
	if id in ["copper_ore", "iron_ore", "gold_ore", "coal"] and has("smelter"):
		m += 0.5
	return m


## Drop count after professions (wood, stone, ore).
func drop_bonus(item: String, count: int) -> int:
	if item == "wood" and has("woodcutter"):
		return ceili(count * 1.25)
	if item == "stone" and has("stonecutter"):
		return ceili(count * 1.5)
	if item in ["copper_ore", "iron_ore", "gold_ore"] and has("miner"):
		return count + 1
	return count


func double_harvest() -> bool:
	return has("green_thumb") and _rng.randf() < 0.2


func double_forage() -> bool:
	return has("gatherer") and _rng.randf() < 0.2


const SHRINE_LUCK := 0.3


## Extra pull toward rare fish (ItemDB.roll_fish reach): Rare Hunter, the copper hook in the
## bag, incense lit at the islet shrine today.
func rare_fish_bonus() -> float:
	return (0.35 if has("rare_hunter") else 0.0) + (0.2 if GameState.count_of("luoi_cau_dong") > 0 else 0.0) \
		+ (SHRINE_LUCK if blessed_day == GameTime.day else 0.0)


# --- friendship ----------------------------------------------------------------

func hearts(villager: String) -> int:
	return mini(friendship.get(villager, 0) / TownDB.POINTS_PER_HEART, TownDB.MAX_HEARTS)


func add_friendship(villager: String, points: int) -> void:
	var top := TownDB.POINTS_PER_HEART * TownDB.MAX_HEARTS
	friendship[villager] = clampi(friendship.get(villager, 0) + points, 0, top)
	_check_achievements()


## Talking once a day raises friendship. Returns false if already talked today.
func talk(villager: String) -> bool:
	if talked.get(villager, 0) == GameTime.day:
		return false
	talked[villager] = GameTime.day
	add_friendship(villager, TownDB.TALK_POINTS)
	return true


## One gift a day per villager. Returns the taste ("love", ...), or "" if already gifted.
func give_gift(villager: String, item: String) -> String:
	if gifted.get(villager, 0) == GameTime.day:
		return ""
	gifted[villager] = GameTime.day
	var taste := TownDB.taste(villager, item)
	var points: int = TownDB.GIFT_POINTS[taste]
	if TownDB.birthday_of(GameTime.day) == villager:
		points *= TownDB.BIRTHDAY_FACTOR
	add_friendship(villager, points)
	return taste


## The next heart scene unlocked and not seen yet: [villager, hearts], or []. In town
## (default) the villagers', on the farm the neighbour's.
func next_heart_event(on_farm := false) -> Array:
	for id in TownDB.friends():
		if TownDB.VILLAGERS[id].get("farm", false) != on_farm:
			continue
		for lv in TownDB.HEART_LEVELS:
			if hearts(id) >= lv and not heart_events.has("%s:%d" % [id, lv]):
				return [id, lv]
	return []


func boss_beaten(floor_n: int) -> bool:
	return bosses_beaten.has(floor_n)


# --- stats & achievements ---------------------------------------------------

func add_stat(stat: String, amount := 1) -> void:
	stats[stat] = stats.get(stat, 0) + amount
	_check_achievements()


## Raises `stat` to `value` if it is higher (records such as the deepest mine floor).
func note_max(stat: String, value: int) -> void:
	if value > stats.get(stat, 0):
		stats[stat] = value
		_check_achievements()


## Puts the letters due on `day` (MailDB) into the mailbox, each once.
func deliver_mail(day: int) -> void:
	for id in MailDB.due(day):
		if not mail_seen.has(id):
			mail_seen[id] = true
			mailbox.append(id)
	for id: String in parcels:
		if not id in mailbox:
			mailbox.append(id)
	GameState.fit_bag()
	if inauguration_day > 0 and day > inauguration_day and not mail_seen.has("dinh_thanks"):
		mail_seen["dinh_thanks"] = true
		mailbox.append("dinh_thanks")
	for room: String in rooms_done:
		if rooms_done[room] == day - 1:
			GameState.notify("%s đã xong: %s" % [BundleDB.ROOMS[room].name, BundleDB.ROOMS[room].info])


## Takes the oldest letter out and hands over what came with it. {} if none.
func read_letter() -> Dictionary:
	if mailbox.is_empty():
		return {}
	var id: String = mailbox.pop_front()
	var l := MailDB.letter(id)
	if parcels.has(id):
		l = {"from": "ong_ba", "items": parcels[id],
			"text": "Quà của sổ công đức hôm trước túi cháu đầy chưa nhận được, ông gửi theo thư đây."}
		parcels.erase(id)
	for item: String in l.items:
		if item == "gold":
			GameState.add_gold(l.items[item])
		else:
			GameState.add_item(item, l.items[item])
	return l


# --- the đình's book of offerings ----------------------------------------------

func bundle_done(bundle: String) -> bool:
	return bundle_given.get(bundle, []).size() >= BundleDB.need(bundle)


func room_done(room: String) -> bool:
	return rooms_done.has(room)


func all_rooms_done() -> bool:
	return rooms_done.size() == BundleDB.ROOMS.size()


## The hall's improvement works from the morning after it was finished.
func room_unlocked(room: String) -> bool:
	return rooms_done.has(room) and rooms_done[room] < GameTime.day


## Gives item `index` of `bundle` from the bag (any quality, lowest first). Returns false
## when the bundle is full, the item was given already or the bag holds too few.
func donate(bundle: String, index: int) -> bool:
	var b := BundleDB.bundle(bundle)
	if b.is_empty() or BundleDB.is_gold(bundle) or bundle_done(bundle):
		return false
	var given: Array = bundle_given.get(bundle, [])
	var entry: Array = b.items[index]
	if index in given or GameState.count_of(entry[0]) < entry[1]:
		return false
	GameState.remove_item(entry[0], entry[1])
	given.append(index)
	bundle_given[bundle] = given
	_after_donation(bundle)
	return true


## Pays a village fund bundle. Returns false without enough gold or when paid already.
func donate_gold(bundle: String) -> bool:
	if not BundleDB.is_gold(bundle) or bundle_done(bundle) or not GameState.spend_gold(BundleDB.BUNDLES[bundle].gold):
		return false
	bundle_given[bundle] = [0]
	_after_donation(bundle)
	return true


func _after_donation(bundle: String) -> void:
	if not bundle_done(bundle):
		return
	var reward: Dictionary = BundleDB.BUNDLES[bundle].reward
	var parcel := {}
	for id: String in reward:
		if id == "gold":
			GameState.add_gold(reward[id])
		else:
			var left := GameState.add_item(id, reward[id])
			if left > 0:
				parcel[id] = left
	if not parcel.is_empty():
		parcels["parcel:%d:%s" % [GameTime.day, bundle]] = parcel
		GameState.notify("Túi đầy: quà của %s sẽ gửi qua thư ngày mai." % BundleDB.BUNDLES[bundle].name)
	bundle_completed.emit(bundle)
	var room := BundleDB.room_of(bundle)
	if not rooms_done.has(room) and BundleDB.ROOMS[room].bundles.all(bundle_done):
		rooms_done[room] = GameTime.day
		room_completed.emit(room)
		if all_rooms_done():
			add_stat("dinh_restored")


## A fish landed: counts it and keeps the biggest size (collection page).
func note_fish(id: String, size_cm: int, q := 0) -> void:
	var rec: Dictionary = fish_log.get(id, {"count": 0, "best": 0})
	rec.count += 1
	rec.best = maxi(rec.best, size_cm)
	rec.q = maxi(rec.get("q", 0), q)
	fish_log[id] = rec


## Counts a mineral or mine loot drop for the collection page; other items are ignored.
func note_found(id: String, count: int) -> void:
	if ItemDB.is_mineral(id) or ItemDB.is_forage(id):
		found[id] = found.get(id, 0) + count


func note_planted(crop: String) -> void:
	crop_kinds[crop] = true
	_check_achievements()


func stat_value(stat: String) -> int:
	if stat.begins_with("level_"):
		return level(stat.trim_prefix("level_"))
	match stat:
		"crop_kinds":
			return crop_kinds.size()
		"hens":
			return GameState.hens
		"year":
			return GameTime.year()
		"skill_max":
			return SkillDB.SKILL_ORDER.filter(func(s: String) -> bool: return level(s) >= SkillDB.MAX_LEVEL).size()
		"met":
			return talked.size()
		"best_hearts":
			var best := 0
			for v: String in friendship:
				best = maxi(best, hearts(v))
			return best
	return stats.get(stat, 0)


## Unlocks every achievement whose goal is met (also called each morning).
func _check_achievements() -> void:
	for a: Dictionary in SkillDB.ACHIEVEMENTS:
		if not unlocked.has(a.id) and stat_value(a.stat) >= a.goal:
			unlocked[a.id] = GameTime.day
			GameState.notify("Thành tựu mới: %s! %s" % [a.name, a.info])
			Sfx.play("new_day")
			achievement_unlocked.emit(a.id)


func check_achievements() -> void:
	_check_achievements()


# --- save ----------------------------------------------------------------------

func save_state() -> Dictionary:
	return {"xp": xp.duplicate(), "professions": professions.duplicate(), "pending": pending.duplicate(true),
		"stats": stats.duplicate(), "crop_kinds": crop_kinds.duplicate(), "unlocked": unlocked.duplicate(),
		"friendship": friendship.duplicate(), "talked": talked.duplicate(), "gifted": gifted.duplicate(),
		"festival_prizes": festival_prizes.duplicate(), "heart_events": heart_events.duplicate(),
		"fish_log": fish_log.duplicate(true), "found": found.duplicate(), "mail_seen": mail_seen.duplicate(), "mailbox": mailbox.duplicate(),
		"bundle_given": bundle_given.duplicate(true), "rooms_done": rooms_done.duplicate(),
		"inauguration_day": inauguration_day, "parcels": parcels.duplicate(true),
		"bosses_beaten": bosses_beaten.duplicate(), "mine_chests": mine_chests.duplicate(),
		"chest_days": chest_days.duplicate(), "rest_springs_used": rest_springs_used.duplicate()}


func load_state(s: Dictionary) -> void:
	reset()
	xp.merge(s.xp, true)
	professions.assign(s.professions)
	pending = s.pending.duplicate(true)
	stats = s.stats.duplicate()
	crop_kinds = s.crop_kinds.duplicate()
	unlocked = s.unlocked.duplicate()
	friendship = s.friendship.duplicate()
	talked = s.talked.duplicate()
	gifted = s.gifted.duplicate()
	festival_prizes = s.festival_prizes.duplicate()
	heart_events = s.get("heart_events", {}).duplicate()
	fish_log = s.get("fish_log", {}).duplicate(true)
	found = s.get("found", {}).duplicate()
	mail_seen = s.get("mail_seen", {}).duplicate()
	mailbox = s.get("mailbox", []).duplicate()
	bundle_given = s.get("bundle_given", {}).duplicate(true)
	rooms_done = s.get("rooms_done", {}).duplicate()
	inauguration_day = s.get("inauguration_day", 0)
	parcels = s.get("parcels", {}).duplicate(true)
	bosses_beaten = s.get("bosses_beaten", {}).duplicate()
	mine_chests = s.get("mine_chests", {}).duplicate()
	chest_days = s.get("chest_days", {}).duplicate()
	rest_springs_used = s.get("rest_springs_used", {}).duplicate()
	# A save from the 20-floor mine: its Chằn Tinh (the fang marks the first win) counts as
	# the floor-25 boss beaten.
	if found.get("nanh_chan_tinh", 0) > 0 and not bosses_beaten.has(25):
		bosses_beaten[25] = 1
