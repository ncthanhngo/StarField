class_name TownDB
extends RefCounted
## Villagers of Làng Vĩnh Hy and the town's festival calendar (data only; friendship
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
	"ong_ba": {"name": "Bà Thào", "role": "trưởng thôn", "house": "ranch", "keeper": true,
		"schedule": [[8, Vector2i(21, 11)], [9, "shop"], [16, Vector2i(23, 16)], [19, "home"]],
		"look": [Color("d8d8d8"), Color("6a4a8a"), Color("3a3a3a")], "birthday": ["spring", 20],
		"love": ["pumpkin", "fish_golden"], "like": ["melon", "corn", "ginger_tea", "sweet_potato"], "hate": ["fiber", "stone"],
		"lines": {0: ["Cháu là người của chương trình \"Về Làng\" đấy à? Làng Vĩnh Hy nhỏ, nghèo, nhưng ấm lòng.",
			"Mùa nào việc nấy. Nhớ xem lịch lễ hội ở bảng tin đình nhé!"],
			3: ["Cháu chăm thật đấy. Đất nhà ông Bảy lâu lắm rồi mới có người chăm.",
			"Bà đặt cả uy tín vào chương trình này. Cháu đừng để bà mất mặt nhé, bà đùa đấy."],
			6: ["Làng có cháu vui hẳn ra. Bà coi cháu như người nhà rồi.",
			"Người trẻ về một người, làng sống thêm một chút. Cảm ơn cháu."]}},
	"ba_sau": {"name": "Cô Mai", "role": "chủ tạp hóa", "house": "general", "keeper": true,
		"schedule": [[8, Vector2i(7, 11)], [9, "shop"], [17, Vector2i(22, 18)], [19, "home"]],
		"look": [Color("9a9aa8"), Color("c84a5a"), Color("4a3a5a")], "birthday": ["summer", 6],
		"love": ["strawberry", "wild_leek"], "like": ["turnip", "potato", "egg", "bread", "garlic", "bok_choy"], "hate": ["coal", "sap"],
		"lines": {0: ["Hạt giống mới về đây! Đất cát trên đồi thì nhớ gieo đúng mùa nghe cháu.",
			"Trời này mà trồng củ cải thì hợp lắm."],
			3: ["Cháu mang trứng gà tới bán cho cô hoài cũng được đó.",
			"Thằng con cô bên Hàn gọi về hỏi làng có gì mới. Cô kể chuyện cháu đấy."],
			6: ["Cháu cứ như con cô vậy. Có cháu, cô đỡ nhớ thằng nhỏ.",
			"Con bé Na hồi trước sợ đủ thứ, giờ cứ đòi lên đồi với cháu."]}},
	"chu_tu": {"name": "Ông Lực", "role": "thợ rèn, thợ đóng ghe", "house": "blacksmith", "keeper": true,
		"schedule": [[8, Vector2i(36, 11)], [9, "shop"], [16, Vector2i(30, 17)], [18, "home"]],
		"look": [Color("2a2a2a"), Color("7a5a3a"), Color("3a3a48")], "birthday": ["fall", 9],
		"love": ["copper_ore", "coal", "hong_ngoc"], "like": ["stone", "fish_rice", "bread", "hoang_ngoc"], "hate": ["wild_daisy", "strawberry"],
		"lines": {0: ["Rìu cùn thì mang đây. Có quặng đồng thì càng tốt.",
			"Lửa lò hôm nay đượm."],
			3: ["Xuống mỏ hả? Thấy cọc mốc thì dừng. Đừng hỏi vì sao.",
			"Quặng tốt. Rèn được lưỡi rìu ra hồn."],
			6: ["Cần rèn gì cứ nói.",
			"Cái dáng cháu cầm cuốc... giống một người ông biết."]}},
	"co_lan": {"name": "Tùng", "role": "chủ quán hải sản, homestay", "house": "diner", "keeper": true,
		"schedule": [[9, Vector2i(31, 21)], [10, "shop"], [23, "home"]],
		"look": [Color("3a2418"), Color("e8a83a"), Color("5a3a2a")], "birthday": ["winter", 14],
		"love": ["fish_snakehead", "tomato", "bitter_melon"], "like": ["fish_carp", "fish_perch", "eggplant", "egg", "chili", "napa_cabbage"],
		"hate": ["pine_cone", "copper_ore"],
		"lines": {0: ["Quán Tùng đây! Cá tươi, lẩu ngon, phòng homestay view biển. Khách thì... đang trên đường tới.",
			"Ghé ăn dĩa cơm cá kho cho có sức làm vườn nha em."],
			3: ["Cà chua nhà em ngọt ghê, anh nấu canh khách khen rối rít. Cả hai người khách luôn.",
			"Em làm lụng vất vả, nhớ ăn uống đầy đủ. Ăn ở quán anh thì càng tốt."],
			6: ["Em tới là anh vui. Mai anh nấu món mới cho em ăn thử.",
			"Quán này còn mở được, có phần công của em đó."]}},
	"anh_bay": {"name": "Đạt", "role": "sinh viên mỏ, thợ mộc", "house": "carpenter", "keeper": true,
		"schedule": [[8, Vector2i(13, 22)], [9, "shop"], [17, Vector2i(22, 19)], [19, "home"]],
		"look": [Color("6a3a1a"), Color("4a7a4a"), Color("5a4a3a")], "birthday": ["spring", 8],
		"love": ["sap", "chestnut"], "like": ["wood", "pine_cone", "forest_mushroom"], "hate": ["fish_catfish", "egg"],
		"lines": {0: ["Anh chị cần gỗ hay đá cứ ghé xưởng nhà em. Hàng tốt, giá sinh viên!",
			"Em học kỹ thuật mỏ đó. Mỏ Vĩnh Hy này mở lại được, nếu làm cho đúng."],
			3: ["Mấy gốc cây to ở nông trại phải có rìu đồng mới chặt nổi.",
			"Ông Lực cứ gắt mỗi lần em nhắc tới mỏ. Em chỉ muốn thanh niên làng có việc thôi mà."],
			6: ["Anh chị muốn sửa gì ở nông trại cứ gọi em, em làm liền.",
			"Có anh chị về, em thấy làng này còn hy vọng."]}},
	"be_na": {"name": "Bé Na", "role": "cô bé trong làng", "house": "diner",
		"schedule": [[8, "school"], [12, Vector2i(40, 10)], [15, Vector2i(21, 17)], [16, Vector2i(10, 33)],
			[18, "shop"], [21, "home"]],
		"look": [Color("2a1a10"), Color("e86a9a"), Color("3a6aaa")], "birthday": ["summer", 22],
		"love": ["wild_berry", "strawberry", "melon", "sugarcane"], "like": ["wild_daisy", "bread", "corn", "peanut"], "hate": ["stone", "coal", "fiber"],
		"lines": {0: ["Anh chị ở trên đồi hả? Trên đó có cái hang ma, em không dám lại gần đâu!",
			"Cô Mai nói em chín tuổi rồi, không được sợ dơi. Mà em vẫn sợ."],
			3: ["Lần trước anh chị cho em quả mâm xôi ngon ghê!",
			"Em vẽ con gà nhà anh chị nè, đẹp không?"],
			6: ["Lớn lên em cũng muốn làm nông giống anh chị!",
			"Dơi ăn muỗi với sâu đó anh chị biết không? Em đọc sách rồi. Em... bớt sợ chút chút."]}},
	"ong_nam": {"name": "Ông Năm", "role": "ngư dân già ở bến", "house": "carpenter", "home": "nam_house",
		"schedule": [[12, Vector2i(6, 15)], [14, Vector2i(25, 16)], [16, Vector2i(7, 13)], [18, "home"]], # mornings at his fish stall (FishShop)
		"look": [Color("e8e8e8"), Color("5a7a9a"), Color("4a4038")], "birthday": ["fall", 24],
		"love": ["fish_golden", "fish_snakehead", "fish_ho"], "like": ["fish_carp", "ruou_nep", "ginger_tea", "fish_lang"], "hate": ["wild_daisy", "fiber"],
		"lines": {0: ["Suỵt... nói khẽ thôi, cá nó nghe đấy.",
			"Hồi còn rạn, ra khơi một buổi là đầy khoang. Giờ thì ông ngồi bến câu cho vui."],
			3: ["Bí quyết câu cá à? Kiên nhẫn. Cá không vội, mình càng không được vội.",
			"Mười hai năm rồi không ai thấy Ông ngoài khơi. Cá Ông ấy, cháu chưa nghe à?"],
			6: ["Cái cần trúc này ông dùng bốn chục năm rồi. Sau này ông để lại cho cháu.",
			"Ngồi câu với cháu, ông thấy như trẻ lại."]}},
	"co_hanh": {"name": "Cô Hạnh", "role": "cô giáo điểm trường", "house": "general", "home": "hanh_house",
		"schedule": [[7, Vector2i(14, 11)], [8, "school"], [12, "shop"], [13, "school"], [15, Vector2i(33, 22)],
			[17, Vector2i(20, 18)], [18, Vector2i(26, 33)], [20, "home"]],
		"look": [Color("1a1010"), Color("f0f0f8"), Color("2a3a6a")], "birthday": ["winter", 5],
		"love": ["wild_daisy", "banh_trung_thu", "cauliflower", "lam_ngoc"], "like": ["tomato", "egg", "bread", "cucumber", "hoa_mai"], "hate": ["coal", "fish_catfish"],
		"lines": {0: ["Chào bạn! Mình dạy ở điểm trường của làng. Bọn trẻ quý bạn lắm đó.",
			"Hôm nay lớp học về các mùa trong năm. Bạn biết mùa nào trồng dưa lưới không?"],
			3: ["Bé Na khoe với mình là được bạn cho quả mâm xôi. Bạn tốt bụng thật.",
			"Điểm trường còn mười mấy em thôi. Ít một em nữa là huyện tính chuyện sáp nhập."],
			6: ["Có hôm nào bạn rảnh, ghé lớp kể cho bọn trẻ nghe chuyện làm nông nhé.",
			"Mình nghĩ làng mình may mắn khi có bạn về đây."]}},
	# Newcomers (NEWCOMERS): each lives at their own place (Resident), comes once story chapter
	# "arrive" has opened (or from absolute day "arrive_day"), and plays heart scenes when the player is near.
	"thay_luc": {"name": "Lan Anh", "role": "bác sĩ trạm y tế xã", "house": "", "near": true, "arrive": 1, "place": "town",
		"schedule": [[8, Vector2i(2, 1)], [11, Vector2i(-2, 2)], [14, Vector2i(2, 1)], [18, "home"]],
		"look": [Color("e8e8e8"), Color("6a7a4a"), Color("3a3a3a")], "birthday": ["fall", 9],
		"love": ["nam_linh_chi", "sam_nui"], "like": ["rau_ma", "ginger_tea", "che_shan", "mat_ong"], "hate": ["coal", "nuoc_mam"],
		"lines": {0: ["Tôi là Lan Anh, bác sĩ xã cử về. Nghĩa vụ hai năm. Tôi đếm ngày đấy, nói thật.",
			"Lá nào trong rừng cũng có thể là thuốc, cũng có thể là độc. Đừng hái bừa rồi mang lên trạm."],
			3: ["Rau má ngoài bờ ruộng mát gan thật. Cái này thì tôi tin, có nghiên cứu hẳn hoi.",
			"Cá Ông về là biển sống? Tôi tin số liệu hơn. Nhưng tôi chưa thấy ai ở đây nói dối."],
			6: ["Tôi tưởng mình chỉ ở đây cho xong nghĩa vụ. Dạo này tôi không đếm ngày nữa.",
			"Sâm núi quý lắm. Ai tìm được thì mang lên trạm, đừng bán cho lái buôn."]}},
	"chi_thoa": {"name": "Khuê", "role": "họa sĩ vẽ gốm, vlogger", "house": "", "near": true, "arrive": 7, "place": "ferry",
		"schedule": [[7, Vector2i(-1, 1)], [10, Vector2i(2, 2)], [14, Vector2i(-2, 2)], [17, Vector2i(1, 1)], [19, "home"]],
		"look": [Color("2a1a14"), Color("c86a3a"), Color("5a3a2a")], "birthday": ["winter", 4],
		"love": ["dat_set", "binh_gom_lam"], "like": ["ruou_trai", "nhan", "vai", "fish_carp"], "hate": ["sap", "fiber"],
		"lines": {0: ["Hi! Mình là Khuê, vẽ gốm kiêm làm vlog. Đất sét chỗ bến này nung lên màu đẹp xỉu luôn.",
			"Bạn có đất sét thì mang qua, mình mua giá tốt. Cổ vật trùng thì mình đổi đồ gốm cho."],
			3: ["Lửa lò phải giữ đều cả đêm. Mất lửa một canh là hỏng cả mẻ, mà cũng hỏng luôn clip.",
			"Hồi nhỏ mình theo bà ngoại nặn con giống bán chợ Tết. Giờ mới hiểu bà kiên nhẫn cỡ nào."],
			6: ["Cái bình men lam bạn góp cho đình, mình ngắm hoài. Người xưa khéo tay thật.",
			"Lúc đầu mình về đây để quay cho có view. Giờ mình muốn quay cho thật."]}},
	"su_tinh": {"name": "Ông Từ Kha", "role": "người giữ Lăng Ông", "house": "", "near": true, "arrive": 1, "place": "mountain",
		"schedule": [[6, Vector2i(0, 1)], [9, Vector2i(-3, 2)], [12, Vector2i(3, 2)], [16, Vector2i(0, 2)], [20, "home"]],
		"look": [Color("c8a878"), Color("c88a3a"), Color("8a5a2a")], "birthday": ["spring", 8],
		"love": ["che_shan", "hoa_mai"], "like": ["mat_ong", "wild_yam", "sweet_potato", "chestnut", "quat"], "hate": ["ca_kho", "ruou_trai", "ruou_bap"],
		"lines": {0: ["Ông giữ Lăng Ông bốn mươi năm rồi, sáng nào cũng thắp hương, ngồi nhìn ra biển.",
			"Bàn thờ trước lăng nhận đồ cúng, có gì thì đổi lại cho cháu."],
			3: ["\"Ông cứu người trên biển. Người giữ biển cho con cháu Ông.\" Câu ấy ông nghe từ hồi còn để chỏm.",
			"Con Thuồng Luồng dưới Hang Băng ấy, người xưa bảo là rồng sông giận người phá rừng mà hóa ác."],
			6: ["Biển còn cá thì Ông còn về. Mười hai năm rồi ông chưa thấy lại cái lưng đen ngoài khơi.",
			"Người làm ruộng mà biết giữ đất, người đi biển mà biết giữ biển, là đủ."]}},
	"hai": {"name": "Hải", "role": "tình nguyện viên san hô, nghiên cứu dơi", "house": "", "near": true, "arrive_day": 12, "place": "ferry",
		"schedule": [[6, Vector2i(0, 0)], [9, Vector2i(3, 1)], [13, Vector2i(-2, 1)], [17, Vector2i(1, 0)], [20, "home"]],
		"look": [Color("1a1a24"), Color("3a8a9a"), Color("4a4a58")], "birthday": ["summer", 12],
		"love": ["fish_tom_hum", "fish_hong"], "like": ["fish_com", "fish_chim_den", "wild_berry", "mat_ong", "che_shan"], "hate": ["nuoc_mam", "coal"],
		"lines": {0: ["Tôi là Hải. Lặn khảo sát rạn ngoài Bãi Nam. Gần như chết hết rồi.",
			"Dơi ăn sâu, thụ phấn cho thanh long. Hang trên đồi nhà bạn từng có cả nghìn con."],
			3: ["Soi dơi thì dùng đèn đỏ. Đèn trắng làm chúng giật mình.",
			"San hô lớn một năm chưa được một đốt ngón tay. Phá thì một buổi sáng."],
			6: ["Hôm nay nước trong. Tôi thấy một đàn cá con nấp dưới khối đá mình thả.",
			"Bạn kiên nhẫn hơn tôi tưởng. Làm rạn cần đúng thứ đó."]}},
	# Biển Vàng choice B (Progress.story.bien_vang, "arrive_story"): Ông Quyền stays to run the
	# heritage mine with the cooperative (STAYERS, a friend without heart scenes, like the
	# townsfolk), and with him a miner and the tour's visitors (EXTRAS: a word, no friendship).
	# They wait at the mine's mouth on Thác Mây (NewcomerServices).
	"ong_quyen": {"name": "Ông Quyền", "role": "giám đốc Biển Vàng, quản lý mỏ di sản", "house": "", "near": true, "arrive_story": "B", "place": "thac",
		"schedule": [[7, Vector2i(0, 0)], [10, Vector2i(-3, 1)], [13, Vector2i(2, 1)], [17, Vector2i(0, 0)], [20, "home"]],
		"look": [Color("3a3a3a"), Color("f4f0e6"), Color("2a3a58")], "birthday": ["summer", 27],
		"love": ["iron_bar", "gold_bar"], "like": ["coal", "copper_bar", "ginger_tea", "com_nam", "bread"], "hate": ["fiber", "nuoc_mam"],
		"lines": {0: ["Tôi ở lại, nhưng làm theo cách của làng: mỏ nhỏ, hợp tác xã quản, không hút cát.",
			"Khách tour đội mũ, đeo đèn, đi theo Đạt. Ai vượt vạch vàng là tôi mời về."],
			3: ["Cha tôi bị đá đè gãy chân trong vụ sập năm ấy. Ông ra đi mà vẫn nhắc cái lò số ba.",
			"Tôi lớn lên tin rằng chỉ có công nghiệp mới cứu được làng nghèo. Giờ tôi không chắc nữa."],
			6: ["Hôm qua tôi dẫn một đoàn học sinh xuống lò. Một đứa hỏi: \"Ông của cháu đào ở đây hả?\" Tôi phải đứng lại một lúc.",
			"Cảm ơn cháu đã nói câu ấy ở đình. Không có điều kiện của làng, tôi đã làm hỏng thêm một vùng biển."]}},
	"tho_mo": {"name": "Anh Sơn", "role": "thợ mỏ hợp tác xã", "house": "", "near": true, "arrive_story": "B", "place": "thac",
		"schedule": [[6, Vector2i(0, 0)], [19, "home"]],
		"look": [Color("2a1a14"), Color("e07830"), Color("3a3a48")], "birthday": ["", 0],
		"love": [], "like": [], "hate": [],
		"lines": {0: ["Hợp tác xã chia ca, ai cũng có mũ, có đèn, có người canh khí. Hồi xưa đâu có vậy.",
			"Tour chiều nay kín chỗ rồi. Mai bạn ghé sớm nhé.",
			"Anh Đạt dặn: lò nào chưa chống xong thì dây vàng chăng ngang, không ai được qua."]}},
	"khach_du_lich": {"name": "Khách du lịch", "role": "khách tour mỏ di sản", "house": "", "near": true, "arrive_story": "B", "place": "thac",
		"schedule": [[9, Vector2i(0, 0)], [11, Vector2i(1, 1)], [15, Vector2i(-1, 0)], [17, "home"]],
		"look": [Color("c8a040"), Color("5aabde"), Color("f2e2b8")], "birthday": ["", 0],
		"love": [], "like": [], "hate": [],
		"lines": {0: ["Tụi mình đi xe từ Sài Gòn ra, nghe nói ở đây có mỏ cổ với cá Ông về!",
			"Hướng dẫn viên kể vụ sập năm xưa, cả đoàn im phăng phắc.",
			"Bạn ở làng này hả? Chỗ nào bán nước mắm ngon chỉ mình với."]}},
	# Townsfolk (TOWNSFOLK): the people of Thị trấn Long Hải, in town from story chapter 2 like the
	# bus. Same mechanism as the newcomers (Resident, schedule cells relative to their door), but
	# no heart scenes: friendship stops at GATE_HEARTS.
	"tai_xe_hung": {"name": "Chú Hùng", "role": "tài xế xe buýt", "house": "", "near": true, "arrive": 2, "place": "long_hai", # LongHaiDB.BUS_CHAPTER
		"schedule": [[7, Vector2i(2, -1)], [12, Vector2i(4, 0)], [13, Vector2i(2, -1)], [19, "home"]],
		"look": [Color("2a2a2a"), Color("3a6aa8"), Color("3a3a48")], "birthday": ["spring", 3],
		"love": ["fish_carp", "ruou_trai"], "like": ["ginger_tea", "bread", "corn", "com_nam"], "hate": ["fiber", "stone"],
		"lines": {0: ["Chú chạy tuyến Vĩnh Hy – Long Hải hai chục năm rồi. Hồi trước chở cả gánh cá, giờ chở toàn người đi chợ.",
			"Xe chạy từ bảy giờ sáng tới bảy giờ tối, đừng lỡ chuyến cuối nghe. Lỡ là cuốc bộ về đó."],
			3: ["Cháu mua vé là chú nhớ mặt liền. Người làng mình ít khi lên huyện, cháu lên đều là quý.",
			"Dạo này khách lên xe mang theo cả bao hạt giống. Chợ huyện bán đủ thứ trái mùa."],
			6: ["Có hôm chú chạy chuyến không một ai, vậy mà vẫn chạy. Giờ thì ghế nào cũng có người.",
			"Cháu về làng đúng lúc. Cái xe này cũng đỡ buồn từ ngày có cháu đi lại."]}},
	"chi_ngoc": {"name": "Chị Ngọc", "role": "bán hạt giống chợ huyện", "house": "", "near": true, "arrive": 2, "place": "long_hai",
		"schedule": [[6, Vector2i(3, 2)], [10, Vector2i(-3, 2)], [12, Vector2i(3, 2)], [13, "home"]],
		"look": [Color("3a2418"), Color("5aa86a"), Color("5a4a3a")], "birthday": ["summer", 17],
		"love": ["pumpkin", "melon"], "like": ["strawberry", "tomato", "corn", "mat_ong"], "hate": ["coal", "nuoc_mam"],
		"lines": {0: ["Chợ huyện có đủ thứ hạt, trái mùa cũng có. Em nhập từ nhà kính trên tỉnh.",
			"Chị bán hạt giống ba đời rồi. Hạt nào chị cũng thử nảy mầm trước khi bán."],
			3: ["Em trồng được vụ nào ngon thì mang lên bán cho chợ nhé, chị thu giá hơn trong làng.",
			"Cây giống mùa này đang đắt hàng. Ai cũng muốn trồng vải, nhãn cho kịp mùa."],
			6: ["Hạt em bán cho cô Mai ngoài làng đều từ nhà chị mà ra đó. Giờ thì em mua trực tiếp luôn.",
			"Có em, chợ huyện đông khách hẳn. Cảm ơn em đã lên chợ đều."]}},
	"anh_phat": {"name": "Anh Phát", "role": "chủ tiệm điện máy", "house": "", "near": true, "arrive": 2, "place": "long_hai",
		"schedule": [[8, Vector2i(3, 2)], [12, Vector2i(-3, 2)], [14, Vector2i(3, 2)], [18, "home"]],
		"look": [Color("1a1a24"), Color("c8c8d8"), Color("4a4a58")], "birthday": ["fall", 15],
		"love": ["fish_golden", "ruou_bap"], "like": ["ginger_tea", "bread", "coal", "mat_ong"], "hate": ["fiber", "wild_berry"],
		"lines": {0: ["Tiệm anh bán máy làm sẵn, khỏi mất công đi gom gỗ gom đá. Có công thức mới mua được nhé.",
			"Làng mình làm gì cũng thủ công. Anh thì tin có máy là đỡ khổ."],
			3: ["Em ủ rượu, làm mắm, sấy cá đều có máy hết. Cứ nói là anh tìm hàng cho.",
			"Máy nào anh cũng chạy thử trước khi bày bán, đừng lo."],
			6: ["Có người hỏi anh bán điện thoại thông minh không. Anh bán máy chứ có phải tiệm điện thoại đâu.",
			"Em về làng làm ăn thật à? Anh thấy em hợp, tiệm anh có thêm khách quen."]}},
	"co_thu": {"name": "Cô Thu", "role": "nhân viên bưu điện", "house": "", "near": true, "arrive": 2, "place": "long_hai",
		"schedule": [[8, Vector2i(3, 2)], [12, Vector2i(-3, 2)], [13, Vector2i(3, 2)], [17, "home"]],
		"look": [Color("5a3a2a"), Color("e8a8b8"), Color("3a3a58")], "birthday": ["winter", 25],
		"love": ["che_shan", "keo_lac"], "like": ["ginger_tea", "sweet_potato", "mat_ong", "bread"], "hate": ["coal", "stone"],
		"lines": {0: ["Bưu điện nhỏ thôi nhưng thư nào cũng tới nơi. Em muốn gửi gì cho mẹ thì cầm trên tay rồi bấm vào cửa.",
			"Mỗi tuần gửi được một món, tem ba chục. Quy định của huyện, cô không đặt ra đâu."],
			3: ["Thư của mẹ em gửi tới là cô nhận ra liền, nét chữ nghiêng nghiêng. Cô đưa tận tay cho em đấy.",
			"Ai xa nhà cũng nôn nao đợi thư. Cô làm nghề này hai mươi năm, hiểu cảm giác đó lắm."],
			6: ["Có hôm cô thấy em đứng lâu trước hòm thư. Mẹ em chắc nhớ em lắm.",
			"Hôm nào về làng em gửi lời hỏi thăm bà con giúp cô. Cô cũng quê gốc Vĩnh Hy đó."]}},
}
## Newcomers: friends once they have come (Progress.arrived), not in the town crowd.
const NEWCOMERS: Array[String] = ["thay_luc", "chi_thoa", "su_tinh", "hai"]
## The people of Thị trấn Long Hải (LongHaiServices.residents): friends from story chapter 2, but
## with no heart scenes (they are not NEWCOMERS, which must each have five), so their friendship
## stops at GATE_HEARTS.
const TOWNSFOLK: Array[String] = ["tai_xe_hung", "chi_ngoc", "anh_phat", "co_thu"]
## Who stays after the village's choice on Biển Vàng (a friend, no heart scenes).
const STAYERS: Array[String] = ["ong_quyen"]
## Faces at the heritage mine after choice B: a word when spoken to, nothing more.
const EXTRAS: Array[String] = ["tho_mo", "khach_du_lich"]
const VILLAGER_ORDER: Array[String] = ["ong_ba", "ba_sau", "chu_tu", "co_lan", "anh_bay", "be_na", "ong_nam", "co_hanh"]

