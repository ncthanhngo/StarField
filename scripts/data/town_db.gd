class_name TownDB
extends RefCounted
## Villagers of Xóm Trăng Non and the town's festival calendar (data only; friendship
## state lives in Progress, the people themselves in scenes/npc/villager.gd).

const POINTS_PER_HEART := 250
const MAX_HEARTS := 10
const TALK_POINTS := 20
## Gift points by taste; birthday gifts count BIRTHDAY_FACTOR times.
const GIFT_POINTS := {"love": 80, "like": 45, "neutral": 20, "hate": -40}
const BIRTHDAY_FACTOR := 8
## Gifts per villager per week (days 1–7, 8–14 ... of a season); a birthday gift is extra.
const GIFTS_PER_WEEK := 2

## house: the shop (TownArea.DOORS) they live or work in; home: their own house
## (TownArea.BUILDINGS), if any. schedule: [hour, place] in order; place is
## a local street / square cell, "shop" (inside their house: keepers behind the counter,
## others at the front), "home" (in, out of sight) or a TownArea.BUILDINGS id such as
## "school" (in there). They walk between places.
## look: colours swapped onto the farmer sheet (hair, shirt, trousers).
## lines: by hearts reached (0, 3, 6): the day picks one.
const VILLAGERS := {
	"ong_ba": {"name": "Ông Ba", "role": "trưởng làng", "house": "ranch", "keeper": true,
		"schedule": [[8, Vector2i(23, 13)], [9, "shop"], [16, Vector2i(20, 13)], [19, "home"]],
		"look": [Color("d8d8d8"), Color("6a4a8a"), Color("3a3a3a")], "birthday": ["spring", 20],
		"love": ["pumpkin", "fish_golden"], "like": ["melon", "corn", "ginger_tea", "sweet_potato"], "hate": ["fiber", "stone"],
		"lines": {0: ["Chào cháu, người mới ở trang trại ven sông phải không? Làng mình nhỏ nhưng ấm áp lắm.",
			"Mùa nào việc nấy. Nhớ xem lịch lễ hội nhé!"],
			3: ["Cháu chăm thật đấy. Trang trại ấy lâu lắm rồi mới có người chăm.",
			"Hồi trẻ ông cũng câu cá ở khúc sông ấy. Cá tầm vàng hiếm lắm."],
			6: ["Làng có cháu vui hẳn ra. Ông coi cháu như người nhà rồi.",
			"Cảm ơn cháu đã đến các lễ hội. Làng mình cần những người như cháu."]}},
	"ba_sau": {"name": "Bà Sáu", "role": "chủ tiệm tạp hóa", "house": "general", "keeper": true,
		"schedule": [[8, Vector2i(13, 11)], [9, "shop"], [17, Vector2i(18, 17)], [19, "home"]],
		"look": [Color("9a9aa8"), Color("c84a5a"), Color("4a3a5a")], "birthday": ["summer", 6],
		"love": ["strawberry", "wild_leek"], "like": ["turnip", "potato", "egg", "bread", "garlic", "bok_choy"], "hate": ["coal", "sap"],
		"lines": {0: ["Hạt giống tươi mới về đây! Nhớ gieo đúng mùa nha con.",
			"Trời này mà trồng củ cải thì hợp lắm."],
			3: ["Con mang trứng gà tới bán cho bà hoài cũng được đó.",
			"Bà để dành mấy gói hạt tốt cho con đó."],
			6: ["Con cứ như cháu ruột của bà vậy.",
			"Mai mốt bà già rồi, tiệm này chắc phải nhờ con trông giùm."]}},
	"chu_tu": {"name": "Chú Tư", "role": "thợ rèn", "house": "blacksmith", "keeper": true,
		"schedule": [[8, Vector2i(35, 11)], [9, "shop"], [16, Vector2i(30, 17)], [18, "home"]],
		"look": [Color("2a2a2a"), Color("7a5a3a"), Color("3a3a48")], "birthday": ["fall", 9],
		"love": ["copper_ore", "coal", "hong_ngoc"], "like": ["stone", "fish_rice", "bread", "hoang_ngoc"], "hate": ["wild_daisy", "strawberry"],
		"lines": {0: ["Rìu cùn thì mang đây, chú rèn lại cho. Có quặng đồng thì càng tốt.",
			"Lửa lò hôm nay đượm lắm."],
			3: ["Cháu đập đá trong hang hả? Cẩn thận đó.",
			"Quặng cháu mang tới tốt đấy. Chú dùng rèn được lưỡi rìu ra hồn."],
			6: ["Chú rèn cho cháu cái gì cũng được, cứ nói.",
			"Cháu là người chú tin nhất làng này."]}},
	"co_lan": {"name": "Cô Lan", "role": "chủ quán cơm", "house": "diner", "keeper": true,
		"schedule": [[9, Vector2i(27, 13)], [10, "shop"], [23, "home"]],
		"look": [Color("3a2418"), Color("e8a83a"), Color("5a3a2a")], "birthday": ["winter", 14],
		"love": ["fish_snakehead", "tomato", "bitter_melon"], "like": ["fish_carp", "fish_perch", "eggplant", "egg", "chili", "napa_cabbage"],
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
		"schedule": [[8, "school"], [12, Vector2i(41, 11)], [15, Vector2i(21, 17)], [16, Vector2i(10, 33)],
			[18, "shop"], [21, "home"]],
		"look": [Color("2a1a10"), Color("e86a9a"), Color("3a6aaa")], "birthday": ["summer", 22],
		"love": ["wild_berry", "strawberry", "melon", "sugarcane"], "like": ["wild_daisy", "bread", "corn", "peanut"], "hate": ["stone", "coal", "fiber"],
		"lines": {0: ["Anh chị có thấy con bướm nào bay qua đây không?",
			"Đài phun nước này có cá không ta?"],
			3: ["Lần trước anh chị cho em quả mâm xôi ngon ghê!",
			"Em vẽ con gà nhà anh chị nè, đẹp không?"],
			6: ["Lớn lên em cũng muốn làm nông giống anh chị!",
			"Anh chị là bạn thân nhất của em đó."]}},
	"ong_nam": {"name": "Ông Năm", "role": "ông lão câu cá", "house": "carpenter", "home": "nam_house",
		"schedule": [[6, Vector2i(9, 13)], [11, Vector2i(19, 13)], [13, Vector2i(10, 13)], [18, "home"]],
		"look": [Color("e8e8e8"), Color("5a7a9a"), Color("4a4038")], "birthday": ["fall", 24],
		"love": ["fish_golden", "fish_snakehead", "fish_ho"], "like": ["fish_carp", "ruou_nep", "ginger_tea", "fish_lang"], "hate": ["wild_daisy", "fiber"],
		"lines": {0: ["Suỵt... nói khẽ thôi, cá nó nghe đấy.",
			"Ao làng này nhỏ mà cá lóc to lắm, cháu thử câu xem."],
			3: ["Bí quyết câu cá à? Kiên nhẫn. Cá không vội, mình càng không được vội.",
			"Thằng Bảy nhà ông suốt ngày đục đẽo, chẳng chịu ngồi câu với ông."],
			6: ["Cái cần trúc này ông dùng bốn chục năm rồi. Sau này ông để lại cho cháu.",
			"Ngồi câu với cháu, ông thấy như trẻ lại."]}},
	"co_hanh": {"name": "Cô Hạnh", "role": "cô giáo làng", "house": "general", "home": "hanh_house",
		"schedule": [[7, Vector2i(14, 11)], [8, "school"], [12, "shop"], [13, "school"], [15, Vector2i(33, 22)],
			[17, Vector2i(20, 18)], [18, Vector2i(26, 33)], [20, "home"]],
		"look": [Color("1a1010"), Color("f0f0f8"), Color("2a3a6a")], "birthday": ["winter", 5],
		"love": ["wild_daisy", "banh_trung_thu", "cauliflower", "lam_ngoc"], "like": ["tomato", "egg", "bread", "cucumber", "hoa_mai"], "hate": ["coal", "fish_catfish"],
		"lines": {0: ["Chào bạn! Mình dạy ở lớp học của làng. Bọn trẻ quý bạn lắm đó.",
			"Hôm nay lớp học về các mùa trong năm. Bạn biết mùa nào trồng dưa lưới không?"],
			3: ["Bé Na khoe với mình là được bạn cho quả mâm xôi. Bạn tốt bụng thật.",
			"Mẹ mình cứ khen hạt giống bạn trồng tốt. Mẹ ít khi khen ai lắm."],
			6: ["Có hôm nào bạn rảnh, ghé lớp kể cho bọn trẻ nghe chuyện làm nông nhé.",
			"Mình nghĩ làng mình may mắn khi có bạn về đây."]}},
	"chi_mai": {"name": "Chị Mai", "role": "hàng xóm nuôi ong", "house": "", "farm": true,
		"schedule": [[7, Vector2i(0, 2)], [10, Vector2i(4, 3)], [13, Vector2i(-3, 3)], [16, Vector2i(1, 4)], [18, "home"]],
		"look": [Color("4a2a1a"), Color("e8c84a"), Color("4a5a3a")], "birthday": ["summer", 14],
		"love": ["wild_daisy", "melon"], "like": ["pumpkin", "bot_bap", "fish_thu", "strawberry"], "hate": ["coal", "stone"],
		"lines": {0: ["Chào hàng xóm mới! Chị là Mai, nuôi mấy đõ ong sau nhà. Ong không đốt người hiền đâu.",
			"Hoa nở nhiều thì mật ngọt. Em trồng thêm hoa giúp chị nhé."],
			3: ["Từ hồi em về, vườn bên ấy xanh hẳn. Ong nhà chị bay sang hút mật suốt.",
			"Mùa hè hoa cúc dại nở đầy đồi, mật năm ấy thơm nhất."],
			6: ["Có em làm hàng xóm, chị không còn thấy đồi này vắng nữa.",
			"Hũ mật đầu mùa chị để phần em đấy."]}},
	# Newcomers of the second year (NEWCOMERS): each lives at their own place (Resident), comes
	# once story chapter "arrive" has opened, and plays heart scenes when the player is near.
	"thay_luc": {"name": "Thầy Lục", "role": "thầy thuốc nam", "house": "", "near": true, "arrive": 5, "place": "town",
		"schedule": [[8, Vector2i(2, 1)], [11, Vector2i(-2, 2)], [14, Vector2i(2, 1)], [18, "home"]],
		"look": [Color("e8e8e8"), Color("6a7a4a"), Color("3a3a3a")], "birthday": ["fall", 9],
		"love": ["nam_linh_chi", "sam_nui"], "like": ["rau_ma", "ginger_tea", "che_shan", "mat_ong"], "hate": ["coal", "nuoc_mam"],
		"lines": {0: ["Ta là Lục, nghề thuốc nam gia truyền. Làng này cây cỏ tốt, ta xin ở lại ít lâu.",
			"Lá nào trong rừng cũng có thể là thuốc, cũng có thể là độc. Đừng hái bừa nhé."],
			3: ["Cháu biết không, rau má ngoài bờ ruộng mát gan lắm. Người ta cứ chê là cỏ.",
			"Nấm linh chi mọc dưới gốc cây già, mùa Thu mới gặp."],
			6: ["Ta đi nhiều làng rồi, mà chưa đâu người ta đối với ta tử tế như ở đây.",
			"Sâm núi trên Chùa Núi quý lắm. Ai tìm được là có phúc."]}},
	"chi_thoa": {"name": "Chị Thoa", "role": "thợ gốm", "house": "", "near": true, "arrive": 7, "place": "ferry",
		"schedule": [[7, Vector2i(-1, 1)], [10, Vector2i(2, 2)], [14, Vector2i(-2, 2)], [17, Vector2i(1, 1)], [19, "home"]],
		"look": [Color("2a1a14"), Color("c86a3a"), Color("5a3a2a")], "birthday": ["winter", 4],
		"love": ["dat_set", "binh_gom_lam"], "like": ["ruou_trai", "nhan", "vai", "fish_carp"], "hate": ["sap", "fiber"],
		"lines": {0: ["Chị là Thoa, làm gốm. Đất sét bờ sông này dẻo lắm, nung lên ra màu đẹp.",
			"Em có đất sét thì mang qua, chị mua giá tốt. Cổ vật trùng thì chị đổi đồ gốm cho."],
			3: ["Lửa lò phải giữ đều cả đêm. Mất lửa một canh là hỏng cả mẻ.",
			"Hồi nhỏ chị theo bà ngoại nặn con giống bán chợ Tết."],
			6: ["Cái bình men lam em góp cho đình, chị ngắm hoài. Người xưa khéo tay thật.",
			"Có em ghé chơi, lò gốm bớt quạnh."]}},
	"su_tinh": {"name": "Sư Tịnh", "role": "sư trụ trì Chùa Núi", "house": "", "near": true, "arrive": 7, "place": "mountain",
		"schedule": [[6, Vector2i(0, 1)], [9, Vector2i(-3, 2)], [12, Vector2i(3, 2)], [16, Vector2i(0, 2)], [20, "home"]],
		"look": [Color("c8a878"), Color("c88a3a"), Color("8a5a2a")], "birthday": ["spring", 8],
		"love": ["che_shan", "hoa_mai"], "like": ["mat_ong", "wild_yam", "sweet_potato", "chestnut", "quat"], "hate": ["ca_kho", "ruou_trai", "ruou_bap"],
		"lines": {0: ["A Di Đà Phật. Đường lên núi sửa xong, chùa lại có khách. Thí chủ cứ tự nhiên.",
			"Bàn thờ trước chùa nhận đồ cúng, chùa có gì thì đổi lại cho thí chủ."],
			3: ["Thí chủ có biết chuyện con Thuồng Luồng dưới Hang Băng? Xưa nó là rồng sông, giận người phá rừng mà hóa ác.",
			"Hỏa Xà vốn là lửa lò của thợ mỏ năm xưa, bị bỏ quên dưới đất sâu."],
			6: ["Hồ Tinh Chín Đuôi không ác từ đầu. Nó chỉ giữ của, mà của thì làm người ta tham.",
			"Người làm ruộng mà biết đủ, là đã tu một nửa rồi."]}},
}
## Second-year newcomers: friends once they have come (Progress.arrived), not in the town crowd.
const NEWCOMERS: Array[String] = ["thay_luc", "chi_thoa", "su_tinh"]
const VILLAGER_ORDER: Array[String] = ["ong_ba", "ba_sau", "chu_tu", "co_lan", "anh_bay", "be_na", "ong_nam", "co_hanh"]
## The neighbour living on the farm (FarmNeighbour), not in town: her schedule cells are
## relative to the cabin door and her heart scenes play on the farm.
const NEIGHBOUR := "chi_mai"

