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


## The đình: the notice board, or the book of offerings for its restoration.
func dinh() -> void:
	farm.choice_requested.emit("Đình làng", "Đình đang góp công đức để trùng tu.",
		[["board", "Xem bảng tin", ""], ["book", "Sổ công đức", ""], ["", "Thôi", ""]],
		func(k: String) -> void:
			if k == "board":
				farm.dialogue_requested.emit("Bảng tin đình làng", board_text(GameTime.day))
			elif k == "book":
				farm.bundles_requested.emit())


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
