extends SceneTree
## Headless test of the Làng Vĩnh Hy story systems: the family memories (MemoryDB, story TR1):
## keepsakes in the mine chests, showing them to the one who knows them, memories that need
## no one, never selling them, saving. Layout zones and the coast are in gameplay_test.
## Run: $GODOT --headless --path . --script res://tests/lang_ganh_test.gd  (exit code = failures)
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
	gs.slots.resize(36)
	var pr = root.get_node("Progress")
	var MDB = load("res://scripts/data/memory_db.gd")
	var DB = load("res://scripts/data/item_db.gd")
	var TDB = load("res://scripts/data/town_db.gd")

	print("[memory data]")
	check(MDB.count() == 7, "seven family memories")
	for m in MDB.MEMORIES:
		check(m.item == "" or (DB.ITEMS.has(m.item) and DB.ITEMS[m.item].type == DB.TYPE_KEEPSAKE
			and DB.ITEMS[m.item].sell == 0), m.id + ": its keepsake is a keepsake, worth nothing at the bin")
		check(m.show_to == "" or TDB.VILLAGERS.has(m.show_to), m.id + ": shown to a villager who exists")
		check(m.line != "" and m.title != "", m.id + ": has its words")
	check(MDB.mine_keepsake(10) == "mu_tho_mo" and MDB.mine_keepsake(40) == "so_tay_1"
		and MDB.mine_keepsake(80) == "so_tay_2", "the helmet and both notebooks wait in mine chests 10, 40, 80")

	print("[the helmet]")
	pr.reset()
	farm.go_to("cave")
	await frames(2)
	farm.mine.go_to_level(10)
	await frames(2)
	farm.mine.open_chest()
	check(gs.count_of("mu_tho_mo") == 1 and gs.count_of("dao_gam_dong") >= 1 and pr.memories.is_empty(),
		"floor 10's chest holds the helmet under its gift; nobody has said whose")
	farm.mine.open_chest()
	check(gs.count_of("mu_tho_mo") == 1, "only one helmet")
	check(pr.show_keepsake("be_na") == "", "Bé Na does not know it")
	var heard := [""]
	var on_line := func(_who: String, text: String) -> void: heard[0] = text
	farm.dialogue_requested.connect(on_line)
	gs.selected = gs.slots.find(gs.slots.filter(func(sl): return sl != null and sl.id == "mu_tho_mo")[0])
	farm.social.interact(farm.town.villagers.be_na)
	check(heard[0].contains("lắc đầu") and gs.count_of("mu_tho_mo") == 1, "shown to Bé Na: she shakes her head, the helmet stays")
	farm.dialogue_requested.disconnect(on_line)
	var line: String = pr.show_keepsake("chu_tu")
	check(line.contains("ông Bảy") and pr.memories.has("helmet") and pr.stat_value("memories") == 1,
		"Ông Lực knows it: memory 1/7")
	check(pr.show_keepsake("chu_tu") == "", "told once")
	gs.add_item("anh_cu", 1)
	pr.found_keepsake("anh_cu")
	check(pr.memories.has("photo"), "the photo needs nobody to explain it")
	var saved: Dictionary = pr.save_state()
	pr.reset()
	pr.load_state(saved)
	check(pr.memories.has("helmet") and pr.memories.has("photo"), "memories are saved")

	print("[the bat cave]")
	var gt = root.get_node("GameTime")
	farm.go_to("farm")
	await frames(2)
	check(farm.map.doors.has("bat_cave") and farm.map.return_spots.has("bat_cave"), "the bat cave has a door in the headland")
	var said := [""]
	var on_say := func(_who: String, text: String) -> void: said[0] = text
	farm.dialogue_requested.connect(on_say)
	gt.day = 3
	farm._open_door("bat_cave")
	check(farm.zone == "farm" and said[0].contains("hang ma"), "before Xuân 8 it is left alone: Bé Na calls it the ghost cave")
	gt.day = 8
	farm.go_to("bat_cave")
	await frames(2)
	check(farm.zone == "bat_cave" and said[0].contains("Hang ma"), "on Xuân 8 Bé Na comes in along")
	farm.count_bats()
	check(pr.stat_value("bats_counted") == 4 and said[0].contains("4 con dơi"), "the lamp shows 4 bats: what is left of the colony")
	farm.dialogue_requested.disconnect(on_say)
	farm.go_to("farm")
	await frames(2)
	check(farm.zone == "farm", "and out again")

	print("[mother's calls]")
	var CDB = load("res://scripts/data/call_db.gd")
	pr.reset()
	gt.day = 1
	check(pr.take_call(18.0).is_empty(), "no call before 20:00")
	var c1: Dictionary = pr.take_call(21.0)
	check(c1.get("id", "") == "first_night" and c1.text.contains("Làng Vĩnh Hy"), "the first night, mother calls: why there?")
	check(pr.take_call(22.0).is_empty(), "once")
	gt.day = 40
	check(pr.take_call(19.0).is_empty(), "to bed early: the call waits")
	gt.day = 41
	var c2: Dictionary = pr.take_call(20.5)
	check(c2.get("id", "") == "bat_cave" and pr.memories.has("bat_cave_call"), "the next evening she asks about the bat cave: a memory")
	check(pr.take_call(21.0).is_empty(), "the photo call needs the photo first")
	pr.memories["photo"] = 70
	gt.day = 70
	check(pr.take_call(21.0).get("id", "") == "the_photo", "after the photo, she says who ông Bảy was")
	var saved2: Dictionary = pr.save_state()
	pr.reset()
	pr.load_state(saved2)
	check(pr.calls_heard.size() == 3, "calls heard are saved")

	print("[spring festivals]")
	var hud = main.get_node("HUD")
	var town = farm.town
	var games = farm.games
	var SDB = load("res://scripts/data/shop_db.gd")
	pr.reset()
	while hud._modal != null:
		hud._close_modal()
		await process_frame
	var hold_tool := func() -> void:
		for i in gs.slots.size():
			if gs.slots[i] != null and gs.slots[i].id == "hoe":
				gs.select(i)
				return
		gs.slots[0] = {"id": "hoe", "count": 1}
		gs.select(0)
	hold_tool.call()
	farm.go_to("town")
	await frames(2)
	for f in [["ra_khoi", 6, "nets"], ["ram_thang_gieng", 15, "hoa_dang"], ["hoi_dieu", 24, "kite"]]:
		check(TDB.festival(f[1]).get("id", "") == f[0] and TDB.festival(f[1]).game == f[2] and TDB.festival_day(f[0]) == f[1],
			"%s on Xuân %d (%s)" % f)
	check(TDB.festival(28 * 4 + 15).get("id", "") == "ram_thang_gieng", "and again every year")
	gt.day = 5
	check(not SDB.stock_for("fish", "spring").has("moi_ra_khoi"), "no Ra Khơi bait before the festival")
	gt.day = 6
	gt.total_minutes = 8 * 60
	town.refresh(gt.day, 8.0)
	check(SDB.stock_for("fish", "spring").has("moi_ra_khoi"), "the fish shop sells it from Ra Khơi on")
	var host = town.villagers.ong_ba
	farm.social.interact(host)
	check(gs.count_of("ca_kho") >= 2 and hud._modal == hud._choice, "Ra Khơi: the host's gift and the net game")
	hud._choice.chosen.emit("start")
	await process_frame
	farm.player.global_position = town.spot(Vector2i(24, 9))
	games._process(0.7)
	check(games.game == "nets" and not games._targets.is_empty() and games._targets.all(func(t: Dictionary) -> bool:
			return town.SQUARE.has_point(Vector2i(((t.node.position - town.position) / 16.0).floor()))),
		"fish flop out on the square")
	var bonus0: float = pr.rare_fish_bonus()
	for i in 12:
		games._add_target(games._target_tex(), 5.0)
		games.collect(games._targets[0])
	games.finish()
	check(games.game == "" and gs.count_of("moi_ra_khoi") == 10, "12 fish: ten Ra Khơi shrimp baits")
	check(is_equal_approx(pr.rare_fish_bonus(), bonus0 + pr.BAIT_LUCK), "the bait in the bag pulls rarer fish")
	hud._close_modal()

	gt.day = 15
	gt.total_minutes = 18 * 60
	town.refresh(gt.day, 18.0)
	var scenes: Array = []
	var on_scene := func(lines: Array) -> void: scenes.append(lines)
	farm.scene_requested.connect(on_scene)
	pr.talked.erase("ong_ba")
	hold_tool.call()
	farm.social.interact(host)
	check(gs.count_of("hoa_dang") == 5, "Rằm Tháng Giêng: five lotus lanterns")
	check(scenes.size() == 1 and scenes[0].size() == 1 + TDB.legend(1).size() and scenes[0][1] == TDB.legend(1)[0],
		"then Ông Từ Kha tells the first part of the Cá Ông legend")
	check(scenes[0].any(func(l: Array) -> bool: return l[1].contains("bão")), "the storm and the rescue")
	check(pr.stat_value("legend_parts") == 1, "a legend part heard is counted")
	pr.talked.erase("ong_ba")
	farm.social.interact(host)
	check(scenes.size() == 1, "once a year")
	hud._close_modal()
	check(TDB.legend(2) != TDB.legend(1) and TDB.legend(3).any(func(l: Array) -> bool: return l[1].contains("không phải thần")),
		"year two and three tell the rest; the last part: Ông is no god")
	farm.scene_requested.disconnect(on_scene)
	while hud._modal != null:
		hud._close_modal()
		await process_frame

	gt.day = 24
	gt.total_minutes = 10 * 60
	town.refresh(gt.day, 10.0)
	pr.talked.erase("ong_ba")
	hold_tool.call()
	farm.social.interact(host)
	check(hud._modal == hud._choice, "Hội Diều: the kite contest")
	hud._choice.chosen.emit("start")
	await process_frame
	check(games.game == "kite" and games._kite != null, "a kite goes up over the player")
	farm.player.global_position = town.spot(Vector2i(24, 9))
	for i in 10:
		games._add_target(games._target_tex(), 5.0)
		games.collect(games._targets[0])
	games._process(0.1)
	check(games._kite.global_position.y < farm.player.global_position.y - 40.0 - 9 * games.KITE_RISE, "each gust lifts it higher")
	games.finish()
	check(games._kite == null and gs.count_of("dieu_giay") == 1, "ten gusts: the paper kite prize")
	check(load("res://scripts/data/craft_db.gd").PLACEABLE.has("dieu_giay"), "the kite can be set out as a decoration")
	hud._close_modal()
	farm.go_to("farm")
	await frames(2)

	print("[gió cát and the phi lao windbreak]")
	var PDB = load("res://scripts/data/project_db.gd")
	var wb = farm.windbreak
	pr.reset()
	check(PDB.sand_wind(4, false) and not PDB.sand_wind(5, false) and PDB.sand_wind(28 + 11, false),
		"gió cát blows on Xuân 4 and on its days through Hạ")
	check(not PDB.sand_wind(56 + 4, false) and not PDB.sand_wind(4, true), "not in Thu, and never once the windbreak stands")
	check(wb.row.size() > 20 and wb.field.size() == PDB.NEW_FIELD and wb.sign_post != null, "a row along the top of the beach, 40 sand cells below it, a signpost")
	check(wb.row.all(func(c: Vector2i) -> bool: return farm.map.sand.has(c) and not farm.map.sand.has(c + Vector2i.UP)), "the row is the top of the sand")
	check(wb.field.all(func(c: Vector2i) -> bool: return not farm.is_farmland(c)), "the sand is no farmland yet")
	check(wb._trees.all(func(t: Node2D) -> bool: return not t.visible), "no trees before the work is done")
	var plot := Vector2i(-1, -1)
	for c in farm.map.tillable:
		if farm.can_till(c):
			plot = c
			break
	farm.till(plot)
	farm.plots[plot].crop = "turnip"
	farm.plots[plot].watered = true
	gt.day = 4
	farm.advance_day()
	check(farm.plots[plot].growth == 0, "on a gió cát night the open-field crops do not grow")
	gt.day = 5
	farm.plots[plot].watered = true
	farm.advance_day()
	check(farm.plots[plot].growth == 1, "the next night they grow again (nothing dies of it)")
	var letter: Dictionary = load("res://scripts/data/mail_db.gd").LETTERS.phi_lao_seeds
	check(letter.day == 10 and letter.from == "chu_tu" and letter.items.phi_lao_seed == 30, "Xuân 10: Ông Lực sends 30 phi lao seeds")
	check(DB.CROPS.phi_lao.produce == "cay_phi_lao" and DB.get_item("phi_lao_seed").crop == "phi_lao", "sown and watered, each grows into a seedling")
	check(not SDB.stock_for("general", "spring").has("phi_lao_seed"), "no spare seeds before the work opens")
	gt.day = 9
	check(pr.project_block("phi_lao") != "", "the work opens on Xuân 10")
	gt.day = 10
	check(SDB.stock_for("general", "spring").has("phi_lao_seed"), "then Cô Mai keeps spare seeds")
	check(pr.project_block("phi_lao").contains("tim"), "it needs Ông Lực at 2 hearts")
	pr.friendship["chu_tu"] = TDB.POINTS_PER_HEART * 2
	check(pr.project_block("phi_lao").contains("phi lao"), "and 30 seedlings")
	gs.add_item("cay_phi_lao", 30)
	gs.gold = 2500
	check(pr.project_block("phi_lao") == "", "with them and 2.000G it can be done")
	var scenes2: Array = []
	var on_scene2 := func(lines: Array) -> void: scenes2.append(lines)
	farm.scene_requested.connect(on_scene2)
	check(wb.plant() == "" and pr.projects.has("phi_lao") and gs.count_of("cay_phi_lao") == 0 and gs.gold == 500,
		"planting takes the seedlings and the gold")
	farm.scene_requested.disconnect(on_scene2)
	check(scenes2.size() == 1 and scenes2[0] == PDB.PHI_LAO_SCENE, "the village plants the row together")
	check(wb._trees.all(func(t: Node2D) -> bool: return t.visible), "the young phi lao stand on the beach")
	check(wb.field.all(func(c: Vector2i) -> bool: return farm.is_farmland(c)), "and the sand below them is farmland")
	check(pr.stat_value("projects_done") == 1 and not pr.sand_wind_today(), "the wind is stopped")
	gt.day = 11
	check(not pr.sand_wind_today() and not SDB.stock_for("general", "spring").has("phi_lao_seed"), "even on its days; no more seeds sold")
	var SG = load("res://scripts/save_game.gd")
	var snap: Dictionary = SG.capture(farm)
	pr.reset()
	wb.refresh()
	check(wb._trees.all(func(t: Node2D) -> bool: return not t.visible) and not farm.is_farmland(wb.field[0]),
		"a game without it shows neither the trees nor the new field")
	SG.apply(farm, snap)
	check(pr.projects.has("phi_lao") and wb._trees.all(func(t: Node2D) -> bool: return t.visible) and farm.is_farmland(wb.field[0]),
		"loading a save brings the windbreak and its field back at once")

	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)
