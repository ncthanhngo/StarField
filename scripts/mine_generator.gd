class_name MineGenerator
extends RefCounted
## Grows the cave map of one mine floor (2-100) as plain data, so it can be tested without
## a scene. Same floor on the same day: same cave; another day: another cave.
## Cellular automata: 45% wall noise, smoothed 4 times, then only the largest connected
## floor area is kept. Too small (MIN_FLOOR cells) tries the next seed, up to TRIES; after
## that a hand-made fallback cave. Boss floors open a wide den in the middle.
## Cells are local (0..SIZE-1); MineFloor places them in the world.

const SIZE := Vector2i(40, 28)
const WALL_CHANCE := 0.45
const BOSS_WALL_CHANCE := 0.38
const SMOOTH_STEPS := 4
const MIN_FLOOR := 260
const TRIES := 5
const ENTRY_CLEAR := 3 # no rocks within this many cells of the entry
const FEATURE_TRIES := 60


## The floor's map: {"floor": n, "floor_cells": Dictionary (cell -> true, walkable),
## "wall_cells": Dictionary, "entry": Vector2i (arrive here, rope ladder up), "lift_cell":
## Vector2i or (-1, -1), "chest_cell" / "spring_cell" (rest floors) or (-1, -1),
## "den": Vector2i (boss floors: where the boss waits and the ladder appears) or (-1, -1),
## "features": {cell: "ice" | "lava" | "pillar"} (lava and pillars are solid),
## "rock_cells": Array of cells rocks may stand on, "fallback": bool}.
static func generate(floor_n: int, day: int) -> Dictionary:
	var base := hash([day, floor_n])
	var boss := MineDB.is_boss(floor_n)
	for attempt in TRIES:
		var rng := RandomNumberGenerator.new()
		rng.seed = base + attempt
		var grid := _noise(rng, BOSS_WALL_CHANCE if boss else WALL_CHANCE)
		if boss:
			_carve_ellipse(grid, Vector2(SIZE) * 0.5, Vector2(10, 7))
		for i in SMOOTH_STEPS:
			grid = _smooth(grid)
		var open := _largest_area(grid)
		if open.size() >= MIN_FLOOR:
			return _finish(floor_n, open, rng, false)
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = base
	return _finish(floor_n, _fallback(), rng2, true)


## Flood fill over `cells` from `from` (4 neighbours). Returns the reached cells.
static func reach(cells: Dictionary, from: Vector2i) -> Dictionary:
	var seen := {from: true}
	var todo: Array[Vector2i] = [from]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n := c + d
			if cells.has(n) and not seen.has(n):
				seen[n] = true
				todo.append(n)
	return seen


static func _noise(rng: RandomNumberGenerator, chance: float) -> Array:
	var grid := []
	for y in SIZE.y:
		var row := []
		for x in SIZE.x:
			row.append(_edge(x, y) or rng.randf() < chance)
		grid.append(row)
	return grid


## The outer two rings are always rock, so walls are drawn round every floor cell.
static func _edge(x: int, y: int) -> bool:
	return x < 2 or y < 2 or x >= SIZE.x - 2 or y >= SIZE.y - 2


static func _carve_ellipse(grid: Array, center: Vector2, radius: Vector2) -> void:
	for y in SIZE.y:
		for x in SIZE.x:
			var d := (Vector2(x, y) - center) / radius
			if d.length_squared() <= 1.0 and not _edge(x, y):
				grid[y][x] = false


static func _smooth(grid: Array) -> Array:
	var out := []
	for y in SIZE.y:
		var row := []
		for x in SIZE.x:
			if _edge(x, y):
				row.append(true)
				continue
			var walls := 0
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if (dx != 0 or dy != 0) and grid[y + dy][x + dx]:
						walls += 1
			row.append(walls > 4 or (walls == 4 and grid[y][x]))
		out.append(row)
	return out


static func _largest_area(grid: Array) -> Dictionary:
	var open := {}
	for y in SIZE.y:
		for x in SIZE.x:
			if not grid[y][x]:
				open[Vector2i(x, y)] = true
	var best := {}
	var seen := {}
	for c: Vector2i in open:
		if seen.has(c):
			continue
		var area := reach(open, c)
		seen.merge(area)
		if area.size() > best.size():
			best = area
	return best


## A plain cave when the noise keeps coming out too small: a big hall with a few pillars.
static func _fallback() -> Dictionary:
	var open := {}
	for y in range(3, SIZE.y - 3):
		for x in range(3, SIZE.x - 3):
			if not (x % 8 == 0 and y % 6 == 0):
				open[Vector2i(x, y)] = true
	return reach(open, Vector2i(4, 4))


