class_name HeritageDB
extends RefCounted
## The village's Nhà truyền thống: forty old things (ItemDB type "artifact", each with its
## story in "info") the player turns up and gives to the đình once story chapter OPEN_CHAPTER
## is done. Where each comes from: "dig" (the soft dig spots on the farm, in the forest and on
## the islet, opened with the hoe), "mine" (the rest floor chest, once a day), "fish" (now and
## then on the hook with a catch). Every MILESTONES step given brings a gift.

const OPEN_CHAPTER := 5 # the house opens once this story chapter is done
## Artifact id -> where it turns up.
const SOURCES := {
	"manh_trong_dong": ["dig"], "tien_dong_co": ["dig", "fish"], "an_go": ["dig"], "binh_gom_lam": ["dig", "fish"],
	"tuong_go": ["dig"], "luoi_cay": ["dig"], "mui_ten_dong": ["dig", "mine"], "riu_da": ["dig"],
	"riu_dong": ["dig", "mine"], "bat_men_ngoc": ["dig"], "chuong_dong": ["mine"], "den_dau": ["dig"],
	"luoc_sung": ["dig"], "tram_bac": ["fish"], "guong_dong": ["mine"], "dieu_cay": ["dig"],
	"quat_nan": ["dig"], "hu_sanh": ["fish"], "con_dau": ["dig"], "manh_bia_da": ["dig"],
	"ngoi_am_duong": ["dig"], "nghe_dat_nung": ["dig"], "voi_gom": ["mine"], "lu_huong": ["mine"],
	"thoi_det": ["dig"], "noi_dong": ["mine"], "chuoi_ma_nao": ["mine"], "khuyen_tai_da": ["dig"],
	"dao_dong_co": ["mine"], "la_ban": ["fish"], "chen_men_ran": ["dig", "fish"], "am_dat": ["dig"],
	"ban_khac_go": ["dig"], "mo_neo_da": ["fish"], "chi_luoi": ["fish"], "tien_kem": ["dig", "fish"],
	"vong_ngoc": ["mine"], "dau_rong_da": ["dig"], "ong_sac_phong": ["dig"], "hop_trau": ["dig"],
}
## Given so far -> gift ("gold" or item id -> count, like ProgressionDB rewards).
const MILESTONES := {
	10: {"gold": 2000, "lo_say": 1}, # and the Lò sấy recipe (CraftDB "heritage")
	20: {"nhan_may_man": 1},
	30: {"tuong_dong": 1},
	40: {"gold": 10000},
}
## Dig spots showing at once in each place (DigSpots tops them up each morning: farm meadow,
## forest floor, shore sand), and what a spot holds when no artifact comes up: [item, min, max].
const DIG_SPOTS := {"farm": 2, "forest": 2, "shore": 1}
const DIG_ICON := 248 # items.png frame drawn on the ground
const DIG_ARTIFACT_CHANCE := 0.45
const DIG_FILLER := [["dat_set", 1, 3], ["stone", 2, 4], ["coal", 1, 2], ["copper_ore", 2, 3]]
const FISH_CHANCE := 0.03 # per fish caught
const MINE_CHANCE := 0.25 # per daily rest floor chest
const LUCKY_MULT := 2.0 # the lucky ring (a milestone gift) doubles these chances


static func ids() -> Array:
	return SOURCES.keys()


static func count() -> int:
	return SOURCES.size()


static func from(source: String) -> Array:
	return ids().filter(func(id: String) -> bool: return source in SOURCES[id])


## One artifact of `source`: those never found weigh four times as much, so a collection fills
## up without endless repeats.
static func pick(rng: RandomNumberGenerator, source: String, found: Dictionary) -> String:
	var pool: Array = []
	for id: String in from(source):
		pool.append([id, 1.0 if found.get(id, 0) > 0 else 4.0])
	return ItemDB.pick_weighted(rng, pool)


static func where_text(id: String) -> String:
	var names := {"dig": "đào ô đất xáo", "mine": "rương tầng nghỉ ở mỏ", "fish": "mắc lưỡi câu"}
	return ", ".join(SOURCES[id].map(func(s: String) -> String: return names[s]))
