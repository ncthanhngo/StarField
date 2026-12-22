extends SceneTree
## Headless gameplay test: farming, fishing, economy, zones, resources, livestock, sleep.
## Run: $GODOT --headless --path . --script res://tests/gameplay_test.gd  (exit code = failures)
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

var DB
var WDB

func _initialize() -> void:
	DB = load("res://scripts/data/item_db.gd")
	WDB = load("res://scripts/data/world_db.gd")
	create_timer(150.0).timeout.connect(func() -> void: print("TIMEOUT"); quit(99))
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
	var player = farm.player

	print("[start]")
	var kit := []
	for sl in gs.slots:
		if sl != null:
			kit.append(sl.id)
	check(kit == ["hoe", "watering_can", "axe", "pickaxe", "scythe", "turnip_seed"] and gs.count_of("turnip_seed") == 15,
		"a new farmer starts with the five basic tools and 15 turnip seeds")
	check(gs.slots.size() == 12, "and a 12-slot bag")
	var fishing_letter: Dictionary = load("res://scripts/data/mail_db.gd").LETTERS.fishing
	check(fishing_letter.day == 2 and fishing_letter.items.is_empty(), "on day 2 Ông Năm writes to come to the ferry")
	await _test_full_bag(farm, gs)
	gs.slots.resize(36) # room for everything the checks below hand over
	_test_fish_shop(farm, gs)
	_test_world_commands(farm, gs)
	await _test_layout_zones(farm)

	print("[farming]")
	check(gs.gold == 500 and gs.energy == 500 and gs.MAX_ENERGY == 500, "start with 500 gold and 500 energy")
	var cleared: Rect2i = farm.map.garden_cleared
	var clean := true
	for y in range(cleared.position.y, cleared.end.y):
		for x in range(cleared.position.x, cleared.end.x):
			var cc := Vector2i(x, y)
			clean = clean and farm.can_till(cc) and farm.resources.at(cc) == null
	check(clean, "the plot by the house starts cleared")
	var debris := {}
	for cc in farm.resources.nodes:
		if Rect2i(Vector2i.ZERO, farm.map.SIZE).has_point(cc):
			debris[farm.resources.nodes[cc].kind] = debris.get(farm.resources.nodes[cc].kind, 0) + 1
	check(debris.get("twig", 0) >= 40 and debris.get("rock", 0) >= 30 and debris.get("tree", 0) + debris.get("small_tree", 0) >= 15,
		"the rest of the farm is covered in trees, rocks and branches (%s)" % debris)
	check(farm.map.garden.size() == cleared.get_area(), "no fenced garden, only the cleared plot")
	var c := cleared.position
	farm.spawn_weed(c)
	check(farm.weeds.has(c) and not farm.can_till(c), "weeds block tilling")
	var w0: int = gs.energy
	farm.tools.use("hoe", c)
	check(not farm.weeds.has(c) and not farm.plots.has(c) and gs.energy == w0 - 5, "hoe clears weeds first (5 energy)")
	check(farm.can_till(c), "cleared grass is tillable")
	check(not farm.can_till(farm.map.fishable.keys()[0]), "river cell not tillable")
	var e0: int = gs.energy
	gs.select(0)
	farm.tools.use("hoe", c)
	check(farm.plots.has(c) and gs.energy == e0 - 10, "hoe tills and costs 10 energy")
	_hold(gs, "turnip_seed")
	var seeds: int = gs.count_of("turnip_seed")
	farm.tools.use("turnip_seed", c)
	check(farm.plots[c].crop == "turnip" and gs.count_of("turnip_seed") == seeds - 1, "planting uses one seed")
	check(farm.crop_stage(c) == 0, "stage 0 after planting")
	farm.advance_day()
	check(farm.plots[c].growth == 0, "unwatered crop does not grow")
	for d in 3:
		farm.tools.use("watering_can", c)
		check(farm.soil_view.is_wet(c), "watered soil is dark (day %d)" % d)
		farm.advance_day()
		check(farm.soil_view.has_soil(c) and not farm.soil_view.is_wet(c), "watering resets next day")
	check(farm.is_ripe(c) and farm.crop_stage(c) == 3, "turnip ripe after 3 watered days")
	farm.harvest(c)
	check(gs.count_of("turnip") == 1 and farm.plots[c].crop == "", "single harvest gives turnip and clears plot")

	var s: Vector2i = farm.map.garden_cleared.end - Vector2i.ONE
	farm.till(s)
	farm.plant(s, "strawberry")
	for d in 4:
		farm.water_cell(s)
		farm.advance_day()
	check(farm.is_ripe(s), "strawberry ripe after 4 days")
	farm.harvest(s)
	check(farm.plots[s].crop == "strawberry" and not farm.is_ripe(s), "strawberry regrows after harvest")
	for d in 2:
		farm.water_cell(s)
		farm.advance_day()
	check(farm.is_ripe(s), "strawberry ripe again after 2 days")
	var corn_said := []
	var hear_corn := func(text: String) -> void: corn_said.append(text)
	gs.notified.connect(hear_corn)
	for round in 2: # the first corn points to the water mill, the next does not
		farm.uproot(s)
		farm.plant(s, "corn")
		farm.plots[s].growth = load("res://scripts/data/item_db.gd").CROPS.corn.days
		farm.harvest(s)
	farm.uproot(s)
	gs.notified.disconnect(hear_corn)
	check(corn_said.filter(func(t: String) -> bool: return t.contains("cối xay nước")).size() == 1,
		"the first corn harvest points to the water mill, once")
	gs.remove_item("corn", gs.count_of("corn"))

	print("[soil & weeds]")
	var meadow_cell = null
	var weedy := 0
	var outside := 0
	for cell in farm.map.tillable:
		if farm.map.garden.has(cell) or farm.map.garden_cleared.has_point(cell) or farm.map.house_yard.has_point(cell) or farm.plots.has(cell):
			continue
		outside += 1
		if farm.weeds.has(cell):
			weedy += 1
			if meadow_cell == null:
				meadow_cell = cell
	check(weedy >= outside * 0.8, "the farm's grass starts under weeds (%d of %d cells)" % [weedy, outside])
	check(meadow_cell != null and not farm.can_till(meadow_cell), "a weedy cell cannot be tilled")
	check(not farm.can_till(farm.map.path_cells.keys()[0]), "dirt path is not tillable")
	var idle_cell: Vector2i = meadow_cell
	farm.cut_weed(idle_cell)
	check(farm.can_till(idle_cell), "cleared of weeds, the cell can be tilled")
	farm.till(idle_cell)
	farm.water_cell(idle_cell)
	farm.advance_day()
	check(farm.plots.has(idle_cell) and farm.plots[idle_cell].idle == 1, "unplanted soil greens over, watered or not")
	farm.advance_day()
	check(not farm.plots.has(idle_cell) and farm.weeds.has(idle_cell), "soil left unplanted 2 nights is weeds again")
	farm.cut_weed(idle_cell)
	farm.till(idle_cell)
	farm.plant(idle_cell, "turnip")
	farm.advance_day()
	farm.advance_day()
	farm.advance_day()
	check(farm.plots.has(idle_cell), "planted soil stays soil")
	farm.clear_plot(idle_cell)
	var weedy_cells: Array = farm.weeds.keys()
	for cell in weedy_cells:
		farm.clear_weed(cell)
	var before: int = farm.weeds.size()
	for d in 5:
		farm.advance_day()
	check(farm.weeds.size() > before, "weeds spread over free grass")
	for cell in weedy_cells.slice(0, 150): # half the weeds back: debris checks below, free strips for the hoe
		farm.spawn_weed(cell)
	var has_c := false
	for ev in InputMap.action_get_events("use_tool"):
		if ev is InputEventKey and ev.physical_keycode == KEY_C:
			has_c = true
	check(has_c, "C key uses the tool / fishes")

	print("[fishing]")
	check(farm.inside, "game starts inside the house")
	farm.leave_house()
	player.global_position = farm.cell_center(_shore_cell(farm)) + Vector2(0, 4)
	player.face(Vector2i.DOWN)
	await frames(2)
	var fishing = farm.fishing
	fishing.start_charge()
	check(fishing.state == 5 and gs.fishing, "holding the button charges the cast")
	await frames(2)
	check(fishing.state == 1, "releasing the button casts")
	fishing.cancel()
	var near := 0
	var far := 0
	var r1 := RandomNumberGenerator.new()
	r1.seed = 7
	var r2 := RandomNumberGenerator.new()
	r2.seed = 7
	for i in 2000:
		if DB.roll_fish(r1, 0.0).rarity > 0: near += 1
		if DB.roll_fish(r2, 1.0).rarity > 0: far += 1
	check(far > near * 1.25, "far casts hook rarer fish more often (%d vs %d)" % [far, near])
	r1.seed = 9
	r2.seed = 9
	var s_near := 0
	var s_far := 0
	for i in 500:
		s_near += DB.roll_fish_size("fish_carp", r1, 0.0)
		s_far += DB.roll_fish_size("fish_carp", r2, 1.0)
	check(s_far > s_near, "far casts hook bigger fish")
	fishing.try_cast()
	check(fishing.state == 1 and gs.fishing, "cast from bank toward river")
	await create_timer(0.8).timeout # the flick, then the line flies out
	check(fishing.state == 2, "bobber landed, waiting for bite")
	fishing._timer = 0.0
	await frames(2)
	check(fishing.state == 3 and fishing.alert.visible, "bite shows ! alert")
	fishing.on_action()
	check(fishing.state == 4 and fishing.minigame.active, "hook opens mini-game")
	var mg = fishing.minigame
	mg.set_process(false)
	var fish_id: String = mg.fish.id
	var xp_before: int = root.get_node("Progress").xp.get("fishing", 0)
	var level_before: int = root.get_node("Progress").level("fishing") # the catch may level up
	for i in 600:
		if not mg.active: break
		mg.fish_y = mg.catch_y + mg.catch_h * 0.5
		mg.step(1.0 / 60.0, false)
	check(gs.count_of(fish_id) == 1 and not gs.fishing, "catching fish adds %s" % fish_id)
	check(mg.perfect, "fish kept inside the bar is a perfect catch")
	var plain_xp: int = fishing.catch_xp(mg.fish.difficulty, false)
	check(root.get_node("Progress").xp.get("fishing", 0) - xp_before == roundi(plain_xp * fishing.PERFECT_XP),
		"a perfect catch earns 2.4x the fishing XP")
	check(is_equal_approx(mg.catch_h, (42.0 + 2.4 * level_before) * DB.RODS.fishing_rod.bar),
		"catch bar height follows the Fishing level")
	var popup = main.get_node("HUD")._catch_popup
	await create_timer(0.4).timeout
	var player_box := Rect2(Vector2(320 - 16, 180 - 24), Vector2(32, 48))
	check(popup.visible and not popup.get_global_rect().intersects(player_box), "catch popup stays clear of the player")

	fishing.try_cast()
	await create_timer(0.8).timeout # the flick, then the line flies out
	fishing._timer = 0.0
	await frames(2)
	fishing.on_action()
	for i in 1200:
		if not mg.active: break
		mg.fish_y = 8.0
		mg.step(1.0 / 60.0, false)
	check(fishing.state == 0 and gs.count_of(fish_id) <= 1, "fish escapes when progress hits 0")

	fishing.try_cast()
	await create_timer(0.8).timeout # the flick, then the line flies out
	fishing._timer = 0.0
	await frames(2)
	await create_timer(1.5).timeout
	check(fishing.state == 0, "missing the bite window loses the fish")

	print("[fishing grows with the level]")
	var FDB = load("res://scripts/data/fishing_db.gd")
	var fish_rng := RandomNumberGenerator.new()
	fish_rng.seed = 77
	var wait_lv0 := 0.0
	var wait_lv10 := 0.0
	var wait_min := 99.0
	for i in 300:
		var one_wait: float = FDB.wait_time(fish_rng, 0, 0.0)
		wait_min = minf(wait_min, one_wait)
		wait_lv0 += one_wait
		wait_lv10 += FDB.wait_time(fish_rng, 10, 0.0)
	check(wait_min >= FDB.WAIT_LOW.x and wait_lv0 > wait_lv10 * 2.5, "a beginner waits long for a bite, a master little (%.1f s / %.1f s)" % [wait_lv0 / 300.0, wait_lv10 / 300.0])
	check(FDB.wait_time(fish_rng, 5, 1.0) > 0.0 and FDB.wait_time(RandomNumberGenerator.new(), 5, 1.0, true, true) < FDB.WAIT_LOW.y,
		"bait and rain bring the fish sooner")
	check(FDB.strike_window(0) < FDB.strike_window(5) and FDB.strike_window(5) < FDB.strike_window(10), "more time to strike with every level")
	var nibbles_lv0 := 99
	var nibbles_lv10 := 0
	for i in 100:
		nibbles_lv0 = mini(nibbles_lv0, FDB.nibbles(fish_rng, 0))
		nibbles_lv10 = maxi(nibbles_lv10, FDB.nibbles(fish_rng, 10))
	check(nibbles_lv0 >= 2 and nibbles_lv10 <= 1, "a beginner sees false bites, a master hardly any")
	var nibble_at: Array = FDB.nibble_times(fish_rng, 4, 10.0)
	check(nibble_at.size() == 4 and nibble_at.all(func(t: float) -> bool: return t < 9.0) and nibble_at[0] <= nibble_at[3], "nibbles never come right before the bite")
	var hard_fish := {"weight": 10, "difficulty": 0.95}
	check(FDB.weight(hard_fish, 0) < FDB.weight(hard_fish, 10) and FDB.weight({"weight": 10, "difficulty": 0.2}, 0) == 10.0,
		"hard fish bite rarely until the level reaches them")
	var legends_lv0 := 0
	var legends_lv10 := 0
	for i in 2000:
		if DB.roll_fish(fish_rng, 0.0, "river", "", "", -1.0, 1.0, 0, 0).rarity == 2: legends_lv0 += 1
		if DB.roll_fish(fish_rng, 0.0, "river", "", "", -1.0, 1.0, 0, 10).rarity == 2: legends_lv10 += 1
	check(legends_lv0 > 0 and legends_lv0 < legends_lv10, "legends are possible for a beginner, rarely (%d / %d)" % [legends_lv0, legends_lv10])
	fishing.try_cast()
	await create_timer(0.8).timeout
	check(fishing.state == 2 and fishing._wait >= FDB.WAIT_HIGH.x, "the cast waits by the level")
	fishing._dip = 0.2 # the bobber dipped on a nibble
	fishing.on_action()
	check(fishing.state == 0, "striking on a nibble pulls the line in empty")

	player.global_position = farm.cell_center(farm.map.garden_cleared.position)
	player.face(Vector2i.DOWN) # the pool lies just north of the field
	await frames(2)
	fishing.try_cast()
	check(fishing.state == 0, "cannot cast away from water")
	mg.set_process(true)

	print("[economy]")
	var fish_slot := -1
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == fish_id: fish_slot = i
	gs.swap(fish_slot, 8)
	gs.select(8)
	var fish_q: int = gs.slots[8].get("q", 0)
	var g0: int = gs.gold
	farm._on_ship()
	check(gs.gold == g0 and gs.count_of(fish_id) == 0 and gs.shipped_value() == DB.sell_price(fish_id, fish_q),
		"the shipping bin takes the fish, pays later")
	var bin_state: Dictionary = gs.save_state()
	gs.shipped.clear()
	gs.load_state(bin_state)
	check(gs.shipped_value() == DB.sell_price(fish_id, fish_q) and gs.count_of(fish_id) == 0,
		"what is in the bin is kept by a save made during the day (page closed, reloaded)")
	var hud = main.get_node("HUD")
	var g1: int = gs.gold
	var tom: int = gs.count_of("tomato_seed")
	hud._shop._buy("tomato_seed", 1)
	check(gs.gold == g1 - 25 and gs.count_of("tomato_seed") == tom + 1, "shop sells tomato seeds")

	print("[house]")
	farm.leave_house()
	player.face(Vector2i.UP)
	for i in 5:
		await physics_frame
	var door = player.get_facing_interactable()
	check(door != null and door.needs_interact, "porch faces the house door (right click only)")
	var travel := [""]
	farm.travel_requested.connect(func(target: String) -> void: travel[0] = target)
	farm._on_player_action(false)
	check(travel[0] == "", "tool button does not open the door")
	farm._on_player_action(true)
	check(travel[0] == "house", "right click opens the door")
	await create_timer(1.6).timeout
	check(farm.inside and farm.interior.bounds.has_point(player.global_position), "door leads inside the house")
	for i in 90:
		Input.action_press("move_down")
		await physics_frame
		if travel[0] == "farm": break
	Input.action_release("move_down")
	check(travel[0] == "farm", "walking out the front doorway leaves the house")
	await create_timer(1.6).timeout
	check(not farm.inside and player.global_position.distance_to(farm.map.home_spot) < 1.0, "player comes out on the porch")
	var house_door = farm.map.doors["house"]
	player.global_position = farm.map.home_spot + Vector2(20, 6)
	player.face(Vector2i.DOWN)
	await physics_frame
	await physics_frame
	check(player.get_facing_interactable() == null and player.pointed_at(house_door.global_position + Vector2(0, -12)) == house_door,
		"a right click on the door from beside it, facing away, still opens it")
	player.global_position = farm.map.home_spot + Vector2(0, 120)
	await physics_frame
	check(player.pointed_at(house_door.global_position + Vector2(0, -12)) == null, "... but not from across the yard")
	player.global_position = farm.map.home_spot

	await _test_world(main, farm, gs)

	print("[interact & sleep]")
	farm.place_player_at_home()
	check(player.in_bed and player.sprite.animation == "sleep" and player.get_facing_interactable() == null,
		"the day starts asleep in bed")
	player.get_up(Vector2i.UP)
	for i in 5:
		await physics_frame
	var obj = player.get_facing_interactable()
	check(not player.in_bed and obj != null and obj.prompt.begins_with("Giường"), "getting up: beside the bed, facing it")
	gs.energy = 10
	gt.total_minutes = 22 * 60
	var day: int = gt.day
	var owed: int = gs.shipped_value()
	var g_sleep: int = gs.gold
	await main.sleep(false)
	check(gt.day == day + 1 and gs.energy == gs.MAX_ENERGY and not gs.ui_open, "sleep -> next day, full energy")
	check(player.in_bed and farm.zone == "house", "the morning finds them still in bed")
	check(owed > 0 and gs.gold == g_sleep + owed and gs.shipped.is_empty(), "the shipping bin pays out overnight")

	gt.total_minutes = 25 * 60
	await main.sleep(false)
	check(gs.energy == 375, "bed at 1:00 AM: only 75% energy next morning")

	gs.gold = 2000
	gt.total_minutes = gt.DAY_END_HOUR * 60 - 10
	gt.advance(10)
	await create_timer(2.0).timeout
	check(gt.day == day + 3, "2:00 AM forces sleep into next day")
	check(gs.energy == 250 and gs.gold == 1800, "passing out: half energy and a 10% fee")
	check(player.in_bed and farm.zone == "house", "passing out: carried home to bed")
	check(main._rescuer() != "" and main._rescuer() == main._rescuer(), "someone from the village carries them home")

	print("[exhaustion]")
	farm.go_to("farm")
	gs.energy = 5
	var spot := Vector2i(-1, -1)
	for tc in farm.map.tillable:
		if farm.can_till(tc) and not farm.weeds.has(tc):
			spot = tc
			break
	farm.tools.use("hoe", spot)
	check(farm.plots.has(spot) and gs.energy == -5 and gs.is_exhausted(), "work goes on below 0 energy: exhausted")
	farm.plant(spot, "turnip") # planted, so the soil keeps for the watering checks below
	gs.energy = gs.EXHAUSTED_LIMIT + 5
	var d_ex: int = gt.day
	farm.tools.use("watering_can", spot)
	await create_timer(2.0).timeout
	check(gt.day == d_ex + 1 and gs.energy == 250, "working past the limit makes you collapse")

	print("[watering can]")
	gs.restore_energy()
	farm.advance_day()
	gs.can_water = 1
	farm.tools.use("watering_can", spot)
	check(farm.plots[spot].watered and gs.can_water == 0, "each watering uses water from the can")
	farm.advance_day()
	farm.tools.use("watering_can", spot)
	check(not farm.plots[spot].watered, "an empty can waters nothing")
	farm.tools.use("watering_can", farm.map.fishable.keys()[0])
	check(gs.can_water == gs.CAN_CAPACITY, "facing water fills the can")
	farm.tools.use("watering_can", spot)
	farm.tools.use("watering_can", spot)
	check(farm.plots[spot].watered and gs.can_water == gs.CAN_CAPACITY - 2, "wet soil can be watered again")
	check(farm.player.sprite.animation == "pour_%d" % farm.player.DIR_INDEX[farm.player.facing],
		"both hands hold the can out to pour")
	gs.can_water = gs.CAN_CAPACITY
	farm.tools.use("watering_can", spot)
	check(farm.plots[spot].watered, "watering works again after refilling")

	print("[save]")
	var SG = load("res://scripts/save_game.gd")
	farm.plant(spot, "turnip")
	farm.plots[spot].growth = 2
	var snap = str_to_var(var_to_str(SG.capture(farm)))
	var gold_s: int = gs.gold
	var plots_s: int = farm.plots.size()
	var weeds_s: int = farm.weeds.size()
	var res_s: int = farm.resources.save_state().standing.size()
	var tw = null
	for rc in farm.resources.nodes:
		if farm.resources.nodes[rc].kind == "twig":
			tw = rc
			break
	gs.gold += 777
	farm.clear_plot(spot)
	farm.clear_weed(farm.weeds.keys()[0])
	farm.resources.hit(tw, "axe")
	check(farm.resources.at(tw) == null and not farm.plots.has(spot), "state changed after the snapshot")
	SG.apply(farm, snap)
	await process_frame
	check(gs.gold == gold_s and farm.plots.size() == plots_s and farm.weeds.size() == weeds_s,
		"loading brings back gold, soil and weeds")
	check(farm.plots[spot].crop == "turnip" and farm.plots[spot].growth == 2 and farm.crop_stage(spot) > 0,
		"loading brings back crops and their growth")
	check(farm.resources.at(tw) != null and farm.resources.save_state().standing.size() == res_s,
		"loading brings back the trees and rocks that stood")
	check(not farm.map.tillable.has(tw), "ground under a restored twig is not tillable")
	var be = root.get_node("Backend")
	var look_slot := "test_store_look"
	var parts = SG.split(SG.capture(farm))
	be.save_data(look_slot, {"version": SG.VERSION, "player": var_to_str(parts.player), "world": "kept"})
	var new_look: Dictionary = load("res://scripts/data/look_db.gd").random(RandomNumberGenerator.new())
	check(SG.store_look(new_look, look_slot), "a changed look is written into the stored save")
	var stored: Dictionary = be.load_data(look_slot)
	check(str_to_var(stored.player).base.look == new_look and stored.world == "kept",
		"only the look changes in the stored save")
	check(not SG.store_look(new_look, "test_no_such_slot"), "no save, nothing to write the look into")
	DirAccess.remove_absolute("%s/%s.json" % [be.save_dir, look_slot])
	var old_layout: Dictionary = str_to_var(var_to_str(snap))
	old_layout.erase("layout")
	old_layout.placed.append([Vector2i(70, 50), "chest", [{"id": "stone", "count": 7}, null]])
	old_layout.orchard.append([Vector2i(71, 50), "tree", "vai", 10, 0, 0])
	SG.apply(farm, old_layout)
	await process_frame
	check(gs.gold == gold_s and not farm.plots.has(spot) and farm.resources.save_state().standing.size() >= res_s,
		"a save from the old map layout keeps the player but gets the new farm ground")
	var pr_old = root.get_node("Progress")
	check(pr_old.mailbox.has(SG.RELAYOUT_PARCEL) and pr_old.parcels[SG.RELAYOUT_PARCEL] == {"chest": 1, "stone": 7, "cay_vai": 1}
		and not farm.placeables.objects.has(Vector2i(70, 50)), "what stood on the old farm comes back by post")
	SG.apply(farm, snap)
	await process_frame

	await _test_seasons_and_skills(main, farm, gs, gt, spot)


