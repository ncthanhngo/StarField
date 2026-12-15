class_name NewcomerServices
extends Node
## The second-year newcomers' places (NewcomerDB): Lan Anh's medicine stall in town, Khuê's
## kiln at the ferry, the offerings table at the mountain pagoda, and the forest path up the
## mountain. Also keeps the three newcomers (Resident) in their yards.

const HAI_CELL := Vector2i(13, 13) # ferry-local cell where Hải keeps his diving gear, on the sand west of the pier
const HERB_CELL := Vector2i(4, 34) # town-local cell of the herb stall, below the clinic
const STALL_TEX: Texture2D = preload("res://assets/sprites/market_stall.png")

var residents: Array[Resident] = []
var extras: Array[Resident] = [] # TownDB.EXTRAS
var herb_stall: Interactable
var _farm: Farm
var _rng := RandomNumberGenerator.new()


func setup(farm: Farm) -> void:
	_farm = farm
	_rng.seed = 5353
	var map := farm.map
	var town := farm.town
	var stall := map.add_prop("HerbStall", STALL_TEX, town.spot(HERB_CELL) + Vector2(0, 7), Rect2(-14, -6, 28, 6),
		Rect2(64, 0, 32, 32), 30.0)
	herb_stall = map._add_interactable(stall, "Quầy thuốc trạm y tế", Vector2(0, 2), Vector2(30, 10))
	herb_stall.needs_interact = true
	herb_stall.interacted.connect(herbal)
	farm.ferry.kiln.interacted.connect(pottery)
	farm.mountain.altar.interacted.connect(altar)
	farm.forest.mountain_path.interacted.connect(climb)
	var town_origin := Vector2i(town.position / MapBuilder.TILE)
	var ferry_origin := Vector2i(farm.ferry.position / MapBuilder.TILE)
	residents = [
		Resident.new("thay_luc", "town", town_origin + HERB_CELL + Vector2i(0, 1), Rect2i(-3, 0, 7, 3),
			{town_origin + HERB_CELL: true, town_origin + HERB_CELL + Vector2i(-1, 0): true}, map._entities),
		Resident.new("chi_thoa", "ferry", ferry_origin + FerryArea.KILN_CELL + Vector2i(0, 1), Rect2i(-4, 0, 9, 3), {}, map._entities),
		Resident.new("su_tinh", "mountain", farm.mountain.door_cell, MountainArea.YARD, {}, map._entities),
		Resident.new("hai", "ferry", ferry_origin + HAI_CELL, Rect2i(-3, -1, 7, 3), {}, map._entities),
	]
	# Biển Vàng B: at the mine's mouth on Thác Mây (they come only after that choice)
	var thac: LayoutZone = farm.zones["thac"]
	var mouth := Vector2i(thac.position / MapBuilder.TILE) + thac.layout.marker("cave")
	residents.append(Resident.new("ong_quyen", "thac", mouth + Vector2i(-4, 2), Rect2i(-3, 0, 7, 3), {}, map._entities))
	for r in residents:
		r.villager.area.interacted.connect(farm.social.interact.bind(r.villager))
	extras = [
		Resident.new("tho_mo", "thac", mouth + Vector2i(-3, 1), Rect2i(0, 0, 1, 1), {}, map._entities),
		Resident.new("khach_du_lich", "thac", mouth + Vector2i(2, 3), Rect2i(-1, -1, 3, 3), {}, map._entities),
	]
	for r in extras:
		r.villager.area.interacted.connect(_extra_word.bind(r.villager))


## A word from a face at the heritage mine (TownDB.EXTRAS): no gifts, no friendship.
func _extra_word(v: Villager) -> void:
	if _farm.zone != "thac":
		return
	v.look_at_point(_farm.player.global_position)
	Sfx.play("talk")
	var pool: Array = v.data.lines[0]
	_farm.dialogue_requested.emit(v.data.name, pool[(GameTime.day + GameTime.total_minutes / 60) % pool.size()])


func refresh(hour: float) -> void:
	for r in extras:
		r.refresh(hour, _farm.zone == r.zone_id)
	for r in residents:
		r.refresh(hour, _farm.zone == r.zone_id)


## The newcomer near `feet` in the current zone with a heart scene waiting, or "".
func scene_near(feet: Vector2) -> String:
	for r in residents:
		if r.zone_id == _farm.zone and r.is_near(feet) and not Progress.next_heart_event(true, r.id).is_empty():
			return r.id
	return ""


func climb() -> void:
	_farm.travel_requested.emit("mountain")


