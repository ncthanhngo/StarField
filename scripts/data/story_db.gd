class_name StoryDB
extends RefCounted
## The scenes of the main quests of year 1 (story document, chapters 2-4) that are not a
## heart scene or a festival game: [speaker ("" = narration), line]. When each plays and what
## it records lives with the code that plays it (Farm, Social, TownServices, main).

## MQ11 "Mười hai năm": Lễ Cầu Ngư, the first one is small and sad. Played after the offering.
## MQ00, the opening (ApartmentInterior, main._prologue): mother's flat in Hà Nội, the
## application, the coach ride. The player does not know who ông Bảy is yet (story day 1).
const PROLOGUE_INTRO := [
	["", "Hà Nội, cuối tháng Chạp. Mười một giờ đêm, căn hộ thuê trên tầng năm. Ba tháng nay bạn chưa về nhà lần nào trước nửa đêm."],
	["Mẹ", "Hợp đồng nhà hết cuối tháng rồi con. Con xếp giúp mẹ sách, quần áo, bát đĩa vào ba thùng nhé."],
	["", "Điện thoại của mẹ reo. Mẹ nhìn màn hình, ngập ngừng một chút, rồi ra ban công nghe."],
	["", "(Nhặt đồ bằng X rồi mang tới đúng thùng, mỗi lần một món.)"],
]
## What each thing lying about is (ApartmentInterior.THINGS order).
const PROLOGUE_THINGS: Array[String] = [
	"Giáo trình kế toán, mép giấy quăn queo. Có những đêm bạn thức trắng vì nó.",
	"Cuốn sổ tay mua từ đầu năm, hứa sẽ viết một cái gì đó. Vẫn trắng tinh.",
	"Chiếc áo len mẹ đan, bạc màu ở khuỷu tay.",
	"Áo vest đi làm, thẻ nhân viên vẫn kẹp ở túi ngực.",
	"Chồng bát đĩa trắng mua ở siêu thị, chưa lần nào dùng hết.",
	"Cái bát men lam cũ của mẹ. Đáy bát vẽ một con cá nhỏ, nét vẽ đã mờ.",
]
const PROLOGUE_HANDS_FULL := "Tay đang cầm %s. Bỏ vào thùng trước đã."
const PROLOGUE_WRONG_BOX := "%s không để vào %s."
const PROLOGUE_BOX := "%s: %d/%d. Nhặt đồ quanh phòng rồi mang tới đây."
const PROLOGUE_PACKED_ALL := "Ba thùng đã dán băng keo. Mẹ dặn với vào: \"Con dọn nốt cái ngăn kéo tủ của mẹ giúp mẹ nhé.\""
const PROLOGUE_NOT_YET := "Ngăn kéo tủ của mẹ. Xếp xong ba thùng đồ đã."
const PROLOGUE_POSTCARD := "Dưới xấp hóa đơn cũ là một tấm bưu thiếp đã ngả vàng: một làng chài nằm dưới mỏm đá nhô ra biển, ghe thuyền nằm kín bãi. Dòng chữ in: \"Làng Vĩnh Hy\". Mặt sau, nét chữ run run: \"Con gái, gió cát năm nay đỡ rồi. Khi nào mỏi thì về. Ba.\" Mẹ chưa từng kể với bạn về nơi này."
const PROLOGUE_LAPTOP_IDLE := "Laptop: 41 email chưa đọc. Tin nhắn của sếp lúc 23:40: \"Mai em vào sớm nhé.\" Bạn gập máy lại, thấy mệt rã rời."
const PROLOGUE_NOTICE := "Bạn gõ \"Làng Vĩnh Hy\" vào ô tìm kiếm. Kết quả đầu tiên là trang của xã: chương trình \"Về Làng\" nhận người trẻ về sống và làm nông, khoán ba năm một mảnh nông trại bỏ hoang trên đồi sau làng. Có đất, có căn nhà cũ để sửa, có bà con giúp. Hạn nộp đơn: hết tháng Chạp."
## Overheard at the balcony door, a line each time (mother on the phone).
const PROLOGUE_MOTHER: Array[String] = [
	"(Nói nhỏ ngoài ban công) \"Dạ... con biết rồi. Để con tính đã...\"",
	"(Quay lưng lại, giọng nghèn nghẹn) \"Hai năm rồi, đất bỏ hoang hết cả...\"",
	"(Cười gượng) \"Không, nó không biết gì đâu. Con chưa kể.\"",
]
## After the form and the character screen: sent without a word to mother (%s: the name).
const PROLOGUE_SENT := [
	["", "Bạn bấm Gửi. Không nói với mẹ."],
	["", "Một tuần sau, thư của xã về: \"Đơn của %s đã được duyệt.\" Bạn để lại cho mẹ mảnh giấy trên bàn: \"Con đi làm xa một thời gian. Con sẽ gọi.\""],
]
## Inside the EVSELab ERP (Backend.hosted) a new game skips the title and the opening: the
## player stands at their farm and reads this (%s = their ERP name).
const QUICK_START := [
	["", "Chào %s! Đây là nông trại ven sông của bạn ở Làng Vĩnh Hy. Dọn cỏ, cuốc đất, gieo hạt rồi tưới nước mỗi ngày; tối về nhà ngủ để sang ngày mới. Game tự lưu theo tài khoản ERP của bạn mỗi phút, đóng trang lúc nào cũng được. Mỗi người trong lab có một nông trại riêng: mở menu (E) › Bạn bè để sang thăm đồng nghiệp."],
]
## Over the coach ride (BusRide): along the coast at dawn, down at the crossroads.
const PROLOGUE_BUS := [
	["", "Xe khách chạy suốt đêm. Gần sáng, đường men theo bờ biển: cát trắng, hàng phi lao thưa, ghe thúng nằm phơi dưới nắng sớm."],
	["Bác tài", "Vĩnh Hy đây! Ai xuống ngã ba thì chuẩn bị nghe!"],
	["", "Xe dừng ở ngã ba trong gió cát. Tấm biển gỗ bên đường ghi: \"Làng Vĩnh Hy\"."],
]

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
## Wrapping bánh tét with Cô Mai on Tết (talk to her): the scene, then TET_BANH bánh tét.
const TET_BANH := 3
const TET_BANH_SCENE := [
	["ba_sau", "Vô đây phụ cô một tay. Lá chuối cô lau sạch rồi, nếp ngâm từ tối qua."],
	["", "Hai cô cháu ngồi xếp bằng trên chiếu. Một lớp nếp, một lớp đậu xanh, miếng mỡ ở giữa, rồi lại nếp."],
	["ba_sau", "Cuốn cho chặt, cột ba sợi lạt, đừng thắt mạnh quá kẻo bánh nứt. Đó, khéo tay ghê."],
	["", "Nồi bánh đặt trên bếp củi sau nhà. Lửa canh cả đêm, mùi lá chuối thơm khắp xóm."],
	["ba_sau", "Cháu cầm ba đòn về. Ăn bánh tét đầu năm thì cả tuần làm gì cũng thuận."],
]
## Xông đất: the first villager the player greets on Tết (from year 2) takes them as the year's
## first visitor: +1 heart.
const XONG_DAT := "%s mừng rỡ: \"Cháu là người xông đất nhà mình năm nay đó! Năm mới chắc chắn hên.\" (+1 tim)"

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
const BOAT_NAMES: Array[String] = ["Vĩnh Hy Xanh", "Bảy Thiếc", "Cá Nhỏ", "Về Làng"]
const LAUNCH := [
	["", "Cả làng ra bến. Chiếc ghe mới sơn xanh, mũi ghe vẽ đôi mắt, nằm trên con lăn gỗ."],
	["chu_tu", "Ba mươi năm ông không đóng ghe. Tay vẫn còn nhớ."],
	["ong_nam", "Ghe phải có tên. Cháu đặt đi."],
]
const LAUNCH_AFTER := [["", "Ghe \"%s\" trượt xuống nước. Từ nay chèo ghe ở bến nhà ra Hòn Nghê được rồi."],
	["ong_nam", "Ra tới Hòn Nghê, cháu ngó bãi đá ngầm phía sau đảo. Có xác chiếc ghe cũ mắc ở đó từ trận bão năm nào."]]
