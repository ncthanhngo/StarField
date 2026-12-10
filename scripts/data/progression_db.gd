class_name ProgressionDB
extends RefCounted
## The story told over the first two years: eight chapters, one per season. Chapter N opens
## on the first morning of season N (counted from Xuân of year 1) once chapter N - 1 is done,
## with a letter (Bà Thào, trưởng thôn, writes most of them); it is done when all its tasks are met. State lives in Progress
## (chapter_open, chapter_done, chapter_given). Nothing here locks daily play: only the next
## chapter waits for its season, so the last one cannot end before winter of year 2.
##
## Task: {"id", "text", and either "stat" + "goal" (Progress.stat_value) or "give": [item, count]
## (handed over at the đình, or to villager "to" when talking to them), "reward": its own gift,
## given once when the task is met ("tool": n raises the pickaxe to tier n, gold if it already is)}.
## "on": [season index, day of season] is the earliest date the task can be met at all (a
## festival), used by the pacing test. "mq": the main-quest id of the story document. "side":
## runs alongside (story: "không chặn mạch chính"): rewarded when met, but the chapter can end
## without it and it stays on the quest page until done.

const FINALE_DAY := 224 # Đông 28, year 2: the last day of the eighth season

const CHAPTERS := [
	{"name": "Về Làng", "from": "ong_ba",
		"letter": "Cháu à, bà là Thào, trưởng thôn Làng Gành. Mảnh đất trên đồi là đất nhà ông Bảy, bỏ hoang hai năm rồi. Xã giao cháu khoán ba năm theo chương trình \"Về Làng\": cháu làm được thì làng mừng, đất cũng mừng. Mùa Xuân này cứ từ từ: dọn đất, gieo vụ đầu, đi chào bà con, ra bãi đá thả câu. Ông Lực dọn xong đá lở ở cửa Mỏ Gành rồi, xuống thì đừng ham sâu. Gió cát năm nào cũng thổi vào ruộng, Ông Lực đang tính trồng lại hàng phi lao.",
		"tasks": [
			{"id": "harvest_15", "mq": "MQ01", "text": "Đất nhà ông Bảy: thu hoạch 15 nông sản", "stat": "harvested", "goal": 15, "reward": {"gold": 100, "potato_seed": 5}},
			{"id": "meet_6", "mq": "MQ02", "text": "Chào làng: trò chuyện với 6 người", "stat": "met", "goal": 6, "reward": {"gold": 150}},
			{"id": "fish_3", "mq": "MQ03", "text": "Mẻ cá đầu tiên: câu được 3 loài cá", "stat": "fish_kinds", "goal": 3, "reward": {"fish_rice": 3}},
			{"id": "bats_4", "mq": "MQ05", "text": "Hang ma: theo Bé Na vào hang dơi (từ Xuân 8), soi đèn đếm dơi", "stat": "bats_counted", "goal": 4, "reward": {"gold": 100, "torch": 5}},
			{"id": "phi_lao", "mq": "MQ06", "side": true, "text": "Gió cát: ươm 30 cây phi lao, góp 2.000G, trồng hàng phi lao trên bãi cát (Ông Lực 2 tim)", "stat": "project_phi_lao", "goal": 1, "on": [0, 15], "reward": {"gold": 300}},
			{"id": "memory_1", "mq": "MQ07", "side": true, "text": "Chữ B.T.: tìm chiếc mũ cũ ở rương tầng 10 của mỏ, đưa Ông Lực xem", "stat": "memory_helmet", "goal": 1, "reward": {"gold": 150, "coal": 5, "copper_ore": 10}}],
		"reward": {"gold": 500, "strawberry_seed": 10}},
	{"name": "Biển và hang", "from": "ba_sau",
		"letter": "Hè về rồi cháu! Đường ra Bãi Nam (qua bến ghe, đi về phía Đông) với cửa lạch (sau Bãi Đá) bà con dọn xong, cá biển cá lạch nhiều loài lắm. Ngày xưa sáng nào bến cũng họp chợ cá, giờ vắng hoe. Cô muốn họp lại: cháu góp ở đình ba loại nông sản mỗi mùa Xuân, Hạ, Thu với sáu loài cá, cô gom thêm tiền dựng sạp. Cậu Hải bảo Hạ 8 lên hang dơi nhà cháu xem đàn dơi. Hạ 16 là Lễ Cầu Ngư, nhớ ra đình dâng cá cúng Ông.",
		"tasks": [
			{"id": "cho_ca", "mq": "MQ08", "text": "Chợ cá sáng: góp ở đình 3 loại nông sản mỗi mùa Xuân/Hạ/Thu, 6 loài cá, 5.000G (Cô Mai 3 tim)", "stat": "project_cho_ca", "goal": 1, "on": [2, 5], "reward": {"gold": 800}},
			{"id": "bats_1", "mq": "MQ09", "text": "Người đếm dơi: cùng Hải khảo sát hang (từ Hạ 8), treo hộp dơi, trồng 3 cây ăn quả; đàn dơi lên cấp 1", "stat": "bat_level", "goal": 1, "on": [1, 15], "reward": {"gold": 300, "phan_doi": 5}},
			{"id": "call_2", "mq": "MQ10", "text": "Câu hỏi của mẹ: nghe máy buổi tối từ Hạ 12", "stat": "memory_bat_cave_call", "goal": 1, "on": [1, 12], "reward": {"gold": 100}},
			{"id": "cau_ngu", "mq": "MQ11", "text": "Mười hai năm: Lễ Cầu Ngư (Hạ 16), dâng một con cá ở đình, nghe Ông Từ Kha kể", "stat": "cau_ngu_offered", "goal": 1, "on": [1, 16], "reward": {"banh_chung": 1}},
			{"id": "fish_15", "side": true, "text": "Câu được 15 loài cá (Bãi Nam, cửa lạch)", "stat": "fish_kinds", "goal": 15, "reward": {"fish_rice": 3}}],
		"reward": {"gold": 1000, "fish_rice": 5}},
	{"name": "Tấm ảnh", "from": "co_hanh",
		"letter": "Bạn ơi, huyện gửi giấy rồi: điểm trường ít học trò quá, có thể sáp nhập. Mình muốn làm lại lớp cho tử tế: bàn ghế mới, một góc khoáng vật để các em học. Bạn góp giúp mình ở đình nhé. À, Ông Lực dặn: mưa Thu dột lắm, gác nhà ông Bảy để lâu rồi, có gì hỏng thì sang mượn thang.",
		"tasks": [
			{"id": "diem_truong", "mq": "MQ12", "side": true, "text": "Điểm trường: góp ở đình 50 gỗ, 3 bộ bàn ghế, 8 loại khoáng vật (Cô Hạnh 3 tim)", "stat": "project_diem_truong", "goal": 1, "reward": {"gold": 600}},
			{"id": "notebook_1", "mq": "MQ13", "side": true, "text": "Sổ tay thợ mỏ: tìm rương ở tầng 40, đưa Ông Lực xem", "stat": "memory_notebook_1", "goal": 1, "reward": {"gold": 300}},
			{"id": "photo", "mq": "MQ14", "text": "Tấm ảnh trên gác: từ Thu 12, lên gác nhà chữa dột (thang Ông Lực gửi)", "stat": "memory_photo", "goal": 1, "on": [2, 12], "reward": {"gold": 200}},
			{"id": "luc_story", "mq": "MQ15", "text": "Ba mươi năm im lặng: tối (từ 18:00) mang tấm ảnh tới gặp Ông Lực (Ông Lực 4 tim)", "stat": "luc_story", "goal": 1, "on": [2, 12], "reward": {"gold": 400}},
			{"id": "trung_thu", "side": true, "text": "Dự Tết Trung Thu (Thu 15)", "stat": "fest_trung_thu", "goal": 1, "on": [2, 15], "reward": {"banh_chung": 2}}],
		"reward": {"gold": 1500, "iron_ore": 10}},
	{"name": "Mùa gió", "from": "chu_tu",
		"letter": "Gió mùa về, biển động, ghe nằm bến. Mùa này thợ mỏ xưa xuống lò. Cháu xuống tới tầng 60, mang cho ông 15 quặng sắt, ông rèn lại cái cuốc cho. Ông Từ Kha nhắn: sau Đông 20, trời không mưa thì lên Lăng Ông, ban ngày. Tất niên thì Bà Thào lo. Lực.",
		"tasks": [
			{"id": "mine_60", "mq": "MQ16", "text": "Mùa xuống mỏ: xuống tới tầng 60", "stat": "mine_depth", "goal": 60, "reward": {"coal": 10}},
			{"id": "give_iron", "mq": "MQ16", "text": "Mang 15 quặng sắt cho Ông Lực (nói chuyện với ông)", "give": ["iron_ore", 15], "to": "chu_tu", "reward": {"tool": 2, "gold": 300}},
			{"id": "ca_ong", "mq": "MQ17", "text": "Bộ xương trong lăng: từ Đông 20, lên Lăng Ông lúc 10:00–16:00, trời không mưa", "stat": "ca_ong_seen", "goal": 1, "on": [3, 20], "reward": {"gold": 300}},
			{"id": "ong_tao", "side": true, "text": "Dự Tiễn Ông Táo (Đông 23)", "stat": "fest_ong_tao", "goal": 1, "on": [3, 23], "reward": {"banh_chung": 2}},
			{"id": "tat_nien", "mq": "MQ18", "text": "Tất niên đầu tiên: tối Đông 28, ăn tất niên ở một nhà trong làng (đi ngủ là tới bữa)", "stat": "tat_nien", "goal": 1, "on": [3, 28], "reward": {"gold": 500}}],
		"reward": {"gold": 2000, "banh_chung": 3}},
	{"name": "Chợ phiên", "from": "ba_sau",
		"letter": "Năm mới cô mừng cho cháu! Năm nay làng tính mở lại phiên chợ như ngày xưa, ghe khách với người làng bên cũng sẽ tìm về. Thằng con cô bên Hàn gọi về hỏi làng có gì mới, cô kể chuyện cháu đấy. Cháu trồng thêm nhiều thứ, quen thêm nhiều người, cho làng mình đông vui lại.",
		"tasks": [
			{"id": "friends_6", "text": "Có 6 tim với 4 người", "stat": "friends_6", "goal": 4, "reward": {"gold": 600}},
			{"id": "crops_15", "text": "Trồng 15 loại cây", "stat": "crop_kinds", "goal": 15, "reward": {"pumpkin_seed": 5}},
			{"id": "fish_30", "text": "Câu được 30 loài cá", "stat": "fish_kinds", "goal": 30, "reward": {"fish_rice": 5}},
			{"id": "trees_3", "text": "Trồng 3 cây ăn quả (cây non ở tạp hóa Cô Mai)", "stat": "trees_planted", "goal": 3, "reward": {"gold": 400}},
			{"id": "market_4", "text": "Bán ở chợ phiên 4 Chủ nhật (sạp ở quảng trường)", "stat": "market_days", "goal": 4, "reward": {"gold": 500}}],
		"reward": {"gold": 3000, "cauliflower_seed": 10}},
	{"name": "Biển cạn", "from": "co_lan",
		"letter": "Hè này nóng quá em ơi, cá bỏ đi xa hết, ghe ra khơi về không. Quán anh vắng tới mức anh nói chuyện với nồi lẩu. Đùa thôi. Giờ cả làng trông vào vườn trái với nông sản nhà em đấy. Nghe đồn dưới Hang Lửa còn con Hỏa Xà, thợ mỏ chẳng ai dám xuống. Em giỏi nghề nào thì theo nghề đó tới nơi tới chốn nhé.",
		"tasks": [
			{"id": "boss_75", "text": "Hạ Hỏa Xà ở tầng 75", "stat": "kills_hoa_xa", "goal": 1, "reward": {"gold_ore": 10}},
			{"id": "master", "text": "Đạt cấp 10 ở một kỹ năng", "stat": "skill_max", "goal": 1, "reward": {"gold": 1000}},
			{"id": "earn_100k", "text": "Kiếm tổng cộng 100.000G từ thùng bán", "stat": "earned", "goal": 100000, "reward": {"gold": 1000}},
			{"id": "first_fruit", "text": "Hái lứa quả đầu tiên", "stat": "fruit", "goal": 1, "reward": {"gold": 500}},
			{"id": "hives_2", "text": "Đặt 2 tổ ong", "stat": "hives_placed", "goal": 2, "reward": {"gold": 500}},
			{"id": "artifacts_15", "text": "Góp 15 cổ vật cho Nhà truyền thống", "stat": "artifacts", "goal": 15, "reward": {"gold": 800}}],
		"reward": {"gold": 5000, "ruou_nep": 5}},
	{"name": "Đường lên Lăng Ông", "from": "anh_bay",
		"letter": "Anh chị ơi, Thu khô ráo, làm đường là vừa! Đường mòn lên Lăng Ông trên mỏm núi, chỗ ông Từ Kha hay ngồi nhìn ra biển, sạt từ trận lũ năm nào. Em đo đạc rồi, tính kè đá cho chắc, làm đúng kỹ thuật hẳn hoi. Có điều cần nhiều gỗ đá lắm, anh chị góp với em ở đình nhé!",
		"tasks": [
			{"id": "give_wood", "text": "Góp 200 gỗ ở đình", "give": ["wood", 200], "reward": {"gold": 600}},
			{"id": "give_stone", "text": "Góp 150 đá ở đình", "give": ["stone", 150], "reward": {"gold": 600}},
			{"id": "give_tinh_kim", "text": "Góp 20 quặng tinh kim ở đình", "give": ["tinh_kim_ore", 20], "reward": {"gold": 1200}},
			{"id": "friends_8", "text": "Có 8 tim với 3 người", "stat": "friends_8", "goal": 3, "reward": {"ruou_nep": 2}},
			{"id": "fish_38", "text": "Câu được 38 loài cá", "stat": "fish_kinds", "goal": 38, "reward": {"fish_rice": 5}},
			{"id": "aged_best", "text": "Ủ một món hảo hạng trong hầm", "stat": "aged_best", "goal": 1, "reward": {"gold": 1000}}],
		"reward": {"gold": 8000, "moc_nhi": 10}},
	{"name": "Hội làng lớn", "from": "ong_ba",
		"letter": "Cháu à, cuối năm nay Làng Gành mở hội lớn, mời cả các cụ làng bên. Bà muốn bày một mâm sản vật đủ bốn mùa của đất nhà ông Bảy, cho người ta thấy đất ấy sống lại rồi. Dưới đáy mỏ còn con Hồ Tinh, trừ được nó thì hội càng vui.",
		"tasks": [
			{"id": "boss_100", "text": "Hạ Hồ Tinh Chín Đuôi ở tầng 100", "stat": "kills_ho_tinh", "goal": 1, "reward": {"gold": 2000}},
			{"id": "friends_10", "text": "Có 10 tim với 5 người", "stat": "friends_10", "goal": 5, "reward": {"gold": 1500}},
			{"id": "tray_spring", "text": "Mâm sản vật: góp 1 súp lơ (Xuân)", "give": ["cauliflower", 1], "reward": {"gold": 500}},
			{"id": "tray_summer", "text": "Mâm sản vật: góp 1 dưa hấu (Hạ)", "give": ["melon", 1], "reward": {"gold": 500}},
			{"id": "tray_fall", "text": "Mâm sản vật: góp 1 bí đỏ (Thu)", "give": ["pumpkin", 1], "reward": {"gold": 500}},
			{"id": "tray_winter", "text": "Mâm sản vật: góp 1 hoa mai (Đông)", "give": ["hoa_mai", 1], "reward": {"gold": 500}}],
		"reward": {"gold": 10000, "banh_chung": 5}},
]

