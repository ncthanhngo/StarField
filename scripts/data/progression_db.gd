class_name ProgressionDB
extends RefCounted
## The story told over the first three years: twelve chapters, one per season. Chapter N opens
## on the first morning of season N (counted from Xuân of year 1) once chapter N - 1 is done,
## with a letter (Bà Thào, trưởng thôn, writes most of them); it is done when all its tasks are met. State lives in Progress
## (chapter_open, chapter_done, chapter_given). Nothing here locks daily play: only the next
## chapter waits for its season, so the last one cannot end before winter of year 3.
##
## Task: {"id", "text", and either "stat" + "goal" (Progress.stat_value) or "give": [item, count]
## (handed over at the đình, or to villager "to" when talking to them), "reward": its own gift,
## given once when the task is met ("tool": n raises the pickaxe to tier n, gold if it already is)}.
## "on": [season index, day of season] is the earliest date the task can be met at all (a
## festival), used by the pacing test. "mq": the main-quest id of the story document. "side":
## runs alongside (story: "không chặn mạch chính"): rewarded when met, but the chapter can end
## without it and it stays on the quest page until done.

const FINALE_DAY := 336 # Đông 28, year 3: the last day of the twelfth season (StoryDB.TAT_NIEN_3_DAY)

const CHAPTERS := [
	{"name": "Về Làng", "from": "ong_ba",
		"letter": "Cháu à, bà là Thào, trưởng thôn Làng Vĩnh Hy. Mảnh đất trên đồi là đất nhà ông Bảy, bỏ hoang hai năm rồi. Xã giao cháu khoán ba năm theo chương trình \"Về Làng\": cháu làm được thì làng mừng, đất cũng mừng. Mùa Xuân này cứ từ từ: dọn đất, gieo vụ đầu, đi chào bà con, ra bãi đá thả câu. Ông Lực dọn xong đá lở ở cửa Mỏ Vĩnh Hy rồi, xuống thì đừng ham sâu. Gió cát năm nào cũng thổi vào ruộng, Ông Lực đang tính trồng lại hàng phi lao.",
		"tasks": [
			{"id": "harvest_15", "mq": "MQ01", "text": "Đất nhà ông Bảy: thu hoạch 15 nông sản", "stat": "harvested", "goal": 15, "reward": {"gold": 100, "potato_seed": 5}},
			{"id": "meet_6", "mq": "MQ02", "text": "Chào làng: trò chuyện với 6 người", "stat": "met", "goal": 6, "reward": {"gold": 150}},
			{"id": "fish_3", "mq": "MQ03", "text": "Mẻ cá đầu tiên: câu được 3 loài cá", "stat": "fish_kinds", "goal": 3, "reward": {"fish_rice": 3}},
			{"id": "cua_mo", "mq": "MQ04", "side": true, "text": "Cửa mỏ: đào 15 quặng đồng ở Mỏ Vĩnh Hy, mang cho Ông Lực xem (nói chuyện với ông)", "give": ["copper_ore", 15], "to": "chu_tu", "reward": {"copper_bar": 1, "lo_nung": 1, "coal": 5}},
			{"id": "bats_4", "mq": "MQ05", "text": "Hang ma: theo Bé Na vào hang dơi (từ Xuân 8), soi đèn đếm dơi", "stat": "bats_counted", "goal": 4, "reward": {"gold": 100, "torch": 5}},
			{"id": "phi_lao", "mq": "MQ06", "side": true, "text": "Gió cát: ươm 30 cây phi lao, góp 2.000G, trồng hàng phi lao trên bãi cát (Ông Lực 2 tim)", "stat": "project_phi_lao", "goal": 1, "on": [0, 15], "reward": {"gold": 300}},
			{"id": "memory_1", "mq": "MQ07", "side": true, "text": "Chữ B.T.: tìm chiếc mũ cũ ở rương tầng 10 của mỏ, đưa Ông Lực xem", "stat": "memory_helmet", "goal": 1, "reward": {"gold": 150, "coal": 5, "copper_ore": 10}}],
		"reward": {"gold": 500, "strawberry_seed": 10}},
	{"name": "Biển và hang", "from": "ba_sau",
		"letter": "Hè về rồi cháu! Đường ra Bãi Nam (qua bến ghe, đi về phía Đông) với vịnh Vĩnh Hy (sau Bãi Đá) bà con dọn xong, cá biển cá lạch nhiều loài lắm. Ngày xưa sáng nào bến cũng họp chợ cá, giờ vắng hoe. Cô muốn họp lại: cháu góp ở đình ba loại nông sản mỗi mùa Xuân, Hạ, Thu với sáu loài cá, cô gom thêm tiền dựng sạp. Cậu Hải bảo Hạ 8 lên hang dơi nhà cháu xem đàn dơi. Hạ 16 là Lễ Cầu Ngư, nhớ ra đình dâng cá cúng Ông.",
		"tasks": [
			{"id": "cho_ca", "mq": "MQ08", "text": "Chợ cá sáng: góp ở đình 3 loại nông sản mỗi mùa Xuân/Hạ/Thu, 6 loài cá, 5.000G (Cô Mai 3 tim)", "stat": "project_cho_ca", "goal": 1, "on": [2, 5], "reward": {"gold": 800}},
			{"id": "bats_1", "mq": "MQ09", "text": "Người đếm dơi: cùng Hải khảo sát hang (từ Hạ 8), treo hộp dơi, trồng 3 cây ăn quả; đàn dơi lên cấp 1", "stat": "bat_level", "goal": 1, "on": [1, 15], "reward": {"gold": 300, "phan_doi": 5}},
			{"id": "call_2", "mq": "MQ10", "text": "Câu hỏi của mẹ: nghe máy buổi tối từ Hạ 12", "stat": "memory_bat_cave_call", "goal": 1, "on": [1, 12], "reward": {"gold": 100}},
			{"id": "cau_ngu", "mq": "MQ11", "text": "Mười hai năm: Lễ Cầu Ngư (Hạ 16), dâng một con cá ở đình, nghe Ông Từ Kha kể", "stat": "cau_ngu_offered", "goal": 1, "on": [1, 16], "reward": {"banh_chung": 1}},
			{"id": "fish_15", "side": true, "text": "Câu được 15 loài cá (Bãi Nam, vịnh Vĩnh Hy)", "stat": "fish_kinds", "goal": 15, "reward": {"fish_rice": 3}}],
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
		"letter": "Gió mùa về, biển động, ghe nằm bến. Mùa này thợ mỏ xưa xuống lò. Cháu xuống tới tầng 60, nung cho ông 10 thỏi sắt, ông rèn lại cái cuốc cho. Ông Từ Kha nhắn: sau Đông 20, trời không mưa thì lên Lăng Ông, ban ngày. Tất niên thì Bà Thào lo. Lực.",
		"tasks": [
			{"id": "mine_60", "mq": "MQ16", "text": "Mùa xuống mỏ: xuống tới tầng 60", "stat": "mine_depth", "goal": 60, "reward": {"coal": 10}},
			{"id": "give_iron", "mq": "MQ16", "text": "Mang 10 thỏi sắt cho Ông Lực (nói chuyện với ông; nung ở lò nung)", "give": ["iron_bar", 10], "to": "chu_tu", "reward": {"tool": 2, "gold": 300}},
			{"id": "ca_ong", "mq": "MQ17", "text": "Bộ xương trong lăng: từ Đông 20, lên Lăng Ông lúc 10:00–16:00, trời không mưa", "stat": "ca_ong_seen", "goal": 1, "on": [3, 20], "reward": {"gold": 300}},
			{"id": "ong_tao", "side": true, "text": "Dự Tiễn Ông Táo (Đông 23)", "stat": "fest_ong_tao", "goal": 1, "on": [3, 23], "reward": {"banh_chung": 2}},
			{"id": "tat_nien", "mq": "MQ18", "text": "Tất niên đầu tiên: tối Đông 28, ăn tất niên ở một nhà trong làng (đi ngủ là tới bữa)", "stat": "tat_nien", "goal": 1, "on": [3, 28], "reward": {"gold": 500}}],
		"reward": {"gold": 2000, "banh_chung": 3}},
	{"name": "Con ghe", "from": "chu_tu",
		"letter": "Năm mới. Ông không giỏi viết. Ông nghĩ cả mùa Đông rồi: làng phải có xưởng ghe lại. Ba mươi năm ông không đóng chiếc nào. Cháu giúp ông gom gỗ, nung thỏi đồng thỏi sắt. Đạt cũng muốn nói chuyện với cháu về cái mỏ.",
		"tasks": [
			{"id": "tet_y2", "mq": "MQ19", "text": "Tết đầu tiên: gói bánh tét cùng Cô Mai, xông đất một nhà, lì xì Bé Na, nghe mẹ gọi chúc Tết", "stat": "tet_y2", "goal": 4, "on": [4, 1], "reward": {"banh_chung": 3}},
			{"id": "xuong_ghe", "mq": "MQ20", "text": "Xưởng đóng ghe: góp ở đình 200 gỗ, 30 quặng đồng, 20 quặng sắt, 15.000G (Ông Lực 5 tim)", "stat": "project_xuong_ghe", "goal": 1, "on": [4, 10], "reward": {"gold": 1000}},
			{"id": "miners", "mq": "MQ21", "text": "Hai người thợ mỏ: từ Xuân 14 nghe Đạt kể, chọn một bên; máy bơm mở tầng 81 trở xuống", "stat": "pump", "goal": 1, "on": [4, 14], "reward": {"gold": 500}},
			{"id": "notebook_2", "mq": "MQ22", "text": "Sổ tay quyển 2: tìm rương ở tầng 80, đưa Ông Lực xem", "stat": "memory_notebook_2", "goal": 1, "reward": {"gold": 500}},
			{"id": "launch", "mq": "MQ23", "text": "Hạ thủy: 3 ngày sau khi xưởng ghe xong, ra bến dự lễ, đặt tên ghe", "stat": "boat_launched", "goal": 1, "on": [4, 13], "reward": {"gold": 300}},
			{"id": "wreck", "mq": "MQ23", "text": "Chèo ghe ra Hòn Nghê, tìm xác ghe cũ trên bãi đá ngầm sau đảo", "stat": "wreck_found", "goal": 1, "on": [4, 13], "reward": {"gold": 300}}],
		"reward": {"gold": 3000, "cauliflower_seed": 10}},
	{"name": "Biển cạn", "from": "hai",
		"letter": "Chào anh chị! Hè này nước biển nóng lên, cá kéo nhau đi xa hết. Em muốn làm một rạn nhân tạo ngoài Bãi Nam: đá, sắt, và xác chiếc ghe cũ ở Hòn Nghê, thả xuống thành nhà cho cá. Anh chị giúp em nhé. Tùng thì đang lo cái quán, anh ấy cũng cần người.",
		"tasks": [
			{"id": "ran", "mq": "MQ24", "text": "Rạn nhân tạo: góp ở đình 300 đá, 50 quặng sắt, kéo xác ghe về (Hải 4 tim)", "stat": "project_ran", "goal": 1, "on": [5, 1], "reward": {"gold": 1000}},
			{"id": "kitchen", "mq": "MQ25", "text": "Mùa không cá (Hạ 8–18): góp nông sản vào bếp chung ở quán Tùng, hoặc bán như thường", "stat": "kitchen_over", "goal": 1, "on": [5, 19], "reward": {"gold": 300}},
			{"id": "dolphins", "mq": "MQ26", "side": true, "text": "Cá heo ngoài khơi: Lễ Cầu Ngư (Hạ 16), có rạn thì ra bến từ 17:00", "stat": "dolphins_seen", "goal": 1, "on": [5, 16], "reward": {"gold": 500}},
			{"id": "fish_45", "side": true, "text": "Câu được 45 loài cá", "stat": "fish_kinds", "goal": 45, "reward": {"fish_rice": 5}}],
		"reward": {"gold": 5000, "ruou_nep": 5}},
	{"name": "Bão", "from": "ong_ba",
		"letter": "Cháu ơi, đài báo bão về đầu mùa Thu. Ba mươi năm nay làng chưa gặp trận nào lớn vậy. Chằng mái, kéo ghe, thu hoạch được gì thì thu. Đêm bão, nhà nào cần người thì chạy sang. Bà tin cháu.",
		"tasks": [
			{"id": "storm", "mq": "MQ27", "text": "Đêm bão (Thu 1–3): chằng mái (5 dây thừng), kéo ghe lên bờ; đêm Thu 3 sang giúp 3 nhà", "stat": "storm_passed", "goal": 1, "on": [6, 4], "reward": {"gold": 500}},
			{"id": "cau_tau", "mq": "MQ29", "text": "Cầu tàu mới: góp ở đình 150 gỗ, 100 đá, có 6 người từ 2 tim tới góp công", "stat": "project_cau_tau", "goal": 1, "on": [6, 5], "reward": {"gold": 1000}},
			{"id": "whale", "mq": "MQ28", "text": "Cứu Ông con (Thu 6): ra Bãi Nam, gọi 5 người, dội nước giữ ướt cá voi con", "stat": "whale_saved", "goal": 1, "on": [6, 6], "reward": {"gold": 500}},
			{"id": "mom", "mq": "MQ30", "text": "Mẹ về: Trung Thu (Thu 15), vào làng từ 17:00 (cần tấm ảnh, Ông Lực 6 tim; không thì mẹ gọi)", "stat": "mom_story", "goal": 1, "on": [6, 15], "reward": {"banh_trung_thu": 2}},
			{"id": "iron_box", "mq": "MQ31", "text": "Hộp sắt trong hang dơi: từ Thu 16, vào hang ban ngày (6:00–17:00), tìm sau tảng đá", "stat": "memory_letter", "goal": 1, "on": [6, 16], "reward": {"gold": 500}}],
		"reward": {"gold": 8000, "moc_nhi": 10}},
	{"name": "Đáy mỏ", "from": "ong_ba",
		"letter": "Cháu à, lá thư ông Bảy bà đọc rồi. \"Chỗ sâu nhất\". Đạt nói lò dưới tầng 100 còn hai mươi tầng nữa, nước bơm cạn rồi. Cháu xuống cẩn thận. Có gì thì mang về cho bà.",
		"tasks": [
			{"id": "deepest", "mq": "MQ32", "text": "Chỗ sâu nhất: xuống tầng 120, mở rương, lấy bản vẽ mỏ gốc", "stat": "blueprint_found", "goal": 1, "reward": {"gold": 2000}},
			{"id": "cleared", "mq": "MQ33", "text": "Minh oan: đưa bản vẽ cho Bà Thào (Ông Lực 6 tim), họp ở đình 9:00–13:00 từ Đông 20", "stat": "grandfather_cleared", "goal": 1, "on": [7, 20], "reward": {"gold": 3000}},
			{"id": "moon_fish", "side": true, "text": "Câu Cá Mặt Trăng ở Hang Ông (đêm Thu, Đông)", "stat": "caught_fish_mat_trang", "goal": 1, "reward": {"gold": 2000}},
			{"id": "boss_100", "side": true, "text": "Hạ Hồ Tinh Chín Đuôi ở tầng 100", "stat": "kills_ho_tinh", "goal": 1, "reward": {"gold": 2000}}],
		"reward": {"gold": 10000, "banh_chung": 5}},
	{"name": "Lời đề xuất", "from": "su_tinh",
		"letter": "Cháu à, ông già rồi, muốn thấy Lăng Ông sửa lại trước khi đi. Gỗ lim trên Hòn Nghê, đá quý dưới mỏ, cá hiếm ngoài biển: lăng của Ông thì phải có đủ của rừng, của đất, của biển. Còn nữa: nghe nói công ty Biển Vàng sắp gửi đề xuất cho làng.",
		"tasks": [
			{"id": "lang_ong", "mq": "MQ34", "text": "Lăng Ông: góp ở đình 50 gỗ lim, 4 loại đá quý, 3 loài cá hiếm, 20.000G (Ông Từ Kha 4 tim)", "stat": "project_lang_ong", "goal": 1, "on": [8, 5], "reward": {"gold": 2000}},
			{"id": "bien_vang", "mq": "MQ35", "text": "Lời đề xuất của Biển Vàng: từ Xuân 15 nghe Đạt, Hải, Ông Lực; họp ở đình Xuân 20 (9:00–13:00)", "stat": "bien_vang", "goal": 1, "on": [8, 20], "reward": {"gold": 1000}},
			{"id": "coral", "mq": "MQ36", "text": "San hô non: từ Xuân 28, rạn cấp 3, nói chuyện với Hải để lặn xem rạn", "stat": "coral_seen", "goal": 1, "on": [8, 28], "reward": {"gold": 1000}},
			{"id": "reef_5", "side": true, "text": "Rạn Bãi Nam lên cấp 5", "stat": "reef_level", "goal": 5, "reward": {"gold": 3000}}],
		"reward": {"gold": 10000, "ruou_nep": 5}},
	{"name": "Ông về", "from": "su_tinh",
		"letter": "Hạ này là Lễ Cầu Ngư thứ mười lăm từ ngày Ông không về. Cháu lo giùm ông mâm lễ: năm thứ nông sản tốt nhất, một con cá quý. Rạn sống, lăng sửa, con của Ông về biển rồi. Năm nay ông có linh cảm.",
		"tasks": [
			{"id": "offering", "mq": "MQ37", "text": "Chuẩn bị Lễ Cầu Ngư: từ Hạ 1 góp ở đình 5 nông sản chất lượng vàng và 1 con cá quý", "stat": "offering_ready", "goal": 1, "on": [9, 1], "reward": {"gold": 1000}},
			{"id": "ba_trao", "mq": "MQ37", "text": "Hát bả trạo: từ Hạ 1 tập cùng lũ trẻ (nói chuyện với Bé Na), qua 3 lượt", "stat": "ba_trao", "goal": 3, "on": [9, 1], "reward": {"gold": 300}},
			{"id": "lanterns", "mq": "MQ37", "text": "Treo 20 đèn lồng dọc bến ghe (làm đèn lồng ở bảng Chế tạo)", "stat": "lanterns_hung", "goal": 20, "on": [9, 1], "reward": {"gold": 300}},
			{"id": "guests", "mq": "MQ37", "text": "Mời 3 người thân nhất (từ 4 tim) đứng cạnh mình trong lễ: hỏi ở đình", "stat": "cau_ngu_guests", "goal": 3, "on": [9, 1], "reward": {"gold": 300}},
			{"id": "ong_ve", "mq": "MQ38", "text": "Ông Về: Lễ Cầu Ngư (Hạ 16), dâng cá ở đình (cần rạn cấp 3, Lăng Ông, cá voi con đã về biển)", "stat": "ong_ve", "goal": 1, "on": [9, 16], "reward": {"gold": 5000}}],
		"reward": {"gold": 10000, "banh_chung": 5}},
	{"name": "Nén hương cho ông", "from": "ong_ba",
		"letter": "Cháu ơi, mẹ cháu gọi cho bà. Trung Thu này mẹ về, lần này ở lâu. Cháu dọn nhà cửa cho tươm tất, rủ mẹ lên thắp hương cho ông Bảy.",
		"tasks": [
			{"id": "mom_y3", "mq": "MQ39", "text": "Nén hương cho ông: Trung Thu (Thu 15), vào làng từ 17:00 đón mẹ", "stat": "mom_y3", "goal": 1, "on": [10, 15], "reward": {"banh_trung_thu": 3}},
			{"id": "fish_all", "side": true, "text": "Câu đủ mọi loài cá trong Bộ sưu tập", "stat": "fish_kinds", "goal": 58, "reward": {"gold": 5000}}],
		"reward": {"gold": 10000, "moc_nhi": 10}},
	{"name": "Bén rễ", "from": "ong_ba",
		"letter": "Cháu à, ba năm khoán đất sắp hết. Đông 20 làng họp ở đình, bàn chuyện đất nhà ông Bảy, chuyện của cháu. Cháu cứ làm những gì cháu muốn làm cho tới hôm đó. Bà Thào.",
		"tasks": [
			{"id": "council", "mq": "MQ40", "text": "Hội đồng làng: Đông 20, vào đình 9:00–13:00", "stat": "council", "goal": 1, "on": [11, 20], "reward": {"gold": 5000}},
			{"id": "tat_nien_3", "mq": "MQ41", "text": "Tất niên năm thứ ba: tối Đông 28, đi ngủ là tới bữa", "stat": "tat_nien_3", "goal": 1, "on": [11, 28], "reward": {"gold": 5000}}],
		"reward": {"gold": 20000, "banh_chung": 10}},
]

