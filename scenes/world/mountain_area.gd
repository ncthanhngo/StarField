class_name MountainArea
extends Zone
## Lăng Ông: the pagoda up the mountain path from the west end of the forest trail, open once
## the village has mended the road (NewcomerDB.ROAD_TASKS). A stone path climbs from the
## bottom to the pagoda; a cold stream runs down the west side (its own fish, ItemDB
## "mountain"); tea bushes and mountain herbs turn up on the grass (Forage region "mountain").
## Sư Tịnh keeps the pagoda; its offerings table trades (NewcomerDB.ALTAR_TRADES).

const SIZE := Vector2i(32, 24)
const PATH_COL := 16 # the path runs in columns 15 and 16
const TEMPLE_CELL := Vector2i(16, 7) # bottom-centre of the pagoda (its door)
const TEMPLE_TEX: Texture2D = preload("res://assets/sprites/chua_nui.png")
const SIGN_TEX: Texture2D = preload("res://assets/sprites/signpost.png")
const STREAM := Rect2i(3, 0, 4, 24)
const YARD := Rect2i(-5, 0, 11, 5) # Sư Tịnh's yard, relative to the cell before the pagoda door

var altar: Interactable
var free_cells: Array[Vector2i] = [] # open grass for forage
var exit_hint: Array = []
var door_cell := Vector2i.ZERO # world cell in front of the pagoda door
var _taken: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	super("mountain")
	outdoor = true
	bounds = Rect2(position, Vector2(SIZE * TILE))
	entry_spot = position + Vector2(PATH_COL * TILE, (SIZE.y - 2) * TILE + 8)
	_rng.seed = 7373


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	var origin := Vector2i(position / TILE)
	var paths: Dictionary = {}
	for y in range(TEMPLE_CELL.y + 1, SIZE.y):
		for dx in 2:
			paths[origin + Vector2i(PATH_COL - 1 + dx, y)] = true
	for x in range(TEMPLE_CELL.x - 4, TEMPLE_CELL.x + 4): # the yard before the pagoda
		paths[origin + Vector2i(x, TEMPLE_CELL.y + 1)] = true
	paint_ground(map, ground, SIZE, paths)
	for c: Vector2i in paths:
		_taken[c - origin] = true
	var water: Dictionary = {}
	var fishable: Dictionary = {}
	for y in range(-2, SIZE.y + 2):
		for x in range(STREAM.position.x, STREAM.end.x):
			water[origin + Vector2i(x, y)] = true
	for c: Vector2i in water:
		if water.has(c + Vector2i.LEFT) and water.has(c + Vector2i.RIGHT):
			fishable[c] = true
	add_water(map, water, fishable)
	_mark(Rect2i(STREAM.position.x - 1, 0, STREAM.size.x + 2, SIZE.y))
	var temple := map.add_prop("Pagoda", TEMPLE_TEX, _world(TEMPLE_CELL) + Vector2(0, 15), Rect2(-36, -14, 72, 13), Rect2(), 80.0)
	altar = map._add_interactable(temple, "Bàn thờ trước lăng: dâng lễ, đổi đồ", Vector2(0, 4), Vector2(40, 10))
	altar.needs_interact = true
	door_cell = origin + TEMPLE_CELL + Vector2i(0, 1)
	_mark(Rect2i(TEMPLE_CELL.x - 6, 0, 12, TEMPLE_CELL.y + 1))
	_mark(Rect2i(TEMPLE_CELL.x + YARD.position.x, TEMPLE_CELL.y + 1 + YARD.position.y, YARD.size.x, YARD.size.y))
	map.add_prop("Signpost", SIGN_TEX, _world(Vector2i(PATH_COL + 1, SIZE.y - 3)) + Vector2(8, 15), Rect2(-3, -4, 6, 4), Rect2(), 8.0)
	_mark(Rect2i(PATH_COL + 1, SIZE.y - 3, 1, 1))
	_plant_trees(map)
	for y in range(2, SIZE.y - 1):
		for x in range(1, SIZE.x - 1):
			if not _taken.has(Vector2i(x, y)):
				free_cells.append(origin + Vector2i(x, y))
	for i in 50:
		var c := Vector2i(_rng.randi_range(1, SIZE.x - 2), _rng.randi_range(1, SIZE.y - 2))
		if not _taken.has(c):
			map._ground_decal(DecorCatalog.pick(DecorCatalog.FLOWERS if i % 3 == 0 else DecorCatalog.TUFTS, _rng),
				_world(c) + Vector2(8, 14))
	add_edges(SIZE)
	add_exit(Rect2((PATH_COL - 1) * TILE, SIZE.y * TILE - 8, 32, 8))
	exit_hint = [position + Vector2(PATH_COL * TILE, SIZE.y * TILE - 16), "Lối về → Rừng Thông (đi tiếp về phía Nam)"]


## Pines and hill trees on the slopes, thicker toward the edges.
func _plant_trees(map: MapBuilder) -> void:
	var cells: Array[Vector2i] = []
	for y in range(0, SIZE.y):
		for x in range(-1, SIZE.x + 1):
			cells.append(Vector2i(x, y))
	map._shuffle(cells)
	for local in cells:
		var edge := mini(mini(local.x, SIZE.x - 1 - local.x), local.y)
		if _rng.randf() > (0.7 if edge < 2 else 0.08):
			continue
		var spec := DecorCatalog.pick_tree(_rng)
		var tex := DecorCatalog.tex(spec[0])
		var w := ceili(tex.get_width() / float(TILE))
		var h := ceili(tex.get_height() / float(TILE))
		var base := Rect2i(local.x - w / 2, local.y - h / 2, w, h / 2 + 1)
		if _hits(base):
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
