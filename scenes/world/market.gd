class_name Market
extends Node
## The Sunday market (MarketDB) on the village square: the player's stall, where villagers buy
## one thing every SALE_MINUTES while the market is open, and the travelling merchants' stall.
## What lies on the stall is Progress.market.stall, so it stays there from week to week.

const STALL_CELL := Vector2i(21, 18) # town-local cell, clear of the fountain and benches
const TEX: Texture2D = preload("res://assets/sprites/market_stall.png")

var _farm: Farm
var _rng := RandomNumberGenerator.new()
var _nodes: Array[StaticBody2D] = []
var stall_area: Interactable
var merchant_area: Interactable


func setup(farm: Farm) -> void:
	_farm = farm
	_rng.seed = 4242
	var town := farm.town
	var map := farm.map
	var mine := map.add_prop("MarketStall", TEX, town.spot(STALL_CELL) + Vector2(0, 7), Rect2(-14, -6, 28, 6),
		Rect2(0, 0, 32, 32), 30.0)
	stall_area = map._add_interactable(mine, "Sạp chợ của bạn", Vector2(0, 2), Vector2(30, 10))
	# The merchants use the festival game stall's spot (no festival falls on a Sunday).
	var trader := map.add_prop("MerchantStall", TEX, town._world(TownArea.STALL_CELL) + Vector2(16, 15), Rect2(-14, -6, 28, 6),
		Rect2(32, 0, 32, 32), 30.0)
	merchant_area = map._add_interactable(trader, "Sạp thương lái", Vector2(0, 2), Vector2(30, 10))
	for a: Interactable in [stall_area, merchant_area]:
		a.needs_interact = true
	_nodes = [mine, trader]
	stall_area.interacted.connect(open_stall)
	merchant_area.interacted.connect(open_merchants)
	GameTime.day_started.connect(func(_d: int) -> void: refresh())
	GameTime.time_changed.connect(_on_time)
	refresh()


## The stalls stand on market days only.
func refresh() -> void:
	var on := MarketDB.is_market_day(GameTime.day)
	for n in _nodes:
		n.visible = on
		n.collision_layer = 1 if on else 0
	for a: Interactable in [stall_area, merchant_area]:
		a.set_deferred("monitorable", on)


func open_stall() -> void:
	var stall: Array = Progress.market.stall
	var lines: Array[String] = []
	for s: Dictionary in stall:
		lines.append("%d %s" % [s.count, ItemDB.quality_name(s.id, s.q)])
	var text := "Sạp: %s.\nChợ mở %d:00–%d:00, cứ nửa giờ có người mua một món, đồ người ta thích bán đắt hơn." % [
		", ".join(lines) if not lines.is_empty() else "chưa bày gì", MarketDB.HOURS[0], MarketDB.HOURS[1]]
	var options := [["put", "Bày món đang cầm", ""], ["take", "Dọn hàng về túi", ""], ["", "Thôi", ""]]
	_farm.choice_requested.emit("Sạp chợ của bạn", text, options, func(k: String) -> void:
		if k == "put":
			put_selected()
		elif k == "take":
			take_all())


## Puts the held stack on the stall. Returns false (and says why) when it cannot.
func put_selected() -> bool:
	var slot: Variant = GameState.slots[GameState.selected]
	if slot == null or ItemDB.get_type(slot.id) == ItemDB.TYPE_TOOL or ItemDB.get_item(slot.id).get("sell", 0) <= 0:
		GameState.notify("Cầm món muốn bán trên tay rồi bày.")
		return false
	var stall: Array = Progress.market.stall
	var q := GameState.q_of(slot)
	for s: Dictionary in stall:
		if s.id == slot.id and s.q == q:
			s.count += slot.count
			GameState.remove_at(GameState.selected, slot.count)
			Sfx.play("plant")
			return true
	if stall.size() >= MarketDB.STALL_SLOTS:
		GameState.notify("Sạp chỉ bày được %d món." % MarketDB.STALL_SLOTS)
		return false
	stall.append({"id": slot.id, "count": slot.count, "q": q})
	GameState.remove_at(GameState.selected, slot.count)
	Sfx.play("plant")
	return true


func take_all() -> void:
	var stall: Array = Progress.market.stall
	for s: Dictionary in stall.duplicate():
		var left := GameState.add_item(s.id, s.count, s.q)
		if left == 0:
			stall.erase(s)
		else:
			s.count = left
	if not stall.is_empty():
		GameState.notify("Túi đầy, còn để lại trên sạp.")


## One sale: a villager buys one thing off the stall. Returns the gold made (0: nothing sold).
func sell_one() -> int:
	var stall: Array = Progress.market.stall
	if stall.is_empty():
		return 0
	var s: Dictionary = stall[_rng.randi_range(0, stall.size() - 1)]
	var who: String = TownDB.VILLAGER_ORDER[_rng.randi_range(0, TownDB.VILLAGER_ORDER.size() - 1)]
	var gold := MarketDB.sale_price(who, s.id, s.q)
	GameState.add_gold(gold)
	Progress.add_stat("market_sales")
	if Progress.market.get("last_day", 0) != GameTime.day:
		Progress.market.last_day = GameTime.day
		Progress.add_stat("market_days")
	s.count -= 1
	if s.count <= 0:
		stall.erase(s)
	if _farm.zone == "town":
		GameState.notify("%s mua 1 %s ở sạp (+%dG)." % [TownDB.VILLAGERS[who].name, ItemDB.get_item_name(s.id), gold])
		Sfx.play("coin")
	return gold


func _on_time(day: int, hour: int, minute: int) -> void:
	if minute % MarketDB.SALE_MINUTES == 0 and MarketDB.is_open(day, hour + minute / 60.0):
		sell_one()


func open_merchants() -> void:
	var week := OrderDB.week_of(GameTime.day)
	var options := []
	for w: Array in MarketDB.wares(week):
		var key := "%d:%d" % [week, w[0]]
		var sold: bool = Progress.market.bought.has(key)
		options.append([key if not sold else "", "%s: %s, %dG%s" % [MarketDB.MERCHANTS[w[0]], ItemDB.get_item_name(w[1]),
			w[2], " (đã mua)" if sold else ""], ""])
	options.append(["", "Thôi", ""])
	_farm.choice_requested.emit("Thương lái", "Hàng lạ mỗi tuần một món, ai nhanh tay thì được.", options,
		func(k: String) -> void:
			if k != "":
				buy(int(k.get_slice(":", 1))))


## Buys merchant `m`'s ware of this week. Returns "" or why not.
func buy(m: int) -> String:
	var week := OrderDB.week_of(GameTime.day)
	var w: Array = MarketDB.wares(week)[m]
	var key := "%d:%d" % [week, m]
	var why := ""
	if Progress.market.bought.has(key):
		why = "Món này đã bán rồi."
	elif not GameState.can_fit(w[1]):
		why = GameState.bag_full_text()
	elif not GameState.spend_gold(w[2]):
		why = "Không đủ Gold!"
	if why != "":
		GameState.notify(why)
		Sfx.play("error")
		return why
	GameState.add_item(w[1], 1)
	Progress.market.bought[key] = true
	Sfx.play("coin")
	GameState.notify("Mua được %s." % ItemDB.get_item_name(w[1]))
	return ""
