extends Node
## The player's long-term progress: skill XP and levels, chosen professions, life-time
## stats, unlocked achievements (data in SkillDB) and friendship with villagers (TownDB). Also answers what the professions
## and levels change: energy costs, sell prices, drops, double harvests.

signal leveled_up(skill: String, level: int)
signal achievement_unlocked(id: String)
## The đình's book of offerings (BundleDB): a bundle filled, a whole hall finished.
signal bundle_completed(bundle: String)
signal room_completed(room: String)
## The two-year story (ProgressionDB): a chapter opened (its letter is in the mailbox) or done.
signal chapter_opened(n: int)
signal chapter_completed(n: int)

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
var projects: Dictionary = {} # shared work (ProjectDB) id -> day it was finished
var project_kinds: Dictionary = {} # shared work id -> {"kinds" entry id -> Array of items given}
## The bat colony (story 6.2, TR5): "level" 0-5, "box": day the bat box went up (0: not yet),
## "up": day of the last level gained, "guano": last day the roost was gleaned.
var colony: Dictionary = {"level": 0, "box": 0, "up": 0, "guano": 0}
## Year 2 of the story (StoryDB, act 2): the boat's name and the day it is laid up until after
## the storm, the reef's level and the season index of the last drop, produce given to the shared
## kitchen, the storm (houses helped, roof tied, boat pulled up), the whale calf (villagers
## called, waterings), the miners' choice, the day of the meeting at the đình; year 3: the
## views heard on Biển Vàng and the choice made, the ending the council gave and its year.
var story: Dictionary = {"boat_name": "", "boat_repair": 0, "reef": 0, "reef_season": -1, "kitchen": 0, "storm_helped": [], "roof_tied": false, "boat_pulled": false, "whale_called": [], "whale_wet": 0, "mine_choice": "", "meeting_day": 0, "views": [], "bien_vang": "", "ending": "", "council_year": 0}
## Real seconds played on this save (story 11.7: compare with the pacing table), and the
## playtime when each chapter ended (chapter -> seconds).
var playtime := 0.0
var chapter_time: Dictionary = {}
var showcase: Dictionary = {} # step index of ProjectDB.SHOWCASE_STEPS -> day its reward was given
## The mine: boss floor -> day of the first win (its rewards were handed over); rest floor
## chests whose gift was taken (floor -> true) and the day each chest / spring was last used.
var bosses_beaten: Dictionary = {}
var mine_chests: Dictionary = {}
var chest_days: Dictionary = {}
var rest_springs_used: Dictionary = {}
var inauguration_day := 0 # day the inauguration was held (0: not yet); the thanks letter comes next morning
## Rewards that did not fit in the bag, sent by post: letter id "parcel:N" -> {item: count}.
var parcels: Dictionary = {}
var net_perks: Dictionary = {} # small helps from finished shared projects (NetworkDB perk -> true)
## The story chapters (ProgressionDB, 1-based): day each opened / was done, and the "give"
## tasks already handed over at the đình (task id -> true).
var chapter_open: Dictionary = {}
var chapter_done: Dictionary = {}
var chapter_given: Dictionary = {}
## Tasks whose own reward was handed over (task id -> day), so each is given once.
var task_rewarded: Dictionary = {}
## Gifts this week (birthdays not counted): villager -> [week index, gifts].
var gift_week: Dictionary = {}
## The Nhà truyền thống (HeritageDB): artifact id -> day it was given.
var heritage: Dictionary = {}
## "Ký ức gia đình" (MemoryDB): memory id -> day it was learnt.
var memories: Dictionary = {}
## The mother's calls heard (CallDB): call id -> day.
var calls_heard: Dictionary = {}
## Parcels to mother from the Long Hải post office: week last sent, how many ever, the day her
## reply comes (0 none), what was sent.
var post: Dictionary = {"week": -1, "count": 0, "reply": 0, "item": ""}
## Farm buildings ordered from the carpenter (ShopDB.SERVICES "building"): id -> day ordered;
## each stands ShopDB.BUILD_DAYS later. Animals bought for them: "cow" / "goat" / "duck" -> count.
var buildings: Dictionary = {}
var animals: Dictionary = {}
var orders_done: Dictionary = {} # "week:index" -> true, orders from the đình board brought in
## The Sunday market: "stall" (slots on the player's stall), "bought" ("week:merchant" -> true),
## "last_day" (the last market day something sold).
var market: Dictionary = {"stall": [], "bought": {}, "last_day": 0}
var award_year := 0 # last year the village voted (ProgressionDB.AWARD_PARTS)
var ending_day := 0 # day the year-3 Tết ending played (ProgressionDB.ENDING_LINES); 0: not yet
var award := 0 # rice ears (1..4) of the best village certificate from the year-end vote; 0: none yet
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
	projects.clear()
	project_kinds.clear()
	colony = {"level": 0, "box": 0, "up": 0, "guano": 0}
	story = {"boat_name": "", "boat_repair": 0, "reef": 0, "reef_season": -1, "kitchen": 0, "storm_helped": [], "roof_tied": false, "boat_pulled": false, "whale_called": [], "whale_wet": 0, "mine_choice": "", "meeting_day": 0, "views": [], "bien_vang": "", "ending": "", "council_year": 0}
	showcase.clear()
	playtime = 0.0
	chapter_time.clear()
	bosses_beaten.clear()
	mine_chests.clear()
	chest_days.clear()
	rest_springs_used.clear()
	inauguration_day = 0
	chapter_open.clear()
	chapter_done.clear()
	chapter_given.clear()
	task_rewarded.clear()
	gift_week.clear()
	heritage.clear()
	memories.clear()
	calls_heard.clear()
	post = {"week": -1, "count": 0, "reply": 0, "item": ""}
	buildings.clear()
	animals.clear()
	award = 0
	award_year = 0
	ending_day = 0
	orders_done.clear()
	market = {"stall": [], "bought": {}, "last_day": 0}
	parcels.clear()
	net_perks.clear()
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


## Why the professions of `skill` cannot be changed at the đình now ("" if they can).
func respec_block(skill: String) -> String:
	if heritage.size() < SkillDB.RESPEC_ARTIFACTS:
		return "Cụ từ giữ đình lắc đầu: \"Đợi nhà truyền thống đủ %d cổ vật (giờ có %d) rồi hãy xin Thành hoàng.\"" % [
			SkillDB.RESPEC_ARTIFACTS, heritage.size()]
	if stats.get("respec_day", 0) == GameTime.day:
		return "Mỗi ngày chỉ xin đổi nghề được một lần. Mai quay lại."
	if not professions.any(func(p: String) -> bool: return _skill_of(p) == skill):
		return "Chưa chọn nghề nào của %s." % SkillDB.SKILLS[skill].name
	if GameState.gold < SkillDB.RESPEC_PRICE:
		return "Cần %d Gold để dâng lễ." % SkillDB.RESPEC_PRICE
	return ""


