class_name StoryDB
extends RefCounted
## The scenes of the main quests of year 1 (story document, chapters 2-4) that are not a
## heart scene or a festival game: [speaker ("" = narration), line]. When each plays and what
## it records lives with the code that plays it (Farm, Social, TownServices, main).

## MQ11 "Mười hai năm": Lễ Cầu Ngư, the first one is small and sad. Played after the offering.
const CAU_NGU_DAY := [1, 16] # Hạ 16 (TownDB festival "cau_ngu")
const CAU_NGU := [
	["", "Mâm cá đặt trước sân đình. Mấy ông già hát bả trạo, tiếng mái chèo gõ nhịp xuống sân gạch."],
	["su_tinh", "Ngày xưa lễ này ghe đậu kín bến, rước Ông từ lăng xuống tới biển."],
	["su_tinh", "Mười hai năm rồi Ông không về. Biển hết cá cho con của Ông, thì Ông về làm gì."],
	["su_tinh", "Cháu dâng cá cho Ông là quý. Năm nào biển còn người nhớ, năm đó còn hy vọng."],
]

## MQ14 "Tấm ảnh trên gác": from ATTIC_DAY the attic leaks; Ông Lực lends his ladder by letter.
const ATTIC_DAY := 68 # Thu 12, year 1
const ATTIC := [
	["", "Bạn dựng thang Ông Lực gửi, leo lên gác. Nước mưa nhỏ giọt qua mấy viên ngói vỡ."],
	["", "Thay xong ngói, bạn dọn chỗ ướt. Dưới tấm bạt cũ có một hộp thiếc, trong hộp là một tấm ảnh."],
	["", "Một cô gái mười chín tuổi đứng trước chính căn nhà này, cạnh một ông già cầm mũ thợ mỏ."],
	["", "Cô gái là mẹ. Nông trại này là nhà ông ngoại."],
]

## MQ15 "Ba mươi năm im lặng": the photo shown to Ông Lực in the evening, at LUC_HEARTS.
const LUC_HOUR := 18
const LUC_HEARTS := 4
const LUC_STORY := [
	["chu_tu", "Liên. Con gái ông Bảy. Ông biết ngay từ hôm cháu về, cái dáng đi y hệt."],
	["", "Ông Lực rót hai chén trà, đẩy một chén sang. Lò rèn đã tắt, chỉ còn than đỏ."],
	["chu_tu", "Ba mươi năm trước, lò số ba sập. Bảy người không lên. Cả làng bảo ông Bảy làm cai mà để sập."],
	["chu_tu", "Ông Bảy không cãi một lời. Mẹ cháu bỏ làng đi năm đó, mười chín tuổi."],
	["chu_tu", "Ông thì không tin. Ông Bảy cắm mốc kỹ nhất mỏ. Nhưng ông không có gì trong tay."],
	["chu_tu", "Nếu có gì để lại, nó nằm dưới mỏ. Cháu xuống sâu thì để mắt."],
]
const LUC_LATER := "Ông Lực nhìn tấm ảnh rất lâu rồi trả lại: \"Để khi khác, cháu.\""
const LUC_EVENING := "Ông Lực liếc tấm ảnh, quay vào lò: \"Tối hẵng sang, giờ ông bận.\""

## MQ17 "Bộ xương trong lăng": at Lăng Ông from BONES_DAY, BONES_HOURS, no rain.
const BONES_DAY := 104 # Đông 20, year 1
const BONES_HOURS := [10, 16]
const BONES := [
	["", "Ông Từ Kha mở cửa lăng. Trong gian giữa, bộ xương Cá Ông dài gần bằng chiếc ghe, xếp trên giá gỗ."],
	["su_tinh", "Bốn mươi năm trước Ông dạt vào Bãi Nam. Ông nội ông còn đứng chôn cất."],
	["su_tinh", "Ông về là biển còn sống. Biển sống thì làng sống."],
	["su_tinh", "Rạn ngoài Bãi Nam chết rồi, cá con không có chỗ nấp. Làm sống lại thì phải có người làm."],
]

## MQ18 "Tất niên đầu tiên": the last night of year 1, at the house the player picks.
const TAT_NIEN_DAY := 112
const TAT_NIEN_POINTS := 250 # one heart with the household
const TAT_NIEN := [
	["", "Đêm cuối năm, gió mùa thổi rát mặt. Trong nhà, mâm cơm tất niên bốc khói."],
	["", "Mọi người nhắc lại một năm: hàng phi lao, chợ cá, đàn dơi, những buổi xuống mỏ."],
	["ong_ba", "Năm đầu là năm khó nhất. Cháu trụ được, là đất nhận cháu rồi."],
]


