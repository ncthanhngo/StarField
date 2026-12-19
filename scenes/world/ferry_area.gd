class_name FerryArea
extends LayoutZone
## Bến đò, the old ferry landing south of the village, laid out like the farm
## (assets/maps/ferry_kind.png + ferry_height.png, ground art ferry_terrain.png): the lane
## comes over a wooded rise and down stone stairs, a road runs along the bank above the sand,
## a creek off the rise passes under the road's plank bridge into the wide river, a plank
## pier with the ferry boat moored beside it, a thatched tea hut by its vegetable garden. Fishing works from the bank and the pier (its water joins map.river /
## fishable); shells and clams wash up on the sand each morning (Forage.shore_cells).
## The ferryman rows over to the islet (IsletArea) by day for a fare, the way back included.

signal beach_reached # walked off the east end of the sand: on to Bãi Nam

const SIZE := Vector2i(40, 24) # = the layout pictures' size
const BOAT_TEX: Texture2D = preload("res://assets/sprites/ferry_boat.png")
const HUT_TEX: Texture2D = preload("res://assets/sprites/tea_hut.png")
const SIGN_TEX: Texture2D = preload("res://assets/sprites/signpost.png")
const LANE_COL := 20 # the lane from the village runs in columns 19 and 20
const SAND := Rect2i(2, 12, 38, 4) # the road (2 rows) and the sand below it
const WATER_ROW := 16
const PIER := Rect2i(19, 16, 2, 4)
const HUT_CELL := Vector2i(9, 11) # bottom-centre of the hut
const KILN_TEX: Texture2D = preload("res://assets/sprites/lo_gom.png")
const KILN_CELL := Vector2i(30, 11) # bottom-centre of Chị Thoa's pottery kiln (NewcomerDB)
const MILL_TEX: Texture2D = preload("res://assets/sprites/watermill.png")
const MILL_CELL := Vector2i(4, 15) # bottom-centre of the water mill, its wheel in the river (FarmScenery)
const TEA_PRICE := 30
const TEA_ENERGY := 50
const FARE := 40
const FERRY_HOURS := [6, 18] # the ferryman rows out between these hours
const P_STRING := Color("5e3434") # the cord (art_palette WOOD_DARK)
const LANTERN_TEX: Texture2D = preload("res://assets/sprites/lantern.png")
## Lễ Cầu Ngư of year 3 (MQ37): StoryDB.LANTERNS paper lanterns on two strings along the water's
## edge, either side of the pier, hung one by one (Year3Story.hang_lanterns).
const LANTERN_ROW := 15
const LANTERN_RUNS: Array[Vector2i] = [Vector2i(9, 18), Vector2i(22, 31)] # first and last column of each string
const LANTERN_POST := Vector2i(8, 14) # where the strings are hung from

