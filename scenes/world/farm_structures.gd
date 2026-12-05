class_name FarmStructures
extends RefCounted
## The farm's features beyond the farmhouse: the greenhouse and the cliff with the cave on
## the east island, the coop with its fenced pasture on the south bank, boulders, the
## road east to the forest exit and the lane south to the town. Part of MapBuilder: it uses the builder's helpers and
## fills its outputs (doors, return spots, exits, resource spawns, hints, glows).
## Positions come from WorldDB.

const GREENHOUSE_TEX: Texture2D = preload("res://assets/sprites/greenhouse.png")
const COOP_TEX: Texture2D = preload("res://assets/sprites/coop.png")
const CLIFF_TEX: Texture2D = preload("res://assets/sprites/cliff.png")
const CAVE_TEX: Texture2D = preload("res://assets/sprites/cave_mouth.png")
const SIGN_TEX: Texture2D = preload("res://assets/sprites/signpost.png")
const TILE := 16

var b: MapBuilder
var gate_row := 0
var _south_road := 0


func _init(builder: MapBuilder) -> void:
	b = builder


## Roads to the new places; called before the map is painted.
func add_paths(south_road: int) -> void:
	_south_road = south_road
	var road := MapBuilder.ROAD_ROW
	var creek := WorldDB.CREEK_COLS
	var east := creek.x + creek.y
	# Farm road on to the creek, then over the bridge onto the east island.
	b._path_rect(Rect2i(b.bridge_col + 2, road, creek.x - b.bridge_col - 2, 2))
	var gh := WorldDB.GREENHOUSE_DOOR
	var cave := WorldDB.CAVE_DOOR
	b._path_rect(Rect2i(east, road, cave.x + 1 - east, 2))
	b._path_rect(Rect2i(gh.x - 1, gh.y, 2, road - gh.y))
	b._path_rect(Rect2i(cave.x - 1, cave.y, 2, road - cave.y))
	# South bank: the shop road runs on east to the map edge; a lane leads west to the pasture gate.
	b._path_rect(Rect2i(b.bridge_col, south_road, b.SIZE.x - b.bridge_col, 2))
	var pasture := WorldDB.PASTURE_RECT
	gate_row = clampi(south_road, pasture.position.y + 1, pasture.end.y - 3)
	b._path_rect(Rect2i(pasture.end.x, gate_row, b.bridge_col - pasture.end.x, 2))
	var coop := WorldDB.COOP_DOOR
	b._path_rect(Rect2i(coop.x - 1, coop.y, 2, 1))
	var town := WorldDB.TOWN_EXIT_COL
	b._path_rect(Rect2i(town - 1, south_road, 2, b.SIZE.y - south_road))


func build() -> void:
	_make_cliff_and_cave()
	_make_greenhouse()
	_make_coop()
	_make_pasture_fence()
	_make_exits()
	_make_boulders()
	_make_large_stumps()


func _make_cliff_and_cave() -> void:
	var r := WorldDB.CLIFF_RECT
	var size := Vector2(r.size * TILE)
	var foot := Vector2(r.position * TILE) + Vector2(size.x * 0.5, size.y)
	var cliff := b.add_prop("Cliff", CLIFF_TEX, foot, Rect2(-size.x * 0.5, -size.y, size.x, size.y - 4),
		Rect2(Vector2.ZERO, size), 0.0)
	(cliff.get_node("Sprite") as Sprite2D).texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	b._block_rect(r.grow_individual(0, 0, 0, 1))
	b._mark(r, b._no_till)

	var door_pos := Vector2(WorldDB.CAVE_DOOR * TILE)
	var mouth := b.add_prop("CaveMouth", CAVE_TEX, door_pos, Rect2(), Rect2(), 0.0)
	var door := b._add_interactable(mouth, "Hang đá: Vào khám phá", Vector2(0, -8), Vector2(16, 12))
	door.needs_interact = true
	_register("cave", door, door_pos + Vector2(0, 12), "Hang đá")
	b.glows.append([door_pos + Vector2(9, -36), 30.0])


func _make_greenhouse() -> void:
	var foot := Vector2(WorldDB.GREENHOUSE_DOOR * TILE)
	var house := b.add_prop("Greenhouse", GREENHOUSE_TEX, foot, Rect2(-38, -52, 76, 49), Rect2(), 88.0)
	var door := b._add_interactable(house, "Nhà kính: Vào trong", Vector2(0, -6), Vector2(16, 12))
	door.needs_interact = true
	_register("greenhouse", door, foot + Vector2(0, 12), "Nhà kính")
	b.window_rects.append(Rect2(foot + Vector2(-36, -50), Vector2(72, 14)))
	var cell := WorldDB.GREENHOUSE_DOOR
	b._block_rect(Rect2i(cell.x - 3, cell.y - 6, 6, 6))
	b._mark(Rect2i(cell.x - 3, cell.y - 4, 6, 4), b._no_till)