# --- year 2 (story act 2, chapters 5-8, MQ19-MQ33) -----------------------------------
## Speakers outside the village are given by name ("Mẹ").

## MQ19 "Tết đầu tiên": on Tết of year 2 the player gives Bé Na her lucky money (TET_LIXI)
## and hears the mother's Tết call (CallDB "tet_2").
const TET_DAY := 113 # Xuân 1, year 2
const TET_LIXI := 50
const TET_NA := "Bé Na hai tay nhận bao lì xì đỏ, cúi đầu thật sâu: \"Em chúc anh chị năm mới trồng gì được nấy, câu con nào cũng to!\""

## MQ21 "Hai người thợ mỏ": from MINERS_DAY, Đạt tells of the quarrel; the player picks a side
## (Progress.story "mine_choice"). Whatever the choice, the hand pump opens floors 81 and below.
const MINERS_DAY := 126 # Xuân 14, year 2
const MINERS_COOP_HEARTS := 4 # Đạt's hearts for the third way
const MINERS := [
	["anh_bay", "Anh chị ơi, em với Ông Lực vừa cãi nhau một trận. Em đo rồi: dưới tầng 80 nước ngập hết lò, mà quặng tốt nằm hết dưới đó."],
	["anh_bay", "Công ty ngoài tỉnh hỏi mua quyền khai thác. Có tiền thì làng sửa được đường, có việc cho thanh niên."],
	["chu_tu", "Ba mươi năm trước cũng có người nói y như vậy. Rồi lò sập, rồi ông Bảy mang tiếng."],
	["", "Hai người cùng quay sang nhìn bạn."],
]
const MINERS_CHOICES := [["dat", "Ủng hộ Đạt: cho công ty vào", ""], ["luc", "Ủng hộ Ông Lực: giữ mỏ yên", ""],
	["coop", "Đề xuất mỏ nhỏ do làng tự quản", "Đạt %d tim" % MINERS_COOP_HEARTS]]
const MINERS_AFTER := {
	"dat": [["chu_tu", "Ông già rồi, cãi không lại người trẻ. Nhưng lò thì phải bơm cạn cho an toàn đã."]],
	"luc": [["anh_bay", "Dạ, em hiểu. Nhưng nước ngập vẫn phải bơm, không thì sớm muộn cũng sập."]],
	"coop": [["anh_bay", "Mỏ nhỏ, làng tự giữ, đào tới đâu chống tới đó... Nghe được đó anh chị!"],
		["chu_tu", "Ừ. Ông Bảy ngày xưa cũng muốn vậy."]],
}
const PUMP := [["", "Mấy ngày sau, Ông Lực rèn thân bơm, Đạt đóng khung gỗ. Chiếc máy bơm tay đặt ở miệng lò tầng 80."],
	["anh_bay", "Bơm cạn rồi! Từ tầng 81 trở xuống đi được rồi đó, nhớ mang đèn."]]

## MQ20 / MQ23: the boatyard (ProjectDB "xuong_ghe"); BOAT_DAYS after it the boat is ready and
## the launch plays on coming to the landing. The player names the boat (BOAT_NAMES).
const BOAT_DAYS := 3
const BOAT_NAMES: Array[String] = ["Gành Xanh", "Bảy Thiếc", "Cá Nhỏ", "Về Làng"]
const LAUNCH := [
	["", "Cả làng ra bến. Chiếc ghe mới sơn xanh, mũi ghe vẽ đôi mắt, nằm trên con lăn gỗ."],
	["chu_tu", "Ba mươi năm ông không đóng ghe. Tay vẫn còn nhớ."],
	["ong_nam", "Ghe phải có tên. Cháu đặt đi."],
]
const LAUNCH_AFTER := [["", "Ghe \"%s\" trượt xuống nước. Từ nay chèo ghe ở bến nhà ra Hòn Nghê được rồi."],
	["ong_nam", "Ra tới Hòn Nghê, cháu ngó bãi đá ngầm phía sau đảo. Có xác chiếc ghe cũ mắc ở đó từ trận bão năm nào."]]
const WRECK := [["", "Sau đảo, giữa mấy tảng đá ngầm, xác một chiếc ghe gỗ nằm nghiêng, ván còn chắc."],
	["", "Trên mạn ghe còn hàng chữ mờ: \"Gành 07\". Hải nói thả xác ghe xuống đáy thì thành nhà cho cá."]]

