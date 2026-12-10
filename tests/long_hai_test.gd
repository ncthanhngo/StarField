extends SceneTree
## Headless test of Thị trấn Long Hải, part 1: the bus from the village's west gate (chapter
## gate, unlock letter, fare and hours, both rides, guests), the town's map, the district market, the electronics shop, the post office, the townsfolk.
## Run: $GODOT --headless --path . --script res://tests/long_hai_test.gd  (exit code = failures)

var fails := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  ok   ", msg)
	else:
		fails += 1
		print("  FAIL ", msg)


func frames(n: int) -> void:
	for i in n:
		await process_frame


func _initialize() -> void:
	create_timer(120.0).timeout.connect(func() -> void: print("TIMEOUT"); quit(99))
	_run.call_deferred()


func _run() -> void:
	root.get_node("Backend").enabled = false # never touch the player's save
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	root.add_child(main)
	await frames(3)
	var farm = main.get_node("Farm")
	var gs = root.get_node("GameState")
	var gt = root.get_node("GameTime")
	var pr = root.get_node("Progress")
	var visit = root.get_node("Visit")
	var LDB = load("res://scripts/data/long_hai_db.gd")
	var WDB = load("res://scripts/data/world_db.gd")
	var said := [""]
	var went := []
	var asked := [0]
	var answer := ["go"]
	farm.dialogue_requested.connect(func(_who: String, text: String) -> void: said[0] = text)
	farm.travel_requested.connect(func(t: String) -> void: went.append(t))
	farm.choice_requested.connect(func(_t: String, _x: String, _o: Array, done: Callable) -> void:
		asked[0] += 1
		done.call(answer[0]))
	var svc = farm.long_hai_services

	print("[bus]")
	pr.chapter_open.clear()
	pr.chapter_done.clear()
	check(not pr.bus_runs(), "the bus does not run before chapter 2")
	svc.ask_bus("long_hai")
	check(said[0] == LDB.NOT_YET and went.is_empty() and asked[0] == 0, "before chapter 2 the stop only has the faded notice")
	pr.chapter_open[LDB.BUS_CHAPTER] = 29
	gt.day = 29
	check(pr.bus_runs(), "chapter 2 open: the bus runs")
	pr.mail_seen.erase("bus")
	pr.mailbox.erase("bus")
	pr.deliver_mail(29)
	check("bus" in pr.mailbox, "the bus letter arrives once chapter 2 is open")
	pr.deliver_mail(30)
	check(pr.mailbox.count("bus") == 1, "the letter comes only once")
	var letter: Dictionary = load("res://scripts/data/mail_db.gd").LETTERS["bus"]
	check(letter.text.contains("50G") and letter.day >= (1 << 30), "the letter names the fare and never goes by date")
	pr.chapter_open.clear()
	pr.chapter_done[LDB.BUS_CHAPTER] = true
	check(pr.bus_runs(), "a finished chapter 2 keeps the bus running")
	pr.chapter_done.clear()
	pr.chapter_open[LDB.BUS_CHAPTER] = 29

	gt.total_minutes = 390 # 6:30
	gs.gold = 500
	check(not svc.pay_bus() and gs.gold == 500, "no ride before 7:00")
	gt.total_minutes = 600 # 10:00
	gs.gold = 10
	check(not svc.pay_bus() and gs.gold == 10, "no ride without the fare")
	gs.gold = 500
	check(svc.pay_bus() and gs.gold == 500 - LDB.FARE, "the fare is paid")
	gt.total_minutes = 19 * 60
	gs.gold = 500
	check(not svc.pay_bus() and gs.gold == 500, "no ride from 19:00")

	gt.total_minutes = 600
	gs.gold = 500
	farm.go_to("town")
	went.clear()
	asked[0] = 0
	svc.ask_bus("long_hai")
	check(asked[0] == 1 and went == ["long_hai"] and gs.gold == 500 - LDB.FARE, "yes at the village stop: asked once, paid, ride to long_hai")
	answer[0] = ""
	went.clear()
	gs.gold = 500
	svc.ask_bus("long_hai")
	check(went.is_empty() and gs.gold == 500, "saying no costs nothing")
	answer[0] = "go"

	farm.go_to("long_hai")
	check(farm.zone == "long_hai", "arrived in long_hai")
	var lh = farm.long_hai
	check(lh.bounds.has_point(farm.player.global_position), "the player stands inside Long Hải")
	check(farm.player.global_position.distance_to(lh.entry_spot) < 1.0, "the bus drops you at the spawn")
	went.clear()
	gs.gold = 500
	svc.ask_bus("town")
	check(went == ["town"] and gs.gold == 500 - LDB.FARE, "the ride back is paid too")
	farm.go_to("town")
	check(farm.zone == "town" and farm.player.global_position.distance_to(farm.town.bus_spot) < 1.0,
		"back on the village road below the stop")
	var spot_cell := Vector2i((farm.town.bus_spot - farm.town.position) / 16)
	check(farm.town.walkable(spot_cell), "the village drop-off cell is walkable")
	farm.town.bus_stop.interacted.emit()
	check(went == ["town", "long_hai"], "the village stop's interaction offers the ride")
	farm.long_hai.bus_stop.interacted.emit()
	check(went == ["town", "long_hai", "town"], "the town stop's interaction offers the ride")

	visit.mode = "guest"
	went.clear()
	svc.ask_bus("long_hai")
	check(went.is_empty(), "a guest cannot take the bus")
	visit.mode = ""

	print("[long hai map]")
	check(ResourceLoader.exists("res://assets/sprites/long_hai_terrain.png"), "the ground art is painted")
	check(lh.layout.size == LDB.SIZE, "the layout is %s" % LDB.SIZE)
	check(WDB.zone_name("long_hai") == "Thị trấn Long Hải" and not WDB.LAYOUT_ZONES.has("long_hai"), "named, built by hand")
	var lay = lh.layout
	var start := Vector2i(lh.spawn_cell())
	check(lay.is_walkable(start), "the spawn is walkable")
	var seen := {start: true}
	var todo := [start]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + d
			if lay.has(n) and not seen.has(n) and lay.is_walkable(n):
				seen[n] = true
				todo.append(n)
	var walkable := 0
	for y in lay.size.y:
		for x in lay.size.x:
			if lay.is_walkable(Vector2i(x, y)):
				walkable += 1
	check(seen.size() == walkable, "every open cell is reachable (%d/%d)" % [seen.size(), walkable])
	check(seen.has(lh.BUS_CELL + Vector2i(0, 1)), "the player can stand in front of the shelter")
	for lot: Rect2i in lh.LOTS:
		check(seen.has(Vector2i(lot.position.x + lot.size.x / 2, lot.end.y)), "lot %s has a street cell at its door" % lot)
	var overlap := ""
	for id: String in farm.zones:
		if id != "long_hai" and farm.zones[id].bounds.intersects(lh.bounds):
			overlap = id
	check(overlap == "", "no other zone overlaps Long Hải's rect (%s)" % overlap)

	print("[market]")
	var SDB = load("res://scripts/data/shop_db.gd")
	var DB = load("res://scripts/data/item_db.gd")
	check(SDB.price("cho_huyen", "turnip_seed") == 25 and SDB.price("general", "turnip_seed") == 20, "the market sells 25% dearer")
	pr.stats.bat_survey = 0
	pr.chapter_done.clear()
	var winter: Array = SDB.stock_for("cho_huyen", "winter")
	var village: Array = SDB.stock_for("general", "winter")
	check("turnip_seed" in winter and "cay_vai" in winter, "winter: out-of-season seeds and a sapling before the survey")
	check(not "turnip_seed" in village and not "cay_vai" in village, "the village shop still keeps them back")
	gs.gold = 1000
	check(SDB.buy_item("turnip_seed", 5, "cho_huyen") == "" and gs.gold == 875, "five seeds cost 125")
	gs.slots[0] = {"id": "tomato", "count": 3, "q": 1}
	gs.select(0)
	gs.gold = 0
	var earned_before: int = pr.stats.get("earned", 0)
	var want: int = roundi(DB.sell_price("tomato", 1) * 1.15) * 3
	check(svc.sell_selected() == want and gs.slots[0] == null and gs.gold == want, "a stack of tomatoes sells at x1.15 (%dG)" % want)
	check(pr.stats.get("earned", 0) == earned_before + want, "the earnings are counted")
	gs.slots[0] = {"id": "wood", "count": 4}
	check(svc.sell_selected() == 0 and gs.slots[0].count == 4, "wood is not bought")
	gs.slots[0] = {"id": "tomato", "count": 2}
	var opts := [[]]
	farm.choice_requested.connect(func(_t: String, _x: String, o: Array, _d: Callable) -> void: opts[0] = o)
	var shops := []
	farm.shop_requested.connect(func(id: String) -> void: shops.append(id))
	gt.total_minutes = 15 * 60
	asked[0] = 0
	svc.market()
	check(asked[0] == 0, "closed at 15:00: no choice")
	gt.total_minutes = 9 * 60
	answer[0] = "buy"
	svc.market()
	var keys: Array = opts[0].map(func(o: Array) -> String: return o[0])
	check(keys == ["buy", "sell", ""] and shops == ["cho_huyen"], "open: buy opens the shop panel, sell is offered for a crop")
	gs.slots[0] = {"id": "wood", "count": 4}
	svc.market()
	keys = opts[0].map(func(o: Array) -> String: return o[0])
	check(keys == ["buy", ""], "no sell option for wood")
	answer[0] = "go"
	gs.slots[0] = null
	var cho: Vector2i = lh.BUILDINGS.cho.door
	check(lay.kind(cho) == load("res://scripts/data/farm_layout.gd").PATH and seen.has(cho), "the market door is on the street and reachable")

	print("[electronics]")
	pr.chapter_done.clear()
	pr.buildings.erase("house2")
	pr.heritage.clear()
	var stock: Array = SDB.stock_for("dien_may", "spring")
	check(not "chum_mam" in stock and "torch" in stock, "before chapter 3 no fish-sauce jar, but torches")
	check(not "thung_u" in stock and not "lo_say" in stock, "no ageing cask or dryer before their recipes")
	pr.chapter_done[3] = true
	stock = SDB.stock_for("dien_may", "spring")
	check("chum_mam" in stock and "vo_ruou" in stock and "noi_duong" in stock, "chapter 3 lists the three machines")
	gs.slots = gs.slots.map(func(_x: Variant) -> Variant: return null)
	gs.gold = 2000
	check(SDB.buy_item("chum_mam", 1, "dien_may") == "" and gs.count_of("chum_mam") == 1 and gs.gold == 500, "a jar bought for 1500G")
	pr.buildings.house2 = gt.day - SDB.BUILD_DAYS
	check("thung_u" in SDB.stock_for("dien_may", "spring"), "the cask is listed once the cellar stands")
	gt.total_minutes = 19 * 60
	shops.clear()
	farm.long_hai.doors.dien_may.interacted.emit()
	check(shops.is_empty(), "closed at 19:00")
	gt.total_minutes = 10 * 60
	farm.long_hai.doors.dien_may.interacted.emit()
	check(shops == ["dien_may"], "open: the panel is asked for")
	var dm: Vector2i = lh.BUILDINGS.dien_may.door
	check(lay.kind(dm) == load("res://scripts/data/farm_layout.gd").PATH and seen.has(dm), "the shop door is on the street and reachable")
	pr.buildings.erase("house2")
	pr.chapter_done.clear()

	print("[post office]")
	var MDB = load("res://scripts/data/mail_db.gd")
	pr.post = {"week": -1, "count": 0, "reply": 0, "item": ""}
	pr.stats.erase("mom_story")
	pr.stats.erase("mother_moves_back")
	pr.mailbox.clear()
	gt.day = 30
	gt.total_minutes = 10 * 60
	gs.gold = 100
	gs.slots[0] = {"id": "tomato", "count": 3, "q": 0}
	gs.select(0)
	check(svc.send_parcel("tomato") == "" and gs.slots[0].count == 2 and gs.gold == 70, "a parcel: one tomato and 30G leave")
	check(pr.post.reply == 32 and pr.post.count == 1 and pr.post.week == 4, "her answer is due on day 32")
	check(svc.send_parcel("tomato") != "" and gs.slots[0].count == 2, "no second parcel the same week")
	gt.day = 36
	check(svc.post_block("tomato") != "" and svc.send_parcel("tomato") != "", "week 5 but her answer is still on the way")
	pr.deliver_mail(31)
	check(not pr.mailbox.any(func(m: String) -> bool: return m.begins_with("mom:")), "no letter on day 31")
	pr.deliver_mail(32)
	check("mom:1:tomato" in pr.mailbox and pr.post.reply == 0, "the letter arrives on day 32")
	var l: Dictionary = MDB.letter("mom:1:tomato")
	check(l.from == "Mẹ" and l.items == {"che_shan": 2} and l.text.contains("cà chua"), "her letter names the tomato and sends tea")
	pr.stats.mom_story = 1
	check(MDB.letter("mom:1:tomato").text != l.text, "warmer once her story is told")
	pr.stats.erase("mom_story")
	check(MDB.letter("mom:6:fish_carp") .items == {"che_shan": 2}, "the gifts come round again")
	gs.slots = gs.slots.map(func(_x: Variant) -> Variant: return null)
	var heard := [""]
	var h_dialog := func(who: String, _t: String) -> void: heard[0] = who
	farm.dialogue_requested.connect(h_dialog)
	pr.mailbox.assign(["mom:1:tomato"])
	farm._read_mail()
	check(heard[0] == "Thư của Mẹ" and gs.count_of("che_shan") == 2, "reading it through the mailbox: her name, the tea in the bag")
	farm.dialogue_requested.disconnect(h_dialog)
	gs.slots[0] = {"id": "tomato", "count": 1, "q": 0}
	gs.select(0)
	gs.gold = 10
	pr.post = {"week": -1, "count": 0, "reply": 0, "item": ""}
	check(svc.post_block("tomato") != "", "no stamp without the money")
	gs.gold = 100
	check(svc.post_block("") != "" and svc.post_block("fishing_rod") != "", "nothing in hand, or a tool: refused")
	pr.stats.mother_moves_back = 1
	check(svc.post_block("tomato").contains("trong làng"), "once mother is back in the village the clerk says so")
	pr.stats.erase("mother_moves_back")
	gt.total_minutes = 7 * 60
	said[0] = ""
	asked[0] = 0
	farm.long_hai.doors.buu_dien.interacted.emit()
	check(asked[0] == 0, "closed at 7:00")
	gt.total_minutes = 10 * 60
	answer[0] = "send"
	farm.long_hai.doors.buu_dien.interacted.emit()
	answer[0] = "go"
	check(asked[0] == 1 and pr.post.count == 1 and gs.slots[0] == null and gs.gold == 70, "the door offers to send, yes sends")
	var s2: Dictionary = pr.save_state()
	pr.load_state(s2)
	check(pr.post == s2.post and pr.post.reply == gt.day + 2, "the parcel survives a save")
	var old: Dictionary = pr.save_state()
	old.erase("post")
	pr.load_state(old)
	check(pr.post == {"week": -1, "count": 0, "reply": 0, "item": ""}, "an old save starts with no parcel")
	var parts: Dictionary = load("res://scripts/save_game.gd").split({"player": {}, "progress": {"post": {"week": 1}}})
	check(parts.world.progress.has("post"), "the parcel is world state")
	var pd: Vector2i = lh.BUILDINGS.buu_dien.door
	check(lay.kind(pd) == load("res://scripts/data/farm_layout.gd").PATH and seen.has(pd), "the post office door is on the street and reachable")
	pr.mailbox.clear()
	pr.post = {"week": -1, "count": 0, "reply": 0, "item": ""}

	print("[townsfolk]")
	var TDB = load("res://scripts/data/town_db.gd")
	var FL = load("res://scripts/data/farm_layout.gd")
	farm.go_to("town")
	pr.chapter_open.clear()
	pr.chapter_done.clear()
	svc.refresh(10.0)
	var none := true
	for r in svc.residents:
		none = none and not pr.arrived(r.id) and not r.villager.present
	check(svc.residents.size() == 4 and none, "before chapter 2 nobody has come")
	pr.chapter_open[LDB.BUS_CHAPTER] = 29
	gt.day = 29
	farm.go_to("long_hai")
	svc.refresh(10.0)
	await frames(2)
	var all_here := true
	var friends: Array = pr.friends_here()
	for r in svc.residents:
		all_here = all_here and pr.arrived(r.id) and r.id in friends and r.villager.present \
			and lh.bounds.has_point(r.villager.global_position)
	check(all_here, "chapter 2: all four are friends, standing in Long Hải")
	var cells_ok := true
	var origin := Vector2i(lh.position / 16)
	for r in svc.residents:
		check(lh.HOMES[r.id] == (lh.BUILDINGS[{"chi_ngoc": "cho", "anh_phat": "dien_may", "co_thu": "buu_dien"}[r.id]].door if r.id != "tai_xe_hung" else lh.BUS_CELL + Vector2i(0, 2)), "%s: home matches the building door" % r.id)
		for step: Array in TDB.VILLAGERS[r.id].schedule:
			if step[1] is Vector2i:
				var local: Vector2i = lh.HOMES[r.id] + step[1]
				var door_cell: Vector2i = lh.HOMES[r.id]
				var open: bool = r.walkable(r.door + step[1]) and lay.kind(local) == FL.PATH and local != door_cell \
					and local != door_cell + Vector2i(0, 1) and local != Vector2i(lh.BUS_CELL.x, lh.BUS_CELL.y + 1)
				cells_ok = cells_ok and open
	check(cells_ok, "every schedule cell is street, off the door and the cell in front of it")
	var births := {}
	for id: String in TDB.VILLAGERS:
		if id in TDB.TOWNSFOLK:
			births[str(TDB.VILLAGERS[id].birthday)] = births.get(str(TDB.VILLAGERS[id].birthday), 0) + 1
	var clash := false
	for id: String in TDB.VILLAGERS:
		if not id in TDB.TOWNSFOLK:
			clash = clash or births.has(str(TDB.VILLAGERS[id].birthday))
	check(births.size() == 4 and not clash, "their birthdays are their own")
	var tastes := true
	for id: String in TDB.TOWNSFOLK:
		for t: String in ["love", "like", "hate"]:
			for item: String in TDB.VILLAGERS[id][t]:
				tastes = tastes and DB.ITEMS.has(item)
	check(tastes, "every taste names a real item")
	var before: int = pr.friendship.get("chi_ngoc", 0)
	pr.talked.erase("chi_ngoc")
	pr.talk("chi_ngoc")
	check(pr.friendship.get("chi_ngoc", 0) == before + TDB.TALK_POINTS, "a word adds talk points")
	pr.gifted.erase("chi_ngoc")
	pr.gift_week.erase("chi_ngoc")
	before = pr.friendship.get("chi_ngoc", 0)
	var taste: String = pr.give_gift("chi_ngoc", "pumpkin")
	check(taste == "love" and pr.friendship.get("chi_ngoc", 0) - before >= TDB.GIFT_POINTS.love, "a loved gift counts")
	pr.add_friendship("chi_ngoc", 5000)
	check(pr.hearts("chi_ngoc") == TDB.GATE_HEARTS, "friendship stops at the gate (%d hearts)" % TDB.GATE_HEARTS)
	check(pr.next_heart_event(true, "chi_ngoc").is_empty(), "no heart scene waits for them")
	said[0] = ""
	gs.slots[0] = null
	gs.select(0)
	var chi = svc.residents[1]
	farm.social.interact(chi.villager)
	check(said[0] != "" and TDB.VILLAGERS.chi_ngoc.lines.values().any(func(l: Array) -> bool: return said[0] in l), "an empty hand: one of her own lines")
	pr.friendship.erase("chi_ngoc")
	pr.chapter_open.clear()
	pr.chapter_open[LDB.BUS_CHAPTER] = 29

	print("RESULT: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(fails)