## Goals open whatever the chapter: what to do while the next chapter waits for its season.
const SIDE_GOALS: Array[String] = [
	"Góp đồ vào sổ công đức ở đình",
	"Xuống sâu hơn trong mỏ, hạ các trùm",
	"Câu đủ các loài cá trong Bộ sưu tập",
	"Kết thân với bà con Làng Vĩnh Hy",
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
	["ong_ba", "Năm nay Làng Vĩnh Hy bình bầu nông hộ tiêu biểu. Bà con đã bỏ phiếu xong rồi."],
	["ong_ba", "Nông trại trên đồi được: %s!"], ["", "Cả làng vỗ tay. Giấy khen sẽ được treo trong nhà bạn."]]
const AWARD_MORE := ["ong_ba", "Năm sau cố thêm, làng chờ bông lúa thứ tư của cháu đấy."]

## Tết of year 3, two years on: the village comes to the farm (Progress.finish_story). The main
## story goes on to the council and the last year-end dinner of year 3 (StoryDB, MQ40-MQ41).
const ENDING_DAY := 2 * 4 * 28 + 1
const ENDING_LINES := [["", "Sáng mùng Một Tết. Ngoài ngõ có tiếng pháo, tiếng cười."],
	["ong_ba", "Cháu ơi, cả làng tới xông đất đây!"],
	["", "Bà Thào, Cô Mai, Ông Lực, Tùng, Ông Năm… ai cũng mang theo chút quà Tết."],
	["ba_sau", "Bánh tét cô gói, cháu nếm thử coi có vừa không."],
	["ong_nam", "Hai năm rồi đó cháu. Đồi nhà ông Bảy giờ xanh mướt, cát không bay vào nữa."],
	["ong_ba", "Hồi cháu mới về, bà lo lắm. Đất bỏ hoang, cỏ mọc ngang người, gió cát thổi tối ngày."],
	["ong_ba", "Giờ thì cả làng nhìn vào nông trại của cháu mà làm theo."],
	["", "Mọi người ngồi quanh mâm cơm ngày Tết, nghe sóng vỗ dưới gành tới tận chiều."],
	["", "Hai năm ở Làng Vĩnh Hy đã trọn. Nông trại vẫn ở đây, mùa vẫn sẽ tới."]]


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
