class_name IsletArea
extends Zone
## Cồn Giữa Sông, a sandy islet in the middle of the river, reached by the ferry from the
## landing (FerryArea.ride). A grassy middle with a few trees, a sand rim where shells wash up
## (Forage.shore_cells) and river all round: every river fish plus the islet's own
## (ItemDB "islet"). The moored boat takes the player back. In the middle stands a little
## shrine (miếu): incense lit there once a day draws rare fish closer (Progress.blessed_day).

const SHAPES := preload("res://scripts/data/isle_shapes.gd")
const SIZE := SHAPES.ISLET_SIZE
const BOAT_TEX: Texture2D = preload("res://assets/sprites/ferry_boat.png")
const SAND_TEX: Texture2D = preload("res://assets/sprites/islet_sand.png") # tools/isle_sand_art.gd
const LANDING := Vector2i(20, 6) # sand cell where the boat puts in, on the north shore
const SHRINE_TEX: Texture2D = preload("res://assets/sprites/islet_shrine.png")
const SHRINE_CELL := Vector2i(20, 11) # bottom-centre of the shrine

var boat: Interactable
var shrine: Interactable
var shore_cells: Array[Vector2i] = [] # sand cells (world) where shells wash up
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	super("islet")
	outdoor = true
	bounds = Rect2(position, Vector2(SIZE * TILE))
	entry_spot = position + Vector2(LANDING * TILE) + Vector2(8, 12)
	_rng.seed = 9191


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	var origin := Vector2i(position / TILE)
	var land: Dictionary = {}
	var sand: Dictionary = {}
	var water: Dictionary = {}
	for y in range(-2, SIZE.y + 2):
		for x in range(-2, SIZE.x + 2):
			var kind := SHAPES.islet(Vector2i(x, y))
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
	hull.position = position + Vector2(LANDING.x * TILE + 8, (LANDING.y - 1) * TILE + 2)
	hull.material = map.sway(0.3)
	map._entities.add_child(hull)
	boat = map._add_interactable(hull, "Lên đò về Bến Ghe", Vector2(0, 12), Vector2(48, 20))
	boat.needs_interact = true
	var temple := map.add_prop("Shrine", SHRINE_TEX, position + Vector2(SHRINE_CELL * TILE) + Vector2(8, 15),
		Rect2(-12, -10, 24, 9), Rect2(), 26.0)
	shrine = map._add_interactable(temple, "Thắp nhang ở Miếu Cồn", Vector2(0, 4), Vector2(24, 12))
	shrine.needs_interact = true
	_plant(map, origin, land, sand)
	add_edges(SIZE)


## Incense at the shrine: rare fish come easier for the rest of the day. Once a day.
func light_incense() -> bool:
	if Progress.blessed_day == GameTime.day:
		GameState.notify("Hôm nay bạn đã thắp nhang ở miếu rồi.")
		return false
	Progress.blessed_day = GameTime.day
	Sfx.play("new_day")
	GameState.notify("Bạn thắp nén nhang ở Miếu Cồn. Hôm nay dễ câu được cá hiếm hơn.")
	return true


## A few trees and bushes on the grass, flowers and tufts between them.
func _plant(map: MapBuilder, origin: Vector2i, land: Dictionary, sand: Dictionary) -> void:
	var taken: Dictionary = {}
	for dy in range(-1, 3):
		for dx in range(-2, 3):
			taken[origin + LANDING + Vector2i(dx, dy)] = true
	for y in range(LANDING.y + 1, SHRINE_CELL.y + 3):
		for dx in range(-3, 4):
			taken[origin + Vector2i(SHRINE_CELL.x + dx, y)] = true
	var grass: Array = land.keys().filter(func(c: Vector2i) -> bool: return not sand.has(c))
	map._shuffle(grass)
	var trees := 0
	for c: Vector2i in grass:
		if trees >= 7:
			break
		if taken.has(c) or not grass.has(c + Vector2i.DOWN) or sand.has(c + Vector2i.LEFT) or sand.has(c + Vector2i.RIGHT):
			continue
		var spec := DecorCatalog.pick_tree(_rng)
		var tex := DecorCatalog.tex(spec[0])
		var trunk_w: float = spec[2]
		var tree := map.add_prop("Tree", tex, Vector2(c * TILE) + Vector2(8, 14), Rect2(-trunk_w * 0.5, -10, trunk_w, 8),
			Rect2(), tex.get_width() * 0.62)
		(tree.get_node("Sprite") as Sprite2D).material = map.sway(1.2)
		for dy in range(-2, 2):
			for dx in range(-2, 3):
				taken[c + Vector2i(dx, dy)] = true
		trees += 1
	for i in 30:
		var c: Vector2i = grass[_rng.randi() % grass.size()]
		if not taken.has(c):
			var list: Array = [DecorCatalog.FLOWERS, DecorCatalog.TUFTS, DecorCatalog.BUSHES][i % 3]
			map._ground_decal(DecorCatalog.pick(list, _rng), Vector2(c * TILE) + Vector2(8, 14))
	for i in 10:
		var c: Vector2i = sand.keys()[_rng.randi() % sand.size()]
		if not taken.has(c):
			map._ground_decal(DecorCatalog.pick(DecorCatalog.REEDS, _rng), Vector2(c * TILE) + Vector2(8, 14))
