class_name MineFloor
extends Zone
## Floors 2-100 of the mine: one zone rebuilt for every floor from MineGenerator's map.
## Floor and wall tiles come from mine_tiles.png (a row per region; walls autotiled by
## which neighbours are rock too), solid rock and lava / pillars are merged into wide
## collision strips, wall torches light it, and the floor's fixtures stand on it: the rope
## ladder up (at the entry), the lift (every 5th floor), the chest and the spring (rest
## floors). Mine places rocks and creatures on `map`'s cells.

const TILES_TEX: Texture2D = preload("res://assets/sprites/mine_tiles.png")
const ROPE_TEX: Texture2D = preload("res://assets/sprites/mine_rope.png")
const CHEST_TEX: Texture2D = preload("res://assets/sprites/mine_chest.png")
const SPRING_TEX: Texture2D = preload("res://assets/sprites/mine_spring.png")
const TORCH_TEX: Texture2D = preload("res://assets/sprites/mine_torch.png")
const LIFT_TEX: Texture2D = preload("res://assets/sprites/mine_lift.png")
const TORCH_EVERY := 7 # about one torch per this many cells of cave wall facing down
const DECAL_CHANCE := 0.06

signal rope_used
signal lift_used
signal chest_opened
signal spring_used

## The current floor's map (MineGenerator.generate), cells converted to world cells.
var map: Dictionary = {}
var floor_n := 0
var ice: Dictionary = {} # world cell -> true
var lava: Dictionary = {} # world cell -> true
var _tiles: TileMapLayer
var _decals: TileMapLayer # bones and pebbles over the floor (transparent tiles)
var _built: Array[Node] = [] # this floor's nodes, freed on the next build
var _glows: Array[Sprite2D] = []
var _day_cycle: DayCycle
var chest_sprite: Sprite2D
var spring_sprite: Sprite2D


func _init() -> void:
	super("mine")
	dark = true
	bounds = Rect2(position, Vector2(MineGenerator.SIZE * TILE))
	var back := ColorRect.new()
	back.color = Color("1b1420")
	back.position = Vector2(-400, -260)
	back.size = bounds.size + Vector2(800, 520)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.visible = false
	add_child(back)
	backdrop = back
	_tiles = TileMapLayer.new()
	_tiles.name = "Tiles"
	_tiles.tile_set = _tile_set()
	add_child(_tiles)
	_decals = TileMapLayer.new()
	_decals.name = "Decals"
	_decals.tile_set = _tiles.tile_set
	add_child(_decals)


func setup(day_cycle: DayCycle) -> void:
	_day_cycle = day_cycle


## Builds floor `n` from `gen` (MineGenerator.generate): tiles, collision, torches, fixtures.
func build(gen: Dictionary) -> void:
	_clear()
	floor_n = gen.floor
	var origin := Vector2i(position / TILE)
	map = {
		"entry": origin + gen.entry,
		"lift_cell": origin + gen.lift_cell if gen.lift_cell.x >= 0 else Vector2i(-99999, -99999),
		"chest_cell": origin + gen.chest_cell if gen.chest_cell.x >= 0 else Vector2i(-99999, -99999),
		"spring_cell": origin + gen.spring_cell if gen.spring_cell.x >= 0 else Vector2i(-99999, -99999),
		"den": origin + gen.den if gen.den.x >= 0 else Vector2i(-99999, -99999),
		"floor_cells": _shift(gen.floor_cells, origin),
		"wall_cells": _shift(gen.wall_cells, origin),
		"rock_cells": (gen.rock_cells as Array).map(func(c: Vector2i) -> Vector2i: return origin + c),
	}
	ice.clear()
	lava.clear()
	var solid := {}
	for c: Vector2i in gen.wall_cells:
		solid[c] = true
	for c: Vector2i in gen.features:
		match gen.features[c]:
			"ice":
				ice[origin + c] = true
			"lava":
				lava[origin + c] = true
				solid[c] = true
			"pillar":
				solid[c] = true
	var region := MineDB.region_of(floor_n)
	var row: int = region.row
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([floor_n, "decor"])
	_tiles.clear()
	_decals.clear()
	for y in MineGenerator.SIZE.y:
		for x in MineGenerator.SIZE.x:
			var c := Vector2i(x, y)
			var at := Vector2i(x, y)
			if gen.wall_cells.has(c):
				_tiles.set_cell(at, 0, Vector2i(3 + _wall_mask(gen.wall_cells, c), row))
			elif gen.features.has(c):
				_tiles.set_cell(at, 0, Vector2i(19, row))
			else:
				_tiles.set_cell(at, 0, Vector2i(rng.randi() % 3, row))
				if rng.randf() < DECAL_CHANCE:
					_decals.set_cell(at, 0, Vector2i(20 + rng.randi() % 2, row))
	_build_collision(solid)
	_place_torches(gen.wall_cells, gen.floor_cells, rng)
	var t := float(floor_n - region.first) / maxf(region.last - region.first, 1)
	modulate = (region.tint as Color).lerp(region.deep_tint, t)
	entry_spot = _center(map.entry + Vector2i.DOWN)
	_fixtures()


func is_ice(cell: Vector2i) -> bool:
	return ice.has(cell)


## True when `world_pos` is within `margin` px of a lava cell.
func near_lava(world_pos: Vector2, margin: float) -> bool:
	var cell := Vector2i((world_pos / TILE).floor())
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var c := cell + Vector2i(dx, dy)
			if lava.has(c) and Rect2(Vector2(c * TILE), Vector2(TILE, TILE)).grow(margin).has_point(world_pos):
				return true
	return false


