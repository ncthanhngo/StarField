class_name TownArea
extends Zone
## Xóm Trăng Non, the village south of the farm. Painted onto the farm's ground layer far
## off the map: a lane in from the north, a main street with three shops, a cobbled square
## with a fountain and benches, a second street with two more shops, a third street with
## the clinic, the school, the communal hall (đình) and two villagers' homes (BUILDINGS),
## lamps, a ring of trees.
## Shop doors open that shop's window (ShopDB) during its opening hours. Villagers
## (TownDB) follow their daily schedules along the streets (`path`, an A* grid of street
## and square cells); on festival days they gather around the fountain, the square is hung
## with flags and that festival's props come out (game stall, lanterns, carp spot).
## The village pond west of the square has a plank dock: fishing, watering-can refills and
## Vu Lan lanterns work there like on the farm's river (its cells join map.river/fishable).

const SIZE := Vector2i(48, 38)
## The player reached the lane south (to the ferry landing).
signal ferry_reached
## The player reached the lane west (to Bãi Đá Phía Bắc, a LayoutZone).
signal shore_reached

const SIGN_TEX: Texture2D = preload("res://assets/sprites/signpost.png")
const SHOPS_TEX: Texture2D = preload("res://assets/sprites/town_shops.png")
const FOUNTAIN_TEX: Texture2D = preload("res://assets/sprites/fountain.png")
const BENCH_TEX: Texture2D = preload("res://assets/sprites/bench.png")
const COBBLE_TEX: Texture2D = preload("res://assets/sprites/cobble.png")
const LAMP_TEX: Texture2D = preload("res://assets/sprites/lamp_post.png")
const BUNTING_TEX: Texture2D = preload("res://assets/sprites/bunting.png")
const STALL_TEX: Texture2D = preload("res://assets/sprites/stall.png")
const LANTERN_TEX: Texture2D = preload("res://assets/sprites/lantern.png")
const BUILDINGS_TEX: Texture2D = preload("res://assets/sprites/town_buildings.png")
const DINH_TEX: Texture2D = preload("res://assets/sprites/dinh.png")
const DINH_RESTORED_TEX: Texture2D = preload("res://assets/sprites/dinh_restored.png")
## Buildings on the third street: door cell (local, as in DOORS) and frame of
## town_buildings.png (the đình has its own sprite). Villagers go in by `goal_door`.
const BUILDINGS := {
	"clinic": {"door": Vector2i(8, 32), "frame": 0, "name": "Trạm y tế"},
	"school": {"door": Vector2i(16, 32), "frame": 1, "name": "Lớp học"},
	"dinh": {"door": Vector2i(24, 32), "frame": -1, "name": "Đình làng"},
	"nam_house": {"door": Vector2i(33, 32), "frame": 2, "name": "Nhà Ông Năm"},
	"hanh_house": {"door": Vector2i(40, 32), "frame": 3, "name": "Nhà Cô Hạnh"},
}
## Festival props (local cells): the bầu cua stall, riddle lanterns, the carp-release spot.
const STALL_CELL := Vector2i(16, 16)
const LANTERN_CELLS: Array[Vector2i] = [Vector2i(18, 13), Vector2i(30, 13), Vector2i(18, 20), Vector2i(30, 20),
	Vector2i(24, 13)]
const CARP_CELL := Vector2i(24, 18)
## The village pond (local cells) and its dock (two plank columns from the street down).
const POND := Rect2i(5, 12, 10, 4)
const DOCK := Rect2i(9, 12, 2, 2)
## Where villagers stand during a festival (local cells around the fountain).
const FESTIVAL_SPOTS: Array[Vector2i] = [Vector2i(24, 14), Vector2i(20, 16), Vector2i(28, 16), Vector2i(21, 19),
	Vector2i(27, 19), Vector2i(24, 20), Vector2i(26, 13), Vector2i(18, 18)]