## Gives up the professions of `skill` for the gold: they are picked again after sleeping.
## Returns "" or why not.
func respec(skill: String) -> String:
	var why := respec_block(skill)
	if why != "":
		return why
	GameState.spend_gold(SkillDB.RESPEC_PRICE)
	professions.assign(professions.filter(func(p: String) -> bool: return _skill_of(p) != skill))
	for lv: int in SkillDB.PROFESSION_TIERS[skill]:
		if level(skill) >= lv and not pending.any(func(p: Array) -> bool: return p[0] == skill and p[1] == lv):
			pending.append([skill, lv])
	pending.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	stats["respec_day"] = GameTime.day
	add_stat("respecs")
	return ""


func _skill_of(profession: String) -> String:
	for skill: String in SkillDB.PROFESSION_TIERS:
		for lv: int in SkillDB.PROFESSION_TIERS[skill]:
			if profession in SkillDB.PROFESSION_TIERS[skill][lv]:
				return skill
	return ""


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
			m += (0.25 if has("angler") else 0.0) + (0.25 if has("fishmonger") else 0.0) + (0.1 if projects.has("cau_tau") else 0.0)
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


## Extra pull toward rare fish (ItemDB.roll_fish reach): Rare Hunter, the copper hook or the
## Ra Khơi shrimp bait in the bag, incense lit at the islet shrine today.
const BAIT_LUCK := 0.15
func rare_fish_bonus() -> float:
	return (0.35 if has("rare_hunter") else 0.0) + (0.2 if GameState.count_of("luoi_cau_dong") > 0 else 0.0) \
		+ (BAIT_LUCK if GameState.count_of("moi_ra_khoi") > 0 else 0.0) \
		+ (SHRINE_LUCK if blessed_day == GameTime.day else 0.0)


# --- friendship ----------------------------------------------------------------

func hearts(villager: String) -> int:
	return mini(friendship.get(villager, 0) / TownDB.POINTS_PER_HEART, TownDB.MAX_HEARTS)


func add_friendship(villager: String, points: int) -> void:
	var now: int = friendship.get(villager, 0)
	var top := TownDB.POINTS_PER_HEART * TownDB.MAX_HEARTS
	if not heart_events.has("%s:%d" % [villager, TownDB.GATE_HEARTS]): # the last hearts wait for that scene
		top = maxi(TownDB.POINTS_PER_HEART * TownDB.GATE_HEARTS, mini(now, top))
	friendship[villager] = clampi(now + points, 0, top)
	_check_achievements()


## Talking once a day raises friendship. Returns false if already talked today.
func talk(villager: String) -> bool:
	if talked.get(villager, 0) == GameTime.day:
		return false
	talked[villager] = GameTime.day
	add_friendship(villager, TownDB.TALK_POINTS)
	return true


## One gift a day and TownDB.GIFTS_PER_WEEK a week per villager (a birthday gift is extra).
## Returns the taste ("love", ...), "" if already gifted today, "week" if this week's are given.
func give_gift(villager: String, item: String) -> String:
	if gifted.get(villager, 0) == GameTime.day:
		return ""
	var birthday := TownDB.birthday_of(GameTime.day) == villager
	var week := (GameTime.day - 1) / 7
	var w: Array = gift_week.get(villager, [week, 0])
	if w[0] != week:
		w = [week, 0]
	if not birthday:
		if w[1] >= TownDB.GIFTS_PER_WEEK:
			return "week"
		w[1] += 1
		gift_week[villager] = w
	gifted[villager] = GameTime.day
	var taste := TownDB.taste(villager, item)
	var points: int = TownDB.GIFT_POINTS[taste]
	if birthday:
		points *= TownDB.BIRTHDAY_FACTOR
	add_friendship(villager, points)
	return taste


## The next heart scene waiting: [villager, hearts], or []. Town villagers' when the player
## walks into town, or (with `near`) the newcomers', played beside them; `who` limits it to
## one person.
func next_heart_event(near := false, who := "") -> Array:
	for id in friends_here():
		var d: Dictionary = TownDB.VILLAGERS[id]
		if d.get("near", false) != near or (who != "" and id != who):
			continue
		for lv in TownDB.HEART_LEVELS:
			if hearts(id) >= lv and not heart_events.has("%s:%d" % [id, lv]) and not TownDB.heart_event(id, lv).is_empty() \
					and GameTime.year() >= TownDB.HEART_LEVEL_YEAR.get(lv, 1):
				return [id, lv]
	return []


# --- shared works (ProjectDB) ---------------------------------------------------

## Why shared work `id` cannot be finished now ("" when it can): not open yet, done, the
## villager's hearts, the items or the gold missing.
func project_block(id: String) -> String:
	var p := ProjectDB.project(id)
	if projects.has(id):
		return "%s đã xong." % p.name
	if GameTime.day < p.open_day:
		return "Việc này bắt đầu từ %s." % ProgressionDB.date_of(p.open_day)
	for k: Dictionary in p.get("kinds", []):
		var have := kinds_given(id, k.id).size()
		if have < k.count:
			return "Cần góp thêm %d %s (đã góp %d/%d)." % [k.count - have, k.text, have, k.count]
	if p.has("after") and stat_value(p.after[0]) == 0:
		return p.after[1]
	if p.has("helpers"):
		var count := TownDB.VILLAGERS.keys().filter(func(v: String) -> bool: return hearts(v) >= p.helpers[1]).size()
		if count < p.helpers[0]:
			return "Cần %d người từ %d tim tới góp công (đang có %d)." % [p.helpers[0], p.helpers[1], count]
	var npc: String = p.npc
	if hearts(npc) < p.hearts:
		return "Cần %s %d tim (đang %d)." % [TownDB.VILLAGERS[npc].name, p.hearts, hearts(npc)]
	for item: String in p.items:
		if GameState.count_of(item) < p.items[item]:
			return "Cần %d %s (có %d)." % [p.items[item], ItemDB.get_item_name(item).to_lower(), GameState.count_of(item)]
	if GameState.gold < p.gold:
		return "Cần góp %dG." % p.gold
	return ""


## Hands over the items and gold of shared work `id` and records it done. Returns "" or why not.
func finish_project(id: String) -> String:
	var why := project_block(id)
	if why != "":
		return why
	var p := ProjectDB.project(id)
	for item: String in p.items:
		GameState.remove_item(item, p.items[item])
	GameState.spend_gold(p.gold)
	projects[id] = GameTime.day
	if id == "ran":
		story.reef = 1
	add_friendship(p.npc, 100)
	if ProjectDB.NEIGHBOUR.has(id):
		if ProjectDB.NEIGHBOUR.keys().all(func(k: String) -> bool: return projects.has(k)):
			add_stat("ep01_done")
		return ""
	add_stat("projects_done")
	return ""


