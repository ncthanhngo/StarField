extends SceneTree
## Headless gameplay test: farming, fishing, economy, sleep.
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

func _initialize() -> void:
	DB = load("res://scripts/data/item_db.gd")
	create_timer(60.0).timeout.connect(func() -> void: print("TIMEOUT"); quit(99))
	_run.call_deferred()

func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await frames(3)
	var farm = main.get_node("Farm")
	var gs = root.get_node("GameState")
	var gt = root.get_node("GameTime")
	var player = farm.player

	print("[farming]")
	var c := Vector2i(24, 8)
	farm.spawn_weed(c)
	check(farm.weeds.has(c) and not farm.can_till(c), "weeds block tilling")
	var w0: int = gs.energy
	farm._use_item("hoe", c)
	check(not farm.weeds.has(c) and not farm.plots.has(c) and gs.energy == w0 - 1, "hoe clears weeds first (1 energy)")
	check(farm.can_till(c), "cleared grass is tillable")
	check(not farm.can_till(farm.map.fishable.keys()[0]), "river cell not tillable")
	var e0: int = gs.energy
	gs.select(0)
	farm._use_item("hoe", c)
	check(farm.plots.has(c) and gs.energy == e0 - 2, "hoe tills and costs 2 energy")
	gs.select(3) # turnip seeds slot
	var seeds: int = gs.count_of("turnip_seed")
	farm._use_item("turnip_seed", c)
	check(farm.plots[c].crop == "turnip" and gs.count_of("turnip_seed") == seeds - 1, "planting uses one seed")
	check(farm.crop_stage(c) == 0, "stage 0 after planting")
	farm.advance_day()
	check(farm.plots[c].growth == 0, "unwatered crop does not grow")
	for d in 3:
		farm._use_item("watering_can", c)
		check(farm.soil_view.is_wet(c), "watered soil is dark (day %d)" % d)
		farm.advance_day()
		check(farm.soil_view.has_soil(c) and not farm.soil_view.is_wet(c), "watering resets next day")
	check(farm.is_ripe(c) and farm.crop_stage(c) == 3, "turnip ripe after 3 watered days")
	farm.harvest(c)
	check(gs.count_of("turnip") == 1 and farm.plots[c].crop == "", "single harvest gives turnip and clears plot")

	var s := Vector2i(25, 8)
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

	print("[soil & weeds]")
	var meadow_cell = null
	for cell in farm.map.tillable:
		if not farm.map.garden.has(cell) and farm.can_till(cell):
			meadow_cell = cell
			break
	check(meadow_cell != null, "free grass outside the garden is tillable")
	check(not farm.can_till(farm.map.path_cells.keys()[0]), "dirt path is not tillable")
	var idle_cell: Vector2i = meadow_cell
	farm.till(idle_cell)
	farm.advance_day()
	farm.advance_day()
	check(farm.plots.has(idle_cell) and farm.plots[idle_cell].idle == 2, "idle soil greens over day by day")
	farm.advance_day()
	check(not farm.plots.has(idle_cell) and not farm.soil_view.has_soil(idle_cell), "soil left idle 3 days returns to grass")
	farm.till(idle_cell)
	farm.advance_day()
	farm.water_cell(idle_cell)
	farm.advance_day()
	farm.advance_day()
	check(farm.plots.has(idle_cell), "watering keeps soil from reverting")
	var before: int = farm.weeds.size()
	for d in 5:
		farm.advance_day()
	check(farm.weeds.size() > before, "weeds spread over free grass")
	var has_c := false
	for ev in InputMap.action_get_events("use_tool"):
		if ev is InputEventKey and ev.physical_keycode == KEY_C:
			has_c = true
	check(has_c, "C key uses the tool / fishes")

	print("[fishing]")
	check(farm.inside, "game starts inside the house")
	farm.leave_house()
	player.global_position = farm.cell_center(Vector2i(5, farm.map.river_top[5] - 1)) + Vector2(0, 4)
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
	check(far > near * 1.5, "far casts hook rarer fish more often (%d vs %d)" % [far, near])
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
	await create_timer(0.6).timeout
	check(fishing.state == 2, "bobber landed, waiting for bite")
	fishing._timer = 0.0
	await frames(2)
	check(fishing.state == 3 and fishing.alert.visible, "bite shows ! alert")
	fishing.on_action()
	check(fishing.state == 4 and fishing.minigame.active, "hook opens mini-game")
	var mg = fishing.minigame
	mg.set_process(false)
	var fish_id: String = mg.fish.id
	for i in 600:
		if not mg.active: break
		mg.fish_y = mg.catch_y + mg.CATCH_H * 0.5
		mg.step(1.0 / 60.0, false)
	check(gs.count_of(fish_id) == 1 and not gs.fishing, "catching fish adds %s" % fish_id)

	fishing.try_cast()
	await create_timer(0.6).timeout
	fishing._timer = 0.0
	await frames(2)
	fishing.on_action()
	for i in 1200:
		if not mg.active: break
		mg.fish_y = 8.0
		mg.step(1.0 / 60.0, false)
	check(fishing.state == 0 and gs.count_of(fish_id) <= 1, "fish escapes when progress hits 0")

	fishing.try_cast()
	await create_timer(0.6).timeout
	fishing._timer = 0.0
	await frames(2)
	await create_timer(1.5).timeout
	check(fishing.state == 0, "missing the bite window loses the fish")

	player.global_position = farm.cell_center(Vector2i(30, 8))
	player.face(Vector2i.UP)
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
	var g0: int = gs.gold
	farm._on_ship()
	check(gs.gold == g0 + DB.sell_price(fish_id), "shipping bin sells selected fish")
	var hud = main.get_node("HUD")
	var g1: int = gs.gold
	var tom: int = gs.count_of("tomato_seed")
	hud._shop._buy("tomato_seed", 1)
	check(gs.gold == g1 - 40 and gs.count_of("tomato_seed") == tom + 1, "shop sells tomato seeds")

	print("[house]")
	farm.leave_house()
	player.face(Vector2i.UP)
	for i in 5:
		await physics_frame
	var door = player.get_facing_interactable()
	check(door != null and door.needs_interact, "porch faces the house door (right click only)")
	var travel := [0]
	farm.travel_requested.connect(func(inside: bool) -> void: travel[0] = 1 if inside else 2)
	farm._on_player_action(false)
	check(travel[0] == 0, "tool button does not open the door")
	farm._on_player_action(true)
	check(travel[0] == 1, "right click opens the door")
	await create_timer(1.6).timeout
	check(farm.inside and farm.interior.bounds.has_point(player.global_position), "door leads inside the house")
	for i in 90:
		Input.action_press("move_down")
		await physics_frame
		if travel[0] == 2: break
	Input.action_release("move_down")
	check(travel[0] == 2, "walking out the front doorway leaves the house")
	await create_timer(1.6).timeout
	check(not farm.inside and player.global_position.distance_to(farm.map.home_spot) < 1.0, "player comes out on the porch")

	print("[interact & sleep]")
	farm.place_player_at_home()
	player.face(Vector2i.UP)
	for i in 5:
		await physics_frame
	var obj = player.get_facing_interactable()
	check(obj != null and obj.prompt.begins_with("Giường"), "player wakes next to the bed and faces it")
	gs.energy = 10
	var day: int = gt.day
	await main.sleep(false)
	check(gt.day == day + 1 and gs.energy == gs.MAX_ENERGY and not gs.ui_open, "sleep -> next day, full energy")

	gt.total_minutes = gt.DAY_END_HOUR * 60 - 10
	gt.advance(10)
	await create_timer(2.0).timeout
	check(gt.day == day + 2, "2:00 AM forces sleep into next day")

	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(fails)