## Lan Anh's stall: medicines, and this season's herb she asks for.
func herbal() -> void:
	if not Progress.arrived("thay_luc"):
		_farm.dialogue_requested.emit("Quầy thuốc", "Quầy bỏ trống, phủ một lớp bụi. Bà con nói xã sắp cử bác sĩ về làng.")
		return
	if not ShopDB.is_open("herbal", GameTime.get_day_hour()):
		GameState.notify("Sạp thuốc nam mở %s." % ShopDB.hours_text("herbal"))
		return
	var req: Array = NewcomerDB.HERB_REQUESTS[GameTime.season()]
	var key := herb_key()
	var options := [["buy", "Mua thuốc", ""]]
	if not Progress.orders_done.has(key):
		options.append(["herb", "Giao %d %s (Lan Anh nhờ mùa này)" % [req[1], ItemDB.get_item_name(req[0])], ""])
	options.append(["", "Thôi", ""])
	_farm.choice_requested.emit(ShopDB.SHOPS.herbal.name, "Thuốc bổ, dầu gió, cao sâm. Mùa này trạm cần %d %s." % [req[1],
		ItemDB.get_item_name(req[0]).to_lower()], options, func(k: String) -> void:
			if k == "buy":
				_farm.shop_requested.emit("herbal")
			elif k == "herb":
				var why := give_herb()
				Sfx.play("coin" if why == "" else "error")
				_farm.dialogue_requested.emit(TownDB.VILLAGERS.thay_luc.name, "Đúng thứ trạm đang thiếu. Cảm ơn bạn, cầm lấy chút quà." if why == "" else why))


static func herb_key() -> String:
	return "herb:%d:%s" % [GameTime.year(), GameTime.season()]


## Brings Thầy Lucs this season's herb. Returns "" or why not.
func give_herb() -> String:
	var req: Array = NewcomerDB.HERB_REQUESTS[GameTime.season()]
	if Progress.orders_done.has(herb_key()):
		return "Mùa này trạm đủ rồi, cảm ơn bạn."
	if GameState.count_of(req[0]) < req[1]:
		return "Tôi cần %d %s, bạn mới có %d." % [req[1], ItemDB.get_item_name(req[0]).to_lower(), GameState.count_of(req[0])]
	GameState.remove_item(req[0], req[1])
	Progress.orders_done[herb_key()] = true
	Progress._give_reward(NewcomerDB.HERB_REWARD, "parcel:%d:herb" % GameTime.day, TownDB.VILLAGERS.thay_luc.name)
	Progress.add_friendship("thay_luc", NewcomerDB.HERB_FRIENDSHIP)
	Progress.add_stat("herb_quests")
	return ""


## Khuê's kiln: sells clay to her, swaps artifacts the đình already holds for pottery.
func pottery() -> void:
	if not Progress.arrived("chi_thoa"):
		_farm.dialogue_requested.emit("Lò gốm", "Lò gốm nguội lạnh, bỏ không đã lâu. Đất sét quanh bến vẫn còn tốt.")
		return
	var options := [["clay", "Bán đất sét (%dG một cục, có %d)" % [NewcomerDB.CLAY_PRICE, GameState.count_of("dat_set")], ""],
		["swap", "Đổi cổ vật đình đã có lấy đồ gốm", ""], ["", "Thôi", ""]]
	_farm.choice_requested.emit("Lò gốm Khuê", "Đất sét mình mua hết. Cổ vật trùng thì mình đổi đồ gốm trang trí.", options,
		func(k: String) -> void:
			if k == "clay":
				var gold := sell_clay()
				GameState.notify("Bán đất sét được %dG." % gold if gold > 0 else "Không có đất sét trong túi.")
			elif k == "swap":
				var got := swap_artifacts()
				GameState.notify("Đổi được %d món gốm." % got if got > 0 else "Không có cổ vật nào đình đã có trong túi."))


## Sells every lump of clay in the bag. Returns the gold.
func sell_clay() -> int:
	var n := GameState.count_of("dat_set")
	GameState.remove_item("dat_set", n)
	GameState.add_gold(n * NewcomerDB.CLAY_PRICE)
	if n > 0:
		Sfx.play("coin")
	return n * NewcomerDB.CLAY_PRICE


## Each artifact in the bag that the đình already holds becomes a piece of pottery. Returns how many.
func swap_artifacts() -> int:
	var got := 0
	for id: String in HeritageDB.ids():
		while Progress.heritage.has(id) and GameState.count_of(id) > 0:
			var pot: String = NewcomerDB.POTTERY[(Progress.stats.get("pottery", 0)) % NewcomerDB.POTTERY.size()]
			if not GameState.can_fit(pot):
				return got
			GameState.remove_item(id, 1)
			GameState.add_item(pot, 1)
			Progress.add_stat("pottery")
			got += 1
	if got > 0:
		Sfx.play("coin")
	return got


## The offerings table before the pagoda.
func altar() -> void:
	var options := []
	for i in NewcomerDB.ALTAR_TRADES.size():
		options.append([str(i), NewcomerDB.trade_text(i), ""])
	options.append(["", "Thôi", ""])
	_farm.choice_requested.emit("Bàn thờ Lăng Ông", "Dâng lễ lên bàn thờ, ông Từ Kha gửi lại lộc.", options,
		func(k: String) -> void:
			if k != "":
				var why := trade(int(k))
				Sfx.play("coin" if why == "" else "error")
				GameState.notify("Nhận lộc Lăng Ông." if why == "" else why))


## Makes altar trade `i`. Returns "" or why not.
func trade(i: int) -> String:
	var t: Array = NewcomerDB.ALTAR_TRADES[i]
	for id: String in t[0]:
		if GameState.count_of(id) < t[0][id]:
			return "Cần %d %s." % [t[0][id], ItemDB.get_item_name(id).to_lower()]
	if not GameState.can_fit(t[1][0]):
		return GameState.bag_full_text()
	for id: String in t[0]:
		GameState.remove_item(id, t[0][id])
	GameState.add_item(t[1][0], t[1][1])
	Progress.add_stat("offerings")
	return ""
