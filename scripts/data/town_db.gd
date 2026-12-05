class_name TownDB
extends RefCounted
## Villagers of Làng Bến Sông and the town's festival calendar (data only; friendship
## state lives in Progress, the people themselves in scenes/npc/villager.gd).

const POINTS_PER_HEART := 250
const MAX_HEARTS := 10
const TALK_POINTS := 20
## Gift points by taste; birthday gifts count BIRTHDAY_FACTOR times.
const GIFT_POINTS := {"love": 80, "like": 45, "neutral": 20, "hate": -40}
const BIRTHDAY_FACTOR := 8

## house: the shop (TownArea.DOORS) they live in. schedule: [hour, place] in order; place is
## a local street / square cell, "shop" (inside their house: keepers behind the counter,
## others at the front) or "home" (in, out of sight). They walk between places.
## look: colours swapped onto the farmer sheet (hair, shirt, trousers).
## lines: by hearts reached (0, 3, 6): the day picks one.
const VILLAGERS := {
	"ong_ba": {"name": "Ông Ba", "role": "trưởng làng", "house": "ranch", "keeper": true,
		"schedule": [[8, Vector2i(23, 13)], [9, "shop"], [16, Vector2i(20, 13)], [19, "home"]],
		"look": [Color("d8d8d8"), Color("6a4a8a"), Color("3a3a3a")], "birthday": ["spring", 20],
		"love": ["pumpkin", "fish_golden"], "like": ["melon", "corn", "ginger_tea"], "hate": ["fiber", "stone"],
		"lines": {0: ["Chào cháu, người mới ở trang trại ven sông phải không? Làng mình nhỏ nhưng ấm áp lắm.",
			"Mùa nào việc nấy. Nhớ xem lịch lễ hội nhé!"],
			3: ["Cháu chăm thật đấy. Trang trại ấy lâu lắm rồi mới có người chăm.",
			"Hồi trẻ ông cũng câu cá ở khúc sông ấy. Cá tầm vàng hiếm lắm."],
			6: ["Làng có cháu vui hẳn ra. Ông coi cháu như người nhà rồi.",
			"Cảm ơn cháu đã đến các lễ hội. Làng mình cần những người như cháu."]}},
	"ba_sau": {"name": "Bà Sáu", "role": "chủ tiệm tạp hóa", "house": "general", "keeper": true,
		"schedule": [[8, Vector2i(13, 11)], [9, "shop"], [17, Vector2i(18, 17)], [19, "home"]],
		"look": [Color("9a9aa8"), Color("c84a5a"), Color("4a3a5a")], "birthday": ["summer", 6],
		"love": ["strawberry", "wild_leek"], "like": ["turnip", "potato", "egg", "bread"], "hate": ["coal", "sap"],
		"lines": {0: ["Hạt giống tươi mới về đây! Nhớ gieo đúng mùa nha con.",
			"Trời này mà trồng củ cải thì hợp lắm."],
			3: ["Con mang trứng gà tới bán cho bà hoài cũng được đó.",
			"Bà để dành mấy gói hạt tốt cho con đó."],
			6: ["Con cứ như cháu ruột của bà vậy.",
			"Mai mốt bà già rồi, tiệm này chắc phải nhờ con trông giùm."]}},
	"chu_tu": {"name": "Chú Tư", "role": "thợ rèn", "house": "blacksmith", "keeper": true,
		"schedule": [[8, Vector2i(35, 11)], [9, "shop"], [16, Vector2i(30, 17)], [18, "home"]],
		"look": [Color("2a2a2a"), Color("7a5a3a"), Color("3a3a48")], "birthday": ["fall", 9],
		"love": ["copper_ore", "coal"], "like": ["stone", "fish_rice", "bread"], "hate": ["wild_daisy", "strawberry"],
		"lines": {0: ["Rìu cùn thì mang đây, chú rèn lại cho. Có quặng đồng thì càng tốt.",
			"Lửa lò hôm nay đượm lắm."],
			3: ["Cháu đập đá trong hang hả? Cẩn thận đó.",
			"Quặng cháu mang tới tốt đấy. Chú dùng rèn được lưỡi rìu ra hồn."],
			6: ["Chú rèn cho cháu cái gì cũng được, cứ nói.",
			"Cháu là người chú tin nhất làng này."]}},
	"co_lan": {"name": "Cô Lan", "role": "chủ quán cơm", "house": "diner", "keeper": true,
		"schedule": [[9, Vector2i(27, 13)], [10, "shop"], [23, "home"]],
		"look": [Color("3a2418"), Color("e8a83a"), Color("5a3a2a")], "birthday": ["winter", 14],
		"love": ["fish_snakehead", "tomato"], "like": ["fish_carp", "fish_perch", "eggplant", "egg"],
		"hate": ["pine_cone", "copper_ore"],
		"lines": {0: ["Ghé quán cô ăn dĩa cơm cá kho cho có sức làm vườn nha.",
			"Cá lóc kho tộ là món tủ của quán đó."],
			3: ["Cà chua nhà con ngọt ghê, cô nấu canh ai cũng khen.",
			"Con làm lụng vất vả, nhớ ăn uống đầy đủ."],
			6: ["Con tới là cô vui. Mai cô nấu món mới cho con ăn thử.",
			"Quán này có phần công của con đó."]}},
	"anh_bay": {"name": "Anh Bảy", "role": "thợ mộc", "house": "carpenter", "keeper": true,
		"schedule": [[8, Vector2i(11, 22)], [9, "shop"], [17, Vector2i(22, 19)], [19, "home"]],
		"look": [Color("6a3a1a"), Color("4a7a4a"), Color("5a4a3a")], "birthday": ["spring", 8],
		"love": ["sap", "chestnut"], "like": ["wood", "pine_cone", "forest_mushroom"], "hate": ["fish_catfish", "egg"],
		"lines": {0: ["Cần gỗ hay đá cứ ghé xưởng. Hàng tốt, giá phải chăng.",
			"Gỗ thông trong rừng làm bàn ghế đẹp lắm."],
			3: ["Mấy gốc cây to ở trang trại phải có rìu đồng mới chặt nổi.",
			"Bữa nào anh dạy em cách chọn gỗ."],
			6: ["Em muốn sửa gì ở trang trại cứ gọi anh.",
			"Có em làm bạn, anh thấy làng này vui hơn."]}},
	"be_na": {"name": "Bé Na", "role": "cô bé trong làng", "house": "diner",
		"schedule": [[9, Vector2i(28, 18)], [12, Vector2i(41, 11)], [15, Vector2i(21, 17)], [18, "shop"], [21, "home"]],
		"look": [Color("2a1a10"), Color("e86a9a"), Color("3a6aaa")], "birthday": ["summer", 22],
		"love": ["wild_berry", "strawberry", "melon"], "like": ["wild_daisy", "bread", "corn"], "hate": ["stone", "coal", "fiber"],
		"lines": {0: ["Anh chị có thấy con bướm nào bay qua đây không?",
			"Đài phun nước này có cá không ta?"],
			3: ["Lần trước anh chị cho em quả mâm xôi ngon ghê!",
			"Em vẽ con gà nhà anh chị nè, đẹp không?"],
			6: ["Lớn lên em cũng muốn làm nông giống anh chị!",
			"Anh chị là bạn thân nhất của em đó."]}},
}
const VILLAGER_ORDER: Array[String] = ["ong_ba", "ba_sau", "chu_tu", "co_lan", "anh_bay", "be_na"]