static func _finish(floor_n: int, open: Dictionary, rng: RandomNumberGenerator, fallback: bool) -> Dictionary:
	var entry := _pick_entry(open)
	# Room to arrive: the cells round the entry are opened up (still joined to the cave).
	for dy in range(0, 3):
		for dx in range(-2, 3):
			var c := entry + Vector2i(dx, dy)
			if not _edge(c.x, c.y):
				open[c] = true
	var out := {"floor": floor_n, "entry": entry, "lift_cell": Vector2i(-1, -1), "chest_cell": Vector2i(-1, -1),
		"spring_cell": Vector2i(-1, -1), "den": Vector2i(-1, -1), "features": {}, "fallback": fallback}
	var taken := {entry: true, entry + Vector2i.DOWN: true}
	if MineDB.has_lift(floor_n):
		out.lift_cell = entry + Vector2i(2 if entry.x < SIZE.x / 2 else -2, 0) # toward the middle, off the outer wall
		taken[out.lift_cell] = true
	if MineDB.is_boss(floor_n):
		out.den = _nearest(open, SIZE / 2)
		taken[out.den] = true
	if MineDB.is_rest(floor_n):
		out.chest_cell = _far_cell(open, entry, rng, 5, taken)
		taken[out.chest_cell] = true
		out.spring_cell = _far_cell(open, entry, rng, 5, taken)
		taken[out.spring_cell] = true
	_place_features(out, open, rng, MineDB.region_of(floor_n).feature, taken)
	var walk := {}
	for c: Vector2i in open:
		var f: String = out.features.get(c, "")
		if f != "lava" and f != "pillar":
			walk[c] = true
	var walls := {}
	for y in SIZE.y:
		for x in SIZE.x:
			var c := Vector2i(x, y)
			if not open.has(c):
				walls[c] = true
	var rocks: Array[Vector2i] = []
	for c: Vector2i in walk:
		var near_entry := absi(c.x - entry.x) <= ENTRY_CLEAR and absi(c.y - entry.y) <= ENTRY_CLEAR
		var near_den: bool = out.den.x >= 0 and c.distance_to(out.den) <= 6.0
		if not near_entry and not near_den and not taken.has(c) and not out.features.has(c):
			rocks.append(c)
	rocks.sort() # dictionary order is insertion order; keep the list stable for the same seed
	out.floor_cells = walk
	out.wall_cells = walls
	out.rock_cells = rocks
	return out


## The arrival: the topmost floor cell nearest the middle, with floor below it.
static func _pick_entry(open: Dictionary) -> Vector2i:
	var best := Vector2i(-1, -1)
	for c: Vector2i in open:
		if not open.has(c + Vector2i.DOWN):
			continue
		if best.x < 0 or c.y < best.y or (c.y == best.y and absi(c.x - SIZE.x / 2) < absi(best.x - SIZE.x / 2)):
			best = c
	return best


static func _nearest(open: Dictionary, to: Vector2i) -> Vector2i:
	var best := Vector2i(-1, -1)
	for c: Vector2i in open:
		if best.x < 0 or c.distance_squared_to(to) < best.distance_squared_to(to):
			best = c
	return best


## A random floor cell at least `dist` cells from `from` with open floor all round it.
static func _far_cell(open: Dictionary, from: Vector2i, rng: RandomNumberGenerator, dist: int, taken: Dictionary) -> Vector2i:
	var cells: Array = open.keys().filter(func(c: Vector2i) -> bool:
		return not taken.has(c) and c.distance_to(from) >= dist and _ring_open(open, c, 1, {}))
	cells.sort()
	if cells.is_empty():
		cells = open.keys().filter(func(c: Vector2i) -> bool: return not taken.has(c))
	return cells[rng.randi() % cells.size()]


## True when every cell in the ring `r` cells round the block [c, c + size) is open and
## free of features: blocking that block then never cuts the cave in two.
static func _ring_open(open: Dictionary, c: Vector2i, size: int, features: Dictionary) -> bool:
	for dy in range(-1, size + 1):
		for dx in range(-1, size + 1):
			var n := c + Vector2i(dx, dy)
			var inside := dx >= 0 and dy >= 0 and dx < size and dy < size
			if not open.has(n) or features.has(n):
				return false
			if inside and features.has(n):
				return false
	return true


## The region's mark on its floors: ice sheets (walkable, slippery), lava pools (2x2 or 1,
## solid, burn on contact) or ancient pillars (single solid cells). A solid block only goes
## where the ring round it is open floor, so the cave always stays in one piece.
static func _place_features(out: Dictionary, open: Dictionary, rng: RandomNumberGenerator, kind: String, taken: Dictionary) -> void:
	if kind == "":
		return
	var cells: Array = open.keys()
	cells.sort()
	var want := 6 + rng.randi() % 5
	var placed := 0
	for i in FEATURE_TRIES:
		if placed >= want:
			break
		var c: Vector2i = cells[rng.randi() % cells.size()]
		if c.distance_to(out.entry) < 4.0 or (out.den.x >= 0 and c.distance_to(out.den) < 7.0):
			continue
		var size := 2 if kind != "pillar" and rng.randf() < 0.6 else 1
		var block: Array[Vector2i] = []
		for dy in size:
			for dx in size:
				block.append(c + Vector2i(dx, dy))
		if block.any(func(b: Vector2i) -> bool: return taken.has(b)):
			continue
		if kind == "ice":
			# Ice is walkable: any open cells will do, a bigger sheet round the pick.
			for b in block:
				out.features[b] = "ice"
			for d: Vector2i in [Vector2i.LEFT, Vector2i.UP, Vector2i(size, 0), Vector2i(0, size)]:
				if open.has(c + d) and not taken.has(c + d):
					out.features[c + d] = "ice"
			placed += 1
		elif _ring_open(open, c, size, out.features):
			for b in block:
				out.features[b] = kind
			placed += 1
