extends SceneTree
## Headless test of the content that opens over the two years: the Nhà truyền thống (artifacts,
## dig spots, gifts), fruit trees and beehives, and the big barn with its cows and goats and
## the coop's ducks. Each is gated on a story chapter (ProgressionDB).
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
	check(gs.count_of("to_ong") == HDB.MILESTONES[10].to_ong, "…with beehives")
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
	for c in farm.map.tillable:
		if orchard.plant_block(c) == "" and orchard.plant_block(c + Vector2i(1, 0)) == "":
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

	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)
