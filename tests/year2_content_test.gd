extends SceneTree
## Headless test of the content that opens over the two years: the Nhà truyền thống (artifacts,
## dig spots, gifts), fruit trees and beehives, and the big barn with its cows and goats and
## the coop's ducks, the processing machines, the house upgrades and cellar, the order board, the Sunday market, the newcomers and Lăng Ông, the year-end vote and the ending. Each is gated on a story chapter (ProgressionDB).
## Run: $GODOT --headless --path . --script res://tests/year2_content_test.gd  (exit code = failures)
## Untyped on purpose: --script compiles before autoloads exist, so game class_names cannot be referenced statically.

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
	create_timer(60.0).timeout.connect(func() -> void: print("TIMEOUT"); quit(99))
	_run.call_deferred()

func _run() -> void:
	root.get_node("Backend").enabled = false # never touch the player's save
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	root.add_child(main)
	await frames(3)
	var farm = main.get_node("Farm")
	var gs = root.get_node("GameState")
	gs.slots.resize(36) # room for everything the checks hand over (the bag itself is tested in gameplay_test)
	var gt = root.get_node("GameTime")
	var pr = root.get_node("Progress")
	var DB = load("res://scripts/data/item_db.gd")
	var HDB = load("res://scripts/data/heritage_db.gd")

	print("[heritage data]")
	check(HDB.count() == 40, "forty artifacts")
	var all_items := true
	var icons := {}
	for id: String in HDB.ids():
		var it: Dictionary = DB.get_item(id)
		all_items = all_items and it.get("type", "") == DB.TYPE_ARTIFACT and it.get("info", "") != ""
		icons[it.get("icon", -1)] = true
	check(all_items, "each is an artifact item with a story")
	check(icons.size() == 40, "each has its own icon")
	var sources_ok := true
	for s in ["dig", "mine", "fish"]:
		sources_ok = sources_ok and HDB.from(s).size() >= 5
	check(sources_ok, "digging, the mine and fishing each turn up at least five kinds")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var seen := {}
	var found := {}
	for i in 200:
		var id: String = HDB.pick(rng, "dig", found)
		seen[id] = true
		found[id] = 1
	check(seen.size() == HDB.from("dig").size(), "picks reach every dig artifact")

	print("[dig spots]")
	var digs = farm.digs
	var have := {"farm": 0, "forest": 0, "shore": 0}
	for c in digs.spots:
		have[digs.spots[c].region] += 1
	check(have.farm == HDB.DIG_SPOTS.farm and have.forest == HDB.DIG_SPOTS.forest and have.shore == HDB.DIG_SPOTS.shore,
		"dig spots wait on the farm, in the forest and on the shore")
	var cell: Vector2i = digs.spots.keys()[0]
	gs.energy = gs.MAX_ENERGY
	var count_before := 0
	for s in gs.slots:
		if s != null:
			count_before += s.count
	check(digs.dig(cell), "the hoe digs a spot up")
	var count_after := 0
	for s in gs.slots:
		if s != null:
			count_after += s.count
	check(not digs.has_spot(cell) and count_after > count_before, "the spot is gone and something went into the bag")
	check(not digs.dig(cell), "nothing left to dig there")
	digs.on_new_day()
	check(digs.spots.size() == HDB.DIG_SPOTS.farm + HDB.DIG_SPOTS.forest + HDB.DIG_SPOTS.shore, "topped up next morning")
	var saved: Array = digs.save_state()
	digs.load_state([])
	check(digs.spots.is_empty(), "loading an old save without dig spots clears them")
	digs.load_state(saved)
	check(digs.spots.size() == saved.size(), "dig spots survive a save")

	print("[giving artifacts]")
	pr.reset()
	check(not pr.heritage_open(), "the house is shut before chapter 5 is done")
	pr.chapter_done[HDB.OPEN_CHAPTER] = 1
	check(pr.heritage_open(), "it opens once chapter 5 is done")
	var ids: Array = HDB.ids()
	for i in gs.slots.size(): # whatever the dig turned up is not part of this count
		if gs.slots[i] != null and HDB.ids().has(gs.slots[i].id):
			gs.slots[i] = null
	for i in 9:
		gs.add_item(ids[i], 1)
	gs.add_item(ids[0], 1) # a second one of the same kind stays in the bag
	var gold0: int = gs.gold
	var given: Array = pr.donate_artifacts()
	check(given.size() == 9 and pr.heritage.size() == 9, "one of each new kind is taken")
	check(gs.count_of(ids[0]) == 1, "a duplicate stays in the bag")
	check(gs.gold == gold0, "no gift before the tenth")
	gs.add_item(ids[9], 1)
	given = pr.donate_artifacts()
	check(pr.heritage.size() == 10 and gs.gold == gold0 + HDB.MILESTONES[10].gold, "the tenth brings the first gift")
	check(gs.count_of("lo_say") == HDB.MILESTONES[10].lo_say, "…with a drying kiln")
	check(pr.donate_artifacts().is_empty(), "nothing new: nothing taken")
	check(pr.stat_value("artifacts") == 10, "the chapter task counts what the house holds")
	var state: Dictionary = pr.save_state()
	pr.reset()
	pr.load_state(state)
	check(pr.heritage.size() == 10, "the house keeps its artifacts over a save")
	var old_state := state.duplicate()
	old_state.erase("heritage")
	pr.load_state(old_state)
	check(pr.heritage.is_empty(), "an old save starts with an empty house")
	pr.reset()
	var services = farm.services
	pr.chapter_done[HDB.OPEN_CHAPTER] = 1
	gs.add_item(ids[12], 1)
	var said := []
	farm.dialogue_requested.connect(func(_who: String, text: String) -> void: said.append(text), CONNECT_ONE_SHOT)
	services.give_artifacts()
	check(said.size() == 1 and "Đã góp" in said[0] and pr.heritage.has(ids[12]), "the đình takes artifacts and says so")
	pr.found[ids[12]] = 1
	var menu = main.get_node("HUD")._menu
	menu.open("collection")
	menu.pages.collection.section = "artifacts"
	menu.pages.collection.open()
	await process_frame
	check(menu.pages.collection._grid.get_child_count() == 41, "the collection's Cổ vật page lists all forty")
	menu.hide()

	print("[fruit trees]")
	var ODB = load("res://scripts/data/orchard_db.gd")
	var SDB = load("res://scripts/data/shop_db.gd")
	var orchard = farm.orchard
	farm.go_to("farm")
	pr.reset()
	check(not SDB.stock_for("general", "spring").has("cay_vai"), "no young trees for sale before chapter 4 is done")
	pr.chapter_done[ODB.OPEN_CHAPTER] = 1
	check(SDB.stock_for("general", "spring").has("cay_vai"), "the general store sells them after")
	var spot := Vector2i(-1, -1)
	for c in farm.map.tillable: # with room around it for a beehive later
		if orchard.plant_block(c) == "" and orchard.plant_block(c + Vector2i(1, 0)) == "" \
				and farm.map.tillable.keys().any(func(h: Vector2i) -> bool:
					return h != c and (h - c).length() <= ODB.HIVE_RANGE and farm.placeables.can_place(h)):
			spot = c
			break
	check(spot != Vector2i(-1, -1), "free ground for a tree")
	gs.slots[gs.selected] = {"id": "cay_vai", "count": 2, "q": 0}
	check(orchard.plant_selected(spot), "a young tree goes in")
	check(orchard.at(spot) == "tree" and not farm.map.tillable.has(spot), "it stands there and the ground is taken")
	check(orchard.plant_block(spot + Vector2i(1, 0)) != "", "no second tree right next to it")
	check(farm.placeables.can_place(spot) == false, "nothing else can be set down on it")
	check(pr.stat_value("trees_planted") == 1, "planting counts for the chapter")
	for i in ODB.GROW_DAYS - 1:
		orchard.advance_day("summer")
	check(orchard.objects[spot].fruit == 0, "no fruit while it grows")
	orchard.advance_day("summer")
	check(orchard.objects[spot].fruit == 1, "grown: the first fruit in its season")
	orchard.advance_day("summer")
	orchard.advance_day("summer")
	orchard.advance_day("summer")
	check(orchard.objects[spot].fruit == ODB.MAX_FRUIT, "fruit builds up to three")
	var had: int = gs.count_of("vai")
	check(orchard.collect(spot) and gs.count_of("vai") == had + ODB.MAX_FRUIT, "the action button picks it all")
	check(pr.stat_value("fruit") == ODB.MAX_FRUIT, "picked fruit counts for the chapter")
	orchard.advance_day("fall")
	check(orchard.objects[spot].fruit == 0, "out of season: no fruit")
	check(ODB.fruit_quality(ODB.GROW_DAYS) == 0 and ODB.fruit_quality(ODB.GROW_DAYS + ODB.YEAR_DAYS) == 1
		and ODB.fruit_quality(ODB.GROW_DAYS + 5 * ODB.YEAR_DAYS) == 2, "a year older, one quality step better, gold at most")
	check(orchard.pick_up(spot) and orchard.at(spot) == "tree", "a grown tree cannot be dug up")

	print("[beehives]")
	var hive_spot := Vector2i(-1, -1)
	for c in farm.map.tillable:
		if (c - spot).length() <= ODB.HIVE_RANGE and c != spot and farm.placeables.can_place(c):
			hive_spot = c
			break
	gs.slots[gs.selected] = {"id": "to_ong", "count": 1, "q": 0}
	check(orchard.place_hive(hive_spot) and orchard.at(hive_spot) == "hive", "a beehive is set down")
	check(pr.stat_value("hives_placed") == 1, "it counts for the chapter")
	gs.slots[gs.selected] = null
	orchard.advance_day("summer")
	var honey: int = gs.count_of("mat_ong")
	check(orchard.collect(hive_spot) and gs.count_of("mat_ong") == honey, "no honey after one day")
	for i in ODB.HIVE_DAYS:
		orchard.advance_day("summer")
	check(orchard.prompt(hive_spot) != "", "ready: the prompt says so")
	orchard.collect(hive_spot)
	check(gs.count_of("mat_ong") == honey + 2, "honey, one more for the grown tree nearby")
	var age: int = orchard.objects[spot].age
	var saved_orchard: Array = orchard.save_state()
	orchard.load_state([])
	check(orchard.objects.is_empty() and farm.map.tillable.has(spot), "clearing frees the ground again")
	orchard.load_state(saved_orchard)
	check(orchard.at(spot) == "tree" and orchard.objects[spot].age == age, "trees and hives survive a save")
	var hives: int = gs.count_of("to_ong")
	check(orchard.pick_up(hive_spot) and gs.count_of("to_ong") == hives + 1, "the axe takes a hive back")

	print("[machines]")
	var CDB = load("res://scripts/data/craft_db.gd")
	var MDB = load("res://scripts/data/machine_db.gd")
	var mach = farm.machines
	farm.go_to("farm")
	pr.reset()
	check(not CDB.known("chum_mam") and not CDB.can_craft("chum_mam"), "no machine recipes before chapter 3")
	check(CDB.lock_text("chum_mam") != "", "the menu says what it waits for")
	pr.chapter_done[3] = 1
	gs.add_item("wood", 30)
	gs.add_item("stone", 20)
	gs.add_item("iron_ore", 1)
	check(CDB.known("chum_mam") and CDB.craft("chum_mam"), "after chapter 3 a fish-sauce jar can be made")
	check(not CDB.known("lo_say") and not CDB.known("may_pho_mai") and not CDB.known("thung_u"), "the kiln, cheese mould and cask wait longer")
	var mspot := Vector2i(-1, -1)
	for c in farm.map.tillable:
		if farm.placeables.can_place(c):
			mspot = c
			break
	gs.slots[gs.selected] = {"id": "chum_mam", "count": 1, "q": 0}
	check(farm.placeables.place_selected(mspot) and farm.placeables.at(mspot) == "chum_mam", "it is set down")
	gs.slots[gs.selected] = {"id": "fish_com", "count": 2, "q": 1}
	check(mach.use(mspot) and mach.job(mspot).is_empty(), "two fish are not enough")
	gs.slots[gs.selected].count = 4
	check(mach.use(mspot) and gs.slots[gs.selected].count == 1, "three fish go in")
	check(mach.job(mspot).out == "nuoc_mam" and not mach.is_ready(mspot), "it works on fish sauce")
	check(farm.placeables.pick_up(mspot) and farm.placeables.at(mspot) == "chum_mam", "a working machine cannot be picked up")
	check(mach.prompt(mspot).contains("còn"), "its prompt counts the days")
	var placed: Array = farm.placeables.save_state()
	farm.placeables.load_state(placed)
	check(mach.job(mspot).out == "nuoc_mam", "the job survives a save")
	gt.day += MDB.MACHINES.chum_mam.days
	mach.refresh()
	check(mach.is_ready(mspot) and mach._bubbles.has(mspot), "seven days later it is ready and shows it")
	var sauce: int = gs.count_of("nuoc_mam")
	check(mach.use(mspot) and gs.count_of("nuoc_mam") == sauce + 1 and mach.job(mspot).is_empty(), "the action button takes it out")
	check(gs.count_of("nuoc_mam", 1) >= 1, "it keeps the fish's quality")
	check(pr.stat_value("processed") == 1, "chapter 4 counts processed goods")
	check(MDB.rule_for("vo_ruou", "xoai").out == "ruou_trai" and MDB.rule_for("vo_ruou", "corn").out == "ruou_bap"
		and MDB.rule_for("lo_say", "nam_meo").out == "nam_say" and MDB.rule_for("may_pho_mai", "sua_de").out == "pho_mai_de"
		and MDB.rule_for("chum_mam", "corn").is_empty(), "each machine takes its own inputs")
	check(DB.QUALITY_NAMES.size() == 4 and DB.sell_price("pho_mai", 3) == 2 * DB.sell_price("pho_mai", 0), "hảo hạng is worth double")
	check(farm.placeables.pick_up(mspot), "an idle machine is picked back up")
	print("[the lò nung]")
	check(not CDB.known("lo_nung"), "the furnace waits for MQ04 (copper ore shown to Ông Lực)")
	pr.chapter_given["cua_mo"] = true
	check(CDB.known("lo_nung"), "then it can be made")
	await frames(2) # the picked-up machine's body leaves the physics world
	gs.slots[gs.selected] = {"id": "lo_nung", "count": 1, "q": 0}
	check(farm.placeables.place_selected(mspot) and farm.placeables.at(mspot) == "lo_nung", "a furnace is set down")
	gs.remove_item("coal", gs.count_of("coal"))
	gs.slots[gs.selected] = {"id": "iron_ore", "count": 6, "q": 0}
	check(mach.use(mspot) and mach.job(mspot).is_empty() and gs.slots[gs.selected].count == 6, "no coal: the ore stays in the bag")
	gs.add_item("coal", 2)
	check(mach.use(mspot) and gs.slots[gs.selected].count == 1 and gs.count_of("coal") == 1, "five ores and one coal go in")
	gt.day += 1
	mach.refresh()
	var bars: int = gs.count_of("iron_bar")
	check(mach.use(mspot) and gs.count_of("iron_bar") == bars + 1, "the next morning: an iron bar")
	check(MDB.rule_for("lo_nung", "copper_ore").out == "copper_bar" and MDB.rule_for("lo_nung", "gold_ore").out == "gold_bar"
		and MDB.rules_text("lo_nung").contains("than"), "copper and gold too; the tooltip asks for coal")
	check(farm.placeables.pick_up(mspot), "the furnace is picked back up")
	gs.slots[gs.selected] = {"id": "thung_u", "count": 1, "q": 0}
	check(not farm.placeables.place_selected(mspot), "casks only go in the cellar")
	gs.slots[gs.selected] = null

	print("[house upgrades]")
	pr.reset()
	gs.gold = 200000
	check(SDB.stock_for("carpenter", "spring").has("house1") and SDB.service_block("house1").begins_with("Mở khi xong chương 2")
		and not SDB.buy_service("house1") and not pr.buildings.has("house1"), "before chapter 2 the house upgrade shows, locked, with why")
	pr.chapter_done[2] = 1
	pr.chapter_done[6] = 1
	pr.chapter_done[8] = 1
	var cstock: Array = SDB.stock_for("carpenter", "spring")
	check(cstock.has("house1") and not cstock.has("house2"), "one upgrade at a time")
	gs.add_item("wood", 300)
	check(SDB.buy_service("house1"), "the kitchen is ordered")
	gt.day += SDB.BUILD_DAYS
	farm.refresh_house()
	check(pr.house_level() == 1 and farm.interior._props[0][1].visible, "a stove stands in the house")
	check(not farm.interior._props[1][1].visible, "no altar yet")
	check(CDB.known("ca_kho_to") and not CDB.known("thung_u"), "kitchen dishes can be cooked")
	var opened := []
	farm.menu_requested.connect(func(tab: String) -> void: opened.append(tab), CONNECT_ONE_SHOT)
	farm.interior.stove.interact()
	check(opened == ["craft"], "the stove opens the cooking menu")
	main.get_node("HUD")._menu.hide()
	gs.ui_open = false
	check(SDB.stock_for("carpenter", "spring").has("house2"), "then the cellar")
	check(SDB.service_block("house2") != "", "it needs hardwood")
	gs.add_item("go_lim", 150)
	check(SDB.buy_service("house2"), "the cellar is ordered")
	gt.day += SDB.BUILD_DAYS
	farm.refresh_house()
	check(pr.house_level() == 2 and farm.interior._props[1][1].visible and farm.interior._props[2][1].visible, "altar and trapdoor appear")
	check(CDB.known("thung_u"), "casks can be made")
	farm.go_to("house")
	farm.light_incense()
	check(gs.buff("luck") >= 1 and pr.stats.get("incense", 0) == 1, "incense at the altar brings luck")
	farm.light_incense()
	check(pr.stats.get("incense", 0) == 1, "once a day")
	farm.interior.trapdoor.interact()
	await frames(2)
	farm.go_to("cellar")
	check(farm.zone == "cellar", "the trapdoor leads to the cellar")
	var cask_cell := Vector2i(-1, -1)
	for y in range(3, 8):
		for x in range(2, 10):
			var c: Vector2i = farm.cellar.cell(Vector2i(x, y))
			if cask_cell == Vector2i(-1, -1) and farm.placeables.can_place(c):
				cask_cell = c
	check(cask_cell != Vector2i(-1, -1), "room for a cask")
	gs.slots[gs.selected] = {"id": "torch", "count": 1, "q": 0}
	check(not farm.placeables.place_selected(cask_cell), "only machines and casks go in the cellar")
	gs.slots[gs.selected] = {"id": "thung_u", "count": 1, "q": 0}
	check(farm.placeables.place_selected(cask_cell), "a cask is set down")
	gs.slots[gs.selected] = {"id": "ruou_trai", "count": 1, "q": 1}
	check(mach.use(cask_cell) and mach.job(cask_cell).out == "ruou_trai", "fruit wine goes in to age")
	gt.day += MDB.AGE_DAYS
	check(mach.quality_of("thung_u", mach.job(cask_cell)) == 2, "fourteen days: one step up")
	gt.day += MDB.AGE_DAYS * 3
	check(mach.quality_of("thung_u", mach.job(cask_cell)) == 3, "never past hảo hạng")
	mach.use(cask_cell)
	check(gs.count_of("ruou_trai", 3) == 1 and pr.stat_value("aged_best") == 1, "a hảo hạng wine comes out (chapter 7)")
	farm.go_to("house")
	check(farm.zone == "house" and farm.player.global_position.distance_to(farm.interior.trapdoor_spot) < 2.0, "back up beside the trapdoor")
	check(SDB.buy_service("house3"), "the tiled house is ordered")
	gt.day += SDB.BUILD_DAYS
	pr.award = 2
	farm.refresh_house()
	check(farm.map.house.get_node("Sprite").texture == farm.map.HOUSE_TILE_TEX, "the farmhouse gets its tiled roof")
	check(farm.interior._award.visible, "the certificate hangs on the wall")
	var ps: Dictionary = pr.save_state()
	pr.reset()
	pr.load_state(ps)
	check(pr.house_level() == 3 and pr.award == 2, "upgrades and award survive a save")
	farm.go_to("farm")

	print("[order board]")
	var ODB2 = load("res://scripts/data/order_db.gd")
	var TDB = load("res://scripts/data/town_db.gd")
	pr.reset()
	gt.day = 8
	var week: int = ODB2.week_of(gt.day)
	var list: Array = ODB2.orders(week)
	check(list.size() == ODB2.PER_WEEK, "three orders a week")
	check(list[0].villager != list[1].villager and list[1].villager != list[2].villager, "from three different villagers")
	check(str(ODB2.orders(week)) == str(list), "the same orders all week (fixed seed)")
	check(str(ODB2.orders(week + 1)) != str(list), "new ones next Monday")
	var o: Dictionary = list[0]
	check(pr.deliver_order(0) != "", "nothing to bring: not done")
	gs.add_item(o.item, o.count, o.q)
	var g0: int = gs.gold
	var f0: int = pr.friendship.get(o.villager, 0)
	check(pr.deliver_order(0) == "" and gs.count_of(o.item) == 0, "bringing the items in completes it")
	check(gs.gold == g0 + o.gold and pr.friendship.get(o.villager, 0) > f0, "gold and friendship")
	check(pr.deliver_order(0) != "" and pr.stat_value("orders_done") == 1, "an order is done once")
	var opts := []
	farm.choice_requested.connect(func(_t: String, _x: String, options: Array, _d: Callable) -> void: opts.append(options), CONNECT_ONE_SHOT)
	farm.services.dinh()
	check(opts.size() == 1 and not opts[0].any(func(x): return x[0] == "orders"), "no board on the đình before chapter 1")
	pr.chapter_done[1] = 1
	farm.choice_requested.connect(func(_t: String, _x: String, options: Array, _d: Callable) -> void: opts.append(options), CONNECT_ONE_SHOT)
	farm.services.dinh()
	check(opts.size() == 2 and opts[1].any(func(x): return x[0] == "orders"), "the đình shows the board after")

	print("[sunday market]")
	var MKT = load("res://scripts/data/market_db.gd")
	var market = farm.market
	gt.day = 7
	check(ODB2.weekday(7) == 6 and not MKT.is_market_day(7), "no market before chapter 4, even on Sunday")
	pr.chapter_done[4] = 1
	market.refresh()
	check(MKT.is_market_day(7) and not MKT.is_market_day(8), "Sundays only")
	check(market._nodes[0].visible and not MKT.is_open(7, 7.5) and MKT.is_open(7, 9.0) and not MKT.is_open(7, 14.0), "the stall is up, open 8 to 14")
	gs.slots[gs.selected] = {"id": "tomato", "count": 4, "q": 0}
	check(market.put_selected() and pr.market.stall.size() == 1 and gs.slots[gs.selected] == null, "the held stack goes on the stall")
	for id in ["stone", "wood", "fiber", "coal", "sap", "copper_ore"]:
		gs.slots[gs.selected] = {"id": id, "count": 1, "q": 0}
		market.put_selected()
	check(pr.market.stall.size() == MKT.STALL_SLOTS, "six stacks at most")
	var g1: int = gs.gold
	var made: int = market.sell_one()
	check(made > 0 and gs.gold == g1 + made, "a villager buys one thing")
	check(pr.stat_value("market_days") == 1 and pr.stat_value("market_sales") == 1, "the first sale counts the market day")
	market.sell_one()
	check(pr.stat_value("market_days") == 1, "once per Sunday")
	check(MKT.sale_price("ba_sau", "strawberry", 0) > MKT.sale_price("ong_ba", "strawberry", 0), "what they love sells dearer")
	market.take_all()
	check(pr.market.stall.is_empty(), "the rest comes back to the bag")
	var wares: Array = MKT.wares(ODB2.week_of(7))
	check(wares.size() == 2, "two merchants, one ware each")
	gs.gold = 100000
	check(market.buy(0) == "" and gs.count_of(wares[0][1]) >= 1, "buying from a merchant")
	check(market.buy(0) != "", "each ware once a week")
	var mstate: Dictionary = pr.save_state()
	pr.reset()
	pr.load_state(mstate)
	check(pr.market.bought.size() == 1 and pr.stat_value("market_days") == 1, "the market survives a save")

	print("[festivals, year 2]")
	check(TDB.festival(1).reward[0] == "banh_chung" and TDB.festival(113).reward[0] == "mut_tet", "Tết gives other gifts in year 2")
	check(TDB.festival(57 + 14).game == "riddles" and TDB.festival(113 + 56 + 14).prize_gold > TDB.festival(57 + 14).prize_gold,
		"same games, other prizes")
	check(TDB.riddles(2) != TDB.riddles(1) and TDB.riddles(2).size() == TDB.riddles(1).size(), "new lantern riddles")
	var prizes_ok := true
	for f: Dictionary in TDB.FESTIVALS:
		var later: Dictionary = TDB.festival(113 + GameTime.SEASONS.find(f.season) * 28 + f.day - 1)
		prizes_ok = prizes_ok and DB.get_item(later.reward[0]).size() > 0 and (not later.has("prize") or DB.get_item(later.prize[0]).size() > 0)
	check(prizes_ok, "every later gift and prize is a real item")
	gt.day = 1

	print("[big barn]")
	var WDB = load("res://scripts/data/world_db.gd")
	var herd = farm.barn_herd
	pr.reset()
	gs.gold = 50000
	check(SDB.stock_for("carpenter", "spring").has("build_barn") and SDB.service_block("build_barn").begins_with("Mở khi xong chương 2")
		and not SDB.buy_service("build_barn") and gs.gold == 50000, "before chapter 2 the barn shows in the carpenter's, locked, with why")
	check(not farm.map.barn.visible and farm.map.barn_sign.visible, "an empty lot with a sign")
	var lot_clear := true
	for c in farm.map._cells_of(farm.map.barn_lot):
		lot_clear = lot_clear and farm.resources.at(c) == null and not farm.map.tillable.has(c)
	check(lot_clear, "no trees on the lot and it cannot be tilled")
	check(farm.barn_herd.can_enter() == false, "its door does not open yet")
	pr.chapter_done[2] = 1
	check(SDB.stock_for("carpenter", "spring").has("build_barn"), "the carpenter takes the order after chapter 2")
	check(SDB.service_block("cow") != "", "no cows before there is a barn")
	gs.add_item("wood", 300)
	gs.add_item("stone", 100)
	var gold1: int = gs.gold
	check(SDB.buy_service("build_barn") and gs.gold == gold1 - 12000 and gs.count_of("wood") == 0, "ordering it takes gold, wood and stone")
	check(not SDB.stock_for("carpenter", "spring").has("build_barn"), "it is ordered only once")
	check(not pr.built("barn"), "it is not up the same day")
	gt.day += SDB.BUILD_DAYS
	herd.refresh_building()
	check(pr.built("barn") and farm.map.barn.visible and not farm.map.barn_sign.visible, "three days later the barn stands")
	check(herd.can_enter(), "and its door opens")
	check(SDB.buy_service("cow") and SDB.buy_service("goat"), "a cow and a goat from the ranch")
	await process_frame
	check(herd.animals.size() == 2, "they move into the barn")
	check(pr.stat_value("barn_animals") == 2, "the chapter counts them")
	gs.add_item("fiber", 60)
	farm.go_to("barn")
	herd.fill_hopper()
	check(herd.hopper == WDB.BARN_HOPPER_MAX, "the trough takes fiber up to its size")
	for i in WDB.GROWN_DAYS - 1:
		herd.advance_day()
	check(herd.products.is_empty(), "no milk while they are young")
	herd.advance_day()
	var milk_cells: Array = herd.products.keys()
	check(milk_cells.size() == 2, "grown and fed: both give milk")
	var milk_ids: Array = herd.products.values().map(func(p): return p.id)
	check(milk_ids.has("sua_bo") and milk_ids.has("sua_de"), "cow's milk and goat's milk")
	var milk: int = gs.count_of("sua_bo") + gs.count_of("sua_de")
	for c in milk_cells:
		herd.collect(c)
	check(gs.count_of("sua_bo") + gs.count_of("sua_de") == milk + 2 and herd.products.is_empty(), "the action button takes the milk")
	gt.day += 1
	herd.advance_day()
	var ids_now: Array = herd.products.values().map(func(p): return p.id)
	check(ids_now.size() == 1 and ids_now[0] == "sua_bo", "the goat gives milk every other day only")
	var cow: Dictionary = herd.animals.filter(func(a): return a.kind == "cow")[0]
	cow.node.position = farm.cell_center(Vector2i(cow.node.position / 16.0))
	var love: int = cow.love
	check(herd.pet(Vector2i(cow.node.position / 16.0)) and cow.love == love + WDB.LOVE_PET, "petting raises love")
	check(herd.pet(Vector2i(cow.node.position / 16.0)) and cow.love == love + WDB.LOVE_PET, "once a day")
	check(herd.quality(0) == 0 and herd.quality(WDB.LOVE_SILVER) == 1 and herd.quality(WDB.LOVE_GOLD) == 2,
		"love sets the milk's quality")
	herd.hopper = 0
	love = cow.love
	herd.advance_day()
	check(cow.love < love, "a hungry night lowers love")
	var barn_saved: Dictionary = herd.save_state()
	var progress_saved: Dictionary = pr.save_state()
	herd.load_state({})
	check(herd.animals.size() == 2, "Progress still owns the animals: they come back fresh")
	herd.load_state(barn_saved)
	check(herd.animals.filter(func(a): return a.kind == "cow")[0].love == cow.love, "love survives a save")
	pr.load_state({"xp": {}, "professions": [], "pending": [], "stats": {}, "crop_kinds": {}, "unlocked": {},
		"friendship": {}, "talked": {}, "gifted": {}, "festival_prizes": {}})
	check(pr.buildings.is_empty() and pr.animals.is_empty(), "an old save has no barn and no animals")
	pr.load_state(progress_saved)
	check(pr.built("barn") and pr.animals.cow == 1, "the barn and herd survive a save")
	farm.go_to("farm")

	print("[coop and ducks]")
	var ls = farm.livestock
	check(SDB.service_block("duck") != "", "no ducks in the small coop")
	pr.chapter_done[1] = 1
	gs.add_item("wood", 150)
	check(SDB.buy_service("upgrade_coop"), "the carpenter enlarges the coop")
	gt.day += SDB.BUILD_DAYS
	ls.refresh_coop()
	check(farm.coop.nest_cells.size() == WDB.COOP_NESTS_BIG and pr.coop_nests() == WDB.COOP_NESTS_BIG, "eight nests")
	check(SDB.buy_service("duck"), "a duck from the ranch")
	await process_frame
	check(ls.ducks.size() == 1, "it moves into the coop")
	for c in ls.eggs.keys():
		ls.collect(c)
	ls.hopper = 20
	gt.day = 1
	ls.advance_day()
	var duck_egg := false
	for c in ls.eggs:
		duck_egg = duck_egg or ls.egg_ids.get(c, "egg") == "trung_vit"
	check(duck_egg, "the duck lays a duck egg")
	var lsave: Dictionary = ls.save_state()
	ls.load_state(lsave)
	var still := false
	for c in ls.eggs:
		still = still or ls.egg_ids.get(c, "egg") == "trung_vit"
	check(still, "a duck egg stays one over a save")
	var hens_now: int = gs.hens
	gs.hens = pr.coop_nests() - 1
	check(SDB.service_block("hen") != "", "hens and ducks share the nests")
	gs.hens = hens_now

	print("[newcomers and Lăng Ông]")
	var NDB = load("res://scripts/data/newcomer_db.gd")
	var nc = farm.newcomers
	pr.chapter_open.clear()
	pr.chapter_done.clear()
	pr.chapter_given.clear()
	var day_was: int = gt.day
	gt.day = 11
	check(not pr.friends_here().has("thay_luc") and not pr.friends_here().has("su_tinh"), "the newcomers are not here before their chapters")
	check(not pr.arrived("hai"), "Hải is not here before Xuân 12")
	gt.day = 12
	check(pr.arrived("hai") and pr.friends_here().has("hai"), "Hải comes on Xuân 12")
	nc.refresh(10.0)
	check(nc.residents[3].villager.present and nc.residents[3].zone_id == "ferry", "and works on the sand at the landing")
	check(load("res://scripts/data/mail_db.gd").LETTERS.has("hai_arrives"), "Bà Thào's letter tells of him")
	gt.day = day_was
	check(pr.friends_here().has("ong_ba") and pr.friends_here().has("ong_nam"), "the villagers are")
	var all_scenes := true
	for id in TDB.NEWCOMERS:
		for lv in [3, 6, 8, 9, 10]:
			all_scenes = all_scenes and not TDB.heart_event(id, lv).is_empty()
		all_scenes = all_scenes and TDB.HEART_GIFTS.has(id)
	check(all_scenes, "each newcomer has a scene at 3, 6, 8, 9 and 10 hearts and a 6-heart gift")
	nc.refresh(10.0)
	check(not nc.residents[0].villager.present, "Thầy Lục's stall stands empty")
	pr.chapter_open[1] = 1
	gt.day = 1 # Xuân 1, 10h
	nc.refresh(10.0)
	check(pr.arrived("thay_luc") and nc.residents[0].villager.present, "Lan Anh comes with chapter 1 (Xuân, year 1)")
	check(pr.friends_here().has("thay_luc"), "and joins the friends list")
	pr.friendship["thay_luc"] = TDB.POINTS_PER_HEART * 3
	check(pr.next_heart_event(false).is_empty() or pr.next_heart_event(false)[0] != "thay_luc", "his scenes do not play on entering town")
	var ev: Array = pr.next_heart_event(true, "thay_luc")
	check(ev.size() == 2 and ev[0] == "thay_luc" and ev[1] == 3, "his 3-heart scene waits beside him")
	pr.friendship.erase("thay_luc")
	gs.slots[gs.slots.size() - 1] = null
	var req: Array = NDB.HERB_REQUESTS["spring"]
	check(nc.give_herb() != "", "no herb, no reward")
	gs.add_item(req[0], req[1])
	gold0 = gs.gold
	check(nc.give_herb() == "" and gs.gold == gold0 + NDB.HERB_REWARD.gold, "this season's herb earns his reward")
	check(nc.give_herb() != "", "once a season")
	pr.chapter_open[7] = 1
	gs.add_item("dat_set", 4)
	gold0 = gs.gold
	check(nc.sell_clay() == 4 * NDB.CLAY_PRICE and gs.gold == gold0 + 4 * NDB.CLAY_PRICE, "Chị Thoa buys clay")
	var art: String = HDB.ids()[0]
	pr.heritage.erase(art)
	gs.add_item(art, 1)
	check(nc.swap_artifacts() == 0, "an artifact the đình lacks is not swapped")
	pr.heritage[art] = 1
	check(nc.swap_artifacts() == 1 and gs.count_of("binh_gom") == 1 and gs.count_of(art) == 0, "one it holds becomes pottery")
	farm.go_to("mountain")
	check(farm.zone == "mountain", "the path leads up to Lăng Ông")
	nc.refresh(10.0)
	check(nc.residents[2].villager.present, "Sư Tịnh keeps the pagoda")
	check(farm.fishing.water_place() == "mountain", "the stream is its own water")
	var mfish := 0
	for f in DB.FISH:
		if "mountain" in f.get("where", []):
			mfish += 1
	check(mfish == 3, "three fish live only there")
	check(farm.map.fishable.size() > 0 and farm.forage.mountain_cells.size() > 50, "fishing water and forage ground")
	gs.add_item("che_shan", 10)
	check(nc.trade(3) == "" and gs.count_of("che_shan") == 0 and gs.count_of("hoa_mai") >= 3, "the altar trades tea for apricot blossom")
	check(nc.trade(3) != "", "not without the offering")
	farm._on_zone_exit("mountain")
	await frames(2)
	farm.go_to("forest")
	check(farm.zone == "forest", "back down to the forest")
	farm.go_to("farm")

	print("[year-end vote and ending]")
	var PDB = load("res://scripts/data/progression_db.gd")
	var hud = main.get_node("HUD")
	var year_days: int = 112
	pr.award = 0
	pr.award_year = 0
	pr.mailbox.clear()
	pr.deliver_mail(year_days)
	check(pr.award_year == 0 and pr.award == 0, "no vote at the end of year 1")
	pr.deliver_mail(2 * year_days)
	check(pr.award_year == 2 and pr.award >= 1 and pr.award < 4, "the village votes on the last day of year 2 (%d ears)" % pr.award)
	var letter_ok := false
	for id in pr.mailbox:
		letter_ok = letter_ok or str(id).begins_with("award:2:")
	check(letter_ok, "Ông Ba writes with the result")
	var ears_before: int = pr.award
	pr.deliver_mail(2 * year_days)
	check(pr.award_year == 2 and pr.mailbox.filter(func(i): return str(i).begins_with("award:")).size() == 1, "one vote a year")
	check(PDB.ears_for(0) == 1 and PDB.ears_for(100) == 4, "scores map to one to four ears")
	pr.stats["earned"] = 400000
	for sk in ["farming", "fishing", "foraging", "mining"]:
		pr.xp[sk] = 1000000
	for n in range(1, 9):
		pr.chapter_done[n] = 1
	for v in ["ong_ba", "ba_sau", "chu_tu", "co_lan", "ong_nam", "thay_luc"]:
		pr.friendship[v] = TDB.POINTS_PER_HEART * 8
	for id in HDB.ids():
		pr.heritage[id] = 1
	for i in 20:
		pr.fish_log["fish_%d" % i] = {}
	for b in ["barn", "coop2", "house1", "house2", "house3"]:
		pr.buildings[b] = 1
	var score: Array = pr.award_score()
	check(score[-1][1] >= 95, "a full farm scores near 100 (%d)" % score[-1][1])
	pr.deliver_mail(3 * year_days)
	check(pr.award == 4 and pr.award_year == 3, "below four ears it votes again the next year, and four come")
	check(pr.unlocked.has("model_farm"), "achievement: Nông hộ tiêu biểu")
	pr.deliver_mail(4 * year_days)
	check(pr.award_year == 3, "no more votes after four ears")
	check(pr.award >= ears_before, "the certificate never goes down")
	farm.refresh_house()
	gt.day = PDB.ENDING_DAY - 1
	check(not pr.ending_due(gt.day), "no ending before Tết of year 3")
	gt.day = PDB.ENDING_DAY
	pr.ending_day = 0
	var ended := [false]
	var run_end := func() -> void:
		ended[0] = await main.play_new_year()
	run_end.call()
	var end_lines := 0
	for i in 40:
		await frames(1)
		if hud._modal == hud._dialogue:
			end_lines += 1
			hud._close_modal()
	check(ended[0] and end_lines == PDB.ENDING_LINES.size(), "the village comes for Tết (%d lines)" % end_lines)
	check(pr.ending_day == PDB.ENDING_DAY and pr.unlocked.has("two_years"), "achievement: Hai năm bên sông")
	check(not await main.play_new_year(), "the ending plays once")
	pr.deliver_mail(gt.day)
	check("thanks_y3" in pr.mailbox, "the village's thank-you letter")
	var saved_p: Dictionary = pr.save_state()
	pr.load_state(saved_p)
	check(pr.ending_day == PDB.ENDING_DAY and pr.award == 4 and pr.award_year == 3, "the vote and the ending survive a save")
	gs.add_gold(1)
	check(not gt.paused, "play goes on after the ending")

	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)
