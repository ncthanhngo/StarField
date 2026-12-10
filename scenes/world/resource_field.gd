class_name ResourceField
extends Node
## Trees, stumps, rocks and boulders the player chops or breaks, on the farm and in the
## forest and cave. Owns which cell holds which ResourceNode, applies tool hits, gives the
## drops, frees the ground, and regrows forest trees and cave rocks overnight.
## State changes immediately; the farm's Fx and the nodes animate afterwards.

## A node was broken (Mine listens for rocks on the mine floor).
signal broken(kind: String, cell: Vector2i)

var nodes: Dictionary = {} # hit cell -> ResourceNode
var mine_level := 1 # floor whose rocks stand on cave_cells
## Cells where the current mine floor's rocks may stand: the cave room's on floor 1, the
## generated floor's below (set_cave_cells).
var cave_cells: Array[Vector2i] = []
var _farm: Farm
var _rng := RandomNumberGenerator.new()
var _regrow: Array[Dictionary] = [] # specs of felled forest trees


func setup(farm: Farm) -> void:
	_farm = farm
	_rng.seed = 9090


func spawn(spec: Dictionary) -> ResourceNode:
	var node := ResourceNode.new()
	node.setup(spec)
	_farm.entities.add_child(node)
	for cell: Vector2i in spec.cells:
		nodes[cell] = node
	return node


func at(cell: Vector2i) -> ResourceNode:
	var node: ResourceNode = nodes.get(cell)
	return node if is_instance_valid(node) else null


func count(kind: String) -> int:
	var seen: Dictionary = {}
	for node: ResourceNode in nodes.values():
		if node.kind == kind:
			seen[node] = true
	return seen.size()


## Swings `tool` at `cell`. Returns false when nothing there (the tool does its usual job).
func hit(cell: Vector2i, tool: String) -> bool:
	var node := at(cell)
	if node == null:
		return false
	var data := WorldDB.resource(node.kind)
	if data.tool != tool:
		if tool in ["axe", "pickaxe"]:
			GameState.notify("%s cần dùng %s." % [data.name, ItemDB.get_item_name(data.tool)])
			Sfx.play("error")
			return true
		return false
	# The mining buff (food) adds to the pickaxe's tier.
	var power := GameState.tool_power(tool) + (GameState.buff("mining") if tool == "pickaxe" else 0)
	if power < data.get("min_power", 1):
		# Too tough for the tool's tier: it bounces off, no energy spent.
		node.play_hit((node.global_position - _farm.player.global_position).normalized())
		_farm.player.play_tool(tool)
		Sfx.play("error")
		GameState.notify("%s chưa đủ cứng: %s cần %s %s (nâng cấp ở Lò Rèn trong làng)." % [
			ItemDB.get_item_name(tool), data.name, ItemDB.get_item_name(tool).to_lower(),
			ItemDB.TIER_NAMES[data.get("min_power", 1)]])
		return true
	if not GameState.use_energy(Progress.energy_cost(tool, data.energy)):
		return true
	var player := _farm.player
	var from := (node.global_position - player.global_position).normalized()
	player.play_tool(tool)
	var broke := node.take_hit(power)
	if broke:
		_remove(node)
		Progress.add_xp(SkillDB.skill_of_tool(tool), SkillDB.RESOURCE_XP.get(node.kind, 1))
		broken.emit(node.kind, cell)
		if node.kind in ["tree", "small_tree"]:
			Progress.add_stat("trees")
		elif tool == "pickaxe":
			Progress.add_stat("rocks")
	_farm.after(0.14, _impact.bind(node, from, broke))
	return true


## Hit feedback: chips and sparks, a shake, and the sound of the tool.
func _impact(node: ResourceNode, from: Vector2, broke: bool) -> void:
	var fx := _farm.fx
	var at := node.global_position + Vector2(0, -6)
	if node.is_tree():
		Sfx.play("chop")
		fx.chips(at, Fx.WOOD_CHIPS)
		if node.kind != "stump":
			fx.leaves(at + Vector2(0, -22))
	else:
		Sfx.play("mine_hit")
		fx.chips(at, Fx.STONE_CHIPS)
		fx.sparks(at + Vector2(-from.x * 4.0, -4))
	if not is_instance_valid(node):
		return
	if broke:
		node.play_break(from, _landed.bind(node.kind, node.global_position, from))
	else:
		node.play_hit(from)


func _landed(kind: String, foot: Vector2, from: Vector2) -> void:
	var fx := _farm.fx
	var cam: Camera2D = _farm.player.get_node("Camera2D")
	if kind in ["tree", "small_tree"]:
		var side := signf(from.x) if absf(from.x) > 0.1 else 1.0
		var ground := foot + Vector2(side * (34.0 if kind == "tree" else 20.0), -2)
		Sfx.play("tree_fall")
		fx.shake(cam, 2.5 if kind == "tree" else 1.5, 0.3)
		for i in 3:
			fx.leaves(ground + Vector2(side * i * 8.0, 0))
			fx.dust(ground + Vector2(side * i * 8.0, 2))
	else:
		Sfx.play("rock_break")
		fx.chips(foot + Vector2(0, -8), Fx.STONE_CHIPS, 18 if kind == "boulder" else 10)
		fx.dust(foot)
		if kind == "boulder":
			fx.shake(cam, 2.0, 0.25)


