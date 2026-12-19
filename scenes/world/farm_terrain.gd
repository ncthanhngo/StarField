class_name FarmTerrain
extends RefCounted
## The farm's ground, read from its layout (FarmLayout), part of MapBuilder: fills the
## builder's water, path, garden, island and bridge cells, lays the grass tiles, the painted
## ground art (assets/sprites/farm_terrain.png, from tools/farm_terrain_art.gd) and the
## bridge planks, and makes water, rock faces, woods and plateau edges solid.

const TERRAIN_ART: Texture2D = preload("res://assets/sprites/farm_terrain.png")
const TILE := 16
const LEDGE := 4.0 # px thickness of the wall along a plateau edge
const ISLET_MAX := 24 # cells: a cut-off piece of land up to this size is a fishing rock

var b: MapBuilder
var lay: FarmLayout

func _init(builder: MapBuilder, layout: FarmLayout) -> void:
	b = builder
	lay = layout


## Cells first (before anything is placed), so the builder knows where water and paths are.
func read() -> void:
	for y in b.SIZE.y:
		for x in b.SIZE.x:
			var cell := Vector2i(x, y)
			match lay.kind(cell):
				FarmLayout.WATER, FarmLayout.POOL, FarmLayout.SEA, FarmLayout.REEF:
					b.river[cell] = true
				FarmLayout.BRIDGE:
					b.river[cell] = true
					b.bridge_cells[cell] = true
				FarmLayout.PATH, FarmLayout.STAIRS:
					b._paths[cell] = true
				FarmLayout.SAND, FarmLayout.WET_SAND:
					b.sand[cell] = true
				FarmLayout.FIELD, FarmLayout.CLEARED:
					b.garden[cell] = true
				FarmLayout.FACE, FarmLayout.FOREST, FarmLayout.ROCK:
					b._blocked[cell] = true
					b._no_till[cell] = true
	for cell in b.river:
		b._blocked[cell] = true
		if b.bridge_cells.has(cell):
			continue
		b.river_top[cell.x] = mini(b.river_top.get(cell.x, cell.y), cell.y)
		b.river_bottom[cell.x] = maxi(b.river_bottom.get(cell.x, cell.y), cell.y)
		if lay.kind(cell) == FarmLayout.WATER:
			b.fresh_cells[cell] = true
		if lay.height(cell) > 0:
			b.creek_cells[cell] = true # streams and the mill pond freeze in winter; the sea does not
		var open := true
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = cell + d
			open = open and (b.river.has(n) or not lay.has(n)) and not b.bridge_cells.has(n)
		if open:
			b.fishable[cell] = true
	for x in b.SIZE.x:
		if not b.river_top.has(x):
			b.river_top[x] = 9999 # no water in this column
			b.river_bottom[x] = -9999
	b.garden_cleared = lay.bounds([FarmLayout.CLEARED])
	_find_islands()
	_mark_rough_ground()


## Small land cut off by water (not counting bridges) that does not reach the map edge: a rock
## in the stream to fish from. Bigger islands (the farm's, reached by bridges) are farmland.
func _find_islands() -> void:
	var seen: Dictionary = {}
	for y in b.SIZE.y:
		for x in b.SIZE.x:
			var start := Vector2i(x, y)
			if seen.has(start) or not _land(start):
				continue
			var part: Array[Vector2i] = [start]
			seen[start] = true
			var edge := false
			var i := 0
			while i < part.size():
				var c := part[i]
				i += 1
				edge = edge or c.x == 0 or c.y == 0 or c.x == b.SIZE.x - 1 or c.y == b.SIZE.y - 1
				for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
					var n: Vector2i = c + d
					if lay.has(n) and not seen.has(n) and _land(n):
						seen[n] = true
						part.append(n)
			if not edge and part.size() <= ISLET_MAX:
				for c in part:
					if lay.is_walkable(c):
						b.islands[c] = true
						b._no_till[c] = true # fishing spots (docs/level-design-spec.md, 2.4)