const WRECK := [["", "Sau đảo, giữa mấy tảng đá ngầm, xác một chiếc ghe gỗ nằm nghiêng, ván còn chắc."],
	["", "Trên mạn ghe còn hàng chữ mờ: \"Vĩnh Hy 07\". Hải nói thả xác ghe xuống đáy thì thành nhà cho cá."]]

## MQ24: the artificial reef (ProjectDB "ran"). Its level rises by one at the start of a season
## when REEF_SEASON was dropped at the reef sign in Bãi Nam during the one before, up to REEF_MAX.
## Each level gives the coast's rarer fish a better chance (REEF_REACH added to the cast reach).
const REEF_MAX := 5
## EP02 "Rạn sâu": once the story is over (Progress.story.ending) the reef grows on to
## REEF_DEEP_MAX the same way, each level from 6 bringing one variant of a legend (ItemDB "reef").
const REEF_DEEP_MAX := 10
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


# --- year 3 (story act 3, chapters 9-12, MQ34-MQ41) and after -------------------------

## MQ35 "Lời đề xuất của Biển Vàng": the proposal comes on PROPOSAL_DAY (letter); from then
## until the meeting the player hears VIEWS (talking to each of them); the meeting at the đình
## is on MEETING_DAY, MEETING_HOURS. Missed, the village picks A and Bà Thào tells of it.
## Choice B needs Đạt at COOP_HEARTS and the "mỏ nhỏ tự quản" side taken in year 2.
const PROPOSAL_DAY := 239 # Xuân 15, year 3
const MEETING_DAY := 244 # Xuân 20
const MEETING_HOURS := [9, 13]
const COOP_HEARTS := 6
const VIEWS := {
	"anh_bay": "Biển Vàng trả lương cao, thanh niên khỏi phải đi Bình Dương. Nhưng mỏ mà làm ẩu thì em không ký đâu.",
	"hai": "Hút cát titan là Bãi Nam mất. Rạn mình thả hai năm nay cũng mất theo. Anh chị nghĩ kỹ giùm em.",
	"chu_tu": "Ông Quyền là con một thợ mỏ bị thương trong vụ sập năm đó. Ông ấy không xấu. Nhưng đào kiểu công ty thì ông sợ.",
}
const VIEWS_NEEDED := 3
const MEETING := [
	["", "Đình làng đông như ngày hội. Ông Quyền, giám đốc Biển Vàng, đứng cạnh tấm bản đồ khu mỏ."],
	["Ông Quyền", "Tôi cũng là con thợ mỏ. Cha tôi bị thương trong vụ sập năm ấy. Tôi muốn mỏ này nuôi được người, không giết người nữa."],
	["Ông Quyền", "Mở lại mỏ, hút cát titan ở Bãi Nam: tám mươi người có việc, làng có đường nhựa."],
	["ong_ba", "Làng nghe rồi. Giờ làng muốn nghe cháu nói."],
]
const CHOICES := [["A", "Từ chối: giữ mỏ và Bãi Nam như cũ", ""],
	["B", "Hợp tác có điều kiện: hợp tác xã giữ mỏ, không hút cát", "Đạt %d tim và đã chọn mỏ nhỏ tự quản" % COOP_HEARTS],
	["C", "Đồng ý toàn bộ", ""]]
