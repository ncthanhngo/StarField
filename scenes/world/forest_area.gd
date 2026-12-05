class_name ForestArea
extends Zone
## Pine forest east of the farm, reached by the road past the shop. Painted onto the farm's
## ground layer far off the map: a trail in from the west, a ring of dense border trees,
## and plenty of trees and rocks to harvest. Felled trees regrow over the nights.

const SIZE := Vector2i(40, 26)
const TRAIL_ROW := 12
const BORDER := 2 # rows/columns of uncuttable border trees

var spawns: Array[Dictionary] = [] # resources for the ResourceField
var exit_hint: Array = [] # [world pos, text]
var free_cells: Array[Vector2i] = [] # open ground off the trail, for forage
var _rng := RandomNumberGenerator.new()
var _taken: Dictionary = {} # cells reserved by trunks, rocks and the trail


func _init() -> void:
	super("forest")
	outdoor = true
	bounds = Rect2(position, Vector2(SIZE * TILE))
	entry_spot = position + Vector2(28, TRAIL_ROW * TILE + 18)
	_rng.seed = 5151


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	var origin := Vector2i(position / TILE)
	var trail: Dictionary = {}
	for x in range(0, 26):
		for dy in 2:
			trail[origin + Vector2i(x, TRAIL_ROW + dy)] = true
	paint_ground(map, ground, SIZE, trail)
	for c in trail:
		for d in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN]:
			_taken[c + d] = true
	_plant_trees(map, origin)
	_scatter_rocks(origin)
	for y in range(BORDER, SIZE.y - BORDER):
		for x in range(BORDER, SIZE.x - BORDER):
			if not _taken.has(origin + Vector2i(x, y)):
				free_cells.append(origin + Vector2i(x, y))
	add_edges(SIZE)
	add_exit(Rect2(0, TRAIL_ROW * TILE, 8, 32))
	exit_hint = [position + Vector2(16, TRAIL_ROW * TILE + 16), "Lối về → Nông trại (đi tiếp về phía Tây)"]


func _plant_trees(map: MapBuilder, origin: Vector2i) -> void:
	var cells: Array[Vector2i] = []
	for y in range(1, SIZE.y + 1):
		for x in range(-1, SIZE.x + 1):
			cells.append(Vector2i(x, y))
	map._shuffle(cells)
	for local in cells:
		var edge := mini(mini(local.x, local.y), mini(SIZE.x - 1 - local.x, SIZE.y - 1 - local.y))
		var border := edge < BORDER
		if _rng.randf() > (0.8 if border else 0.22):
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
		var trunk_w: float = spec[2]
		if border:
			var tree := map.add_prop("Tree", tex, foot, Rect2(-trunk_w * 0.5, -10, trunk_w, 8), Rect2(),
				tex.get_width() * 0.62)
			(tree.get_node("Sprite") as Sprite2D).material = map.sway(1.4 if h >= 4 else 0.9)
		else:
			spawns.append({"kind": "tree" if h >= 4 else "small_tree", "tex": spec[0], "foot": foot,
				"trunk_w": trunk_w, "cells": [trunk], "footprint": [], "regrow": true})
		for y in range(base.position.y, base.end.y):
			for x in range(base.position.x, base.end.x):
				_taken[Vector2i(x, y)] = true


func _scatter_rocks(origin: Vector2i) -> void:
	for y in range(BORDER, SIZE.y - BORDER):
		for x in range(BORDER, SIZE.x - BORDER):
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