## What the 6-heart scenes hand over (put in the bag when the scene starts).
const HEART_GIFTS := {
	"ong_ba": ["non_la", 1], "ba_sau": ["keo_lac", 5], "chu_tu": ["copper_ore", 5], "co_lan": ["canh_chua", 3],
	"anh_bay": ["hop_go", 1], "be_na": ["buc_tranh", 1], "ong_nam": ["luoi_cau_dong", 1], "co_hanh": ["so_tay", 1],
	"thay_luc": ["cao_sam", 2], "chi_thoa": ["binh_gom", 1], "su_tinh": ["che_shan", 5], "hai": ["fish_hong", 2],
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
	["", "Trống chiêng vang lên. Cả Làng Vĩnh Hy tụ trước đình, mái ngói mới đỏ au dưới nắng, gió biển thổi cờ phần phật."],
	["ong_ba", "Bà con ơi! Hôm nay đình làng mình khánh thành, sau bao nhiêu năm dột nát."],
	["ba_sau", "Xôi gấc nóng đây, mời cả làng! Hôm nay cô Mai không lấy tiền ai hết."],
	["chu_tu", "Tấm biển đồng này tôi rèn ba đêm. Treo lên cho thẳng."],
	["", "Bé Na gõ trống thùng thùng, lũ trẻ reo hò chạy quanh sân đình."],
	["ong_nam", "Hồi tôi bằng tuổi con Na, đình cũng đẹp thế này. Tưởng không bao giờ thấy lại."],
	["co_lan", "Tối nay quán Tùng mở tiệc, ăn bao nhiêu cũng được. Ai trả tiền thì... tính sau!"],
	["ong_ba", "Công này trước hết là của cháu nó, người về làm đất nhà ông Bảy trên đồi. Cả làng cảm ơn cháu!"],
	["", "Mọi người vỗ tay. Bà Thào cắt dải lụa đỏ trước cửa đình. Đình làng đã được trùng tu."],
]

