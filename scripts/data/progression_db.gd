class_name ProgressionDB
extends RefCounted
## The story told over the first two years: eight chapters, one per season. Chapter N opens
## on the first morning of season N (counted from Xuân of year 1) once chapter N - 1 is done,
## with a letter from Ông Ba; it is done when all its tasks are met. State lives in Progress
## (chapter_open, chapter_done, chapter_given). Nothing here locks daily play: only the next
## chapter waits for its season, so the last one cannot end before winter of year 2.
##
## Task: {"id", "text", and either "stat" + "goal" (Progress.stat_value) or "give": [item, count]
## (handed over at the đình)}. "on": [season index, day of season] is the earliest date the
## task can be met at all (a festival), used by the pacing test.

const FINALE_DAY := 224 # Đông 28, year 2: the last day of the eighth season

const CHAPTERS := [
	{"name": "Khai hoang", "from": "ong_ba",
		"letter": "Cháu à, mảnh đất ven sông bỏ hoang lâu quá rồi. Mùa Xuân này cháu cứ từ từ: dọn đất, gieo vụ đầu, làm quen bà con trong xóm. Đình làng đang góp công đức, góp được gói nào hay gói đó. Ông chờ tin vụ đầu của cháu.",
		"tasks": [
			{"id": "harvest_15", "text": "Thu hoạch 15 nông sản", "stat": "harvested", "goal": 15},
			{"id": "meet_8", "text": "Trò chuyện với 8 người trong xóm", "stat": "met", "goal": 8},
			{"id": "mine_5", "text": "Xuống tới tầng 5 của mỏ", "stat": "mine_depth", "goal": 5},
			{"id": "bundle_1", "text": "Góp đủ một gói ở sổ công đức", "stat": "bundles_done", "goal": 1}],
		"reward": {"gold": 500, "strawberry_seed": 10}},
	{"name": "Mùa nước", "from": "ong_nam",
		"letter": "Hè về, nước sông lên rồi cháu. Ông già này chỉ mong cháu biết mặt cá sông, cá ao, cá thác. Đêm Vu Lan nhớ ra sông thả đèn nhé, cho ông bà được vui.",
		"tasks": [
			{"id": "fish_15", "text": "Câu được 15 loài cá", "stat": "fish_kinds", "goal": 15},
			{"id": "room_1", "text": "Xong một gian ở sổ công đức", "stat": "rooms_done", "goal": 1},
			{"id": "vu_lan", "text": "Dự Lễ Vu Lan (Hạ 26)", "stat": "fest_vu_lan", "goal": 1, "on": [1, 26]},
			{"id": "crops_8", "text": "Trồng 8 loại cây", "stat": "crop_kinds", "goal": 8}],
		"reward": {"gold": 1000, "fish_rice": 5}},
	{"name": "Lửa lò rèn", "from": "chu_tu",
		"letter": "Thu rồi, lò rèn đỏ lửa cả ngày. Dưới Hang Băng có con Thuồng Luồng chặn đường thợ mỏ lâu nay. Cháu mang đồ tốt mà xuống, chú rèn cho. Người làm nông giỏi phải có đồ nghề tốt.",
		"tasks": [
			{"id": "boss_50", "text": "Hạ Thuồng Luồng Băng ở tầng 50", "stat": "kills_thuong_luong", "goal": 1},
			{"id": "iron_tool", "text": "Có một công cụ bậc sắt", "stat": "best_tool", "goal": 3},
			{"id": "skills_5", "text": "Đạt cấp 5 ở hai kỹ năng", "stat": "skills_5", "goal": 2},
			{"id": "trung_thu", "text": "Dự Tết Trung Thu (Thu 15)", "stat": "fest_trung_thu", "goal": 1, "on": [2, 15]},
			{"id": "barn_animal", "text": "Nuôi con bò hoặc dê đầu tiên (chuồng lớn ở Xưởng Mộc)", "stat": "barn_animals", "goal": 1}],
		"reward": {"gold": 1500, "iron_ore": 10}},
	{"name": "Đêm dài", "from": "ong_ba",
		"letter": "Đông về, đêm dài, ngoài đồng vắng. Đây là lúc cả làng ngồi lại với nhau. Đình mà khánh thành được trước Tết thì còn gì bằng. Hai mươi ba tháng Chạp nhớ ra làng tiễn Ông Táo nhé cháu.",
		"tasks": [
			{"id": "dinh", "text": "Trùng tu xong đình làng", "stat": "dinh_restored", "goal": 1},
			{"id": "earn_30k", "text": "Kiếm tổng cộng 30.000G từ thùng bán", "stat": "earned", "goal": 30000},
			{"id": "ong_tao", "text": "Dự Tiễn Ông Táo (Đông 23)", "stat": "fest_ong_tao", "goal": 1, "on": [3, 23]},
			{"id": "hens_4", "text": "Nuôi đủ 4 con gà", "stat": "hens", "goal": 4},
			{"id": "processed_10", "text": "Làm ra 10 món chế biến (chum mắm, vò rượu, nồi đường...)", "stat": "processed", "goal": 10}],
		"reward": {"gold": 2000, "banh_chung": 3}},
	{"name": "Chợ phiên", "from": "ba_sau",
		"letter": "Năm mới, bà mừng cho con! Năm nay làng tính mở lại phiên chợ như ngày xưa, người nơi khác cũng sẽ tìm về. Con trồng thêm nhiều thứ, quen thêm nhiều người, để làng mình đông vui.",
		"tasks": [
			{"id": "friends_6", "text": "Có 6 tim với 4 người", "stat": "friends_6", "goal": 4},
			{"id": "crops_15", "text": "Trồng 15 loại cây", "stat": "crop_kinds", "goal": 15},
			{"id": "fish_30", "text": "Câu được 30 loài cá", "stat": "fish_kinds", "goal": 30},
			{"id": "trees_3", "text": "Trồng 3 cây ăn quả (cây non ở Tạp Hóa)", "stat": "trees_planted", "goal": 3},
			{"id": "market_4", "text": "Bán ở chợ phiên 4 Chủ nhật (sạp ở quảng trường)", "stat": "market_days", "goal": 4}],
		"reward": {"gold": 3000, "cauliflower_seed": 10}},
	{"name": "Vườn trái", "from": "co_lan",
		"letter": "Hè này nóng lắm con ơi. Nghe đồn dưới Hang Lửa có con Hỏa Xà phun lửa, thợ mỏ chẳng ai dám xuống. Con giỏi nghề nào thì theo nghề đó tới nơi tới chốn nghe con.",
		"tasks": [
			{"id": "boss_75", "text": "Hạ Hỏa Xà ở tầng 75", "stat": "kills_hoa_xa", "goal": 1},
			{"id": "master", "text": "Đạt cấp 10 ở một kỹ năng", "stat": "skill_max", "goal": 1},
			{"id": "earn_100k", "text": "Kiếm tổng cộng 100.000G từ thùng bán", "stat": "earned", "goal": 100000},
			{"id": "first_fruit", "text": "Hái lứa quả đầu tiên", "stat": "fruit", "goal": 1},
			{"id": "hives_2", "text": "Đặt 2 tổ ong", "stat": "hives_placed", "goal": 2},
			{"id": "artifacts_15", "text": "Góp 15 cổ vật cho Nhà truyền thống", "stat": "artifacts", "goal": 15}],
		"reward": {"gold": 5000, "ruou_nep": 5}},
	{"name": "Đường lên chùa", "from": "anh_bay",
		"letter": "Mùa Thu khô ráo, làm đường là vừa. Con đường mòn lên ngôi chùa trên núi sạt lở từ trận lũ năm nào. Anh tính sửa lại, nhưng cần nhiều gỗ đá lắm. Em góp với anh ở đình nhé!",
		"tasks": [
			{"id": "give_wood", "text": "Góp 200 gỗ ở đình", "give": ["wood", 200]},
			{"id": "give_stone", "text": "Góp 150 đá ở đình", "give": ["stone", 150]},
			{"id": "give_tinh_kim", "text": "Góp 20 quặng tinh kim ở đình", "give": ["tinh_kim_ore", 20]},
			{"id": "friends_8", "text": "Có 8 tim với 3 người", "stat": "friends_8", "goal": 3},
			{"id": "fish_38", "text": "Câu được 38 loài cá", "stat": "fish_kinds", "goal": 38},
			{"id": "aged_best", "text": "Ủ một món hảo hạng trong hầm", "stat": "aged_best", "goal": 1}],
		"reward": {"gold": 8000, "moc_nhi": 10}},
	{"name": "Hội làng lớn", "from": "ong_ba",
		"letter": "Cháu à, cuối năm nay làng mở hội lớn, mời cả các cụ làng bên. Ông muốn bày một mâm sản vật đủ bốn mùa của trang trại ven sông. Dưới đáy mỏ còn con Hồ Tinh, trừ được nó thì hội càng vui.",
		"tasks": [
			{"id": "boss_100", "text": "Hạ Hồ Tinh Chín Đuôi ở tầng 100", "stat": "kills_ho_tinh", "goal": 1},
			{"id": "friends_10", "text": "Có 10 tim với 5 người", "stat": "friends_10", "goal": 5},
			{"id": "tray_spring", "text": "Mâm sản vật: góp 1 súp lơ (Xuân)", "give": ["cauliflower", 1]},
			{"id": "tray_summer", "text": "Mâm sản vật: góp 1 dưa hấu (Hạ)", "give": ["melon", 1]},
			{"id": "tray_fall", "text": "Mâm sản vật: góp 1 bí đỏ (Thu)", "give": ["pumpkin", 1]},
			{"id": "tray_winter", "text": "Mâm sản vật: góp 1 hoa mai (Đông)", "give": ["hoa_mai", 1]}],
		"reward": {"gold": 10000, "banh_chung": 5}},
]