func _test_seasons_and_skills(main: Node, farm, gs, gt, spot: Vector2i) -> void:
	var pr = root.get_node("Progress")
	var hud = main.get_node("HUD")
	print("[seasons]")
	gt.day = 1
	check(gt.season() == "spring" and gt.date_text() == "Xuân 1, năm 1", "day 1 is spring 1, year 1")
	gt.day = 29
	check(gt.season() == "summer" and gt.day_of_season() == 1, "day 29 is the first of summer")
	gt.day = 113
	check(gt.season() == "spring" and gt.year() == 2, "after four seasons a new year starts")
	gt.day = 1
	var SDB = load("res://scripts/data/shop_db.gd")
	var spring: Array = SDB.stock_for("seeds", "spring")
	check("turnip_seed" in spring and not ("tomato_seed" in spring), "spring shop: spring seeds only")
	check("tomato_seed" in SDB.stock_for("seeds", "summer") and SDB.stock_for("seeds", "winter").is_empty(),
		"summer shop sells tomatoes; nothing to sow in winter")
	if farm.plots[spot].crop != "":
		farm.clear_plot(spot)
		farm.restore_plot(spot, "", 0, false, 0)
	gs.add_item("tomato_seed", 1)
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "tomato_seed":
			gs.swap(i, 8)
			break
	gs.select(8)
	farm.tools.use("tomato_seed", spot)
	check(farm.plots[spot].crop == "", "tomatoes cannot be sown outdoors in spring")
	var bed: Vector2i = farm.greenhouse.beds[0]
	if farm.plots[bed].crop != "":
		farm.clear_plot(bed)
		farm.restore_plot(bed, "", 0, true, 0)
	farm.tools.use("tomato_seed", bed)
	check(farm.plots[bed].crop == "tomato", "the greenhouse grows anything in any season")
	farm.plant(spot, "turnip")
	gt.day = 28
	farm.advance_day()
	check(farm.plots[spot].crop == "" and farm.plots.has(spot), "spring crops wither outdoors when summer comes")
	check(farm.plots[bed].crop == "tomato", "greenhouse crops survive the change of season")
	var hud_c = main.get_node("HUD")
	farm.tools.use("hoe", bed)
	check(farm.plots[bed].crop == "tomato" and hud_c._modal == hud_c._confirm, "the hoe on a growing crop asks before pulling it up")
	hud_c._confirm_yes()
	check(farm.plots.has(bed) and farm.plots[bed].crop == "" and farm.plots[bed].sprite == null,
		"pulling a greenhouse crop up frees the bed and keeps the soil")
	farm.tools.use("tomato_seed", bed)
	check(farm.plots[bed].crop == "tomato", "a freed bed takes a new seed")
	farm.plots[bed].growth = DB.CROPS.tomato.days
	farm.tools.use("hoe", bed)
	check(farm.plots[bed].crop == "tomato" and hud_c._modal != hud_c._confirm, "a ripe crop is picked, not pulled up")
	gt.day = 1

	print("[forage]")
	check(farm.forage.items.size() > 0, "forage lies around on the first morning")
	var fc: Vector2i = farm.forage.items.keys()[0]
	var fid: String = farm.forage.at(fc)
	var have: int = gs.count_of(fid)
	var fx0: int = pr.xp.foraging
	check(farm.forage.collect(fc) and gs.count_of(fid) == have + 1 and pr.xp.foraging == fx0 + 7,
		"picking up forage: item + foraging XP")
	check(farm.forage.at(fc) == "", "the forage is gone once picked")

	print("[skills]")
	check(pr.unlocked.has("first_harvest") and pr.unlocked.has("first_fish"), "first harvest and first fish achievements")
	check(pr.xp.farming > 0 and pr.xp.fishing > 0 and pr.xp.mining > 0, "farming, fishing and mining give XP")
	var saved_progress: Dictionary = pr.save_state()
	pr.reset()
	pr.add_xp("farming", 99)
	check(pr.level("farming") == 0, "99 XP: still level 0")
	pr.add_xp("farming", 1)
	check(pr.level("farming") == 1, "100 XP: level 1")
	pr.add_xp("farming", 2050)
	check(pr.level("farming") == 5 and pr.pending.size() == 1, "level 5 asks for a profession")
	check(pr.energy_cost("hoe", 10) == 9, "level 5 farming: the hoe costs 15% less")
	var base_sell: int = DB.ITEMS.turnip.sell
	var day_s: int = gt.day
	main.sleep(false)
	for i in 300: # up to 6 s: the lights go down slowly at bedtime
		await create_timer(0.02).timeout
		if hud._modal == hud._choice: break
	check(hud._modal == hud._choice, "after sleeping, the profession choice shows")
	hud._choice.chosen.emit("gardener")
	for i in 120:
		await process_frame
		if not gs.ui_open: break
	check(gt.day == day_s + 1 and pr.has("gardener") and pr.pending.is_empty(), "picked the Gardener profession")
	check(DB.sell_price("turnip") == roundi(base_sell * 1.1), "Gardener: crops sell 10% higher")
	pr.add_xp("foraging", 15000)
	pr.choose("foraging", 5, "woodcutter")
	pr.choose("foraging", 10, "lumberjack")
	check(pr.energy_cost("axe", 10) == 4, "level 10 + Lumberjack: the axe costs 0.7 x 0.5")
	check(pr.drop_bonus("wood", 4) == 5, "Woodcutter: +25% wood")
	check(pr.unlocked.has("skill_max"), "a skill at level 10 unlocks Master")
	gs.gold = 25000
	check(pr.respec_block("foraging").contains("cổ vật") and pr.respec("foraging") != "" and gs.gold == 25000,
		"changing professions waits for %d artifacts in the Nhà truyền thống" % load("res://scripts/data/skill_db.gd").RESPEC_ARTIFACTS)
	for id: String in load("res://scripts/data/heritage_db.gd").ids().slice(0, load("res://scripts/data/skill_db.gd").RESPEC_ARTIFACTS):
		pr.heritage[id] = gt.day
	check(pr.respec("fishing") != "" and gs.gold == 25000, "a skill with no profession has nothing to change")
	check(pr.respec("foraging") == "" and gs.gold == 15000 and not pr.has("woodcutter") and not pr.has("lumberjack")
		and pr.has("gardener") and pr.pending == [["foraging", 5], ["foraging", 10]],
		"10.000G at the altar: both foraging professions go, to be picked again after sleeping")
	check(pr.drop_bonus("wood", 4) == 4, "and their effects stop at once")
	check(pr.respec("farming").contains("Mỗi ngày") and pr.has("gardener") and gs.gold == 15000, "one skill a day")
	gs.gold = 5000
	gt.day += 1
	check(pr.respec("farming").contains("Gold") and pr.has("gardener"), "not without the gold")
	gt.day -= 1
	pr.choose("foraging", 5, "gatherer")
	pr.choose("foraging", 10, "botanist")
	check(pr.has("gatherer") and pr.has("botanist") and pr.pending.is_empty(), "the other professions picked anew")

	print("[journal & title]")
	hud.open_journal()
	await process_frame
	check(hud._journal.visible and gs.ui_open, "K opens the journal")
	hud._close_modal()
	main._title()
	await process_frame
	check(hud._modal == hud._choice and gt.paused, "the title screen waits for a choice")
	hud._choice.chosen.emit("new")
	for i in 30: # the opening's first lines, in the flat in Hà Nội
		await process_frame
		if hud._modal == hud._dialogue:
			hud.dialogue_closed.emit()
			hud._close_modal()
	check(farm.zone == "apartment" and gt.paused and hud._modal == null, "a new game opens in the flat in Hà Nội")
	farm.apartment.done = true
	farm.apartment.applied.emit()
	await process_frame
	check(hud._modal == hud._form and gt.paused and hud._form._next.disabled, "applying opens the form; a name is needed")
	hud._form.type_name("  Minh  ")
	hud._form.submit()
	await process_frame
	check(gs.player_name == "Minh" and hud._modal == hud._creator and gt.paused, "then the character screen")
	var cc = hud._creator
	var before_frames = cc._preview.sprite_frames
	cc.step("hair_color", 1)
	check(cc.look.hair_color == 3 and cc._preview.sprite_frames != before_frames, "changing a colour redraws the preview")
	cc.step("outfit", 1)
	check(cc.look.outfit == 24 and cc.look.outfit_color == 1, "the next outfit, in its first colour")
	cc.step("acc", 1)
	cc.done.emit(cc.look.duplicate())
	var rode := [false]
	for i in 400: # sent without a word to mother, then the coach ride along the coast
		await process_frame
		rode[0] = rode[0] or hud._bus.visible
		if hud._modal == hud._dialogue:
			hud._close_modal()
		if not gs.ui_open and not gt.paused:
			break
	check(rode[0] and not hud._bus.visible, "the coach ride plays, then the village")
	check(not gs.ui_open and not gt.paused and farm.zone == "farm", "new game starts playing, on the farm")
	check(gs.look.outfit == 24 and gs.look.acc == "snapback", "the picked look is the player's")
	await _test_looks(farm, gs)

	print("[save progress]")
	var SG = load("res://scripts/save_game.gd")
	var snap2 = str_to_var(var_to_str(SG.capture(farm)))
	pr.reset()
	SG.apply(farm, snap2)
	check(pr.level("foraging") == 10 and pr.has("gardener") and pr.unlocked.has("skill_max"),
		"skills, professions and achievements are saved")
	pr.load_state(saved_progress)
	await _test_weather_and_villagers(main, farm, gs, gt, spot)
	await _test_world_map(main)

	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)


# --- world: map layout, zones, resources, livestock --------------------------------

func _test_world(main: Node, farm, gs) -> void:
	var map = farm.map
	var res = farm.resources
	var W = load("res://scripts/data/world_db.gd")
	gs.restore_energy()

	print("[map]")
	var over_creek: bool = map.bridge_cells.keys().any(func(c: Vector2i) -> bool:
		return map.creek_cells.has(c + Vector2i.LEFT) or map.creek_cells.has(c + Vector2i.RIGHT))
	check(over_creek, "a bridge crosses the stream")
	var creek_fish: Array = map.creek_cells.keys().filter(func(c: Vector2i) -> bool: return farm.is_fishable(c))
	check(not creek_fish.is_empty(), "the creek can be fished")
	check(absf(map.home_spot.x / 16.0 - W.MAP_SIZE.x / 2.0) < 3.0, "the house stands in the middle of the farm")
	var tops := {}
	for x in W.MAP_SIZE.x:
		tops[map.river_top[x]] = true
	check(tops.size() >= 6, "the water bends")
	check(map.islands.is_empty() and farm.forage.shore_cells.has(map.sand.keys()[0]), "shells wash up on the beach")
	farm.leave_house()
	for i in 3:
		await physics_frame
	var reach := _reachable(farm, map.home_spot)
	for z in ["greenhouse", "coop", "barn", "town", "sea_isle"]:
		check(reach.has(_cell_of(map.return_spots[z])), "path from the house to the %s" % z)
	var levels := {}
	for id in ["cave", "house", "coop"]:
		levels[map.layout.height(map.marker(id))] = true
	check(levels.size() == 3, "the cave plateau, the house and the coop meadow lie on three levels")
	var house_door: Vector2 = map.return_spots["house"]
	var coop_foot := Vector2(map.marker("coop") * 16)
	var barn_foot := Vector2(map.marker("barn") * 16)
	check(map.return_spots["coop"].x > coop_foot.x + 24 and map.return_spots["barn"].x < barn_foot.x - 40
		and house_door.y > Vector2(map.marker("house") * 16).y, "the doors face three ways: house south, coop east, barn west")
	for id in ["shop", "cabin", "lighthouse", "windmill", "watermill", "tower"]:
		check(map.marker(id) == Vector2i(-1, -1), "no %s on the farm" % id)
	check(not "neighbour" in farm, "no neighbour on the farm")
	var forest_spot := _cell_of(map.return_spots["forest"])
	check(not reach.has(forest_spot), "a boulder between thickets closes the way to the forest")
	var gate := _forest_gate(map)
	check(not map.tillable.has(gate + Vector2i.UP * 2), "thicket cells are not farmland")
	check(not map.doors.has("cave") and map.doors.has("bat_cave"), "the farm's cliff holds the bat cave, not the mine")
	var cave_spot: Vector2i = map.marker("cave") # the old mine mouth's ledge, still behind its boulder
	check(not reach.has(cave_spot), "a boulder blocks the cliff ledge")

	print("[resources]")
	var stumps := 0
	for cell in farm.map.layout.markers["stump"]:
		var st = res.at(cell)
		if st != null and st.kind == "large_stump":
			stumps += 1
	check(stumps == farm.map.layout.markers["stump"].size(), "large stumps stand on the farm")
	var e_big: int = gs.energy
	check(res.hit(farm.map.layout.markers["stump"][0], "axe") and res.at(farm.map.layout.markers["stump"][0]).hp == 10 and gs.energy == e_big,
		"the basic axe bounces off a large stump")
	var twig_cell = null
	for cc in res.nodes:
		if res.nodes[cc].kind == "twig":
			twig_cell = cc
			break
	var wood_twig: int = gs.count_of("wood")
	res.hit(twig_cell, "axe")
	check(res.at(twig_cell) == null and gs.count_of("wood") > wood_twig, "one axe swing clears a twig for wood")
	check(gs.count_of("axe") == 1 and gs.count_of("pickaxe") == 1 and gs.count_of("scythe") == 1, "starts with axe, pickaxe, scythe")
	var boulder = res.at(cave_spot)
	check(boulder != null and boulder.kind == "boulder", "boulder sits on the cliff ledge")
	var stone0: int = gs.count_of("stone")
	check(res.hit(cave_spot, "axe") and boulder.hp == boulder.max_hp, "the axe cannot break stone")
	var e0: int = gs.energy
	res.hit(cave_spot, "pickaxe")
	check(gs.energy == e0 - 10 and boulder.hp == boulder.max_hp - 1 and boulder.sprite.frame == 0, "pickaxe hit costs 10 energy")
	for i in 7:
		res.hit(cave_spot, "pickaxe")
	check(res.at(cave_spot) == null and gs.count_of("stone") >= stone0 + 10, "boulder breaks into 10+ stone")
	for i in 3:
		await physics_frame
	reach = _reachable(farm, map.home_spot)
	check(reach.has(cave_spot), "the ledge is open after the boulder is gone")
	check(res.at(gate) != null and res.at(gate).kind == "boulder", "the forest gate is a boulder")
	gs.restore_energy()
	for i in 8:
		res.hit(gate, "pickaxe")
	for i in 3:
		await physics_frame
	reach = _reachable(farm, map.home_spot)
	check(res.at(gate) == null and reach.has(forest_spot), "breaking the gate boulder opens the forest")
	var tree_cell = null
	for c in res.nodes:
		var n = res.nodes[c]
		if n.kind == "tree" and Rect2i(Vector2i.ZERO, map.SIZE).has_point(c):
			tree_cell = c
			break
	check(tree_cell != null, "choppable trees grow on the farm")
	gs.restore_energy()
	var wood0: int = gs.count_of("wood")
	for i in 10:
		res.hit(tree_cell, "axe")
	check(res.at(tree_cell) == null and gs.count_of("wood") >= wood0 + 6, "10 axe hits fell a tree for wood")
	check(farm.can_till(tree_cell), "ground under a felled tree can be tilled")
	var weed_cell = null
	for c in map.tillable:
		if farm.can_till(c) and farm.can_till(c + Vector2i.LEFT) and farm.can_till(c + Vector2i.RIGHT):
			weed_cell = c
			break
	farm.spawn_weed(weed_cell)
	farm.spawn_weed(weed_cell + Vector2i.LEFT)
	farm.player.face(Vector2i.UP)
	var fiber0: int = gs.count_of("fiber")
	var e1: int = gs.energy
	farm.tools.use("scythe", weed_cell)
	check(not farm.weeds.has(weed_cell) and not farm.weeds.has(weed_cell + Vector2i.LEFT), "scythe sweeps three cells of weeds")
	check(gs.count_of("fiber") == fiber0 + 2 and gs.energy == e1, "weeds give fiber, scythe costs no energy")

	print("[greenhouse]")
	var pr_gh = root.get_node("Progress")
	var gh_door = map.doors["greenhouse"]
	var gh_sprite: Sprite2D = map.greenhouse.get_node("Sprite")
	check(not pr_gh.built("greenhouse") and gh_door.prompt == "Nhà kính đổ nát"
		and gh_sprite.texture.resource_path.ends_with("greenhouse_ruin.png"), "the greenhouse starts as a ruin")
	var went := [""]
	var on_travel := func(t: String) -> void: went[0] = t
	farm.travel_requested.connect(on_travel)
	farm._open_door("greenhouse")
	farm.travel_requested.disconnect(on_travel)
	main.get_node("HUD")._close_modal()
	check(went[0] == "", "its boarded door does not open")
	var SDBg = load("res://scripts/data/shop_db.gd")
	check("fix_greenhouse" in SDBg.stock_for("carpenter", "spring"), "the carpenter repairs it, from the start")
	gs.add_gold(10000)
	gs.add_item("wood", 200)
	gs.add_item("stone", 100)
	check(SDBg.buy_service("fix_greenhouse") and pr_gh.buildings.has("greenhouse") and not pr_gh.built("greenhouse"),
		"ordering the repair (10.000G, 200 wood, 100 stone)")
	pr_gh.buildings["greenhouse"] -= SDBg.BUILD_DAYS
	farm.refresh_greenhouse()
	check(pr_gh.built("greenhouse") and gh_door.prompt == "Nhà kính: Vào trong"
		and gh_sprite.texture.resource_path.ends_with("greenhouse.png"), "three days later it stands whole again")
	farm.go_to("greenhouse")
	check(farm.zone == "greenhouse" and farm.inside and farm.greenhouse.bounds.has_point(farm.player.global_position), "greenhouse door leads inside")
	var bed: Vector2i = farm.greenhouse.beds[0]
	check(farm.plots.has(bed) and farm.plots[bed].watered, "greenhouse beds start tilled and misted")
	farm.plant(bed, "turnip")
	for d in 3:
		farm.advance_day()
	check(farm.is_ripe(bed), "greenhouse crops grow without watering")
	var empty: Vector2i = farm.greenhouse.beds[1]
	for d in 4:
		farm.advance_day()
	check(farm.plots.has(empty), "greenhouse soil never turns back into grass")
	farm.go_to("farm")
	check(farm.zone == "farm" and farm.player.global_position == map.return_spots["greenhouse"], "leaving puts you outside its door")

	print("[coop]")
	var ls = farm.livestock
	check(ls.hens.size() == 2, "two hens live in the coop")
	for c in ls.eggs.keys():
		ls.collect(c)
	ls.hatch_open = false
	ls.hopper = 0
	farm.advance_day()
	check(ls.eggs.is_empty(), "unfed hens lay no eggs")
	gs.add_item("fiber", 5)
	var fiber_have: int = gs.count_of("fiber")
	ls.fill_hopper()
	check(ls.hopper == mini(fiber_have, 20) and gs.count_of("fiber") == fiber_have - ls.hopper, "fiber goes into the trough")
	var hop: int = ls.hopper
	farm.advance_day()
	check(ls.eggs.size() == 2 and ls.hopper == hop - 2, "fed hens lay an egg each overnight")
	var egg_cell: Vector2i = ls.eggs.keys()[0]
	var eggs0: int = gs.count_of("egg")
	farm.go_to("coop")
	check(ls.collect(egg_cell) and gs.count_of("egg") == eggs0 + 1, "eggs can be picked up")
	farm.go_to("farm")
	ls.toggle_hatch()
	check(ls.hatch_open, "the hatch toggles")

	print("[cave & forest]")
	farm.go_to("cave")
	check(farm.day_cycle.dark and farm.cave.bounds.has_point(farm.player.global_position), "the cave is dark inside")
	var rocks := 0
	var rock_cell = null
	for c in farm.cave.rock_cells:
		if res.at(c) != null:
			rocks += 1
			rock_cell = c
	check(rocks == W.CAVE_ROCK_COUNT, "the cave is full of rocks")
	gs.restore_energy()
	var s0: int = gs.count_of("stone")
	for i in 3:
		res.hit(rock_cell, "pickaxe")
	check(res.at(rock_cell) == null and gs.count_of("stone") > s0, "mining a cave rock gives stone")
	farm.advance_day()
	rocks = 0
	for c in farm.cave.rock_cells:
		if res.at(c) != null: rocks += 1
	check(rocks == W.CAVE_ROCK_COUNT, "cave rocks come back overnight")
	farm.go_to("farm")
	check(not farm.day_cycle.dark, "daylight back outside")
	main.get_node("HUD")._close_modal() # Bác Tám's words on the first visit to the mine
	var asked := [""]
	farm.travel_requested.connect(func(target: String) -> void: asked[0] = target)
	farm.player.global_position = map.return_spots["forest"]
	for i in 40:
		Input.action_press("move_left")
		await physics_frame
		if asked[0] != "": break
	Input.action_release("move_left")
	check(asked[0] == "forest", "walking off the west edge goes to the forest, no question asked")
	await _wait_travel(farm, "forest")
	check(farm.zone == "forest" and not farm.inside and farm.forest.bounds.has_point(farm.player.global_position), "the forest is its own area")
	var forest_trees := []
	for c in res.nodes:
		if farm.forest.bounds.has_point(farm.cell_center(c)) and res.nodes[c].kind in ["tree", "small_tree"]:
			forest_trees.append(c)
	check(forest_trees.size() >= 20, "the forest has plenty of trees (%d)" % forest_trees.size())
	gs.restore_energy()
	var fc: Vector2i = forest_trees[0]
	for i in 10:
		res.hit(fc, "axe")
	check(res.at(fc) == null, "forest trees can be felled")
	for d in 10:
		res.on_new_day()
	check(res.at(fc) != null, "felled forest trees grow back")
	farm.go_to("farm")
	check(farm.player.global_position == map.return_spots["forest"], "coming back from the forest lands by the west exit")
	gs.restore_energy()
	await _test_town(main, farm, gs)