const HEART_EVENTS := {
	"hai": {
		3: [["", "Tối. Hải ngồi trước cửa hang dơi, tay cầm một chiếc đèn pin bọc giấy kính đỏ."], ["hai", "Bạn cầm thử. Soi lên trần, đừng soi thẳng vào mắt chúng."],
			["hai", "Bảy con. Tháng trước là năm. Ghi lại đi, số liệu nhỏ cũng là số liệu."]],
		6: [["hai", "Mai nước lặng. Bạn lặn cùng tôi ra rạn không?"], ["", "Dưới nước, rạn san hô trắng bệch như xương, chỉ vài con cá nhỏ lượn qua."],
			["hai", "Đây là rạn chết. Nhớ lấy hình dạng của nó, để sau này còn biết nó đã sống lại thế nào."]],
		9: [["", "Hải ngồi trên mỏm đá, nhìn ra biển rất lâu."], ["hai", "Làng cũ của tôi cũng có rạn. Người ta đánh cá bằng mìn, một mùa là hết."],
			["hai", "Tôi đi khắp nơi dựng rạn. Mỗi rạn sống lại, tôi thấy nợ làng cũ vơi đi một chút."]]},
	"thay_luc": {
		3: [["", "Lan Anh ngồi trước quầy thuốc, ghi sổ khám bệnh."], ["thay_luc", "Ông Năm huyết áp cao mà cứ đòi uống rượu ngâm. Bạn nói giúp tôi đi, ông ấy nghe bạn hơn."],
			["thay_luc", "Tôi không tin bùa, không tin số. Nhưng tôi tin người ta chịu nghe nhau."]],
		6: [["thay_luc", "Mấy hôm nay bạn làm lụng nhiều, mắt thâm cả rồi."], ["", "Lan Anh gói cho bạn hai gói cao sâm."],
			["thay_luc", "Uống lúc mệt. Đừng để dành tới hết hạn đấy, đây là chỉ định của bác sĩ."]],
		9: [["", "Trời mưa. Lan Anh ngồi cầm một tờ giấy, gấp rồi lại mở."], ["thay_luc", "Giấy báo hết nghĩa vụ. Hồi mới về tôi mong nó từng ngày."],
			["thay_luc", "Giờ cầm nó trên tay, tôi lại không biết nên vui hay buồn."]]},
	"chi_thoa": {
		3: [["", "Khuê đang chuốt một chiếc bình trên bàn xoay, điện thoại dựng bên cạnh."], ["chi_thoa", "Bạn thử không? Tay ướt, giữ đều, đừng ấn mạnh. Mình quay lại nha!"],
			["", "Chiếc bình của bạn méo một bên. Khuê cười to."], ["chi_thoa", "Mẻ đầu của mình còn méo hơn. Clip này chắc lên xu hướng."]],
		6: [["chi_thoa", "Mẻ này ra lò đẹp nhất năm. Mình để cho bạn một cái."], ["", "Chiếc bình men nâu còn ấm hơi lò."],
			["chi_thoa", "Cắm hoa hay để không cũng đẹp. Cái này không quay, tặng thật."]],
		9: [["", "Đêm nung gốm. Khuê ngồi canh lửa, bạn ngồi cạnh. Điện thoại tắt."], ["chi_thoa", "Mình hay sợ ở lâu một chỗ. Ở lâu là phải gắn bó, mà gắn bó thì phải chịu mất."],
			["chi_thoa", "Mình về đây vì nghe nói đất sét tốt. Giờ thì mình ở vì người ở đây tốt."]]},
	"su_tinh": {
		3: [["", "Sương sớm phủ kín mặt biển dưới chân núi."], ["su_tinh", "Cháu dậy sớm vậy. Ngồi uống chén trà với ông."],
			["su_tinh", "Ngày xưa sáng nào cũng thấy cá Ông phun nước ngoài kia. Giờ chỉ còn sương."]],
		6: [["su_tinh", "Ông hái được ít chè búp, cháu mang về."], ["su_tinh", "Pha nước thứ hai mới thơm. Nước đầu để tráng chén, như người đi biển cúng Ông trước khi ra khơi."]],
		9: [["", "Hoàng hôn trên núi. Ông Từ Kha quét lá trước sân lăng."], ["su_tinh", "Truyền thuyết kể Ông cứu ngư dân trong bão, đưa ghe vào bờ rồi kiệt sức mà dạt vào bãi."],
			["su_tinh", "Người làng chôn cất Ông, giữ xương Ông trong lăng. Bốn mươi năm rồi, ông vẫn thắp hương mỗi sáng."]]},
	"ong_ba": {
		3: [["", "Bà Thào đứng trước trại gà, tay cầm cuốn sổ cũ."], ["ong_ba", "Cháu lại đây. Đây là sổ ghi tên những người đăng ký chương trình \"Về Làng\"."],
			["ong_ba", "Ba năm nay chỉ có mỗi tên cháu. Bà mừng vì đất trên đồi lại xanh."]],
		6: [["ong_ba", "Cháu này, làng họp rồi: từ nay cháu là người Làng Vĩnh Hy."],
			["", "Bà Thào bắt tay bạn thật chặt. Cô Mai đứng cạnh cười hiền."], ["ong_ba", "Có việc gì khó cứ tìm bà."],
			["ong_ba", "Cầm lấy chiếc nón lá này. Người Làng Vĩnh Hy ra đồng, xuống bến, ai cũng có một chiếc."]],
		9: [["", "Chiều muộn, Bà Thào ngồi một mình nhìn ra biển."], ["ong_ba", "Bà già rồi. Làng cần người trẻ đứng ra lo việc chung."],
			["ong_ba", "Bà muốn hỏi cháu: mai này cháu giúp bà giữ lấy Làng Vĩnh Hy nhé?"], ["", "Bạn gật đầu. Bà Thào cười, mắt rưng rưng."]]},
	"ba_sau": {
		3: [["ba_sau", "Cháu ơi, cô có gói hạt giống cũ lắm, từ hồi cô còn con gái."], ["ba_sau", "Cô cất mãi không nỡ gieo. Giờ thấy cháu chăm vườn, cô yên tâm rồi."],
			["", "Cô Mai kể chuyện mùa màng ngày xưa tới tận trưa."]],
		6: [["ba_sau", "Thằng con cô đi Hàn ba năm rồi. Tết nào cũng hẹn về, rồi lại thôi."], ["ba_sau", "Có con bé Na, có cháu nữa, cô thấy đỡ trống trải."],
			["", "Cô Mai dúi vào tay bạn một gói kẹo lạc, nhất định không cho từ chối."]],
		9: [["ba_sau", "Cháu ngồi đây với cô chút. Cô kể cháu nghe chuyện cái tiệm này."], ["ba_sau", "Chồng cô dựng nó bằng tay, từng tấm ván ghe cũ một."],
			["ba_sau", "Cô dặn rồi: sau này nhà cô có gì, cũng có phần của cháu."], ["", "Cô Mai nắm tay bạn thật lâu."]]},
	"chu_tu": {
		3: [["", "Tiếng búa của Ông Lực vang khắp xóm."], ["chu_tu", "Lại xem. Lưỡi rìu phải tôi ba lần nước mới bền."],
			["chu_tu", "Rèn cái gì cũng vậy. Làm ẩu một lần là người ta khổ cả đời."]],
		6: [["chu_tu", "Hồi trẻ ông xuống mỏ. Làm dưới quyền một ông cai cẩn thận nhất làng."], ["chu_tu", "Rồi mỏ sập. Ông lên bờ, cầm búa, không xuống nữa."],
			["", "Ông Lực im lặng nhìn ngọn lửa một lúc lâu."],
			["chu_tu", "Đây. Mấy cục quặng đồng tốt nhất ông để dành. Cầm mà rèn đồ."]],
		9: [["", "Lò rèn đỏ lửa giữa đêm. Ông Lực đang rèn một thứ gì đó rất cẩn thận."], ["chu_tu", "Xong. Cái móc treo nón, cho nhà cháu."],
			["chu_tu", "Ông không giỏi nói. Có những chuyện ông nợ người ta ba mươi năm chưa nói được."], ["chu_tu", "Rồi sẽ nói. Không phải hôm nay."]]},
	"co_lan": {
		3: [["co_lan", "Em nếm thử nồi canh chua này coi, anh nấu bằng cà chua nhà em đó."], ["", "Canh chua thơm lừng, chua ngọt vừa miệng."],
			["co_lan", "Ngon hả? Vậy từ nay quán anh có món mới: canh chua vườn đồi! Giá hữu nghị, khách thì... chưa có."]],
		6: [["co_lan", "Nói em nghe, anh vay ngân hàng sửa homestay, giờ khách không tới. Tháng nào cũng lo."], ["co_lan", "Ờ mà thôi, buồn để mai buồn. Hôm nay có em ghé là vui rồi."],
			["co_lan", "Có em, quán anh ấm cúng hơn nhiều."],
			["co_lan", "Mang mấy tô canh chua về mà ăn cho khỏe nghe em."]],
		9: [["co_lan", "Hôm nay quán đóng cửa sớm. Anh nấu một mâm, mời Bé Na với em."], ["", "Ba người ăn cơm, nói chuyện tới khuya. Tùng kể chuyện cười, lần này không ai thấy anh giấu buồn."],
			["co_lan", "Từ nay em cứ coi quán này như bếp nhà mình nghe em."]]},
	"anh_bay": {
		3: [["anh_bay", "Anh chị nhìn cái ghế này coi, gỗ thông trong rừng đó."], ["anh_bay", "Em định làm cho đủ ghế quanh đài phun nước, để người già có chỗ ngồi."],
			["", "Đạt cười, tay vẫn đều đều bào gỗ. Trên bàn còn mở một quyển giáo trình mỏ."]],
		6: [["anh_bay", "Ba em hồi trước làm thợ mỏ, bị thương lúc mỏ sập. Từ đó nhà em thôi nhắc chuyện mỏ."], ["anh_bay", "Em đi học mỏ là để làm cho đúng. Mà Ông Lực cứ nhìn em như nhìn ma."],
			["", "Đạt đưa bạn một chiếc hộp gỗ nhỏ khắc hình con cá."]],
		9: [["anh_bay", "Em làm xong rồi nè: dãy ghế quanh đài phun nước, đủ cho cả làng."], ["anh_bay", "Cái ghế đầu tiên em khắc tên anh chị lên đó."],
			["", "Trên lưng ghế có dòng chữ khắc nhỏ: \"Người bạn của Làng Vĩnh Hy\"."]]},
	"be_na": {
		3: [["be_na", "Anh chị ơi, em bắt được con bướm vàng nè! Ủa... nó bay mất rồi."], ["", "Bé Na chạy lon ton quanh đài phun nước."],
			["be_na", "Mai anh chị dẫn em đi bắt bướm ở nông trại nha! Nhưng mà đừng đi gần cái hang."]],
		6: [["be_na", "Em vẽ tặng anh chị nè: nông trại, con gà, anh chị đang tưới cây, với... một con dơi nhỏ xíu."], ["", "Bức tranh nguệch ngoạc nhưng rực rỡ sắc màu."],
			["be_na", "Con dơi em vẽ nhỏ để nó không dọa ai hết!"]],
		9: [["be_na", "Anh chị ơi, hôm nay cô Hạnh cho cả lớp viết về người mình thương nhất."], ["be_na", "Em viết về cô Mai, về ông Năm... với anh chị nữa!"],
			["", "Bé Na đọc to bài văn. Cả quán Tùng vỗ tay rộn ràng."]]},
	"ong_nam": {
		3: [["", "Ông Năm giật cần, một con cá quẫy nước trắng xóa dưới chân bến."], ["ong_nam", "Thấy chưa! Ngồi đủ lâu thì cá tự tìm tới."],
			["ong_nam", "Cháu ngồi xuống đây. Câu cá là học cách chờ đợi."]],
		6: [["ong_nam", "Năm xưa bão lớn, ghe ông lật ngoài khơi. Ông ôm mạn ghe trôi cả đêm."], ["ong_nam", "Sáng ra thấy cái lưng đen to như hòn đảo nổi bên cạnh. Ông về được tới bờ."],
			["ong_nam", "Biển cho mình cá, cũng có lúc lấy đi nhiều thứ. Phải biết ơn mà sống."],
			["", "Ông Năm trao cho bạn một lưỡi câu đồng sáng bóng."],
			["ong_nam", "Cứ để nó trong túi mỗi lần đi câu, không cần buộc vào cần. Cá quý nó tự tìm tới."]],
		9: [["ong_nam", "Sáng nay ông thấy một con cá tầm vàng quẫy ngoài vịnh Vĩnh Hy."], ["ong_nam", "Cả đời ông chưa câu được nó. Ông nghĩ cháu sẽ làm được."],
			["ong_nam", "Nếu có ngày đó, nhớ kể ông nghe nhé."], ["", "Ông Năm nhìn mặt nước, cười hiền như trẻ nhỏ."]]},
	"co_hanh": {
		3: [["", "Tiếng trẻ con đọc bài vang ra từ điểm trường."], ["co_hanh", "Bạn nghe không? Hôm nay tụi nhỏ học bài về mùa màng, có nhắc nông trại của bạn đó."],
			["co_hanh", "Tụi nhỏ còn bảo lớn lên muốn trồng dưa lưới giống bạn."]],
		6: [["co_hanh", "Mình từng muốn lên thành phố dạy học. Nhưng điểm trường mà thiếu cô là đóng cửa."], ["co_hanh", "Nhìn làng mình đổi khác từng ngày, mình biết mình chọn đúng."],
			["", "Cô Hạnh tặng bạn một cuốn sổ tay bìa hoa cúc."]],
		9: [["co_hanh", "Điểm trường vừa có thêm ba em nhỏ, bố mẹ đi làm xa giờ về lại làng."], ["co_hanh", "Các em bảo nghe nói Làng Vĩnh Hy giờ khác lắm, trên đồi có nông trại xanh tốt."],
			["co_hanh", "Bạn biết không, chính bạn làm làng mình đổi khác đó."], ["", "Cô Hạnh mỉm cười, nắng chiều rọi qua ô cửa lớp."]]},
}