# --- year 2 of the story (StoryDB) ---------------------------------------------------

## The boat is in the water and not laid up (MQ23; after the storm, BOAT_REPAIR days if it was
## left in the water).
func boat_usable() -> bool:
	return stats.get("boat_launched", 0) > 0 and GameTime.day >= story.boat_repair


## The boat may be launched: BOAT_DAYS after the boatyard (MQ20).
func boat_ready() -> bool:
	return projects.has("xuong_ghe") and stats.get("boat_launched", 0) == 0 \
		and GameTime.day >= projects.xuong_ghe + StoryDB.BOAT_DAYS


func launch_boat(boat_name: String) -> void:
	story.boat_name = boat_name
	add_stat("boat_launched")


## Drops this season's stone and iron at the reef (MQ24 onwards). Returns "" or why not.
## How far the reef may grow: REEF_MAX in the story, REEF_DEEP_MAX after it (EP02).
func reef_max() -> int:
	return StoryDB.REEF_DEEP_MAX if story.get("ending", "") != "" else StoryDB.REEF_MAX


func drop_reef() -> String:
	if not projects.has("ran"):
		return "Chưa có rạn để thả."
	if story.reef >= reef_max():
		return "Rạn đã lớn hết cỡ." if reef_max() == StoryDB.REEF_DEEP_MAX else "Rạn đã lớn hết cỡ (cấp %d). Sau này còn mở rộng ra rạn sâu." % StoryDB.REEF_MAX
	var season := (GameTime.day - 1) / GameTime.DAYS_PER_SEASON
	if story.reef_season == season:
		return "Mùa này đã thả rồi. Mùa sau rạn lên cấp."
	for item: String in StoryDB.REEF_SEASON:
		if GameState.count_of(item) < StoryDB.REEF_SEASON[item]:
			return "Cần %d %s." % [StoryDB.REEF_SEASON[item], ItemDB.get_item_name(item).to_lower()]
	for item: String in StoryDB.REEF_SEASON:
		GameState.remove_item(item, StoryDB.REEF_SEASON[item])
	story.reef_season = season
	return ""


## Produce for the shared kitchen (MQ25): up to `n` of the cheapest produce in the bag. Returns
## how many were given.
func give_kitchen(n: int) -> int:
	var given := 0
	while given < n:
		var best := ""
		for s: Variant in GameState.slots:
			if s != null and ItemDB.get_type(s.id) == ItemDB.TYPE_CROP \
					and (best == "" or ItemDB.sell_price(s.id) < ItemDB.sell_price(best)):
				best = s.id
		if best == "":
			break
		GameState.remove_item(best, 1)
		given += 1
	story.kitchen += given
	return given


func kitchen_open() -> bool:
	return GameTime.day >= StoryDB.KITCHEN_FROM and GameTime.day <= StoryDB.KITCHEN_TO


## Mornings of year 2: the reef grows with the season, the dry season ends, the storm passes,
## the whale calf is saved whether the player came or not.
func _story_morning(day: int) -> void:
	var season := (day - 1) / GameTime.DAYS_PER_SEASON
	if projects.has("ran") and (day - 1) % GameTime.DAYS_PER_SEASON == 0 and story.reef_season == season - 1 \
			and story.reef < reef_max():
		story.reef += 1
		GameState.notify("Rạn Bãi Nam lên cấp %d: %s" % [story.reef, "một loài cá huyền thoại đổi màu về rạn sâu." if story.reef > StoryDB.REEF_MAX
			else "cá quý ven biển dễ cắn hơn."])
	if day == StoryDB.KITCHEN_TO + 1 and stats.get("kitchen_over", 0) == 0:
		add_stat("kitchen_over")
		var shared: bool = story.kitchen >= StoryDB.KITCHEN_SHARED
		if shared:
			add_stat("shared_kitchen")
			for v: String in friends_here():
				add_friendship(v, StoryDB.KITCHEN_POINTS)
		GameState.notify(StoryDB.KITCHEN_END_SHARED if shared else StoryDB.KITCHEN_END_SOLD)
	if day == StoryDB.STORM_AFTER and stats.get("storm_passed", 0) == 0:
		add_stat("storm_passed")
		if stats.get("boat_launched", 0) > 0 and not story.boat_pulled:
			story.boat_repair = day + StoryDB.BOAT_REPAIR
			GameState.notify("Sóng đẩy ghe lên bãi. Ông Lực sửa giúp, %d ngày nữa xong." % StoryDB.BOAT_REPAIR)
		GameState.notify(StoryDB.STORM_MORNING)
	if day == StoryDB.COUNCIL_DAY + 1 and story.ending == "":
		var e := hold_council() # MQ40 missed: Bà Thào writes the result
		GameState.notify("Bà Thào gửi kết quả hội đồng làng: %s. %s" % [e[2], e[3]])
	if day > StoryDB.MEETING_DAY and story.bien_vang == "" and day < StoryDB.MEETING_DAY + GameTime.DAYS_PER_SEASON:
		choose_bien_vang("A") # MQ35 missed: the village says no
		GameState.notify(StoryDB.MEETING_MISSED)
	if day > StoryDB.WHALE_DAY and stats.get("whale_saved", 0) == 0:
		add_stat("whale_saved")
		GameState.notify("Hôm qua dân làng đã đưa cá voi con về biển. Ông Từ Kha nói: \"Con của Ông đã về.\"")


## The storm is on today (MQ27).
func storm_today() -> bool:
	return GameTime.day in StoryDB.STORM_DAYS


## Helping a house on the storm's last night (MQ27). Returns "" or why not.
func help_in_storm(house: String) -> String:
	if GameTime.day != StoryDB.STORM_DAYS[-1] or GameTime.get_day_hour() < StoryDB.STORM_NIGHT_HOUR:
		return "no"
	if house in story.storm_helped:
		return "Nhà này đã chằng chống xong rồi."
	story.storm_helped.append(house)
	for v: String in TownDB.VILLAGERS:
		if TownDB.VILLAGERS[v].get("house", "") == house:
			add_friendship(v, StoryDB.STORM_POINTS)
	add_stat("storm_helped")
	return ""


## The whale calf (MQ28): the villager is called to Bãi Nam. Returns whether they were just called.
func call_for_whale(villager: String) -> bool:
	if GameTime.day != StoryDB.WHALE_DAY or stats.get("whale_saved", 0) > 0 or villager in story.whale_called:
		return false
	story.whale_called.append(villager)
	return true


## The day of the meeting at the đình (MQ33), once the plan has been shown to Bà Thào.
func meeting_day() -> int:
	return story.meeting_day


# --- year 3 of the story (StoryDB) ---------------------------------------------------

## A view on Biển Vàng heard from `villager` between the proposal and the meeting (MQ35).
## Returns whether it was new.
func hear_view(villager: String) -> bool:
	if not StoryDB.VIEWS.has(villager) or villager in story.views or story.bien_vang != "" \
			or GameTime.day < StoryDB.PROPOSAL_DAY or GameTime.day > StoryDB.MEETING_DAY:
		return false
	story.views.append(villager)
	return true


