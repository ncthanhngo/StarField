class_name Resident
extends RefCounted
## A second-year newcomer (TownDB.NEWCOMERS) who lives and works at one spot: Thầy Lục by his
## herb stall in town, Chị Thoa at her kiln by the ferry, Sư Tịnh before the mountain pagoda.
## Like FarmNeighbour, it stands in for TownArea for its Villager (spot / path / walkable /
## door_of over a small yard around `door`) and follows the TownDB schedule, whose cells are
## relative to that door. Nobody is there until Progress.arrived; heart scenes play beside them.

const NEAR := 48.0

var id := ""
var zone_id := "" # the zone the yard is in
var villager := Villager.new()
var door := Vector2i.ZERO # world cell
var _grid := AStarGrid2D.new()


## `yard` is relative to `door`; `solid` world cells inside it stay off limits.
func _init(villager_id: String, zone: String, door_cell: Vector2i, yard: Rect2i, solid: Dictionary, parent: Node) -> void:
	id = villager_id
	zone_id = zone
	door = door_cell
	_grid.region = Rect2i(door + yard.position, yard.size)
	_grid.cell_size = Vector2.ONE
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_grid.update()
	for c: Vector2i in solid:
		if _grid.is_in_boundsv(c):
			_grid.set_point_solid(c, true)
	_grid.set_point_solid(door, false)
	parent.add_child(villager)
	villager.setup(id, self)


func spot(cell: Vector2i) -> Vector2:
	return Vector2(cell * MapBuilder.TILE) + Vector2(8, 14)


func walkable(cell: Vector2i) -> bool:
	return _grid.is_in_boundsv(cell) and not _grid.is_point_solid(cell)


func door_of(_villager: String) -> Vector2i:
	return door


func path(from: Vector2, to: Vector2i) -> Array[Vector2]:
	var start := Vector2i((from / MapBuilder.TILE).floor())
	var out: Array[Vector2] = []
	if walkable(start) and walkable(to):
		for c in _grid.get_id_path(start, to):
			out.append(spot(c))
		if not out.is_empty():
			out.pop_front()
	if out.is_empty():
		out.append(spot(to))
	return out


## Where the schedule puts them at `hour`; `walk` (the player is in that zone) walks there.
func refresh(hour: float, walk: bool) -> void:
	if not Progress.arrived(id):
		if villager.present:
			villager.set_present(false)
		villager.goal = null
		return
	var g: Variant = TownDB.goal_at(id, hour)
	if g is Vector2i:
		g = door + g
	if typeof(g) == typeof(villager.goal) and g == villager.goal:
		return
	villager.goal = g
	if g is Vector2i:
		if walk and villager.present:
			villager.walk_to(g)
		else:
			villager.place(g)
	elif walk and villager.present:
		villager.walk_to(door, true)
	else:
		villager.go_inside(door)


func is_near(point: Vector2) -> bool:
	return villager.present and villager.global_position.distance_to(point) < NEAR