## What the 6-heart scenes hand over (put in the bag when the scene starts).
const HEART_GIFTS := {
	"ong_ba": ["non_la", 1], "ba_sau": ["keo_lac", 5], "chu_tu": ["copper_ore", 5], "co_lan": ["canh_chua", 3],
	"anh_bay": ["hop_go", 1], "be_na": ["buc_tranh", 1], "ong_nam": ["luoi_cau_dong", 1], "co_hanh": ["so_tay", 1],
	"chi_mai": ["mat_ong", 3],
	"thay_luc": ["cao_sam", 2], "chi_thoa": ["binh_gom", 1], "su_tinh": ["che_shan", 5],
}

## Heart events: reaching 3 / 6 / 9 hearts with someone plays a short scene the next time the
## player walks into town (once each). Lines: [speaker id ("" = narration), text].
const HEART_LEVELS: Array[int] = [3, 6, 8, 9, 10]
## Scenes that wait for a year (HEART_EVENTS_LATE): the 8-heart one only from year 2. Until
## someone's 8-heart scene has played, friendship with them stops at GATE_HEARTS, so the last
## hearts are a second-year goal.
const HEART_LEVEL_YEAR := {8: 2}
const GATE_HEARTS := 8
## The đình's inauguration (lễ khánh thành), played once all five halls are restored
## (main.play_inauguration): [speaker or "" for narration, line].
const INAUGURATION := [
	["", "Trống chiêng vang lên. Cả làng tụ trước đình, mái ngói mới đỏ au dưới nắng."],
	["ong_ba", "Bà con ơi! Hôm nay đình làng mình khánh thành, sau bao nhiêu năm dột nát."],
	["ba_sau", "Xôi gấc nóng đây, mời cả làng! Hôm nay Bà Sáu không lấy tiền ai hết."],
	["chu_tu", "Tấm biển đồng này tôi rèn suốt ba đêm đấy. Treo lên cho thẳng nào!"],
	["", "Bé Na gõ trống thùng thùng, lũ trẻ reo hò chạy quanh sân đình."],
	["ong_nam", "Hồi tôi bằng tuổi con Na, đình cũng đẹp thế này. Tưởng không bao giờ thấy lại."],
	["co_lan", "Từ mai lớp học được mượn gian bên để dạy chữ cho tụi nhỏ rồi."],
	["ong_ba", "Công này trước hết là của cháu nó, người về làm vườn ở trang trại. Cả làng cảm ơn cháu!"],
	["", "Mọi người vỗ tay. Ông Ba cắt dải lụa đỏ trước cửa đình. Đình làng đã được trùng tu."],
]

