class_name ProjectDB
extends RefCounted
## The village's shared works (công trình chung, story section 6.1): each needs items, gold and
## the help of one villager at a least number of hearts. Progress.projects records the day each
## was finished; Windbreak shows the first on the map, the others are given at the đình.
## Year 1 has the first three (story 6.1); the rest come with years 2 and 3.

## id -> {"name", "open_day": absolute day it can be finished from, "items": {id: count}, "gold",
## "npc": villager whose help it needs, "hearts", "info", "done": what finishing it brings,
## optional "kinds": [{"id", "text", "count", "of"}]: so many different things of a sort, given
## one of each at the đình as they come (Progress.project_kinds) from "gather_day" on.
## "of": "crop:<season>" produce of a crop of that season, "fish", "mineral" (ItemDB.MINERALS ores and gems).}
const PROJECTS := {
	"phi_lao": {"name": "Hàng phi lao chắn cát", "open_day": 10, "items": {"cay_phi_lao": 30}, "gold": 2000,
		"npc": "chu_tu", "hearts": 2,
		"info": "Ươm 30 cây phi lao con từ hạt Ông Lực gửi, góp 2.000G, rồi cùng bà con trồng một hàng phi lao trên bãi cát chắn gió.",
		"done": "Hết gió cát; dải cát dưới hàng phi lao thành đất trồng được."},
	"cho_ca": {"name": "Chợ cá sáng", "open_day": 29, "gather_day": 20, "items": {}, "gold": 5000,
		"npc": "ba_sau", "hearts": 3,
		"kinds": [{"id": "spring", "text": "loại nông sản mùa Xuân", "count": 3, "of": "crop:spring"},
			{"id": "summer", "text": "loại nông sản mùa Hạ", "count": 3, "of": "crop:summer"},
			{"id": "fall", "text": "loại nông sản mùa Thu", "count": 3, "of": "crop:fall"},
			{"id": "fish", "text": "loài cá", "count": 6, "of": "fish"}],
		"info": "Cô Mai muốn họp lại chợ cá sáng ngoài bến: góp ở đình mỗi mùa ba loại nông sản (Xuân, Hạ, Thu), sáu loài cá và 5.000G.",
		"done": "Chợ phiên Chủ nhật họp lại ở quảng trường; Ông Lực bán đèn đất cấp 2 (xuống được mỏ từ tầng 41)."},
	"diem_truong": {"name": "Điểm trường", "open_day": 57, "items": {"wood": 50, "bo_ban_ghe": 3}, "gold": 0,
		"npc": "co_hanh", "hearts": 3,
		"kinds": [{"id": "minerals", "text": "loại khoáng vật từ mỏ", "count": 8, "of": "mineral"}],
		"info": "Huyện tính sáp nhập điểm trường. Cô Hạnh cần 50 gỗ, 3 bộ bàn ghế (phụ kiện bán ở lò rèn Ông Lực) và tám loại khoáng vật cho góc học tập.",
		"done": "Điểm trường còn lại; tủ trưng bày khoáng vật và cá mở ở lớp học."},
}
## The village's seven works over the three years (story 6.1, TR4 "Bảy công trình").
const TOTAL := 7

## The display case at the school (after diem_truong): how much of the collection (fish kinds
## caught + minerals found) it shows, and what each share brings once: [share, reward].
const SHOWCASE_STEPS := [[0.25, {"gold": 500}], [0.5, {"gold": 1500}], [0.8, {"gold": 4000, "tim_da": 1}]]

## Bàn ghế for the school, sold at the forge while the school needs them.
const DESK_PRICE := 300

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


## Whether `item` is of the sort `of` (a "kinds" entry).
static func takes(of: String, item: String) -> bool:
	if of == "fish":
		return ItemDB.get_type(item) == ItemDB.TYPE_FISH
	if of == "mineral":
		return item in MINERALS
	if of.begins_with("crop:"):
		var season := of.trim_prefix("crop:")
		for c: String in ItemDB.CROPS:
			if ItemDB.CROPS[c].produce == item and season in ItemDB.CROPS[c].seasons and c != "phi_lao":
				return true
	return false


## Ores and gems of the collection page, not the creatures' loot.
const MINERALS: Array[String] = ["copper_ore", "coal", "quartz", "iron_ore", "amethyst", "gold_ore", "tinh_kim_ore",
	"hoang_ngoc", "ngoc_thach", "lam_ngoc", "luc_bao", "hong_ngoc", "kim_cuong"]


## The first day kinds can be given for `id` (its gather_day, else its open_day).
static func gather_day(id: String) -> int:
	var p := project(id)
	return p.get("gather_day", p.open_day)
