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
	var c := Vector2i(15, 6)
	check(farm.can_till(c), "farm cell is tillable")
	check(not farm.can_till(Vector2i(2, 20)), "river cell not tillable")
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
		check(farm.soil.get_cell_atlas_coords(c) == farm.T_WET, "watered soil is dark (day %d)" % d)
		farm.advance_day()
		check(farm.soil.get_cell_atlas_coords(c) == farm.T_TILLED, "watering resets next day")
	check(farm.is_ripe(c) and farm.crop_stage(c) == 3, "turnip ripe after 3 watered days")
	farm.harvest(c)
	check(gs.count_of("turnip") == 1 and farm.plots[c].crop == "", "single harvest gives turnip and clears plot")

	var s := Vector2i(16, 6)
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

	print("[fishing]")
	player.global_position = farm.cell_center(Vector2i(10, 16)) + Vector2(0, 4)
	player.face(Vector2i.DOWN)
	await frames(2)
	var fishing = farm.fishing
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
	await create_timer(1.1).timeout
	check(fishing.state == 0, "missing the bite window loses the fish")

	player.global_position = farm.cell_center(Vector2i(15, 9))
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

	print("[interact & sleep]")
	farm.place_player_at_home()
	player.face(Vector2i.UP)
	for i in 5:
		await physics_frame
	var obj = player.get_facing_interactable()
	check(obj != null and obj.prompt.begins_with("Cửa"), "player at door faces house interactable")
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