const HEART_EVENTS := {
	"thay_luc": {
		3: [["", "Thầy Lục ngồi trước sạp thuốc, giã lá trong cối đá."], ["thay_luc", "Cháu ngửi thử đi. Lá ngải đấy, đau bụng là khỏi."],
			["thay_luc", "Ông ta dạy ta: thuốc nam không chữa bệnh nhanh, mà chữa người bền."]],
		6: [["thay_luc", "Mấy hôm nay cháu làm lụng nhiều, mắt thâm cả rồi."], ["", "Thầy Lục gói cho bạn hai gói cao sâm."],
			["thay_luc", "Uống lúc mệt. Đừng có để dành tới hết hạn đấy."]],
		9: [["", "Trời mưa. Thầy Lục ngồi đọc một cuốn sách chữ Nôm đã ố vàng."], ["thay_luc", "Sách thuốc của dòng họ ta. Ta không có con cháu."],
			["thay_luc", "Ta chép lại cho cháu mấy bài thuốc dễ. Biết đâu có lúc cần."]]},
	"chi_thoa": {
		3: [["", "Chị Thoa đang chuốt một chiếc bình trên bàn xoay."], ["chi_thoa", "Em thử không? Tay ướt, giữ đều, đừng ấn mạnh."],
			["", "Chiếc bình của bạn méo một bên. Chị Thoa cười to."], ["chi_thoa", "Mẻ đầu của chị còn méo hơn."]],
		6: [["chi_thoa", "Mẻ này ra lò đẹp nhất năm. Chị để cho em một cái."], ["", "Chiếc bình men nâu còn ấm hơi lò."],
			["chi_thoa", "Cắm hoa hay để không cũng đẹp."]],
		9: [["", "Đêm nung gốm. Chị Thoa ngồi canh lửa, bạn ngồi cạnh."], ["chi_thoa", "Làng chị ngày xưa cả trăm lò. Giờ còn mỗi chị."],
			["chi_thoa", "Chị về đây vì nghe nói đất sông này tốt. Giờ thì chị ở vì người ở đây tốt."]]},
	"su_tinh": {
		3: [["", "Tiếng chuông chùa ngân xa trong sương sớm."], ["su_tinh", "Thí chủ dậy sớm vậy. Ngồi uống chén trà với bần tăng."],
			["su_tinh", "Chè này mọc trên núi, sương nhiều nên ngọt hậu."]],
		6: [["su_tinh", "Bần tăng hái được ít chè búp, thí chủ mang về."], ["su_tinh", "Pha nước thứ hai mới thơm. Nước đầu để tráng chén."]],
		9: [["", "Hoàng hôn trên sân chùa. Sư Tịnh quét lá đa."], ["su_tinh", "Ba mươi năm bần tăng quét sân này, lá rụng chưa bao giờ hết."],
			["su_tinh", "Việc đời cũng vậy. Làm mà không mong hết, thì lòng nhẹ."]]},
	"chi_mai": {
		3: [["", "Chị Mai đứng bên mấy đõ ong, đội nón có mạng che."], ["chi_mai", "Em lại đây xem này, đàn ong mới chia tổ đấy."],
			["chi_mai", "Ông chị bảo: nhà nào có ong về làm tổ là nhà đó có phúc."]],
		6: [["chi_mai", "Mẻ mật đầu mùa đây, em cầm lấy mấy hũ."], ["", "Chị Mai cười, tay còn dính mật vàng óng."],
			["chi_mai", "Hàng xóm với nhau, có gì ngon thì chia nhau ăn."]],
		9: [["", "Chiều muộn, hai chị em ngồi trước hiên nhà gỗ, nhìn xuống vịnh."], ["chi_mai", "Hồi xưa chị định bỏ đồi này lên phố."],
			["chi_mai", "Giờ thì chị ở lại. Có em bên kia suối, chị thấy yên lòng."]]},
	"ong_ba": {
		3: [["", "Ông Ba đứng trước trại gà, tay cầm cuốn sổ cũ."], ["ong_ba", "Cháu lại đây. Đây là sổ ghi chép trang trại ven sông từ thời ông nội cháu."],
			["ong_ba", "Ngày ấy cả làng sống nhờ mảnh đất đó. Ông mừng vì nó lại xanh tươi."]],
		6: [["ong_ba", "Cháu này, làng họp và quyết định rồi: cháu là người của xóm Trăng Non."],
			["", "Ông Ba bắt tay bạn thật chặt. Bà Sáu đứng cạnh cười hiền."], ["ong_ba", "Có việc gì khó cứ tìm ông."],
			["ong_ba", "Cầm lấy chiếc nón lá này. Người xóm Trăng Non ai cũng có một chiếc."]],
		9: [["", "Chiều muộn, Ông Ba ngồi một mình bên đài phun nước."], ["ong_ba", "Ông già rồi. Làng cần người trẻ đứng ra lo việc chung."],
			["ong_ba", "Ông muốn hỏi cháu: mai này cháu giúp ông giữ lấy xóm Trăng Non nhé?"], ["", "Bạn gật đầu. Ông Ba cười, mắt rưng rưng."]]},
	"ba_sau": {
		3: [["ba_sau", "Con ơi, bà có gói hạt giống cũ lắm, từ hồi bà còn con gái."], ["ba_sau", "Bà cất mãi không nỡ gieo. Giờ thấy con chăm vườn, bà yên tâm rồi."],
			["", "Bà Sáu kể chuyện mùa màng ngày xưa tới tận trưa."]],
		6: [["ba_sau", "Hồi chồng bà mất, bà tưởng không giữ nổi tiệm này."], ["ba_sau", "Giờ có con Hạnh, có con nữa, bà thấy đủ đầy rồi."],
			["", "Bà Sáu dúi vào tay bạn một gói kẹo lạc, nhất định không cho từ chối."]],
		9: [["ba_sau", "Con ngồi đây với bà chút. Bà kể con nghe chuyện cái tiệm này."], ["ba_sau", "Ông nhà bà dựng nó bằng tay, từng tấm ván một."],
			["ba_sau", "Bà dặn con Hạnh rồi: sau này nhà bà có gì, cũng có phần của con."], ["", "Bà Sáu nắm tay bạn thật lâu."]]},
	"chu_tu": {
		3: [["", "Tiếng búa của Chú Tư vang khắp phố."], ["chu_tu", "Lại xem này. Lưỡi rìu phải tôi ba lần nước mới bền."],
			["chu_tu", "Nghề rèn khó, nhưng nhìn người ta dùng đồ mình làm thì vui lắm."]],
		6: [["chu_tu", "Chú chưa kể ai nghe: hồi trẻ chú bỏ làng lên phố, rồi lại quay về."], ["chu_tu", "Đi xa mới biết, lò lửa nhà mình ấm nhất."],
			["", "Chú Tư im lặng nhìn ngọn lửa một lúc lâu."],
			["chu_tu", "Đây, mấy cục quặng đồng tốt nhất chú để dành. Cháu cầm mà rèn đồ."]],
		9: [["", "Lò rèn đỏ lửa giữa đêm. Chú Tư đang rèn một thứ gì đó rất cẩn thận."], ["chu_tu", "Xong rồi. Cái móc treo nón này chú rèn cho nhà cháu."],
			["chu_tu", "Chú không giỏi nói. Nhưng cháu là người chú quý nhất làng."]]},
	"co_lan": {
		3: [["co_lan", "Con nếm thử nồi canh chua này coi, cô nấu bằng cà chua nhà con đó."], ["", "Canh chua thơm lừng, chua ngọt vừa miệng."],
			["co_lan", "Ngon hả? Vậy từ nay quán cô có món mới: canh chua vườn sông!"]],
		6: [["co_lan", "Bé Na nó cứ nhắc con hoài. Cô cảm ơn con đã thương con bé."], ["co_lan", "Ba nó đi biển xa, hai mẹ con nương nhau mà sống."],
			["co_lan", "Có con, quán cô ấm cúng hơn nhiều."],
			["co_lan", "Mang mấy tô canh chua về mà ăn cho khỏe nghe con."]],
		9: [["co_lan", "Hôm nay quán đóng cửa sớm. Cô nấu một mâm cơm, chỉ có cô, bé Na với con."], ["", "Ba người ăn cơm, nói chuyện tới khuya."],
			["co_lan", "Từ nay con cứ coi quán này như bếp nhà mình nghe con."]]},
	"anh_bay": {
		3: [["anh_bay", "Em nhìn cái ghế này coi, gỗ thông trong rừng đó."], ["anh_bay", "Anh định làm cho đủ ghế quanh đài phun nước, để người già có chỗ ngồi."],
			["", "Anh Bảy cười, tay vẫn đều đều bào gỗ."]],
		6: [["anh_bay", "Ba anh cứ muốn anh đi câu với ổng, mà anh mê làm mộc hơn."], ["anh_bay", "Em chịu khó ngồi câu với ổng giùm anh nhé. Ổng vui lắm đó."],
			["", "Anh Bảy đưa bạn một chiếc hộp gỗ nhỏ khắc hình con cá."]],
		9: [["anh_bay", "Anh làm xong rồi nè: dãy ghế quanh đài phun nước, đủ cho cả làng."], ["anh_bay", "Cái ghế đầu tiên anh khắc tên em lên đó."],
			["", "Trên lưng ghế có dòng chữ khắc nhỏ: \"Người bạn của xóm Trăng Non\"."]]},
	"be_na": {
		3: [["be_na", "Anh chị ơi, em bắt được con bướm vàng nè! Ủa... nó bay mất rồi."], ["", "Bé Na chạy lon ton quanh đài phun nước."],
			["be_na", "Mai anh chị dẫn em đi bắt bướm ở trang trại nha!"]],
		6: [["be_na", "Em vẽ tặng anh chị nè: trang trại, con gà, với anh chị đang tưới cây."], ["", "Bức tranh nguệch ngoạc nhưng rực rỡ sắc màu."],
			["be_na", "Lớn lên em sẽ làm nông giỏi như anh chị!"]],
		9: [["be_na", "Anh chị ơi, hôm nay cô Hạnh cho cả lớp viết về người mình thương nhất."], ["be_na", "Em viết về mẹ, về ông Năm... với anh chị nữa!"],
			["", "Bé Na đọc to bài văn. Cả quán cơm vỗ tay rộn ràng."]]},
	"ong_nam": {
		3: [["", "Ông Năm giật cần, một con cá lóc quẫy nước trắng xóa."], ["ong_nam", "Thấy chưa! Ngồi đủ lâu thì cá tự tìm tới."],
			["ong_nam", "Cháu ngồi xuống đây. Câu cá là học cách chờ đợi."]],
		6: [["ong_nam", "Năm xưa lũ lớn, ông ngồi trên mái nhà ba ngày, tay vẫn ôm cái cần này."], ["ong_nam", "Sông cho mình cá, cũng có lúc lấy đi nhiều thứ. Phải biết ơn mà sống."],
			["", "Ông Năm trao cho bạn một lưỡi câu đồng sáng bóng."]],
		9: [["ong_nam", "Sáng nay ông thấy một con cá tầm vàng quẫy ngoài sông lớn."], ["ong_nam", "Cả đời ông chưa câu được nó. Ông nghĩ cháu sẽ làm được."],
			["ong_nam", "Nếu có ngày đó, nhớ kể ông nghe nhé."], ["", "Ông Năm nhìn mặt nước, cười hiền như trẻ nhỏ."]]},
	"co_hanh": {
		3: [["", "Tiếng trẻ con đọc bài vang ra từ lớp học."], ["co_hanh", "Bạn nghe không? Hôm nay tụi nhỏ học bài về mùa màng, có nhắc trang trại của bạn đó."],
			["co_hanh", "Tụi nhỏ còn bảo lớn lên muốn trồng dưa lưới giống bạn."]],
		6: [["co_hanh", "Mình từng muốn lên thành phố dạy học. Nhưng rồi mình ở lại."], ["co_hanh", "Nhìn làng mình đổi khác từng ngày, mình biết mình chọn đúng."],
			["", "Cô Hạnh tặng bạn một cuốn sổ tay bìa hoa cúc."]],
		9: [["co_hanh", "Lớp học vừa có thêm ba em nhỏ từ làng bên chuyển về."], ["co_hanh", "Các em bảo nghe nói làng mình đẹp lắm, có trang trại ven sông xanh tốt."],
			["co_hanh", "Bạn biết không, chính bạn làm làng mình đổi khác đó."], ["", "Cô Hạnh mỉm cười, nắng chiều rọi qua ô cửa lớp."]]},
}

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

