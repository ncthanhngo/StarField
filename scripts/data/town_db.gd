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

## home: cell in town (local) the villager stays near; hours: when they are out.
## look: colours swapped onto the farmer sheet (hair, shirt, trousers).
## lines: by hearts reached (0, 3, 6): the day picks one.
const VILLAGERS := {
	"ong_ba": {"name": "Ông Ba", "role": "trưởng làng", "home": Vector2i(24, 14), "hours": [8, 19],
		"look": [Color("d8d8d8"), Color("6a4a8a"), Color("3a3a3a")], "birthday": ["spring", 20],
		"love": ["pumpkin", "fish_golden"], "like": ["melon", "corn", "ginger_tea"], "hate": ["fiber", "stone"],
		"lines": {0: ["Chào cháu, người mới ở trang trại ven sông phải không? Làng mình nhỏ nhưng ấm áp lắm.",
			"Mùa nào việc nấy. Nhớ xem lịch lễ hội nhé!"],
			3: ["Cháu chăm thật đấy. Trang trại ấy lâu lắm rồi mới có người chăm.",
			"Hồi trẻ ông cũng câu cá ở khúc sông ấy. Cá tầm vàng hiếm lắm."],
			6: ["Làng có cháu vui hẳn ra. Ông coi cháu như người nhà rồi.",
			"Cảm ơn cháu đã đến các lễ hội. Làng mình cần những người như cháu."]}},
	"ba_sau": {"name": "Bà Sáu", "role": "chủ tiệm tạp hóa", "home": Vector2i(12, 12), "hours": [8, 18],
		"look": [Color("9a9aa8"), Color("c84a5a"), Color("4a3a5a")], "birthday": ["summer", 6],
		"love": ["strawberry", "wild_leek"], "like": ["turnip", "potato", "egg", "bread"], "hate": ["coal", "sap"],
		"lines": {0: ["Hạt giống tươi mới về đây! Nhớ gieo đúng mùa nha con.",
			"Trời này mà trồng củ cải thì hợp lắm."],
			3: ["Con mang trứng gà tới bán cho bà hoài cũng được đó.",
			"Bà để dành mấy gói hạt tốt cho con đó."],
			6: ["Con cứ như cháu ruột của bà vậy.",
			"Mai mốt bà già rồi, tiệm này chắc phải nhờ con trông giùm."]}},
	"chu_tu": {"name": "Chú Tư", "role": "thợ rèn", "home": Vector2i(36, 12), "hours": [8, 17],
		"look": [Color("2a2a2a"), Color("7a5a3a"), Color("3a3a48")], "birthday": ["fall", 9],
		"love": ["copper_ore", "coal"], "like": ["stone", "fish_rice", "bread"], "hate": ["wild_daisy", "strawberry"],
		"lines": {0: ["Rìu cùn thì mang đây, chú rèn lại cho. Có quặng đồng thì càng tốt.",
			"Lửa lò hôm nay đượm lắm."],
			3: ["Cháu đập đá trong hang hả? Cẩn thận đó.",
			"Quặng cháu mang tới tốt đấy. Chú dùng rèn được lưỡi rìu ra hồn."],
			6: ["Chú rèn cho cháu cái gì cũng được, cứ nói.",
			"Cháu là người chú tin nhất làng này."]}},
	"co_lan": {"name": "Cô Lan", "role": "chủ quán cơm", "home": Vector2i(40, 22), "hours": [9, 22],
		"look": [Color("3a2418"), Color("e8a83a"), Color("5a3a2a")], "birthday": ["winter", 14],
		"love": ["fish_snakehead", "tomato"], "like": ["fish_carp", "fish_perch", "eggplant", "egg"],
		"hate": ["pine_cone", "copper_ore"],
		"lines": {0: ["Ghé quán cô ăn dĩa cơm cá kho cho có sức làm vườn nha.",
			"Cá lóc kho tộ là món tủ của quán đó."],
			3: ["Cà chua nhà con ngọt ghê, cô nấu canh ai cũng khen.",
			"Con làm lụng vất vả, nhớ ăn uống đầy đủ."],
			6: ["Con tới là cô vui. Mai cô nấu món mới cho con ăn thử.",
			"Quán này có phần công của con đó."]}},
	"anh_bay": {"name": "Anh Bảy", "role": "thợ mộc", "home": Vector2i(8, 22), "hours": [8, 18],
		"look": [Color("6a3a1a"), Color("4a7a4a"), Color("5a4a3a")], "birthday": ["spring", 8],
		"love": ["sap", "chestnut"], "like": ["wood", "pine_cone", "forest_mushroom"], "hate": ["fish_catfish", "egg"],
		"lines": {0: ["Cần gỗ hay đá cứ ghé xưởng. Hàng tốt, giá phải chăng.",
			"Gỗ thông trong rừng làm bàn ghế đẹp lắm."],
			3: ["Mấy gốc cây to ở trang trại phải có rìu đồng mới chặt nổi.",
			"Bữa nào anh dạy em cách chọn gỗ."],
			6: ["Em muốn sửa gì ở trang trại cứ gọi anh.",
			"Có em làm bạn, anh thấy làng này vui hơn."]}},
	"be_na": {"name": "Bé Na", "role": "cô bé trong làng", "home": Vector2i(28, 17), "hours": [9, 18],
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

## Festivals: the town gathers in the square during `hours`; talking to the host (Ông Ba)
## gives `reward` once. Weather is always fine on festival days.
const FESTIVALS := [
	{"id": "flower", "season": "spring", "day": 13, "name": "Hội Hoa Xuân", "hours": [9, 15],
		"info": "Cả làng ra quảng trường ngắm hoa.", "reward": ["melon_seed", 5]},
	{"id": "fishing", "season": "summer", "day": 11, "name": "Lễ Hội Câu Cá", "hours": [9, 15],
		"info": "Thi xem ai câu giỏi nhất làng.", "reward": ["fish_rice", 3]},
	{"id": "harvest", "season": "fall", "day": 16, "name": "Hội Mùa Màng", "hours": [9, 15],
		"info": "Mừng một mùa bội thu.", "reward": ["pumpkin_seed", 5]},
	{"id": "lantern", "season": "winter", "day": 25, "name": "Đêm Thả Đèn", "hours": [17, 23],
		"info": "Thả đèn lồng cầu may cho năm mới.", "reward": ["ginger_tea", 10]},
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


static func taste(villager: String, item: String) -> String:
	var v: Dictionary = VILLAGERS[villager]
	for t in ["love", "like", "hate"]:
		if item in v[t]:
			return t
	return "neutral"
