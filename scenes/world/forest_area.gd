class_name ForestArea
extends Zone
## Pine forest west of the farm, past the boulder at its west exit. Painted onto the farm's
## ground layer far off the map: a trail in from the east, a ring of dense border trees,
## and plenty of trees and rocks to harvest. Felled trees regrow over the nights.
## Its landmark is the waterfall (thác) in the north: a mossy rock face pouring into
## a pool where the stream fish live (ItemDB "falls"), reached by a spur off the trail.

const SIZE := Vector2i(40, 26)
const TRAIL_ROW := 12
const BORDER := 2 # rows/columns of uncuttable border trees
const FALLS_TEX: Texture2D = preload("res://assets/sprites/waterfall.png")
const SIGN_TEX: Texture2D = preload("res://assets/sprites/signpost.png")
const POOL := Rect2i(15, 6, 10, 4)
const CLIFF := Rect2i(15, 2, 10, 4) # rock face above the pool; the falls are in its middle
const FALLS_AREA := Rect2i(13, 0, 14, 11) # kept clear of trees and rocks
const SPUR_COL := 20 # the path from the trail up to the pool runs in columns 19 and 20

var spawns: Array[Dictionary] = [] # resources for the ResourceField
var exit_hint: Array = [] # [world pos, text]
var free_cells: Array[Vector2i] = [] # open ground off the trail, for forage
var falls_hint: Array = []
var falls: Sprite2D
## The old path up to Chùa Núi at the trail's west end (MountainArea; mended in chapter 7).
var mountain_path: Interactable
var mountain_spot := Vector2.ZERO # where the player comes back down from the mountain
var _rng := RandomNumberGenerator.new()
var _taken: Dictionary = {} # cells reserved by trunks, rocks and the trail


func _init() -> void:
	super("forest")
	outdoor = true
	bounds = Rect2(position, Vector2(SIZE * TILE))
	entry_spot = position + Vector2(SIZE.x * TILE - 28, TRAIL_ROW * TILE + 18)
	_rng.seed = 5151


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	var origin := Vector2i(position / TILE)
	var trail: Dictionary = {}
	for x in range(14, SIZE.x):
		for dy in 2:
			trail[origin + Vector2i(x, TRAIL_ROW + dy)] = true
	for y in range(POOL.end.y, TRAIL_ROW):
		for dx in 2:
			trail[origin + Vector2i(SPUR_COL - 1 + dx, y)] = true
	paint_ground(map, ground, SIZE, trail)
	for c in trail:
		for d in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN]:
			_taken[c + d] = true
	_make_falls(map, origin)
	map.add_prop("Signpost", SIGN_TEX, position + Vector2((SIZE.x - 4) * TILE + 8, (TRAIL_ROW - 1) * TILE + 15),
		Rect2(-3, -4, 6, 4), Rect2(), 8.0)
	_taken[origin + Vector2i(SIZE.x - 4, TRAIL_ROW - 1)] = true
	var post := map.add_prop("MountainSign", SIGN_TEX, position + Vector2(15 * TILE + 8, (TRAIL_ROW - 1) * TILE + 15),
		Rect2(-3, -4, 6, 4), Rect2(), 8.0)
	_taken[origin + Vector2i(15, TRAIL_ROW - 1)] = true
	mountain_path = map._add_interactable(post, "Lối mòn lên Chùa Núi", Vector2(-16, 12), Vector2(16, 32))
	mountain_path.needs_interact = true
	mountain_spot = position + Vector2(15 * TILE + 8, TRAIL_ROW * TILE + 14)
	_plant_trees(map, origin)
	_scatter_rocks(origin)
	for y in range(BORDER, SIZE.y - BORDER):
		for x in range(BORDER, SIZE.x - BORDER):
			if not _taken.has(origin + Vector2i(x, y)):
				free_cells.append(origin + Vector2i(x, y))
	_scatter_decor(map, origin)
	add_edges(SIZE)
	add_exit(Rect2(SIZE.x * TILE - 8, TRAIL_ROW * TILE, 8, 32))
	exit_hint = [position + Vector2(SIZE.x * TILE - 16, TRAIL_ROW * TILE + 16), "Lối về → Nông trại (đi tiếp về phía Đông)"]
	falls_hint = [position + Vector2(SPUR_COL * TILE, POOL.end.y * TILE + 8),
		"Thác Rừng Thông: hồ có cá bống suối và cá anh vũ hiếm"]


func _process(_delta: float) -> void:
	if falls != null and falls.is_visible_in_tree():
		falls.frame = (Time.get_ticks_msec() / 110) % 4


## The rock face with the waterfall and the pool below it (fishable everywhere).
func _make_falls(map: MapBuilder, origin: Vector2i) -> void:
	for y in range(FALLS_AREA.position.y, FALLS_AREA.end.y):
		for x in range(FALLS_AREA.position.x, FALLS_AREA.end.x):
			_taken[origin + Vector2i(x, y)] = true
	var water: Dictionary = {}
	for y in range(POOL.position.y, POOL.end.y):
		for x in range(POOL.position.x, POOL.end.x):
			var corner := (x == POOL.position.x or x == POOL.end.x - 1) and y == POOL.end.y - 1
			if not corner:
				water[origin + Vector2i(x, y)] = true
	add_water(map, water, water)
	var rock := StaticBody2D.new()
	rock.name = "Cliff"
	add_child(rock)
	add_rect_shape(rock, Rect2(Vector2(CLIFF.position * TILE), Vector2(CLIFF.size * TILE)))
	falls = Sprite2D.new()
	falls.name = "Waterfall"
	falls.texture = FALLS_TEX
	falls.hframes = 4
	falls.centered = false
	falls.position = Vector2(SPUR_COL * TILE - 48, POOL.position.y * TILE - 60)
	add_child(falls)
	# boulders on both sides of the falls close the rock face off
	for x in [CLIFF.position.x, CLIFF.position.x + 1, CLIFF.end.x - 2, CLIFF.end.x - 1]:
		for y in range(CLIFF.position.y + 1, CLIFF.end.y, 2):
			map._ground_decal(DecorCatalog.pick(DecorCatalog.ROCKS, _rng), position + Vector2(x * TILE + 8, y * TILE + 16))
	for i in 6:
		var c := Vector2i(_rng.randi_range(POOL.position.x - 1, POOL.end.x), POOL.end.y)
		if c.x < SPUR_COL - 1 or c.x > SPUR_COL:
			map._ground_decal(DecorCatalog.pick(DecorCatalog.REEDS, _rng), position + Vector2(c * TILE) + Vector2(8, 10))


## Flowers, mushrooms and grass tufts on the open forest floor.
func _scatter_decor(map: MapBuilder, origin: Vector2i) -> void:
	var cells := free_cells.duplicate()
	for i in 70:
		var c: Vector2i = cells[_rng.randi() % cells.size()]
		var list: Array = [DecorCatalog.MUSHROOMS, DecorCatalog.FLOWERS, DecorCatalog.TUFTS, DecorCatalog.TUFTS][i % 4]
		map._ground_decal(DecorCatalog.pick(list, _rng), Vector2(c * TILE) + Vector2(8, 14))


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
