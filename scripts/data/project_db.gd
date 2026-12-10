class_name ProjectDB
extends RefCounted
## The village's shared works (công trình chung, story section 6.1): each needs items, gold and
## the help of one villager at a least number of hearts. Progress.projects records the day each
## was finished; Windbreak (and later ones) show them on the map. Only the first is in so far.

## id -> {"name", "open_day": absolute day it can be started, "items": {id: count}, "gold",
## "npc": villager whose help it needs, "hearts", "info", "done": what finishing it brings}
const PROJECTS := {
	"phi_lao": {"name": "Hàng phi lao chắn cát", "open_day": 10, "items": {"cay_phi_lao": 30}, "gold": 2000,
		"npc": "chu_tu", "hearts": 2,
		"info": "Ươm 30 cây phi lao con từ hạt Ông Lực gửi, góp 2.000G, rồi cùng bà con trồng một hàng phi lao trên bãi cát chắn gió.",
		"done": "Hết gió cát; dải cát dưới hàng phi lao thành đất trồng được."},
}

## Gió cát blows in on these days of Xuân and Hạ until the windbreak stands (story: Xuân 4 is
## the first). On those nights the crops in the open fields do not grow (they never die of it).
const SAND_WIND_DAYS: Array[int] = [4, 11, 18, 25]
const SAND_WIND_SEASONS: Array[String] = ["spring", "summer"]
## How many sand cells under the windbreak become farmland once it stands.
const NEW_FIELD := 40

## The planting, played when the windbreak is finished: [speaker ("" = narration), line].
const PHI_LAO_SCENE := [
	["", "Sáng sớm, cả làng kéo lên đồi, người vác cuốc, người ôm cây con."],
	["chu_tu", "Đào hố sâu một gang, nén đất cho chặt. Cây phi lao chịu gió, nhưng lúc non thì phải có người giữ."],
	["ong_ba", "Ngày xưa ông Bảy cũng trồng một hàng thế này. Bão năm ấy quật đi hết, không ai trồng lại."],
	["be_na", "Cây của em đây! Em đặt tên nó là Cát."],
	["", "Ba mươi cây phi lao non đứng thành hàng trên bãi cát. Gió thổi qua, ngọn cây reo, cát không bay vào ruộng nữa."],
]


static func project(id: String) -> Dictionary:
	return PROJECTS.get(id, {})


## Whether gió cát blows on absolute day `d` (`windbreak_done`: the phi lao row stands).
static func sand_wind(d: int, windbreak_done: bool) -> bool:
	if windbreak_done:
		return false
	var season: String = GameTime.SEASONS[((d - 1) / GameTime.DAYS_PER_SEASON) % GameTime.SEASONS.size()]
	return season in SAND_WIND_SEASONS and SAND_WIND_DAYS.has((d - 1) % GameTime.DAYS_PER_SEASON + 1)