## Goals open whatever the chapter: what to do while the next chapter waits for its season.
const SIDE_GOALS: Array[String] = [
	"Góp đồ vào sổ công đức ở đình",
	"Xuống sâu hơn trong mỏ, hạ các trùm",
	"Câu đủ các loài cá trong Bộ sưu tập",
	"Kết thân với bà con Làng Gành",
	"Nâng cấp công cụ ở lò rèn Ông Lực",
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
const AWARD_LINES := [["", "Sân đình chật kín người. Bà Thào đứng trên bậc thềm, tay cầm tờ giấy đỏ."],
	["ong_ba", "Năm nay Làng Gành bình bầu nông hộ tiêu biểu. Bà con đã bỏ phiếu xong rồi."],
	["ong_ba", "Nông trại trên đồi được: %s!"], ["", "Cả làng vỗ tay. Giấy khen sẽ được treo trong nhà bạn."]]
const AWARD_MORE := ["ong_ba", "Năm sau cố thêm, làng chờ bông lúa thứ tư của cháu đấy."]

## The story's ending: the first morning of year 3 (Tết), the village comes to the farm.
const ENDING_DAY := 2 * 4 * 28 + 1
const ENDING_LINES := [["", "Sáng mùng Một Tết. Ngoài ngõ có tiếng pháo, tiếng cười."],
	["ong_ba", "Cháu ơi, cả làng tới xông đất đây!"],
	["", "Bà Thào, Cô Mai, Ông Lực, Tùng, Ông Năm… ai cũng mang theo chút quà Tết."],
	["ba_sau", "Bánh tét cô gói, cháu nếm thử coi có vừa không."],
	["ong_nam", "Hai năm rồi đó cháu. Đồi nhà ông Bảy giờ xanh mướt, cát không bay vào nữa."],
	["ong_ba", "Hồi cháu mới về, bà lo lắm. Đất bỏ hoang, cỏ mọc ngang người, gió cát thổi tối ngày."],
	["ong_ba", "Giờ thì cả làng nhìn vào nông trại của cháu mà làm theo."],
	["", "Mọi người ngồi quanh mâm cơm ngày Tết, nghe sóng vỗ dưới gành tới tận chiều."],
	["", "Hai năm ở Làng Gành đã trọn. Nông trại vẫn ở đây, mùa vẫn sẽ tới."]]


## Which award `score` (0..100) earns: 1..4 rice ears.
static func ears_for(score: int) -> int:
	var ears := 1
	for i in AWARD_EARS.size():
		if score >= AWARD_EARS[i]:
			ears = i + 1
	return ears


static func count() -> int:
	return CHAPTERS.size()


## The tasks chapter `n` needs done to end (its side tasks left out).
static func main_tasks(n: int) -> Array:
	return chapter(n).get("tasks", []).filter(func(t: Dictionary) -> bool: return not t.get("side", false))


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
			if t.has("on") and not t.get("side", false):
				var date: int = t.on[0] * GameTime.DAYS_PER_SEASON + t.on[1]
				done = maxi(done, date)
		out.append([open, done])
		prev_done = done
	return out