const CHOICE_AFTER := {
	"A": [["Ông Quyền", "Tôi hiểu. Làng có lý của làng."], ["", "Ông Quyền cúi chào cả đình rồi ra về, không ai nặng lời."]],
	"B": [["Ông Quyền", "Mỏ di sản... không hút cát. Được. Tôi ở lại làm với làng."],
		["anh_bay", "Em làm kỹ sư an toàn! Dẫn khách xuống mỏ kể chuyện ông Bảy luôn!"]],
	"C": [["Ông Quyền", "Cảm ơn làng. Tôi giữ lời: tuyển người làng trước."],
		["hai", "..."], ["", "Hải bỏ ra ngoài trước khi họp xong. Làng nhận một khoản tiền lớn."]],
}
const CHOICE_POINTS := {"A": 7, "B": 10, "C": 4}
const CHOICE_C_GOLD := 30000
const CHOICE_C_HAI := -500 # two hearts with Hải
const MEETING_MISSED := "Bà Thào kể lại: hôm họp không thấy cháu, làng biểu quyết từ chối Biển Vàng. Ông Quyền ra về trong tôn trọng."

## MQ36 "San hô non": with the reef at CORAL_REEF from CORAL_DAY, Hải takes the player diving.
const CORAL_DAY := 252 # Xuân 28, year 3
const CORAL_REEF := 3
const CORAL := [["hai", "Đeo kính vô, hít sâu, theo em!"],
	["", "Dưới làn nước xanh, trên những khối đá và mạn ghe cũ, từng cụm san hô non nhú lên như những ngón tay hồng."],
	["", "Một đàn cá con lượn qua mặt bạn. Hải giơ ngón cái, cười trong làn bọt nước."],
	["hai", "Ba năm. Em tưởng phải mười năm."]]