func _land(cell: Vector2i) -> bool:
	return not lay.is_wet(cell) and lay.kind(cell) not in [FarmLayout.BRIDGE, FarmLayout.FACE, FarmLayout.ROCK]


## Grass the painted water or a plateau edge reaches into stays unfarmed.
func _mark_rough_ground() -> void:
	for y in b.SIZE.y:
		for x in b.SIZE.x:
			var cell := Vector2i(x, y)
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var n := cell + Vector2i(dx, dy)
					if lay.has(n) and (b.river.has(n) or (dx * dy == 0 and lay.is_ledge(cell, n))):
						b._no_till[cell] = true


## Tiles, the ground picture, bridges and the solid parts.
func paint() -> void:
	for y in b.SIZE.y:
		for x in b.SIZE.x:
			b._ground.set_cell(Vector2i(x, y), MapBuilder.SRC_TERRAIN, MapBuilder.T_GRASS)
	var art := Sprite2D.new()
	art.name = "TerrainArt"
	art.texture = TERRAIN_ART
	art.centered = false
	art.material = MapBuilder.water_material()
	b._water.add_child(art)
	for cell: Vector2i in b.bridge_cells:
		_bridge_tile(cell)
	for cell in b._paths:
		b.path_cells[cell] = true
	_make_solid()


## Planks run along the bridge: 2 wide, the long way across the water.
func _bridge_tile(cell: Vector2i) -> void:
	var along_y := _run(cell, Vector2i.DOWN) >= _run(cell, Vector2i.RIGHT)
	if along_y:
		var col := 1 if b.bridge_cells.has(cell + Vector2i.LEFT) else 0
		b._bridge.set_cell(cell, MapBuilder.SRC_CAMPING, MapBuilder.T_BRIDGE[col])
	else:
		var row := 1 if b.bridge_cells.has(cell + Vector2i.UP) else 0
		b._bridge.set_cell(cell, MapBuilder.SRC_CAMPING, MapBuilder.T_BRIDGE[row],
			TileSetAtlasSource.TRANSFORM_TRANSPOSE)


## Length of the bridge through `cell` along `dir` (both ways).
func _run(cell: Vector2i, dir: Vector2i) -> int:
	var n := 1
	for s in [1, -1]:
		var c: Vector2i = cell + dir * s
		while b.bridge_cells.has(c):
			n += 1
			c += dir * s
	return n


func _make_solid() -> void:
	var body := StaticBody2D.new()
	body.name = "TerrainBody"
	b._water.add_child(body)
	# Water (not bridges), rock faces and woods: one rect per vertical run in each column.
	for x in b.SIZE.x:
		var y := 0
		while y < b.SIZE.y:
			if not _solid(Vector2i(x, y)):
				y += 1
				continue
			var start := y
			while y < b.SIZE.y and _solid(Vector2i(x, y)):
				y += 1
			b._add_shape(body, Rect2(x * TILE, start * TILE, TILE, (y - start) * TILE))
	# Plateau edges: a thin wall on the line between two cells of different heights.
	for y in b.SIZE.y:
		for x in b.SIZE.x:
			var cell := Vector2i(x, y)
			if _solid(cell):
				continue
			var right := cell + Vector2i.RIGHT
			if lay.has(right) and not _solid(right) and lay.is_ledge(cell, right):
				b._add_shape(body, Rect2((x + 1) * TILE - LEDGE * 0.5, y * TILE, LEDGE, TILE))
			var down := cell + Vector2i.DOWN
			if lay.has(down) and not _solid(down) and lay.is_ledge(cell, down):
				b._add_shape(body, Rect2(x * TILE, (y + 1) * TILE - LEDGE * 0.5, TILE, LEDGE))


func _solid(cell: Vector2i) -> bool:
	var k := lay.kind(cell)
	return k in [FarmLayout.FACE, FarmLayout.FOREST, FarmLayout.ROCK] or lay.is_wet(cell)
