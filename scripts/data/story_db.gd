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
