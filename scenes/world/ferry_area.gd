class_name FerryArea
extends Zone
## Bến đò, the old ferry landing south of the village: a lane down from the đình, a sandy
## bank along a wide river, a plank pier with the ferry boat moored beside it, and a
## thatched tea hut. Fishing works from the bank and the pier (its water joins map.river /
## fishable); shells and clams wash up on the sand each morning (Forage.shore_cells).
## The ferryman rows over to the islet (IsletArea) by day for a fare, the way back included.

signal beach_reached # walked off the east end of the sand: on to Bãi Nam

const SIZE := Vector2i(40, 24)
const BOAT_TEX: Texture2D = preload("res://assets/sprites/ferry_boat.png")
const HUT_TEX: Texture2D = preload("res://assets/sprites/tea_hut.png")
const SIGN_TEX: Texture2D = preload("res://assets/sprites/signpost.png")
const LANE_COL := 20 # the lane from the village runs in columns 19 and 20
const SAND := Rect2i(2, 12, 36, 4)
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
var _taken: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	super("ferry")
	outdoor = true
	bounds = Rect2(position, Vector2(SIZE * TILE))
	entry_spot = position + Vector2(LANE_COL * TILE, 28)
	_rng.seed = 8383


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	var origin := Vector2i(position / TILE)
	var paths: Dictionary = {}
	for r in [Rect2i(LANE_COL - 1, 0, 2, SAND.position.y), SAND, Rect2i(SAND.end.x, SAND.position.y, SIZE.x - SAND.end.x, SAND.size.y)]:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				paths[origin + Vector2i(x, y)] = true
				_taken[Vector2i(x, y)] = true
	paint_ground(map, ground, SIZE, paths)
	_make_river(map, origin)
	var mill_yard := Rect2i(MILL_CELL.x - 3, MILL_CELL.y - 3, 7, 4)
	for x in range(SAND.position.x, SAND.end.x):
		for y in range(SAND.position.y + 1, SAND.end.y):
			if absi(x - LANE_COL) > 2 and not mill_yard.has_point(Vector2i(x, y)):
				shore_cells.append(origin + Vector2i(x, y))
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
	map.add_prop("Signpost", SIGN_TEX, _world(Vector2i(LANE_COL + 1, 2)) + Vector2(8, 15), Rect2(-3, -4, 6, 4), Rect2(), 8.0)
	_mark(Rect2i(LANE_COL + 1, 2, 1, 1))
	_plant_trees(map)
	for i in 60:
		var c := Vector2i(_rng.randi_range(1, SIZE.x - 2), _rng.randi_range(1, SAND.position.y - 1))
		if not _taken.has(c):
			map._ground_decal(DecorCatalog.pick(DecorCatalog.FLOWERS if i % 3 == 0 else DecorCatalog.TUFTS, _rng),
				_world(c) + Vector2(8, 14))
	add_edges(SIZE)
	add_exit(Rect2((LANE_COL - 1) * TILE, 0, 32, 8))
	exit_hint = [position + Vector2(LANE_COL * TILE, 16), "Lối về → Làng Gành (đi tiếp về phía Bắc)"]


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


## Wide river across the bottom (beyond the zone's sides too), pier planks into it.
func _make_river(map: MapBuilder, origin: Vector2i) -> void:
	var water: Dictionary = {}
	for y in range(WATER_ROW, SIZE.y + 2):
		for x in range(-2, SIZE.x + 2):
			water[origin + Vector2i(x, y)] = true
	var body := StaticBody2D.new()
	body.name = "River"
	add_child(body)
	for c: Vector2i in water:
		var local := c - origin
		map.river[c] = true
		if PIER.has_point(local):
			map.bridge_cells[c] = true
			map._bridge.set_cell(c, MapBuilder.SRC_CAMPING, MapBuilder.T_BRIDGE[local.x - PIER.position.x])
			continue
		var t := map._autotile(c, water)
		map._water.set_cell(c, MapBuilder.SRC_WATER_CORNERS if t[0] else MapBuilder.SRC_WATER, t[1])
		if local.x >= 0 and local.x < SIZE.x and local.y < SIZE.y:
			add_rect_shape(body, Rect2(Vector2(local * TILE), Vector2(TILE, TILE)))
		var open := true
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			open = open and water.has(c + d)
		if open:
			map.fishable[c] = true
	for y in range(WATER_ROW, SIZE.y):
		for x in range(SIZE.x):
			_taken[Vector2i(x, y)] = true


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