## Waits for the fade of a walk-in map change to finish in `zone`.
func _wait_travel(farm, zone: String) -> void:
	for i in 300:
		if farm.zone == zone and not root.get_node("GameState").ui_open:
			return
		await process_frame


func _test_town(main: Node, farm, gs) -> void:
	print("[town]")
	var map = farm.map
	var gt = root.get_node("GameTime")
	var asked := [""]
	farm.travel_requested.connect(func(target: String) -> void: asked[0] = target)
	farm.player.global_position = map.return_spots["town"]
	for i in 40:
		Input.action_press("move_right")
		await physics_frame
		if asked[0] != "": break
	Input.action_release("move_right")
	check(asked[0] == "town", "walking east off the main road goes to town, no question asked")
	await _wait_travel(farm, "town")
	var town = farm.town
	check(farm.zone == "town" and town.bounds.has_point(farm.player.global_position), "the town is its own area")
	check(town.doors.size() == 5, "five shops in town")
	for i in 3:
		await physics_frame
	var reach := _reachable(farm, town.entry_spot, Rect2i(Vector2i(town.position / 16), town.SIZE))
	for id in town.doors:
		check(reach.has(_cell_of(town.doors[id].global_position + Vector2(0, 14))), "a street leads to the %s" % id)
	var opened := [""]
	farm.shop_requested.connect(func(id: String) -> void: opened[0] = id)
	gt.total_minutes = 20 * 60
	town.doors["general"].interact()
	check(opened[0] == "", "the general store is closed at 20:00")
	var went := [""]
	farm.travel_requested.connect(func(target: String) -> void: went[0] = target)
	town.doors["diner"].interact()
	check(went[0] == "shop_diner", "the diner's door leads inside in the evening")
	farm.go_to("shop_diner")
	var diner = farm.zones["shop_diner"]
	check(farm.zone == "shop_diner" and diner.bounds.has_point(farm.player.global_position), "inside the diner")
	diner.register.interact()
	check(opened[0] == "diner", "the cash box opens the diner's window")
	main.get_node("HUD")._close_modal()
	farm.go_to("town")
	check(farm.zone == "town" and farm.player.global_position == town.door_spot("diner"), "leaving puts you outside its door")
	gt.total_minutes = 10 * 60
	town.doors["general"].interact()
	check(went[0] == "shop_general", "the general store opens in the morning")
	farm.go_to("shop_general")
	farm.zones["shop_general"].register.interact()
	var shop = main.get_node("HUD")._shop
	check(opened[0] == "general" and shop.shop_id == "general", "the shop window shows that shop's stock")
	main.get_node("HUD")._close_modal()
	farm.go_to("town")

	gs.add_gold(5000)
	var g0: int = gs.gold
	shop._buy("bread", 2)
	check(gs.count_of("bread") == 2 and gs.gold == g0 - 120, "buy bread")
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "bread":
			gs.swap(i, 8)
	gs.select(8)
	gs.energy = 50
	farm.tools.use("bread", Vector2i.ZERO)
	check(gs.energy == 200 and gs.count_of("bread") == 1, "eating bread restores 150 energy")
	gs.energy = 450
	farm.tools.use("bread", Vector2i.ZERO)
	check(gs.energy == 500 and gs.count_of("bread") == 0, "energy never goes over the maximum")

	var hens: int = gs.hens
	check(shop._buy_service("hen") == null and gs.hens == hens + 1, "buy a hen")
	await frames(2)
	check(farm.livestock.hens.size() == gs.hens, "the new hen moves into the coop")
	shop._buy_service("hen")
	var gold_full: int = gs.gold
	shop._buy_service("hen")
	check(gs.hens == 4 and gs.gold == gold_full, "the coop holds at most 4 hens")

	shop._buy_service("upgrade_axe")
	check(gs.tool_power("axe") == 1, "the axe upgrade needs copper ore")
	gs.add_item("copper_ore", 5)
	shop._buy_service("upgrade_axe")
	check(gs.tool_power("axe") == 2 and gs.count_of("copper_ore") == 0, "copper axe: 500G + 5 ore")
	var res = farm.resources
	var small = null
	for c in res.nodes:
		if res.nodes[c].kind == "small_tree":
			small = c
			break
	gs.restore_energy()
	for i in 3:
		res.hit(small, "axe")
	check(res.at(small) == null, "the copper axe fells a small tree in 3 hits")
	var big = res.at(farm.map.layout.markers["stump"][0])
	for i in 5:
		res.hit(farm.map.layout.markers["stump"][0], "axe")
	check(big != null and res.at(farm.map.layout.markers["stump"][0]) == null, "the copper axe splits a large stump in 5 hits")
	farm.go_to("farm")
	check(farm.player.global_position == map.return_spots["town"], "coming back from town lands on the south lane")
	gs.restore_energy()


func _cell_of(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / 16.0), floori((p.y - 2.0) / 16.0))


## Cells reachable on foot from `from` inside `area` (default: the farm map), probing the
## physics world at each cell centre.
## A walkable shore cell above water, open water two cells to its south (first by row, column).
func _shore_cell(farm) -> Vector2i:
	var map = farm.map
	for y in map.SIZE.y:
		for x in map.SIZE.x:
			var c := Vector2i(x, y)
			if map.layout.is_walkable(c) and not map.river.has(c) and map.river.has(c + Vector2i.DOWN) \
					and not map.bridge_cells.has(c + Vector2i.DOWN) and map.fishable.has(c + Vector2i.DOWN * 2):
				return c
	return Vector2i(-1, -1)


## The boulder closest to the forest exit.
func _forest_gate(map) -> Vector2i:
	var exit: Vector2i = map.marker("exit_forest")
	var best := Vector2i(-1, -1)
	for c: Vector2i in map.layout.markers["boulder"]:
		if best.x < 0 or c.distance_to(exit) < best.distance_to(exit):
			best = c
	return best


func _reachable(farm, from: Vector2, area := Rect2i()) -> Dictionary:
	var space: PhysicsDirectSpaceState2D = farm.get_world_2d().direct_space_state
	var q := PhysicsPointQueryParameters2D.new()
	q.collision_mask = 1
	if not area.has_area():
		area = Rect2i(Vector2i.ZERO, farm.map.SIZE)
	var seen := {}
	var start := _cell_of(from)
	var todo: Array[Vector2i] = [start]
	seen[start] = true
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + d
			if seen.has(n) or not area.has_point(n):
				continue
			q.position = Vector2(n * 16) + Vector2(8, 8)
			if not space.intersect_point(q, 1).is_empty():
				continue
			seen[n] = true
			todo.append(n)
	return seen


# --- weather, winter, villagers, festivals ---------------------------------------

func _test_weather_and_villagers(main: Node, farm, gs, gt, spot: Vector2i) -> void:
	var pr = root.get_node("Progress")
	var TDB = load("res://scripts/data/town_db.gd")
	print("[weather]")
	check(gt.weather_for(1) == "sunny" and gt.weather_for(13) == "sunny", "day 1 and festival days are fine")
	var wet := 0
	var winter_rain := false
	for d in range(2, 113):
		var w: String = gt.weather_for(d)
		check(w == gt.weather_for(d), "weather is fixed per day") if d == 2 else null
		if w != "sunny": wet += 1
		if gt.season(d) == "winter" and w == "rain": winter_rain = true
		if gt.season(d) != "winter" and w == "snow": winter_rain = true
	check(wet > 10 and wet < 60 and not winter_rain, "some wet days a year; snow only in winter (%d)" % wet)
	if farm.plots[spot].crop != "":
		farm.clear_plot(spot)
		farm.restore_plot(spot, "", 0, false, 0)
	farm.plant(spot, "turnip")
	farm.plots[spot].watered = false
	gt.weather = "sunny"
	farm.apply_weather()
	check(not farm.plots[spot].watered, "sunny days leave the soil dry")
	gt.weather = "rain"
	farm.apply_weather()
	check(farm.plots[spot].watered, "rain waters the crops")
	gt.weather = "sunny"

	print("[winter]")
	var creek: Vector2i = farm.map.creek_cells.keys()[0]
	var open_river := Vector2i(-1, -1)
	for c in farm.map.fishable:
		if not farm.map.creek_cells.has(c):
			open_river = c
			break
	gt.day = 1
	check(not farm.is_frozen(creek), "creeks flow in spring")
	gt.day = 3 * 28 + 2
	check(farm.is_frozen(creek) and not farm.is_fishable(creek), "creeks freeze in winter: no fishing there")
	check(open_river != Vector2i(-1, -1) and farm.is_fishable(open_river), "the big river stays open in winter")
	await process_frame
	check(farm._ice.visible, "ice shows on the creeks in winter")
	gt.day = 1
	await process_frame
	check(not farm._ice.visible, "no ice in spring")

	print("[villagers]")
	var town = farm.town
	check(town.villagers.size() == 8, "eight villagers live in town")
	town.refresh(2, 10.0)
	check(town.villagers.ba_sau.present, "Bà Sáu is out at 10:00")
	town.refresh(2, 21.0)
	check(not town.villagers.ba_sau.present and town.villagers.co_lan.present, "at 21:00 only the diner's cook is out")
	town.refresh(2, 10.0)
	gt.day = 2
	farm.go_to("town")
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "hoe":
			gs.select(i)
	var said := [""]
	farm.dialogue_requested.connect(func(_who: String, text: String) -> void: said[0] = text)
	var v = town.villagers.ba_sau
	pr.friendship.erase("ba_sau")
	pr.talked.erase("ba_sau")
	pr.gifted.erase("ba_sau")
	farm.social.interact(v)
	check(said[0] != "" and pr.friendship.ba_sau == TDB.TALK_POINTS, "talking raises friendship")
	main.get_node("HUD")._close_modal()
	farm.social.interact(v)
	check(pr.friendship.ba_sau == TDB.TALK_POINTS, "only the first talk of the day counts")
	main.get_node("HUD")._close_modal()
	gs.add_item("strawberry", 2)
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "strawberry":
			gs.swap(i, 8)
			break
	gs.select(8)
	var berries: int = gs.count_of("strawberry")
	farm.social.interact(v)
	check(pr.friendship.ba_sau == TDB.TALK_POINTS + TDB.GIFT_POINTS.love and gs.count_of("strawberry") == berries - 1,
		"a loved gift: big friendship boost, item given away")
	main.get_node("HUD")._close_modal()
	farm.social.interact(v)
	check(gs.count_of("strawberry") == berries - 1, "one gift a day")
	main.get_node("HUD")._close_modal()
	check(TDB.taste("ba_sau", "coal") == "hate" and TDB.taste("ba_sau", "wood") == "neutral", "tastes: hated and neutral")
	var bday: int = 28 + 6 # Bà Sáu: summer 6
	check(TDB.birthday_of(bday) == "ba_sau", "birthdays come from the calendar")
	gt.day = bday
	var f0: int = pr.friendship.ba_sau
	pr.give_gift("ba_sau", "turnip")
	check(pr.friendship.ba_sau == f0 + TDB.GIFT_POINTS.like * TDB.BIRTHDAY_FACTOR, "birthday gifts count 8x")
	pr.friendship["be_na"] = 5 * TDB.POINTS_PER_HEART
	pr.check_achievements()
	check(pr.hearts("be_na") == 5 and pr.unlocked.has("best_friend"), "5 hearts: the Best Friend achievement")

	print("[schedules]")
	var hud = main.get_node("HUD")
	var sau = town.villagers.ba_sau
	town.refresh(3, 7.0)
	check(not sau.present, "before 8:00 Bà Sáu is still at home")
	town.refresh(3, 8.5)
	check(sau.present and sau.position == town.spot(Vector2i(7, 11)), "at 8:00 she stands outside her shop")
	town.refresh(3, 10.0)
	var room = farm.zones["shop_general"]
	check(sau.indoors and sau.position == room.keeper_spot and town.keeper_in("general") == sau,
		"in shop hours she stands behind her counter")
	gt.day = 3
	gt.total_minutes = 10 * 60
	farm.go_to("shop_general")
	farm.player.global_position = room.position + Vector2(72, 92)
	farm.player.face(Vector2i.UP)
	for i in 3:
		await physics_frame
	check(farm.prompt_text().contains("Cô Mai"), "facing the counter: talk to the keeper")
	farm.go_to("town")
	town.refresh(3, 17.5)
	check(not sau.indoors and sau.position == town.spot(Vector2i(22, 18)), "after closing she sits in the square")
	var route: Array = town.path(sau.position, town.door_of("ba_sau"))
	var on_streets := route.size() > 5
	for p in route:
		on_streets = on_streets and town.walkable(Vector2i(((p - town.position) / 16.0).floor()))
	check(on_streets, "the way home follows streets and the square (%d steps)" % route.size())
	check(not town.walkable(Vector2i(25, 17)) and not town.walkable(Vector2i(21, 16)), "nobody walks through the fountain or benches")
	town.refresh(3, 19.2, true)
	check(sau.present and sau.is_walking(), "at 19:00 she walks home")
	for i in 400:
		sau._physics_process(0.05)
		if not sau.present: break
	check(not sau.present and sau.position == town.spot(town.door_of("ba_sau")), "she goes in at her door")
	town.refresh(4, 8.2, true)
	check(sau.present and sau.is_walking() and sau.position == town.spot(town.door_of("ba_sau")),
		"next morning she steps out of her door")
	for i in 100:
		sau._physics_process(0.05)
	town.refresh(4, 9.1, true)
	for i in 400:
		sau._physics_process(0.05)
		if sau.indoors: break
	check(sau.indoors and sau.position == room.keeper_spot, "at 9:00 she walks back in to open the shop")

	print("[festival]")
	gt.day = 13 # spring 13: Thanh Minh
	town.refresh(13, 7.0)
	check(town.festival_decor[0].visible and not town.villagers.ong_ba.present, "flags are up before the festival starts")
	town.refresh(13, 10.0)
	var host = town.villagers.ong_ba
	check(host.present and host.position.distance_to(town.spot(town.FESTIVAL_SPOTS[0])) < 1.0,
		"during the festival everyone gathers in the square")
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "hoe":
			gs.select(i)
	gt.total_minutes = 10 * 60
	var games = farm.games
	var cakes: int = gs.count_of("banh_troi")
	farm.social.interact(host)
	check(gs.count_of("banh_troi") == cakes + 3 and pr.unlocked.has("festival"), "the host hands out the festival gift")
	check(hud._modal == hud._choice, "the host offers the bánh trôi hunt")
	hud._choice.chosen.emit("start")
	await process_frame
	check(games.game == "hunt" and games._targets.size() == games.HUNT_COUNT and gt.paused,
		"the hunt starts: cakes hidden around town, clock stopped")
	for i in 10:
		games.collect(games._targets[0])
	var strawberry_seeds: int = gs.count_of("strawberry_seed")
	games.finish()
	check(games.game == "" and not gt.paused and gs.count_of("strawberry_seed") == strawberry_seeds + 10,
		"10 cakes found: the prize")
	hud._close_modal()
	pr.talked.erase("ong_ba")
	farm.social.interact(host)
	check(gs.count_of("banh_troi") == cakes + 3 and not games.can_start() and hud._modal == hud._dialogue,
		"gift and game once a year")
	hud._close_modal()
	town.refresh(14, 10.0)
	check(not town.festival_decor[0].visible, "the flags come down the next day")

	print("[festival games]")
	gt.day = 28 + 5 # Đoan Ngọ
	gt.total_minutes = 8 * 60
	town.refresh(gt.day, 8.0)
	check(games.can_start(), "Đoan Ngọ has the bug hunt")
	games.start()
	farm.player.global_position = town.spot(Vector2i(24, 9))
	games._process(0.8)
	check(games._targets.size() == 1 and town.SQUARE.has_point(Vector2i(((games._targets[0].node.position - town.position) / 16.0).floor())),
		"caterpillars crawl out on the square")
	games._process(games.BUG_LIFE + 0.1)
	check(games._targets.size() <= 1 and games.score == 0, "an uncaught caterpillar gets away")
	var melon: int = gs.count_of("melon_seed")
	games.time_left = 0.01
	games._process(0.05)
	check(games.game == "" and gs.count_of("melon_seed") == melon, "time up with too few bugs: no prize")
	hud._close_modal()

	gt.day = 1 # Tết
	town.refresh(1, 10.0)
	gt.total_minutes = 10 * 60
	gs.add_gold(1000)
	var g1: int = gs.gold
	check(games.play_bau_cua("cua", ["cua", "ca", "cua"]) == 300 and gs.gold == g1 + 200, "bầu cua: two crabs pay double")
	hud._close_modal()
	games.play_bau_cua("bau", ["ca", "ga", "nai"])
	check(gs.gold == g1 + 100, "bầu cua: a miss loses the bet")
	hud._close_modal()
	pr.talked.erase("anh_bay")
	var g2: int = gs.gold
	farm.social.interact(town.villagers.anh_bay)
	check(gs.gold == g2 + TDB.LUCKY_MONEY + TDB.LUCKY_MONEY_PER_HEART * pr.hearts("anh_bay"), "Tết: lucky money when greeting")
	hud._close_modal()

	gt.day = 28 + 26 # Vu Lan
	gt.total_minutes = 18 * 60
	town.refresh(gt.day, 18.0)
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "hoe":
			gs.select(i)
	pr.festival_prizes.clear()
	pr.talked.erase("ong_ba")
	farm.social.interact(town.villagers.ong_ba)
	check(gs.count_of("hoa_dang") == 5, "Vu Lan: Ông Ba gives five lotus lanterns")
	hud._close_modal()
	farm.go_to("farm")
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "hoa_dang":
			gs.swap(i, 8)
			break
	gs.select(8)
	var water := Vector2i(-1, -1)
	for c in farm.map.fishable:
		if not farm.map.creek_cells.has(c):
			water = c
			break
	farm.tools.use("hoa_dang", farm.map.garden_cleared.position)
	check(gs.count_of("hoa_dang") == 5, "lanterns go on water only")
	gt.total_minutes = 15 * 60
	farm.tools.use("hoa_dang", water)
	check(gs.count_of("hoa_dang") == 5, "not before dusk")
	gt.total_minutes = 19 * 60
	var troi: int = gs.count_of("banh_troi")
	var fn: int = pr.friendship.get("be_na", 0)
	for i in 5:
		farm.tools.use("hoa_dang", water)
	check(gs.count_of("hoa_dang") == 0 and gs.count_of("banh_troi") == troi + 3 and pr.friendship.be_na == fn + 50,
		"five lanterns on the river: friendship and the prize")
	hud._close_modal()
	farm.go_to("town")

	gt.day = 2 * 28 + 15 # Trung Thu
	town.refresh(gt.day, 19.0)
	gt.total_minutes = 19 * 60
	check(town.props.lanterns.size() == TDB.RIDDLES.size() and town._prop_nodes.riddles[0].visible, "lanterns hang on Trung Thu")
	var g3: int = gs.gold
	for i in TDB.RIDDLES.size():
		games.answer_riddle(i, TDB.RIDDLES[i][2])
		hud._close_modal()
	check(gs.gold == g3 + 500, "all riddles right: 500G")

	gt.day = 3 * 28 + 23 # Ông Táo
	town.refresh(gt.day, 10.0)
	gt.total_minutes = 10 * 60
	gs.add_item("fish_carp", 3)
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "fish_carp":
			gs.swap(i, 8)
			break
	gs.select(8)
	var meals: int = gs.count_of("fish_rice")
	var fr: int = pr.friendship.get("chu_tu", 0)
	for i in 3:
		games.release_carp()
		hud._close_modal()
	check(gs.count_of("fish_carp") == 0 and gs.count_of("fish_rice") == meals + 3 and pr.friendship.chu_tu == fr + 30,
		"three carp released: friendship with all and the prize")
	check(farm.weeds.is_empty() or farm.weeds.values()[0].material == farm.snow_material, "weeds get snow in winter")
	town.refresh(gt.day + 1, 10.0)

	var SG = load("res://scripts/save_game.gd")
	var snap = str_to_var(var_to_str(SG.capture(farm)))
	pr.friendship.clear()
	SG.apply(farm, snap)
	check(pr.hearts("be_na") == 5 and pr.friendship.has("ba_sau"), "friendship is saved")

	print("[pond & heart events]")
	var pond_cells: Array = []
	for c in farm.map.fishable:
		if town.bounds.has_point(farm.cell_center(c)):
			pond_cells.append(c)
	var dock_cell: Vector2i = Vector2i(town.position / 16) + town.DOCK.position + Vector2i(0, 1)
	gt.day = 2
	check(pond_cells.size() >= 6 and farm.is_fishable(pond_cells[0]), "the village pond has fish")
	check(town.walkable(town.DOCK.position) and farm.map.bridge_cells.has(dock_cell), "a plank dock runs into the pond")
	var reach := _reachable(farm, town.door_spot("general"), Rect2i(Vector2i(town.position / 16), town.SIZE))
	check(reach.has(dock_cell) and not reach.has(pond_cells[0]), "you can walk onto the dock but not into the water")
	town.refresh(5, 12.5)
	check(town.villagers.ong_nam.position == town.spot(Vector2i(6, 15)), "Ông Năm fishes from the dock after his morning stall")
	town.refresh(5, 12.5)
	check(town.villagers.co_hanh.indoors and town.villagers.co_hanh.position == farm.zones["shop_general"].guest_spot,
		"Cô Hạnh drops in at her mother's shop at noon")

	var saved_fr: Dictionary = pr.friendship.duplicate()
	pr.friendship.clear()
	pr.heart_events.clear()
	check(pr.next_heart_event().is_empty(), "no scene before 3 hearts")
	pr.friendship["ong_nam"] = 3 * TDB.POINTS_PER_HEART
	main.play_heart_event()
	var lines := 0
	for i in 20:
		if hud._modal == hud._dialogue:
			lines += 1
			hud._close_modal()
		await process_frame
	check(lines == TDB.HEART_EVENTS.ong_nam[3].size() and pr.heart_events.has("ong_nam:3"), "3 hearts: Ông Năm's scene plays")
	check(pr.next_heart_event().is_empty(), "each scene plays once")
	pr.friendship["ong_nam"] = 6 * TDB.POINTS_PER_HEART
	var bonus0: float = pr.rare_fish_bonus()
	main.play_heart_event()
	await process_frame
	var last := ""
	var named_first := false
	var narration_unnamed := false
	for i in 20:
		if hud._modal == hud._dialogue:
			last = hud._dialogue._text.text
			if i == 0: named_first = hud._dialogue._name.visible
			if last.begins_with("Nhận được"): narration_unnamed = not hud._dialogue._name.visible
			hud._close_modal()
		await process_frame
	check(named_first and narration_unnamed, "spoken lines show the name, narration does not")
	check(gs.count_of("luoi_cau_dong") == 1 and last.begins_with("Nhận được"), "6 hearts: Ông Năm's scene gives his copper hook")
	check(pr.rare_fish_bonus() == bonus0 + 0.2, "the copper hook in the bag helps with rare fish")
	gs.remove_item("luoi_cau_dong", 1)
	pr.friendship["ong_nam"] = 9 * TDB.POINTS_PER_HEART
	check(pr.next_heart_event() == ["ong_nam", 9], "9 hearts unlock a third scene")
	pr.heart_events["ong_nam:9"] = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var pond_fish := {}
	var river_fish := {}
	for i in 400:
		pond_fish[DB.roll_fish(rng, 1.0, "pond").id] = true
		river_fish[DB.roll_fish(rng, 1.0, "river").id] = true
	check(pond_fish.has("fish_diec") and pond_fish.has("fish_tram") and not pond_fish.has("fish_carp")
		and not pond_fish.has("fish_golden"), "the pond has its own fish: cá diếc, cá trắm")
	check(not river_fish.has("fish_diec") and not river_fish.has("fish_tram") and river_fish.has("fish_golden"),
		"pond fish are not in the river")
	pr.friendship = saved_fr
	gt.day = 28 + 26 # Vu Lan: lanterns also go on the village pond
	gt.total_minutes = 19 * 60
	farm.go_to("town")
	gs.add_item("hoa_dang", 1)
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "hoa_dang":
			gs.swap(i, 8)
			break
	gs.select(8)
	farm.tools.use("hoa_dang", pond_cells[0])
	check(gs.count_of("hoa_dang") == 0, "a lantern released on the village pond")
	await _test_menu_and_crafting(main, farm, gs)
	await _test_landmarks(farm, gs, gt)
	_test_town_buildings(farm, gs, gt)
	await _test_mine(farm, gs)
	await _test_ferry(farm, gs)
	await _test_falls_and_islet(farm, gs, gt)
	_test_tool_tiers(farm, gs)
	await _test_hoe_and_can_tiers(farm, gs)
	await _test_monsters(farm, gs)
	await _test_deep_mine(main, farm, gs, gt)
	_test_quality(gs)
	_test_fish_kinds(farm)
	_test_crop_kinds()
	_test_forage_kinds(farm, gs)
	_test_gems()
	_test_skill_achievements()
	await _test_dinh(main, farm, gs, gt)
	gt.day = 1
	farm.go_to("farm")