## Choice B (MQ35) is open: Đạt at COOP_HEARTS and "mỏ nhỏ tự quản" picked in year 2.
func coop_open() -> bool:
	return hearts("anh_bay") >= StoryDB.COOP_HEARTS and stats.get("option_coop_mine", 0) > 0


func choose_bien_vang(k: String) -> void:
	story.bien_vang = k
	add_stat("bien_vang")
	if k == "C":
		GameState.add_gold(StoryDB.CHOICE_C_GOLD)
		add_friendship("hai", StoryDB.CHOICE_C_HAI)


## MQ37: the offering for Lễ Cầu Ngư at the đình: OFFER_CROPS produce of gold quality and one
## of the rarer fish. Returns "" or what is missing.
func give_offering() -> String:
	var crops: Array[Dictionary] = []
	var fish := ""
	for s: Variant in GameState.slots:
		if s == null:
			continue
		if ItemDB.get_type(s.id) == ItemDB.TYPE_CROP and s.get("q", 0) >= 2:
			crops.append(s)
		elif fish == "" and ItemDB.get_fish(s.id).get("rarity", 0) >= 1:
			fish = s.id
	var count := 0
	for s: Dictionary in crops:
		count += s.count
	if count < StoryDB.OFFER_CROPS:
		return "Cần %d nông sản chất lượng vàng (có %d)." % [StoryDB.OFFER_CROPS, count]
	if fish == "":
		return "Cần một con cá quý (không phải cá thường)."
	var left := StoryDB.OFFER_CROPS
	for s: Dictionary in crops:
		var n: int = mini(left, s.count)
		GameState.remove_item(s.id, n, s.get("q", 0))
		left -= n
		if left == 0:
			break
	GameState.remove_item(fish, 1)
	add_stat("offering_ready")
	return ""


## MQ38: the sea is alive again: reef, Lăng Ông, the calf, the offering.
func ong_ve_ready() -> bool:
	return story.reef >= StoryDB.CORAL_REEF and projects.has("lang_ong") and stats.get("whale_saved", 0) > 0 \
		and stats.get("offering_ready", 0) > 0


## Điểm Làng (story 8.1): [[part, points], ..., ["Tổng", total]].
func village_score() -> Array:
	var friends := StoryDB.COUNCIL_WORDS.keys().filter(func(v: String) -> bool: return hearts(v) >= StoryDB.SPEAK_HEARTS).size()
	var out := [["Công trình chung (%d/%d)" % [mini(projects.size(), ProjectDB.TOTAL), ProjectDB.TOTAL],
			StoryDB.SCORE_WORK * mini(projects.size(), ProjectDB.TOTAL)],
		["Ông về", StoryDB.SCORE_ONG_VE if stats.get("ong_ve", 0) > 0 else 0],
		["Bà con từ %d tim (%d)" % [StoryDB.SPEAK_HEARTS, friends], StoryDB.SCORE_FRIEND * friends],
		["Bình bầu nông hộ", roundi(StoryDB.SCORE_FAIR * award / 4.0)],
		["Đề xuất Biển Vàng", StoryDB.CHOICE_POINTS.get(story.bien_vang, StoryDB.CHOICE_POINTS.A)],
		["Ký ức gia đình", StoryDB.SCORE_MEMORY * memories.size()]]
	var total := 0
	for p: Array in out:
		total += p[1]
	out.append(["Tổng", total])
	return out


## The ending a Điểm Làng gives: [least score, id, name, announcement] (StoryDB.ENDINGS).
static func ending_for(score: int) -> Array:
	for e: Array in StoryDB.ENDINGS:
		if score >= e[0]:
			return e
	return StoryDB.ENDINGS[-1]


## The council meets today (MQ40): Đông 20 of year 3, and every later Đông 20 while the
## ending is "gieo_hat" (the extra meeting).
func council_due() -> bool:
	var year_day := (GameTime.day - 1) % (GameTime.DAYS_PER_SEASON * GameTime.SEASONS.size()) + 1
	var council_year_day := (StoryDB.COUNCIL_DAY - 1) % (GameTime.DAYS_PER_SEASON * GameTime.SEASONS.size()) + 1
	if GameTime.day < StoryDB.COUNCIL_DAY or year_day != council_year_day or story.council_year == GameTime.year():
		return false
	return story.ending == "" or story.ending == "gieo_hat"


## Holds the council: the ending by Điểm Làng. Returns it (StoryDB.ENDINGS row).
func hold_council() -> Array:
	var e := ending_for(village_score()[-1][1])
	story.ending = e[1]
	story.council_year = GameTime.year()
	add_stat("council")
	return e


# --- the bat colony (ColonyDB) ------------------------------------------------------

## What to do next for MQ09 (quest page): the survey, the box, the trees, then the wait.
func bat_hint() -> String:
	if colony.level > 0:
		return ""
	if stats.get("bat_survey", 0) == 0:
		return "Từ Hạ 8, vào Hang dơi ở góc Đông Bắc trang trại: Hải chờ sẵn ở đó."
	var trees: int = stats.get("trees_planted", 0)
	var plant := "" if trees >= ColonyDB.FIRST_TREES else \
		"Trồng cây ăn quả ở trang trại (%d/%d), cây non bán ở tiệm Cô Mai." % [trees, ColonyDB.FIRST_TREES]
	if colony.box == 0:
		var box := "Mang hộp dơi vào Hang dơi, tới chỗ dơi đậu rồi bấm X để treo." if GameState.count_of("hop_doi") > 0 \
			else "Mua hộp dơi ở Lò rèn Ông Lực trong làng (%dG, 9:00–16:00)." % ItemDB.get_item("hop_doi").price
		return (box + " " + plant).strip_edges()
	if plant != "":
		return plant
	return "Đủ cả rồi: dơi về sau %d ngày kể từ hôm treo hộp. Cứ ngủ qua đêm." % ColonyDB.FIRST_DAYS


## Hangs the bat box in the bag up in the cave (after Hải's survey). Returns "" or why not.
func hang_bat_box() -> String:
	if colony.box > 0:
		return "Hộp dơi đã treo rồi."
	if stats.get("bat_survey", 0) == 0:
		return "Chưa biết treo hộp dơi chỗ nào."
	if GameState.count_of("hop_doi") == 0:
		return "Cần một hộp dơi (lò rèn Ông Lực)."
	GameState.remove_item("hop_doi", 1)
	colony.box = GameTime.day
	return ""