## Flag strings over the square (local cell of the left pole).
const BUNTINGS: Array[Vector2i] = [Vector2i(16, 12), Vector2i(28, 12), Vector2i(16, 20), Vector2i(28, 20)]
## Frame order of town_shops.png.
const SHOP_FRAMES := ["general", "blacksmith", "carpenter", "ranch", "diner"]
## shop id -> door cell (local; the door's bottom-centre is that cell's top-left corner).
const DOORS := {
	"ranch": Vector2i(6, 10), "general": Vector2i(12, 10), "blacksmith": Vector2i(36, 10),
	"carpenter": Vector2i(10, 21), "diner": Vector2i(38, 21),
}
const LANE_COL := 24 # the lane from the farm runs in columns 23 and 24
const STREETS: Array[int] = [10, 21, 32] # rows of the three streets (2 rows each)
const SQUARE := Rect2i(16, 12, 16, 9)
const LAMPS: Array[Vector2i] = [Vector2i(15, 9), Vector2i(33, 9), Vector2i(14, 23), Vector2i(34, 23),
	Vector2i(12, 34), Vector2i(20, 34), Vector2i(29, 34), Vector2i(37, 34)]
const BENCHES: Array[Vector2i] = [Vector2i(19, 14), Vector2i(29, 14), Vector2i(19, 19), Vector2i(29, 19)]

var _dinh_sprite: Sprite2D
var doors: Dictionary = {} # shop id -> Interactable
var building_doors: Dictionary = {} # BUILDINGS id -> Interactable
var window_rects: Array[Rect2] = []
var lamps: Array[Sprite2D] = []
var exit_hint: Array = []
var south_hint: Array = [] # [world pos, text] at the lane down to the ferry
var south_spot := Vector2.ZERO # where the player arrives back from the ferry
var shore_spot := Vector2.ZERO # where the player arrives back from Bãi Đá
var shore_hint: Array = []
var villagers: Dictionary = {} # id -> Villager
var festival_decor: Array[Sprite2D] = []
## Festival props: "stall" / "carp" -> Interactable, "lanterns" -> Array of Interactable.
var props: Dictionary = {}
var _prop_nodes: Dictionary = {} # game id -> Array of nodes shown on that festival
var _grid := AStarGrid2D.new()
## shop id -> ShopInterior (set by Farm once the rooms exist).
var shop_rooms: Dictionary = {}
var _day := -1
var _at_festival := false
var _taken: Dictionary = {} # local cells kept free of trees
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	super("town")
	outdoor = true
	bounds = Rect2(position, Vector2(SIZE * TILE))
	entry_spot = position + Vector2(LANE_COL * TILE, 28)
	_rng.seed = 7272


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	var paths: Dictionary = {}
	_mark_path(paths, Rect2i(LANE_COL - 1, 0, 2, STREETS[0]))
	_mark_path(paths, Rect2i(LANE_COL - 1, STREETS[2], 2, SIZE.y - STREETS[2]))
	for row in STREETS:
		_mark_path(paths, Rect2i(3, row, SIZE.x - 6, 2))
	_mark_path(paths, Rect2i(3, STREETS[0], 2, STREETS[2] - STREETS[0]))
	_mark_path(paths, Rect2i(SIZE.x - 5, STREETS[0], 2, STREETS[2] - STREETS[0]))
	_mark_path(paths, Rect2i(0, STREETS[1], 3, 2)) # the lane west to the shore
	_mark(Rect2i(0, STREETS[1] - 1, 3, 4))
	paint_ground(map, ground, SIZE, paths)
	_make_square(map)
	for id in DOORS:
		_make_shop(map, id)
	for id in BUILDINGS:
		_make_building(map, id)
	for c in LAMPS:
		var lamp := map.add_prop("LampPost", LAMP_TEX, _world(c) + Vector2(8, 15), Rect2(-3, -4, 6, 4),
			Rect2(0, 0, 16, 32), 10.0)
		var sprite: Sprite2D = lamp.get_node("Sprite")
		sprite.region_enabled = false
		sprite.hframes = 2
		sprite.offset = Vector2(-8, -32)
		lamps.append(sprite)
		_taken[c] = true
	_make_pond(map)
	_mark(Rect2i(LANE_COL + 1, 1, 1, 1))
	_mark(Rect2i(LANE_COL + 1, SIZE.y - 3, 1, 1))
	_plant_trees(map)
	_make_festival_props(map)
	_scatter_decor(map)
	_build_grid()
	for id in TownDB.VILLAGER_ORDER:
		var v := Villager.new()
		map._entities.add_child(v)
		v.setup(id, self)
		villagers[id] = v
	for c in BUNTINGS:
		var s := Sprite2D.new()
		s.texture = BUNTING_TEX
		s.centered = false
		s.offset = Vector2(0, -32)
		s.position = _world(c) + Vector2(0, 2)
		s.visible = false
		map._entities.add_child(s)
		festival_decor.append(s)
	add_edges(SIZE)
	add_exit(Rect2((LANE_COL - 1) * TILE, 0, 32, 8))
	exit_hint = [position + Vector2(LANE_COL * TILE, 16), "Lối về → Nông trại (đi tiếp về phía Bắc)"]
	var south := Area2D.new()
	south.name = "SouthExit"
	south.collision_layer = 0
	south.collision_mask = 2
	add_rect_shape(south, Rect2((LANE_COL - 1) * TILE, SIZE.y * TILE - 8, 32, 8))
	south.body_entered.connect(func(_b: Node2D) -> void: ferry_reached.emit())
	add_child(south)
	south_hint = [position + Vector2(LANE_COL * TILE, SIZE.y * TILE - 16), "Lối ra → Bến Ghe (đi tiếp về phía Nam)"]
	south_spot = position + Vector2(LANE_COL * TILE, SIZE.y * TILE - 26)
	var west := Area2D.new()
	west.name = "WestExit"
	west.collision_layer = 0
	west.collision_mask = 2
	add_rect_shape(west, Rect2(0, STREETS[1] * TILE, 8, 32))
	west.body_entered.connect(func(_b: Node2D) -> void: shore_reached.emit())
	add_child(west)
	shore_hint = [position + Vector2(16, STREETS[1] * TILE), "Lối ra → Bãi Đá Phía Bắc (đi tiếp về phía Tây)"]
	shore_spot = position + Vector2(36, STREETS[1] * TILE + 16)
	for c in [Vector2i(LANE_COL + 1, 1), Vector2i(LANE_COL + 1, SIZE.y - 3)]:
		map.add_prop("Signpost", SIGN_TEX, _world(c) + Vector2(8, 15), Rect2(-3, -4, 6, 4), Rect2(), 8.0)