## From year 2 the festivals keep their games but give other gifts and prizes (merged over
## FESTIVALS by `festival`); the lantern riddles change too (RIDDLES_LATER).
const FESTIVALS_LATER := {
	"tet": {"reward": ["mut_tet", 3]},
	"thanh_minh": {"reward": ["banh_troi", 3], "prize": ["cay_quat", 1]},
	"doan_ngo": {"reward": ["vai", 5], "prize": ["cay_vai", 1]},
	"vu_lan": {"reward": ["hoa_dang", 5], "prize": ["che_nhan", 2]},
	"trung_thu": {"reward": ["banh_trung_thu", 2], "prize_gold": 1500},
	"ong_tao": {"reward": ["ginger_tea", 5], "prize": ["ca_kho_to", 3]},
}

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


## From year 2: [riddle, [answers], index of the right one].
const RIDDLES_LATER := [
	["Mình tròn trùng trục, áo lục xanh lơ, ruột đỏ như son, hạt đen như nhánh. Là quả gì?", ["Quả dưa hấu", "Quả bí", "Quả bưởi"], 0],
	["Không sơn mà đỏ, không gõ mà kêu, không khều mà rụng. Là gì?", ["Mặt trời", "Sấm sét", "Quả hồng"], 1],
	["Con gì đầu dê mình ốc?", ["Con dê", "Con dế", "Con ốc"], 1],
	["Cây gì không lá không hoa, sớm khuya bụi bám, nó là bạn ta?", ["Cây chổi", "Cây gậy", "Cây cột"], 0],
	["Bánh gì vuông vức, xanh lá dong, nhân đậu thịt mỡ, Tết nào cũng mong?", ["Bánh tét", "Bánh chưng", "Bánh giầy"], 1],
]


