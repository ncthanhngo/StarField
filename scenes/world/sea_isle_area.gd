class_name SeaIsleArea
extends Zone
## Hòn Đảo Xa, a rocky island out at sea, reached in the farm's own rowing boat from the
## dock (Farm._ask_boat). Grass and rocks in the middle, a sand rim where shells wash up
## (Forage.shore_cells) and the sea all round, where the sea fish live (ItemDB "sea").
## The boat at the landing rows the player back to the farm dock.

const SHAPES := preload("res://scripts/data/isle_shapes.gd")
const SIZE := SHAPES.SEA_ISLE_SIZE
const BOAT_TEX: Texture2D = preload("res://assets/sprites/boat.png")
const SAND_TEX: Texture2D = preload("res://assets/sprites/sea_isle_sand.png") # tools/isle_sand_art.gd
const LANDING := Vector2i(18, 6) # sand cell on the north shore where the boat puts in
const LIGHTHOUSE_TEX: Texture2D = preload("res://assets/sprites/lighthouse.png")
const LIGHTHOUSE_CELL := Vector2i(25, 12) # bottom-centre of the lighthouse on the east point

var boat: Interactable
var lighthouse: Interactable # its keeper tells tomorrow's weather (FarmScenery.forecast)
var shore_cells: Array[Vector2i] = [] # sand cells (world) where shells wash up
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	super("sea_isle")
	outdoor = true
	bounds = Rect2(position, Vector2(SIZE * TILE))
	entry_spot = position + Vector2(LANDING * TILE) + Vector2(8, 12)
	_rng.seed = 4747


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	var origin := Vector2i(position / TILE)
	var land: Dictionary = {}
	var sand: Dictionary = {}
	var water: Dictionary = {}
	for y in range(-2, SIZE.y + 2):
		for x in range(-2, SIZE.x + 2):
			var kind := SHAPES.sea_isle(Vector2i(x, y))
			var c := origin + Vector2i(x, y)
			if kind == SHAPES.WATER:
				water[c] = true
			else:
				land[c] = true
				if kind == SHAPES.SAND:
					sand[c] = true
	paint_ground(map, ground, SIZE, {})
	add_ground_art(ground, SAND_TEX)
	var fishable: Dictionary = {}
	for c: Vector2i in water:
		var open := true
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			open = open and water.has(c + d)
		if open:
			fishable[c] = true
	add_water(map, water, fishable, false)
	for c: Vector2i in sand:
		if (c - origin - LANDING).length() > 2.5:
			shore_cells.append(c)
	var hull := Sprite2D.new()
	hull.texture = BOAT_TEX
	hull.position = position + Vector2(LANDING.x * TILE + 8, (LANDING.y - 1) * TILE + 4)
	hull.material = map.sway(0.3)
	map._entities.add_child(hull)
	boat = map._add_interactable(hull, "Chèo thuyền về nông trại", Vector2(0, 12), Vector2(36, 20))
	boat.needs_interact = true
	var tower := map.add_prop("Lighthouse", LIGHTHOUSE_TEX, Vector2((origin + LIGHTHOUSE_CELL) * TILE) + Vector2(8, 16),
		Rect2(-12, -14, 24, 12), Rect2(), 0.0)
	lighthouse = map._add_interactable(tower, "Hải đăng: hỏi thời tiết ngày mai", Vector2(0, 2), Vector2(24, 10))
	lighthouse.needs_interact = true
	map.glows.append([Vector2((origin + LIGHTHOUSE_CELL) * TILE) + Vector2(8, -40), 34.0])
	_decorate(map, origin, land, sand)
	add_edges(SIZE)


## Rocks, tufts, bushes and flowers on the grass; reeds on the sand.
func _decorate(map: MapBuilder, origin: Vector2i, land: Dictionary, sand: Dictionary) -> void:
	var grass: Array = land.keys().filter(func(c: Vector2i) -> bool:
		return not sand.has(c) and (c - origin - LANDING).length() > 2.5 \
			and (c - origin - LIGHTHOUSE_CELL).length() > 2.5)
	grass.sort()
	for i in 40:
		var c: Vector2i = grass[_rng.randi() % grass.size()]
		var list: Array = [DecorCatalog.ROCKS, DecorCatalog.TUFTS, DecorCatalog.BUSHES, DecorCatalog.FLOWERS][i % 4]
		map._ground_decal(DecorCatalog.pick(list, _rng), Vector2(c * TILE) + Vector2(8, 14))
	var beach: Array = sand.keys()
	beach.sort()
	for i in 8:
		var c: Vector2i = beach[_rng.randi() % beach.size()]
		map._ground_decal(DecorCatalog.pick(DecorCatalog.REEDS, _rng), Vector2(c * TILE) + Vector2(8, 14))