## Who is out and where for `day` at `hour`. With `walk`, villagers walk to new spots (the
## player is in town); otherwise they are simply there. Cheap when nothing changed.
func refresh(day: int, hour: float, walk := false) -> void:
	# The restored đình shows once its inauguration has been held (Progress).
	var dinh_tex := DINH_RESTORED_TEX if Progress.inauguration_day > 0 else DINH_TEX
	if _dinh_sprite != null and _dinh_sprite.texture != dinh_tex:
		_dinh_sprite.texture = dinh_tex
	var fest := TownDB.festival(day)
	var at_fest := is_festival_now(day, hour)
	if day != _day:
		_day = day
		for s in festival_decor:
			s.visible = not fest.is_empty()
		for game: String in _prop_nodes:
			var on: bool = not fest.is_empty() and fest.game == game
			for n: Node2D in _prop_nodes[game]:
				n.visible = on
				for a in n.find_children("*", "Area2D", true, false) + ([n] if n is Area2D else []):
					a.set_deferred("monitorable", on)
				if n is StaticBody2D:
					n.collision_layer = 1 if on else 0
	var i := 0
	for id in TownDB.VILLAGER_ORDER:
		var v: Villager = villagers[id]
		var g: Variant = FESTIVAL_SPOTS[i] if at_fest else TownDB.goal_at(id, hour)
		i += 1
		if typeof(g) == typeof(v.goal) and g == v.goal:
			continue
		v.goal = g
		var out_walking: bool = walk and v.present and not v.indoors
		if g is String and g == "shop":
			if out_walking:
				v.walk_to(door_of(id), true, indoor_spot(id))
			else:
				v.place_inside(indoor_spot(id))
		elif g is String: # home, school, ...
			if out_walking:
				v.walk_to(goal_door(id, g), true)
			else:
				v.go_inside(goal_door(id, g))
		elif walk:
			v.walk_to(g)
		else:
			v.place(g)


func is_festival_now(day: int, hour: float) -> bool:
	var fest := TownDB.festival(day)
	return not fest.is_empty() and hour >= fest.hours[0] and hour < fest.hours[1]


## Where a villager stands on a local cell (feet near the cell's bottom).
func spot(local: Vector2i) -> Vector2:
	return _world(local) + Vector2(8, 14)