## MQ24: the artificial reef (ProjectDB "ran"). Its level rises by one at the start of a season
## when REEF_SEASON was dropped at the reef sign in Bãi Nam during the one before, up to REEF_MAX.
## Each level gives the coast's rarer fish a better chance (REEF_REACH added to the cast reach).
const REEF_MAX := 5
const REEF_SEASON := {"stone": 50, "iron_ore": 10}
const REEF_REACH := 0.08
const REEF_DROP := [["hai", "Thả từ từ thôi... Rồi! Mùa sau anh chị ra lặn coi, cá con kéo về ở cho coi."]]

## MQ25 "Mùa không cá": KITCHEN_FROM..KITCHEN_TO, produce given to Tùng's shared kitchen (at the
## diner). From KITCHEN_SHARED given it counts as sharing: the village warms up (+KITCHEN_POINTS
## with everyone) and Tùng's homestay is saved.
const KITCHEN_FROM := 148 # Hạ 8, year 2
const KITCHEN_TO := 158 # Hạ 18
const KITCHEN_SHARED := 30
const KITCHEN_POINTS := 100
const KITCHEN_LINE := "Tùng đứng bên nồi cháo lớn: \"Cá không có thì mình nấu rau, nấu củ. Ai ghé cũng có chén ăn. Em góp gì cũng quý!\""
const KITCHEN_END_SHARED := "Hết mùa không cá. Bếp chung của Tùng không ngày nào tắt lửa; khách homestay ở lại vì cái bếp ấy. Cả làng nhớ ơn bạn."
const KITCHEN_END_SOLD := "Hết mùa không cá. Nông sản bán được giá; bếp chung của Tùng cầm cự qua được."

## MQ26 "Cá heo ngoài khơi": Cầu Ngư of year 2, at the landing from DOLPHIN_HOUR, with a reef.
const DOLPHIN_DAY := 156 # Hạ 16, year 2
const DOLPHIN_HOUR := 17
const DOLPHINS := [["", "Chiều xuống, mặt biển ngoài Hòn Nghê bỗng sủi bọt. Một đàn cá heo nhảy lên, lấp lánh dưới nắng."],
	["su_tinh", "Dấu hiệu đầu tiên. Mười ba năm rồi, cháu ạ."]]

## MQ27 "Đêm bão": storm on STORM_DAYS (no outing, rain). Before it: tie the roof (STORM_ROPE
## ropes at the house) and pull the boat up. On the night of the last day, STORM_HOUSES need help
## from STORM_NIGHT_HOUR; each one helped by knocking is +STORM_POINTS with its household. The
## next morning (STORM_AFTER): an untied roof costs a share of the crops in the open
## (STORM_LOSS), a boat left in the water is laid up for BOAT_REPAIR days.
const STORM_DAYS: Array[int] = [169, 170, 171] # Thu 1-3, year 2
const STORM_AFTER := 172
const STORM_ROPE := 5
const STORM_NIGHT_HOUR := 18
const STORM_HOUSES: Array[String] = ["general", "diner", "carpenter", "blacksmith", "ranch"]
const STORM_HELP := 3
const STORM_POINTS := 150
const STORM_LOSS := 0.5
const BOAT_REPAIR := 3
const STORM_WARN := "Bà Thào gửi tin khắp làng: bão về từ Thu 1 tới đêm Thu 3. Chằng mái nhà (5 dây thừng, tạp hóa Cô Mai có bán), kéo ghe lên bờ, thu hoạch được gì thì thu."
const STORM_KNOCK := [["", "Gió quật ngang mặt. Bạn đội mưa chạy sang, cùng chủ nhà chèn cửa, buộc lại mái tôn."],
	["", "\"Có người tới giúp là đỡ lắm rồi. Cảm ơn con!\""]]
const STORM_MORNING := "Sáng Thu 4, trời quang. Hàng phi lao vẫn đứng, gãy vài cành nhưng ruộng sau lưng nó không sao."

## MQ28 "Cứu Ông con": WHALE_DAY a whale calf is stranded on Bãi Nam. Call WHALE_HELPERS
## villagers (talk to them that day), keep it wet (WHALE_WET waterings), and the village pushes
## it out at high tide. Not to be missed: from WHALE_LATE without the player, the village saves
## it and the player only sees the end; either way the next morning it is saved.
const WHALE_DAY := 174 # Thu 6, year 2
const WHALE_HELPERS := 5
const WHALE_WET := 8
const WHALE_LATE := 14
const WHALE_FOUND := "Một con cá voi con nằm mắc cạn trên cát, da khô dần dưới nắng. Phải gọi người tới, và giữ cho nó ướt!"
const WHALE_CALLED := "Cá voi con mắc cạn ở Bãi Nam hả? Đi liền!"
const WHALE := [["", "Triều lên. Cả làng xếp hàng hai bên, người đẩy, người dội nước."],
	["su_tinh", "Đẩy! Đẩy nữa! Con của Ông phải về với biển!"],
	["", "Cá voi con trườn khỏi cát, lặn xuống, rồi ngoi lên phun một tia nước thật cao. Cả bãi reo hò."],
	["su_tinh", "Con của Ông đã về với biển."]]