## Takes away what stands on `cell` without drops or effects: someone else broke it (a
## visitor in this world, or the host of the world being visited). Returns whether it was there.
func remove_at(cell: Vector2i) -> bool:
	var node := at(cell)
	if node == null:
		return false
	_free_ground(node)
	node.queue_free()
	return true


## Takes the node out of the game: drops go to the bag, its ground is free again.
func _remove(node: ResourceNode) -> void:
	_free_ground(node)
	var from := node.global_position + Vector2(0, -10)
	var delay := 0.0
	for drop in WorldDB.roll_drops(node.kind, _rng, mine_level):
		drop[1] = Progress.drop_bonus(drop[0], drop[1])
		Progress.note_found(drop[0], drop[1])
		var got := _farm.drops.give(drop[0], drop[1], node.global_position)
		if got > 0:
			_farm.after(0.3 + delay, _farm.fx.fly_item.bind(ItemDB.get_icon(drop[0]), from, _farm.player,
				"+%d %s" % [got, ItemDB.get_item_name(drop[0])]))
		delay += 0.15


func _free_ground(node: ResourceNode) -> void:
	for cell: Vector2i in node.spec.cells:
		nodes.erase(cell)
	node.remove_collision()
	_farm.map.release(node.spec.footprint)
	if node.spec.get("regrow", false):
		_regrow.append(node.spec)


## Specs of everything standing, and of the forest trees waiting to regrow (SaveGame).
func save_state() -> Dictionary:
	var standing: Dictionary = {}
	for node: ResourceNode in nodes.values():
		if is_instance_valid(node):
			standing[node] = node.spec
	return {"standing": standing.values(), "regrow": _regrow.duplicate()}


## Replaces every node with the saved ones.
func load_state(s: Dictionary) -> void:
	var old: Dictionary = {}
	for node: ResourceNode in nodes.values():
		old[node] = true
	for node: ResourceNode in old:
		_farm.map.release(node.spec.footprint)
		node.queue_free()
	nodes.clear()
	for spec: Dictionary in s.standing:
		spawn(spec)
		_farm.map.reserve(spec.footprint)
	_regrow.assign(s.regrow)


## Overnight: some felled forest trees grow back, the cave room gets fresh rocks (a deeper
## floor is left to Mine.reset, which brings the mine back to floor 1).
func on_new_day() -> void:
	var waiting := _regrow
	_regrow = []
	for spec in waiting:
		if _rng.randf() < WorldDB.FOREST_REGROW_CHANCE:
			spawn(spec)
		else:
			_regrow.append(spec)
	if mine_level == 1:
		refill_cave()


## Clears the mine floor and fills it with `level`'s rocks.
func set_mine_level(level: int) -> void:
	set_cave_cells(cave_cells, level)


## The rocks of the current floor go; floor `level`'s fill `cells` instead.
func set_cave_cells(cells: Array, level: int) -> void:
	for cell in cave_cells:
		var node := at(cell)
		if node != null:
			for c: Vector2i in node.spec.cells:
				nodes.erase(c)
			node.queue_free()
	var fresh: Array[Vector2i] = []
	fresh.assign(cells)
	cave_cells = fresh # never the caller's array
	mine_level = level
	refill_cave()


func cave_rocks_left() -> int:
	var seen := {}
	for cell in cave_cells:
		var node := at(cell)
		if node != null:
			seen[node] = true
	return seen.size()


## Tops the floor up to its number of rocks (MineDB.rock_count; the cave room keeps
## WorldDB.CAVE_ROCK_COUNT). Deeper rocks are tougher (MineDB.rock_hp_mult); from the
## second region a floor may hold one big 2x1 vein.
func refill_cave() -> void:
	var free: Array[Vector2i] = []
	for cell in cave_cells:
		if at(cell) == null:
			free.append(cell)
	var target := WorldDB.CAVE_ROCK_COUNT if mine_level == 1 else MineDB.rock_count(mine_level, cave_cells.size())
	var have := cave_rocks_left()
	var mult := MineDB.rock_hp_mult(mine_level)
	var big := MineDB.big_vein(mine_level)
	if mine_level > 1 and big != "" and have == 0 and _rng.randf() < MineDB.BIG_VEIN_CHANCE:
		var spots: Array = free.filter(func(c: Vector2i) -> bool: return free.has(c + Vector2i.RIGHT))
		if not spots.is_empty():
			var c: Vector2i = spots[_rng.randi() % spots.size()]
			spawn({"kind": big, "foot": Vector2((c + Vector2i.RIGHT) * 16) + Vector2(0, 14), "cells": [c, c + Vector2i.RIGHT],
				"footprint": [], "hp_mult": mult})
			free.erase(c)
			free.erase(c + Vector2i.RIGHT)
			have += 1
	var luck := GameState.buff("luck") > 0 or GameState.has_ring("nhan_may_man")
	for i in range(have, target):
		if free.is_empty():
			return
		var cell: Vector2i = free.pop_at(_rng.randi() % free.size())
		spawn({"kind": MineDB.pick_rock(_rng, mine_level, luck), "foot": Vector2(cell * 16) + Vector2(8, 14),
			"cells": [cell], "footprint": [], "hp_mult": mult})
