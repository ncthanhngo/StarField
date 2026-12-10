class_name ForestArea
extends LayoutZone
## Pine forest west of the farm, past the boulder at its west exit, laid out like the farm
## (assets/maps/forest_kind.png + forest_height.png, ground art forest_terrain.png): dense
## woods all round, a trail in from the east over the creek's plank bridge, an overgrown
## rocky ledge in the north-east and a mossy outcrop in the south-west, and plenty of trees
## and rocks to harvest on the open floor. Felled trees regrow over the nights.
## Its landmark is the waterfall (thác) in the north: a stream off a wooded rise pours down
## the rock face into a pool where the stream fish live (ItemDB "falls"), reached by a spur
## off the trail; the creek runs on from the pool south under the trail.

const SIZE := Vector2i(40, 26) # = the layout pictures' size
const TRAIL_ROW := 12
const SIGN_TEX: Texture2D = preload("res://assets/sprites/signpost.png")
const POOL := Rect2i(15, 6, 10, 4)
const SPUR_COL := 20 # the path from the trail up to the pool runs in columns 19 and 20

var spawns: Array[Dictionary] = [] # resources for the ResourceField
var exit_hint: Array = [] # [world pos, text]
var free_cells: Array[Vector2i] = [] # open ground off the trail, for forage
var falls_hint: Array = []
## The old path up to Lăng Ông at the trail's west end (MountainArea; mended in chapter 7).
var mountain_path: Interactable
var mountain_spot := Vector2.ZERO # where the player comes back down from the mountain
var _rng := RandomNumberGenerator.new()
var _taken: Dictionary = {} # cells reserved by trunks, rocks, water, woods and the trail


func _init() -> void:
	super("forest")
	freezes = true
	entry_spot = position + Vector2(SIZE.x * TILE - 28, TRAIL_ROW * TILE + 18)
	_rng.seed = 5151


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	super(map, ground) # ground, art, pool and creek, bridge, rock faces, woods, edges
	var origin := Vector2i(position / TILE)
	for y in SIZE.y:
		for x in SIZE.x:
			var c := Vector2i(x, y)
			if layout.kind(c) != FarmLayout.GRASS:
				for d in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN]:
					_taken[origin + c + d] = true
	map.add_prop("Signpost", SIGN_TEX, position + Vector2((SIZE.x - 4) * TILE + 8, (TRAIL_ROW - 1) * TILE + 15),
		Rect2(-3, -4, 6, 4), Rect2(), 8.0)
	_taken[origin + Vector2i(SIZE.x - 4, TRAIL_ROW - 1)] = true
	var post := map.add_prop("MountainSign", SIGN_TEX, position + Vector2(15 * TILE + 8, (TRAIL_ROW - 1) * TILE + 15),
		Rect2(-3, -4, 6, 4), Rect2(), 8.0)
	_taken[origin + Vector2i(15, TRAIL_ROW - 1)] = true
	mountain_path = map._add_interactable(post, "Lối mòn lên Lăng Ông", Vector2(-16, 12), Vector2(16, 32))
	mountain_path.needs_interact = true
	mountain_spot = position + Vector2(15 * TILE + 8, TRAIL_ROW * TILE + 14)
	_dress_pool(map)
	_plant_trees(origin)
	_scatter_rocks(origin)
	for y in SIZE.y:
		for x in SIZE.x:
			if not _taken.has(origin + Vector2i(x, y)):
				free_cells.append(origin + Vector2i(x, y))
	_scatter_decor(map, origin)
	add_exit(Rect2(SIZE.x * TILE - 8, TRAIL_ROW * TILE, 8, 32))
	exit_hint = [position + Vector2(SIZE.x * TILE - 16, TRAIL_ROW * TILE + 16), "Lối về → Nông trại (đi tiếp về phía Đông)"]
	falls_hint = [position + Vector2(SPUR_COL * TILE, POOL.end.y * TILE + 8),
		"Thác Rừng Thông: hồ có cá bống suối và cá anh vũ hiếm"]


## Reeds along the pool's south shore, either side of the spur.
func _dress_pool(map: MapBuilder) -> void:
	for x in range(POOL.position.x, POOL.end.x):
		var c := Vector2i(x, POOL.end.y)
		if layout.kind(c) == FarmLayout.GRASS and (x < SPUR_COL - 1 or x > SPUR_COL) and _rng.randf() < 0.6:
			map._ground_decal(DecorCatalog.pick(DecorCatalog.REEDS, _rng), position + Vector2(c * TILE) + Vector2(8, 4))


## Flowers, mushrooms and grass tufts on the open forest floor.
func _scatter_decor(map: MapBuilder, origin: Vector2i) -> void:
	var cells := free_cells.duplicate()
	for i in 70:
		var c: Vector2i = cells[_rng.randi() % cells.size()]
		var list: Array = [DecorCatalog.MUSHROOMS, DecorCatalog.FLOWERS, DecorCatalog.TUFTS, DecorCatalog.TUFTS][i % 4]
		map._ground_decal(DecorCatalog.pick(list, _rng), Vector2(c * TILE) + Vector2(8, 14))


## Harvestable trees on the open forest floor (the border woods are the layout's).
func _plant_trees(origin: Vector2i) -> void:
	var cells: Array[Vector2i] = []
	for y in SIZE.y:
		for x in SIZE.x:
			cells.append(Vector2i(x, y))
	_shuffle(cells)
	for local in cells:
		if _rng.randf() > 0.22:
			continue
		var spec := DecorCatalog.pick_tree(_rng)
		var tex := DecorCatalog.tex(spec[0])
		var w := ceili(tex.get_width() / float(TILE))
		var h := ceili(tex.get_height() / float(TILE))
		var trunk := origin + local
		var base := Rect2i(trunk.x - w / 2, trunk.y - h / 2, w, h / 2 + 1)
		if _hits(base):
			continue
		var foot := Vector2(trunk * TILE) + Vector2(8 + _rng.randi_range(-3, 3), 14)
		spawns.append({"kind": "tree" if h >= 4 else "small_tree", "tex": spec[0], "foot": foot,
			"trunk_w": spec[2], "cells": [trunk], "footprint": [], "regrow": true})
		for y in range(base.position.y, base.end.y):
			for x in range(base.position.x, base.end.x):
				_taken[Vector2i(x, y)] = true


func _shuffle(cells: Array[Vector2i]) -> void:
	for i in range(cells.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var t := cells[i]
		cells[i] = cells[j]
		cells[j] = t


func _scatter_rocks(origin: Vector2i) -> void:
	for y in SIZE.y:
		for x in SIZE.x:
			var c := origin + Vector2i(x, y)
			if _taken.has(c) or _rng.randf() > 0.05:
				continue
			var stump := _rng.randf() < 0.3
			var list := DecorCatalog.LOGS if stump else DecorCatalog.ROCKS
			spawns.append({"kind": "stump" if stump else "rock", "tex": DecorCatalog.pick(list, _rng),
				"foot": Vector2(c * TILE) + Vector2(8, 15), "cells": [c], "footprint": []})
			_taken[c] = true


func _hits(r: Rect2i) -> bool:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if _taken.has(Vector2i(x, y)):
				return true
	return false
