extends SceneTree
## Dev helper: screenshots of the mine (a floor of each region, a rest floor, a boss den, the
## lift panel and the equipment page). Run windowed:
## $GODOT --path . --script res://tools/capture_mine.gd -- <out_dir>

const FLOORS := [12, 10, 30, 25, 60, 75, 90, 100]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var out: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "user://"
	root.get_node("Backend").enabled = false
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	root.add_child(main)
	for i in 10:
		await process_frame
	var farm = main.get_node("Farm")
	var hud = main.get_node("HUD")
	var time = root.get_node("GameTime")
	var progress = root.get_node("Progress")
	var gs = root.get_node("GameState")
	time.paused = true
	time.total_minutes = 12 * 60
	farm.leave_house()
	progress.stats.sword_given = 1 # no welcome dialogue over the shots
	farm.go_to("cave")
	progress.stats.mine_depth = 60
	for n: int in FLOORS:
		farm.mine.go_to_level(n)
		farm.mine.monsters.set_physics_process(false)
		for i in 60:
			await process_frame
		_save(out, "floor_%d" % n)
	gs.add_buff("defense", 2, 120)
	gs.add_buff("speed", 1, 60)
	farm.mine.go_to_level(55)
	farm.lift_requested.emit()
	for i in 20:
		await process_frame
	_save(out, "lift_panel")
	hud._close_modal()
	for id in ["ao_vay_dong", "nhan_dom_dom", "nhan_chien_binh", "dao_gam_dong", "bua_go_lim"]:
		gs.add_item(id, 1)
	for tab in ["gear", "craft", "collection"]:
		hud.open_menu(tab)
		for i in 20:
			await process_frame
		_save(out, "menu_" + tab)
		hud._close_modal()
	quit()


func _save(out: String, name: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png(out.path_join(name + ".png"))