## MQ37 "Chuẩn bị Lễ Cầu Ngư": from PREP_DAY, the offering at the đình: OFFER_CROPS produce of
## gold quality (q 2 or better) and a fish of the rarer kinds (rarity 1 or 2).
const PREP_DAY := 253 # Hạ 1, year 3
const OFFER_CROPS := 5
const FESTIVAL_DAY := 268 # Hạ 16, year 3: Lễ Cầu Ngư; the preparations run from PREP_DAY to here
## The bả trạo practice (BaTrao): talk to Bé Na in the preparation days.
const BA_TRAO_ASK := "Tụi em tập hát bả trạo cho Lễ Cầu Ngư. Anh chị hát cái, tụi em hò dô ta nha?"
const BA_TRAO_READY := "Lũ trẻ hò dô ta đều tăm tắp. Bé Na reo: \"Hạ 16 tụi em hát ở đình cho Ông nghe!\""
## Paper lanterns (den_long) hung along the ferry landing (FerryArea), LANTERNS in all.
const LANTERNS := 20
## Three of the player's closest friends asked to stand beside them at the festival (GUESTS);
## asked at the đình, chosen from the friends with GUEST_HEARTS hearts or more.
const GUESTS := 3
const GUEST_HEARTS := 4
const GUEST_ASK := "Lễ Cầu Ngư năm nay, cháu muốn mời ai đứng cạnh mình ở đầu cầu tàu? (đã mời %d/%d)"
## What a guest says beside the player when the whales come (a villager not listed says GUEST_WORD).
const GUEST_WORDS := {
	"chu_tu": "Ông Bảy mà thấy cảnh này... Ông đứng đây thay ông ấy, cháu à.",
	"ong_ba": "Bà làm trưởng thôn hai chục năm, chưa bữa nào mừng như bữa nay.",
	"ba_sau": "Trời đất ơi, Ông về thiệt rồi! Cô phải kể cho cả chợ nghe.",
	"be_na": "Anh chị ơi, nó vẫy đuôi chào mình kìa!",
	"hai": "Em lặn ba năm ngoài rạn. Đáng lắm.",
	"anh_bay": "Mỏ với biển, rốt cuộc cũng sống chung được.",
	"co_hanh": "Mai lên lớp, cô cho tụi nhỏ vẽ cảnh này.",
	"co_lan": "Lần đầu tiên tôi thấy cả làng cùng im lặng như vậy.",
}
const GUEST_WORD := "Cảm ơn đã cho tôi đứng ở đây, ngay lúc này."