## Morning: the colony gains a level when its time and the farm's fruit trees allow (never loses one).
func _grow_colony(day: int) -> void:
	var lv: int = colony.level
	if lv >= ColonyDB.MAX_LEVEL or colony.box == 0 or stats.get("trees_planted", 0) < ColonyDB.trees_for(lv):
		return
	var season_start := (day - 1) % GameTime.DAYS_PER_SEASON == 0
	var ready: bool = day >= colony.box + ColonyDB.FIRST_DAYS if lv == 0 \
		else season_start and day - colony.up >= GameTime.DAYS_PER_SEASON / 2
	if not ready:
		return
	colony.level = lv + 1
	colony.up = day
	GameState.notify("Đàn dơi lên cấp %d: %s" % [colony.level, ColonyDB.PERKS[colony.level]])
	_check_achievements()


## The roost once a week (ColonyDB.GUANO_DAYS) from level 1: the guano (and wild fruit) piled
## under it, marked taken ({} when nothing yet). The caller hands it over.
func glean_roost() -> Dictionary:
	var got := ColonyDB.gleaning(colony.level)
	if got.is_empty() or (colony.guano > 0 and GameTime.day - colony.guano < ColonyDB.GUANO_DAYS):
		return {}
	colony.guano = GameTime.day
	return got


## What has been given for the "kinds" entry `group` of shared work `id`.
func kinds_given(id: String, group: String) -> Array:
	return project_kinds.get(id, {}).get(group, [])


## Gives from the bag one of each new thing the "kinds" of shared work `id` still need (lowest
## quality first). Returns the names given.
func give_project_kinds(id: String) -> Array[String]:
	var out: Array[String] = []
	var p := ProjectDB.project(id)
	if projects.has(id) or GameTime.day < ProjectDB.gather_day(id):
		return out
	var given: Dictionary = project_kinds.get(id, {})
	for k: Dictionary in p.get("kinds", []):
		var have: Array = given.get(k.id, [])
		for slot in GameState.slots:
			if have.size() >= k.count:
				break
			if slot == null or slot.id in have or not ProjectDB.takes(k.of, slot.id):
				continue
			GameState.remove_item(slot.id, 1)
			have.append(slot.id)
			out.append(ItemDB.get_item_name(slot.id))
		given[k.id] = have
	project_kinds[id] = given
	return out


## The shared works that can take something now (open or gathering, not done).
func open_projects() -> Array[String]:
	var out: Array[String] = []
	for id: String in ProjectDB.PROJECTS.keys() + ProjectDB.NEIGHBOUR.keys():
		if id != "phi_lao" and not projects.has(id) and GameTime.day >= ProjectDB.gather_day(id):
			out.append(id)
	return out


func sand_wind_today() -> bool:
	return ProjectDB.sand_wind(GameTime.day, projects.has("phi_lao"))


## A newcomer is here once their story chapter has opened, or from their "arrive_day"
## (everyone else always).
func arrived(villager: String) -> bool:
	var v: Dictionary = TownDB.VILLAGERS[villager]
	if v.has("arrive_story"): # stays only after that choice on Biển Vàng
		return story.get("bien_vang", "") == v.arrive_story
	if v.has("arrive_day"):
		return GameTime.day >= v.arrive_day
	var ch: int = v.get("arrive", 0)
	return ch == 0 or chapter_open.has(ch) or chapter_done.has(ch)


## The bus to Long Hải runs once its story chapter has opened (LongHaiDB.BUS_CHAPTER).
func bus_runs() -> bool:
	return chapter_open.has(LongHaiDB.BUS_CHAPTER) or chapter_done.has(LongHaiDB.BUS_CHAPTER)


## Everyone the player can befriend right now (TownDB.friends, minus who has not come yet).
func friends_here() -> Array[String]:
	return TownDB.friends().filter(arrived)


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
	_grow_colony(day)
	_story_morning(day)
	# the morning after chapter 2 opens, so it does not pile onto the chapter letter
	if bus_runs() and not mail_seen.has("bus"):
		mail_seen["bus"] = true
		mailbox.append("bus")
	if post.reply > 0 and day >= post.reply: # mother's answer to the last parcel (LongHaiDB.mom_letter)
		mailbox.append("mom:%d:%s" % [post.count, post.item])
		post.reply = 0
	_open_chapters(day)
	_hold_vote(day)
	for room: String in rooms_done:
		if rooms_done[room] == day - 1:
			GameState.notify("%s đã xong: %s" % [BundleDB.ROOMS[room].name, BundleDB.ROOMS[room].info])


## A parcel (gift from a friend, a reward that did not fit) waiting in the mailbox from now on.
func mail_parcel(key: String, items: Dictionary) -> void:
	parcels[key] = items
	if not key in mailbox:
		mailbox.append(key)


## Takes the oldest letter out and hands over what came with it. {} if none.
func read_letter() -> Dictionary:
	if mailbox.is_empty():
		return {}
	var id: String = mailbox.pop_front()
	var l := MailDB.letter(id)
	if parcels.has(id):
		l = {"from": "ong_ba", "items": parcels[id],
			"text": "Bà con vừa giúp cháu dọn lại trang trại. Rương, máy móc, cây giống và đồ đạc cũ, ông gom lại gửi cháu đây. Túi đầy thì phần còn lại vẫn chờ trong hộp thư." if id == SaveGame.RELAYOUT_PARCEL
				else _parcel_text(id)}
		parcels.erase(id)
	var left := {}
	for item: String in l.items:
		if item == "gold":
			GameState.add_gold(l.items[item])
		else:
			var n := GameState.add_item(item, l.items[item])
			if n > 0:
				left[item] = n
	if not left.is_empty(): # a full bag: what did not fit waits in the mailbox as a parcel
		var key := "parcel:%d:%s" % [GameTime.day, id]
		parcels[key] = left
		mailbox.append(key)
		GameState.notify("Túi đầy: phần quà còn lại vẫn nằm trong hộp thư.")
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
	_give_reward(BundleDB.BUNDLES[bundle].reward, "parcel:%d:%s" % [GameTime.day, bundle], BundleDB.BUNDLES[bundle].name)
	bundle_completed.emit(bundle)
	var room := BundleDB.room_of(bundle)
	if not rooms_done.has(room) and BundleDB.ROOMS[room].bundles.all(bundle_done):
		rooms_done[room] = GameTime.day
		room_completed.emit(room)
		if all_rooms_done():
			add_stat("dinh_restored")


# --- the story chapters -----------------------------------------------------------

## The chapter being played (opened, not done), or 0.
func current_chapter() -> int:
	for n in range(1, ProgressionDB.count() + 1):
		if chapter_open.has(n) and not chapter_done.has(n):
			return n
	return 0


## The next chapter not opened yet (0 when all have opened).
func next_chapter() -> int:
	for n in range(1, ProgressionDB.count() + 1):
		if not chapter_open.has(n):
			return n
	return 0


