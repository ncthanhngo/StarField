class_name NetworkDB
extends RefCounted
## "Mạng lưới Về Làng" (multiplayer-plan.md §3): what a group of players does together, each in
## their own world. A weekly quest (one a real week, the same for everyone), the long shared
## projects (one after another; each finished gives every member a small help), gifts by
## mail and the fishing contest on Thu 10. The server (server/modules/ve_lang.lua) only adds up,
## caps and remembers who claimed what; goals and rewards are here. None of it is ever needed
## for the story: a player alone and offline finishes everything else.

const PER_CALL := 100 ## most one contribution may carry (the server's cap too)
const STEPS: Array[float] = [0.25, 0.5, 1.0] ## weekly milestones, as parts of the goal
## What each weekly milestone gives every member who put something in.
const STEP_REWARDS: Array[Dictionary] = [{"gold": 200}, {"gold": 400}, {"gold": 600, "items": {"dieu_giay": 1}}]
const WEEKLY: Array[Dictionary] = [
	{"id": "cau_ngu", "name": "Lễ Cầu Ngư liên làng", "goal": 300, "type": ItemDB.TYPE_FISH,
		"text": "Các làng cùng góp 300 con cá cho lễ cầu ngư chung."},
	{"id": "ran_da", "name": "Rạn đá liên làng", "goal": 500, "item": "stone",
		"text": "Góp 500 viên đá thả rạn chung ngoài khơi cho cá về đẻ."},
	{"id": "lan_cho", "name": "Lán chợ chung", "goal": 400, "item": "wood",
		"text": "Góp 400 gỗ dựng lán cho phiên chợ các làng."},
	{"id": "bep_hoi", "name": "Bếp ăn ngày hội", "goal": 400, "type": ItemDB.TYPE_CROP,
		"text": "Góp 400 nông sản cho bếp ăn ngày hội của cả vùng."},
]
## Shared projects, in order: the next opens when the one before is built.
const PROJECTS: Array[Dictionary] = [
	{"id": "dai_bao_bao", "name": "Đài báo bão liên làng", "goal": 600, "item": "copper_ore", "perk": "storm_warning",
		"text": "Góp 600 quặng đồng dựng đài báo bão trên mũi đá.", "perk_text": "Mỗi sáng biết trước thời tiết ngày mai."},
	{"id": "tram_cuu_ho", "name": "Trạm cứu hộ biển", "goal": 1000, "item": "wood", "perk": "rescue",
		"text": "Góp 1.000 gỗ dựng trạm cứu hộ trên bãi.", "perk_text": "Ngất đi chỉ mất nửa tiền thuốc."},
	{"id": "ghe_cuu_ho", "name": "Ghe cứu hộ", "goal": 400, "item": "iron_ore", "perk": "lifeboat",
		"text": "Góp 400 quặng sắt đóng ghe cứu hộ chung.", "perk_text": "Ngất trong mỏ chỉ rơi một chồng đồ."},
]
const PROJECT_REWARD := {"gold": 1000}
const CONTEST := ["fall", 10] ## season and day of Hội Thi Câu Cá: catches that day count for the group
const GIFT_MAX := 99


## Real weeks since 1970, starting Mondays (the server counts the same way).
static func week_now() -> int:
	return floori((Time.get_unix_time_from_system() + 3 * 86400) / 604800.0)


static func weekly(week: int) -> Dictionary:
	return WEEKLY[posmod(week, WEEKLY.size())]


static func weekly_key(week: int) -> String:
	return "w%d:%s" % [week, weekly(week).id]


static func project_key(p: Dictionary) -> String:
	return "proj:" + p.id


## Whether item `id` counts for quest `q`.
static func accepts(q: Dictionary, id: String) -> bool:
	return id == q.item if q.has("item") else ItemDB.get_type(id) == q.type


static func what(q: Dictionary) -> String:
	if q.has("item"):
		return ItemDB.get_item_name(q.item).to_lower()
	return "cá" if q.type == ItemDB.TYPE_FISH else "nông sản"


## A catch's weight for the contest (about 0.012 × length³ grams, as fishers reckon).
static func fish_grams(size_cm: int) -> int:
	return clampi(roundi(0.012 * pow(size_cm, 3)), 1, 50000)


static func project(id: String) -> Dictionary:
	for p in PROJECTS:
		if p.id == id:
			return p
	return {}