## MQ38 "Ông Về": at Lễ Cầu Ngư from year 3, with the offering made and the sea alive again
## (reef at CORAL_REEF, Lăng Ông restored, the calf saved), the fish offered at the đình brings
## the whales. Without it: "Năm sau." (every year after, until it happens).
const ONG_VE := [
	["", "Lễ vừa dâng xong thì ngoài bến có tiếng hô. Cả làng ùa ra cầu tàu."],
	["", "Ngoài khơi, một cột nước phun lên trời. Rồi hai: một lớn, một nhỏ."],
	["su_tinh", "Ông về... Ông về rồi!"],
	["", "Cá voi mẹ bơi chậm dọc bờ, con nhỏ bám sát bên cạnh. Con nhỏ nhô đầu lên, như chào."],
	["chi_thoa", "Để em vẽ. Em phải vẽ cảnh này."],
	["su_tinh", "Mười lăm năm. Biển sống lại rồi, cháu à."],
]
const ONG_VE_LATER := "Ông Từ Kha nhìn ra biển rất lâu: \"Năm sau. Biển chưa đủ sống, Ông chưa về.\""

## MQ39 "Nén hương cho ông": Trung Thu of year 3, coming into the village from MOM_HOUR. With
## Ông Lực at STAY_HEARTS, mother stays (Progress stat "mother_moves_back").
const MOM_Y3_DAY := 295 # Thu 15, year 3
const STAY_HEARTS := 10
const MOM_Y3 := [
	["", "Mẹ về, lần này không xách túi vải mà kéo một chiếc vali."],
	["", "Hai mẹ con lên mộ ông Bảy. Mẹ thắp ba nén hương, đặt chiếc mũ thợ mỏ cạnh bia."],
	["", "Rồi lên Lăng Ông. Bức tranh của Khuê treo ở gian giữa: hai con cá voi giữa sóng."],
	["", "Tối Trung Thu, mẹ ngồi cùng mâm với gia đình Ông Lực."],
]
const MOM_STAYS := [["Mẹ", "Chắc mẹ về đây ở hẳn. Căn nhà cũ của ông, mẹ dọn lại được."]]
const MOM_GOES := [["Mẹ", "Mẹ còn công việc ngoài kia. Nhưng năm nào mẹ cũng về."]]

