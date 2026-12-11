class_name LongHaiServices
extends Node
## What runs in and around Thị trấn Long Hải: the bus between the village's west gate and the
## town (fare each way, opening hours, chapter gate) the district market (buy, sell), the electronics shop and the post office (parcels to mother), and the townsfolk (Resident each).

var residents: Array[Resident] = []
var _farm: Farm


func setup(farm: Farm) -> void:
	_farm = farm
	farm.town.bus_stop.interacted.connect(ask_bus.bind("long_hai"))
	farm.long_hai.bus_stop.interacted.connect(ask_bus.bind("town"))
	farm.long_hai.doors.cho.interacted.connect(market)
	farm.long_hai.doors.dien_may.interacted.connect(_open.bind("dien_may"))
	farm.long_hai.doors.buu_dien.interacted.connect(post_office)
	var origin := Vector2i(farm.long_hai.position / MapBuilder.TILE)
	for id: String in TownDB.TOWNSFOLK:
		var r := Resident.new(id, "long_hai", origin + LongHaiArea.HOMES[id], Rect2i(-4, -1, 9, 4), {}, farm.map._entities)
		r.villager.area.interacted.connect(farm.social.interact.bind(r.villager))
		residents.append(r)


## Puts the townsfolk where their schedule has them at `hour`.
func refresh(hour: float) -> void:
	for r in residents:
		r.refresh(hour, _farm.zone == r.zone_id)


## The bus to `to` ("long_hai" or "town"): a word when it does not run yet, else the fare asked.
func ask_bus(to: String) -> void:
	if Visit.is_guest():
		GameState.notify("Xe buýt chỉ chở người trong làng.")
		Sfx.play("error")
		return
	if not Progress.bus_runs():
		_farm.dialogue_requested.emit("Trạm xe buýt", LongHaiDB.NOT_YET)
		return
	var text := "Xe về %s. Vé %dG một chiều, chạy %d:00–%d:00." % [WorldDB.zone_name(to), LongHaiDB.FARE,
		LongHaiDB.BUS_HOURS[0], LongHaiDB.BUS_HOURS[1]]
	_farm.choice_requested.emit("Trạm xe buýt", text,
		[["go", "Lên xe (%dG)" % LongHaiDB.FARE, ""], ["", "Thôi", ""]],
		func(k: String) -> void:
			if k == "go" and pay_bus():
				_farm.travel_requested.emit(to))


func bus_running(hour: float) -> bool:
	return hour >= LongHaiDB.BUS_HOURS[0] and hour < LongHaiDB.BUS_HOURS[1]


## Pays the fare. False (with a message) out of hours or short of money.
func pay_bus() -> bool:
	if not bus_running(GameTime.get_day_hour()):
		GameState.notify("Xe buýt chạy từ %d:00 đến %d:00." % LongHaiDB.BUS_HOURS)
		Sfx.play("error")
		return false
	if not GameState.spend_gold(LongHaiDB.FARE):
		GameState.notify("Không đủ %dG tiền vé xe." % LongHaiDB.FARE)
		Sfx.play("error")
		return false
	return true


## The district market's door: buy seeds and saplings (shop panel) or sell the stack in hand.
func market() -> void:
	if Visit.is_guest():
		GameState.notify("Chợ huyện chỉ tiếp người trong làng.")
		Sfx.play("error")
		return
	if not ShopDB.is_open("cho_huyen", GameTime.get_day_hour()):
		GameState.notify("%s đã đóng cửa. Giờ mở cửa: %s." % [ShopDB.shop("cho_huyen").name, ShopDB.hours_text("cho_huyen")])
		Sfx.play("error")
		return
	var options: Array = [["buy", "Mua hạt giống, cây giống", ""]]
	var held := GameState.selected_id()
	if held != "" and ItemDB.get_type(held) in LongHaiDB.SELL_TYPES:
		var s: Dictionary = GameState.slots[GameState.selected]
		var total := LongHaiDB.sell_price(held, GameState.q_of(s)) * int(s.count)
		options.append(["sell", "Bán %d %s (%dG)" % [s.count, ItemDB.get_item_name(held).to_lower(), total], ""])
	options.append(["", "Thôi", ""])
	_farm.choice_requested.emit("Chợ huyện", "Chợ huyện Long Hải: mua hạt giống, cây giống trái mùa; thu mua nông sản, cá, đồ hái lượm giá cao hơn trong làng.",
		options, func(k: String) -> void:
			if k == "buy":
				_farm.shop_requested.emit("cho_huyen")
			elif k == "sell":
				var name := ItemDB.get_item_name(GameState.selected_id()).to_lower()
				var n: int = int(GameState.slots[GameState.selected].count) if GameState.slots[GameState.selected] != null else 0
				var got := sell_selected()
				if got > 0:
					GameState.notify("Bán %d %s được %dG." % [n, name, got])
					Sfx.play("coin"))


