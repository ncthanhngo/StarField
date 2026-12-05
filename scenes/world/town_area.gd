class_name TownArea
extends Zone
## Làng Bến Sông, the village south of the farm. Painted onto the farm's ground layer far
## off the map: a lane in from the north, a main street with three shops, a cobbled square
## with a fountain and benches, a second street with two more shops, lamps, a ring of trees.
## Shop doors open that shop's window (ShopDB) during its opening hours. Villagers
## (TownDB) wander near their homes in their hours; on festival days they gather around
## the fountain and the square is hung with flags.

const SIZE := Vector2i(48, 26)
const SHOPS_TEX: Texture2D = preload("res://assets/sprites/town_shops.png")
const FOUNTAIN_TEX: Texture2D = preload("res://assets/sprites/fountain.png")
const BENCH_TEX: Texture2D = preload("res://assets/sprites/bench.png")
const COBBLE_TEX: Texture2D = preload("res://assets/sprites/cobble.png")
const LAMP_TEX: Texture2D = preload("res://assets/sprites/lamp_post.png")
const BUNTING_TEX: Texture2D = preload("res://assets/sprites/bunting.png")
## Where villagers stand during a festival (local cells around the fountain).
const FESTIVAL_SPOTS: Array[Vector2i] = [Vector2i(24, 14), Vector2i(20, 16), Vector2i(28, 16), Vector2i(21, 19),
	Vector2i(27, 19), Vector2i(24, 20)]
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
const STREETS: Array[int] = [10, 21] # rows of the two streets (2 rows each)
const SQUARE := Rect2i(16, 12, 16, 9)
const LAMPS: Array[Vector2i] = [Vector2i(15, 9), Vector2i(33, 9), Vector2i(14, 23), Vector2i(34, 23)]
const BENCHES: Array[Vector2i] = [Vector2i(19, 14), Vector2i(29, 14), Vector2i(19, 19), Vector2i(29, 19)]

var doors: Dictionary = {} # shop id -> Interactable
var window_rects: Array[Rect2] = []
var lamps: Array[Sprite2D] = []
var exit_hint: Array = []
var villagers: Dictionary = {} # id -> Villager
var festival_decor: Array[Sprite2D] = []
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
	for row in STREETS:
		_mark_path(paths, Rect2i(3, row, SIZE.x - 6, 2))
	_mark_path(paths, Rect2i(3, STREETS[0], 2, STREETS[1] - STREETS[0]))
	_mark_path(paths, Rect2i(SIZE.x - 5, STREETS[0], 2, STREETS[1] - STREETS[0]))
	paint_ground(map, ground, SIZE, paths)
	_make_square(map)
	for id in DOORS:
		_make_shop(map, id)
	for c in LAMPS:
		var lamp := map.add_prop("LampPost", LAMP_TEX, _world(c) + Vector2(8, 15), Rect2(-3, -4, 6, 4),
			Rect2(0, 0, 16, 32), 10.0)
		var sprite: Sprite2D = lamp.get_node("Sprite")
		sprite.region_enabled = false
		sprite.hframes = 2
		sprite.offset = Vector2(-8, -32)
		lamps.append(sprite)
		_taken[c] = true
	_plant_trees(map)
	for id in TownDB.VILLAGER_ORDER:
		var v := Villager.new()
		v.setup(id, _spot(TownDB.VILLAGERS[id].home))
		map._entities.add_child(v)
		v.set_present(false)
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


## Who is out and where, for `day` at `hour`. Cheap when nothing changed.
func refresh(day: int, hour: float) -> void:
	var fest := TownDB.festival(day)
	var at_fest: bool = not fest.is_empty() and hour >= fest.hours[0] and hour < fest.hours[1]
	if day != _day or at_fest != _at_festival:
		_day = day
		_at_festival = at_fest
		for s in festival_decor:
			s.visible = not fest.is_empty()
		var i := 0
		for id in TownDB.VILLAGER_ORDER:
			var spot: Vector2i = FESTIVAL_SPOTS[i] if at_fest else TownDB.VILLAGERS[id].home
			villagers[id].go_home(_spot(spot))
			i += 1
	for v: Villager in villagers.values():
		var h: Array = v.data.hours
		var out: bool = at_fest or (hour >= h[0] and hour < h[1])
		if out != v.present:
			v.set_present(out)


func is_festival_now(day: int, hour: float) -> bool:
	var fest := TownDB.festival(day)
	return not fest.is_empty() and hour >= fest.hours[0] and hour < fest.hours[1]


func _spot(local: Vector2i) -> Vector2:
	return _world(local) + Vector2(8, 14)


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