## Goals open whatever the chapter: what to do while the next chapter waits for its season.
const SIDE_GOALS: Array[String] = [
	"Góp đồ vào sổ công đức ở đình",
	"Xuống sâu hơn trong mỏ, hạ các trùm",
	"Câu đủ các loài cá trong Bộ sưu tập",
	"Kết thân với dân làng",
	"Nâng cấp công cụ ở Lò Rèn",
	"Đưa các kỹ năng lên cấp 10",
	"Tìm cổ vật: cuốc ô đất xáo, câu cá, mở rương ở mỏ",
]

## The year-end vote for the village's model farm (Bình bầu nông hộ tiêu biểu): on the last
## day of Winter from year AWARD_FROM_YEAR, every year until the farm gets all four rice ears.
## Each part scores points × min(Progress.stat_value(stat) / goal, 1); the total (out of 100)
## picks the ears by AWARD_EARS (lowest score for 1, 2, 3, 4 ears).
const AWARD_FROM_YEAR := 2
const AWARD_PARTS := [
	{"name": "Tiền làm ra", "stat": "earned", "goal": 300000, "points": 20},
	{"name": "Tay nghề", "stat": "skill_levels", "goal": 40, "points": 20},
	{"name": "Bà con thân thiết (8 tim)", "stat": "friends_8", "goal": 6, "points": 15},
	{"name": "Bộ sưu tập (cá, cổ vật)", "stat": "collection", "goal": 60, "points": 15},
	{"name": "Nhà cửa, chuồng trại", "stat": "buildings", "goal": 5, "points": 10},
	{"name": "Câu chuyện", "stat": "chapters_done", "goal": 8, "points": 20},
]
const AWARD_EARS: Array[int] = [0, 45, 65, 85]
const AWARD_NAMES: Array[String] = ["", "Giấy khen một bông lúa", "Giấy khen hai bông lúa", "Giấy khen ba bông lúa",
	"Bằng khen bốn bông lúa: Nông hộ tiêu biểu"]