static func riddles(year: int) -> Array:
	return RIDDLES_LATER if year >= 2 else RIDDLES


## The scene at `hearts` with `villager` (lines as in HEART_EVENTS), or [].
static func heart_event(villager: String, hearts: int) -> Array:
	for table: Dictionary in [HEART_EVENTS, HEART_EVENTS_LATE]:
		if table.get(villager, {}).has(hearts):
			return table[villager][hearts]
	return []

## The 8- and 10-heart scenes, from the second year (HEART_LEVEL_YEAR).
const HEART_EVENTS_LATE := {
	"thay_luc": {
		8: [["thay_luc", "Cháu theo ta lên núi một chuyến. Ta chỉ chỗ mọc sâm."], ["", "Hai người đi tới trưa, Thầy Lục vạch lá chỉ một cây nhỏ."],
			["thay_luc", "Đừng nhổ hết. Để lại cây mẹ, năm sau còn có."]],
		10: [["thay_luc", "Ta già rồi, không đi nữa. Ta ở lại làng này."], ["thay_luc", "Cuốn sách thuốc, ta để cháu giữ. Cháu biết quý cây cỏ."],
			["", "Thầy Lục đặt cuốn sách vào tay bạn, gói trong khăn đỏ."]]},
	"chi_thoa": {
		8: [["chi_thoa", "Chị nặn tặng em cái này."], ["", "Một con trâu đất nhỏ, đứng cạnh một người đội nón lá."],
			["chi_thoa", "Em với con trâu của em đó. Nhìn có giống không?"]],
		10: [["", "Lò gốm mới xây thêm một lò thứ hai."], ["chi_thoa", "Lò này chị đặt tên là lò Ven Sông, theo trang trại của em."],
			["chi_thoa", "Mẻ đầu tiên, chị nung toàn bát cho bữa cơm hội làng."]]},
	"su_tinh": {
		8: [["su_tinh", "Đêm rằm, thí chủ ở lại nghe bần tăng tụng kinh."], ["", "Trăng lên khỏi đỉnh núi, sáng cả con đường bạn đã góp sửa."],
			["su_tinh", "Con đường ấy, mỗi người góp một hòn đá. Phước của cả làng."]],
		10: [["su_tinh", "Bần tăng có cây đa nhỏ ươm từ hạt của cây đa trên trang trại thí chủ."],
			["su_tinh", "Trồng nó ở sân chùa. Trăm năm sau, người lên núi sẽ ngồi dưới bóng nó."],
			["", "Hai người cùng vun đất quanh gốc cây non."]]},
	"chi_mai": {
		8: [["", "Sáng sớm, Chị Mai gõ cửa nhà bạn, tay ôm một cái thùng gỗ."], ["chi_mai", "Chị đóng thêm một đõ ong, để bên này suối cho em."],
			["chi_mai", "Ong nó thương ai thì về ở với người đó. Chị đoán nó thương em."]],
		10: [["", "Hoàng hôn trên đồi. Chị Mai rót hai chén trà mật ong."], ["chi_mai", "Hai năm rồi đó em. Hồi em mới về, đồi bên này còn toàn cỏ dại."],
			["chi_mai", "Giờ sáng nào chị cũng nghe tiếng em tưới cây. Nghe quen rồi, thiếu là chị nhớ."],
			["", "Hai chị em ngồi tới khi đom đóm bay đầy suối."]]},
	"ong_ba": {
		8: [["", "Ông Ba mở cuốn sổ cũ ra giữa quảng trường."], ["ong_ba", "Cháu xem này, ông ghi tên những người đã góp công cho làng, từ đời ông cố."],
			["ong_ba", "Trang mới nhất, ông vừa ghi tên cháu vào đây."]],
		10: [["ong_ba", "Cháu ngồi đây. Hôm nay ông không nói chuyện làng, ông nói chuyện ông cháu mình."],
			["ong_ba", "Ông với ông nội cháu ngày xưa thân nhau lắm. Ổng mà thấy cháu bây giờ, chắc vui lắm."],
			["", "Ông Ba vỗ vai bạn, rồi quay đi lau vội khóe mắt."]]},
	"ba_sau": {
		8: [["ba_sau", "Con ơi, bà dạy con làm mứt gừng nhé. Công thức này bà chưa dạy ai ngoài con Hạnh."],
			["", "Cả buổi chiều, gian bếp sau tiệm thơm mùi gừng và đường."], ["ba_sau", "Tết năm nay, con làm một hũ đem biếu Ông Ba nghe chưa."]],
		10: [["ba_sau", "Bà già rồi, mắt kém, nhiều hôm không nhìn rõ số trên tiền."],
			["ba_sau", "Bữa nào bà mệt, con ra trông tiệm giúp bà một bữa nghe con."],
			["", "Bà Sáu đưa bạn chiếc chìa khóa tiệm, buộc sợi chỉ đỏ."]]},
	"chu_tu": {
		8: [["chu_tu", "Cháu cầm búa thử coi. Không phải vậy, phải để sức nặng của búa làm việc."],
			["", "Chú Tư chỉ cho bạn từng nhát búa, tới khi thanh sắt đỏ thành một chiếc đinh."], ["chu_tu", "Được đó. Có tay nghề rồi."]],
		10: [["chu_tu", "Cái lò này của ba chú để lại. Chú không có con."], ["chu_tu", "Sau này chú không cầm búa nổi, cháu ghé đây đốt lò giùm chú vài bữa."],
			["", "Chú Tư nói xong thì quay đi đập sắt, tiếng búa vang hơn mọi ngày."]]},
	"co_lan": {
		8: [["co_lan", "Ba bé Na gửi thư về. Ổng nói năm sau về hẳn, không đi biển nữa."], ["co_lan", "Cô đọc cho con nghe đoạn này nè: \"Gửi lời cảm ơn người ở trang trại ven sông.\""],
			["", "Cô Lan cười mà mắt đỏ hoe."]],
		10: [["", "Quán cơm treo đèn lồng. Ba bé Na đã về, ngồi cạnh Cô Lan."], ["co_lan", "Hôm nay nhà cô đủ người rồi. Mà thiếu con là chưa đủ."],
			["co_lan", "Con ngồi vô đây, ghế này từ nay là ghế của con."]]},
	"anh_bay": {
		8: [["anh_bay", "Em biết không, ba anh nói lâu rồi ổng không thấy vui như năm nay."], ["anh_bay", "Anh với ổng mới đi câu với nhau một bữa. Lần đầu sau mười năm."],
			["", "Anh Bảy gãi đầu, cười ngượng."]],
		10: [["anh_bay", "Anh dựng cho em cái chòi nhỏ ở bờ sông trong trang trại nhé. Gỗ anh để dành lâu rồi."],
			["anh_bay", "Để mai mốt em có chỗ ngồi nghỉ, ngó ra sông mà nhớ tới anh em mình."],
			["", "Anh Bảy đã đo đất từ hôm nào, chỉ chờ bạn gật đầu."]]},
	"be_na": {
		8: [["be_na", "Anh chị ơi! Em được lên lớp rồi, cô Hạnh khen em đọc giỏi nhất lớp!"], ["be_na", "Em đọc cho anh chị nghe bài Bốn mùa nha."],
			["", "Bé Na đọc thật to, vấp chữ nào lại cười khúc khích."]],
		10: [["be_na", "Ba em về rồi, ba hỏi ai dạy em biết tên mấy loài cá vậy."], ["be_na", "Em nói: anh chị ở trang trại đó ba!"],
			["be_na", "Ba em bảo phải cảm ơn anh chị. Nên em... ôm anh chị một cái nha!"], ["", "Bé Na ôm chầm lấy bạn rồi chạy biến đi."]]},
	"ong_nam": {
		8: [["ong_nam", "Năm nay nước sông trong lắm. Cá về nhiều như hồi ông còn trẻ."], ["ong_nam", "Ông nghĩ là nhờ có người chăm đất ven sông, sông nó cũng vui lây."],
			["", "Ông Năm thả con cá nhỏ vừa câu được về lại sông."]],
		10: [["ong_nam", "Cháu cầm lấy cây cần này. Cần trúc của ông, đi với ông sáu mươi năm rồi."],
			["ong_nam", "Ông câu đủ rồi. Giờ ông ngồi coi cháu câu là vui."], ["", "Cây cần nhẵn bóng vì tay người cầm. Ông Năm cười móm mém."]]},
	"co_hanh": {
		8: [["co_hanh", "Lớp học năm nay đông quá, mình xin làng mở thêm một lớp buổi chiều."], ["co_hanh", "Bạn ghé dạy tụi nhỏ một buổi về trồng trọt nhé? Tụi nó mê bạn lắm."],
			["", "Buổi học hôm đó, cả lớp ra vườn trường gieo hạt củ cải."]],
		10: [["co_hanh", "Mình viết xong cuốn sổ về xóm Trăng Non rồi: con người, lễ hội, mùa màng."],
			["co_hanh", "Chương cuối mình viết về bạn. Người về làm sống lại mảnh đất ven sông."],
			["", "Cô Hạnh đưa bạn đọc trang cuối. Nét chữ nắn nót, mực còn thơm."]]},
}


## The festival held on absolute day `d`, or {}.
static func festival(d: int) -> Dictionary:
	var season: String = GameTime.SEASONS[((d - 1) / GameTime.DAYS_PER_SEASON) % GameTime.SEASONS.size()]
	var day_of_season := (d - 1) % GameTime.DAYS_PER_SEASON + 1
	for f: Dictionary in FESTIVALS:
		if f.season == season and f.day == day_of_season:
			if (d - 1) / (GameTime.DAYS_PER_SEASON * GameTime.SEASONS.size()) >= 1:
				var later := f.duplicate()
				later.merge(FESTIVALS_LATER.get(f.id, {}), true)
				return later
			return f
	return {}


## Everyone the player can befriend: the villagers, then the farm's neighbour.
static func friends() -> Array[String]:
	var out := VILLAGER_ORDER.duplicate()
	out.append(NEIGHBOUR)
	out.append_array(NEWCOMERS)
	return out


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