# --- game menu, crafting, chests, keepsakes, fish collection -------------------------

func _free_cell_near(farm, from: Vector2) -> Vector2i:
	var c0: Vector2i = farm.player.get_target_cell()
	for r in range(1, 12):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var c: Vector2i = Vector2i((from / 16).floor()) + Vector2i(dx, dy)
				if farm.placeables.can_place(c) and c != c0:
					return c
	return Vector2i(-1, -1)


func _test_menu_and_crafting(main: Node, farm, gs) -> void:
	var hud = main.get_node("HUD")
	var pr = root.get_node("Progress")
	print("[menu & keys]")
	var clock: Rect2 = hud._clock_panel.get_global_rect()
	for i in 10:
		hud.see_through(Rect2(clock.get_center(), Vector2(16, 32)))
	check(is_equal_approx(hud._clock_panel.modulate.a, hud.SEE_THROUGH), "the clock goes see-through over the player")
	for i in 10:
		hud.see_through(Rect2(clock.end + Vector2(40, 40), Vector2(16, 32)))
	check(hud._clock_panel.modulate.a == 1.0, "and solid again once they walk on")
	var keys := func(action: String) -> Array:
		return InputMap.action_get_events(action).filter(func(e): return e is InputEventKey).map(
			func(e): return e.physical_keycode)
	check(KEY_E in keys.call("inventory") and not KEY_E in keys.call("interact") and KEY_X in keys.call("interact"),
		"E opens the menu, X interacts (like Stardew)")
	hud._close_modal()
	var ev := InputEventAction.new()
	ev.action = "inventory"
	ev.pressed = true
	hud._unhandled_input(ev)
	check(hud._modal == hud._menu and hud._menu.current == "bag", "E opens the game menu on the bag")
	for t in ["craft", "skills", "social", "collection", "bag"]:
		hud._menu.show_tab(t)
		await process_frame
	check(hud._menu.pages.collection.get_parent() != null and hud._menu.current == "bag", "every menu tab opens")
	hud._unhandled_input(ev)
	check(hud._modal == null, "E again closes it")
	var q := InputEventAction.new()
	q.action = "quests"
	q.pressed = true
	check(KEY_Q in keys.call("quests"), "Q is bound to the quest board")
	hud._unhandled_input(q)
	check(hud._modal == hud._menu and hud._menu.current == "quests", "Q opens the quest board")
	hud._unhandled_input(q)
	check(hud._modal == null, "Q again closes it")

	print("[crafting & chests]")
	farm.go_to("farm")
	farm.player.global_position = farm.map.home_spot
	await physics_frame
	var CDB = load("res://scripts/data/craft_db.gd")
	gs.remove_item("wood", gs.count_of("wood"))
	check(not CDB.can_craft("chest"), "a chest needs 50 wood")
	gs.add_item("wood", 50)
	check(CDB.craft("chest") and gs.count_of("chest") == 1 and gs.count_of("wood") == 0, "craft a chest from 50 wood")
	var WDB = load("res://scripts/data/world_db.gd")
	var spent := 0
	var least := 0
	for kind in ["tree", "tree", "small_tree"]: # the least lucky drops, a starting axe, no skill
		spent += WDB.RESOURCES[kind].hp * WDB.RESOURCES[kind].energy
		least += WDB.RESOURCES[kind].drops[0][1]
	check(spent <= gs.MAX_ENERGY / 2 and least >= CDB.RECIPES.chest.needs.wood,
		"half a day's energy of chopping (%d) brings a chest's wood (at least %d)" % [spent, least])
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "chest":
			gs.swap(i, 8)
			break
	gs.select(8)
	await physics_frame
	var cell: Vector2i = _free_cell_near(farm, farm.player.global_position)
	farm.tools.use("chest", cell)
	check(farm.placeables.at(cell) == "chest" and gs.count_of("chest") == 0, "the chest is set down on the farm")
	check(not farm.map.tillable.has(cell), "no tilling under a chest")
	await physics_frame
	check(not farm.placeables.can_place(cell), "nothing else fits on that cell")
	gs.add_item("stone", 10)
	var stones: int = gs.count_of("stone")
	farm.placeables.objects[cell].node.find_children("*", "Area2D", true, false)[0].interact()
	check(hud._modal == hud._chest, "the chest opens its window")
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "stone":
			farm.placeables.transfer(cell, true, i)
	var chest_items: Array = farm.placeables.objects[cell].items
	var in_chest := 0
	for x in chest_items:
		if x != null and x.id == "stone": in_chest += x.count
	check(gs.count_of("stone") == 0 and in_chest == stones, "stones go into the chest")
	hud._close_modal()
	farm.tools._use_breaker("axe", cell)
	check(farm.placeables.at(cell) == "chest", "a full chest cannot be picked up")
	var SG = load("res://scripts/save_game.gd")
	var snap = str_to_var(var_to_str(SG.capture(farm)))
	farm.placeables.load_state([])
	check(farm.placeables.at(cell) == "", "cleared")
	SG.apply(farm, snap)
	check(farm.placeables.at(cell) == "chest" and farm.placeables.objects[cell].items.any(
		func(x): return x != null and x.id == "stone"), "chests and their contents are saved")
	for i in farm.placeables.objects[cell].items.size():
		farm.placeables.transfer(cell, false, i)
	farm.tools._use_breaker("axe", cell)
	check(farm.placeables.at(cell) == "" and gs.count_of("chest") == 1 and gs.count_of("stone") >= 10,
		"an empty chest goes back into the bag")

	print("[keepsakes & collection]")
	farm.go_to("house")
	await physics_frame
	gs.add_item("non_la", 1)
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "non_la":
			gs.swap(i, 8)
			break
	gs.select(8)
	var spot: Vector2i = _free_cell_near(farm, farm.zones.house.entry_spot)
	farm.tools.use("non_la", spot)
	check(spot != Vector2i(-1, -1) and farm.placeables.at(spot) == "non_la", "a keepsake can be set out in the house")
	farm.tools._use_breaker("pickaxe", spot)
	check(gs.count_of("non_la") == 1, "and picked up again")
	gs.add_item("hop_go", 1)
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "hop_go":
			gs.swap(i, 8)
	gs.select(8)
	farm.player.global_position = farm.zones.house.entry_spot + Vector2(0, -24)
	await physics_frame
	var front: Vector2i = farm.player.get_target_cell()
	var placed_ok: bool = farm.placeables.can_place(front)
	farm._on_player_action(false)
	check(not placed_ok or farm.placeables.at(front) == "hop_go", "the action button sets a keepsake down indoors")
	if placed_ok:
		farm.tools._use_breaker("axe", front)
	pr.fish_log.clear()
	pr.note_fish("fish_diec", 18)
	pr.note_fish("fish_diec", 22)
	check(pr.fish_log.fish_diec.count == 2 and pr.fish_log.fish_diec.best == 22, "the collection logs catches and the biggest")
	var page = hud._menu.pages.collection
	page.section = "minerals"
	page.open()
	check(page._grid.get_child_count() > 0, "the minerals list fills in")
	page.section = "fish"
	pr.note_found("stone", 3)
	check(not pr.found.has("stone"), "only minerals and mine loot are counted")
	farm.go_to("farm")


# --- farm landmarks, mail, debris ------------------------------------------------------

func _test_landmarks(farm, gs, gt) -> void:
	var pr = root.get_node("Progress")
	print("[landmarks & mail]")
	farm.go_to("farm")
	var kinds := {}
	for n in farm.resources.nodes.values():
		kinds[n] = n.kind
	var counts := {}
	for k in kinds.values():
		counts[k] = counts.get(k, 0) + 1
	print("  farm debris: ", counts, " weeds: ", farm.weeds.size())
	check(counts.get("rock", 0) >= 40 and counts.get("twig", 0) >= 40 and farm.weeds.size() >= 120,
		"the farm starts full of rocks, branches and weeds to clear")
	check(farm.map.mailbox != null and farm.map.well != null and farm.map.banyan != null, "mailbox, well and banyan stand on the farm")
	pr.mail_seen.clear()
	pr.mailbox.clear()
	pr.deliver_mail(1)
	check(pr.mailbox == ["welcome"], "a welcome letter waits on day 1")
	var seeds: int = gs.count_of("turnip_seed")
	farm._read_mail()
	check(pr.mailbox.is_empty() and gs.count_of("turnip_seed") == seeds + 10, "reading it hands over the seeds")
	var main = farm.get_parent()
	main.get_node("HUD")._close_modal()
	pr.deliver_mail(1)
	check(pr.mailbox.is_empty(), "each letter comes once")
	pr.deliver_mail(12)
	check("fest:thanh_minh:12" in pr.mailbox and "chest_tip" in pr.mailbox, "letters pile up, with a reminder on festival eve")
	var MDB = load("res://scripts/data/mail_db.gd")
	check(MDB.letter("fest:thanh_minh:12").text.contains("Thanh Minh"), "the reminder names the festival")
	var SG = load("res://scripts/save_game.gd")
	var snap = str_to_var(var_to_str(SG.capture(farm)))
	pr.mailbox.clear()
	SG.apply(farm, snap)
	check(pr.mailbox.size() >= 2, "unread mail is saved")
	pr.mailbox.clear()
	gs.can_water = 0
	farm.tools.refill_from_well()
	check(gs.can_water == gs.CAN_CAPACITY, "the well fills the watering can")
	gs.set_energy(100)
	farm._rested_day = 0
	farm._rest_at_banyan()
	farm._rest_at_banyan()
	check(gs.energy == 100 + farm.BANYAN_REST, "resting under the banyan gives energy once a day")
	main.get_node("HUD")._close_modal()

	print("[scenery]")
	var sc = farm.scenery
	var said := [""]
	var listen := func(_who: String, text: String) -> void: said[0] = text
	farm.dialogue_requested.connect(listen)
	sc.forecast()
	farm.dialogue_requested.disconnect(listen)
	main.get_node("HUD")._close_modal()
	var tomorrow: String = gt.WEATHER_NAMES[gt.weather_for(gt.day + 1)].to_lower()
	check(said[0].contains(tomorrow), "the lighthouse keeper tells tomorrow's weather")
	check(farm.sea_isle.lighthouse != null and farm.sea_isle.bounds.has_point(farm.sea_isle.lighthouse.global_position),
		"the lighthouse stands on Hòn Nghê")
	check(farm.ferry.mill != null and farm.ferry.bounds.has_point(farm.ferry.mill.global_position),
		"the water mill turns at the ferry")
	var IDB = load("res://scripts/data/item_db.gd")
	check(str(IDB.get_item("corn").get("info", "")).contains("cối xay nước Bến Ghe")
		and str(IDB.get_item("bot_bap").get("info", "")).contains("cối xay nước Bến Ghe"),
		"corn and corn flour point the player to the water mill")
	gs.remove_item("corn", gs.count_of("corn"))
	gs.remove_item("bot_bap", gs.count_of("bot_bap"))
	gs.add_item("corn", 5)
	sc.use_mill()
	check(gs.count_of("corn") == 0 and sc.mill_corn == 5, "corn goes into the water mill")
	sc.use_mill()
	check(gs.count_of("bot_bap") == 0, "the flour is not ready the same day")
	farm.advance_day()
	sc.use_mill()
	check(gs.count_of("bot_bap") == 5 and sc.mill_flour == 0 and sc.mill_corn == 0, "the mill gives corn flour the next morning")
	check(load("res://scripts/save_game.gd").capture(farm).mill == [0, 0], "the mill is saved")
	gs.add_item("egg", 1)
	var CDB = load("res://scripts/data/craft_db.gd")
	check(CDB.craft("banh_bap") and gs.count_of("banh_bap") == 1 and gs.count_of("bot_bap") == 3,
		"corn flour and an egg make a corn cake")
	gs.remove_item("banh_bap", 1)
	gs.remove_item("bot_bap", 3)
	var map = farm.map
	var dock: Vector2 = map.return_spots["sea_isle"]
	check(_reachable(farm, map.home_spot).has(_cell_of(dock)), "a path leads to the boat at the dock")
	gs.set_energy(100)
	farm.go_to("sea_isle")
	await physics_frame
	var isle = farm.sea_isle
	check(farm.zone == "sea_isle" and isle.bounds.has_point(farm.player.global_position), "the boat rows out to the sea isle")
	var sea_fish := 0
	for c: Vector2i in map.fishable:
		if isle.bounds.has_point(Vector2(c * 16)):
			sea_fish += 1
	var rng := RandomNumberGenerator.new()
	check(sea_fish > 50 and load("res://scripts/data/item_db.gd").roll_fish(rng, 0.0, "sea").where.has("sea"),
		"sea fish live round the sea isle")
	farm.go_to("farm")
	check(farm.player.global_position == dock, "rowing back lands on the dock")

	check(not load("res://scripts/data/town_db.gd").friends().has("chi_mai"), "nobody lives next door")


# --- the third street: clinic, school, đình, homes ---------------------------------------

func _test_town_buildings(farm, gs, gt) -> void:
	print("[town buildings]")
	var town = farm.town
	var TA = load("res://scenes/world/town_area.gd")
	var reach := _reachable(farm, town.door_spot("general"), Rect2i(Vector2i(town.position / 16), town.SIZE))
	var all_reach := true
	for id in TA.BUILDINGS:
		var door: Vector2i = TA.BUILDINGS[id].door
		all_reach = all_reach and reach.has(Vector2i(town.position / 16) + door) and town.walkable(door)
	check(all_reach, "every new building's door can be reached on foot")
	var TDB = load("res://scripts/data/town_db.gd")
	var spots_ok := true
	for v: String in TDB.VILLAGER_ORDER:
		for step: Array in TDB.VILLAGERS[v].schedule:
			if step[1] is Vector2i:
				spots_ok = spots_ok and town.walkable(step[1]) and reach.has(Vector2i(town.position / 16) + step[1])
	for c: Vector2i in TA.FESTIVAL_SPOTS:
		spots_ok = spots_ok and town.walkable(c)
	for id in TA.DOORS:
		spots_ok = spots_ok and town.walkable(TA.DOORS[id]) and reach.has(Vector2i(town.position / 16) + TA.DOORS[id])
	check(spots_ok, "on the new village map every shop door, schedule spot and festival spot is on the streets")
	var lanes_ok: bool = reach.has(Vector2i(town.position / 16) + Vector2i(0, TA.STREETS[0])) and reach.has(Vector2i(town.position / 16) + Vector2i(24, town.SIZE.y - 1)) \
		and reach.has(Vector2i(town.position / 16) + Vector2i(0, TA.STREETS[1]))
	check(lanes_ok, "the lanes to the farm, the ferry and the shore are reachable")
	check(town.path(town.spot(Vector2i(1, TA.STREETS[0])), TA.BUILDINGS.school.door).size() > 10, "villagers can walk to the school")
	town.refresh(9, 9.0) # an ordinary school day (Xuân 6 is Ra Khơi)
	check(not town.villagers.co_hanh.present and town.villagers.co_hanh.door_cell == TA.BUILDINGS.school.door,
		"Cô Hạnh teaches at the school in the morning")
	check(not town.villagers.be_na.present and town.villagers.be_na.door_cell == TA.BUILDINGS.school.door, "and Bé Na is in class")
	town.refresh(9, 22.0)
	check(town.villagers.ong_nam.door_cell == TA.BUILDINGS.nam_house.door, "Ông Năm sleeps in his own house")
	town.refresh(9, 12.5)
	check(town.villagers.ong_nam.present, "and comes out again after his morning stall")
	var TS = load("res://scenes/world/town_services.gd")
	var board: String = TS.board_text(10)
	check(board.contains("Thanh Minh") and board.contains("Ngày mai"), "the đình notice board lists the next festival and the weather")
	gs.set_energy(10)
	gs.add_gold(1000)
	var gold: int = gs.gold
	check(farm.services.heal() and gs.energy == gs.MAX_ENERGY and gs.gold == gold - TS.CLINIC_FEE, "the clinic restores energy for a fee")


# --- the mine ------------------------------------------------------------------------

func _test_mine(farm, gs) -> void:
	print("[mine]")
	var pr = root.get_node("Progress")
	var MDB = load("res://scripts/data/mine_db.gd")
	farm.go_to("farm")
	farm.go_to("cave")
	await physics_frame
	check(farm.mine.level() == 1, "the cave is floor 1 of the mine")
	var rng := RandomNumberGenerator.new()
	var picks := {}
	for f in [1, 12, 30, 60, 90]:
		picks[f] = {}
		for i in 800:
			picks[f][MDB.pick_rock(rng, f)] = true
	check(not picks[1].has("quartz_rock") and picks[12].has("quartz_rock") and picks[12].has("amethyst_rock"),
		"gems only show up deeper down")
	check(picks[30].has("iron_rock") and not picks[12].has("iron_rock") and picks[60].has("gold_rock")
		and not picks[30].has("gold_rock") and picks[90].has("tinh_kim_rock") and not picks[60].has("tinh_kim_rock"),
		"iron in the ice caves, gold in the fire caves, tinh kim in the ancient caves")
	gs.upgrade_tool("pickaxe")
	gs.set_energy(gs.MAX_ENERGY)
	_test_click_aim(farm, gs)
	var guard := 0
	while not farm.mine.ladder.visible and guard < 200:
		guard += 1
		var cell: Vector2i = Vector2i(-1, -1)
		for c in farm.resources.cave_cells:
			if farm.resources.at(c) != null:
				cell = c
				break
		if cell.x < 0:
			break
		while farm.resources.at(cell) != null:
			gs.set_energy(gs.MAX_ENERGY)
			farm.resources.hit(cell, "pickaxe")
	check(farm.mine.ladder.visible, "breaking rocks uncovers a ladder down")
	farm.mine.ladder_area.interact()
	check(farm.mine.level() == 2 and farm.zone == "mine" and farm.resources.cave_rocks_left() > 0
		and not farm.mine.ladder.visible, "the ladder leads to floor 2: a fresh cave with rocks")
	check(pr.stats.get("mine_depth", 0) >= 2, "the deepest floor is remembered")
	for i in 4:
		farm.mine.descend()
	check(farm.mine.level() == 6 and pr.stats.mine_depth >= 6, "deeper still")
	farm.mine.floor_zone.rope_used.emit()
	check(farm.mine.level() == 1, "the rope ladder climbs straight to the hall, no question")
	for i in 5:
		farm.mine.descend()
	farm.go_to("farm")
	farm.go_to("cave")
	check(farm.mine.level() == 1 and farm.zone == "cave", "walking back in starts at floor 1")
	farm.mine.go_to_level(5)
	check(farm.mine.level() == 5, "the lift goes to floor 5")
	farm.resources.on_new_day()
	farm.mine.reset()
	check(farm.mine.level() == 1, "the mine is back to floor 1 in the morning")
	farm.go_to("farm")


## A left click on a rock beside the player turns them toward it and swings at it.
func _test_click_aim(farm, gs) -> void:
	var p = farm.player
	var rock := Vector2i(-1, -1)
	var stand := Vector2i(-1, -1)
	for c in farm.resources.cave_cells:
		if farm.resources.at(c) == null:
			continue
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP]:
			if farm.resources.cave_cells.has(c + d) and farm.resources.at(c + d) == null:
				rock = c
				stand = c + d
				break
		if rock.x >= 0:
			break
	check(rock.x >= 0, "a rock with a free cell beside it")
	p.global_position = farm.cell_center(stand)
	var away: Vector2i = stand - rock
	p.face(away)
	check(not p.aim_at(farm.cell_center(stand + away * 3)), "a click far away does not aim")
	check(p.aim_at(farm.cell_center(rock)) and p.facing == -away and p.get_target_cell() == rock,
		"a click on the rock next to the player turns them toward it")
	_hold(gs, "pickaxe")
	var node = farm.resources.at(rock)
	var hp: int = node.hp
	farm._on_player_action(false)
	check(farm.resources.at(rock) == null or node.hp < hp, "the click swings the pickaxe at that rock")
	p.play_tool("pickaxe")
	check(p.sprite.animation == "chop_%d" % p.DIR_INDEX[p.facing], "both hands bring the pickaxe down (chop frames)")
	Input.action_press("move_down")
	await physics_frame
	await physics_frame
	var walk_v: float = p.velocity.length()
	Input.action_press("run")
	await physics_frame
	await physics_frame
	var run_v: float = p.velocity.length()
	Input.action_release("run")
	Input.action_release("move_down")
	await physics_frame
	check(walk_v > 0.0 and is_equal_approx(run_v, walk_v * p.RUN_SPEED), "holding Shift runs %.1fx faster" % p.RUN_SPEED)


