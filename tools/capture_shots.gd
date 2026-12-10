extends SceneTree
## Dev helper: boots the game (no title, no save) and saves screenshots of a few spots.
## Run windowed (needs rendering): $GODOT --path . --script res://tools/capture_shots.gd -- <out_dir> [map]
## With "map" it saves the whole farm map (map.png, 1 px per pixel), stitched from screens;
## with "built" the greenhouse is repaired and the barn stands first.

## name -> [cell, hour]
var _spots := {"hud_house": [Vector2i(31, 21), 12], "greenhouse": [Vector2i(24, 14), 12],
	"coop": [Vector2i(59, 28), 12], "forest_gate": [Vector2i(6, 20), 12], "pier": [Vector2i(31, 36), 12],
	"bridge": [Vector2i(24, 21), 12], "creek": [Vector2i(17, 13), 12],
	"beach": [Vector2i(52, 38), 12], "barn": [Vector2i(4, 12), 12], "garden_noon": [Vector2i(29, 28), 12], "garden_evening": [Vector2i(31, 27), 17.5],
	"garden_night": [Vector2i(31, 27), 21], "cave": [Vector2i(53, 9), 12]} # last: the cave may stop the frames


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
	var time = root.get_node("GameTime")
	time.paused = true
	farm.leave_house()
	if OS.get_cmdline_user_args().has("built"):
		var pr := root.get_node("Progress")
		pr.buildings["greenhouse"] = -10
		pr.buildings["barn"] = -10
		farm.refresh_greenhouse()
		farm.barn_herd.refresh_building()
	if OS.get_cmdline_user_args().has("map"):
		await _capture_map(main, farm, out)
		quit()
		return
	for spot: String in _spots:
		farm.player.global_position = Vector2(_spots[spot][0] * 16) + Vector2(8, 8)
		time.total_minutes = int(_spots[spot][1] * 60)
		for i in 90:
			await process_frame
		var img := root.get_texture().get_image()
		img.save_png(out.path_join(spot + ".png"))
		var s := img.get_width() / 640 # the window renders at an integer multiple of 640x360
		var mid := img.get_region(Rect2i(160 * s, 90 * s, 320 * s, 180 * s))
		mid.resize(960, 540, Image.INTERPOLATE_NEAREST)
		mid.save_png(out.path_join(spot + "_zoom.png"))
		if spot == "hud_house":
			var hud := img.get_region(Rect2i(400 * s, 0, 240 * s, 80 * s))
			hud.resize(960, 320, Image.INTERPOLATE_NEAREST)
			hud.save_png(out.path_join("hud_zoom.png"))
	quit()


func _capture_map(main: Node, farm: Node, out: String) -> void:
	main.get_node("HUD").visible = false
	farm.player.visible = false
	var view := Vector2i(640, 360)
	var size: Vector2i = load("res://scripts/data/world_db.gd").MAP_SIZE * 16
	var canvas := Image.create(size.x, size.y, false, Image.FORMAT_RGB8)
	var xs := range(view.x / 2, size.x - view.x / 2, view.x) + [size.x - view.x / 2]
	var ys := range(view.y / 2, size.y - view.y / 2, view.y) + [size.y - view.y / 2]
	for cy: int in ys:
		for cx: int in xs:
			farm.player.global_position = Vector2(cx, cy)
			farm.player.get_node("Camera2D").reset_smoothing()
			for i in 30:
				await process_frame
			var img := root.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			img.resize(view.x, view.y, Image.INTERPOLATE_NEAREST) # back to 1 px per game pixel
			canvas.blit_rect(img, Rect2i(Vector2i.ZERO, view), Vector2i(cx, cy) - view / 2)
	canvas.save_png(out.path_join("map.png"))
