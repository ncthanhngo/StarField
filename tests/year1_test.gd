extends SceneTree
## Headless test of year 1 of Làng Vĩnh Hy (story chapters 2-4, MQ08-MQ18): the pacing, the fish
## market and the school (shared works 2-3), the bat colony, the mine's dark galleries, the new
## shores (Bãi Nam, the river mouth) and their fish, the attic, Ông Lực's story, the whale's
## bones, Lễ Cầu Ngư, the year-end dinner, and saving it all.
## Run: $GODOT --headless --path . --script res://tests/year1_test.gd  (exit code = failures)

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
	gs.slots.resize(36)
	var gt = root.get_node("GameTime")
	var pr = root.get_node("Progress")
	var PDB = load("res://scripts/data/progression_db.gd")
	var PJ = load("res://scripts/data/project_db.gd")
	var CDB = load("res://scripts/data/colony_db.gd")
	var DB = load("res://scripts/data/item_db.gd")
	var SDB = load("res://scripts/data/shop_db.gd")
	var MDB = load("res://scripts/data/mine_db.gd")
	var STORY = load("res://scripts/data/story_db.gd")
	var WDB = load("res://scripts/data/world_db.gd")
	var TDB = load("res://scripts/data/town_db.gd")
	var scenes := []
	farm.scene_requested.connect(func(lines: Array) -> void: scenes.append(lines))
	var said := [""]
	farm.dialogue_requested.connect(func(_who: String, text: String) -> void: said[0] = text)

	print("[the opening: the flat in Hà Nội (MQ00)]")
	var flat = farm.apartment
	flat.start()
	farm.go_to("apartment")
	var applied := [false]
	flat.applied.connect(func() -> void: applied[0] = true)
	var pictures := []
	farm.picture_requested.connect(func(_tex: Texture2D, caption: String) -> void: pictures.append(caption))
	check(farm.zone == "apartment" and flat.bounds.has_point(farm.player.global_position) and flat.mother.visible,
		"a new game opens in mother's flat, mother there")
	flat.open_drawer()
	check(said[0] == STORY.PROLOGUE_NOT_YET and not flat.postcard, "mother's drawer: the boxes first")
	flat.open_laptop()
	check(said[0] == STORY.PROLOGUE_LAPTOP_IDLE, "the laptop: only the work mail for now")
	flat.pick(0)
	check(flat.carrying == 0 and said[0] == STORY.PROLOGUE_THINGS[0] and not flat._thing_sprites[0].visible, "the books picked up")
	flat.pick(2)
	check(flat.carrying == 0 and flat._thing_sprites[2].visible, "one thing at a time")
	flat.put(1)
	check(flat.carrying == 0 and flat.packed == [0, 0, 0], "books do not go in the clothes box")
	flat.put(0)
	check(flat.carrying == -1 and flat.packed[0] == 1 and flat.boxes[0].prompt.contains("1/2"), "into the books box")
	for i in range(1, flat.THINGS.size()):
		flat.pick(i)
		flat.put(flat.THINGS[i][0])
	check(flat.boxes_done() and said[0] == STORY.PROLOGUE_PACKED_ALL, "three boxes taped shut")
	flat.mother_to_balcony()
	flat.listen()
	check(said[0] == STORY.PROLOGUE_MOTHER[0], "mother on the phone, out on the balcony")
	flat.open_drawer()
	check(flat.postcard and pictures.size() == 1 and pictures[0] == STORY.PROLOGUE_POSTCARD, "the postcard of Làng Vĩnh Hy")
	check(not STORY.PROLOGUE_POSTCARD.contains("Bảy") and not STORY.PROLOGUE_NOTICE.contains("Bảy"), "ông Bảy is not named yet")
	farm.choice_requested.connect(func(_t: String, _x: String, _o: Array, done: Callable) -> void: done.call(""), CONNECT_ONE_SHOT)
	flat.open_laptop()
	check(flat.read_notice and not applied[0], "the notice can wait")
	farm.choice_requested.connect(func(_t: String, _x: String, _o: Array, done: Callable) -> void: done.call("apply"), CONNECT_ONE_SHOT)
	flat.open_laptop()
	check(applied[0] and flat.done, "applied to \"Về Làng\"")
	farm.leave_house()

	print("[pacing]")
	var mqs := {}
	for n in range(2, 5):
		for t: Dictionary in PDB.chapter(n).tasks:
			if t.has("mq"):
				mqs[t.mq] = true
	var all_mq := true
	for i in range(8, 19):
		all_mq = all_mq and mqs.has("MQ%02d" % i)
	check(all_mq, "chapters 2-4 carry MQ08-MQ18")
	var days: Array = PDB.earliest_days()
	check(days[1][1] >= 2 * 28 + 5, "the fish market needs autumn produce: chapter 2 ends Thu 5 at the earliest")
	check(days[3][0] >= 3 * 28 + 1 and days[3][1] == 112, "chapter 4 cannot end before the year-end dinner on Đông 28")
	var per_day: float = (20 - gt.DAY_START_HOUR) * 60.0 / gt.MINUTES_PER_TICK * gt.REAL_SECONDS_PER_TICK
	var hours: float = per_day * 112.0 / 3600.0
	print("       year 1 to bed at 20:00: %.1f real hours (a third of the 100+ to the ending)" % hours)
	check(hours >= 32.0 and hours <= 40.0, "year 1 takes about 34 real hours: %.1f" % hours)
	check(main._playing and pr.playtime >= 0.0, "real playtime is counted once the game is on")

	print("[the shores open in summer]")
	var went := []
	farm.travel_requested.connect(func(t: String) -> void: went.append(t))
	gt.day = 28
	farm._travel_if_open("bai_nam")
	check(went.is_empty() and not WDB.zone_open("cua_lach", 28), "Xuân 28: the way to Bãi Nam is still blocked")
	gt.day = 29
	farm._travel_if_open("bai_nam")
	check(went == ["bai_nam"], "Hạ 1: Bãi Nam opens")
	farm.go_to("ferry")
	farm.go_to("bai_nam")
	await physics_frame
	check(farm.zone == "bai_nam" and farm.fishing.water_place() == "surf", "Bãi Nam is reached from the landing, its own waters")
	farm.go_to("ferry")
	await physics_frame
	check(farm.player.global_position.distance_to(farm.ferry.east_spot) < 1.0, "back at the east end of the landing")
	farm.go_to("bai_da")
	farm.go_to("cua_lach")
	await physics_frame
	check(farm.zone == "cua_lach" and farm.fishing.water_place() == "estuary", "the river mouth is reached from Bãi Đá")
	farm.go_to("bai_da")
	await physics_frame
	check(farm.player.global_position.distance_to(farm.zones.bai_da.spot_from("cua_lach")) < 1.0, "back by Bãi Đá's east lane")
	farm.go_to("farm")
	var surf: Array = DB.FISH.filter(func(f: Dictionary) -> bool: return DB.lives_in(f, "surf"))
	var estuary: Array = DB.FISH.filter(func(f: Dictionary) -> bool: return DB.lives_in(f, "estuary"))
	check(surf.size() >= 6 and estuary.size() >= 5, "%d fish in the surf, %d in the river mouth" % [surf.size(), estuary.size()])
	var eel: Dictionary = DB.get_fish("fish_chinh_bong")
	check(eel.get("legend", false) and DB.fish_active(eel, "summer", "sunny", 22.0) and not DB.fish_active(eel, "summer", "sunny", 12.0)
		and not DB.fish_active(eel, "fall", "sunny", 22.0), "Cá Chình Bông: the river mouth's legend, summer nights only")
	check(not DB.FISH.any(func(f: Dictionary) -> bool: return f.get("legend", false) and not f.has("seasons")),
		"no legend bites all year round")

	print("[the fish market, shared work 2]")
	pr.reset()
	gs.slots.fill(null)
	gt.day = 19
	gs.add_item("turnip", 3)
	check(pr.give_project_kinds("cho_ca").is_empty(), "before Xuân 20 nothing is gathered yet")
	gt.day = 20
	pr.deliver_mail(20)
	check("cho_ca_soon" in pr.mailbox, "Xuân 20: Cô Mai writes to keep some spring produce")
	gs.add_item("potato", 2)
	gs.add_item("strawberry", 1)
	gs.add_item("bok_choy", 1)
	var got: Array = pr.give_project_kinds("cho_ca")
	check(got.size() == 3 and pr.kinds_given("cho_ca", "spring").size() == 3 and gs.count_of("turnip") == 2,
		"three spring kinds taken, one of each, the rest stays in the bag")
	check(gs.count_of("bok_choy") == 1, "a fourth spring kind is not needed")
	check(pr.project_block("cho_ca").contains("Hạ 1"), "it cannot be finished before Hạ 1: " + pr.project_block("cho_ca"))
	gt.day = 29
	check(pr.project_block("cho_ca").contains("mùa Hạ"), "summer produce still missing: " + pr.project_block("cho_ca"))
	for id in ["tomato", "melon", "chili", "pumpkin", "eggplant", "sweet_potato", "fish_carp", "fish_perch", "fish_duc",
			"fish_nuc", "fish_dua", "fish_kinh", "fish_be"]:
		gs.add_item(id, 1)
	gs.add_item("vai", 1)
	farm.services.give_to_project("cho_ca")
	check(pr.kinds_given("cho_ca", "fish").size() == 6 and pr.kinds_given("cho_ca", "fall").size() == 3
		and gs.count_of("vai") == 1 and gs.count_of("fish_be") == 1, "six fish kinds and three autumn ones; fruit is not produce")
	check(said[0].contains("Cô Mai 3 tim"), "then it waits for Cô Mai's friendship: " + said[0])
	pr.friendship["ba_sau"] = 3 * TDB.POINTS_PER_HEART
	gs.gold = 4000
	check(pr.project_block("cho_ca").contains("5000G"), "and the gold")
	gs.gold = 6000
	farm.services.give_to_project("cho_ca")
	check(pr.projects.has("cho_ca") and gs.gold == 1000, "the fish market is rebuilt")
	check(pr.stat_value("project_cho_ca") == 1 and pr.open_projects().is_empty(), "MQ08 met; nothing else open in summer")
	var sunday := 29
	while load("res://scripts/data/order_db.gd").weekday(sunday) != 6:
		sunday += 1
	check(load("res://scripts/data/market_db.gd").is_market_day(sunday), "the Sunday market meets from now on")

	print("[the mine's dark galleries]")
	check(not MDB.can_reach(41) and MDB.can_reach(40), "floor 41 needs the miner's lamp")
	farm.go_to("cave")
	farm.mine.go_to_level(40)
	farm.mine.descend()
	check(farm.mine.level() == 40, "without it the way down stays dark")
	var market: Variant = pr.projects["cho_ca"]
	pr.projects.erase("cho_ca")
	gs.gold = 5000
	check("den_dat_2" in SDB.stock_for("blacksmith", "summer") and SDB.item_block("den_dat_2").contains("chợ cá")
		and SDB.buy_item("den_dat_2", 1) != "" and gs.gold == 5000, "before the fish market the lamp shows at the forge, locked, saying why")
	pr.projects["cho_ca"] = market
	check("den_dat_2" in SDB.stock_for("blacksmith", "summer") and SDB.item_block("den_dat_2") == "", "the forge sells the lamp once the fish market stands")
	check(SDB.buy_item("den_dat_2", 1) == "" and not "den_dat_2" in SDB.stock_for("blacksmith", "summer"), "bought once")
	farm.mine.descend()
	check(farm.mine.level() == 41, "with it, floor 41")
	farm.mine.reset()
	farm.go_to("farm")

	print("[the bat colony]")
	gt.day = 35
	check(not "hop_doi" in SDB.stock_for("blacksmith", "summer"), "no bat box on the shelf before chapter 2")
	pr.chapter_open[2] = 29
	gs.gold = 5000
	check("hop_doi" in SDB.stock_for("blacksmith", "summer") and SDB.item_block("hop_doi").contains("Hải")
		and SDB.buy_item("hop_doi", 1) != "" and gs.gold == 5000 and not "cay_vai" in SDB.stock_for("general", "summer"),
		"before Hải's survey the bat box shows locked, saying why, and there are no fruit trees")
	check(pr.bat_hint().contains("Hạ 8"), "the quest page sends the player to the survey")
	pr.chapter_open.erase(2) # the MQ09 reward would add to the guano counted below
	gt.day = CDB.SURVEY_DAY
	scenes.clear()
	farm.go_to("bat_cave")
	check(pr.stat_value("bat_survey") == 1 and scenes.size() == 1 and scenes[0][1][0] == "hai", "Hạ 8: Hải surveys the cave (MQ09)")
	check("hop_doi" in SDB.stock_for("blacksmith", "summer") and "cay_vai" in SDB.stock_for("general", "summer")
		and "hom_thanh_long" in SDB.stock_for("general", "summer"), "then the bat box, fruit trees and dragon fruit are on sale")
	check(pr.bat_hint().contains("Lò rèn"), "then to the forge for the bat box")
	gs.slots.fill(null)
	check(SDB.buy_item("hop_doi", 1) == "", "the forge sells the bat box after the survey")
	check(pr.bat_hint().contains("treo"), "then back to the cave to hang it")
	gs.selected = 0
	farm.roost_used()
	check(pr.colony.box == CDB.SURVEY_DAY and gs.count_of("hop_doi") == 0, "the bat box goes up in the roost")
	pr.stats["trees_planted"] = 2
	pr.deliver_mail(CDB.SURVEY_DAY + 7)
	check(pr.colony.level == 0, "two fruit trees are not enough")
	pr.stats["trees_planted"] = 3
	pr.deliver_mail(CDB.SURVEY_DAY + 6)
	check(pr.colony.level == 0, "nor less than a week")
	gt.day = CDB.SURVEY_DAY + 7
	pr.deliver_mail(gt.day)
	check(pr.colony.level == 1 and pr.stat_value("bat_level") == 1, "a week with three fruit trees: level 1")
	farm.roost_used()
	check(gs.count_of("phan_doi") == 1, "the roost gives guano in the morning")
	farm.roost_used()
	check(gs.count_of("phan_doi") == 1, "once a week")
	gt.day += CDB.GUANO_DAYS - 1
	farm.roost_used()
	check(gs.count_of("phan_doi") == 1, "not again within the week")
	gt.day += 1
	farm.roost_used()
	check(gs.count_of("phan_doi") == 2, "a week later there is more")
	gs.remove_item("phan_doi", 1)
	gt.day -= CDB.GUANO_DAYS
	var cell: Vector2i = farm.map.tillable.keys()[0]
	farm.weeds.erase(cell)
	farm.till(cell)
	farm.plant(cell, "tomato")
	gs.selected = gs.slots.find(gs.slots.filter(func(s) -> bool: return s != null and s.id == "phan_doi")[0])
	farm.tools.use("phan_doi", cell)
	check(farm.plots[cell].growth == 1 and gs.count_of("phan_doi") == 0, "guano makes a crop grow a day at once")
	check(not _apply_cmd(farm, {"op": "fertilize", "cell": cell, "days": 0}), "no dose, no growth")
	gt.day = 2 * 28 + 1
	pr.deliver_mail(gt.day)
	check(pr.colony.level == 1, "level 2 wants more fruit trees (%d)" % CDB.trees_for(1))
	pr.colony.level = 1
	pr.stats["trees_planted"] = CDB.trees_for(1)
	pr.deliver_mail(gt.day)
	check(pr.colony.level == 2, "the first morning of autumn with them: level 2 (a level a season)")
	pr.deliver_mail(gt.day + 1)
	check(pr.colony.level == 2, "not again until the next season")
	check(load("res://scripts/data/orchard_db.gd").TREES.thanh_long.bats == 2, "dragon fruit bears only from colony level 2")
	pr.colony.level = 5
	farm.go_to("bat_cave")
	var asked := [""]
	farm.choice_requested.connect(func(_t: String, text: String, _o: Array, done: Callable) -> void:
		asked[0] = text
		done.call("go"), CONNECT_ONE_SHOT)
	farm.roost_used()
	check(asked[0] != "" and farm.zone == "mine" and farm.mine.level() == CDB.SHORTCUT_FLOOR, "level 5: the crack leads down to floor 40")
	farm.mine.reset()
	farm.go_to("farm")
	pr.colony.level = 2

	print("[Lễ Cầu Ngư]")
	gt.day = 44
	check(TDB.festival(44).get("id", "") == "cau_ngu", "Hạ 16 is Lễ Cầu Ngư")
	gs.slots.fill(null)
	farm.services.offer_fish()
	check(pr.stat_value("cau_ngu_offered") == 0, "no fish, no offering")
	gs.add_item("fish_duc", 1)
	scenes.clear()
	var su0: int = pr.friendship.get("su_tinh", 0)
	farm.services.offer_fish()
	check(pr.stat_value("cau_ngu_offered") == 1 and gs.count_of("fish_duc") == 0 and scenes.size() == 1
		and pr.friendship.get("su_tinh", 0) > su0, "a fish offered; Ông Từ Kha tells of the twelve years (MQ11)")

	print("[the school, shared work 3, and its display case]")
	gt.day = 57
	gs.slots.fill(null)
	check("bo_ban_ghe" in SDB.stock_for("blacksmith", "fall"), "the forge sells school desks while the school needs them")
	for id in PJ.MINERALS.slice(0, 8):
		gs.add_item(id, 2)
	gs.add_item("wood", 50)
	gs.add_item("bo_ban_ghe", 3)
	pr.friendship["co_hanh"] = 3 * TDB.POINTS_PER_HEART
	farm.services.give_to_project("diem_truong")
	check(pr.projects.has("diem_truong") and gs.count_of("wood") == 0 and gs.count_of("copper_ore") == 1,
		"fifty wood, three desks, eight minerals: the school is saved")
	check(not "bo_ban_ghe" in SDB.stock_for("blacksmith", "fall"), "no more desks for sale")
	for f in DB.FISH.slice(0, 20):
		pr.fish_log[f.id] = {"count": 1, "best": 10}
	pr.found["copper_ore"] = 1
	var gold0: int = gs.gold
	farm.services._school()
	check(pr.showcase.has(0) and gs.gold == gold0 + PJ.SHOWCASE_STEPS[0][1].gold, "the display case: a quarter of the collection, a gift")
	farm.services._school()
	check(gs.gold == gold0 + PJ.SHOWCASE_STEPS[0][1].gold, "given once")

	print("[the attic and Ông Lực's story]")
	gt.day = STORY.ATTIC_DAY - 1
	check(not farm.attic_leaks(), "the attic is dry until Thu 12")
	gt.day = STORY.ATTIC_DAY
	pr.deliver_mail(gt.day)
	farm.refresh_house()
	check(farm.attic_leaks() and "ladder" in pr.mailbox, "Thu 12: it leaks, Ông Lực lends his ladder")
	scenes.clear()
	farm.climb_attic()
	check(gs.count_of("anh_cu") == 1 and pr.memories.has("photo") and scenes.size() == 1 and not farm.attic_leaks(),
		"up in the attic: the old photo, the fourth memory (MQ14)")
	var luc = farm.town.villagers["chu_tu"]
	gs.selected = gs.slots.find(gs.slots.filter(func(s) -> bool: return s != null and s.id == "anh_cu")[0])
	pr.friendship["chu_tu"] = 3 * TDB.POINTS_PER_HEART
	gt.total_minutes = 19 * 60
	farm.social.interact(luc)
	check(pr.stat_value("luc_story") == 0 and said[0].contains("Để khi khác"), "three hearts: \"another time\"")
	pr.friendship["chu_tu"] = 4 * TDB.POINTS_PER_HEART
	gt.total_minutes = 12 * 60
	farm.social.interact(luc)
	check(pr.stat_value("luc_story") == 0 and said[0].contains("Tối"), "by day he is busy")
	gt.total_minutes = 19 * 60
	scenes.clear()
	farm.social.interact(luc)
	check(pr.stat_value("luc_story") == 1 and scenes.size() == 1, "in the evening, four hearts: thirty years of silence (MQ15)")

	print("[winter: the mine, the bones, the dinner]")
	pr.chapter_open = {1: 1, 2: 29, 3: 61, 4: 85}
	pr.chapter_done = {1: 20, 2: 61, 3: 80}
	gt.day = 85
	check(pr.current_chapter() == 4, "chapter 4 (Mùa gió) is being played")
	gs.slots.fill(null)
	gs.selected = 0
	gs.add_item("iron_bar", 7)
	check(pr.give_to("chu_tu").is_empty(), "seven iron bars are not enough")
	gs.add_item("iron_bar", 3)
	gs.upgrade_tool("pickaxe", 1)
	farm.social.interact(luc)
	check(pr.chapter_given.has("give_iron") and gs.count_of("iron_bar") == 0 and gs.tool_power("pickaxe") == 2,
		"ten iron bars to Ông Lực when talking to him: the pickaxe reforged (MQ16)")
	check(pr.pending_gives().is_empty(), "nothing of it is asked at the đình")
	var dry: int = STORY.BONES_DAY
	while gt.weather_for(dry) in ["rain", "snow"]:
		dry += 1
	gt.day = STORY.BONES_DAY - 1
	gt.total_minutes = 12 * 60
	farm.go_to("forest")
	farm.go_to("mountain")
	check(pr.stat_value("ca_ong_seen") == 0, "before Đông 20 the shrine stays shut")
	farm.go_to("forest")
	gt.day = dry
	gt.total_minutes = 8 * 60
	farm.go_to("mountain")
	check(pr.stat_value("ca_ong_seen") == 0, "too early in the morning")
	farm.go_to("forest")
	gt.total_minutes = 12 * 60
	scenes.clear()
	farm.go_to("mountain")
	check(pr.stat_value("ca_ong_seen") == 1 and scenes.size() == 1, "a dry day from Đông 20, at noon: the whale's bones (MQ17)")
	farm.go_to("forest")
	farm.go_to("farm")
	pr.stats["mine_depth"] = 60
	gt.day = STORY.TAT_NIEN_DAY
	var host: String = pr.friends_here()[0]
	var pts: int = pr.friendship.get("ong_ba", 0)
	var hud = main.hud
	main._tat_nien()
	await frames(2)
	hud._choice.chosen.emit("ong_ba")
	for i in STORY.TAT_NIEN.size() + 1:
		await frames(1)
		hud.dialogue_closed.emit()
	await frames(2)
	check(pr.stat_value("tat_nien") == 1 and pr.friendship.get("ong_ba", 0) == pts + STORY.TAT_NIEN_POINTS,
		"Đông 28: the year-end dinner at the house chosen, a heart with them (MQ18)")
	check(pr.chapter_done.has(4), "chapter 4 ends: the end of act 1")
	check(host != "", "someone always hosts")

	print("[saving]")
	var saved: Dictionary = pr.save_state()
	pr.reset()
	pr.load_state(saved.duplicate(true))
	check(pr.colony.level == 2 and pr.colony.box == CDB.SURVEY_DAY and pr.projects.has("cho_ca")
		and pr.kinds_given("cho_ca", "spring").size() == 3 and pr.showcase.has(0), "the colony, the works and their gifts are saved")
	var old: Dictionary = saved.duplicate(true)
	old.erase("colony")
	old.stats["bat_level"] = 1
	pr.load_state(old)
	check(pr.colony.level == 1, "an older save's colony level is kept")

	print("RESULT: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(fails)


func _apply_cmd(farm, cmd: Dictionary) -> bool:
	return load("res://scripts/world_command.gd").apply(farm, cmd)