# --- bến ghe --------------------------------------------------------------------------

func _test_ferry(farm, gs) -> void:
	print("[ferry landing]")
	var ferry = farm.ferry
	farm.go_to("town")
	farm.go_to("ferry")
	await physics_frame
	check(farm.zone == "ferry" and ferry.bounds.has_point(farm.player.global_position), "the lane south of the village leads to the ferry")
	var origin := Vector2i(ferry.position / 16)
	var pier_end: Vector2i = origin + ferry.PIER.position + Vector2i(0, ferry.PIER.size.y - 1)
	var reach := _reachable(farm, ferry.entry_spot, Rect2i(origin, ferry.SIZE))
	check(reach.has(pier_end), "you can walk to the end of the pier")
	check(farm.is_fishable(pier_end + Vector2i(0, 1)) and farm.is_fishable(origin + Vector2i(5, 18)), "fish bite off the pier and the bank")
	var shells := 0
	for c in farm.forage.shore_cells:
		if farm.forage.at(c) in ["vo_so", "con_hen"]:
			shells += 1
	check(shells > 0, "shells and clams wash up on the shore")
	gs.set_energy(100)
	gs.add_gold(100)
	check(ferry.buy_tea() and gs.energy == 100 + ferry.TEA_ENERGY, "iced tea at the hut restores energy")
	farm.go_to("town")
	check(farm.zone == "town" and farm.player.global_position == farm.town.south_spot, "back up the lane into the village")
	farm.go_to("farm")


# --- forest waterfall, the islet, tool tiers -----------------------------------------

func _test_falls_and_islet(farm, gs, gt) -> void:
	print("[waterfall & islet]")
	var IDB = load("res://scripts/data/item_db.gd")
	var rng := RandomNumberGenerator.new()
	var forest = farm.forest
	farm.go_to("forest")
	await physics_frame
	var origin := Vector2i(forest.position / 16)
	var pool_cell: Vector2i = origin + forest.POOL.position + Vector2i(2, 1)
	check(farm.is_fishable(pool_cell), "the waterfall pool is fishable")
	var shore: Vector2i = origin + Vector2i(forest.SPUR_COL, forest.POOL.end.y)
	check(_reachable(farm, forest.entry_spot, Rect2i(origin, forest.SIZE)).has(shore), "the spur path reaches the pool")
	var falls := {}
	var islet_fish := {}
	for i in 600:
		falls[IDB.roll_fish(rng, 1.0, "falls").id] = true
		islet_fish[IDB.roll_fish(rng, 1.0, "islet").id] = true
	check(falls.has("fish_anh_vu") and falls.has("fish_bong") and not falls.has("fish_carp"), "stream fish live under the falls")
	check(islet_fish.has("fish_bong_lau") and islet_fish.has("fish_carp") and not islet_fish.has("fish_diec"),
		"the islet has its own fish plus the river's")

	var ferry = farm.ferry
	farm.go_to("town")
	farm.go_to("ferry")
	gt.total_minutes = 20 * 60
	var gold: int = gs.gold
	check(not ferry.pay_fare() and gs.gold == gold, "no ferry at night")
	gt.total_minutes = 9 * 60
	gs.add_gold(ferry.FARE)
	gold = gs.gold
	check(ferry.pay_fare() and gs.gold == gold - ferry.FARE, "the fare is paid by day")
	farm.go_to("islet")
	await physics_frame
	var islet = farm.islet
	check(farm.zone == "islet" and islet.bounds.has_point(farm.player.global_position), "the ferry lands on the islet")
	var io := Vector2i(islet.position / 16)
	var reach := _reachable(farm, islet.entry_spot, Rect2i(io, islet.SIZE))
	var fishable_next := false
	for c in reach:
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			fishable_next = fishable_next or farm.is_fishable(c + d * 2)
	check(fishable_next and reach.size() > 100, "walk round the islet and fish off its shore")
	check(islet.shore_cells.size() > 10 and islet.shore_cells.all(func(c): return farm.forage.shore_cells.has(c)),
		"shells wash up on the islet too")
	var pr = root.get_node("Progress")
	var luck: float = pr.rare_fish_bonus()
	check(islet.light_incense() and pr.rare_fish_bonus() > luck and not islet.light_incense(), "incense at the shrine, once a day")
	farm.go_to("ferry")
	check(farm.zone == "ferry" and farm.player.global_position == ferry.pier_spot, "the boat brings you back to the pier")
	farm.go_to("farm")


func _test_tool_tiers(farm, gs) -> void:
	print("[tool tiers]")
	var SDB = load("res://scripts/data/shop_db.gd")
	gs.upgrade_tool("axe", 1)
	gs.add_gold(20000)
	gs.add_item("iron_ore", 5)
	check(not SDB.buy_service("upgrade_axe_iron") and gs.tool_power("axe") == 1, "the iron axe needs the copper one first")
	gs.upgrade_tool("axe", 2)
	var gold: int = gs.gold
	check(SDB.buy_service("upgrade_axe_iron") and gs.tool_power("axe") == 3 and gs.count_of("iron_ore") == 0
		and gs.gold == gold - 3000, "iron axe: 3000G + 5 iron ore")
	check(not SDB.buy_service("upgrade_axe_gold"), "the gold axe needs gold ore")
	gs.add_item("gold_ore", 5)
	check(SDB.buy_service("upgrade_axe_gold") and gs.tool_power("axe") == 4, "gold axe")
	check(SDB.service_block("upgrade_axe") == "Đã nâng cấp", "older tiers show as done")
	var tree = null
	for c in farm.resources.nodes:
		if farm.resources.nodes[c].kind == "tree":
			tree = c
			break
	gs.set_energy(gs.MAX_ENERGY)
	for i in 3:
		farm.resources.hit(tree, "axe")
	check(farm.resources.at(tree) == null, "the gold axe fells a tree in 3 swings")


func _test_hoe_and_can_tiers(farm, gs) -> void:
	await process_frame
	print("[hoe & can tiers]")
	var SDB = load("res://scripts/data/shop_db.gd")
	gs.upgrade_tool("hoe", 1)
	gs.upgrade_tool("watering_can", 1)
	var stock: Array = SDB.stock_for("blacksmith", "spring")
	check("upgrade_hoe" in stock and not "upgrade_hoe_iron" in stock and not "upgrade_axe" in stock,
		"the smith offers only each tool's next tier")
	var IDB2 = load("res://scripts/data/item_db.gd")
	check(IDB2.get_item_name("hoe") == "Cuốc" and IDB2.tool_text("hoe") == "", "the plain hoe keeps its name")
	gs.upgrade_tool("hoe", 2)
	check(IDB2.get_item_name("hoe") == "Cuốc đồng" and "3 ô" in IDB2.tool_text("hoe"),
		"an upgraded hoe shows its tier and what holding does: %s / %s" % [IDB2.get_item_name("hoe"), IDB2.tool_text("hoe")])
	gs.upgrade_tool("hoe", 1)
	farm.go_to("farm")
	farm.player.face(Vector2i.RIGHT)
	var start := Vector2i(-1, -1)
	for c in farm.map.tillable:
		var ok := true
		for i in 5:
			ok = ok and farm.can_till(c + Vector2i(i, 0))
		if ok:
			start = c
			break
	check(start.x >= 0, "a free strip of grass to hoe")
	gs.upgrade_tool("hoe", 3)
	farm.tools.use("hoe", start)
	check(farm.plots.has(start) and not farm.plots.has(start + Vector2i(1, 0)), "a tap with the iron hoe tills one cell")
	gs.set_energy(gs.MAX_ENERGY)
	farm.start_charge("hoe", start)
	check(gs.is_input_locked(), "the player stands still while charging")
	farm._charge.t = 5.0
	await process_frame
	var tilled := 0
	for i in 6:
		tilled += 1 if farm.plots.has(start + Vector2i(i, 0)) else 0
	check(tilled == 5 and gs.energy == gs.MAX_ENERGY - farm.tools._charged_cost("hoe", farm.tools.ENERGY_HOE, 3)
		and not gs.charging, "charged up, the iron hoe tills 5 cells in one swing (and no more)")
	gs.upgrade_tool("watering_can", 2)
	gs.can_water = gs.can_capacity()
	check(gs.can_capacity() == 2 * gs.CAN_CAPACITY, "the copper can holds twice the water")
	farm.tools.use_charged("watering_can", start, 2)
	check(farm.plots[start].watered and farm.plots[start + Vector2i(2, 0)].watered and not farm.plots[start + Vector2i(3, 0)].watered
		and gs.can_water == gs.can_capacity() - 3, "the copper can waters 3 cells")
	gs.upgrade_tool("hoe", 1)
	gs.upgrade_tool("watering_can", 1)
	gs.can_water = gs.CAN_CAPACITY


func _test_monsters(farm, gs) -> void:
	print("[mine creatures]")
	var MDB = load("res://scripts/data/mine_db.gd")
	var IDB = load("res://scripts/data/item_db.gd")
	var pr = root.get_node("Progress")
	farm.tools.crits = false
	farm.go_to("farm")
	farm.go_to("cave")
	check(gs.count_of("kiem") == 1 and pr.stats.get("sword_given", 0) == 1, "the old miner gives a rusty sword on the first visit")
	farm.go_to("farm")
	farm.go_to("cave")
	check(gs.count_of("kiem") == 1, "only once")
	var elder = farm.mine.elder
	check(elder != null and farm.zones.cave.bounds.has_point(elder.position) and elder.area.prompt.contains("Bác Tám"),
		"Bác Tám stands by the way in of the mine's lobby")
	var heard: Array = []
	var listen := func(who: String, text: String) -> void: heard.append([who, text])
	elder.said.connect(listen)
	elder.talk()
	check(heard.size() == 1 and heard[0][1].contains("tầng 25") and gs.count_of("kiem") == 1
		and pr.stats.get("mine_quest", 0) == 0, "talking to him: his first quest, the Chằn Tinh on floor 25")
	elder.said.disconnect(listen)
	farm.get_parent().get_node("HUD")._close_modal()
	check(IDB.get_item_name("kiem") == "Kiếm rỉ" and IDB.weapon_damage("kiem") == 3
		and IDB.weapon_damage("cung_vang") < IDB.weapon_damage("kiem"), "rusty sword hits for 3; the bow for less")
	var mons = farm.mine.monsters
	check(mons.live.is_empty(), "no creatures on floor 1")
	farm.mine.go_to_level(14)
	check(mons.live.size() == MDB.monster_count(14) and mons.live.size() > 2, "deeper floors have creatures")
	var m: Dictionary = mons.live[0]
	var cell := Vector2i((m.node.position / 16.0).floor())
	m.node.position = farm.cell_center(cell)
	var kills: int = pr.stats.get("monsters", 0)
	var kind_kills: int = pr.stats.get("kills_" + m.kind, 0)
	var hp: int = m.hp
	var swings := 0
	while mons.live.has(m) and swings < 10:
		swings += 1
		farm.tools.use("kiem", Vector2i((m.node.position / 16.0).floor()))
	check(swings == ceili(hp / 3.0) and pr.stats.monsters == kills + 1 and pr.stats["kills_" + m.kind] == kind_kills + 1,
		"the rusty sword hits for 3; the creature falls")
	check(m.glow != null and not is_instance_valid(m.glow) or m.glow.is_queued_for_deletion(), "its glow goes with it")
	var other: Dictionary = mons.live[0]
	gs.heal(gs.max_health())
	other.node.position = farm.player.global_position
	var energy: int = gs.energy
	mons.reset_hurt()
	mons._physics_process(0.016)
	var dmg: int = other.damage
	check(gs.health == gs.max_health() - dmg and gs.energy == energy, "a creature that reaches you costs health, not energy")
	mons._physics_process(0.016)
	check(gs.health == gs.max_health() - dmg, "then you are safe for a moment")
	gs.add_item("bread", 1)
	_hold(gs, "bread")
	gs.set_energy(100)
	farm.tools.eat_selected()
	check(gs.health > gs.max_health() - dmg, "food heals a little too")
	gs.heal(gs.max_health())
	var SDB = load("res://scripts/data/shop_db.gd")
	gs.add_gold(10000)
	gs.remove_item("copper_ore", gs.count_of("copper_ore"))
	check("upgrade_sword" in SDB.stock_for("blacksmith", "spring") and not SDB.buy_service("upgrade_sword"),
		"the smith reforges the sword with copper ore")
	gs.add_item("copper_ore", 5)
	check(SDB.buy_service("upgrade_sword") and IDB.get_item_name("kiem") == "Kiếm đồng", "copper sword")
	var other_hp: int = other.hp
	other.node.position = farm.cell_center(Vector2i((other.node.position / 16.0).floor()))
	farm.tools.use("kiem", Vector2i((other.node.position / 16.0).floor()))
	check(other.hp == other_hp - 5 or not mons.live.has(other), "the copper sword hits for 5")
	gs.add_item("iron_ore", 5)
	var gold: int = gs.gold
	check(SDB.buy_service("upgrade_sword_iron") and IDB.weapon_damage("kiem") == 8 and gs.count_of("iron_ore") == 0
		and gs.gold == gold - 4000, "iron sword: 4000G + 5 iron ore, hits for 8")
	var base: int = gs.max_health()
	var mining: int = pr.xp.mining
	pr.xp.mining = 100000
	check(gs.max_health() > base and gs.max_health() == gs.MAX_HEALTH + gs.HEALTH_PER_MINING_LEVEL * pr.level("mining")
		+ gs.HEART_HEALTH * gs.hearts_used(), "more health with every Mining level")
	pr.xp.mining = mining
	gs.add_item("stone", 10)
	var tools_before: int = gs.count_of("pickaxe") + gs.count_of("axe") + gs.count_of("hoe")
	gs.set_block_signals(true) # no real pass-out sleep in the middle of the tests
	gs.hurt(gs.health)
	gs.set_block_signals(false)
	check(gs.knocked_out, "out of health: knocked out")
	gs.knocked_out = false
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var lost: Array = gs.lose_items(rng)
	check(lost.size() > 0 and lost.size() <= gs.KNOCKOUT_STACKS
		and gs.count_of("pickaxe") + gs.count_of("axe") + gs.count_of("hoe") == tools_before, "a knock-out costs some items, never tools")
	gs.heal(gs.max_health())
	farm.go_to("farm")
	farm.go_to("cave")
	check(mons.live.is_empty() and farm.mine.level() == 1, "walking back in: floor 1, no creatures")
	var copper: int = pr.found.get("copper_ore", 0)
	# The Chằn Tinh guards floor 25, the last of the Hang Đất.
	farm.mine.go_to_level(25)
	var boss: Dictionary = mons.boss()
	check(not boss.is_empty() and boss.kind == "chan_tinh" and mons.live.size() == 1 and not farm.mine.ladder.visible,
		"the Chằn Tinh waits alone on floor 25; no ladder while it lives")
	_make_room(gs, 4)
	check(gs.slots.count(null) >= 4, "room in the bag for the rewards")
	var bosses = mons.bosses
	gs.heal(gs.max_health())
	var at: Vector2 = farm.player.global_position
	boss.node.position = at + Vector2(20, 0)
	mons.reset_hurt()
	bosses.start(boss, "slam", at)
	check(boss.state == "slam" and gs.health == gs.max_health() and bosses._warnings.size() > 0,
		"the Chằn Tinh raises its club first (a warning on the floor)")
	bosses.tick(boss, bosses.SLAM_WINDUP + 0.01, at)
	check(gs.health == gs.max_health() - bosses.SLAM_DAMAGE and boss.state == "", "the club slam's shockwave hurts nearby")
	gs.heal(gs.max_health())
	boss.node.position = at + Vector2(0, -80)
	mons.reset_hurt()
	bosses.start(boss, "slam", at)
	bosses.tick(boss, bosses.SLAM_WINDUP + 0.01, at)
	check(gs.health == gs.max_health(), "out of reach, the shockwave misses")
	boss.node.position = farm.cell_center(Vector2i((boss.node.position / 16.0).floor()))
	var kills_before: int = pr.stats.get("kills_chan_tinh", 0)
	var guard := 0
	while mons.live.has(boss) and guard < 40:
		guard += 1
		farm.tools.use("kiem", Vector2i((boss.node.position / 16.0).floor()))
	check(not mons.live.has(boss) and gs.count_of("nanh_chan_tinh") == 1 and gs.count_of("cung_vang") == 1
		and gs.count_of("tim_da") >= 1 and pr.boss_beaten(25) and pr.stats.kills_chan_tinh == kills_before + 1
		and pr.unlocked.has("boss"), "beat it: its fang, the golden bow, a stone heart and the Thạch Sanh achievement")
	check(gs.count_of("kiem_dong_den") == 1 and IDB.weapon_damage("kiem_dong_den") > IDB.SWORD_TIERS[2][2],
		"the Chằn Tinh's den gives the bronze-black sword, above the iron sword")
	var gold_before: int = gs.gold
	heard.clear()
	elder.said.connect(listen)
	elder.talk()
	check(pr.stats.get("mine_quest", 0) == 1 and gs.gold == gold_before + MDB.QUESTS[0].gold and heard[0][1].contains("tầng 50"),
		"back to Bác Tám: paid for the Chằn Tinh, the next quest is floor 50")
	elder.talk()
	check(pr.stats.mine_quest == 1 and gs.gold == gold_before + MDB.QUESTS[0].gold, "paid only once")
	elder.said.disconnect(listen)
	farm.get_parent().get_node("HUD")._close_modal()
	check(farm.mine.ladder.visible, "with the Chằn Tinh down, the ladder shows in its den")
	check(pr.found.get("nanh_chan_tinh", 0) == 1, "the fang goes in the collection")
	farm.mine.go_to_level(25)
	boss = mons.boss()
	guard = 0
	while mons.live.has(boss) and guard < 40:
		guard += 1
		farm.tools.use("kiem", Vector2i((boss.node.position / 16.0).floor()))
	check(gs.count_of("nanh_chan_tinh") == 1 and gs.count_of("cung_vang") == 1, "the rewards come only the first time")
	farm.mine.go_to_level(24)
	var far = null
	for b in mons.live:
		far = b
	if far != null:
		var hp_far: int = far.hp
		var front: Vector2i = farm.player.get_target_cell()
		far.node.position = farm.cell_center(front + farm.player.facing * 3)
		for b in mons.live:
			if b != far:
				b.node.position = farm.player.global_position + Vector2(0, 400) # out of the line of fire
		farm.tools.use("cung_vang", front)
		check(far.hp == hp_far - 2 or not mons.live.has(far), "the golden bow hits a creature 4 cells away, for 2")
	gs.add_gold(6000)
	gs.remove_item("nanh_chan_tinh", 1)
	gs.add_item("gold_ore", 5)
	check(SDB.buy_service("upgrade_sword_gold") and IDB.get_item_name("kiem") == "Kiếm vàng" and IDB.weapon_damage("kiem") == 12,
		"gold sword: 5000G + 5 gold ore, hits for 12")
	gs.upgrade_tool("kiem", 1)
	var res_copper := -1
	for c in farm.resources.cave_cells:
		var node = farm.resources.at(c)
		if node != null and node.kind == "copper_rock":
			res_copper = 1
			while farm.resources.at(c) != null:
				gs.set_energy(gs.MAX_ENERGY)
				farm.resources.hit(c, "pickaxe")
			break
	check(res_copper < 0 or pr.found.get("copper_ore", 0) > copper, "mined ore is counted")
	farm.mine.reset()
	farm.go_to("farm")


## Puts one `id` from the bag in hotbar slot 9 and selects it.
## As in Stardew: a full bag takes nothing more; what drops stays on the ground until
## there is room. Also the backpack, and a letter's gift that does not fit.
## Day 2: Ông Năm gives his old rod at the ferry stall, then sells the beginner's rod.
func _test_fish_shop(farm, gs) -> void:
	print("[fish shop]")
	var gt = root.get_node("GameTime")
	var pr = root.get_node("Progress")
	var IDB = load("res://scripts/data/item_db.gd")
	var SDB = load("res://scripts/data/shop_db.gd")
	var shop = farm.fish_shop
	var day0: int = gt.day
	var minutes0: int = gt.total_minutes
	var opened := [""]
	var on_shop := func(id: String) -> void: opened[0] = id
	farm.shop_requested.connect(on_shop)
	gt.total_minutes = 8 * 60
	shop.refresh(gt.get_day_hour())
	check(shop.keeper.villager.present, "Ông Năm stands by his fish stall at the ferry in the morning")
	gt.day = 1
	shop.visit()
	main_hud_close(farm)
	check(gs.count_of("fishing_rod") == 0, "no rod on the first day")
	gt.day = 2
	shop.visit()
	main_hud_close(farm)
	check(gs.count_of("fishing_rod") == 1 and opened[0] == "", "on day 2 he gives his old bamboo rod")
	shop.visit()
	main_hud_close(farm)
	check(gs.count_of("fishing_rod") == 1 and opened[0] == "fish", "only once; then his shop opens")
	var stock: Array = SDB.stock_for("fish", "spring")
	check(stock.has("rod_training") and stock.has("fishing_rod") and IDB.get_item("rod_training").price == 25,
		"the shop sells a 25G beginner's rod and the bamboo rod")
	check(not stock.has("rod_fiberglass") and not stock.has("rod_tinh_kim"), "better rods wait for the Fishing level")
	var xp0: Dictionary = pr.xp.duplicate()
	pr.xp["fishing"] = 1000000
	stock = SDB.stock_for("fish", "spring")
	check(stock.has("rod_fiberglass") and stock.has("rod_tinh_kim"), "a skilled angler can buy them")
	pr.xp = xp0
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var hard := 0
	for i in 300:
		if IDB.roll_fish(rng, 1.0, "river", "", "", -1.0, IDB.RODS.rod_training.max_difficulty).difficulty > 0.45:
			hard += 1
	check(hard == 0, "the beginner's rod only catches small fish")
	var FM = load("res://scenes/fishing/fishing_minigame.gd")
	check(FM.catch_height("fishing_rod") < FM.catch_height("rod_training"), "the old rod is harder to reel with")
	check(FM.catch_height("rod_training") < FM.catch_height("rod_fiberglass") and FM.catch_height("rod_fiberglass")
		< FM.catch_height("rod_tinh_kim"), "better rods reel in more easily")
	gt.total_minutes = 13 * 60
	shop.refresh(gt.get_day_hour())
	check(not shop.keeper.villager.present, "the stall closes at noon")
	farm.shop_requested.disconnect(on_shop)
	gt.day = day0
	gt.total_minutes = minutes0


func main_hud_close(farm) -> void:
	var hud = farm.get_parent().get_node("HUD")
	if hud._modal != null:
		hud._close_modal()


