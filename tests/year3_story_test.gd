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
	var quyen = null
	for r in farm.newcomers.residents:
		if r.id == "ong_quyen":
			quyen = r
	farm.newcomers.refresh(10.0)
	check(quyen != null and quyen.villager.present and pr.friends_here().has("ong_quyen")
		and farm.newcomers.extras.all(func(r) -> bool: return r.villager.present), "B: Ông Quyền stays at the mine, a miner and visitors with him")
	said[0] = ""
	farm.go_to("thac")
	farm.newcomers._extra_word(farm.newcomers.extras[1].villager)
	check(said[0] in TDB.VILLAGERS.khach_du_lich.lines[0] and not pr.friendship.has("khach_du_lich"), "a visitor has a word, no friendship")
	farm.go_to("town")
	pr.story.bien_vang = ""
	var gold0: int = gs.gold
	var hai0: int = pr.friendship.get("hai", 0)
	answers = ["C"]
	farm.go_to("ferry")
	farm.go_to("town")
	check(pr.story.bien_vang == "C" and gs.gold == gold0 + STORY.CHOICE_C_GOLD
		and pr.friendship.get("hai", 0) == maxi(hai0 + STORY.CHOICE_C_HAI, 0), "C: the money, and Hải's two hearts")
	var nam: Vector2i = Vector2i(farm.zones["bai_nam"].position / 16)
	var lost: Vector2i = nam + Vector2i(48, 24)
	var MDB = load("res://scripts/data/mine_db.gd")
	pr.stats["mine_depth"] = 20
	check(not farm.is_fishable(lost) and farm.is_fishable(nam + Vector2i(30, 24)) and farm.story3._site.visible,
		"C: the dredger fences east Bãi Nam; its sea is fished no more")
	check(MDB.lift_reach() == 40 and farm.mine.lift_sprite.texture == farm.mine.INDUSTRIAL_LIFT_TEX,
		"C: the industrial lift goes twenty floors further")
	farm.newcomers.refresh(10.0)
	check(not pr.friends_here().has("ong_quyen") and not farm.newcomers.extras[0].villager.present, "C: Ông Quyền does not stay")
	pr.story.bien_vang = ""
	farm.refresh_story_world()
	check(farm.is_fishable(lost) and not farm.story3._site.visible and MDB.lift_reach() == 20, "no C: Bãi Nam whole again")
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

	print("[MQ37: the bả trạo, the lanterns, the friends beside you]")
	var BT = load("res://scripts/ba_trao.gd")
	var song = BT.new(0)
	var times: Array = BT.beat_times(0)
	for i in BT.BEATS:
		if i < BT.PASS:
			song.press(times[i] + 0.05)
		else:
			song.update(times[i] + BT.WINDOW + 0.01)
	check(song.round_over() and song.passed() and song.hits == BT.PASS, "a round: six strokes on the beat pass it")
	var song2 = BT.new(1)
	check(not song2.press(0.2) and song2.hits == 0 and song2.judged == 0, "a press far from the stroke counts for nothing")
	song2.update(song2.round_length())
	check(song2.round_over() and not song2.passed() and song2.next_round() and song2.round_index == 1, "missed: the same round again")
	answers.append("sing")
	asked.clear()
	var na_rounds: Array = []
	farm.ba_trao_requested.connect(func(r: int) -> void: na_rounds.append(r))
	farm.social.interact(who["be_na"])
	check(asked.size() == 1 and na_rounds == [0], "Bé Na asks to practise: the song starts at round 1")
	farm.story3.ba_trao_done(2)
	farm.story3.ba_trao_done(1)
	check(pr.stat_value("ba_trao") == 2, "rounds passed stay passed")
	farm.story3.ba_trao_done(3)
	check(pr.stat_value("ba_trao") == 3 and said[0] == STORY.BA_TRAO_READY, "three rounds: the children are ready")
	farm.go_to("ferry")
	gs.add_item("den_long", 12)
	farm.story3.hang_lanterns()
	check(pr.stat_value("lanterns_hung") == 12 and farm.ferry.lanterns[11].visible and not farm.ferry.lanterns[12].visible,
		"twelve lanterns hung along the landing")
	gs.add_item("den_long", 12)
	farm.story3.hang_lanterns()
	check(pr.stat_value("lanterns_hung") == STORY.LANTERNS and gs.count_of("den_long") == 4, "twenty in all, the rest kept")
	farm.go_to("town")
	for id in ["chu_tu", "ba_sau", "be_na", "ong_ba"]:
		pr.friendship[id] = 6 * HEART
	pr.friendship["chu_tu"] = 9 * HEART
	pr.friendship["co_hanh"] = 2 * HEART
	var choices: Array = farm.story3.guest_choices()
	check(choices[0] == "chu_tu" and not choices.has("co_hanh"), "the closest friend first; under four hearts not asked")
	for id in ["chu_tu", "be_na", "ba_sau"]:
		farm.story3.invite(id)
	farm.story3.invite("ong_ba")
	check(pr.stat_value("cau_ngu_guests") == STORY.GUESTS and not farm.story3.guests_open(), "three friends asked, no more")
	var mq37_met := 0
	for t: Dictionary in PDB.chapter(10).tasks:
		if t.id in ["ba_trao", "lanterns", "guests"] and pr.task_done(t):
			mq37_met += 1
	check(mq37_met == 3, "chapter 10's MQ37 tasks are met")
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
	var guest_lines: Array = farm.story3.guest_lines()
	check(pr.stat_value("ong_ve") == 1 and scenes[0].slice(1) == STORY.ONG_VE.slice(0, 2) + guest_lines + STORY.ONG_VE.slice(2)
		and guest_lines.size() == 1 + STORY.GUESTS and guest_lines[1] == ["chu_tu", STORY.GUEST_WORDS.chu_tu],
		"the sea is alive: Ông về, the three friends beside you")
	var MA = load("res://scenes/world/mountain_area.gd")
	pr.projects.erase("lang_ong")
	farm.mountain.refresh()
	var shrine: Sprite2D = farm.mountain._temple_sprite
	check(shrine.texture == MA.TEMPLE_TEX, "before the restoration: the old shrine")
	pr.projects["lang_ong"] = 1
	farm.mountain.refresh()
	check(shrine.texture == MA.RESTORED_TEX and farm.mountain._painting_prop.visible and farm.mountain.painting.collision_layer != 0,
		"restored shrine; Khuê's painting of Ông về in the yard")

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

	print("[EP01: Làng bên]")
	check(not pr.open_projects().has("ran_bai_can"), "before Xuân 10 of year 4, nothing for Bãi Cạn")
	_at(gt, STORY.EP01_DAY, 10)
	scenes.clear()
	farm.go_to("ferry")
	farm.go_to("town")
	check(pr.stat_value("ep01_met") == 1 and scenes[0] == STORY.EP01_MEET and pr.open_projects().has("ghe_bai_can"),
		"the head of Bãi Cạn asks: three works at the đình")
	var works_before: int = pr.stat_value("projects_done")
	for id in PJ.NEIGHBOUR:
		var p: Dictionary = PJ.NEIGHBOUR[id]
		pr.friendship[p.npc] = 8 * HEART
		for item in p.items:
			gs.add_item(item, p.items[item])
		gs.add_gold(p.gold)
		check(pr.finish_project(id) == "", "done: " + p.name)
	check(pr.stat_value("ep01_done") == 1 and pr.stat_value("projects_done") == works_before, "all three, and not among the village's seven")
	var gold_before: int = gs.gold
	scenes.clear()
	farm.go_to("ferry")
	farm.go_to("town")
	check(scenes[0] == STORY.EP01_THANKS and gs.gold == gold_before + STORY.EP01_GOLD, "two villages at one table")

	print("[EP02: the deep reef]")
	pr.story.reef = 5
	var rng_deep := RandomNumberGenerator.new()
	var deep := {}
	for i in 3000:
		deep[DB.roll_fish(rng_deep, 1.0, "surf", "fall", "rain", 20.0, 1.0, 10).id] = true
	var shallow := {}
	for i in 3000:
		shallow[DB.roll_fish(rng_deep, 1.0, "surf", "fall", "rain", 20.0, 1.0, 5).id] = true
	check(deep.has("fish_mu_vang") and deep.has("fish_chinh_bong_sau") and not shallow.has("fish_mu_vang"),
		"the variants bite only on the deep reef")
	check(pr.reef_max() == STORY.REEF_DEEP_MAX, "after the story the reef grows to ten")
	pr.story.ending = ""
	check(pr.reef_max() == STORY.REEF_MAX, "during it, five")
	pr.story.ending = "gieo_hat"

	print("[EP03: the heritage mine]")
	pr.story.bien_vang = "C"
	check(not farm.story3.tours_open(), "no tours without choice B")
	pr.story.bien_vang = "B"
	var anh_bay0: int = pr.friendship.get("anh_bay", 0)
	var tours: int = STORY.TOUR_TALES.size()
	for i in tours:
		_at(gt, STORY.EP01_DAY + 1 + i, 14)
		scenes.clear()
		farm.story3.lead_tour()
		farm.story3.lead_tour() # once a day
		check(scenes.size() == 1 and scenes[0] == STORY.TOUR_TALES[i], "tour %d: a tale of ông Bảy" % (i + 1))
	check(pr.stat_value("tours_led") == tours and pr.stat_value("ep03_done") == 1 and not farm.story3.tours_open()
		and pr.friendship.get("anh_bay", 0) >= anh_bay0, "the heritage mine is the village's")

	print("[saving]")
	pr.story.views = ["hai"]
	pr.story.bien_vang = "B"
	var saved: Dictionary = pr.save_state()
	pr.reset()
	pr.load_state(saved.duplicate(true))
	check(pr.story.bien_vang == "B" and pr.story.ending == "gieo_hat" and pr.story.views == ["hai"], "the choice, the views, the ending are saved")

	print("RESULT: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(fails)