const WHALE_LATE_LINES := [["", "Bạn chạy tới thì dân làng đã kéo đông đủ. Triều lên, mọi người cùng đẩy."],
	["", "Cá voi con trườn khỏi cát, lặn xuống, rồi ngoi lên phun một tia nước. Cả bãi reo hò."]]

## MQ30 "Mẹ về": Trung Thu of year 2 with the photo memory and Ông Lực at MOM_HEARTS: the
## mother comes; she is met coming into the village from MOM_HOUR. Without them she calls instead
## (CallDB "mom_far"). MQ31 opens either way.
const MOM_DAY := 183 # Thu 15, year 2
const MOM_HOUR := 17
const MOM_HEARTS := 6
const MOM := [
	["", "Ở ngã ba đầu làng, một người đàn bà đứng nhìn lên đồi, tay xách túi vải. Là mẹ."],
	["Mẹ", "Ba mươi năm rồi. Hàng phi lao... con trồng lại đó hả?"],
	["", "Mẹ dừng trước căn nhà cũ, rồi lên Lăng Ông, rồi xuống bến. Ở chỗ nào mẹ cũng đứng rất lâu."],
	["", "Tối Trung Thu, đèn lồng giăng khắp sân đình. Ở góc sân, Ông Lực đứng dậy khi thấy mẹ."],
	["", "Bạn đứng xa. Không nghe được họ nói gì. Chỉ thấy mẹ khóc, rồi cười."],
	["Mẹ", "Mai con vào hang dơi giúp mẹ. Ông ngoại có giấu một chiếc hộp sắt, sau tảng đá ở ngách trong."],
]

## MQ31 "Hộp sắt trong hang dơi": from the day after MOM_DAY, by day (IRON_BOX_HOURS), in the
## bat cave: the box behind the rock holds the letter (MemoryDB "letter").
const IRON_BOX_DAY := 184
const IRON_BOX_HOURS := [6, 17]
const IRON_BOX := [["", "Ở ngách trong của hang, sau một tảng đá, có chiếc hộp sắt hoen gỉ bọc trong vải dầu."],
	["", "Trong hộp là lá thư ông Bảy viết cho mẹ, chưa bao giờ gửi."],
	["", "\"Ba không cãi vì ba không có gì trong tay. Nhưng ba đã giấu bản vẽ gốc ở chỗ sâu nhất.\""]]

## MQ32: with the letter, the chest on floor 120 holds the mine's original plan (MemoryDB
## "mine_map", shown to Bà Thào). Past it, the sound of waves: Hang Ông (zone "hang_ong").
const DEEPEST := [["", "Sau rương, một hốc đá bọc vải dầu. Trong đó là cuộn giấy dày: bản vẽ mỏ gốc, có chữ ký ở góc."],
	["", "Từ cuối hốc vọng lại tiếng sóng. Có một khe đá dẫn ra biển."]]

## MQ33 "Minh oan": the plan shown to Bà Thào (Ông Lực at CLEAR_HEARTS) sets the meeting at the
## đình: CLEAR_DAY, or CLEAR_WAIT days after if later, from CLEAR_HOURS. Everyone +CLEAR_POINTS.
const CLEAR_DAY := 216 # Đông 20, year 2
const CLEAR_WAIT := 3
const CLEAR_HEARTS := 6
const CLEAR_HOURS := [9, 13]
const CLEAR_POINTS := 250
const CLEAR := [
	["", "Sân đình chật kín. Bà Thào trải bản vẽ mỏ gốc lên bàn, giữa bốn chén trà."],
	["ong_ba", "Lệnh đào vượt mốc an toàn. Chữ ký chủ mỏ. Ông Bảy không ký."],
	["chu_tu", "Ba mươi năm trước tôi im lặng. Tôi sợ. Ông Bảy chịu tiếng thay cho cả lò."],
	["chu_tu", "Hôm nay tôi nói: ông Bảy vô tội."],
	["", "Không ai nói gì. Rồi từng người đứng dậy. Cả làng lên đồi, thắp hương trước mộ ông Bảy."],
	["ong_ba", "Mũ thợ mỏ của ông, bà để ở tủ trưng bày điểm trường. Cho lũ nhỏ biết."],
]