## MQ40 "Hội đồng làng": COUNCIL_DAY at the đình, COUNCIL_HOURS. The villagers at SPEAK_HEARTS
## say a word each (COUNCIL_WORDS), Bà Thào reads the three years, the Điểm Làng (village score)
## picks the ending. A "gieo_hat" ending meets again every Đông 20 after.
const COUNCIL_DAY := 328 # Đông 20, year 3
const COUNCIL_HOURS := [9, 13]
const SPEAK_HEARTS := 6
const COUNCIL_WORDS := {
	"ong_ba": "Bà làm trưởng thôn ba mươi năm, chưa thấy ai lì như cháu.",
	"ba_sau": "Chợ cá họp lại được là nhờ cháu đó.",
	"chu_tu": "Nó trả lại tên cho ông Bảy. Vậy là đủ.",
	"co_lan": "Mùa không cá, bếp nhà tôi không tắt lửa ngày nào.",
	"anh_bay": "Anh chị dạy em đào tới đâu chống tới đó.",
	"be_na": "Anh chị trồng cây phi lao với em! Cây Cát giờ cao hơn em rồi!",
	"ong_nam": "Ghe của nó chạy êm nhất bến.",
	"co_hanh": "Tủ trưng bày của trường giờ đầy ắp, lũ nhỏ mê lắm.",
	"thay_luc": "Mùa bão năm đó, nhà nào cũng có người tới giúp.",
	"chi_thoa": "Ba năm em quay phim làng. Người xuất hiện nhiều nhất là anh chị.",
	"su_tinh": "Ông về là nhờ có người làm, như ông nói.",
	"hai": "Rạn sống rồi. Em ở lại làng luôn.",
}
## Điểm Làng (story 8.1): [part, points]. Each work 5 (7 of them), Ông Về 15, each of the 12
## villagers at SPEAK_HEARTS 2, the year-end vote (ears of 4) up to 9, the Biển Vàng choice,
## each family memory 1.
const SCORE_WORK := 5
const SCORE_ONG_VE := 15
const SCORE_FRIEND := 2
const SCORE_FAIR := 9
const SCORE_MEMORY := 1
## Endings by score: [least score, id, name, what Bà Thào announces].
const ENDINGS := [
	[75, "ben_re", "Bén rễ", "Đất nhà ông Bảy giao lại cho cháu, vĩnh viễn. Làng bầu cháu làm chủ nhiệm hợp tác xã nông ngư."],
	[45, "dam_choi", "Đâm chồi", "Đất nhà ông Bảy giao lại cho cháu, vĩnh viễn. Cháu vào ban quản trị hợp tác xã."],
	[0, "gieo_hat", "Gieo hạt", "Làng gia hạn khoán đất thêm ba năm. Biển không vội. Cháu cũng đừng vội."],
]
const COUNCIL_OPEN := [["", "Sân đình chật người. Bà Thào đặt lên bàn một xấp giấy dày: báo cáo ba năm."]]
const COUNCIL_CLOSE := [["", "Cả đình đứng dậy vỗ tay. Ngoài kia biển vẫn vỗ vào gành như ba năm trước."]]

## MQ41 "Tất niên năm thứ ba": the last night of year 3 (TAT_NIEN_3_DAY), the dinner (at home
## when mother has moved back), the fireworks over the landing, and the story's close by ending.
const TAT_NIEN_3_DAY := 336
const FINALE := {
	"ben_re": [["", "Pháo hoa nổ trên bến. Mẹ đứng cạnh bạn, tay cầm chén trà nóng."],
		["", "Hoàng hôn hôm sau, đàn dơi bay ra khỏi hang, ngoài khơi có một cột nước phun lên."],
		["", "Bạn đã bén rễ ở Làng Vĩnh Hy."]],
	"dam_choi": [["", "Pháo hoa nổ trên bến. Điện thoại rung: mẹ gọi, hứa năm sau sẽ về hẳn."],
		["", "Cây phi lao năm nào giờ đã cao quá đầu người. Làng Vĩnh Hy đang đâm chồi."]],
	"gieo_hat": [["", "Pháo hoa nổ trên bến. Bà Thào vỗ vai bạn: \"Ba năm nữa. Làng chờ.\""],
		["", "Hạt đã gieo. Mùa còn dài."]],
}
const FINALE_CREDITS := [["chi_thoa", "Ba năm, em quay được bốn trăm cuốn phim về làng. Anh chị coi thử nè."],
	["", "Từng tấm ảnh hiện lên: bãi cát trống, hàng phi lao non, chợ cá, ghe hạ thủy, đêm bão, cá voi con, mẹ ở ngã ba, ngày Ông về."],
	["", "Làng Vĩnh Hy. Hết mạch chính. Mùa vẫn tiếp tục."]]

## After the story (story 6, from year 4), EP01 "Làng bên": from Xuân 10 of year 4, the head
## of the neighbouring Làng Bãi Cạn comes to the village (in the village, EP01_HOURS) to ask
## for help; ProjectDB.NEIGHBOUR's three works open at the đình (after stat ep01_met). All three
## done: the thanks (EP01_THANKS) and stat ep01_done.
const EP01_DAY := 346 # Xuân 10, year 4
const EP01_HOURS := [8, 17]
const EP01_MEET := [["", "Một ông già áo nâu đứng chờ trước đình, tay cầm mũ cối, chân còn dính cát."],
	["Ông Tư Lành", "Tôi là trưởng thôn Bãi Cạn, làng bên kia mũi đá. Nghe tiếng rạn cá với hàng phi lao của Vĩnh Hy, tôi sang xin học."],
	["ong_ba", "Làng mình cũng từng đi xin như vậy. Cháu giúp được gì thì giúp, việc ghi ở đình nhé."],
	["Ông Tư Lành", "Bãi Cạn cần một cái rạn, một hàng phi lao và một chiếc ghe chung. Làng tôi góp công, chỉ thiếu người biết cách."]]