func door_of(villager: String) -> Vector2i:
	return DOORS[TownDB.VILLAGERS[villager].house]


## The door `villager` goes in by for a schedule place: "home" (their own house if they
## have one, else their shop) or a BUILDINGS id.
func goal_door(villager: String, goal: String) -> Vector2i:
	var data: Dictionary = TownDB.VILLAGERS[villager]
	var place: String = data.get("home", data.house) if goal == "home" else goal
	if BUILDINGS.has(place):
		return BUILDINGS[place].door
	return DOORS[data.house]


## Where `villager` stands inside their shop: keepers behind the counter, others by the door.
func indoor_spot(villager: String) -> Vector2:
	var room: ShopInterior = shop_rooms[TownDB.VILLAGERS[villager].house]
	return room.keeper_spot if TownDB.VILLAGERS[villager].get("keeper", false) else room.guest_spot


## The villager standing inside `shop_id` behind its counter, or null.
func keeper_in(shop_id: String) -> Villager:
	for v: Villager in villagers.values():
		if v.indoors and v.data.house == shop_id and v.data.get("keeper", false):
			return v
	return null


## Where the player comes out of a shop: just below its door.
func door_spot(shop_id: String) -> Vector2:
	return _world(DOORS[shop_id]) + Vector2(0, 14)


func walkable(local: Vector2i) -> bool:
	return _grid.is_in_boundsv(local) and not _grid.is_point_solid(local)


## Street path (world points) from `from` to the local cell `to`; straight there if no path.
func path(from: Vector2, to: Vector2i) -> Array[Vector2]:
	var start := Vector2i(((from - position) / TILE).floor())
	var out: Array[Vector2] = []
	if walkable(start) and walkable(to):
		for c in _grid.get_id_path(start, to):
			out.append(spot(c))
		if not out.is_empty():
			out.pop_front() # the cell they stand on
	if out.is_empty():
		out.append(spot(to))
	return out


## Streets, the lane and the square, minus the fountain, benches and the game stall.
func _build_grid() -> void:
	_grid.region = Rect2i(Vector2i.ZERO, SIZE)
	_grid.cell_size = Vector2(TILE, TILE)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_grid.update()
	_grid.fill_solid_region(_grid.region, true)
	var open: Array[Rect2i] = [Rect2i(LANE_COL - 1, 0, 2, STREETS[0]), SQUARE,
		Rect2i(3, STREETS[0], 2, STREETS[2] - STREETS[0]), Rect2i(SIZE.x - 5, STREETS[0], 2, STREETS[2] - STREETS[0]),
		Rect2i(LANE_COL - 1, STREETS[0], 2, SQUARE.position.y - STREETS[0]),
		Rect2i(LANE_COL - 1, SQUARE.end.y, 2, STREETS[1] - SQUARE.end.y)]
	for row in STREETS:
		open.append(Rect2i(3, row, SIZE.x - 6, 2))
	open.append(DOCK)
	for r in open:
		_grid.fill_solid_region(r, false)
	_grid.fill_solid_region(Rect2i(22, 15, 4, 2), true) # fountain
	for c in BENCHES:
		_grid.fill_solid_region(Rect2i(c, Vector2i(2, 1)), true)
	_grid.fill_solid_region(Rect2i(STALL_CELL, Vector2i(2, 1)), true)


func festival_lanterns() -> Array:
	return _prop_nodes.riddles.duplicate()


## Shows `node` only on the festival whose game is `game` (e.g. a lantern's glow).
func add_festival_node(game: String, node: Node2D) -> void:
	_prop_nodes[game].append(node)
	node.visible = false


## Water tiles (autotiled like the river) with a collision wall, the dock's planks on top.
func _make_pond(map: MapBuilder) -> void:
	var origin := Vector2i(position / TILE)
	var water: Dictionary = {}
	for y in range(POND.position.y, POND.end.y):
		for x in range(POND.position.x, POND.end.x):
			water[origin + Vector2i(x, y)] = true
	var body := StaticBody2D.new()
	body.name = "Pond"
	add_child(body)
	for c: Vector2i in water:
		var local := c - origin
		map.river[c] = true
		map.creek_cells[c] = true # still water: ices over in winter
		if DOCK.has_point(local):
			map.bridge_cells[c] = true
			map._bridge.set_cell(c, MapBuilder.SRC_CAMPING, MapBuilder.T_BRIDGE[local.x - DOCK.position.x])
			continue
		var t := map._autotile(c, water)
		map._water.set_cell(c, MapBuilder.SRC_WATER_CORNERS if t[0] else MapBuilder.SRC_WATER, t[1])
		add_rect_shape(body, Rect2(Vector2(local * TILE), Vector2(TILE, TILE)))
		var open := true
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			open = open and water.has(c + d) and not DOCK.has_point(local + d)
		if open:
			map.fishable[c] = true
	_mark(POND.grow(1))