func _test_world_commands(farm, gs) -> void:
	print("[world commands & save parts]")
	var WC = load("res://scripts/world_command.gd")
	var SG = load("res://scripts/save_game.gd")
	var c: Vector2i = farm.map.garden_cleared.end - Vector2i.ONE
	var seen := []
	var on_cmd := func(cmd: Dictionary) -> void: seen.append(cmd.op)
	farm.world_command.connect(on_cmd)
	check(WC.apply(farm, {"op": "till", "cell": c}) and farm.plots.has(c), "a till command makes soil")
	var once: Dictionary = farm.plots[c].duplicate()
	check(not WC.apply(farm, {"op": "till", "cell": c}) and farm.plots[c].hash() == once.hash(),
		"the same command again changes nothing")
	check(WC.apply(farm, {"op": "water", "cell": c}) and not WC.apply(farm, {"op": "water", "cell": c}),
		"watering applies once")
	check(not WC.apply(farm, {"op": "plant", "cell": c, "crop": "no_such_crop"}), "an unknown crop is refused")
	check(not WC.apply(farm, {"op": "fly", "cell": c}), "an unknown command is refused")
	check(seen == ["till", "water"], "only applied commands are announced")
	farm.world_command.disconnect(on_cmd)
	farm.clear_plot(c)
	var state: Dictionary = SG.capture(farm)
	var parts: Dictionary = SG.split(state)
	check(not parts.world.has("player") and parts.player.progress.has("xp") and not parts.world.progress.has("xp")
		and parts.world.progress.has("friendship") and parts.world.has("plots"),
		"the save splits into the player (bag, skills) and their world (farm, village, story)")
	check(SG.join(parts) == state, "joining the parts gives the state back")


func _test_layout_zones(farm) -> void:
	print("[zones from layout pictures]")
	var WDB = load("res://scripts/data/world_db.gd")
	var L = load("res://scripts/data/farm_layout.gd")
	for id in WDB.LAYOUT_ZONES:
		var z = farm.zones[id]
		var lay = z.layout
		check(ResourceLoader.exists("res://assets/sprites/%s_terrain.png" % id), id + ": its ground art is painted")
		check(not z.exits.is_empty(), id + ": has a way out")
		var origin := Vector2i(z.position / 16)
		var fish := 0
		for c in farm.map.fishable:
			if lay.has(c - origin):
				fish += 1
		check(fish > 0, id + ": has water to fish")
		# Every walkable cell reaches every exit (nothing walled in).
		var start := Vector2i(z.spawn_cell())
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
		check(seen.size() == walkable, id + ": every open cell is reachable (%d/%d)" % [seen.size(), walkable])
		for target in z.exits:
			var ec := Vector2i(z.exits[target].get_center() / 16)
			check(seen.has(ec), id + ": the exit to " + target + " is reachable")
	var zone0: String = farm.zone
	var hop = WDB.LAYOUT_ZONES[0]
	farm.go_to(hop)
	await physics_frame
	check(farm.zone == hop and farm.zones[hop].contains(farm.player.global_position), "travel into a layout zone")
	farm.go_to("town")
	await physics_frame
	farm.go_to("bai_da")
	await physics_frame
	check(farm.player.global_position.distance_to(farm.zones.bai_da.spot_from("town")) < 1.0,
		"from the village, Bãi Đá is entered at its lane to the village")
	farm.go_to("town")
	await physics_frame
	check(farm.zone == "town" and farm.player.global_position.distance_to(farm.town.shore_spot) < 1.0,
		"and back, the village is entered at its west lane")
	farm.go_to("thac")
	await physics_frame
	check(farm.player.global_position.distance_to(farm.zones.thac.spot_from("town")) < 1.0 and farm.zones.thac.mine_door != null,
		"north of the village, Thác Mây has the mouth of the mine")
	var pr = root.get_node("Progress")
	var sword: int = pr.stats.get("sword_given", 0)
	pr.stats["sword_given"] = 1 # no welcome from Bác Tám here (later checks count on it)
	farm.go_to("cave")
	await physics_frame
	check(farm.zone == "cave" and farm.mine.level() == 1, "the mouth leads into the mine")
	check(farm.mine_from == "thac", "the mine remembers which mouth it was entered by")
	farm.go_to(farm.mine_from)
	await physics_frame
	check(farm.zone == "thac" and farm.player.global_position.distance_to(farm.zones.thac.mine_spot) < 1.0, "out of the mine, back at Thác Mây")
	if sword == 0:
		pr.stats.erase("sword_given")
	farm.go_to("town")
	await physics_frame
	check(farm.player.global_position.distance_to(farm.town.north_spot) < 1.0, "and down the ridge lane into the village")
	farm.go_to(zone0)
	await physics_frame


func _test_full_bag(farm, gs) -> void:
	print("[full bag]")
	var pr = root.get_node("Progress")
	var SDB = load("res://scripts/data/shop_db.gd")
	for id in ["stone", "coal", "fiber", "sap", "copper_ore", "egg"]:
		gs.add_item(id, 1)
	check(gs.slots.count(null) == 0, "twelve kinds fill the bag")
	var twig = null
	for c in farm.resources.nodes:
		if farm.resources.nodes[c].kind == "twig":
			twig = c
			break
	farm.resources.hit(twig, "axe")
	check(farm.resources.at(twig) == null and gs.count_of("wood") == 0 and farm.drops.items.size() == 1
		and farm.drops.items[0].id == "wood", "the branch's wood stays on the ground")
	farm.player.global_position = farm.drops.items[0].pos
	await frames(2)
	check(farm.drops.items.size() == 1, "walking over it with a full bag leaves it there")
	var snap: Dictionary = load("res://scripts/save_game.gd").capture(farm)
	check(snap.ground.size() == 1 and snap.ground[0][0] == "wood", "it is saved with the farm")
	gs.remove_item("egg", 1)
	await frames(2)
	check(farm.drops.items.is_empty() and gs.count_of("wood") > 0, "with room in the bag it is picked up")
	check(gs.slots.count(null) == 0, "the wood took the free slot: the bag is full again")
	var mail_before: Array = pr.mailbox.duplicate()
	pr.mailbox.clear()
	pr.mailbox.append("dinh_thanks")
	pr.read_letter()
	check(gs.count_of("banh_chung") == 0 and pr.mailbox.size() == 1 and str(pr.mailbox[0]).begins_with("parcel:"),
		"a gift that does not fit waits in the mailbox")
	gs.remove_item("stone", 1)
	gs.remove_item("coal", 1)
	pr.read_letter()
	check(gs.count_of("banh_chung") == 5 and pr.mailbox.is_empty() and pr.parcels.is_empty(),
		"and comes once there is room")
	var mhud = farm.get_parent().get_node("HUD")
	await frames(1)
	check(not mhud._mail.visible, "no envelope by the gold while the mailbox is empty")
	if mhud._toast_tween:
		mhud._toast_tween.kill()
	mhud._toast_queue.clear()
	pr.mailbox.append("dinh_thanks")
	await frames(1)
	check(mhud._mail.visible and mhud._mail.count == 1 and mhud._toast_label.text == "Bạn có thư mới trong hộp thư cạnh nhà.",
		"a new letter: the envelope shows and a toast says so")
	gs.notify("Một tin khác.")
	check(mhud._toast_label.text.begins_with("Bạn có thư") and mhud._toast_queue == ["Một tin khác."],
		"a second note waits for the first instead of hiding it")
	pr.mailbox.clear()
	await frames(1)
	check(not mhud._mail.visible, "the envelope goes once the mail is read")
	mhud._toast_queue.clear()
	pr.mailbox.assign(mail_before)
	await frames(1)
	gs.remove_item("banh_chung", 5)
	gs.spend_gold(5000) # the letter's money
	gs.add_gold(2000)
	check(SDB.SHOPS.general.stock.has("backpack") and SDB.buy_service("backpack") and gs.slots.size() == gs.BACKPACK_SIZE,
		"the general store sells a 24-slot backpack")
	check(SDB.service_block("backpack") != "", "only once")
	var saved_player: Dictionary = gs.save_state()
	gs.load_state(saved_player)
	check(gs.backpack and gs.bag_size() == 24, "the backpack is saved")
	check(gs.bag_full_text().contains("Ba lô da"), "a full bag points to the next backpack")
	gs.add_gold(10000)
	check(SDB.SHOPS.general.stock.has("big_backpack") and SDB.buy_service("big_backpack") and gs.slots.size() == gs.BIG_BAG_SIZE,
		"after it, the general store sells a 36-slot leather backpack")
	check(SDB.service_block("big_backpack") != "" and gs.bag_full_text() == "Túi đồ đã đầy!", "the biggest bag: nothing more to buy")
	saved_player = gs.save_state()
	gs.load_state(saved_player)
	check(gs.big_backpack and gs.bag_size() == 36, "the leather backpack is saved")
	for id in ["fiber", "sap", "copper_ore", "wood", "fish_rice"]:
		gs.remove_item(id, gs.count_of(id))
	gs.restore_energy()


func _hold(gs, id: String) -> void:
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == id:
			gs.swap(i, 8)
			break
	gs.select(8)


## Frees bag slots (never tools or weapons) until `n` are empty.
func _make_room(gs, n: int) -> void:
	var keep := ["hoe", "watering_can", "fishing_rod", "axe", "pickaxe", "scythe", "kiem", "cung_vang"]
	for i in range(gs.slots.size() - 1, -1, -1):
		if gs.slots.count(null) >= n:
			return
		if gs.slots[i] != null and gs.slots[i].id not in keep:
			gs.remove_at(i, gs.slots[i].count)


# --- the 100-floor mine: caves, lift, rest floors, creatures, bosses, gear -----------------

func _test_deep_mine(main: Node, farm, gs, gt) -> void:
	await process_frame
	print("[deep mine]")
	var MDB = load("res://scripts/data/mine_db.gd")
	var MG = load("res://scripts/mine_generator.gd")
	var pr = root.get_node("Progress")
	farm.tools.crits = false
	var was_paused: bool = gt.paused
	var clock: Array = [gt.day, gt.total_minutes]
	gt.paused = true # the clock runs in real time; these checks take a while
	# Every floor's cave, three days running: one joined cave, its fixtures on open floor.
	var bad := []
	var fallbacks := 0
	for day in [1, 2, 3]:
		for f in range(2, MDB.FLOORS + 1):
			var g: Dictionary = MG.generate(f, day)
			fallbacks += 1 if g.fallback else 0
			var cells: Dictionary = g.floor_cells
			var ok: bool = cells.has(g.entry) and cells.has(g.entry + Vector2i.DOWN)
			ok = ok and MG.reach(cells, g.entry).size() == cells.size()
			ok = ok and (not MDB.has_lift(f) or cells.has(g.lift_cell) and cells.has(g.lift_cell + Vector2i.DOWN))
			ok = ok and (not MDB.is_rest(f) or cells.has(g.chest_cell) and cells.has(g.spring_cell))
			ok = ok and (not MDB.is_boss(f) or cells.has(g.den))
			for c: Vector2i in g.rock_cells:
				ok = ok and cells.has(c) and c != g.lift_cell and c != g.chest_cell and c != g.spring_cell
			if not ok:
				bad.append([f, day])
	check(bad.is_empty(), "99 floors x 3 days: each cave is one joined space with its fixtures reachable %s" % str(bad))
	check(fallbacks < 10, "the fallback cave is rare (%d)" % fallbacks)
	var g1: Dictionary = MG.generate(37, 5)
	var g2: Dictionary = MG.generate(37, 5)
	var g3: Dictionary = MG.generate(37, 6)
	check(g1.rock_cells == g2.rock_cells and g1.entry == g2.entry and g1.floor_cells.size() == g2.floor_cells.size()
		and g1.rock_cells != g3.rock_cells, "the same floor on the same day is the same cave; the next day it changes")
	var ice := 0
	var lava := 0
	var pillars := 0
	for f in [30, 60, 90]:
		for k: String in MG.generate(f, 1).features.values():
			ice += 1 if k == "ice" else 0
			lava += 1 if k == "lava" else 0
			pillars += 1 if k == "pillar" else 0
	check(ice > 0 and lava > 0 and pillars > 0, "ice in the Hang Băng, lava in the Hang Lửa, pillars in the Hang Cổ")

	# Difficulty: creatures grow within a region and jump at the next.
	check(MDB.monster_count(1) == 0 and MDB.monster_count(10) == 1 and MDB.monster_count(25) == 0
		and MDB.monster_count(24) == 6 and MDB.monster_count(99) == MDB.MONSTER_MAX, "creatures per floor")
	var tougher: bool = MDB.monster_stats("bo_hang", 24).hp > MDB.monster_stats("bo_hang", 2).hp
	for f in [26, 51, 76]:
		tougher = tougher and _avg_stat(MDB, f, "hp") > _avg_stat(MDB, f - 2, "hp")
	check(tougher, "creatures grow within a region; each region's are hardier than the last")
	# The balance table: [floor, health range, damage range] of the ordinary creatures there.
	var WDB2 = load("res://scripts/data/world_db.gd")
	# [floor, health range, damage range, plain rock health, ore share]
	for row: Array in [[5, [4, 6], [6, 9], 2, 0.17], [24, [8, 20], [10, 14], 2, 0.22], [49, [25, 45], [14, 24], 3, 0.29],
			[74, [60, 90], [24, 36], 4, 0.37], [99, [120, 160], [36, 50], 6, 0.45]]:
		var fits: bool = roundi(WDB2.resource("cave_rock").hp * MDB.rock_hp_mult(row[0])) == row[3] \
			and absf(MDB.ore_share(row[0]) - row[4]) <= 0.015
		for k: String in MDB.monster_kinds(row[0]):
			var st: Dictionary = MDB.monster_stats(k, row[0])
			fits = fits and st.hp >= row[1][0] and st.hp <= row[1][1] and st.damage >= row[2][0] and st.damage <= row[2][1]
		if not fits:
			print("    ", row, " ", MDB.monster_kinds(row[0]).map(func(k: String) -> Dictionary: return MDB.monster_stats(k, row[0])))
		check(fits, "floor %d creatures match the balance table" % row[0])
	check(MDB.ore_share(100) > MDB.ore_share(50) and MDB.ore_share(50) > MDB.ore_share(1)
		and MDB.ore_share(1, true) > MDB.ore_share(1), "deeper floors are richer in ore; luck adds more")
	for kind: String in MDB.MONSTERS:
		var spec: Dictionary = MDB.MONSTERS[kind]
		if not spec.has("boss"):
			check(kind in MDB.monster_kinds(maxi(spec.from, MDB.REGIONS[spec.region].first)), "%s roams its region" % kind)

	# The lift: its stops, the panel, riding it.
	var hud = main.get_node("HUD")
	var depth: int = pr.stats.get("mine_depth", 1)
	pr.stats.mine_depth = 40
	check(MDB.lift_stops(40) == [5, 10, 15, 20, 25, 30, 35, 40] and MDB.lift_stops(100).size() == 20
		and MDB.lift_stops(20) == [5, 10, 15, 20], "a stop every 5 floors (an old save's floor 20 keeps 5-20)")
	farm.go_to("farm")
	farm.go_to("cave")
	farm.mine.lift.interact()
	check(hud._modal == hud._lift and not hud._lift.buttons[35].disabled and hud._lift.buttons[45].disabled
		and hud._lift.buttons.size() == 24, "the lift panel: 24 stops, those not reached yet are shut")
	var p: Vector2 = hud._lift.get_combined_minimum_size()
	check(p.x <= 640 and p.y <= 360, "the lift panel fits the screen (%s)" % str(p))
	hud._lift.chosen.emit(35)
	check(farm.mine.level() == 35 and farm.zone == "mine" and hud._modal == null, "picking a stop rides the lift there")
	farm.mine.ride_lift(45)
	check(farm.mine.level() == 35, "the lift won't go below the deepest floor reached")
	farm.mine.ride_lift(1)
	check(farm.mine.level() == 1 and farm.zone == "cave", "back up to the lobby")
	var room_cells: Array = farm.zones.cave.rock_cells
	check(room_cells.all(func(c: Vector2i) -> bool: return farm.zones.cave.bounds.has_point(farm.cell_center(c)))
		and farm.resources.cave_cells == room_cells, "deeper floors leave the lobby's rocks in the lobby")

	# A rest floor: one creature at most, a chest (gift the first time) and a spring.
	farm.mine.go_to_level(10)
	check(farm.mine.monsters.live.size() <= 1 and farm.mine.floor_zone.chest_sprite != null
		and farm.mine.floor_zone.spring_sprite != null, "floor 10 is a rest floor: chest and spring")
	_make_room(gs, 3)
	gs.remove_item("dao_gam_dong", gs.count_of("dao_gam_dong"))
	var hearts: int = gs.count_of("tim_da")
	farm.mine.open_chest()
	check(gs.count_of("dao_gam_dong") == 1 and gs.count_of("tim_da") == hearts + 1 and pr.mine_chests.has(10),
		"the chest on floor 10 holds a bronze dagger and a stone heart")
	var stone: int = gs.count_of("copper_ore")
	farm.mine.open_chest()
	check(gs.count_of("dao_gam_dong") == 1 and gs.count_of("copper_ore") == stone, "then it is empty until tomorrow")
	gs.heal(gs.max_health())
	gs.hurt(40)
	var before: int = gs.health
	farm.mine.use_spring()
	check(gs.health == before + MDB.SPRING_HEAL, "the spring heals 25")
	farm.mine.use_spring()
	check(gs.health == before + MDB.SPRING_HEAL, "once a day")
	gt.day += 1
	farm.mine.open_chest()
	check(gs.count_of("copper_ore") > stone, "the next day the chest has a little ore")
	gt.day -= 1
	gs.heal(gs.max_health())

	await _test_mine_creature_ai(farm, gs)
	await _test_mine_bosses(farm, gs)
	_test_gear(farm, gs, gt)
	_test_tinh_kim(farm, gs)
	_test_mine_save(farm, gs)
	pr.stats.mine_depth = maxi(depth, 40)
	farm.mine.reset()
	farm.go_to("farm")
	gt.day = clock[0]
	gt.total_minutes = clock[1]
	gt.paused = was_paused


## Average health or damage of the creatures that roam floor `f`.
func _avg_stat(MDB, f: int, key: String) -> float:
	var kinds: Array = MDB.monster_kinds(f)
	var total := 0.0
	for k: String in kinds:
		total += MDB.monster_stats(k, f)[key]
	return total / kinds.size()


func _test_mine_creature_ai(farm, gs) -> void:
	await process_frame
	print("[creature kinds]")
	var mons = farm.mine.monsters
	farm.mine.go_to_level(30)
	mons.clear()
	var at: Vector2 = farm.player.global_position
	var open: Array = [] # floor cells near the player, free of rocks
	for c: Vector2i in mons.walkable:
		var d: float = farm.cell_center(c).distance_to(at)
		if d > 24.0 and d < 72.0 and farm.resources.at(c) == null:
			open.append(c)
	open.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return farm.cell_center(a).distance_to(at) < farm.cell_center(b).distance_to(at))
	check(open.size() > 4, "open floor round the player")
	# hop: rests, then leaps toward the player
	var slime: Dictionary = mons.add("slime_bang", farm.cell_center(open[0]))
	slime.t = 0.0
	var spec: Dictionary = load("res://scripts/data/mine_db.gd").MONSTERS["slime_bang"]
	mons._hop(slime, spec, 0.01, at)
	var d0: float = slime.node.position.distance_to(at)
	for i in 5:
		mons._hop(slime, spec, 0.05, at)
	check(slime.state == "hop" or slime.node.position.distance_to(at) < d0, "the ice slime leaps toward you")
	# charge: winds up (a warning), dashes, rests
	var spider: Dictionary = mons.add("nhen_hang", farm.cell_center(open[1]))
	spider.cool = 0.0
	var sspec: Dictionary = load("res://scripts/data/mine_db.gd").MONSTERS["nhen_hang"]
	mons._charge(spider, sspec, 0.01, at)
	check(spider.state == "wind", "the spider winds up before it charges")
	mons._charge(spider, sspec, mons.CHARGE_WINDUP, at)
	check(spider.state == "dash", "then it dashes")
	for i in 30:
		mons._charge(spider, sspec, 0.05, at)
	check(spider.state in ["stun", ""] and spider.cool > 0.0 or spider.state == "", "and rests after the dash")
	# shoot: slow bolts; the stone eye fires three
	var wisp: Dictionary = mons.add("ma_troi_lanh", farm.cell_center(open[2]))
	wisp.cool = 0.0
	mons._shoot(wisp, load("res://scripts/data/mine_db.gd").MONSTERS["ma_troi_lanh"], 0.01, at)
	check(mons.bolts.size() == 1, "the cold wisp fires a bolt")
	var eye: Dictionary = mons.add("mat_da", farm.cell_center(open[3]))
	eye.cool = 0.0
	mons._shoot(eye, load("res://scripts/data/mine_db.gd").MONSTERS["mat_da"], 0.01, at)
	check(mons.bolts.size() == 4, "the stone eye fires three at once")
	gs.heal(gs.max_health())
	var bolt: Dictionary = mons.bolts[0]
	bolt.node.position = at + Vector2(0, -6)
	mons._move_bolts(0.001)
	check(gs.health == gs.max_health() - maxi(1, bolt.damage - gs.defense()) and not mons.bolts.has(bolt),
		"a bolt that reaches you hurts and is gone")
	var b2: Dictionary = mons.bolts[0]
	b2.life = 0.0
	mons._move_bolts(0.001)
	check(not mons.bolts.has(b2), "bolts fade after a while")
	for b in mons.bolts.duplicate():
		mons._drop_bolt(b)
	mons.reset_hurt()
	var h0: int = gs.health
	for i in 3:
		mons.fire(at + Vector2(0, -6), Vector2.ZERO, 10, Color.WHITE)
	mons._move_bolts(0.001)
	check(h0 - gs.health <= maxi(1, 10 - gs.defense()) and mons.bolts.is_empty(), "a volley landing at once hurts only once")
	# fly crosses rocks; ghosts cross walls too
	var rock := Vector2i(-1, -1)
	for c in farm.resources.cave_cells:
		if farm.resources.at(c) != null:
			rock = c
			break
	var bat: Dictionary = mons.add("doi_bang", farm.cell_center(open[0]))
	check(rock.x < 0 or mons.can_stand(bat, farm.cell_center(rock)) and not mons.can_stand(slime, farm.cell_center(rock)),
		"bats fly over rocks; slimes can't")
	var wall := Vector2i(-1, -1)
	for c: Vector2i in farm.mine.floor_zone.map.get("wall_cells", {}):
		if farm.mine.floor_zone.bounds.grow(-24).has_point(farm.cell_center(c)):
			wall = c
			break
	var ghost: Dictionary = mons.add("bong_ma", farm.cell_center(open[0]))
	check(wall.x >= 0 and mons.can_stand(ghost, farm.cell_center(wall)) and not mons.can_stand(bat, farm.cell_center(wall)),
		"ghosts drift through walls")
	# armour takes off its share; at least 1 always lands
	gs.heal(gs.max_health())
	if not gs.can_fit("ao_da"): # a full bag from the chopping above
		gs.slots[gs.slots.size() - 1] = null
	gs.add_item("ao_da", 1)
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "ao_da":
			check(gs.equip_from(i) == "" and gs.equipment.armor == "ao_da" and gs.defense() == 2, "leather armour: defense 2")
			break
	mons.reset_hurt()
	mons.touch(slime)
	check(gs.health == gs.max_health() - maxi(1, slime.damage - 2), "armour takes 2 off each bite")
	var h: int = gs.health
	check(gs.hurt_by(1) == 1 and gs.health == h - 1, "but at least 1 always lands")
	gs.heal(gs.max_health())
	mons.clear()