## The year-end vote's score: [[part name, points], ...] and the total last.
func award_score() -> Array:
	var out := []
	var total := 0
	for p: Dictionary in ProgressionDB.AWARD_PARTS:
		var pts := int(p.points * minf(float(stat_value(p.stat)) / p.goal, 1.0))
		out.append([p.name, pts])
		total += pts
	out.append(["Tổng", total])
	return out


## The last day of Winter (from year AWARD_FROM_YEAR, until four ears): the village votes,
## the certificate goes up in the house, and Ông Ba writes with the prize.
func _hold_vote(day: int) -> void:
	var year := (day - 1) / (GameTime.DAYS_PER_SEASON * GameTime.SEASONS.size()) + 1
	if day % (GameTime.DAYS_PER_SEASON * GameTime.SEASONS.size()) != 0 or year < ProgressionDB.AWARD_FROM_YEAR \
			or award_year >= year or award >= 4:
		return
	var score: Array = award_score()
	var ears := ProgressionDB.ears_for(score[-1][1])
	award_year = year
	award = maxi(award, ears)
	mailbox.append("award:%d:%d" % [year, ears])
	_check_achievements()


## Whether the year-3 Tết ending is due on `day`.
func ending_due(day: int) -> bool:
	return day >= ProgressionDB.ENDING_DAY and ending_day == 0


## The ending has played: remembered, and counted for "Hai năm bên sông".
func finish_story(day: int) -> void:
	ending_day = day
	add_stat("ending")


func story_done() -> bool:
	return chapter_done.size() == ProgressionDB.count()


## Opens every chapter whose season has come and whose previous chapter is done (a save
## from before the story opens its first chapters together), each with Ông Ba's letter.
func _open_chapters(day: int) -> void:
	var n := next_chapter()
	while n > 0 and day >= ProgressionDB.season_start(n) and (n == 1 or chapter_done.has(n - 1)):
		chapter_open[n] = day
		var id := "chapter:%d" % n
		if not mail_seen.has(id):
			mail_seen[id] = true
			mailbox.append(id)
		chapter_opened.emit(n)
		_check_chapter()
		n = next_chapter()


func task_done(task: Dictionary) -> bool:
	if task.has("give"):
		return chapter_given.has(task.id)
	return stat_value(task.stat) >= task.goal


## Finishes the current chapter when all its tasks are met: reward (by post when the bag is
## full) and a note; the next chapter opens on a later morning.
func _check_chapter() -> void:
	var n := current_chapter()
	if n == 0:
		_reward_tasks() # side tasks of chapters already ended
		return
	_reward_tasks()
	if not ProgressionDB.main_tasks(n).all(task_done):
		return
	chapter_done[n] = GameTime.day
	chapter_time[n] = playtime
	var c := ProgressionDB.chapter(n)
	_give_reward(c.reward, "parcel:%d:chapter%d" % [GameTime.day, n], "Chương %d" % n)
	GameState.notify("Xong chương %d: %s! Quà: %s." % [n, c.name, reward_text(c.reward)])
	Sfx.play("new_day")
	chapter_completed.emit(n)
	_check_achievements()


## Each task met in an opened chapter gives its own reward once (by post when the bag is full).
func _reward_tasks() -> void:
	for t: Dictionary in open_tasks():
		if task_rewarded.has(t.id) or not task_done(t):
			continue
		task_rewarded[t.id] = GameTime.day
		var reward: Dictionary = t.get("reward", {})
		_give_reward(reward, "parcel:%d:task_%s" % [GameTime.day, t.id], t.text)
		GameState.notify("Xong việc: %s. Quà: %s." % [t.text, reward_text(reward)])


## Every task of the chapters opened so far (the current one's and the side tasks of earlier ones).
func open_tasks() -> Array:
	var out: Array = []
	for n in range(1, ProgressionDB.count() + 1):
		if chapter_open.has(n):
			out.append_array(ProgressionDB.chapter(n).tasks)
	return out


## Side tasks of chapters already ended, not met yet (shown on the quest page).
func side_tasks_left() -> Array:
	var cur := current_chapter()
	var out: Array = []
	for n in range(1, ProgressionDB.count() + 1):
		if chapter_done.has(n) and n != cur:
			out.append_array(ProgressionDB.chapter(n).tasks.filter(func(t: Dictionary) -> bool:
				return t.get("side", false) and not task_done(t)))
	return out


## A keepsake came into the bag: one that needs no one to explain it is a memory at once.
func found_keepsake(item: String) -> void:
	var m := MemoryDB.by_item(item)
	if item == "ban_ve_mo":
		add_stat("blueprint_found") # MQ32
	if not m.is_empty() and m.show_to == "":
		learn_memory(m.id)


## Showing the keepsakes in the bag to `villager`: the line of the first one they know
## (the memory is learnt), or "".
func show_keepsake(villager: String) -> String:
	for m: Dictionary in MemoryDB.MEMORIES:
		if m.show_to == villager and not memories.has(m.id) and GameState.count_of(m.item) > 0:
			learn_memory(m.id)
			return m.line
	return ""


## The call ringing tonight at `hour` (CallDB), marked heard, its memory learnt; {} if none.
func take_call(hour: float) -> Dictionary:
	var c := CallDB.due(GameTime.day, hour, calls_heard, memories)
	if c.is_empty():
		return c
	calls_heard[c.id] = GameTime.day
	if c.has("memory"):
		learn_memory(c.memory)
	if c.has("stat"):
		add_stat(c.stat)
	return c


func learn_memory(id: String) -> void:
	if memories.has(id) or MemoryDB.get_memory(id).is_empty():
		return
	memories[id] = GameTime.day
	if id == "mine_map": # MQ33: the meeting at the đình
		story.meeting_day = maxi(StoryDB.CLEAR_DAY, GameTime.day + StoryDB.CLEAR_WAIT)
	GameState.notify("Ký ức gia đình %d/%d: %s." % [memories.size(), MemoryDB.count(), MemoryDB.get_memory(id).title])
	Sfx.play("new_day")
	_check_achievements()


## Hands over at the đình whatever the current chapter's "give" tasks still need and the bag
## holds (any quality, lowest first). Returns the task texts done now.
func give_chapter_items() -> Array[String]:
	var done: Array[String] = []
	var n := current_chapter()
	if n == 0:
		return done
	for t: Dictionary in ProgressionDB.chapter(n).tasks:
		if t.has("give") and not t.has("to") and not chapter_given.has(t.id) and GameState.count_of(t.give[0]) >= t.give[1]:
			GameState.remove_item(t.give[0], t.give[1])
			chapter_given[t.id] = true
			done.append(t.text)
	if not done.is_empty():
		_check_chapter()
	return done


## The current chapter's "give" tasks not handed over yet.
func pending_gives() -> Array:
	var n := current_chapter()
	if n == 0:
		return []
	return ProgressionDB.chapter(n).tasks.filter(func(t: Dictionary) -> bool:
		return t.has("give") and not t.has("to") and not chapter_given.has(t.id))


