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
## "of": "crop:<season>" produce of a crop of that season, "fish", "mineral" (ItemDB.MINERALS ores and gems),
## "gem" (GEMS), "rare_fish" (the rarest fish, rarity 2: the legends and their like),
## optional "after": [Progress stat, why] that must be above zero first, optional "helpers":
## [count, hearts]: so many villagers at least at that many hearts come to lend a hand.}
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
	"xuong_ghe": {"name": "Xưởng đóng ghe", "open_day": 122, "items": {"wood": 200, "copper_bar": 30, "iron_bar": 20},
		"gold": 15000, "npc": "chu_tu", "hearts": 5,
		"info": "Ông Lực muốn dựng lại xưởng đóng ghe ở bến: 200 gỗ, 30 thỏi đồng, 20 thỏi sắt và 15.000G.",
		"done": "Xưởng ghe ở bến; ba ngày sau ghe riêng của bạn hạ thủy."},
	"ran": {"name": "Rạn nhân tạo", "open_day": 141, "items": {"stone": 300, "iron_ore": 50}, "gold": 0,
		"npc": "hai", "hearts": 4, "after": ["wreck_found", "Cần tìm xác ghe cũ ở Hòn Nghê trước."],
		"info": "Hải muốn thả một rạn nhân tạo ngoài Bãi Nam: 300 đá, 50 quặng sắt và xác chiếc ghe cũ kéo về từ Hòn Nghê.",
		"done": "Rạn cấp 1 ngoài Bãi Nam: cá quý ven biển dễ cắn câu hơn. Mỗi mùa thả thêm 50 đá + 10 quặng sắt ở biển Bãi Nam thì mùa sau rạn lên một cấp."},
	"cau_tau": {"name": "Cầu tàu mới", "open_day": 173, "items": {"wood": 150, "stone": 100}, "gold": 0,
		"npc": "ong_ba", "hearts": 3, "helpers": [6, 2],
		"info": "Bão đánh sập cầu tàu cũ. Bà Thào cần 150 gỗ, 100 đá và sáu người trong làng (từ 2 tim) tới góp công.",
		"done": "Cầu tàu mới ở bến; ghe khách ghé làng, hòm bán trả thêm 10% cho hải sản."},
	"lang_ong": {"name": "Trùng tu Lăng Ông", "open_day": 229, "items": {"go_lim": 50}, "gold": 20000,
		"npc": "su_tinh", "hearts": 4,
		"kinds": [{"id": "gems", "text": "loại đá quý từ mỏ", "count": 4, "of": "gem"},
			{"id": "rare", "text": "loài cá hiếm (huyền thoại hoặc cá quý nhất)", "count": 3, "of": "rare_fish"}],
		"info": "Ông Từ Kha muốn trùng tu Lăng Ông trước Lễ Cầu Ngư: 50 gỗ lim, bốn loại đá quý, ba loài cá hiếm và 20.000G.",
		"done": "Lăng Ông trùng tu xong: một trong ba điều kiện để Ông về."},
}
## EP01 "Làng bên" (after the story): the three works asked by Làng Bãi Cạn, given at the đình
## like the village's own once its head has come (stat ep01_met); not among the seven.
const NEIGHBOUR := {
	"ran_bai_can": {"name": "Rạn cá cho Bãi Cạn", "open_day": 346, "items": {"stone": 300, "iron_ore": 40}, "gold": 0,
		"npc": "hai", "hearts": 6, "after": ["ep01_met", "Chưa có ai từ Bãi Cạn sang nhờ."],
		"info": "Hải dạy Bãi Cạn thả rạn như ở Bãi Nam: 300 đá và 40 quặng sắt.",
		"done": "Rạn của Bãi Cạn nằm ngoài mũi đá; cá con kéo về hai bờ."},
	"phi_lao_bai_can": {"name": "Hàng phi lao cho Bãi Cạn", "open_day": 346, "items": {"cay_phi_lao": 40}, "gold": 5000,
		"npc": "chu_tu", "hearts": 6, "after": ["ep01_met", "Chưa có ai từ Bãi Cạn sang nhờ."],
		"info": "Ươm 40 cây phi lao con và góp 5.000G để Bãi Cạn trồng hàng chắn cát.",
		"done": "Hàng phi lao của Bãi Cạn đứng chắn gió cát cho cả hai làng."},
	"ghe_bai_can": {"name": "Ghe chung cho Bãi Cạn", "open_day": 346, "items": {"wood": 150, "copper_bar": 20}, "gold": 10000,
		"npc": "ong_nam", "hearts": 5, "after": ["ep01_met", "Chưa có ai từ Bãi Cạn sang nhờ."],
		"info": "Ông Năm đóng cho Bãi Cạn một chiếc ghe chung: 150 gỗ, 20 thỏi đồng và 10.000G.",
		"done": "Ghe chung của Bãi Cạn ra khơi, tên ghe là Vĩnh Hy."},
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
	return PROJECTS.get(id, NEIGHBOUR.get(id, {}))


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
	if of == "gem":
		return item in GEMS
	if of == "rare_fish":
		return ItemDB.get_fish(item).get("rarity", 0) >= 2
	if of.begins_with("crop:"):
		var season := of.trim_prefix("crop:")
		for c: String in ItemDB.CROPS:
			if ItemDB.CROPS[c].produce == item and season in ItemDB.CROPS[c].seasons and c != "phi_lao":
				return true
	return false


## Ores and gems of the collection page, not the creatures' loot.
const MINERALS: Array[String] = ["copper_ore", "coal", "quartz", "iron_ore", "amethyst", "gold_ore", "tinh_kim_ore",
	"hoang_ngoc", "ngoc_thach", "lam_ngoc", "luc_bao", "hong_ngoc", "kim_cuong"]
const GEMS: Array[String] = ["hoang_ngoc", "ngoc_thach", "lam_ngoc", "luc_bao", "hong_ngoc", "kim_cuong"]


## The first day kinds can be given for `id` (its gather_day, else its open_day).
static func gather_day(id: String) -> int:
	var p := project(id)
	return p.get("gather_day", p.open_day)
