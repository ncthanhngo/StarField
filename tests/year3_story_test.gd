extends SceneTree
## Headless test of year 3 of Làng Vĩnh Hy and the endings (story act 3, chapters 9-12, MQ34-MQ41):
## Lăng Ông, the Biển Vàng meeting and its three choices, the young coral, the Cầu Ngư offering
## and Ông Về, mother's second visit, the village council with the Điểm Làng and the three
## endings, the last year-end dinner, the old man at the landing, and saving it all.
## Run: $GODOT --headless --path . --script res://tests/year3_story_test.gd  (exit code = failures)

var fails := 0
var answers: Array = []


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
	var PJ = load("res://scripts/data/project_db.gd")
	var STORY = load("res://scripts/data/story_db.gd")
	var TDB = load("res://scripts/data/town_db.gd")
	var DB = load("res://scripts/data/item_db.gd")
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
	var who: Dictionary = farm.town.villagers.duplicate()
	for r in farm.newcomers.residents: # those living apart (Hải at the landing, Ông Từ Kha ...)
		who[r.id] = r.villager
	pr.reset()
	gs.slots.fill(null)

	print("[pacing]")
	var mqs := {}
	for n in range(9, 13):
		for t: Dictionary in PDB.chapter(n).tasks:
			if t.has("mq"):
				mqs[t.mq] = true
	var all_mq := true
	for i in range(34, 42):
		all_mq = all_mq and mqs.has("MQ%02d" % i)
	check(all_mq and PDB.count() == 12, "twelve chapters; 9-12 carry MQ34-MQ41")
	var days: Array = PDB.earliest_days()
	check(days[11][1] >= STORY.TAT_NIEN_3_DAY and PDB.FINALE_DAY == STORY.TAT_NIEN_3_DAY, "the story ends on Đông 28 of year 3")
	check(PJ.PROJECTS.size() == PJ.TOTAL, "seven shared works in all")
	var per_day: float = (20 - gt.DAY_START_HOUR) * 60.0 / gt.MINUTES_PER_TICK * gt.REAL_SECONDS_PER_TICK
	var hours: float = per_day * STORY.TAT_NIEN_3_DAY / 3600.0
	print("       three years to bed at 20:00: %.1f real hours" % hours)
	check(hours >= 48.0 and hours <= 58.0, "the whole story takes 48-58 real hours (plan phase 9): %.1f" % hours)

	print("[Lăng Ông, shared work 7 (MQ34)]")
	_at(gt, 229, 10)
	gs.add_item("go_lim", 50)
	for id in ["hoang_ngoc", "ngoc_thach", "lam_ngoc", "luc_bao"]:
		gs.add_item(id, 1)
	for id in ["fish_mu", "fish_bop", "fish_chinh_bong", "fish_duc"]:
		gs.add_item(id, 1)
	gs.gold = 20000
	pr.friendship["su_tinh"] = 4 * HEART
	farm.services.give_to_project("lang_ong")
	check(pr.projects.has("lang_ong") and gs.count_of("fish_duc") == 1 and gs.count_of("go_lim") == 0 and gs.gold == 0,
		"gỗ lim, four gems, three of the rarest fish (an ordinary one is kept), 20.000G")

	print("[Biển Vàng (MQ35)]")
	_at(gt, STORY.PROPOSAL_DAY - 1, 10)
	check(not pr.hear_view("hai"), "no views before the proposal")
	_at(gt, STORY.PROPOSAL_DAY, 10)
	pr.stats["pump"] = 1 # year 2's miners' talk is behind us
	for v in ["anh_bay", "hai", "hai", "chu_tu"]:
		farm.social.interact(who[v])
	check(pr.story.views.size() == 3 and said[0].contains("3/3"), "three views heard, each once")
	_at(gt, STORY.MEETING_DAY, 10)
	asked.clear()
	answers = ["B"]
	scenes.clear()
	farm.go_to("ferry")
	farm.go_to("town")
	check(asked.size() == 1 and asked[0][1][1][0] == "", "B needs Đạt at six hearts and the coop mine")
	check(pr.story.bien_vang == "B" and scenes.size() == 2, "a locked choice is no choice")
	pr.story.bien_vang = ""
	pr.stats["option_coop_mine"] = 1
	pr.friendship["anh_bay"] = 6 * HEART
	answers = ["B"]
	farm.go_to("ferry")
	farm.go_to("town")
	check(pr.story.bien_vang == "B" and pr.stat_value("bien_vang") >= 1, "with them: cooperation on conditions (B)")
	pr.story.bien_vang = ""
	var gold0: int = gs.gold
	var hai0: int = pr.friendship.get("hai", 0)
	answers = ["C"]
	farm.go_to("ferry")
	farm.go_to("town")
	check(pr.story.bien_vang == "C" and gs.gold == gold0 + STORY.CHOICE_C_GOLD
		and pr.friendship.get("hai", 0) == maxi(hai0 + STORY.CHOICE_C_HAI, 0), "C: the money, and Hải's two hearts")
	pr.story.bien_vang = ""
	pr.deliver_mail(STORY.MEETING_DAY + 1)
	check(pr.story.bien_vang == "A", "missed: the village says no (A)")

	print("[the young coral (MQ36)]")
	_at(gt, STORY.CORAL_DAY, 10)
	pr.projects["ran"] = 141
	pr.story.reef = 2
	farm.social.interact(who["hai"])
	check(pr.stat_value("coral_seen") == 0, "the reef must be at level 3")
	pr.story.reef = 3
	scenes.clear()
	farm.social.interact(who["hai"])
	check(pr.stat_value("coral_seen") == 1 and scenes[0] == STORY.CORAL, "diving with Hải: the young coral")

	print("[Lễ Cầu Ngư: the offering and Ông Về (MQ37, MQ38)]")
	_at(gt, STORY.PREP_DAY, 10)
	gs.slots.fill(null)
	gs.add_item("tomato", 5, 1)
	gs.add_item("fish_duc", 1)
	check(farm.story3.offering_open() and pr.give_offering().contains("chất lượng vàng"), "silver produce is not enough")
	gs.add_item("tomato", 5, 2)
	check(pr.give_offering().contains("cá quý"), "an ordinary fish is not enough")
	gs.add_item("fish_be", 1)
	check(pr.give_offering() == "" and gs.count_of("tomato", 2) == 0 and gs.count_of("fish_be") == 0 and gs.count_of("tomato", 1) == 5,
		"five gold tomatoes and a cá bè: the offering is ready")
	_at(gt, 268, 9)
	pr.stats["whale_saved"] = 0
	gs.add_item("fish_duc", 1)
	scenes.clear()
	farm.services.offer_fish()
	check(pr.stat_value("ong_ve") == 0 and scenes[0][-1][1] == STORY.ONG_VE_LATER, "the calf never went home: \"next year\"")
	pr.stats["whale_saved"] = 1
	pr.stats["cau_ngu_offered"] = 0
	gs.add_item("fish_duc", 1)
	scenes.clear()
	farm.services.offer_fish()
	check(pr.stat_value("ong_ve") == 1 and scenes[0].slice(1) == STORY.ONG_VE, "the sea is alive: Ông về")

	print("[mother, year 3 (MQ39)]")
	_at(gt, STORY.MOM_Y3_DAY, 18)
	pr.friendship["chu_tu"] = STORY.STAY_HEARTS * HEART
	scenes.clear()
	farm.go_to("ferry")
	farm.go_to("town")
	check(pr.stat_value("mom_y3") == 1 and pr.stat_value("mother_moves_back") == 1 and scenes[0][-1] == STORY.MOM_STAYS[0],
		"Ông Lực at ten hearts: mother stays")

	print("[the Điểm Làng]")
	check(pr.ending_for(75)[1] == "ben_re" and pr.ending_for(74)[1] == "dam_choi" and pr.ending_for(45)[1] == "dam_choi"
		and pr.ending_for(44)[1] == "gieo_hat" and pr.ending_for(0)[1] == "gieo_hat", "three endings by score: 75, 45")
	pr.reset()
	check(pr.village_score()[-1][1] == STORY.CHOICE_POINTS.A, "a new game scores only the default choice")
	for id in PJ.PROJECTS:
		pr.projects[id] = 1
	pr.stats["ong_ve"] = 1
	pr.stats["boat_launched"] = 1
	for v in STORY.COUNCIL_WORDS:
		pr.friendship[v] = 6 * HEART
	pr.award = 4
	pr.story.bien_vang = "B"
	for m in ["helmet", "bat_cave_call", "notebook_1", "photo", "notebook_2", "letter", "mine_map"]:
		pr.memories[m] = 1
	check(pr.village_score()[-1][1] == 100, "everything done: 100 points (%d)" % pr.village_score()[-1][1])

	print("[the council (MQ40)]")
	_at(gt, STORY.COUNCIL_DAY - 1, 10)
	check(not pr.council_due(), "not before Đông 20 of year 3")
	_at(gt, STORY.COUNCIL_DAY, 10)
	scenes.clear()
	farm.go_to("ferry")
	farm.go_to("town")
	check(pr.stat_value("council") == 1 and pr.story.ending == "ben_re", "Bén rễ")
	var spoke: Array = scenes[0].filter(func(l: Array) -> bool: return STORY.COUNCIL_WORDS.has(l[0]) and l[1] == STORY.COUNCIL_WORDS[l[0]])
	check(spoke.size() == 12 and scenes[0][-2][1].contains("100"), "twelve villagers speak; the score is read")
	check(not pr.council_due(), "once")
	pr.story.ending = "gieo_hat"
	_at(gt, STORY.COUNCIL_DAY + 336, 10)
	check(pr.council_due(), "a \"gieo hạt\" ending meets again the next Đông 20")
	pr.story.ending = ""
	pr.story.council_year = 0
	pr.stats.erase("council")
	for v in STORY.COUNCIL_WORDS:
		pr.friendship[v] = 0
	pr.projects.clear()
	pr.deliver_mail(STORY.COUNCIL_DAY + 1)
	check(pr.stat_value("council") == 1 and pr.story.ending == "gieo_hat", "missed: Bà Thào writes the result")

	print("[the last year-end dinner (MQ41)]")
	_at(gt, STORY.TAT_NIEN_3_DAY, 21)
	pr.stats["mother_moves_back"] = 1
	var hud = main.hud
	var heard := []
	var done := [false]
	var run := func() -> void:
		await main._tat_nien()
		done[0] = true
	run.call()
	for i in 20:
		await frames(1)
		if done[0]:
			break
		hud.dialogue_closed.emit()
	check(done[0] and pr.stat_value("tat_nien_3") == 1 and pr.unlocked.has("finale"), "the last dinner: the story closes (achievement)")

	print("[after the story]")
	_at(gt, 340, 7)
	for f: Dictionary in DB.FISH:
		pr.fish_log[f.id] = {"count": 1, "best": 10}
	scenes.clear()
	farm.go_to("ferry")
	check(pr.stat_value("old_man") == 1 and scenes[0] == STORY.OLD_MAN, "every fish caught, a foggy morning: the old man at the landing")
	farm.go_to("town")

	print("[saving]")
	pr.story.views = ["hai"]
	pr.story.bien_vang = "B"
	var saved: Dictionary = pr.save_state()
	pr.reset()
	pr.load_state(saved.duplicate(true))
	check(pr.story.bien_vang == "B" and pr.story.ending == "gieo_hat" and pr.story.views == ["hai"], "the choice, the views, the ending are saved")

	print("RESULT: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(fails)