## Hands `villager` what the current chapter's tasks, and the side tasks still left from
## earlier chapters, bring to them ("to") if the bag holds enough. Returns the task texts done now.
func give_to(villager: String) -> Array[String]:
	var done: Array[String] = []
	var n := current_chapter()
	if Visit.is_guest():
		return done
	var tasks: Array = side_tasks_left()
	if n > 0:
		tasks.append_array(ProgressionDB.chapter(n).tasks)
	for t: Dictionary in tasks:
		if t.get("to", "") == villager and not chapter_given.has(t.id) and GameState.count_of(t.give[0]) >= t.give[1]:
			GameState.remove_item(t.give[0], t.give[1])
			chapter_given[t.id] = true
			done.append(t.text)
	if not done.is_empty():
		_check_achievements()
	return done


## Gold and items into the bag; what does not fit comes by post as `parcel_id`.
func _give_reward(reward: Dictionary, parcel_id: String, what: String) -> void:
	var parcel := {}
	for id: String in reward:
		if id == "gold":
			GameState.add_gold(reward[id])
		elif id == "tool": # Ông Lực reforges the pickaxe (gold instead if it is that good already)
			if GameState.tool_power("pickaxe") < reward[id]:
				GameState.upgrade_tool("pickaxe", reward[id])
			else:
				GameState.add_gold(1000)
		else:
			var left := GameState.add_item(id, reward[id])
			if left > 0:
				parcel[id] = left
	if not parcel.is_empty():
		parcels[parcel_id] = parcel
		GameState.notify("Túi đầy: quà của %s sẽ gửi qua thư ngày mai." % what)


static func reward_text(reward: Dictionary) -> String:
	var parts: Array[String] = []
	for id: String in reward:
		if id == "tool":
			parts.append("cuốc chim rèn lại")
			continue
		parts.append("%dG" % reward[id] if id == "gold" else "%d %s" % [reward[id], ItemDB.get_item_name(id)])
	return ", ".join(parts)


## A fish landed: counts it and keeps the biggest size (collection page).
func note_fish(id: String, size_cm: int, q := 0) -> void:
	var rec: Dictionary = fish_log.get(id, {"count": 0, "best": 0})
	rec.count += 1
	rec.best = maxi(rec.best, size_cm)
	rec.q = maxi(rec.get("q", 0), q)
	fish_log[id] = rec
	if _rng.randf() < artifact_chance(HeritageDB.FISH_CHANCE):
		var found_id := find_artifact("fish")
		if found_id != "":
			GameState.notify("Lưỡi câu móc lên cả %s!" % ItemDB.get_item_name(found_id))


# --- farm buildings ------------------------------------------------------------------

## True once building `id` stands (its BUILD_DAYS after ordering are over).
## Brings in order `i` of this week's board (OrderDB): the items at that quality or better
## leave the bag, gold and friendship come. Returns "" or why not.
func deliver_order(i: int) -> String:
	var week := OrderDB.week_of(GameTime.day)
	var o: Dictionary = OrderDB.orders(week)[i]
	if orders_done.has("%d:%d" % [week, i]):
		return "Đơn này đã xong."
	var have := 0
	for q in range(o.q, ItemDB.QUALITY_NAMES.size()):
		have += GameState.count_of(o.item, q)
	if have < o.count:
		return "Chưa đủ: cần %d, trong túi có %d." % [o.count, have]
	var left: int = o.count
	for q in range(o.q, ItemDB.QUALITY_NAMES.size()):
		var n := mini(left, GameState.count_of(o.item, q))
		GameState.remove_item(o.item, n, q)
		left -= n
	orders_done["%d:%d" % [week, i]] = true
	GameState.add_gold(o.gold)
	add_friendship(o.villager, OrderDB.ORDER_FRIENDSHIP)
	add_stat("orders_done")
	check_achievements()
	return ""


## The house's upgrades standing: 0 as bought, 1 kitchen, 2 cellar and altar, 3 tiled house.
func house_level() -> int:
	return 3 if built("house3") else 2 if built("house2") else 1 if built("house1") else 0


func built(id: String) -> bool:
	return buildings.has(id) and GameTime.day >= buildings[id] + ShopDB.BUILD_DAYS


func coop_nests() -> int:
	return WorldDB.COOP_NESTS_BIG if built("coop2") else WorldDB.MAX_HENS


# --- the Nhà truyền thống ---------------------------------------------------------

func heritage_open() -> bool:
	return chapter_done.has(HeritageDB.OPEN_CHAPTER)


## A chance of turning up an artifact, doubled by the lucky ring.
func artifact_chance(base: float) -> float:
	return base * (HeritageDB.LUCKY_MULT if GameState.has_ring("nhan_may_man") else 1.0)


## An artifact of `source` into the bag (counted for the collection). Returns its id, or ""
## when the bag has no room.
func find_artifact(source: String) -> String:
	var id := HeritageDB.pick(_rng, source, found)
	if not GameState.can_fit(id):
		return ""
	GameState.add_item(id, 1)
	note_found(id, 1)
	return id


## Gives every artifact in the bag the house does not have yet (one of each). Returns their
## ids; gifts for each milestone reached come at once (by post if the bag is full).
func donate_artifacts() -> Array[String]:
	var given: Array[String] = []
	for id: String in HeritageDB.ids():
		if not heritage.has(id) and GameState.count_of(id) > 0:
			GameState.remove_item(id, 1)
			heritage[id] = GameTime.day
			given.append(id)
			var gift: Dictionary = HeritageDB.MILESTONES.get(heritage.size(), {})
			if not gift.is_empty():
				_give_reward(gift, "parcel:%d:heritage%d" % [GameTime.day, heritage.size()], "Nhà truyền thống")
				GameState.notify("Nhà truyền thống đủ %d cổ vật! Quà: %s." % [heritage.size(), reward_text(gift)])
	if not given.is_empty():
		_check_achievements()
	return given