func _clear() -> void:
	for n in _built:
		if is_instance_valid(n):
			n.queue_free()
	_built.clear()
	for gl in _glows:
		if is_instance_valid(gl) and _day_cycle:
			_day_cycle.remove_glow(gl)
	_glows.clear()


func _shift(cells: Dictionary, origin: Vector2i) -> Dictionary:
	var out := {}
	for c: Vector2i in cells:
		out[origin + c] = true
	return out


func _center(world_cell: Vector2i) -> Vector2:
	return Vector2(world_cell * TILE) + Vector2(TILE, TILE) * 0.5


## Neighbours that are rock too (N 1, E 2, S 4, W 8); outside the map counts as rock.
func _wall_mask(walls: Dictionary, c: Vector2i) -> int:
	var m := 0
	var bits := [[Vector2i.UP, 1], [Vector2i.RIGHT, 2], [Vector2i.DOWN, 4], [Vector2i.LEFT, 8]]
	for b: Array in bits:
		var n: Vector2i = c + b[0]
		var outside := n.x < 0 or n.y < 0 or n.x >= MineGenerator.SIZE.x or n.y >= MineGenerator.SIZE.y
		if outside or walls.has(n):
			m |= b[1]
	return m


## Solid cells merged into horizontal strips (one shape per run of a row).
func _build_collision(solid: Dictionary) -> void:
	var body := StaticBody2D.new()
	body.name = "Rock"
	add_child(body)
	_built.append(body)
	for y in MineGenerator.SIZE.y:
		var start := -1
		for x in MineGenerator.SIZE.x + 1:
			var s := x < MineGenerator.SIZE.x and solid.has(Vector2i(x, y))
			if s and start < 0:
				start = x
			elif not s and start >= 0:
				add_rect_shape(body, Rect2(start * TILE, y * TILE, (x - start) * TILE, TILE))
				start = -1


## Torches on cave walls whose face looks down on the floor, spread out.
func _place_torches(walls: Dictionary, floors: Dictionary, rng: RandomNumberGenerator) -> void:
	var spots: Array = walls.keys().filter(func(c: Vector2i) -> bool: return floors.has(c + Vector2i.DOWN))
	spots.sort()
	var last := Vector2i(-99, -99)
	for c: Vector2i in spots:
		if c.distance_to(last) < TORCH_EVERY or rng.randf() < 0.4:
			continue
		last = c
		var s := Sprite2D.new()
		s.texture = TORCH_TEX
		s.position = Vector2(c * TILE) + Vector2(8, 6)
		add_child(s)
		_built.append(s)
		if _day_cycle:
			_glows.append(_day_cycle.add_glow(position + s.position, 56.0, Color(1.0, 0.7, 0.35), 0.85, 0.9))


func _fixtures() -> void:
	var rope := _prop(ROPE_TEX, map.entry, Vector2(0, -16))
	var up := _interactable(rope, "Thang dây lên sảnh mỏ (tầng 1)", Vector2(16, 14))
	up.needs_interact = true
	up.interacted.connect(func() -> void: rope_used.emit())
	if MineDB.has_lift(floor_n):
		var lift := _prop(LIFT_TEX, map.lift_cell, Vector2(0, -16))
		var area := _interactable(lift, "Thang máy mỏ", Vector2(20, 16))
		area.needs_interact = true
		area.interacted.connect(func() -> void: lift_used.emit())
	chest_sprite = null
	spring_sprite = null
	if MineDB.is_rest(floor_n):
		chest_sprite = _prop(CHEST_TEX, map.chest_cell, Vector2(0, -8), 2)
		_interactable(chest_sprite, "Rương gỗ", Vector2(16, 16)).interacted.connect(func() -> void: chest_opened.emit())
		spring_sprite = _prop(SPRING_TEX, map.spring_cell, Vector2(0, -8), 2)
		_interactable(spring_sprite, "Mạch nước trong", Vector2(16, 16)).interacted.connect(func() -> void:
			spring_used.emit())
		if _day_cycle:
			_glows.append(_day_cycle.add_glow(_center(map.spring_cell), 30.0, Color(0.4, 0.8, 1.0), 0.6, 0.0))


## A sprite standing on world cell `cell` (feet at the bottom of the cell), in this zone.
func _prop(tex: Texture2D, cell: Vector2i, offset: Vector2, frames := 1) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.hframes = frames
	s.offset = offset
	s.position = _center(cell) - position + Vector2(0, 7)
	add_child(s)
	_built.append(s)
	return s


func _interactable(parent: Node2D, prompt: String, size: Vector2) -> Interactable:
	var area := Interactable.new()
	area.prompt = prompt
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = Vector2(0, -8)
	area.add_child(shape)
	parent.add_child(area)
	return area


## One atlas source over mine_tiles.png: every 16x16 cell is a tile.
func _tile_set() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	var src := TileSetAtlasSource.new()
	src.texture = TILES_TEX
	src.texture_region_size = Vector2i(TILE, TILE)
	var cols := TILES_TEX.get_width() / TILE
	var rows := TILES_TEX.get_height() / TILE
	for y in rows:
		for x in cols:
			src.create_tile(Vector2i(x, y))
	ts.add_source(src, 0)
	return ts