## Played on coming into town on the day of the vote ("%s": the certificate's name).
const AWARD_LINES := [["", "Sân đình chật kín người. Ông Ba đứng trên bậc thềm, tay cầm tờ giấy đỏ."],
	["ong_ba", "Năm nay làng bình bầu nông hộ tiêu biểu. Bà con đã bỏ phiếu xong rồi."],
	["ong_ba", "Trang trại ven sông được: %s!"], ["", "Cả làng vỗ tay. Giấy khen sẽ được treo trong nhà bạn."]]
const AWARD_MORE := ["ong_ba", "Năm sau cố thêm, làng chờ bông lúa thứ tư của cháu đấy."]

## The story's ending: the first morning of year 3 (Tết), the village comes to the farm.
const ENDING_DAY := 2 * 4 * 28 + 1
const ENDING_LINES := [["", "Sáng mùng Một Tết. Ngoài ngõ có tiếng pháo, tiếng cười."],
	["ong_ba", "Cháu ơi, cả làng tới xông đất đây!"],
	["", "Ông Ba, Bà Sáu, Chú Tư, Cô Lan, Ông Năm… ai cũng mang theo chút quà Tết."],
	["ba_sau", "Bánh chưng bà gói, con nếm thử coi có vừa không."],
	["ong_nam", "Hai năm rồi đó cháu. Bờ sông bên này giờ xanh mướt."],
	["ong_ba", "Hồi cháu mới về, ông lo lắm. Mảnh đất bỏ hoang, cỏ mọc ngang người."],
	["ong_ba", "Giờ thì cả làng nhìn vào trang trại của cháu mà làm theo."],
	["", "Mọi người ngồi quanh mâm cơm ngày Tết, tới tận chiều."],
	["", "Câu chuyện hai năm bên sông đã trọn. Trang trại vẫn ở đây, mùa vẫn sẽ tới."]]


