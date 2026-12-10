class_name TownServices
extends RefCounted
## What the third street's buildings do when the player knocks (TownArea.BUILDINGS):
## the clinic restores energy for a fee, the đình's notice board tells what is coming,
## the school and the homes answer according to who is in.

const CLINIC_HOURS := [9, 17]
const CLINIC_FEE := 150
const SCHOOL_HOURS := [8, 15]

var farm: Farm


func _init(f: Farm) -> void:
	farm = f


func use(id: String) -> void:
	match id:
		"clinic": clinic()
		"dinh": dinh()
		"school": _school()
		_: _home(id)


## The đình: the notice board, the book of offerings for its restoration, and (while the
## story chapter asks for it) handing over things for the village's work.
func dinh() -> void:
	if Visit.is_guest(): # the đình's books are the host's village: a guest only reads the board
		farm.dialogue_requested.emit("Bảng tin đình làng", board_text(GameTime.day))
		return
	var options := [["board", "Xem bảng tin", ""], ["book", "Sổ công đức", ""]]
	if Progress.chapter_done.has(OrderDB.OPEN_CHAPTER):
		options.append(["orders", "Bảng đơn hàng", ""])
	if not Progress.pending_gives().is_empty():
		options.append(["give", "Góp việc làng", ""])
	if Progress.heritage_open():
		options.append(["heritage", "Nhà truyền thống", ""])
	if VillageNet.ready_to_use():
		options.append(["net", "Mạng lưới Về Làng", ""])
	options.append(["", "Thôi", ""])
	farm.choice_requested.emit("Đình làng", "Đình đang góp công đức để trùng tu.", options,
		func(k: String) -> void:
			if k == "board":
				farm.dialogue_requested.emit("Bảng tin đình làng", board_text(GameTime.day))
			elif k == "book":
				farm.bundles_requested.emit()
			elif k == "give":
				give_chapter_items()
			elif k == "heritage":
				give_artifacts()
			elif k == "orders":
				order_board()
			elif k == "net":
				network_board())


## "Mạng lưới Về Làng" (NetworkDB): the group's weekly quest and shared projects, giving from the
## bag, milestones to claim, the fishing contest board.
func network_board() -> void:
	var res := await VillageNet.refresh()
	if res.has("error"):
		farm.dialogue_requested.emit("Mạng lưới Về Làng", "Chưa đọc được bảng của nhóm (%s)." % res.error)
		return
	var lines: Array[String] = []
	var options := []
	for e: Dictionary in VillageNet.entries():
		var q: Dictionary = e.quest
		if not e.open:
			continue
		var state := "xong" if e.total >= e.goal else "%d/%d" % [e.total, e.goal]
		lines.append("%s%s: %s (bạn góp %d)" % ["Công trình · " if e.project else "Tuần này · ", q.name, state, e.mine])
		if e.total < e.goal and VillageNet.can_give(e) > 0:
			options.append(["give:" + e.key, "Góp %s cho %s" % [NetworkDB.what(q), q.name], ""])
	var due := VillageNet.claimable().size()
	if due > 0:
		options.append(["claim", "Nhận thưởng (%d mốc)" % due, ""])
	options.append(["fish", "Bảng Hội Thi Câu Cá liên làng", ""])
	options.append(["", "Thôi", ""])
	farm.choice_requested.emit("Mạng lưới Về Làng", "\n".join(lines), options,
		func(k: String) -> void:
			if k.begins_with("give:"):
				var said := await VillageNet.give(k.substr(5))
				Sfx.play("coin")
				farm.dialogue_requested.emit("Mạng lưới Về Làng", said)
			elif k == "claim":
				var said := await VillageNet.claim_all()
				Sfx.play("coin" if not said.is_empty() else "error")
				farm.dialogue_requested.emit("Mạng lưới Về Làng", " ".join(said) if not said.is_empty() else "Không còn mốc nào để nhận.")
			elif k == "fish":
				var groups := await VillageNet.contest_board()
				var rows: Array = groups.map(func(g: Dictionary) -> String: return "%s: %.1f kg" % [g.name, int(g.grams) / 1000.0])
				farm.dialogue_requested.emit("Hội Thi Câu Cá liên làng", "Ngày Thu 10, cá câu được trong làng mình tính cho cả nhóm.\n" +
					("\n".join(rows) if not rows.is_empty() else "Chưa nhóm nào có cá.")))


## This week's orders: bring one in, or read who needs what.
func order_board() -> void:
	var week := OrderDB.week_of(GameTime.day)
	var options := []
	var list: Array = OrderDB.orders(week)
	for i in list.size():
		var done := Progress.orders_done.has("%d:%d" % [week, i])
		options.append(["" if done else str(i), "%s — %dG%s" % [OrderDB.text(list[i]), list[i].gold, " (xong)" if done else ""], ""])
	options.append(["", "Thôi", ""])
	farm.choice_requested.emit("Bảng đơn hàng", "Mỗi Thứ Hai có đơn mới, hạn tới Chủ nhật. Chọn đơn để giao đồ.", options,
		func(k: String) -> void:
			if k == "":
				return
			var why := Progress.deliver_order(int(k))
			Sfx.play("coin" if why == "" else "error")
			farm.dialogue_requested.emit("Bảng đơn hàng", "Giao xong! %s cảm ơn bạn." % TownDB.VILLAGERS[list[int(k)].villager].name
				if why == "" else why))