func _make_coop() -> void:
	var foot := Vector2(WorldDB.COOP_DOOR * TILE)
	var coop := b.add_prop("Coop", COOP_TEX, foot, Rect2(-36, -42, 72, 39), Rect2(), 84.0)
	var door := b._add_interactable(coop, "Chuồng gà: Vào trong", Vector2(-1, -6), Vector2(16, 12))
	door.needs_interact = true
	_register("coop", door, foot + Vector2(0, 12), "Chuồng gà")
	b.coop_hatch = b._add_interactable(coop, "Cửa chuồng cho gà", Vector2(-22, -6), Vector2(12, 12))
	b.coop_hatch_spot = foot + Vector2(-22, 6)
	b.window_rects.append(Rect2(foot + Vector2(14, -34), Vector2(10, 7)))
	var cell := WorldDB.COOP_DOOR
	b._block_rect(Rect2i(cell.x - 3, cell.y - 5, 6, 5))
	b._mark(Rect2i(cell.x - 3, cell.y - 5, 6, 5), b._no_till)


## Fence around the pasture in front of the coop: open under the coop, a gate on the east side.
func _make_pasture_fence() -> void:
	var r := WorldDB.PASTURE_RECT
	var coop_x := WorldDB.COOP_DOOR.x
	var skip: Dictionary = {}
	for x in range(coop_x - 2, coop_x + 2):
		skip[Vector2i(x, r.position.y)] = true
	for y in [gate_row, gate_row + 1]:
		skip[Vector2i(r.end.x - 1, y)] = true
	b.fence(r, skip, "Pasture")
	var inner := r.grow(-1)
	b.pasture = Rect2(Vector2(inner.position * TILE) + Vector2(4, 4), Vector2(inner.size * TILE) - Vector2(8, 8))
	b._mark(inner, b._no_till)
	b._block_rect(r)


## Map exits: the shop road leaves east to the forest, the lane leaves south to the town.
func _make_exits() -> void:
	var y := _south_road * TILE
	var edge := Vector2(b.SIZE * TILE)
	_exit("forest", Rect2(edge.x - 10, y, 10, 32), Vector2(edge.x - 24, y + 18),
		Vector2i(b.SIZE.x - 3, _south_road - 1), "Lối ra → Rừng Thông (đi tiếp về phía Đông)")
	var x := WorldDB.TOWN_EXIT_COL * TILE
	_exit("town", Rect2(x - 16, edge.y - 10, 32, 10), Vector2(x, edge.y - 26),
		Vector2i(WorldDB.TOWN_EXIT_COL + 1, b.SIZE.y - 3), "Lối ra → Làng Bến Sông (đi tiếp về phía Nam)")


func _exit(zone: String, r: Rect2, return_spot: Vector2, sign_cell: Vector2i, hint: String) -> void:
	var exit := Area2D.new()
	exit.name = "Exit" + zone.capitalize()
	exit.collision_layer = 0
	exit.collision_mask = 2 # player
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	shape.shape = rect
	shape.position = r.get_center()
	exit.add_child(shape)
	b._entities.add_child(exit)
	b.exits[zone] = exit
	b.return_spots[zone] = return_spot
	b.add_prop("Signpost", SIGN_TEX, Vector2(sign_cell * TILE) + Vector2(8, 15), Rect2(-3, -4, 6, 4), Rect2(), 10.0)
	b._blocked[sign_cell] = true
	b._no_till[sign_cell] = true
	b.hints.append([r.get_center(), hint])


func _make_boulders() -> void:
	for c in WorldDB.BOULDERS:
		var cell := Vector2i(c.x, _south_road if c.y < 0 else c.y)
		var cells: Array[Vector2i] = [cell, cell + Vector2i.RIGHT, cell + Vector2i.DOWN, cell + Vector2i.ONE]
		b.resource_spawns.append({"kind": "boulder", "foot": Vector2(cell * TILE) + Vector2(16, 32),
			"cells": cells, "footprint": cells})
		b._mark(Rect2i(cell, Vector2i(2, 2)), b._reserved)
		b._mark(Rect2i(cell, Vector2i(2, 2)), b._blocked)


## Big stumps (2x2) that block land until the player has a copper axe.
func _make_large_stumps() -> void:
	for cell in WorldDB.LARGE_STUMPS:
		var r := Rect2i(cell, Vector2i(2, 2))
		var cells := b._cells_of(r)
		var free := cells.all(func(c: Vector2i) -> bool:
			return b._in_map(c) and not (b.river.has(c) or b._paths.has(c) or b._reserved.has(c)))
		assert(free, "large stump at %s overlaps the river, a path or a prop" % cell)
		b.resource_spawns.append({"kind": "large_stump", "foot": Vector2(cell * TILE) + Vector2(16, 31),
			"cells": cells, "footprint": cells})
		b._mark(r, b._reserved)
		b._mark(r, b._blocked)


func _register(zone: String, door: Interactable, return_spot: Vector2, hint: String) -> void:
	b.doors[zone] = door
	b.return_spots[zone] = return_spot
	b.hints.append([return_spot, hint])