var exit_hint: Array = []
var shore_cells: Array[Vector2i] = [] # sand cells (world) where shells wash up
var tea: Interactable
var kiln: Interactable
var mill: Interactable
var boat: Interactable
## Where the ride back from the islet puts the player down: the end of the pier.
var pier_spot := Vector2.ZERO
var east_spot := Vector2.ZERO # where the player comes back from Bãi Nam
var east_hint: Array = []
var lantern_post: Interactable
var lanterns: Array[Sprite2D] = []
var lantern_glows: Array[Node2D] = [] # set by Farm once the day cycle exists
var _strings: Array[Line2D] = []
var _taken: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	super("ferry")
	garden_rows = [6, 7] # the garden by the tea hut
	fresh = false # its picture paints the open sea as WATER (the creek is too narrow to fish)
	entry_spot = position + Vector2(LANE_COL * TILE, 28)
	_rng.seed = 8383


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	super(map, ground) # ground, art, river and creek, bridges, rock face, ledges, woods, edges
	var origin := Vector2i(position / TILE)
	for y in SIZE.y:
		for x in SIZE.x:
			if layout.kind(Vector2i(x, y)) != FarmLayout.GRASS:
				_taken[Vector2i(x, y)] = true
	var mill_yard := Rect2i(MILL_CELL.x - 3, MILL_CELL.y - 3, 7, 4)
	for y in SIZE.y:
		for x in SIZE.x:
			var c := Vector2i(x, y)
			if layout.kind(c) == FarmLayout.SAND and absi(x - LANE_COL) > 2 and not mill_yard.has_point(c):
				shore_cells.append(origin + c)
	# the boat beside the pier, the tea hut on the bank, a signpost by the lane
	var hull := Sprite2D.new()
	hull.texture = BOAT_TEX
	hull.position = position + Vector2((PIER.end.x + 2) * TILE, (WATER_ROW + 2) * TILE + 4)
	hull.material = map.sway(0.3)
	map._entities.add_child(hull)
	boat = map._add_interactable(hull, "Đi đò sang Cồn Giữa Sông (%dG)" % FARE, Vector2(-30, 4), Vector2(28, 24))
	boat.needs_interact = true
	pier_spot = _world(Vector2i(PIER.end.x - 1, PIER.end.y - 1)) + Vector2(8, 12)
	var east := Area2D.new()
	east.name = "EastExit"
	east.collision_layer = 0
	east.collision_mask = 2
	add_rect_shape(east, Rect2(SIZE.x * TILE - 8, SAND.position.y * TILE, 8, SAND.size.y * TILE))
	east.body_entered.connect(func(_b: Node2D) -> void: beach_reached.emit())
	add_child(east)
	east_spot = position + Vector2(SIZE.x * TILE - 28, (SAND.position.y + 1) * TILE + 8)
	east_hint = [position + Vector2(SIZE.x * TILE - 16, SAND.position.y * TILE), "Lối ra → Bãi Nam (đi tiếp về phía Đông)"]
	var hut := map.add_prop("TeaHut", HUT_TEX, _world(HUT_CELL) + Vector2(8, 15), Rect2(-26, -20, 52, 18), Rect2(), 56.0)
	tea = map._add_interactable(hut, "Quán nước: trà đá %dG (+%d thể lực)" % [TEA_PRICE, TEA_ENERGY], Vector2(0, -4), Vector2(48, 12))
	tea.needs_interact = true
	_mark(Rect2i(HUT_CELL.x - 2, HUT_CELL.y - 3, 5, 4))
	var lo := map.add_prop("Kiln", KILN_TEX, _world(KILN_CELL) + Vector2(8, 15), Rect2(-22, -10, 44, 9), Rect2(), 48.0)
	kiln = map._add_interactable(lo, "Lò gốm", Vector2(0, 4), Vector2(44, 10))
	kiln.needs_interact = true
	_mark(Rect2i(KILN_CELL.x - 5, KILN_CELL.y - 4, 11, 5))
	var mill_house := map.add_prop("WaterMill", MILL_TEX, _world(MILL_CELL) + Vector2(8, 16), Rect2(-22, -20, 44, 18), Rect2(), 0.0)
	mill = map._add_interactable(mill_house, "Cối xay nước", Vector2(-10, 2), Vector2(20, 10))
	mill.needs_interact = true
	map.glows.append([_world(MILL_CELL) + Vector2(8, -20), 34.0])
	_mark(mill_yard)
	map.add_prop("Signpost", SIGN_TEX, _world(Vector2i(LANE_COL + 1, 5)) + Vector2(8, 15), Rect2(-3, -4, 6, 4), Rect2(), 8.0)
	_mark(Rect2i(LANE_COL + 1, 5, 1, 1))
	_add_lantern_strings(map)
	_plant_trees(map)
	for i in 60:
		var c := Vector2i(_rng.randi_range(1, SIZE.x - 2), _rng.randi_range(1, SAND.position.y - 1))
		if not _taken.has(c):
			map._ground_decal(DecorCatalog.pick(DecorCatalog.FLOWERS if i % 3 == 0 else DecorCatalog.TUFTS, _rng),
				_world(c) + Vector2(8, 14))
	add_exit(Rect2((LANE_COL - 1) * TILE, 0, 32, 8))
	exit_hint = [position + Vector2(LANE_COL * TILE, 16), "Lối về → Làng Vĩnh Hy (đi tiếp về phía Bắc)"]