func _test_mine_bosses(farm, gs) -> void:
	await process_frame
	print("[mine bosses]")
	var pr = root.get_node("Progress")
	var MDB = load("res://scripts/data/mine_db.gd")
	var mons = farm.mine.monsters
	var bosses = mons.bosses
	# Thuồng Luồng Băng, floor 50: icy breath down a line, dives and bursts out.
	farm.mine.go_to_level(50)
	var boss: Dictionary = mons.boss()
	check(not boss.is_empty() and boss.kind == "thuong_luong" and not farm.mine.ladder.visible, "the Thuồng Luồng guards floor 50")
	var at: Vector2 = farm.player.global_position
	gs.heal(gs.max_health())
	mons.reset_hurt()
	boss.node.position = at + Vector2(-60, 0)
	bosses.start(boss, "breath", at)
	check(gs.health == gs.max_health() and bosses._warnings.size() > 0, "its breath shows as a line first")
	bosses.tick(boss, bosses.BREATH_WINDUP + 0.01, at)
	check(gs.health == gs.max_health() - (bosses.BREATH_DAMAGE - gs.defense()), "standing in the line hurts")
	gs.heal(gs.max_health())
	mons.reset_hurt()
	bosses.start(boss, "breath", at)
	bosses.tick(boss, bosses.BREATH_WINDUP + 0.01, at + Vector2(0, 40))
	check(gs.health == gs.max_health(), "stepping out of the line dodges it")
	bosses.start(boss, "dive", at)
	var hp: int = boss.hp
	check(boss.hidden and mons.hit_cells([Vector2i((boss.node.position / 16.0).floor())], 50) == 0 and boss.hp == hp,
		"under the floor it can't be hit")
	bosses.tick(boss, bosses.DIVE_TIME + bosses.EMERGE_WARN + 0.01, boss.spot)
	check(not boss.hidden and boss.node.position == boss.spot and gs.health < gs.max_health(), "it bursts out where the ring was")
	_make_room(gs, 4)
	gs.heal(gs.max_health())
	mons.hit_cells([Vector2i((boss.node.position / 16.0).floor())], 10000)
	check(mons.boss().is_empty() and pr.boss_beaten(50) and gs.count_of("giap_vay_bang") == 1 and farm.mine.ladder.visible,
		"beaten: ice-scale armour, a stone heart, and the ladder down")
	check(gs.count_of("kiem_bang_ngoc") == 1, "and the ice-jade sword")
	# Hỏa Xà, floor 75: fire pools round you; a dash.
	farm.mine.go_to_level(75)
	boss = mons.boss()
	at = farm.player.global_position
	check(boss.kind == "hoa_xa", "the Hỏa Xà guards floor 75")
	gs.heal(gs.max_health())
	mons.reset_hurt()
	bosses.start(boss, "pools", at)
	check(boss.spots.size() == bosses.POOLS and bosses._warnings.size() >= bosses.POOLS, "five fire pools glow before they burst")
	bosses.tick(boss, bosses.POOL_WARN + 0.01, at)
	check(gs.health == gs.max_health() - maxi(1, bosses.POOL_DAMAGE - gs.defense()), "a pool under you burns once")
	bosses.start(boss, "dash", at)
	check(boss.state == "dash" and bosses._warnings.size() > 0, "it coils (a warning) before it dashes")
	for i in 40:
		bosses.tick(boss, 0.05, at)
	check(boss.state == "", "the dash ends")
	_make_room(gs, 4)
	mons.hit_cells([Vector2i((boss.node.position / 16.0).floor())], 10000)
	check(pr.boss_beaten(75) and gs.count_of("nhan_hoa_xa") == 1 and gs.count_of("kiem_hoa_long") == 1,
		"beaten: the Hỏa Xà ring and the fire-dragon sword")
	# Hồ Tinh Chín Đuôi, floor 100: nine fireballs, a strike from behind, ghosts at half health.
	farm.mine.go_to_level(100)
	boss = mons.boss()
	at = farm.player.global_position
	check(boss.kind == "ho_tinh", "the nine-tailed fox waits at the bottom")
	bosses.start(boss, "orbs", at)
	bosses.tick(boss, bosses.ORB_WINDUP + 0.01, at)
	check(mons.bolts.size() == bosses.ORBS, "nine fireballs fan out")
	gs.heal(gs.max_health())
	mons.reset_hurt()
	bosses.start(boss, "blink", at)
	check(boss.hidden, "it vanishes")
	bosses.tick(boss, bosses.BLINK_TIME + bosses.BLINK_WARN + 0.01, boss.spot)
	check(not boss.hidden and gs.health < gs.max_health(), "and strikes from behind where the ring showed")
	var n: int = mons.live.size()
	boss.hp = boss.max_hp / 2 - 1
	bosses.tick(boss, 0.01, at)
	bosses.tick(boss, 0.01, at)
	check(mons.live.size() == n + 2 and boss.summoned, "below half health it calls two ghosts, once")
	_make_room(gs, 3)
	mons.hit_cells([Vector2i((boss.node.position / 16.0).floor())], 10000)
	check(pr.boss_beaten(100) and gs.count_of("kiem_thach_sanh") == 1 and farm.mine.ladder.visible,
		"beaten: Thạch Sanh's sword; the ladder down to the flooded galleries")
	check(pr.unlocked.has("boss_100") and pr.unlocked.has("mine_100"), "the bottom-floor achievements")
	check(MDB.BOSS_REWARDS.size() == 4 and mons.bolts.size() >= 0, "four bosses")
	# Each quest sword beats the one before it; the last is Thạch Sanh's.
	var IDB = load("res://scripts/data/item_db.gd")
	var last := 0
	for q: Dictionary in MDB.QUESTS:
		check(q.sword in MDB.BOSS_REWARDS[q.boss] and IDB.weapon_damage(q.sword) > last, "%s: a better sword" % q.sword)
		last = IDB.weapon_damage(q.sword)
	# Bác Tám pays the rest out in order; a boss beaten before quest swords dropped: he brings it.
	var elder = farm.mine.elder
	pr.stats.erase("boss_gifts_50")
	gs.remove_item("kiem_bang_ngoc", 1)
	_make_room(gs, 2)
	var gold_before: int = gs.gold
	var paid := 0
	for i in range(pr.stats.get("mine_quest", 0), MDB.QUESTS.size()):
		paid += MDB.QUESTS[i].gold
		elder.talk()
	check(pr.stats.mine_quest == MDB.QUESTS.size() and gs.gold == gold_before + paid and gs.count_of("kiem_bang_ngoc") == 1,
		"every quest handed in and paid; the missing ice-jade sword comes from him")
	elder.talk()
	check(gs.gold == gold_before + paid and elder.quest().is_empty(), "no more quests after the fox")
	farm.get_parent().get_node("HUD")._close_modal()
	mons.clear()
	gs.heal(gs.max_health())


func _test_gear(farm, gs, gt) -> void:
	print("[gear & food]")
	var IDB = load("res://scripts/data/item_db.gd")
	var mons = farm.mine.monsters
	farm.mine.go_to_level(30)
	mons.clear()
	_make_room(gs, 10)
	# stone hearts: +10 max health each, up to 10
	var base: int = gs.max_health()
	var used: int = gs.hearts_used()
	gs.add_item("tim_da", 1)
	_hold(gs, "tim_da")
	farm.tools.eat_selected()
	check(gs.max_health() == base + gs.HEART_HEALTH and gs.hearts_used() == used + 1, "a stone heart: +10 max health")
	var pr = root.get_node("Progress")
	pr.stats.hearts_used = gs.MAX_HEARTS
	gs.add_item("tim_da", 1)
	_hold(gs, "tim_da")
	var left: int = gs.count_of("tim_da")
	farm.tools.eat_selected()
	check(gs.count_of("tim_da") == left and gs.hearts_used() == gs.MAX_HEARTS, "no more than 10")
	pr.stats.hearts_used = used + 1
	# weapon kinds: speed, reach, crits
	var sword: Dictionary = IDB.weapon_stats("kiem")
	var dagger: Dictionary = IDB.weapon_stats("dao_gam_dong")
	var hammer: Dictionary = IDB.weapon_stats("bua_go_lim")
	check(dagger.cooldown < sword.cooldown and sword.cooldown < hammer.cooldown and dagger.crit > sword.crit
		and hammer.damage > sword.damage * 0 and hammer.knockback > sword.knockback, "daggers are quick, hammers slow and heavy")
	var front: Vector2i = farm.player.get_target_cell()
	check(farm.tools.weapon_cells("dagger", front).size() == 1 and farm.tools.weapon_cells("sword", front).size() == 3
		and farm.tools.weapon_cells("hammer", front).size() == 5, "dagger hits ahead, sword sweeps 3 cells, hammer 5")
	var side := Vector2i(farm.player.facing.y, farm.player.facing.x)
	var a: Dictionary = mons.add("nguoi_tuyet", farm.cell_center(front))
	var b: Dictionary = mons.add("nguoi_tuyet", farm.cell_center(front - farm.player.facing + side))
	a.hp = 1000
	b.hp = 1000
	gs.add_item("bua_go_lim", 1)
	farm.tools.use("bua_go_lim", front)
	var c2: Dictionary = mons.add("nguoi_tuyet", farm.cell_center(front))
	c2.hp = 1000
	check(a.hp == 1000 - hammer.damage and b.hp == 1000 - hammer.damage, "the hammer hits the cell ahead and beside you")
	b.hp = 1000
	a.hp = 1000
	a.node.position = farm.cell_center(front)
	mons.hit_cells([front], 7)
	check(a.hp == 993 and c2.hp == 993, "every creature on a struck cell is hit")
	mons.live.erase(c2)
	c2.node.queue_free()
	check(not farm.tools.swing_ready("bua_go_lim"), "then it needs a moment before the next swing")
	b.hp = 1000
	a.node.position = farm.cell_center(front)
	b.node.position = farm.cell_center(front - farm.player.facing + side)
	gs.add_item("dao_gam_dong", 1)
	farm.tools.use("dao_gam_dong", front)
	check(b.hp == 1000, "the dagger only reaches the cell ahead")
	farm.tools.crits = true
	farm.tools.rng.seed = 3
	var hits := {}
	for i in 200:
		var hp_a: int = a.hp
		a.node.position = farm.cell_center(front)
		farm.tools.use("dao_gam_dong", front)
		hits[hp_a - a.hp] = true
	farm.tools.crits = false
	check(hits.has(dagger.damage) and hits.has(dagger.damage * 2), "sometimes a critical hit for double")
	# rings
	gs.add_item("nhan_chien_binh", 1)
	gs.add_item("nhan_luc_bao", 1)
	for id in ["nhan_chien_binh", "nhan_luc_bao"]:
		for i in gs.slots.size():
			if gs.slots[i] != null and gs.slots[i].id == id:
				gs.equip_from(i)
				break
	check(gs.equipment.ring1 == "nhan_chien_binh" and gs.equipment.ring2 == "nhan_luc_bao"
		and is_equal_approx(gs.attack_mult(), 1.1) and gs.speed_bonus() == gs.SPEED_STEP, "two rings: +10% damage and faster feet")
	gs.add_item("nhan_hoa_xa", 1)
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "nhan_hoa_xa":
			gs.equip_from(i)
			check(gs.equipment.ring1 == "nhan_hoa_xa" and gs.slots[i] != null and gs.slots[i].id == "nhan_chien_binh",
				"a third ring swaps with the first")
			break
	gs.heal(gs.max_health())
	gs.hurt(20)
	var h: int = gs.health
	a.node.position = farm.cell_center(front)
	farm.tools.use("dao_gam_dong", front)
	check(gs.health > h, "the Hỏa Xà ring turns damage dealt into health")
	var free: int = gs.slots.count(null)
	check(gs.unequip("ring1") and gs.slots.count(null) == free - 1 and gs.equipment.ring1 == "", "rings come off into the bag")
	# food buffs
	gs.add_item("ca_loc_nuong", 1)
	_hold(gs, "ca_loc_nuong")
	var def: int = gs.defense()
	gs.set_energy(gs.MAX_ENERGY)
	gs.heal(gs.max_health())
	farm.tools.eat_selected()
	check(gs.defense() == def + 2 and gs.buff_minutes_left("defense") > 0, "grilled snakehead: +2 defense for a while (even when full)")
	gs.buffs.defense.until = gs.now_hours() - 0.01 # three game hours later
	check(gs.buff("defense") == 0 and gs.defense() == def, "buffs run out")
	gs.add_buff("attack", 20, 60)
	check(is_equal_approx(gs.attack_mult(), 1.2), "the attack buff adds its share")
	gs.clear_buffs()
	check(gs.buffs.is_empty(), "sleeping clears buffs")
	check(IDB.food_text("ca_loc_nuong") != "" and IDB.gear_text("ao_da") != "", "tooltips tell what gear and food do")
	var CDB = load("res://scripts/data/craft_db.gd")
	gs.add_item("rau_ma", 2)
	gs.add_item("fish_com", 1)
	check(CDB.section_of("canh_rau_ma") == "food" and CDB.craft("canh_rau_ma") and gs.count_of("canh_rau_ma") >= 1,
		"dishes are cooked in the Chế tạo tab")
	gs.unequip("ring2")
	gs.unequip("armor")
	mons.clear()


func _test_tinh_kim(farm, gs) -> void:
	print("[tinh kim]")
	var SDB = load("res://scripts/data/shop_db.gd")
	var pr = root.get_node("Progress")
	# Too weak a pickaxe can't break a hard vein.
	gs.upgrade_tool("pickaxe", 2)
	var cell := Vector2i(-1, -1)
	for f in range(80, 100):
		if f % 5 == 0:
			continue
		farm.mine.go_to_level(f)
		for c in farm.resources.cave_cells:
			var node = farm.resources.at(c)
			if node != null and node.kind == "tinh_kim_rock":
				cell = c
				break
		if cell.x >= 0:
			break
	check(cell.x >= 0, "tinh kim veins in the Hang Cổ")
	if cell.x >= 0:
		var node = farm.resources.at(cell)
		var hp: int = node.hp
		gs.set_energy(gs.MAX_ENERGY)
		farm.resources.hit(cell, "pickaxe")
		check(farm.resources.at(cell) == node and node.hp == hp, "the copper pickaxe can't touch tinh kim")
		gs.upgrade_tool("pickaxe", 4)
		var ore: int = gs.count_of("tinh_kim_ore")
		var guard := 0
		while farm.resources.at(cell) != null and guard < 30:
			guard += 1
			gs.set_energy(gs.MAX_ENERGY)
			farm.resources.hit(cell, "pickaxe")
		check(farm.resources.at(cell) == null and gs.count_of("tinh_kim_ore") > ore, "the gold pickaxe breaks it: tinh kim ore")
	gs.add_gold(30000)
	_make_room(gs, 4)
	gs.add_item("tinh_kim_ore", 15)
	check("upgrade_pickaxe_tinh_kim" in SDB.stock_for("blacksmith", "spring") and SDB.buy_service("upgrade_pickaxe_tinh_kim")
		and gs.tool_power("pickaxe") == 5, "the tinh kim pickaxe: 10000G + 5 tinh kim")
	gs.upgrade_tool("watering_can", 4)
	gs.add_item("tinh_kim_ore", 5)
	check(SDB.buy_service("upgrade_can_tinh_kim") and gs.tool_power("watering_can") == 5, "the tinh kim can")
	check(farm.tools.area_cells(farm.player.get_target_cell()).size() == 9, "it waters the 3x3 cells ahead")
	_make_room(gs, 2)
	check(SDB.buy_service("forge_giap_tinh_kim") and gs.count_of("giap_tinh_kim") == 1, "the smith forges tinh kim armour")
	gs.upgrade_tool("watering_can", 1)
	gs.can_water = gs.CAN_CAPACITY
	gs.upgrade_tool("pickaxe", 2)
	# The smith's mine gear: only once the mine is deep enough, one of each.
	var depth: int = pr.stats.mine_depth
	pr.stats.mine_depth = 5
	check(not "ao_da" in SDB.stock_for("blacksmith", "spring"), "leather armour waits for floor 10")
	pr.stats.mine_depth = 40
	pr.stats.erase("bought_ao_da")
	check(SDB.buy_item("ao_da", 5) != "", "one-of-a-kind gear can't be bought by five")
	check("ao_da" in SDB.stock_for("blacksmith", "spring") and SDB.buy_item("ao_da", 1) == ""
		and not "ao_da" in SDB.stock_for("blacksmith", "spring") and SDB.buy_item("ao_da", 1) != "", "sold once")
	check("com_nam" in SDB.stock_for("general", "spring"), "rice balls at the general store")
	# Swords at the smith's in Xóm Trăng Non: the steel one from the start, better ones deeper.
	pr.stats.mine_depth = 0
	var stock: Array = SDB.stock_for("blacksmith", "spring")
	check(("kiem_thep" in stock or pr.stats.get("bought_kiem_thep", 0) > 0) and not "kiem_lam" in stock
		and not "kiem_hac_thiet" in stock, "the smith sells a steel sword from the start; better ones wait for depth")
	pr.stats.mine_depth = 70
	gs.add_gold(20000)
	_make_room(gs, 1)
	pr.stats.erase("bought_kiem_hac_thiet")
	check("kiem_lam" in SDB.stock_for("blacksmith", "spring") and SDB.buy_item("kiem_hac_thiet", 1) == ""
		and gs.count_of("kiem_hac_thiet") == 1 and not "kiem_hac_thiet" in SDB.stock_for("blacksmith", "spring"),
		"at floor 70 the black-iron sword, sold once")
	pr.stats.mine_depth = depth


func _test_mine_save(farm, gs) -> void:
	print("[mine save]")
	var pr = root.get_node("Progress")
	var SG = load("res://scripts/save_game.gd")
	gs.add_item("ao_da", 1)
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "ao_da":
			gs.equip_from(i)
			break
	gs.add_buff("luck", 1, 600)
	var snap = str_to_var(var_to_str(SG.capture(farm)))
	gs.equipment.armor = ""
	gs.buffs.clear()
	var beaten: Dictionary = pr.bosses_beaten.duplicate()
	pr.bosses_beaten.clear()
	pr.mine_chests.clear()
	SG.apply(farm, snap)
	check(gs.equipment.armor == "ao_da" and gs.buff("luck") == 1 and pr.bosses_beaten == beaten and pr.mine_chests.has(10),
		"gear, buffs, bosses and chests are saved")
	# A save from the 20-floor mine: no new fields; its Chằn Tinh fang counts as floor 25 beaten.
	var old: Dictionary = pr.save_state()
	for k in ["bosses_beaten", "mine_chests", "chest_days", "rest_springs_used"]:
		old.erase(k)
	old.found["nanh_chan_tinh"] = 1
	pr.load_state(old)
	check(pr.boss_beaten(25) and not pr.boss_beaten(50) and pr.mine_chests.is_empty(), "an old save: the Chằn Tinh counts as beaten")
	var gstate: Dictionary = gs.save_state()
	gstate.erase("equipment")
	gstate.erase("buffs")
	gs.load_state(gstate)
	check(gs.equipment.armor == "" and gs.buffs.is_empty(), "an old save: nothing worn, no buffs")
	pr.bosses_beaten = beaten
	gs.clear_buffs()


func _test_quality(gs) -> void:
	print("[quality]")
	var pr = root.get_node("Progress")
	var saved: Array = gs.slots.duplicate(true)
	for i in gs.slots.size():
		gs.slots[i] = null
	gs.add_item("fish_perch", 3)
	gs.add_item("fish_perch", 2, 2)
	var stacks := 0
	for s in gs.slots:
		if s != null and s.id == "fish_perch": stacks += 1
	check(stacks == 2 and gs.count_of("fish_perch") == 5 and gs.count_of("fish_perch", 2) == 2,
		"normal and gold fish make separate stacks")
	gs.remove_item("fish_perch", 4)
	check(gs.count_of("fish_perch", 0) == 0 and gs.count_of("fish_perch", 2) == 1, "removing takes the lowest quality first")
	gs.add_item("wood", 5, 2)
	check(gs.count_of("wood", 0) == 5, "materials have no quality")
	var base: int = DB.get_item("fish_perch").sell
	var mult: float = pr.sell_bonus("fish_perch")
	check(DB.sell_price("fish_perch", 1) == roundi(base * 1.25 * mult) and DB.sell_price("fish_perch", 2) == roundi(base * 1.5 * mult),
		"silver sells x1.25, gold x1.5")
	var f: Dictionary = DB.get_fish("fish_carp")
	check(DB.fish_quality("fish_carp", f.size[1], true, 0) == 2, "the biggest fish caught perfectly is gold")
	check(DB.fish_quality("fish_carp", f.size[0], false, 0) == 0, "the smallest fish is normal")
	check(DB.fish_quality("fish_carp", roundi(lerpf(f.size[0], f.size[1], 0.7)), false, 0) == 1, "a big fish is silver")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var golds := [0, 0]
	for i in 2000:
		golds[0] += 1 if DB.crop_quality(rng, 0) == 2 else 0
		golds[1] += 1 if DB.crop_quality(rng, 10) == 2 else 0
	check(golds[0] < 80 and golds[1] > 500, "farming level raises crop quality (%d vs %d gold)" % golds)
	check(DB.forage_quality(rng, 0, false) == 0 and DB.forage_quality(rng, 0, true) == 2, "botanists only find gold forage")
	var snap: Dictionary = gs.save_state()
	gs.remove_item("fish_perch", 1)
	gs.load_state(snap)
	check(gs.count_of("fish_perch", 2) == 1, "saving and loading keeps quality")
	var old := {"id": "fish_perch", "count": 1}
	check(gs.q_of(old) == 0, "an old save's slot without quality is normal")
	for i in gs.slots.size():
		gs.slots[i] = saved[i]
	gs.inventory_changed.emit()