func _make_festival_props(map: MapBuilder) -> void:
	var stall := map.add_prop("GameStall", STALL_TEX, _world(STALL_CELL) + Vector2(16, 15), Rect2(-14, -6, 28, 6),
		Rect2(), 30.0)
	props["stall"] = map._add_interactable(stall, "Quầy bầu cua tôm cá", Vector2(0, 2), Vector2(30, 10))
	props.stall.needs_interact = true
	_prop_nodes["bau_cua"] = [stall]
	props["lanterns"] = []
	_prop_nodes["riddles"] = []
	for c in LANTERN_CELLS:
		var s := Sprite2D.new()
		s.texture = LANTERN_TEX
		s.position = spot(c)
		s.offset = Vector2(0, -26)
		map._entities.add_child(s)
		var a := map._add_interactable(s, "Lồng đèn có câu đố", Vector2(0, -6), Vector2(12, 12))
		a.needs_interact = true
		props.lanterns.append(a)
		_prop_nodes.riddles.append(s)
	var carp := Node2D.new()
	carp.position = spot(CARP_CELL)
	map._entities.add_child(carp)
	props["carp"] = map._add_interactable(carp, "Thả cá chép tiễn ông Táo", Vector2(0, -8), Vector2(16, 12))
	props.carp.needs_interact = true
	_prop_nodes["carp"] = [carp]


func _mark_path(paths: Dictionary, r: Rect2i) -> void:
	var origin := Vector2i(position / TILE)
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			paths[origin + Vector2i(x, y)] = true
			_taken[Vector2i(x, y)] = true


## Cobbled square between the streets: fountain in the middle, a bench in each corner,
## flower beds along the sides.
func _make_square(map: MapBuilder) -> void:
	var cobble := Sprite2D.new()
	cobble.name = "Square"
	cobble.texture = COBBLE_TEX
	cobble.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	cobble.centered = false
	cobble.region_enabled = true
	cobble.region_rect = Rect2(Vector2.ZERO, Vector2(SQUARE.size * TILE))
	cobble.position = Vector2(SQUARE.position * TILE)
	add_child(cobble)
	_mark(SQUARE.grow(1))
	var center := Vector2(SQUARE.get_center() * TILE)
	map.add_prop("Fountain", FOUNTAIN_TEX, _world_px(center + Vector2(0, 14)), Rect2(-22, -18, 44, 16), Rect2(), 0.0)
	for c in BENCHES:
		map.add_prop("Bench", BENCH_TEX, _world(c) + Vector2(16, 14), Rect2(-14, -10, 28, 8), Rect2(), 30.0)
	for x in range(SQUARE.position.x + 1, SQUARE.end.x - 1, 2):
		for y in [SQUARE.position.y, SQUARE.end.y - 1]:
			if absi(x - LANE_COL) > 3:
				map._ground_decal(DecorCatalog.pick(DecorCatalog.FLOWERS, _rng), _world(Vector2i(x, y)) + Vector2(8, 14))


func _make_shop(map: MapBuilder, id: String) -> void:
	var door_cell: Vector2i = DOORS[id]
	var foot := _world(door_cell)
	var frame := SHOP_FRAMES.find(id)
	var shop := map.add_prop("Shop", SHOPS_TEX, foot, Rect2(-37, -46, 74, 43), Rect2(frame * 80, 0, 80, 80), 90.0)
	var door := map._add_interactable(shop, ShopDB.shop(id).name, Vector2(0, -6), Vector2(16, 12))
	door.needs_interact = true
	doors[id] = door
	for wx in ([-28] if id == "blacksmith" else [-28, 14]):
		window_rects.append(Rect2(foot + Vector2(wx + 2, -32), Vector2(10, 8)))
	if id == "blacksmith":
		window_rects.append(Rect2(foot + Vector2(18, -17), Vector2(8, 7))) # the forge
	_mark(Rect2i(door_cell.x - 3, door_cell.y - 5, 6, 5))
	for dx in [-2, 1]:
		map._ground_decal(DecorCatalog.pick(DecorCatalog.FLOWERS, _rng), foot + Vector2(dx * 16 + 8, -2))