const GIFT_REPLIES := {
	"love": "Ôi, đúng thứ %s thích nhất! Cảm ơn nhiều lắm!",
	"like": "Cảm ơn nha, %s thích cái này.",
	"neutral": "Cảm ơn, %s nhận nhé.",
	"hate": "Ờ... %s không thích cái này lắm.",
}

## Vietnamese festivals: the town gathers in the square during `hours` (the flags hang all
## day). Talking to the host (Ông Ba) gives `reward` once a year. `game` is the festival's
## activity (scenes/npc/festival_games.gd); `prize` is won by reaching `goal` in it.
## Weather is always fine on festival days.
const FESTIVALS := [
	{"id": "tet", "season": "spring", "day": 1, "name": "Tết Nguyên Đán", "hours": [9, 15],
		"info": "Chúc mừng năm mới! Chào mọi người để nhận lì xì, quầy bầu cua mở ở quảng trường.",
		"reward": ["banh_chung", 2], "game": "bau_cua"},
	{"id": "thanh_minh", "season": "spring", "day": 13, "name": "Tết Thanh Minh", "hours": [9, 15],
		"info": "Tiết Thanh Minh dạo xuân, ăn bánh trôi. Thi tìm bánh trôi giấu quanh làng!",
		"reward": ["banh_troi", 3], "game": "hunt", "goal": 10, "prize": ["strawberry_seed", 10]},
	{"id": "doan_ngo", "season": "summer", "day": 5, "name": "Tết Đoan Ngọ", "hours": [7, 13],
		"info": "Mồng 5 tháng 5, giết sâu bọ! Thi bắt sâu trên quảng trường.",
		"reward": ["ruou_nep", 2], "game": "bugs", "goal": 12, "prize": ["melon_seed", 5]},
	{"id": "vu_lan", "season": "summer", "day": 26, "name": "Lễ Vu Lan", "hours": [17, 23],
		"info": "Rằm tháng Bảy, mùa báo hiếu. Nhận đèn hoa đăng rồi về thả trên sông ở trang trại để tưởng nhớ ông bà.",
		"reward": ["hoa_dang", 5], "game": "hoa_dang", "goal": 5, "prize": ["banh_troi", 3]},
	{"id": "trung_thu", "season": "fall", "day": 15, "name": "Tết Trung Thu", "hours": [18, 23],
		"info": "Rằm tháng Tám rước đèn phá cỗ. Giải câu đố trên các lồng đèn quanh quảng trường!",
		"reward": ["banh_trung_thu", 2], "game": "riddles", "goal": 5, "prize_gold": 500},
	{"id": "ong_tao", "season": "winter", "day": 23, "name": "Tiễn Ông Táo", "hours": [9, 15],
		"info": "23 tháng Chạp tiễn ông Công ông Táo về trời. Mang cá chép thả ở đài phun nước.",
		"reward": ["ginger_tea", 5], "game": "carp", "goal": 3, "prize": ["fish_rice", 3]},
]