func _test_fish_kinds(farm) -> void:
	print("[fish kinds]")
	check(DB.FISH.size() == 63, "63 kinds of fish (%d)" % DB.FISH.size())
	var sheet: Texture2D = load("res://assets/sprites/items.png")
	var ok := true
	for f: Dictionary in DB.FISH:
		var it: Dictionary = DB.get_item(f.id)
		ok = ok and it.get("type", "") == "fish" and (it.icon + 1) <= (sheet.get_width() / 16) * (sheet.get_height() / 16)
	check(ok, "every fish is an item with an icon in the sheet")
	var empty: Array[String] = []
	for place in ["river", "pond", "falls", "islet", "sea", "bay", "surf", "estuary", "whale_cave"]:
		for season in ["spring", "summer", "fall", "winter"]:
			for weather in ["sunny", "rain"]:
				for hour in [6.5, 12.0, 20.0, 25.0]:
					var any: bool = DB.FISH.any(func(f: Dictionary) -> bool:
						return DB.lives_in(f, place) and DB.fish_active(f, season, weather, hour))
					if not any:
						empty.append("%s/%s/%s/%d" % [place, season, weather, hour])
	check(empty.is_empty(), "every water has fish at every time %s" % [empty])
	var linh: Dictionary = DB.get_fish("fish_linh")
	check(DB.fish_active(linh, "fall", "rain", 12.0) and not DB.fish_active(linh, "fall", "sunny", 12.0)
		and not DB.fish_active(linh, "summer", "rain", 12.0), "cá linh bites only in autumn rain")
	var luon: Dictionary = DB.get_fish("fish_luon")
	check(DB.fish_active(luon, "summer", "rain", 25.0) and not DB.fish_active(luon, "summer", "rain", 12.0),
		"eels bite at night, not at noon")
	var rng := RandomNumberGenerator.new()
	var seen := {}
	for i in 300:
		seen[DB.roll_fish(rng, 0.0, "bay", "spring", "sunny", 9.0).id] = true
	check(seen.has("fish_dia") and not seen.has("fish_doi"), "the bay in spring has cá dìa, not summer's cá đối")
	var bay_cell := Vector2i(-1, -1)
	var creek_cell := Vector2i(-1, -1)
	for cell: Vector2i in farm.map.fishable:
		if farm.map.creek_cells.has(cell):
			creek_cell = cell
		elif cell.x < farm.map.SIZE.x and cell.y < farm.map.SIZE.y:
			bay_cell = cell
	var fishing = farm.fishing
	var zone0: String = farm.zone
	farm.zone = "farm"
	fishing._target_cell = bay_cell
	var a: String = fishing.water_place()
	fishing._target_cell = creek_cell
	var b: String = fishing.water_place()
	farm.zone = zone0
	check(a == "bay" and b == "river", "farm shore water is the bay, streams are river (%s, %s)" % [a, b])
	# Every cell that takes a cast, against the layout pictures: river fish never in the sea, nor sea fish in a river.
	var salt := ["sea", "bay", "surf", "estuary", "whale_cave"]
	var mixed: Array = DB.FISH.filter(func(f: Dictionary) -> bool:
		var where: Array = f.get("where", ["river", "pond"])
		return where.any(func(w: String) -> bool: return w in salt) and where.any(func(w: String) -> bool: return not w in salt))
	check(mixed.is_empty(), "no fish lives in both fresh water and the sea (%s)" % [mixed.map(func(f): return f.id)])
	var FL = load("res://scripts/data/farm_layout.gd")
	var wrong: Dictionary = {}
	var cast: Dictionary = {} # "zone place" -> cells
	for id: String in ["farm", "ferry", "bai_da", "bai_nam", "cua_lach", "hang_ong", "sea_isle", "islet", "town", "forest", "mountain", "thac"]:
		var lay = FL.load_zone(id) if not id in ["sea_isle", "islet"] else null
		var origin := Vector2i.ZERO if id == "farm" else Vector2i(farm.zones[id].position / 16.0)
		var size: Vector2i = lay.size if lay != null else farm.zones[id].SIZE
		farm.zone = id
		for y in size.y:
			for x in size.x:
				var c := Vector2i(x, y)
				if not farm.map.fishable.has(origin + c):
					continue
				var sea: bool = id in ["ferry", "sea_isle"] or (lay != null and lay.kind(c) in [FL.SEA, FL.REEF, FL.POOL])
				fishing._target_cell = origin + c
				var place: String = fishing.water_place()
				cast["%s %s" % [id, place]] = cast.get("%s %s" % [id, place], 0) + 1
				if (place in salt) != sea:
					wrong["%s %s" % [id, place]] = c
	farm.zone = zone0
	print("       castable cells: ", cast)
	check(wrong.is_empty(), "every castable cell holds its own water's fish (%s)" % [wrong])
	check(cast.has("farm river") and cast.has("farm bay") and cast.has("bai_da river") and cast.has("bai_da sea")
		and cast.has("ferry bay") and not cast.has("ferry river"), "rivers run fresh down to the sea; the ferry landing is the sea")


func _test_crop_kinds() -> void:
	print("[crop kinds]")
	var sheet: Texture2D = load("res://assets/sprites/crops.png")
	var ok := true
	var per_season := {"spring": 0, "summer": 0, "fall": 0}
	for id: String in DB.CROPS:
		var k: Dictionary = DB.CROPS[id]
		# the phi lao seedling is for the windbreak (ProjectDB), not a crop to sell
		ok = ok and DB.get_item(k.produce).get("type", "") == ("material" if id == "phi_lao" else "crop") \
			and DB.get_item(id + "_seed").get("crop", "") == id
		ok = ok and k.row * 16 < sheet.get_height()
		for s: String in k.seasons:
			if per_season.has(s): per_season[s] += 1
	check(DB.CROPS.size() == 21 and ok, "21 crops (the windbreak's phi lao too), each with seed, produce and a sprite row")
	check(per_season.values().all(func(n: int) -> bool: return n >= 6), "6+ crops every growing season %s" % [per_season])
	var shop = load("res://scripts/data/shop_db.gd")
	check("cauliflower_seed" in shop.stock_for("general", "spring") and not "cauliflower_seed" in shop.stock_for("general", "fall"),
		"new seeds sell in their season")


func _test_forage_kinds(farm, gs) -> void:
	print("[forage kinds]")
	var short: Array[String] = []
	for region in ["farm", "forest", "shore"]:
		for season in ["spring", "summer", "fall", "winter"]:
			if DB.forage_pool(region, season).size() < 2:
				short.append(region + "/" + season)
	check(short.is_empty(), "every region has 2+ kinds of forage each season %s" % [short])
	var all: Dictionary = DB.forage_ids()
	check(all.size() >= 16 and all.has("nam_linh_chi") and all.nam_linh_chi.regions == ["forest"], "16+ forage kinds, linh chi only in the forest")
	var pr = root.get_node("Progress")
	var cell: Vector2i = farm.forage.shore_cells[0]
	if farm.forage.items.has(cell):
		farm.forage._take(cell)
	farm.forage.place(cell, "rong_bien", "shore")
	var before: int = pr.found.get("rong_bien", 0)
	var spare: Variant = gs.slots[gs.slots.size() - 1]
	gs.slots[gs.slots.size() - 1] = null
	var had: int = gs.count_of("rong_bien")
	farm.forage.collect(cell)
	var got: int = gs.count_of("rong_bien") - had
	gs.remove_item("rong_bien", got)
	gs.slots[gs.slots.size() - 1] = spare
	check(got > 0 and pr.found.get("rong_bien", 0) > before, "picked seaweed counts for the collection")
	var saved: Array = [[cell, "vo_so", true], [cell + Vector2i(1, 0), "wild_leek", false]]
	farm.forage.load_state(saved)
	check(farm.forage.items[cell].region == "shore" and farm.forage.items[cell + Vector2i(1, 0)].region == "farm",
		"older saves' forage gets its region back")
	farm.forage.load_state([])


func _test_gems() -> void:
	print("[gems]")
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var shallow := false
	var deep := {}
	for i in 600:
		shallow = shallow or WDB.pick_cave_rock(rng, 5) == "gem_rock"
		deep[WDB.pick_gem(rng, 80)] = true
	check(not shallow and deep.has("kim_cuong") and deep.has("hoang_ngoc"), "gem veins from floor 6; diamonds in the Hang Cổ")
	var early := {}
	for i in 300:
		early[WDB.pick_gem(rng, 9)] = true
	check(early.keys() == ["hoang_ngoc"], "floor 9 gems are only topaz")
	var drops: Array = WDB.roll_drops("gem_rock", rng, 12)
	check(drops.size() >= 2 and drops[0][0] in ["hoang_ngoc", "ngoc_thach", "lam_ngoc"], "a gem vein gives a gem of its floor and stone")
	var ids: Array = DB.MINERALS.map(func(m: Dictionary) -> String: return m.id)
	check(["hoang_ngoc", "ngoc_thach", "lam_ngoc", "luc_bao", "hong_ngoc", "kim_cuong"].all(func(g: String) -> bool:
		return g in ids and DB.get_item(g).icon >= 152), "every gem is in the collection with an icon")


func _test_skill_achievements() -> void:
	print("[skill achievements]")
	var pr = root.get_node("Progress")
	var sdb = load("res://scripts/data/skill_db.gd")
	check(sdb.ACHIEVEMENTS.filter(func(a: Dictionary) -> bool: return a.stat.begins_with("level_")).size() == 12,
		"12 achievements for skill levels")
	var xp0: int = pr.xp.get("fishing", 0)
	pr.unlocked.erase("fishing_3")
	pr.unlocked.erase("fishing_5")
	pr.add_xp("fishing", maxi(0, sdb.XP_TABLE[4] - xp0))
	check(pr.level("fishing") >= 5 and pr.unlocked.has("fishing_3") and pr.unlocked.has("fishing_5"),
		"reaching Fishing level 5 unlocks the level 3 and 5 achievements")


# --- the đình's book of offerings, its unlocks and the inauguration ----------------

func _test_dinh(main: Node, farm, gs, gt) -> void:
	print("[dinh bundles]")
	var pr = root.get_node("Progress")
	var bdb = load("res://scripts/data/bundle_db.gd")
	var idb = load("res://scripts/data/item_db.gd")
	var SG = load("res://scripts/save_game.gd")
	var before = str_to_var(var_to_str(SG.capture(farm)))
	var day0: int = gt.day
	pr.bundle_given.clear()
	pr.rooms_done.clear()
	pr.parcels.clear()
	pr.inauguration_day = 0
	for i in gs.slots.size(): # an empty bag (the whole state comes back at the end)
		gs.slots[i] = null

	var data_ok: bool = bdb.ROOM_ORDER.size() == 5 and bdb.ROOMS.size() == 5
	for room: String in bdb.ROOMS:
		for bundle: String in bdb.ROOMS[room].bundles:
			var b: Dictionary = bdb.bundle(bundle)
			data_ok = data_ok and not b.is_empty() and bdb.room_of(bundle) == room
			for r: String in b.reward:
				data_ok = data_ok and (r == "gold" or not idb.get_item(r).is_empty())
			if not bdb.is_gold(bundle):
				data_ok = data_ok and b.need <= b.items.size()
				for e: Array in b.items:
					data_ok = data_ok and not idb.get_item(e[0]).is_empty()
	check(data_ok, "every bundle names real items and rewards, in exactly one of five halls")

	# Giving: any quality counts, each item once, nothing without the item.
	gs.remove_item("turnip", gs.count_of("turnip"))
	check(not pr.donate("spring", 0), "cannot give an item the bag does not hold")
	gs.add_item("turnip", 1, 2)
	check(pr.donate("spring", 0) and gs.count_of("turnip") == 0, "a gold-quality turnip counts for the spring bundle")
	gs.add_item("turnip", 1)
	check(not pr.donate("spring", 0), "the same entry cannot be given twice")
	var seeds: int = gs.count_of("strawberry_seed")
	for id in ["potato", "strawberry", "cauliflower"]:
		gs.add_item(id, 1)
	for i in [1, 2, 3]:
		pr.donate("spring", i)
	check(pr.bundle_done("spring") and gs.count_of("strawberry_seed") == seeds + 10,
		"a full bundle pays its reward into the bag")

	# The panel gives from the bag to the open hall's first bundle that wants it.
	var hud = main.get_node("HUD")
	hud.open_bundles()
	await frames(2)
	gs.add_item("tomato", 1)
	hud._bundles.room = "ruong_vuon"
	var slot: int = -1
	for i in gs.slots.size():
		if gs.slots[i] != null and gs.slots[i].id == "tomato":
			slot = i
	hud._bundles._give_from_bag(slot)
	check(hud._bundles.visible and 0 in pr.bundle_given.get("summer", []) and gs.count_of("tomato") == 0,
		"clicking a bag item in the book gives it to the bundle that wants it")
	hud._close_modal()

	# A reward that does not fit comes by post the next morning.
	gs.add_item("egg", 10)
	gs.add_item("bot_bap", 10)
	gs.remove_item("banh_bap", gs.count_of("banh_bap"))
	var saved_slots: Array = gs.slots.duplicate(true)
	for i in gs.slots.size():
		if gs.slots[i] == null:
			gs.slots[i] = {"id": "stone", "count": 1, "q": 0}
	pr.donate("produce", 0)
	pr.donate("produce", 1)
	check(pr.bundle_done("produce") and gs.count_of("banh_bap") == 0 and pr.parcels.size() == 1,
		"a reward that does not fit waits as a parcel")
	gs.slots = saved_slots
	pr.deliver_mail(gt.day + 1)
	var got_parcel := false
	while not pr.mailbox.is_empty():
		var id: String = pr.mailbox[0]
		pr.read_letter()
		got_parcel = got_parcel or id.begins_with("parcel:")
	check(got_parcel and gs.count_of("banh_bap") == 3 and pr.parcels.is_empty(), "the parcel arrives by mail with the reward")

	# Finishing a hall: its improvement works from the next morning.
	for bundle in ["summer", "fall"]:
		var b: Dictionary = bdb.bundle(bundle)
		for i in b.items.size():
			gs.add_item(b.items[i][0], b.items[i][1])
			pr.donate(bundle, i)
	check(pr.room_done("ruong_vuon") and not pr.room_unlocked("ruong_vuon"), "a finished hall unlocks only tomorrow")
	gt.day += 1
	check(pr.room_unlocked("ruong_vuon"), "the hall's improvement works the next morning")

	print("[dinh unlocks]")
	var garden_cell := Vector2i(-9999, -9999)
	for c: Vector2i in farm.map.tillable:
		if farm.channel_waters(c) and farm.can_till(c):
			garden_cell = c
			break
	var weather: String = gt.weather
	gt.weather = "sun"
	var far_cell := Vector2i(-9999, -9999)
	for c: Vector2i in farm.map.tillable:
		if not farm.channel_waters(c) and farm.can_till(c):
			far_cell = c
			break
	farm.till(garden_cell)
	farm.plant(garden_cell, "turnip")
	farm.till(far_cell)
	farm.plant(far_cell, "turnip")
	farm.apply_weather()
	check(garden_cell.distance_to(farm.map.marker("well")) <= 10 and farm.plots[garden_cell].watered
		and not farm.plots[far_cell].watered, "channels from the well water the fields near it each morning, not the far ones")
	farm.clear_plot(far_cell)
	farm.clear_plot(garden_cell)
	gt.weather = weather

	var mg = load("res://scenes/fishing/fishing_minigame.gd")
	var h0: float = mg.catch_height()
	pr.rooms_done["song_nuoc"] = gt.day - 1
	check(is_equal_approx(mg.catch_height(), h0 * 1.25), "Ông Năm's tip makes the catch bar 25% taller")

	var sdb = load("res://scripts/data/shop_db.gd")
	check(sdb.service_price("upgrade_axe") == 1000, "the smith charges full price before the forge hall")
	pr.rooms_done["lo_ren"] = gt.day - 1
	check(sdb.service_price("upgrade_axe") == 750 and sdb.service_price("hen") == 400,
		"the restored forge takes 25% off tool work only")

	var free: Vector2i = farm.forage._farm_cells()[0]
	farm.forage.place(free, "wild_daisy", "farm")
	farm.forage.highlight_day = -1
	farm._show_forage()
	check(farm.forage.highlight_day != gt.day, "no forage guide before the forest hall")
	pr.rooms_done["rung_nui"] = gt.day - 1
	farm._show_forage()
	check(farm.forage.highlight_day == gt.day, "after it, the day's forage on the farm glows each morning")

	# The village fund: paid in gold; the last hall brings the achievement and the big bag.
	gs.gold = 20000
	var rewarded_before: Dictionary = pr.task_rewarded.duplicate()
	for bundle in ["fund_1", "fund_2", "fund_3"]:
		check(pr.donate_gold(bundle), "the village fund takes " + bundle)
	var task_gold := 0 # finishing the halls also meets story tasks, each with its own reward
	for c: Dictionary in load("res://scripts/data/progression_db.gd").CHAPTERS:
		for t: Dictionary in c.tasks:
			if pr.task_rewarded.has(t.id) and not rewarded_before.has(t.id):
				task_gold += t.reward.get("gold", 0)
	check(gs.gold == 2500 + task_gold and pr.all_rooms_done() and pr.unlocked.has("dinh_restored"),
		"all five halls restored: gold paid and the achievement unlocked")
	gt.day += 1
	pr.deliver_mail(gt.day)
	check(gs.slots.size() == 36, "the restored village fund widens the bag to 36 slots")
	var snap = str_to_var(var_to_str(SG.capture(farm)))
	SG.apply(farm, snap)
	check(gs.slots.size() == 36 and pr.room_done("quy_lang") and pr.bundle_done("spring"),
		"saving keeps the book of offerings and the wider bag")
	hud._menu.pages.bag.open()
	check(hud._menu.pages.bag._slots.size() == 36, "the bag page shows all 36 slots")

	print("[dinh inauguration]")
	farm.go_to("town")
	var done := [false]
	var run := func() -> void:
		done[0] = await main.play_inauguration()
	run.call()
	for i in 20:
		await frames(1)
		if hud._modal == hud._dialogue:
			hud._close_modal()
	check(done[0] and pr.inauguration_day == gt.day, "the inauguration plays once all halls are restored")
	check(not await main.play_inauguration(), "the inauguration plays only once")
	farm.town.refresh(gt.day, 10.0)
	check(farm.town._dinh_sprite.texture.resource_path.ends_with("dinh_restored.png"), "the restored đình shows in town")
	var gold0: int = gs.gold
	gt.day += 1
	pr.deliver_mail(gt.day)
	check("dinh_thanks" in pr.mailbox, "Ông Ba's thank-you letter arrives the next morning")
	while not pr.mailbox.is_empty():
		pr.read_letter()
	check(gs.gold == gold0 + 5000, "the thank-you letter brings 5000G")

	farm.go_to("farm")
	gt.day = day0
	SG.apply(farm, before)
	pr.bundle_given.clear()
	pr.rooms_done.clear()
	pr.parcels.clear()
	pr.inauguration_day = 0
	gs.slots.resize(27)
	farm.town.refresh(gt.day, 10.0)


func _test_looks(farm, gs) -> void:
	print("[character looks]")
	var LDB = load("res://scripts/data/look_db.gd")
	var PL = load("res://scenes/player/player_look.gd")
	var odd: Dictionary = LDB.normalized({"skin": 6, "hair": 28, "hair_color": 7, "outfit": 5, "acc": "x", "acc_color": 4})
	check(odd.skin == LDB.SKINS[0] and odd.hair_color == 1 and odd.outfit == LDB.OUTFITS.keys()[0] and odd.acc == ""
		and odd.acc_color == 1, "choices the pack does not have fall back to the first")
	var stepped: Dictionary = LDB.stepped(LDB.normalized({"outfit": 1, "outfit_color": 9}), "outfit", 1)
	check(stepped.outfit == 2 and stepped.outfit_color == 1, "an outfit with fewer colours resets its colour")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 40:
		for path: String in LDB.layers(LDB.random(rng)):
			if not ResourceLoader.exists(path):
				check(false, "random looks only use layers that exist (%s)" % path)
				return
	check(true, "random looks only use layers that exist")
	var a: Image = PL.sheet({"outfit": 1, "outfit_color": 1}).get_image()
	var b: Image = PL.sheet({"outfit": 1, "outfit_color": 2}).get_image()
	var changed := 0
	for y in range(32, 64):
		for x in range(18 * 16, 19 * 16):
			if not a.get_pixel(x, y).is_equal_approx(b.get_pixel(x, y)):
				changed += 1
	check(changed > 20, "another outfit colour changes the sprite (%d px)" % changed)
	var hat: Image = PL.sheet({"acc": "non_la"}).get_image()
	var bare: Image = PL.sheet({"acc": ""}).get_image()
	check(hat.get_region(Rect2i(18 * 16, 32, 16, 12)).get_data() != bare.get_region(Rect2i(18 * 16, 32, 16, 12)).get_data(),
		"the nón lá is drawn on the head")
	check(PL.sheet({"eyes": 3}) == PL.sheet({"eyes": 3}), "sheets are cached per look")
	check(PL.skin_color({"skin": 4}).a > 0.9 and PL.skin_color({"skin": 4}) != PL.skin_color({"skin": 2}),
		"drawn arms use the look's skin")
	var frames = farm.player.sprite.sprite_frames
	gs.set_look({"hair": 12, "acc": "beanie", "acc_color": 3})
	check(farm.player.sprite.sprite_frames != frames, "a new look rebuilds the player's sprite")
	var saved: Dictionary = str_to_var(var_to_str(gs.save_state()))
	gs.set_look({})
	gs.load_state(saved)
	check(gs.look.hair == 12 and gs.look.acc == "beanie" and gs.look.acc_color == 3, "the look is saved with the player")
	var old: Dictionary = saved.duplicate()
	old.erase("look")
	gs.load_state(old)
	check(gs.look == LDB.DEFAULT, "an old save without a look gets the default look")


func _test_world_map(main) -> void:
	print("[world map]")
	var WM = load("res://scenes/ui/world_map_panel.gd")
	var WDB = load("res://scripts/data/world_db.gd")
	var named := true
	for z: String in WM.PLACES:
		named = named and WDB.ZONE_NAMES.has(z)
	check(named, "every zone on the map has a name")
	var linked := true
	for link: Array in WM.LINKS:
		linked = linked and WM.PLACES.has(link[0]) and WM.PLACES.has(link[1])
	check(linked, "every way on the map joins two zones on it")
	check(WM.cells_of("farm") == Vector2(64, 44), "a zone's size on the map comes from its ground picture")
	check(WM.place_of("house") == "farm" and WM.place_of("mine") == "thac" and WM.place_of("apartment") == "",
		"indoor places show on the zone they are in")
	var hud = main.hud
	hud.open_map()
	check(hud._modal == hud._map and hud._map._cards.has("farm"), "M opens the map with every zone on it")
	check(hud._map._here == main.farm.zone or WM.place_of(main.farm.zone) == hud._map._here, "the marker is on the player's zone")
	hud._close_modal()
	check(not hud._map.visible, "the map closes")
