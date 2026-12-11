class_name MailDB
extends RefCounted
## Letters that arrive in the farm mailbox: fixed ones on a given day (year 1), and a
## reminder from Bà Thào (ong_ba) on the eve of each festival. Progress tracks delivered / unread.

## id -> {"day": absolute day it arrives, "from": villager id, "text", "items": {id: count}}
const LETTERS := {
	"welcome": {"day": 1, "from": "ong_ba",
		"text": "Chào cháu về Làng Vĩnh Hy! Đất nhà ông Bảy bỏ hoang hai năm rồi, cỏ dại, đá với cành khô đầy cả, gió cát còn thổi vào tận ruộng. Bà gửi ít hạt củ cải để cháu gieo vụ đầu. Có gì cứ xuống làng tìm bà, hỏi trưởng thôn Thào là ai cũng biết.",
		"items": {"turnip_seed": 10}},
	"chest_tip": {"day": 2, "from": "anh_bay",
		"text": "Chào anh chị, em là Đạt, sinh viên mỏ, về làng phụ xưởng mộc nhà. Đồ đạc nhiều thì đóng cái rương gỗ mà cất: 50 gỗ là đủ, mở menu (E) vào trang Chế tạo. Gỗ thì cây với cành khô quanh trại không thiếu đâu! Em gửi trước ít gỗ.",
		"items": {"wood": 20}},
	"shop_hours": {"day": 3, "from": "ba_sau",
		"text": "Tạp hóa của cô mở từ 9 giờ sáng tới 5 giờ chiều. Hạt giống đổi theo mùa, đất cát trên đồi thì củ cải, khoai lên tốt lắm. Cháu nhớ ghé xem nhé.",
		"items": {}},
	"dinh_intro": {"day": 4, "from": "ong_ba",
		"text": "Cháu à, hôm nay gió cát lại thổi, cây non ngoài ruộng héo cả. Làng mình việc chung bỏ dở nhiều quá: đình dột, cột mọt, người trẻ đi hết. Bà con đang góp công ở đình để làm lại từng việc. Cháu ghé đình mở sổ công đức xem, góp được gì thì góp. Mỗi gian xong, làng sẽ có thêm cái hay cho cháu đấy!",
		"items": {}},
	# Sent the morning after the inauguration (Progress.deliver_mail), never by date.
	"dinh_thanks": {"day": 1 << 30, "from": "ong_ba",
		"text": "Cháu à, cả Làng Vĩnh Hy cảm ơn cháu. Đình làng mình giờ đẹp như hồi bà còn con gái. Có chút quà của bà con gửi cháu, đừng từ chối nhé. Mỗi lần đi ngang đình, cả làng lại nhắc tên cháu đấy.",
		"items": {"gold": 5000, "banh_chung": 5}},
	# Sent the morning the bus line opens (Progress.deliver_mail), never by date.
	"bus": {"day": 1 << 30, "from": "ong_ba",
		"text": "Cháu à, huyện cho chạy lại tuyến xe buýt Vĩnh Hy – Long Hải rồi. Trạm ở đầu làng phía Tây, cạnh tạp hóa Cô Mai. Xe chạy từ 7 giờ sáng tới 7 giờ tối, vé 50G một chiều. Trên thị trấn có chợ huyện, tiệm điện máy, bưu điện, cháu gửi quà về cho mẹ cũng tiện. Nhớ đón chuyến xe cuối kẻo lỡ nhé. Bà Thào.",
		"items": {}},
	"fishing": {"day": 2, "from": "ong_nam",
		"text": "Chào cháu, ông là Năm, ngư dân già của làng. Ghe ông nằm bến lâu rồi, giờ sáng nào ông cũng bày sạp cá ngoài bến (từ làng theo đường xuống phía Nam). Cháu ra đó gặp ông trước trưa nhé, ông có món quà cho người mới về.",
		"items": {}},
	"hai_arrives": {"day": 12, "from": "ong_ba",
		"text": "Cháu à, hôm nay làng có thêm người: cậu Hải, tình nguyện viên khôi phục san hô, về ở dưới bến ghe. Sáng nay cậu ấy lặn ra Bãi Nam rồi lên báo rạn san hô gần như chết hết. Cậu ấy ít nói nhưng hiểu biển lắm, cháu xuống bến chào cậu ấy một tiếng.",
		"items": {}},
	"phi_lao_seeds": {"day": 10, "from": "chu_tu",
		"text": "Bà Thào kể chuyện gió cát rồi. Gửi cháu 30 hạt phi lao. Gieo ở ruộng, tưới đều, năm ngày thành cây con. Đủ 30 cây thì ra tấm biển trên bãi cát, làng góp tay trồng một hàng. Ông Bảy ngày trước cũng trồng chỗ ấy. Lực.",
		"items": {"phi_lao_seed": 30}},
	"ladder": {"day": StoryDB.ATTIC_DAY, "from": "chu_tu",
		"text": "Mưa đêm qua to. Gác nhà ông Bảy lâu không ai lên, thế nào cũng dột. Ông để cái thang ở hiên nhà cháu rồi, leo lên mà chữa, ngói ở góc gác. Lực.",
		"items": {}},
	"storm": {"day": 166, "from": "ong_ba", # StoryDB.STORM_DAYS[0] - 3, the storm of year 2
		"text": "Đài báo bão về từ Thu 1 tới đêm Thu 3. Chằng mái nhà (5 dây thừng, tạp hóa Cô Mai có bán), kéo ghe lên bờ, thu hoạch được gì thì thu. Đêm Thu 3 nhà nào cần người thì chạy sang giúp. Bà Thào.",
		"items": {}},
	"cho_ca_soon": {"day": 20, "from": "ba_sau", # ProjectDB cho_ca gather_day
		"text": "Cháu ơi, Hạ này làng tính họp lại chợ cá sáng. Rau củ mùa Xuân của cháu đừng bán hết, để dành mỗi thứ một ít (ba loại) góp ở đình nhé, hết mùa là không còn đâu.",
		"items": {}},
	"tools": {"day": 9, "from": "chu_tu",
		"text": "Gốc lớn, đá to thì rìu cuốc thường chịu thua. Gom quặng đồng dưới mỏ, mang ra lò. Ông nâng cấp cho. Đừng xuống sâu quá. Lực.",
		"items": {}},
	"thanks_y3": {"day": ProgressionDB.ENDING_DAY, "from": "ong_ba",
		"text": "Cháu à, bà viết mấy dòng này thay lời cả Làng Vĩnh Hy. Hai năm qua, nhờ có cháu mà đình được trùng tu, chợ phiên lại họp, đường lên Lăng Ông đã thông. Ông Bảy nơi chín suối chắc vui lắm khi thấy đất nhà mình xanh lại. Chúc cháu năm mới mạnh khỏe, mùa nào cũng được mùa.",
		"items": {"gold": 10000, "banh_chung": 3}},
	"school": {"day": 12, "from": "co_hanh",
		"text": "Chào bạn! Mình là Hạnh, dạy ở điểm trường của làng. Lớp chỉ còn mười mấy đứa, mà đứa nào cũng hỏi về người mới trên đồi. Hôm nào rảnh ghé chơi nhé.",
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
	if id.begins_with("mom:"): # "mom:<parcel number>:<item sent>", from the Long Hải post office
		return LongHaiDB.mom_letter(id)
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
