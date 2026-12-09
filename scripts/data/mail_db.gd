class_name MailDB
extends RefCounted
## Letters that arrive in the farm mailbox: fixed ones on a given day (year 1), and a
## reminder from Ông Ba on the eve of each festival. Progress tracks delivered / unread.

## id -> {"day": absolute day it arrives, "from": villager id, "text", "items": {id: count}}
const LETTERS := {
	"welcome": {"day": 1, "from": "ong_ba",
		"text": "Chào cháu về xóm Trăng Non! Mảnh đất của ông bà cháu bỏ hoang lâu rồi, cỏ dại, đá với cành khô đầy cả. Ông gửi ít hạt củ cải để cháu gieo vụ đầu. Có gì cứ ra làng tìm ông.",
		"items": {"turnip_seed": 10}},
	"chest_tip": {"day": 2, "from": "anh_bay",
		"text": "Chào bạn, mình là Bảy thợ mộc. Đồ đạc nhiều thì đóng cái rương gỗ mà cất: 50 gỗ là đủ, mở menu (E) vào trang Chế tạo. Gỗ thì cây với cành khô quanh trại không thiếu đâu!",
		"items": {"wood": 20}},
	"shop_hours": {"day": 3, "from": "ba_sau",
		"text": "Tiệm tạp hoá của bà mở từ 9 giờ sáng tới 5 giờ chiều. Hạt giống đổi theo mùa, con nhớ ghé xem nhé.",
		"items": {}},
	"dinh_intro": {"day": 4, "from": "ong_ba",
		"text": "Cháu à, đình làng mình xuống cấp lắm rồi: mái dột, cột mọt. Làng đang góp công đức để trùng tu. Cháu ghé đình mở sổ công đức xem, góp được gì thì góp. Mỗi gian xong, làng sẽ có thêm cái hay cho cháu đấy!",
		"items": {}},
	# Sent the morning after the inauguration (Progress.deliver_mail), never by date.
	"dinh_thanks": {"day": 1 << 30, "from": "ong_ba",
		"text": "Cháu à, cả làng cảm ơn cháu. Đình làng mình giờ đẹp như hồi ông còn nhỏ. Có chút quà của bà con gửi cháu, đừng từ chối nhé. Mỗi lần đi ngang đình, cả làng lại nhắc tên cháu đấy.",
		"items": {"gold": 5000, "banh_chung": 5}},
	"fishing": {"day": 5, "from": "ong_nam",
		"text": "Ông gửi cháu cái cần câu cũ của ông, còn tốt lắm. Cá sông với cá ao làng khác nhau đấy, rảnh thì thử cả hai. Kèm mấy nắm cơm mang theo mà ăn.",
		"items": {"fishing_rod": 1, "fish_rice": 2}},
	"tools": {"day": 9, "from": "chu_tu",
		"text": "Gốc cây lớn với tảng đá to thì rìu cuốc thường chịu thua. Gom quặng đồng trong hang rồi mang ra lò rèn, chú nâng cấp cho.",
		"items": {}},
	"thanks_y3": {"day": ProgressionDB.ENDING_DAY, "from": "ong_ba",
		"text": "Cháu à, ông viết mấy dòng này thay lời cả làng. Hai năm qua, nhờ có cháu mà đình được trùng tu, chợ phiên lại họp, đường lên chùa đã thông. Ông bà cháu nơi chín suối chắc vui lắm. Chúc cháu năm mới mạnh khỏe, mùa nào cũng được mùa.",
		"items": {"gold": 10000, "banh_chung": 3}},
	"school": {"day": 12, "from": "co_hanh",
		"text": "Chào bạn! Mình dạy ở lớp học làng. Bọn nhỏ hay hỏi về trang trại bên sông lắm. Hôm nào rảnh ghé chơi nhé.",
		"items": {}},
}


static func letter(id: String) -> Dictionary:
	if LETTERS.has(id):
		return LETTERS[id]
	if id.begins_with("chapter:"):
		var n := int(id.get_slice(":", 1))
		var c := ProgressionDB.chapter(n)
		return {"from": c.from, "items": {},
			"text": "Chương %d: %s.\n%s\n(Xem việc cần làm trong menu, trang Nhiệm vụ.)" % [n, c.name, c.letter]}
	if id.begins_with("award:"): # "award:<year>:<ears>", the morning of the year-end vote
		var ears := int(id.get_slice(":", 2))
		return {"from": "ong_ba", "items": {"gold": 2000 * ears},
			"text": "Cháu à, hôm nay làng bình bầu nông hộ tiêu biểu năm %s. Trang trại của cháu được: %s. Có chút tiền thưởng của làng, cháu ghé đình chung vui nhé!" % [
				id.get_slice(":", 1), ProgressionDB.AWARD_NAMES[ears]]}
	if id.begins_with("fest:"):
		var f: Dictionary = TownDB.festival(int(id.get_slice(":", 2)) + 1)
		return {"from": "ong_ba", "items": {},
			"text": "Mai là %s ở làng, từ %d:00 tới %d:00. Cả làng mong cháu tới chung vui!" % [f.name, f.hours[0], f.hours[1]]}
	return {}


## Letter ids due on `day` (fixed ones up to that day, and tomorrow's festival).
static func due(day: int) -> Array[String]:
	var out: Array[String] = []
	for id: String in LETTERS:
		if LETTERS[id].day <= day:
			out.append(id)
	if not TownDB.festival(day + 1).is_empty():
		out.append("fest:%s:%d" % [TownDB.festival(day + 1).id, day])
	return out