## Hands over what the chapter's "give" tasks need from the bag, and says what is still missing.
func give_chapter_items() -> void:
	var done := Progress.give_chapter_items()
	var left: Array = Progress.pending_gives().map(func(t: Dictionary) -> String: return t.text)
	var text := "Đã góp: %s." % "; ".join(done) if not done.is_empty() else "Trong túi chưa đủ đồ để góp."
	if not left.is_empty():
		text += "\nCòn cần: %s." % "; ".join(left)
	Sfx.play("coin" if not done.is_empty() else "error")
	farm.dialogue_requested.emit("Đình làng", text)


## The Nhà truyền thống beside the đình takes one of each artifact it does not have yet.
func give_artifacts() -> void:
	var given := Progress.donate_artifacts()
	var have := "Tủ trưng bày có %d/%d cổ vật." % [Progress.heritage.size(), HeritageDB.count()]
	var text: String
	if given.is_empty():
		text = "Cụ giữ nhà truyền thống lật từng món trong túi bạn: \"Chưa có món nào mới. Đào ô đất xáo, câu cá, mở rương ở mỏ là gặp thôi.\"\n" + have
	else:
		var names: Array = given.map(func(id: String) -> String: return ItemDB.get_item_name(id))
		text = "Đã góp: %s.\n%s\n(Chuyện của từng món xem ở menu, Bộ sưu tập, trang Cổ vật.)" % [", ".join(names), have]
	Sfx.play("coin" if not given.is_empty() else "select")
	farm.dialogue_requested.emit("Nhà truyền thống", text)


func clinic() -> void:
	var h := GameTime.get_day_hour()
	if h < CLINIC_HOURS[0] or h >= CLINIC_HOURS[1]:
		GameState.notify("Trạm y tế mở cửa từ %d:00 tới %d:00." % CLINIC_HOURS)
		return
	if GameState.energy >= GameState.MAX_ENERGY and GameState.health >= GameState.max_health():
		farm.dialogue_requested.emit("Trạm y tế", "Y tá đo huyết áp cho bạn: khoẻ re! Không cần khám đâu.")
		return
	farm.choice_requested.emit("Trạm y tế", "Khám và truyền nước: hồi đầy thể lực và máu, giá %dG." % CLINIC_FEE,
		[["heal", "Khám (%dG)" % CLINIC_FEE, ""], ["", "Thôi", ""]],
		func(k: String) -> void: if k == "heal": heal())


## Pays the fee and fills up energy and health. Returns false without enough gold.
func heal() -> bool:
	if not GameState.spend_gold(CLINIC_FEE):
		GameState.notify("Không đủ %dG để khám." % CLINIC_FEE)
		Sfx.play("error")
		return false
	GameState.add_energy(GameState.MAX_ENERGY)
	GameState.heal(GameState.max_health())
	Sfx.play("eat")
	GameState.notify("Khám xong, người khoẻ hẳn ra.")
	return true


## Tomorrow's weather, the next festival and birthdays in the coming week.
static func board_text(day: int) -> String:
	var lines: Array[String] = ["Ngày mai: %s." % GameTime.WEATHER_NAMES[GameTime.weather_for(day + 1)]]
	for d in range(day, day + GameTime.DAYS_PER_SEASON * 4):
		var f := TownDB.festival(d)
		if not f.is_empty():
			lines.append("Lễ hội sắp tới: %s (%s)." % [f.name, "hôm nay" if d == day else "còn %d ngày" % (d - day)])
			break
	for d in range(day, day + 7):
		var v := TownDB.birthday_of(d)
		if v != "":
			lines.append("Sinh nhật %s: %s." % [TownDB.VILLAGERS[v].name, "hôm nay" if d == day else "còn %d ngày" % (d - day)])
	return "\n".join(lines)


func _school() -> void:
	var h := GameTime.get_day_hour()
	if h >= SCHOOL_HOURS[0] and h < SCHOOL_HOURS[1]:
		farm.dialogue_requested.emit("Lớp học", "Tiếng bọn trẻ đồng thanh đọc bài vọng ra: \"Bầu ơi thương lấy bí cùng...\" Đang giờ học, không nên làm phiền.")
	else:
		farm.dialogue_requested.emit("Lớp học", "Lớp đã tan. Trên bảng còn dòng chữ phấn: \"Ngày mai học bài Bốn mùa\".")


func _home(id: String) -> void:
	var owner := "ong_nam" if id == "nam_house" else "co_hanh"
	var v: Villager = farm.town.villagers[owner]
	var name: String = TownDB.VILLAGERS[owner].name
	if not v.present and v.door_cell == TownArea.BUILDINGS[id].door:
		var you := "cháu" if owner == "ong_nam" else "bạn"
		farm.dialogue_requested.emit(name, "(Từ trong nhà) Ai đấy? À, %s đấy à. Muộn rồi, mai ghé chơi nhé!" % you)
	else:
		GameState.notify("%s: %s đi vắng." % [TownArea.BUILDINGS[id].name, name])