const EP01_THANKS := [["Ông Tư Lành", "Rạn thả xong, phi lao lên xanh, ghe chung ra khơi rồi. Bãi Cạn nợ Vĩnh Hy một lần."],
	["ong_ba", "Không nợ gì đâu. Ông Bảy ngày xưa cũng chèo ghe sang Bãi Cạn cứu người trong bão."],
	["", "Hai làng ăn chung một mâm cơm ngoài bến. Trên cây cột mới của cầu tàu, ai đó khắc tên cả hai làng."]]
const EP01_GOLD := 5000

## EP03 "Mỏ di sản" (choice B on Biển Vàng, after the story): Ông Quyền at the mine's mouth asks
## the player to lead the tour, once a day; Đạt guides, the player tells of ông Bảy (TOUR_TALES
## in turn). Each tour pays TOUR_PAY and brings Đạt TOUR_POINTS; after the last tale, the
## heritage mine is the village's (stat ep03_done).
const TOUR_PAY := 600
const TOUR_POINTS := 40
const TOUR_ASK := "Đoàn khách chiều nay muốn nghe chuyện ông Bảy. Cháu dẫn cùng Đạt nhé?"
const TOUR_TALES := [
	[["anh_bay", "Mọi người đội mũ, bật đèn. Đi theo vạch vàng, đừng chạm vào vì chống."],
		["", "Bạn kể: ông Bảy xuống lò năm mười sáu tuổi, mỗi sáng mang theo một nắm cơm muối mè."]],
	[["", "Ở khúc lò số ba, bạn chỉ vết đục trên vách: chữ B.T. ông khắc để đánh dấu đường về."],
		["Khách du lịch", "Ông khắc để không bị lạc ạ?"], ["anh_bay", "Để người sau không bị lạc."]],
	[["", "Bạn kể đêm sập lò: ông Bảy quay lại kéo được ba người ra, rồi một tảng đá đè lên chân ông."],
		["", "Cả đoàn im lặng. Có tiếng nước nhỏ giọt ở đâu đó trong vách."]],
	[["anh_bay", "Sau vụ sập, ông Bảy không xuống mỏ nữa. Ông ra biển, rồi trồng cây trên đồi."],
		["", "Bạn đưa khách xem cuốn sổ tay cũ của ông: \"Đất cho mình ăn thì mình trả đất cây.\""]],
	[["", "Tour cuối mùa. Ông Quyền đứng ở cửa lò, đọc tên những người thợ năm ấy, có cả tên cha ông và ông Bảy."],
		["ong_quyen", "Mỏ này giờ là của làng. Nó nhớ, để người ta khỏi quên."],
		["anh_bay", "Từ mai, em dẫn tour một mình được rồi. Anh chị cứ về làm vườn."]],
]

## After the story (story 6, from year 4): EP04 "Ông già đứng mũi ghe": with every fish caught,
## a foggy morning at the landing (from FOG_HOURS).
const FOG_HOURS := [6, 9]
const OLD_MAN := [["", "Sáng sương mù dày đặc. Một chiếc ghe gỗ cũ lặng lẽ cập bến, mũi ghe khắc hai chữ B.T."],
	["", "Một ông già đứng ở mũi ghe, tay cầm chiếc mũ thợ mỏ. Ông gật đầu với bạn."],
	["", "Sương tan. Bến trống. Chỉ còn tiếng sóng."]]