## A clinic, school, cottage (80x80 frame) or the đình (128x96) above the third street.
func _make_building(map: MapBuilder, id: String) -> void:
	var b: Dictionary = BUILDINGS[id]
	var door_cell: Vector2i = b.door
	var foot := _world(door_cell)
	var prop: StaticBody2D
	if b.frame < 0:
		prop = map.add_prop("Dinh", DINH_TEX, foot, Rect2(-58, -40, 116, 38), Rect2(), 120.0)
		_dinh_sprite = prop.get_node("Sprite")
		_mark(Rect2i(door_cell.x - 4, door_cell.y - 6, 8, 6))
		for wx in [-38, 28]:
			window_rects.append(Rect2(foot + Vector2(wx, -40), Vector2(10, 12)))
	else:
		prop = map.add_prop("Building", BUILDINGS_TEX, foot, Rect2(-37, -42, 74, 39), Rect2(b.frame * 80, 0, 80, 80), 90.0)
		_mark(Rect2i(door_cell.x - 3, door_cell.y - 5, 6, 5))
		for wx in [-26, 12]:
			window_rects.append(Rect2(foot + Vector2(wx + 2, -30), Vector2(8, 7)))
	var door := map._add_interactable(prop, b.name, Vector2(0, -6), Vector2(16, 12))
	door.needs_interact = true
	building_doors[id] = door
	for dx in [-3, 2]:
		map._ground_decal(DecorCatalog.pick(DecorCatalog.FLOWERS, _rng), foot + Vector2(dx * 16 + 8, -2))


## A ring of trees around the village, a few more where nothing else stands.
func _plant_trees(map: MapBuilder) -> void:
	var cells: Array[Vector2i] = []
	for y in range(1, SIZE.y + 1):
		for x in range(-1, SIZE.x + 1):
			cells.append(Vector2i(x, y))
	map._shuffle(cells)
	for local in cells:
		var edge := mini(mini(local.x, local.y), mini(SIZE.x - 1 - local.x, SIZE.y - 1 - local.y))
		if _rng.randf() > (0.75 if edge < 2 else 0.06):
			continue
		var spec := DecorCatalog.pick_tree(_rng)
		var tex := DecorCatalog.tex(spec[0])
		var w := ceili(tex.get_width() / float(TILE))
		var h := ceili(tex.get_height() / float(TILE))
		var base := Rect2i(local.x - w / 2, local.y - h / 2, w, h / 2 + 1)
		var canopy := Rect2i(local.x - w / 2, local.y - h + 1, w, h)
		if _hits(base) or (edge >= 2 and _hits(canopy)):
			continue
		var trunk_w: float = spec[2]
		var tree := map.add_prop("Tree", tex, _world(local) + Vector2(8, 14), Rect2(-trunk_w * 0.5, -10, trunk_w, 8),
			Rect2(), tex.get_width() * 0.62)
		(tree.get_node("Sprite") as Sprite2D).material = map.sway(1.4 if h >= 4 else 0.9)
		_mark(base)


## Flowers, tufts and grass patches on the open grass between the streets.
func _scatter_decor(map: MapBuilder) -> void:
	for i in 110:
		var c := Vector2i(_rng.randi_range(1, SIZE.x - 2), _rng.randi_range(1, SIZE.y - 2))
		if _hits(Rect2i(c.x, c.y - 1, 1, 2)):
			continue
		var list: Array = [DecorCatalog.FLOWERS, DecorCatalog.TUFTS, DecorCatalog.GRASS_PATCHES][i % 3]
		map._ground_decal(DecorCatalog.pick(list, _rng), _world(c) + Vector2(8, 14))


func _world(local: Vector2i) -> Vector2:
	return position + Vector2(local * TILE)


func _world_px(local_px: Vector2) -> Vector2:
	return position + local_px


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