const GIFT_REPLIES := {
	"love": "Ôi, đúng thứ %s thích nhất! Cảm ơn nhiều lắm!",
	"like": "Cảm ơn nha, %s thích cái này.",
	"neutral": "Cảm ơn, %s nhận nhé.",
	"hate": "Ờ... %s không thích cái này lắm.",
}

## Vietnamese festivals: the town gathers in the square during `hours` (the flags hang all
## day). Talking to the host (Bà Thào, ong_ba) gives `reward` once a year. `game` is the festival's
## activity (scenes/npc/festival_games.gd); `prize` is won by reaching `goal` in it.
## Weather is always fine on festival days.
const FESTIVALS := [
	{"id": "tet", "season": "spring", "day": 1, "name": "Tết Nguyên Đán", "hours": [9, 15],
		"info": "Chúc mừng năm mới! Đi xông đất, chào bà con để nhận lì xì; quầy bầu cua mở ở quảng trường.",
		"reward": ["banh_chung", 2], "game": "bau_cua"},
	{"id": "ra_khoi", "season": "spring", "day": 6, "name": "Lễ Ra Khơi", "hours": [6, 12],
		"info": "Ghe trong làng ra biển chuyến đầu năm, cả làng cúng ở bến cầu trời yên biển lặng. Từ hôm nay tiệm cá bán mồi tôm Ra Khơi. Thi nhặt cá nhảy khỏi lưới trên quảng trường!",
		"reward": ["ca_kho", 2], "game": "nets", "goal": 12, "prize": ["moi_ra_khoi", 10]},
	{"id": "thanh_minh", "season": "spring", "day": 13, "name": "Tết Thanh Minh", "hours": [9, 15],
		"info": "Tiết Thanh Minh, gió biển dịu lại, cả làng dạo xuân ăn bánh trôi. Thi tìm bánh trôi giấu quanh làng!",
		"reward": ["banh_troi", 3], "game": "hunt", "goal": 10, "prize": ["strawberry_seed", 10]},
	{"id": "ram_thang_gieng", "season": "spring", "day": 15, "name": "Rằm Tháng Giêng", "hours": [17, 23],
		"info": "Rằm tháng Giêng, cả làng thả hoa đăng trên mặt nước cầu cho người đi biển. Ông Từ Kha kể một đoạn truyền thuyết Cá Ông.",
		"reward": ["hoa_dang", 5], "game": "hoa_dang", "goal": 5, "prize": ["banh_troi", 3], "legend": true},
	{"id": "hoi_dieu", "season": "spring", "day": 24, "name": "Hội Diều Bãi Nam", "hours": [9, 16],
		"info": "Gió nồm thổi, cả làng thả diều. Chạy đón những cơn gió trên quảng trường cho diều lên thật cao!",
		"reward": ["banh_troi", 2], "game": "kite", "goal": 10, "prize": ["dieu_giay", 1]},
	{"id": "doan_ngo", "season": "summer", "day": 5, "name": "Tết Đoan Ngọ", "hours": [7, 13],
		"info": "Mồng 5 tháng 5, ăn hoa quả giết sâu bọ! Thi bắt sâu trên quảng trường, không cần thuốc, không hại dơi.",
		"reward": ["ruou_nep", 2], "game": "bugs", "goal": 12, "prize": ["melon_seed", 5]},
	{"id": "cau_ngu", "season": "summer", "day": 16, "name": "Lễ Cầu Ngư", "hours": [7, 14],
		"info": "Lễ lớn nhất của làng biển: hát bả trạo, cúng Cá Ông cầu biển yên cá nhiều. Mang một con cá ra đình dâng Ông.",
		"reward": ["ca_kho", 2], "game": "offer"},
	{"id": "vu_lan", "season": "summer", "day": 26, "name": "Lễ Vu Lan", "hours": [17, 23],
		"info": "Rằm tháng Bảy, mùa báo hiếu. Nhận đèn hoa đăng rồi về thả trên mặt nước ở nông trại, nhớ ông bà và những người đi biển không về.",
		"reward": ["hoa_dang", 5], "game": "hoa_dang", "goal": 5, "prize": ["banh_troi", 3]},
	{"id": "trung_thu", "season": "fall", "day": 15, "name": "Tết Trung Thu", "hours": [18, 23],
		"info": "Rằm tháng Tám, lũ trẻ rước đèn phá cỗ cùng cô Hạnh. Giải câu đố trên các lồng đèn quanh quảng trường!",
		"reward": ["banh_trung_thu", 2], "game": "riddles", "goal": 5, "prize_gold": 500},
	{"id": "ong_tao", "season": "winter", "day": 23, "name": "Tiễn Ông Táo", "hours": [9, 15],
		"info": "23 tháng Chạp tiễn ông Công ông Táo về trời, Bà Thào nói đôi lời về một năm của làng. Mang cá chép thả ở đài phun nước.",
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

## The Cá Ông legend, one part each Rằm Tháng Giêng (year 1, 2, 3 and on), told by Ông Từ Kha
## (su_tinh) once the host has handed out the lanterns: [speaker ("" = narration), line].
const LEGEND := [
	[["", "Đèn hoa đăng lấp lánh trôi trên mặt nước. Ông Từ Kha ngồi xuống bậc đá, cả làng lặng đi."],
		["su_tinh", "Ngày xưa có một trận bão lớn. Ghe làng mình còn ngoài khơi, sóng cao hơn mái đình."],
		["su_tinh", "Giữa đêm, một cái lưng đen to như hòn đảo nổi lên cạnh mạn ghe. Ông đỡ ghe, rẽ sóng, đưa từng chiếc vào bờ."],
		["su_tinh", "Sáng ra trời yên, không thiếu một người. Từ đó làng gọi là Ông, Cá Ông. Rằm năm sau ông kể tiếp."]],
	[["su_tinh", "Năm ấy Ông dạt vào bãi, kiệt sức sau một mùa cứu người."],
		["su_tinh", "Người làng khiêng Ông lên mỏm đá, chôn cất như chôn người thân, rồi dựng lăng thờ."],
		["su_tinh", "Các cụ dặn: Ông chỉ về khi biển còn cá cho con của Ông. Biển hết cá thì Ông không về nữa."]],
	[["su_tinh", "Đoạn cuối, ông giữ lâu lắm rồi. Giờ thì cháu nghe được."],
		["su_tinh", "Ông không phải thần. Ông về khi người ta biết giữ biển cho con cháu Ông, và cho con cháu mình."],
		["", "Không ai nói gì. Chỉ có tiếng sóng và những ngọn đèn trôi xa."]],
]


## The part of the legend told at Rằm Tháng Giêng of `year`.
static func legend(year: int) -> Array:
	return LEGEND[clampi(year, 1, LEGEND.size()) - 1]


## Absolute day of festival `id` in year 1 (0 if there is none).
static func festival_day(id: String) -> int:
	for f: Dictionary in FESTIVALS:
		if f.id == id:
			return GameTime.SEASONS.find(f.season) * GameTime.DAYS_PER_SEASON + f.day
	return 0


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
	"hai": {
		8: [["", "Ghe ra tới Bãi Nam. Khối rạn đầu tiên treo lủng lẳng bên mạn."], ["hai", "Thả từ từ. Để nó nằm đúng chỗ cát chắc."],
			["", "Khối đá chìm xuống, bọt nước sủi lên. Hải lặng người nhìn theo."], ["hai", "Cái đầu tiên bao giờ cũng khó nhất. Cảm ơn bạn."]],
		10: [["hai", "Tôi vừa lặn. Có một mảng san hô non bám lên khối rạn của mình."], ["hai", "Theo lệ, người tìm thấy được đặt tên. Tôi đặt theo tên bạn."],
			["", "Hải ghi tên bạn vào sổ khảo sát, nét chữ cẩn thận hơn mọi ngày."]]},
	"thay_luc": {
		8: [["thay_luc", "Đi với tôi lên núi một chuyến. Trạm hết dược liệu, mà tôi không biết sâm mọc ở đâu."], ["", "Hai người đi tới trưa, Lan Anh ghi chép từng cây bạn chỉ."],
			["thay_luc", "Đừng nhổ hết. Để lại cây mẹ, năm sau còn có. Cái này tôi học được từ làng, không phải từ trường."]],
		10: [["thay_luc", "Tôi gửi đơn rồi. Xin ở lại trạm y tế xã, không về Hà Nội nữa."], ["thay_luc", "Đừng nhìn tôi như thế. Tôi tính kỹ rồi, đây là quyết định có cơ sở."],
			["", "Lan Anh quay đi, nhưng bạn vẫn kịp thấy cô cười."]]},
	"chi_thoa": {
		8: [["chi_thoa", "Mình nặn tặng bạn cái này."], ["", "Một con trâu đất nhỏ, đứng cạnh một người đội nón lá."],
			["chi_thoa", "Bạn với con trâu của bạn đó. Nhìn có giống không?"]],
		10: [["", "Khuê mở laptop, trên màn hình là một đoạn phim dài về Làng Vĩnh Hy: ghe về bến, lò rèn, đàn trẻ ở điểm trường."], ["chi_thoa", "Phim tài liệu thật đấy, không phải clip câu view. Mình sẽ đặt tên nó theo nông trại của bạn."],
			["chi_thoa", "Mình định ở lại. Lần đầu tiên mình không sợ chữ \"ở lại\"."]]},
	"su_tinh": {
		8: [["su_tinh", "Đêm rằm, cháu ở lại nghe ông kể nốt đoạn truyền thuyết."], ["", "Trăng lên khỏi mặt biển, sáng cả con đường bạn đã góp sửa."],
			["su_tinh", "Ông chỉ về khi biển có cá cho con cháu của Ông. Người giữ biển, thì Ông giữ người."]],
		10: [["su_tinh", "Ông có cây đa nhỏ ươm từ hạt của cây đa trên nông trại cháu."],
			["su_tinh", "Trồng nó ở sân này, nhìn ra biển. Trăm năm sau, người lên núi sẽ ngồi dưới bóng nó mà đợi Ông về."],
			["", "Hai người cùng vun đất quanh gốc cây non."]]},
	"ong_ba": {
		8: [["", "Bà Thào mở cuốn sổ cũ ra giữa quảng trường."], ["ong_ba", "Cháu xem này, bà ghi tên những người đã góp công cho làng, từ đời các cụ."],
			["ong_ba", "Trang mới nhất, bà vừa ghi tên cháu vào, ngay dưới tên ông Bảy."]],
		10: [["ong_ba", "Cháu ngồi đây. Hôm nay bà không nói chuyện làng, bà nói chuyện cháu."],
			["ong_ba", "Ngày ấy cả làng quay lưng với nhà ông Bảy, bà cũng không đứng ra nói một câu. Bà nợ ông ấy."],
			["", "Bà Thào vỗ vai bạn, rồi quay đi lau vội khóe mắt."]]},
	"ba_sau": {
		8: [["ba_sau", "Cháu ơi, cô dạy cháu làm mứt gừng nhé. Công thức này cô chưa dạy ai ngoài con bé Na."],
			["", "Cả buổi chiều, gian bếp sau tiệm thơm mùi gừng và đường."], ["ba_sau", "Tết năm nay, cháu làm một hũ đem biếu Bà Thào nghe chưa."]],
		10: [["ba_sau", "Thằng con cô gọi về rồi. Nó nói năm sau về hẳn, mở xưởng với thằng Đạt."],
			["ba_sau", "Nó bảo đọc tin làng trên mạng, thấy làng sống lại nên mới dám về. Cô biết nhờ ai."],
			["", "Cô Mai đưa bạn chiếc chìa khóa tiệm, buộc sợi chỉ đỏ: \"Bữa nào cô mệt, cháu trông tiệm giùm cô.\""]]},
	"chu_tu": {
		8: [["chu_tu", "Cầm búa thử. Không phải vậy, để sức nặng của búa làm việc."],
			["", "Ông Lực chỉ cho bạn từng nhát búa, tới khi thanh sắt đỏ thành một chiếc đinh đóng ghe."], ["chu_tu", "Được. Có tay nghề rồi. Giống ông ngoại cháu."]],
		10: [["chu_tu", "Cái lò này ông giữ ba mươi năm. Ông không có con."], ["chu_tu", "Mẹ cháu hồi xưa hay ngồi chỗ cháu đang ngồi, xem ông rèn. Nó cãi giỏi lắm, giỏi hơn ông Bảy."],
			["chu_tu", "Sau này ông không cầm búa nổi, cháu ghé đốt lò giùm ông vài bữa."],
			["", "Ông Lực nói xong thì quay đi đập sắt, tiếng búa vang hơn mọi ngày."]]},
	"co_lan": {
		8: [["co_lan", "Em ơi, tháng này anh trả được nợ ngân hàng một kỳ rồi! Khách homestay về, có người còn đặt phòng tận Tết."], ["co_lan", "Anh tính mở bếp cộng đồng, ai đói cứ vào. Lỗ thì anh lại kể chuyện cười."],
			["", "Tùng cười mà mắt đỏ hoe."]],
		10: [["", "Quán Tùng treo đèn lồng, bếp cộng đồng mở ngày đầu, cả làng ngồi kín sân."], ["co_lan", "Hôm nay đông đủ rồi. Mà thiếu em là chưa đủ."],
			["co_lan", "Em ngồi vô đây, ghế này từ nay là ghế của em."]]},
	"anh_bay": {
		8: [["anh_bay", "Anh chị biết không, hôm qua Ông Lực gọi em vào lò, đưa em xem cuốn sổ cũ ghi mốc an toàn trong mỏ."], ["anh_bay", "Ông bảo: \"Học thì học cho đến nơi. Đừng để ai phải đào vượt mốc nữa.\""],
			["", "Đạt gãi đầu, cười ngượng mà mắt sáng rỡ."]],
		10: [["anh_bay", "Em dựng cho anh chị cái chòi nhỏ trên đồi nhìn ra biển nhé. Gỗ em để dành lâu rồi."],
			["anh_bay", "Để mai mốt anh chị có chỗ ngồi nghỉ, ngó ra biển mà nhớ tới anh em mình."],
			["", "Đạt đã đo đất từ hôm nào, chỉ chờ bạn gật đầu."]]},
	"be_na": {
		8: [["be_na", "Anh chị ơi! Em được lên lớp rồi, cô Hạnh khen em đọc giỏi nhất lớp!"], ["be_na", "Em còn đếm được hai mươi con dơi trong hang luôn! Em không sợ nữa!"],
			["", "Bé Na giơ cuốn sổ, trong đó ghi chi chít số dơi mỗi ngày."]],
		10: [["be_na", "Cô Mai hỏi ai dạy em biết tên mấy loài cá với dơi vậy."], ["be_na", "Em nói: anh chị ở nông trại đó!"],
			["be_na", "Cô Mai bảo phải cảm ơn anh chị. Nên em... ôm anh chị một cái nha!"], ["", "Bé Na ôm chầm lấy bạn rồi chạy biến đi."]]},
	"ong_nam": {
		8: [["ong_nam", "Năm nay nước trong lắm. Cá về gần bờ như hồi ông còn trẻ."], ["ong_nam", "Ông nghĩ là nhờ có người chăm đất trên đồi, cát không trôi xuống biển, biển nó cũng vui lây."],
			["", "Ông Năm thả con cá nhỏ vừa câu được về lại biển."]],
		10: [["ong_nam", "Cháu cầm lấy cây cần này. Cần trúc của ông, đi với ông sáu mươi năm rồi."],
			["ong_nam", "Ông câu đủ rồi. Giờ ông ngồi coi cháu câu là vui."], ["", "Cây cần nhẵn bóng vì tay người cầm. Ông Năm cười móm mém."]]},
	"co_hanh": {
		8: [["co_hanh", "Điểm trường được hoãn sáp nhập rồi! Đủ mười lăm em, huyện cho giữ thêm năm nữa."], ["co_hanh", "Bạn ghé dạy tụi nhỏ một buổi về trồng trọt nhé? Tụi nó mê bạn lắm."],
			["", "Buổi học hôm đó, cả lớp ra vườn trường gieo hạt củ cải."]],
		10: [["co_hanh", "Mình viết xong cuốn sổ về Làng Vĩnh Hy rồi: con người, lễ hội, ghe thuyền, mùa màng."],
			["co_hanh", "Chương cuối mình viết về bạn. Người về làm sống lại đất nhà ông Bảy trên đồi."],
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


## Everyone the player can befriend: the villagers, the newcomers, then Long Hải's townsfolk.
static func friends() -> Array[String]:
	var out := VILLAGER_ORDER.duplicate()
	out.append_array(NEWCOMERS)
	out.append_array(TOWNSFOLK)
	out.append_array(STAYERS)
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