func _add_lantern_strings(map: MapBuilder) -> void:
	var post := Node2D.new()
	post.name = "LanternPost"
	post.position = _world(LANTERN_POST) + Vector2(8, 14)
	map._entities.add_child(post)
	lantern_post = map._add_interactable(post, "Dây đèn dọc bến: treo đèn lồng", Vector2(0, -4), Vector2(16, 14))
	lantern_post.needs_interact = true
	for run in LANTERN_RUNS:
		var line := Line2D.new()
		line.width = 1.0
		line.default_color = P_STRING
		line.add_point(_world(Vector2i(run.x, LANTERN_ROW)) + Vector2(0, -10))
		line.add_point(_world(Vector2i(run.y + 1, LANTERN_ROW)) + Vector2(0, -10))
		line.visible = false
		map._entities.add_child(line)
		_strings.append(line)
		for x in range(run.x, run.y + 1):
			var s := Sprite2D.new()
			s.texture = LANTERN_TEX
			s.position = _world(Vector2i(x, LANTERN_ROW)) + Vector2(8, 0)
			s.visible = false
			map._entities.add_child(s)
			lanterns.append(s)
		_mark(Rect2i(run.x, LANTERN_ROW, run.y - run.x + 1, 1))
	_mark(Rect2i(LANTERN_POST.x, LANTERN_POST.y, 1, 1))


## Shows the first `hung` lanterns (and their glow, and the strings once any hangs).
func refresh_lanterns(hung: int) -> void:
	for i in lanterns.size():
		lanterns[i].visible = i < hung
		if i < lantern_glows.size():
			lantern_glows[i].visible = i < hung
	for line in _strings:
		line.visible = hung > 0


## Sells a glass of iced tea for energy. Returns false without the money.
func buy_tea() -> bool:
	if not GameState.spend_gold(TEA_PRICE):
		GameState.notify("Không đủ %dG mua trà đá." % TEA_PRICE)
		Sfx.play("error")
		return false
	GameState.add_energy(TEA_ENERGY)
	Sfx.play("eat")
	GameState.notify("Ly trà đá mát lạnh bên sông (+%d thể lực)." % TEA_ENERGY)
	return true


func ferry_running(hour: float) -> bool:
	return hour >= FERRY_HOURS[0] and hour < FERRY_HOURS[1]


## Pays the fare for the ride to the islet. Returns false (with a message) when the
## ferryman is off for the night or the money is short.
func pay_fare() -> bool:
	if not ferry_running(GameTime.get_day_hour()):
		GameState.notify("Ông lái đò đã về nghỉ. Đò chạy từ %d:00 đến %d:00." % FERRY_HOURS)
		Sfx.play("error")
		return false
	if not GameState.spend_gold(FARE):
		GameState.notify("Không đủ %dG tiền đò." % FARE)
		Sfx.play("error")
		return false
	return true


func _plant_trees(map: MapBuilder) -> void:
	var cells: Array[Vector2i] = []
	for y in range(1, SAND.position.y):
		for x in range(-1, SIZE.x + 1):
			cells.append(Vector2i(x, y))
	map._shuffle(cells)
	for local in cells:
		var edge := mini(local.x, SIZE.x - 1 - local.x)
		if _rng.randf() > (0.75 if edge < 2 or local.y < 2 else 0.1):
			continue
		var spec := DecorCatalog.pick_tree(_rng)
		var tex := DecorCatalog.tex(spec[0])
		var w := ceili(tex.get_width() / float(TILE))
		var h := ceili(tex.get_height() / float(TILE))
		var base := Rect2i(local.x - w / 2, local.y - h / 2, w, h / 2 + 1)
		if _hits(base) or base.end.y > SAND.position.y:
			continue
		var trunk_w: float = spec[2]
		var tree := map.add_prop("Tree", tex, _world(local) + Vector2(8, 14), Rect2(-trunk_w * 0.5, -10, trunk_w, 8),
			Rect2(), tex.get_width() * 0.62)
		(tree.get_node("Sprite") as Sprite2D).material = map.sway(1.4 if h >= 4 else 0.9)
		_mark(base)


func _world(local: Vector2i) -> Vector2:
	return position + Vector2(local * TILE)


func _mark(r: Rect2i) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			_taken[Vector2i(x, y)] = true


func _hits(r: Rect2i) -> bool:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if _taken.has(Vector2i(x, y)):
				return true
	return false