## Tết: lucky money from a villager the first time you greet them that day.
const LUCKY_MONEY := 50
const LUCKY_MONEY_PER_HEART := 25
## Bầu cua tôm cá: bet on a picture, three dice; each die showing it pays the bet.
const BAU_CUA := {"bau": "Bầu", "cua": "Cua", "tom": "Tôm", "ca": "Cá", "ga": "Gà", "nai": "Nai"}
const BAU_CUA_BET := 100
## Mid-Autumn lantern riddles: [riddle, [answers], index of the right one].
const RIDDLES := [
	["Ruột dài từ mũi đến chân, mũi mòn ruột cũng dần dần mòn theo. Là cái gì?", ["Cây bút chì", "Cây nến", "Que diêm"], 0],
	["Da cóc mà bọc bột lọc, bột lọc mà bọc hòn than. Là quả gì?", ["Quả vải", "Quả nhãn", "Quả na"], 1],
	["Cái gì càng rửa càng bẩn?", ["Cái khăn", "Xà phòng", "Nước"], 2],
	["Đi thì nằm, đứng cũng nằm, nằm cũng nằm. Là cái gì?", ["Bàn chân", "Cái võng", "Con rắn"], 0],
	["Tròn tròn nhân ngọt trong lòng, mỗi năm chỉ đến khi trăng rằm tháng Tám. Là bánh gì?",
		["Bánh chưng", "Bánh trung thu", "Bánh trôi"], 1],
]


## The festival held on absolute day `d`, or {}.
static func festival(d: int) -> Dictionary:
	var season: String = GameTime.SEASONS[((d - 1) / GameTime.DAYS_PER_SEASON) % GameTime.SEASONS.size()]
	var day_of_season := (d - 1) % GameTime.DAYS_PER_SEASON + 1
	for f: Dictionary in FESTIVALS:
		if f.season == season and f.day == day_of_season:
			return f
	return {}


## Villager whose birthday is on day `d`, or "".
static func birthday_of(d: int) -> String:
	var season: String = GameTime.SEASONS[((d - 1) / GameTime.DAYS_PER_SEASON) % GameTime.SEASONS.size()]
	var day_of_season := (d - 1) % GameTime.DAYS_PER_SEASON + 1
	for id: String in VILLAGERS:
		if VILLAGERS[id].birthday == [season, day_of_season]:
			return id
	return ""


## Where `villager`'s schedule puts them at `hour`: a local town cell, "shop" or "home".
static func goal_at(villager: String, hour: float) -> Variant:
	var goal: Variant = "home"
	for entry: Array in VILLAGERS[villager].schedule:
		if hour >= entry[0]:
			goal = entry[1]
	return goal


static func taste(villager: String, item: String) -> String:
	var v: Dictionary = VILLAGERS[villager]
	for t in ["love", "like", "hate"]:
		if item in v[t]:
			return t
	return "neutral"
