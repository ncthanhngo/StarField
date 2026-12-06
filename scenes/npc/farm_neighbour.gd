class_name FarmNeighbour
extends RefCounted
## Chị Mai, the neighbour in the cabin on the farm's west side (the "cabin" marker). Stands in
## for TownArea for her Villager (spot / path / walkable / door_of on farm cells around the
## cabin) and follows her TownDB schedule, whose cells are relative to the cabin door.
## Talking and gifts go through Social like any villager; her heart scenes play when the
## player comes near her (Farm._on_player_stepped), not in town.

const ID := TownDB.NEIGHBOUR
const YARD := Rect2i(-8, 0, 17, 8) # cells around the door she may walk on
const NEAR := 48.0 # px: close enough for a heart scene

var villager := Villager.new()
var door := Vector2i.ZERO
var _grid := AStarGrid2D.new()


func _init(map: MapBuilder) -> void:
	door = map.marker("cabin")
	_grid.region = Rect2i(door + YARD.position, YARD.size)
	_grid.cell_size = Vector2.ONE
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_grid.update()
	for y in range(_grid.region.position.y, _grid.region.end.y):
		for x in range(_grid.region.position.x, _grid.region.end.x):
			var c := Vector2i(x, y)
			var open := map._paths.has(c) or (map.layout.is_walkable(c) and not map.river.has(c)
				and not map._reserved.has(c) and not map._no_till.has(c))
			_grid.set_point_solid(c, not open)
	_grid.set_point_solid(door, false)
	map._entities.add_child(villager)
	villager.setup(ID, self)


func spot(cell: Vector2i) -> Vector2:
	return Vector2(cell * MapBuilder.TILE) + Vector2(8, 14)


func walkable(cell: Vector2i) -> bool:
	return _grid.is_in_boundsv(cell) and not _grid.is_point_solid(cell)


func door_of(_villager: String) -> Vector2i:
	return door


## Path (world points) from `from` to `to` over her yard; straight there if there is none.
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


## Puts her where her schedule says at `hour`; with `walk` (the player is on the farm)
## she walks there instead of appearing.
func refresh(hour: float, walk: bool) -> void:
	var g: Variant = TownDB.goal_at(ID, hour)
	if g is Vector2i:
		g = door + g
	if typeof(g) == typeof(villager.goal) and g == villager.goal:
		return
	villager.goal = g
	if g is Vector2i:
		if walk:
			villager.walk_to(g)
		else:
			villager.place(g)
	elif walk and villager.present:
		villager.walk_to(door, true)
	else:
		villager.go_inside(door)


func is_near(point: Vector2) -> bool:
	return villager.present and villager.global_position.distance_to(point) < NEAR