## Which award `score` (0..100) earns: 1..4 rice ears.
static func ears_for(score: int) -> int:
	var ears := 1
	for i in AWARD_EARS.size():
		if score >= AWARD_EARS[i]:
			ears = i + 1
	return ears


static func count() -> int:
	return CHAPTERS.size()


## Chapter `n` (1-based).
static func chapter(n: int) -> Dictionary:
	return CHAPTERS[n - 1] if n >= 1 and n <= CHAPTERS.size() else {}


## The first day chapter `n` may open: the first day of season n - 1 (0 = Xuân, year 1).
static func season_start(n: int) -> int:
	return (n - 1) * GameTime.DAYS_PER_SEASON + 1


## "Hạ 1, năm 1" for an absolute day.
static func date_of(day: int) -> String:
	var per_year := GameTime.DAYS_PER_SEASON * GameTime.SEASONS.size()
	var season: String = GameTime.SEASONS[((day - 1) / GameTime.DAYS_PER_SEASON) % GameTime.SEASONS.size()]
	return "%s %d, năm %d" % [GameTime.SEASON_NAMES[season], (day - 1) % GameTime.DAYS_PER_SEASON + 1,
		(day - 1) / per_year + 1]


## Earliest day each chapter can open and be done if every task were met at once, honouring
## the season gates and festival dates: [[open, done], ...] (index 0 = chapter 1). A lower
## bound: a chapter whose tasks were met before it opened lets the next one open that same morning.
static func earliest_days() -> Array:
	var out: Array = []
	var prev_done := 0
	for n in range(1, CHAPTERS.size() + 1):
		var open := maxi(season_start(n), prev_done)
		var done := open
		for t: Dictionary in CHAPTERS[n - 1].tasks:
			if t.has("on"):
				var date: int = t.on[0] * GameTime.DAYS_PER_SEASON + t.on[1]
				done = maxi(done, date)
		out.append([open, done])
		prev_done = done
	return out
