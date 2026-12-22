extends SceneTree
## Headless test of year 2 of Làng Vĩnh Hy (story act 2, chapters 5-8, MQ19-MQ33): Tết, the
## boatyard and the launch, the wreck, the miners and the pump, the reef, the shared kitchen,
## the dolphins, the storm, the pier, the whale calf, mother's visit, the iron box, floor 120,
## Hang Ông, the meeting at the đình, and saving it all.
## Run: $GODOT --headless --path . --script res://tests/year2_story_test.gd  (exit code = failures)

var fails := 0
var answers: Array = [] # what the next choices are answered, in order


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


func _at(gt, day: int, hour: int) -> void:
	gt.day = day
	gt.total_minutes = hour * 60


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
	var STORY = load("res://scripts/data/story_db.gd")
	var MDB = load("res://scripts/data/mine_db.gd")
	var MEM = load("res://scripts/data/memory_db.gd")
	var TDB = load("res://scripts/data/town_db.gd")
	var DB = load("res://scripts/data/item_db.gd")
	var CALLS = load("res://scripts/data/call_db.gd")
	var HEART: int = TDB.POINTS_PER_HEART
	var scenes := []
	farm.scene_requested.connect(func(lines: Array) -> void: scenes.append(lines))
	var said := [""]
	farm.dialogue_requested.connect(func(_who: String, text: String) -> void: said[0] = text)
	var asked := []
	farm.choice_requested.connect(func(_t: String, text: String, options: Array, done: Callable) -> void:
		asked.append([text, options])
		if not answers.is_empty():
			done.call(answers.pop_front()))
	var went := []
	farm.travel_requested.connect(func(t: String) -> void: went.append(t))
	var who: Dictionary = farm.town.villagers
	pr.reset()
	gs.slots.fill(null)

	print("[pacing]")
	var mqs := {}
	for n in range(5, 9):
		for t: Dictionary in PDB.chapter(n).tasks:
			if t.has("mq"):
				mqs[t.mq] = true
	var all_mq := true
	for i in range(19, 34):
		all_mq = all_mq and mqs.has("MQ%02d" % i)
	check(all_mq, "chapters 5-8 carry MQ19-MQ33")
	var days: Array = PDB.earliest_days()
	check(days[7][1] >= STORY.CLEAR_DAY, "the meeting at the đình cannot come before Đông 20 of year 2")
	check(days[6][1] >= STORY.IRON_BOX_DAY, "the storm chapter ends after the iron box (Thu 16)")

	print("[Tết, year 2 (MQ19)]")
	_at(gt, STORY.TET_DAY, 10)
	gs.gold = 1000
	var na_before: int = pr.friendship.get("be_na", 0)
	farm.social.interact(who["be_na"])
	check(pr.stats.get("tet_lixi", 0) == 1 and gs.gold == 1000 - STORY.TET_LIXI and said[0] == STORY.TET_NA,
		"lucky money for Bé Na")
	check(pr.stats.get("xong_dat", 0) == 1 and pr.friendship.get("be_na", 0) >= na_before + TDB.POINTS_PER_HEART,
		"the first greeting of Tết is a first-footing: Bé Na's house gains a heart")
	var mai_before: int = pr.friendship.get("ba_sau", 0)
	scenes.clear()
	farm.social.interact(who["ba_sau"])
	check(pr.stats.get("tet_banh", 0) == 1 and gs.count_of("banh_tet") == STORY.TET_BANH and scenes.size() == 1
		and pr.friendship.get("ba_sau", 0) < mai_before + TDB.POINTS_PER_HEART, "bánh tét wrapped with Cô Mai; one first-footing a year")
	gs.slots[gs.selected] = {"id": "banh_tet", "count": 1, "q": 0}
	gs.energy = 10
	farm.tools.eat_selected()
	gt.day += 3
	gs.clear_buffs()
	check(gs.buff("luck") == 1, "a bánh tét's luck lasts through the nights")
	gt.day += 5
	gs.clear_buffs()
	check(gs.buff("luck") == 0, "and ends after the week")
	gt.day -= 8
	pr.calls_heard.merge({"first_night": 1, "bat_cave": 40, "the_photo": 69}) # year 1's calls
	var call: Dictionary = pr.take_call(21.0)
	check(call.get("id", "") == "tet_2" and pr.stat_value("tet_y2") == 4, "and mother's Tết call: the first Tết done")

	print("[the boatyard and the launch (MQ20, MQ23)]")
	scenes.clear()
	farm.scenery.ask_boat()
	check(said[0].contains("góp ở đình làng") and said[0].contains("30 thỏi đồng") and asked.is_empty(),
		"the old boat cannot row out any more: the boatyard is given at the đình")
	_at(gt, 121, 10)
	check(pr.project_block("xuong_ghe").contains("Xuân 10"), "the boatyard waits for Xuân 10")
	_at(gt, 122, 10)
	gs.add_item("wood", 200)
	gs.add_item("copper_bar", 30)
	gs.add_item("iron_bar", 20)
	gs.gold = 15000
	check(pr.project_block("xuong_ghe").contains("Ông Lực 5 tim"), "it needs Ông Lực at five hearts")
	pr.friendship["chu_tu"] = 5 * HEART
	farm.services.give_to_project("xuong_ghe")
	check(pr.projects.has("xuong_ghe") and gs.gold == 0 and gs.count_of("wood") == 0, "the boatyard is built")
	farm.scenery.ask_boat()
	check(said[0].contains("hạ thủy") and said[0].contains("Bến Ghe"), "the boat says when to come for the launch")
	farm.go_to("ferry")
	check(pr.stats.get("boat_launched", 0) == 0, "the boat takes three days")
	farm.go_to("town")
	_at(gt, 122 + STORY.BOAT_DAYS, 10)
	answers = ["Cá Nhỏ"]
	scenes.clear()
	farm.go_to("ferry")
	check(pr.stat_value("boat_launched") == 1 and pr.story.boat_name == "Cá Nhỏ" and scenes.size() == 2
		and scenes[1][0][1].contains("Cá Nhỏ"), "launched and named \"Cá Nhỏ\"")
	farm.go_to("town")
	farm.go_to("farm")
	answers = ["go"]
	went.clear()
	gs.energy = 100
	farm.scenery.ask_boat()
	check(went == ["sea_isle"], "the boat rows out to Hòn Nghê")
	scenes.clear()
	farm.go_to("sea_isle")
	check(pr.stat_value("wreck_found") == 1 and scenes.size() == 1, "behind the island: the old wreck")
	farm.go_to("farm")

	print("[the miners and the pump (MQ21)]")
	pr.stats["bought_den_dat_2"] = 1
	check(MDB.reach_block(81).contains("ngập") and MDB.can_reach(80), "floor 81 is flooded")
	_at(gt, STORY.MINERS_DAY - 1, 10)
	farm.social.interact(who["anh_bay"])
	check(pr.stat_value("pump") == 0, "before Xuân 14 Đạt has nothing to say about it")
	_at(gt, STORY.MINERS_DAY, 10)
	asked.clear()
	answers = ["luc"]
	scenes.clear()
	farm.social.interact(who["anh_bay"])
	check(asked.size() == 1 and asked[0][1][2][0] == "", "the third way needs Đạt at four hearts")
	check(pr.stat_value("pump") == 1 and pr.story.mine_choice == "luc" and MDB.can_reach(120) and scenes.size() == 2,
		"siding with Ông Lực: they build the pump anyway, floors 81-120 open")
	check(MDB.FLOORS == 120 and MDB.region_of(110).name == "Lò Ngập" and not MDB.monster_kinds(110).is_empty(),
		"the flooded galleries, floors 101-120, have their creatures")

	print("[the reef (MQ24)]")
	_at(gt, 141, 10)
	gs.add_item("stone", 300)
	gs.add_item("iron_ore", 50)
	pr.friendship["hai"] = 4 * HEART
	farm.services.give_to_project("ran")
	check(pr.projects.has("ran") and pr.story.reef == 1, "the reef goes down: level 1")
	farm.story.refresh_calf()
	check(farm.story._reef_sign.visible, "its sign stands on Bãi Nam")
	gs.add_item("stone", 100)
	gs.add_item("iron_ore", 20)
	answers = ["drop"]
	farm.story.reef_used()
	check(pr.story.reef_season == 5 and gs.count_of("stone") == 50, "this season's stone and iron dropped")
	check(pr.drop_reef().contains("Mùa này"), "once a season")
	pr.deliver_mail(160)
	check(pr.story.reef == 1, "not before the season turns")

	print("[the season without fish (MQ25)]")
	_at(gt, STORY.KITCHEN_FROM, 10)
	gs.add_item("turnip", 25)
	gs.add_item("melon", 10)
	for i in 4:
		answers.append("give")
		farm._enter_shop("diner")
	check(pr.story.kitchen == 35 and gs.count_of("turnip") == 0 and farm.zone != "shop_diner",
		"produce for Tùng's shared kitchen, the cheapest first")
	var mai: int = pr.friendship.get("ba_sau", 0)
	pr.deliver_mail(STORY.KITCHEN_TO + 1)
	check(pr.stat_value("kitchen_over") == 1 and pr.stat_value("shared_kitchen") == 1
		and pr.friendship.get("ba_sau", 0) == mai + STORY.KITCHEN_POINTS, "thirty or more: the village warms to the farm")

	print("[dolphins at Cầu Ngư (MQ26)]")
	_at(gt, STORY.DOLPHIN_DAY, 12)
	farm.go_to("ferry")
	check(pr.stat_value("dolphins_seen") == 0, "not before 17:00")
	farm.go_to("town")
	_at(gt, STORY.DOLPHIN_DAY, 17)
	farm.go_to("ferry")
	check(pr.stat_value("dolphins_seen") == 1, "with a reef, the dolphins come")
	farm.go_to("town")
	farm.go_to("farm")

	print("[the storm (MQ27)]")
	pr.deliver_mail(STORY.STORM_DAYS[0])
	check(pr.story.reef == 2, "the reef grew with the season (level 2)")
	check(STORY.STORM_DAYS.all(func(d: int) -> bool: return gt.weather_for(d) == "rain"), "Thu 1-3: the storm")
	_at(gt, STORY.STORM_DAYS[0], 10)
	answers = ["tie"]
	farm.go_to("house")
	check(not pr.story.roof_tied, "no rope, no roof tied")
	farm.go_to("farm")
	gs.add_item("day_thung", 5)
	answers = ["tie"]
	farm.go_to("house")
	check(pr.story.roof_tied and gs.count_of("day_thung") == 0, "five ropes: the roof is tied down")
	farm.go_to("farm")
	answers = ["pull"]
	farm.scenery.ask_boat()
	check(pr.story.boat_pulled, "the boat is pulled up")
	_at(gt, STORY.STORM_DAYS[-1], 12)
	farm._enter_shop("general")
	check(pr.story.storm_helped.is_empty(), "nobody needs help by day")
	_at(gt, STORY.STORM_DAYS[-1], 20)
	var luc: int = pr.friendship.get("chu_tu", 0)
	for shop in ["general", "blacksmith", "diner", "diner"]:
		farm._enter_shop(shop)
	check(pr.story.storm_helped.size() == 3 and pr.friendship.get("chu_tu", 0) == luc + STORY.STORM_POINTS,
		"three houses helped in the night, each once")
	# The night: an untied roof costs every other crop in the open.
	var cells: Array = farm.map.tillable.keys().slice(0, 4)
	for c: Vector2i in cells:
		farm.weeds.erase(c)
		farm.till(c)
		farm.plant(c, "tomato")
	pr.story.roof_tied = false
	farm.advance_day()
	check(cells.filter(func(c: Vector2i) -> bool: return farm.plots[c].crop == "").size() == 2, "an untied roof: half the crops lost")
	pr.deliver_mail(STORY.STORM_AFTER)
	check(pr.stat_value("storm_passed") == 1 and pr.boat_usable(), "Thu 4: the storm has passed; the boat was pulled up")

	print("[the pier (MQ29)]")
	_at(gt, 173, 10)
	gs.add_item("wood", 150)
	gs.add_item("stone", 100)
	pr.friendship["ong_ba"] = 3 * HEART
	check(pr.project_block("cau_tau").contains("6 người"), "it needs six villagers at two hearts")
	for v in ["ong_ba", "ba_sau", "chu_tu", "co_lan", "anh_bay", "hai"]:
		pr.friendship[v] = maxi(pr.friendship.get(v, 0), 2 * HEART)
	farm.services.give_to_project("cau_tau")
	check(pr.projects.has("cau_tau") and pr.sell_bonus("fish_duc") > 1.0, "the pier: fish sell for more")

	print("[the whale calf (MQ28)]")
	_at(gt, STORY.WHALE_DAY, 9)
	farm.go_to("ferry")
	farm.go_to("bai_nam")
	check(farm.story._calf_sprite.visible, "a whale calf stranded on Bãi Nam")
	gs.slots.fill(null)
	gs.add_item("watering_can", 1)
	gs.selected = 0
	gs.energy = 100
	for i in STORY.WHALE_WET:
		farm.story.calf_used()
	check(pr.story.whale_wet == STORY.WHALE_WET and pr.stat_value("whale_saved") == 0, "kept wet, but not enough hands")
	farm.go_to("ferry")
	farm.go_to("town")
	for v in ["ong_ba", "ba_sau", "chu_tu", "co_lan", "co_lan", "anh_bay"]:
		farm.social.interact(who[v])
	check(pr.story.whale_called.size() == 5 and said[0].contains("Đi liền"), "five villagers called")
	farm.go_to("ferry")
	farm.go_to("bai_nam")
	scenes.clear()
	farm.story.calf_used()
	check(pr.stat_value("whale_saved") == 1 and scenes.size() == 1 and not farm.story._calf_sprite.visible,
		"the village pushes the calf out to sea")
	pr.stats.erase("whale_saved")
	_at(gt, STORY.WHALE_DAY, STORY.WHALE_LATE + 1)
	scenes.clear()
	farm.go_to("ferry")
	farm.go_to("bai_nam")
	check(pr.stat_value("whale_saved") == 1 and scenes[0] == STORY.WHALE_LATE_LINES, "coming late: the village saved it")
	farm.go_to("ferry")
	farm.go_to("town")

	print("[mother comes (MQ30)]")
	_at(gt, STORY.MOM_DAY, 18)
	farm.go_to("ferry")
	farm.go_to("town")
	check(pr.stat_value("mom_story") == 0, "without the photo she does not come")
	var call_far: Dictionary = {}
	for c: Dictionary in CALLS.CALLS:
		if c.id == "mom_far":
			call_far = c
	check(not call_far.is_empty() and CALLS.due(STORY.MOM_DAY, 21.0, {"tet_2": 113, "first_night": 1, "bat_cave": 40, "the_photo": 69},
		{}).get("id", "") == "mom_far", "she calls instead")
	pr.memories["photo"] = 70
	pr.friendship["chu_tu"] = STORY.MOM_HEARTS * HEART
	farm.go_to("ferry")
	scenes.clear()
	farm.go_to("town")
	check(pr.stat_value("mom_story") == 1 and scenes.size() == 1 and scenes[0] == STORY.MOM, "with them, mother comes home for Trung Thu")
	check(CALLS.due(STORY.MOM_DAY, 21.0, {"tet_2": 113, "first_night": 1, "bat_cave": 40, "the_photo": 69}, {"photo": 70}).is_empty(),
		"and does not call")

	print("[the iron box (MQ31)]")
	_at(gt, STORY.IRON_BOX_DAY, 20)
	farm.go_to("farm")
	farm.go_to("bat_cave")
	check(not pr.memories.has("letter"), "not at night: the bats are out")
	farm.go_to("farm")
	_at(gt, STORY.IRON_BOX_DAY, 10)
	scenes.clear()
	farm.go_to("bat_cave")
	check(pr.memories.has("letter") and gs.count_of("thu_ong_bay") == 1 and scenes.size() == 1, "behind the rock: the letter (memory 6)")
	farm.go_to("farm")

	print("[the deepest floor and Hang Ông (MQ32)]")
	check(MEM.mine_keepsake(120) == "ban_ve_mo", "floor 120's chest holds the plan once the letter is read")
	went.clear()
	farm._travel_if_open("hang_ong")
	check(went.is_empty(), "Hang Ông is shut before")
	farm.go_to("cave")
	farm.mine.go_to_level(120)
	answers = ["go"]
	scenes.clear()
	farm.mine.open_chest()
	check(gs.count_of("ban_ve_mo") == 1 and pr.stat_value("blueprint_found") == 1 and scenes.size() == 1 and went == ["hang_ong"],
		"the plan, then the sound of waves: on to Hang Ông")
	farm.mine.reset()
	farm.go_to("hang_ong")
	await physics_frame
	check(farm.zone == "hang_ong" and farm.fishing.water_place() == "whale_cave", "Hang Ông, its own waters")
	var moon: Dictionary = DB.get_fish("fish_mat_trang")
	check(moon.get("legend", false) and DB.lives_in(moon, "whale_cave") and DB.fish_active(moon, "winter", "sunny", 22.0),
		"Cá Mặt Trăng, the cave's legend, bites on winter nights")
	farm.go_to("bai_nam")
	await physics_frame
	check(farm.player.global_position.distance_to(farm.zones.bai_nam.spot_from("hang_ong")) < 1.0, "the cave opens onto Bãi Nam")
	farm.go_to("ferry")
	farm.go_to("town")

	print("[clearing his name (MQ33)]")
	_at(gt, 200, 10)
	gs.selected = gs.slots.find(gs.slots.filter(func(s) -> bool: return s != null and s.id == "ban_ve_mo")[0])
	farm.social.interact(who["ong_ba"])
	check(pr.memories.has("mine_map") and pr.meeting_day() == STORY.CLEAR_DAY, "the plan shown to Bà Thào: the meeting is Đông 20")
	_at(gt, STORY.CLEAR_DAY, 10)
	pr.friendship["chu_tu"] = STORY.CLEAR_HEARTS * HEART - 1
	farm.go_to("ferry")
	farm.go_to("town")
	check(pr.stat_value("grandfather_cleared") == 0, "it waits for Ông Lực at six hearts")
	pr.friendship["chu_tu"] = STORY.CLEAR_HEARTS * HEART
	var thao: int = pr.friendship.get("ong_ba", 0)
	farm.go_to("ferry")
	scenes.clear()
	farm.go_to("town")
	check(pr.stat_value("grandfather_cleared") == 1 and scenes[0] == STORY.CLEAR
		and pr.friendship.get("ong_ba", 0) == thao + STORY.CLEAR_POINTS, "the meeting: ông Bảy's name is cleared, a heart with everyone")
	check(pr.memories.has("letter") and pr.memories.has("mine_map"), "memories 6 and 7 learnt")

	print("[the chapters close]")
	pr.memories["notebook_2"] = 130
	var open_main := []
	for n in range(5, 9):
		for t: Dictionary in PDB.main_tasks(n):
			if t.has("stat") and pr.stat_value(t.stat) < t.goal:
				open_main.append(t.id)
	check(open_main.is_empty(), "every main task of chapters 5-8 is met %s" % [open_main])

	print("[saving]")
	var saved: Dictionary = pr.save_state()
	pr.reset()
	check(pr.story.reef == 0 and pr.story.boat_name == "", "a new game: no year 2 yet")
	pr.load_state(saved.duplicate(true))
	check(pr.story.reef == 2 and pr.story.boat_name == "Cá Nhỏ" and pr.story.storm_helped.size() == 3
		and pr.story.mine_choice == "luc" and pr.meeting_day() == STORY.CLEAR_DAY, "the boat, the reef, the storm, the choice are saved")

	print("RESULT: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(fails)
