extends SceneTree
## Headless test of the two-year story: the pacing (no way to finish before the end of year
## 2), chapters opening by season, tasks, handing things over at the đình, rewards, saving,
## old saves, the weekly gift limit and the year-gated 8- and 10-heart scenes.
## Run: $GODOT --headless --path . --script res://tests/progression_test.gd  (exit code = failures)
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
	var PDB = load("res://scripts/data/progression_db.gd")
	var DB = load("res://scripts/data/item_db.gd")
	var TDB = load("res://scripts/data/town_db.gd")
	var SDB = load("res://scripts/data/skill_db.gd")

	print("[pacing]")
	var year: int = gt.DAYS_PER_SEASON * gt.SEASONS.size()
	check(PDB.FINALE_DAY == 3 * year, "the finale is the last day of year 3")
	var days: Array = PDB.earliest_days()
	check(days.size() == 12, "twelve chapters, one per season")
	var ordered := true
	for i in days.size():
		ordered = ordered and days[i][0] >= PDB.season_start(i + 1) and days[i][1] >= days[i][0]
		if i > 0:
			ordered = ordered and days[i][0] >= days[i - 1][1]
	check(ordered, "each chapter opens no earlier than its season and after the one before")
	check(days[7][0] == 3 * gt.DAYS_PER_SEASON + year + 1, "chapter 8 opens on Đông 1 of year 2 at the earliest")
	check(maxi(days[11][1], PDB.FINALE_DAY) >= 3 * year, "the story cannot end before Đông 28 of year 3")
	var tasks_ok := true
	var known := true
	var ids := {}
	for c: Dictionary in PDB.CHAPTERS:
		tasks_ok = tasks_ok and c.tasks.size() >= 2 and c.tasks.size() <= 7
		for t: Dictionary in c.tasks:
			known = known and not ids.has(t.id)
			ids[t.id] = true
			if t.has("give"):
				known = known and DB.ITEMS.has(t.give[0]) and t.give[1] > 0
			else:
				known = known and t.has("stat") and t.goal > 0
		for id: String in c.reward:
			known = known and (id == "gold" or DB.ITEMS.has(id))
	check(tasks_ok, "every chapter has 2–7 tasks, so a season always has goals")
	check(known, "task ids are unique, items and rewards exist")
	check(PDB.SIDE_GOALS.size() >= 3, "at least three goals are open whatever the chapter")
	check(pr.stat_value("fish_kinds") == 0 and pr.stat_value("friends_6") == 0 and pr.stat_value("skills_5") == 0
		and pr.stat_value("best_tool") == 1 and pr.stat_value("fest_vu_lan") == 0, "the new counters start at zero")
	var all_fish := false
	for a: Dictionary in SDB.ACHIEVEMENTS:
		if a.id == "all_fish":
			all_fish = a.goal == DB.FISH.size()
	check(all_fish, "the every-fish achievement counts every fish")

	print("[chapters]")
	pr.reset()
	gt.day = 1
	pr.deliver_mail(1)
	check(pr.chapter_open.has(1) and pr.current_chapter() == 1 and "chapter:1" in pr.mailbox, "chapter 1 opens on day 1 with a letter")
	check(pr.next_chapter() == 2, "chapter 2 waits")
	var gold0: int = gs.gold
	pr.stats["harvested"] = 15
	pr.stats["mine_depth"] = 10
	pr.memories["helmet"] = 1
	for f in ["fish_carp", "fish_perch", "fish_catfish"]:
		pr.fish_log[f] = {"count": 1, "best": 10}
	for v in TDB.VILLAGER_ORDER:
		pr.talked[v] = 1
	pr.check_achievements()
	check(not pr.chapter_done.has(1), "not done while a task is left")
	check(pr.task_rewarded.has("harvest_15") and pr.task_rewarded.has("meet_6")
		and pr.task_rewarded.has("fish_3") and pr.task_rewarded.has("memory_1")
		and not pr.task_rewarded.has("bats_4") and gs.count_of("potato_seed") >= 5,
		"each task met gives its own reward")
	var gold_tasks: int = gs.gold
	pr.check_achievements()
	check(gs.gold == gold_tasks, "a task reward is given only once")
	var task_gold := 0
	for t: Dictionary in PDB.CHAPTERS[0].tasks:
		check(t.has("reward") and not t.reward.is_empty(), "task %s has its own reward" % t.id)
		if t.id != "phi_lao":
			task_gold += t.reward.get("gold", 0)
	pr.stats["bats_counted"] = 4
	pr.check_achievements()
	check(pr.chapter_done.has(1) and gs.gold == gold0 + PDB.CHAPTERS[0].reward.gold + task_gold
		and gs.count_of("strawberry_seed") >= 10, "the main tasks met: chapter done, reward handed over")
	check(not pr.task_rewarded.has("phi_lao") and pr.side_tasks_left().size() == 2,
		"the windbreak runs alongside: not needed to end the chapter, still on the list")
	pr.projects["phi_lao"] = 5
	pr.check_achievements()
	check(pr.task_rewarded.has("phi_lao") and pr.side_tasks_left().size() == 1, "done later, it still gives its reward")
	gs.add_item("copper_ore", 15)
	pr.give_to("chu_tu")
	pr.check_achievements()
	check(pr.chapter_given.has("cua_mo") and gs.count_of("lo_nung") == 1 and gs.count_of("copper_bar") == 1
		and pr.side_tasks_left().is_empty(), "MQ04: fifteen copper ores to Ông Lực, the first bar and a lò nung")
	gt.day = 10
	pr.deliver_mail(10)
	check(not pr.chapter_open.has(2), "the next chapter waits for its season (Hạ)")
	gt.day = 29
	pr.deliver_mail(29)
	check(pr.current_chapter() == 2 and "chapter:2" in pr.mailbox, "chapter 2 opens on Hạ 1")
	var letter: Dictionary = {}
	while not pr.mailbox.is_empty():
		letter = pr.read_letter()
	check(letter.text.begins_with("Chương 2") and letter.from == PDB.CHAPTERS[1].from, "the chapter letter tells its story")
	check(pr.stat_value("fest_vu_lan") == 0, "Vu Lan not attended yet")
	pr.festival_prizes["vu_lan:1"] = true
	check(pr.stat_value("fest_vu_lan") == 1, "attending a festival counts for its task")

	print("[giving by hand]")
	pr.chapter_open = {1: 1, 2: 29, 3: 57, 4: 85}
	pr.chapter_done = {1: 1, 2: 30, 3: 60}
	gt.day = 90
	check(pr.current_chapter() == 4 and pr.pending_gives().is_empty(), "chapter 4's iron is not asked for at the đình")
	gs.add_item("iron_bar", 7)
	check(pr.give_to("chu_tu").is_empty() and gs.count_of("iron_bar") == 7, "not enough: nothing is handed over")
	gs.add_item("iron_bar", 3)
	check(pr.give_to("ong_ba").is_empty(), "only to the one who asked")
	var given: Array = pr.give_to("chu_tu")
	check(given.size() == 1 and pr.chapter_given.has("give_iron") and gs.count_of("iron_bar") == 0, "ten iron bars to Ông Lực")
	pr.chapter_open[7] = 169
	pr.chapter_done.merge({4: 112, 5: 140, 6: 168})
	gt.day = 170
	check(pr.current_chapter() == 7 and PDB.main_tasks(7).size() == 5, "chapter 7: the storm, the pier, the whale calf, mother, the iron box")

	print("[save and old saves]")
	var saved: Dictionary = pr.save_state()
	pr.reset()
	pr.load_state(saved)
	check(pr.current_chapter() == 7 and pr.chapter_given.has("give_iron") and pr.chapter_done.size() == 6, "chapters are saved")
	check(pr.task_rewarded.has("give_iron"), "task rewards given are saved")
	var old: Dictionary = saved.duplicate(true)
	for k in ["chapter_open", "chapter_done", "chapter_given", "gift_week"]:
		old.erase(k)
	old.stats = {"harvested": 40, "mine_depth": 30, "earned": 5000, "bats_counted": 4}
	old.memories = {"helmet": 20}
	old.fish_log = {"fish_carp": {"count": 2, "best": 20}, "fish_perch": {"count": 1, "best": 15}, "fish_catfish": {"count": 1, "best": 30}}
	old.talked = {}
	for v in TDB.VILLAGER_ORDER:
		old.talked[v] = 3
	old.bundle_given = {"produce": [0, 1]}
	old.mail_seen = {}
	old.mailbox = []
	pr.load_state(old)
	check(pr.chapter_open.is_empty(), "a save from before the story has no chapters")
	gt.day = 40 # Hạ 12, year 1
	pr.deliver_mail(40)
	check(pr.chapter_done.has(1) and pr.current_chapter() == 2, "an old save in summer: chapter 1 done at once, chapter 2 opens")

	print("[gifts a week]")
	pr.reset()
	gt.day = 8 # a Monday-like first day of week 2, no birthday
	check(TDB.birthday_of(8) != "ong_nam", "no birthday for Ông Năm that day")
	check(pr.give_gift("ong_nam", "wood") != "", "first gift of the week")
	gt.day = 9
	check(pr.give_gift("ong_nam", "wood") != "", "second gift of the week")
	gt.day = 10
	check(pr.give_gift("ong_nam", "wood") == "week", "a third gift in one week is refused")
	gt.day = 15
	check(pr.give_gift("ong_nam", "wood") not in ["", "week"], "a new week allows gifts again")
	var bday := -1
	for d in range(1, 113):
		if TDB.birthday_of(d) == "ba_sau":
			bday = d
	var wk: int = (bday - 1) / 7 * 7 + 1
	for d in range(wk, wk + 2):
		if d != bday:
			gt.day = d
			pr.give_gift("ba_sau", "wood")
	gt.day = bday
	check(pr.give_gift("ba_sau", "wood") not in ["", "week"], "a birthday gift is allowed beyond the week's two")

	print("[late hearts]")
	pr.reset()
	gt.day = 50 # year 1
	pr.friendship["co_hanh"] = 7 * TDB.POINTS_PER_HEART
	for lv in [3, 6]:
		pr.heart_events["co_hanh:%d" % lv] = true
	pr.add_friendship("co_hanh", 2000)
	check(pr.hearts("co_hanh") == TDB.GATE_HEARTS, "friendship stops at 8 hearts before the 8-heart scene")
	check(pr.next_heart_event().is_empty(), "no 8-heart scene in year 1")
	gt.day = year + 1
	check(pr.next_heart_event() == ["co_hanh", 8], "the 8-heart scene comes in year 2")
	main.play_heart_event()
	var hud = main.get_node("HUD")
	var lines := 0
	for i in 20:
		if hud._modal == hud._dialogue:
			lines += 1
			hud._close_modal()
		await process_frame
	check(lines == TDB.HEART_EVENTS_LATE.co_hanh[8].size() and pr.heart_events.has("co_hanh:8"), "the 8-heart scene plays")
	pr.add_friendship("co_hanh", 2000)
	check(pr.hearts("co_hanh") == 10, "after it, friendship climbs to 10 hearts")
	pr.heart_events["co_hanh:9"] = true
	check(pr.next_heart_event() == ["co_hanh", 10], "10 hearts: the last scene")
	var every := true
	for v in TDB.VILLAGER_ORDER + TDB.NEWCOMERS: # Long Hải's townsfolk have none: they stop at GATE_HEARTS
		every = every and not TDB.heart_event(v, 8).is_empty() and not TDB.heart_event(v, 10).is_empty()
	check(every, "everyone has an 8- and a 10-heart scene")
	var old_top: Dictionary = {"friendship": {"be_na": 2400}}
	pr.friendship = old_top.friendship.duplicate()
	pr.add_friendship("be_na", 20)
	check(pr.friendship.be_na == 2400, "an old save past 8 hearts keeps its points")

	print("[quest page]")
	pr.reset()
	gt.day = 1
	pr.deliver_mail(1)
	var menu = hud._menu
	check(menu != null and menu.pages.has("quests"), "the game menu has a Nhiệm vụ tab")
	if menu != null:
		menu.open("quests")
		await process_frame
		check(menu.pages.quests._story.get_child_count() > 4, "it lists the chapter's tasks")
		menu.hide()

	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)