## Sells the whole selected stack (crops, fish, forage) for gold now. Returns the gold, 0 if the
## market does not buy it.
func sell_selected() -> int:
	var id := GameState.selected_id()
	if id == "" or not ItemDB.get_type(id) in LongHaiDB.SELL_TYPES:
		return 0
	var s: Dictionary = GameState.slots[GameState.selected]
	var total := LongHaiDB.sell_price(id, GameState.q_of(s)) * int(s.count)
	GameState.remove_at(GameState.selected, int(s.count))
	GameState.add_gold(total)
	Progress.add_stat("earned", total)
	return total


## A plain shop's door: its panel in opening hours, else a word (as Farm._open_shop).
func _open(id: String) -> void:
	if Visit.is_guest():
		GameState.notify("Cửa hàng chỉ tiếp người trong làng.")
		Sfx.play("error")
		return
	if not ShopDB.is_open(id, GameTime.get_day_hour()):
		GameState.notify("%s đã đóng cửa. Giờ mở cửa: %s." % [ShopDB.shop(id).name, ShopDB.hours_text(id)])
		Sfx.play("error")
		return
	Sfx.play("door")
	_farm.shop_requested.emit(id)


## The post office's door: send the item in hand to mother (once a week, LongHaiDB.POST_FEE).
func post_office() -> void:
	if Visit.is_guest():
		GameState.notify("Bưu điện chỉ nhận thư của người trong làng.")
		Sfx.play("error")
		return
	var h := GameTime.get_day_hour()
	if h < LongHaiDB.POST_HOURS[0] or h >= LongHaiDB.POST_HOURS[1]:
		GameState.notify("Bưu điện đã đóng cửa. Giờ mở cửa: %d:00–%d:00." % LongHaiDB.POST_HOURS)
		Sfx.play("error")
		return
	var held := GameState.selected_id()
	var why := post_block(held)
	if why != "":
		_farm.dialogue_requested.emit("Bưu điện", why + " (Mỗi tuần gửi được một món.)")
		return
	_farm.choice_requested.emit("Bưu điện", "Cô Thu: \"Gửi cho mẹ cháu một món, tem %dG. Vài hôm nữa có thư hồi âm.\"" % LongHaiDB.POST_FEE,
		[["send", "Gửi 1 %s cho mẹ (%dG)" % [ItemDB.get_item_name(held).to_lower(), LongHaiDB.POST_FEE], ""], ["", "Thôi", ""]],
		func(k: String) -> void:
			if k == "send" and send_parcel(held) == "":
				GameState.notify("Đã gửi. Vài hôm nữa mẹ hồi âm.")
				Sfx.play("coin"))


## Why `item` cannot go to mother now ("" when it can): she lives in the village now, a parcel
## was already sent this week, her answer is still on the way, nothing fit to send in hand, or
## no money for the stamp.
func post_block(item: String) -> String:
	if Progress.stat_value("mother_moves_back") > 0:
		return "Mẹ cháu giờ ở ngay trong làng rồi, cần gì gửi qua bưu điện nữa."
	if Progress.post.week == (GameTime.day - 1) / 7:
		return "Tuần này cháu đã gửi cho mẹ rồi."
	if Progress.post.reply > 0:
		return "Thư hồi âm của mẹ cháu còn đang trên đường."
	if item == "" or ItemDB.get_type(item) in [ItemDB.TYPE_TOOL, ItemDB.TYPE_KEEPSAKE]:
		return "Cháu cầm món muốn gửi trên tay đã; dụng cụ và kỷ vật thì không gửi được."
	if GameState.gold < LongHaiDB.POST_FEE:
		return "Không đủ %dG tiền tem." % LongHaiDB.POST_FEE
	return ""


## Sends one of the item in hand to mother: pays, takes it, books her answer. "" or why not.
func send_parcel(item: String) -> String:
	var why := post_block(item)
	if why != "" or GameState.selected_id() != item:
		return why if why != "" else "Cháu cầm món muốn gửi trên tay đã."
	GameState.spend_gold(LongHaiDB.POST_FEE)
	GameState.remove_at(GameState.selected, 1)
	Progress.post = {"week": (GameTime.day - 1) / 7, "count": Progress.post.count + 1,
		"reply": GameTime.day + LongHaiDB.POST_DAYS, "item": item}
	return ""