## Counts a mineral or mine loot drop for the collection page; other items are ignored.
func note_found(id: String, count: int) -> void:
	if ItemDB.is_mineral(id) or ItemDB.is_forage(id) or ItemDB.get_type(id) == ItemDB.TYPE_ARTIFACT:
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
		"memories":
			return memories.size()
		"hens":
			return GameState.hens
		"year":
			return GameTime.year()
		"skill_max":
			return SkillDB.SKILL_ORDER.filter(func(s: String) -> bool: return level(s) >= SkillDB.MAX_LEVEL).size()
		"met":
			return talked.size()
		"fish_kinds":
			return fish_log.size()
		"rooms_done":
			return rooms_done.size()
		"bundles_done":
			return BundleDB.BUNDLES.keys().filter(bundle_done).size()
		"best_tool":
			var best := 1
			for t in ["hoe", "watering_can", "axe", "pickaxe"]:
				best = maxi(best, GameState.tool_power(t))
			return best
		"chapters_done":
			return chapter_done.size()
		"artifacts":
			return heritage.size()
		"barn_animals":
			return animals.get("cow", 0) + animals.get("goat", 0)
		"ducks":
			return animals.get("duck", 0)
		"artifacts_found":
			return HeritageDB.ids().filter(func(id: String) -> bool: return found.get(id, 0) > 0).size()
		"skill_levels":
			var total := 0
			for s: String in SkillDB.SKILL_ORDER:
				total += level(s)
			return total
		"collection":
			return fish_log.size() + heritage.size()
		"buildings":
			return buildings.size()
		"award":
			return award
		"newcomer_friends":
			return TownDB.NEWCOMERS.filter(func(v: String) -> bool: return hearts(v) >= 6).size()
		"best_hearts":
			var best := 0
			for v: String in friendship:
				best = maxi(best, hearts(v))
			return best
	if stat.begins_with("skills_"): # skills at this level or above
		var lv := int(stat.trim_prefix("skills_"))
		return SkillDB.SKILL_ORDER.filter(func(s: String) -> bool: return level(s) >= lv).size()
	if stat.begins_with("friends_"): # villagers at this many hearts or more
		var h := int(stat.trim_prefix("friends_"))
		return friendship.keys().filter(func(v: String) -> bool: return hearts(v) >= h).size()
	if stat == "bat_level":
		return colony.level
	if stat == "reef_level":
		return story.reef
	if stat == "village_score":
		return village_score()[-1][1]
	if stat == "ba_trao": # MQ37: rounds of the bả trạo practised with the children
		return story.get("ba_trao", 0)
	if stat == "lanterns_hung": # MQ37: lanterns along the landing
		return story.get("lanterns", 0)
	if stat == "cau_ngu_guests": # MQ37: friends asked to stand beside the player
		return story.get("guests", []).size()
	if stat == "tet_y2": # MQ19: bánh tét with Cô Mai, a first-footing, Bé Na's lucky money, the mother's call
		return mini(stats.get("tet_banh", 0), 1) + mini(stats.get("xong_dat", 0), 1) \
			+ mini(stats.get("tet_lixi", 0), 1) + (1 if calls_heard.has("tet_2") else 0)
	if stat.begins_with("caught_"):
		return 1 if fish_log.has(stat.trim_prefix("caught_")) else 0
	if stat.begins_with("project_"):
		return 1 if projects.has(stat.trim_prefix("project_")) else 0
	if stat.begins_with("memory_"):
		return 1 if memories.has(stat.trim_prefix("memory_")) else 0
	if stat.begins_with("fest_"): # years this festival was attended (its gift from Ông Ba taken)
		var fest := stat.trim_prefix("fest_") + ":"
		return festival_prizes.keys().filter(func(k: String) -> bool: return k.begins_with(fest)).size()
	return stats.get(stat, 0)


## Unlocks every achievement whose goal is met (also called each morning).
func _check_achievements() -> void:
	for a: Dictionary in SkillDB.ACHIEVEMENTS:
		if not unlocked.has(a.id) and stat_value(a.stat) >= a.goal:
			unlocked[a.id] = GameTime.day
			GameState.notify("Thành tựu mới: %s! %s" % [a.name, a.info])
			Sfx.play("new_day")
			achievement_unlocked.emit(a.id)
	_check_chapter()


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
		"chest_days": chest_days.duplicate(), "rest_springs_used": rest_springs_used.duplicate(),
		"chapter_open": chapter_open.duplicate(), "chapter_done": chapter_done.duplicate(),
		"chapter_given": chapter_given.duplicate(), "task_rewarded": task_rewarded.duplicate(), "gift_week": gift_week.duplicate(true),
		"heritage": heritage.duplicate(), "memories": memories.duplicate(), "calls_heard": calls_heard.duplicate(), "post": post.duplicate(), "projects": projects.duplicate(), "project_kinds": project_kinds.duplicate(true), "colony": colony.duplicate(), "story": story.duplicate(true), "showcase": showcase.duplicate(), "playtime": playtime, "chapter_time": chapter_time.duplicate(), "buildings": buildings.duplicate(), "animals": animals.duplicate(), "award": award,
		"award_year": award_year, "ending_day": ending_day,
		"orders_done": orders_done.duplicate(), "market": market.duplicate(true), "net_perks": net_perks.duplicate()}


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
	net_perks = s.get("net_perks", {}).duplicate()
	bosses_beaten = s.get("bosses_beaten", {}).duplicate()
	mine_chests = s.get("mine_chests", {}).duplicate()
	chest_days = s.get("chest_days", {}).duplicate()
	rest_springs_used = s.get("rest_springs_used", {}).duplicate()
	chapter_open = s.get("chapter_open", {}).duplicate()
	chapter_done = s.get("chapter_done", {}).duplicate()
	chapter_given = s.get("chapter_given", {}).duplicate()
	task_rewarded = s.get("task_rewarded", {}).duplicate()
	gift_week = s.get("gift_week", {}).duplicate(true)
	heritage = s.get("heritage", {}).duplicate()
	memories = s.get("memories", {}).duplicate()
	calls_heard = s.get("calls_heard", {}).duplicate()
	post.merge(s.get("post", {}), true)
	projects = s.get("projects", {}).duplicate()
	project_kinds = s.get("project_kinds", {}).duplicate(true)
	colony.merge(s.get("colony", {}), true)
	story.merge(s.get("story", {}).duplicate(true), true)
	if stats.has("bat_level"): # older saves counted the colony in stats
		colony.level = maxi(colony.level, stats.bat_level)
	showcase = s.get("showcase", {}).duplicate()
	playtime = s.get("playtime", 0.0)
	chapter_time = s.get("chapter_time", {}).duplicate()
	buildings = s.get("buildings", {}).duplicate()
	animals = s.get("animals", {}).duplicate()
	award = s.get("award", 0)
	award_year = s.get("award_year", 0)
	ending_day = s.get("ending_day", 0)
	orders_done = s.get("orders_done", {}).duplicate()
	market = s.get("market", {"stall": [], "bought": {}, "last_day": 0}).duplicate(true)
	# A save from the 20-floor mine: its Chằn Tinh (the fang marks the first win) counts as
	# the floor-25 boss beaten.
	if found.get("nanh_chan_tinh", 0) > 0 and not bosses_beaten.has(25):
		bosses_beaten[25] = 1


## What the postman says with parcel `id` (its key tells where it came from).
func _parcel_text(id: String) -> String:
	if id.begins_with("gift:"):
		return "Quà của %s gửi từ làng bên qua Mạng lưới Về Làng." % id.get_slice(":", 3)
	if id.begins_with("net:"):
		return "Phần thưởng Mạng lưới Về Làng, túi cháu đầy nên gửi theo thư."
	return "Quà hôm trước túi cháu đầy chưa nhận được, ông gửi theo thư đây."
