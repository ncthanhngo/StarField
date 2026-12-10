class_name FarmStructures
extends RefCounted
## The farm's buildings beyond the farmhouse, placed at the layout's markers: the greenhouse
## (a ruin until the carpenter repairs it), the cave mouth in the north-east cliff, the coop
## with its fenced pasture, the big barn's lot, the exits to the town (east) and the forest
## (west, behind a boulder between thickets), boulders, big stumps and the boat at the dock.
## The coop and the barn stand turned (tools/farm_building_art.gd): their marker is the
## sprite's foot, the front faces south, the door is in a gable end (coop east, barn west).
## Part of MapBuilder: it uses the builder's helpers and fills its outputs (doors, return
## spots, exits, resource spawns, hints, glows).

const GREENHOUSE_TEX: Texture2D = preload("res://assets/sprites/greenhouse.png")
const GREENHOUSE_RUIN_TEX: Texture2D = preload("res://assets/sprites/greenhouse_ruin.png")
const COOP_TEX: Texture2D = preload("res://assets/sprites/coop.png")
const CAVE_TEX: Texture2D = preload("res://assets/sprites/cave_mouth.png")
const SIGN_TEX: Texture2D = preload("res://assets/sprites/signpost.png")
const BARN_TEX: Texture2D = preload("res://assets/sprites/barn.png")
const BOAT_TEX: Texture2D = preload("res://assets/sprites/boat.png")
const TILE := 16
## From the coop's foot: its solid ground, the bottom of the door in the east gable, the
## hens' hatch at the front's west end, the window.
const COOP_BODY := Rect2(-44, -22, 80, 17)
const COOP_DOOR := Vector2(29, -13)
const COOP_HATCH := Vector2(-32, -8)
const COOP_WINDOW := Rect2(-12, -26, 10, 7)
## From the barn's foot: its solid ground and the bottom of the double door in the west gable.
const BARN_BODY := Rect2(-58, -27, 125, 20)
const BARN_DOOR := Vector2(-48, -17)

var b: MapBuilder


func _init(builder: MapBuilder) -> void:
	b = builder


func build() -> void:
	_make_cave()
	_make_bat_cave()
	_make_greenhouse()
	_make_coop()
	_make_barn_lot()
	_make_exits()
	_make_boulders()
	_make_large_stumps()
	_make_boat()


## The cave mouth sits in the rock face just above its door cell (the "cave" marker).
func _make_cave() -> void:
	var cell := b.marker("cave")
	var door_pos := Vector2(cell * TILE)
	var mouth := b.add_prop("CaveMouth", CAVE_TEX, door_pos, Rect2(), Rect2(), 0.0)
	var door := b._add_interactable(mouth, "Hang đá: Vào khám phá", Vector2(0, -8), Vector2(16, 12))
	door.needs_interact = true
	_register("cave", door, door_pos + Vector2(0, 12), "Hang đá")
	b.glows.append([door_pos + Vector2(9, -36), 30.0])


## The bat cave: a smaller mouth in the same rock face ("bat_cave" marker), west of the mine.
func _make_bat_cave() -> void:
	var cell := b.marker("bat_cave")
	if cell == Vector2i(-1, -1):
		return
	var door_pos := Vector2(cell * TILE)
	var mouth := b.add_prop("BatCaveMouth", CAVE_TEX, door_pos, Rect2(), Rect2(), 0.0)
	mouth.scale = Vector2(0.8, 0.8)
	var door := b._add_interactable(mouth, "Hang dơi: Vào xem", Vector2(0, -8), Vector2(16, 12))
	door.needs_interact = true
	_register("bat_cave", door, door_pos + Vector2(0, 12), "Hang dơi")


## The greenhouse stands broken (GREENHOUSE_RUIN_TEX) until Progress.built("greenhouse");
## Farm.refresh_greenhouse swaps the sprite and the door's prompt.
func _make_greenhouse() -> void:
	var cell := b.marker("greenhouse")
	var foot := Vector2(cell * TILE)
	var house := b.add_prop("Greenhouse", GREENHOUSE_RUIN_TEX, foot, Rect2(-42, -46, 92, 43), Rect2(), 0.0)
	b.greenhouse = house
	var door := b._add_interactable(house, "Nhà kính đổ nát", Vector2(0, -6), Vector2(16, 12))
	door.needs_interact = true
	_register("greenhouse", door, foot + Vector2(0, 12), "Nhà kính")
	b.window_rects.append(Rect2(foot + Vector2(-40, -62), Vector2(78, 50)))
	b._block_rect(Rect2i(cell.x - 3, cell.y - 6, 6, 6))
	b._mark(Rect2i(cell.x - 3, cell.y - 4, 6, 4), b._no_till)


## The coop stands on the pasture's top fence, turned: people go in by the door in its east
## gable, the hens by the hatch in the front's west end straight onto the pasture, which is
## fenced all round, with a gate where a path crosses the fence.
func _make_coop() -> void:
	var cell := b.marker("coop")
	var foot := Vector2(cell * TILE)
	var coop := b.add_prop("Coop", COOP_TEX, foot, COOP_BODY, Rect2(), 0.0)
	var door := b._add_interactable(coop, "Chuồng gà: Vào trong", COOP_DOOR + Vector2(9, -2), Vector2(16, 16))
	door.needs_interact = true
	_register("coop", door, foot + COOP_DOOR + Vector2(21, 7), "Chuồng gà")
	b.coop_hatch = b._add_interactable(coop, "Cửa chuồng cho gà", COOP_HATCH, Vector2(12, 12))
	b.coop_hatch_spot = foot + COOP_HATCH + Vector2(0, 14)
	b.window_rects.append(Rect2(foot + COOP_WINDOW.position, COOP_WINDOW.size))
	b._block_rect(Rect2i(cell.x - 3, cell.y - 5, 6, 5))
	b._mark(Rect2i(cell.x - 3, cell.y - 5, 6, 5), b._no_till)

	var r := b.layout.bounds([FarmLayout.PASTURE])
	var skip: Dictionary = {}
	var hatch_x := floori((foot.x + COOP_HATCH.x) / TILE)
	for x in range(hatch_x - 1, hatch_x + 2):
		skip[Vector2i(x, r.position.y)] = true # open under the hatch
	for c in b._cells_of(r):
		if b._paths.has(c):
			skip[c] = true
	b.fence(r, skip, "Pasture")
	var inner := r.grow(-1)
	b.pasture = Rect2(Vector2(inner.position * TILE) + Vector2(4, 4), Vector2(inner.size * TILE) - Vector2(8, 8))
	b._mark(inner, b._no_till)
	b._block_rect(r)


## The big barn stands on its lot (the cells under its walls; the "barn" marker is the
## sprite's foot) once built, turned with its double door in the west gable. Until then the
## lot and the ground under the roof stay clear grass (no trees, no tilling) with a sign.
func _make_barn_lot() -> void:
	var cell := b.marker("barn")
	b.barn_lot = Rect2i(cell.x - 4, cell.y - 2, 9, 2)
	b._mark(Rect2i(cell.x - 4, cell.y - 6, 9, 6), b._reserved)
	b._mark(Rect2i(cell.x - 4, cell.y - 6, 9, 6), b._no_till)
	var foot := Vector2(cell * TILE)
	b.barn = b.add_prop("Barn", BARN_TEX, foot, BARN_BODY, Rect2(), 0.0)
	var door := b._add_interactable(b.barn, "Chuồng lớn: Vào trong", BARN_DOOR + Vector2(-10, -1), Vector2(16, 18))
	door.needs_interact = true
	_register("barn", door, foot + BARN_DOOR + Vector2(-24, 9), "Chuồng lớn")
	b.barn_sign = b.add_prop("BarnSign", SIGN_TEX, foot + Vector2(-36, -4), Rect2(-3, -4, 6, 4), Rect2(), 10.0)


## Walk-in exits on the map edge where the "exit_*" markers sit, with a signpost.
func _make_exits() -> void:
	_exit("town", "Lối ra → Làng Gành (đi tiếp về phía Đông)")
	_exit("forest", "Lối ra → Rừng Thông (đi tiếp về phía Tây)")


func _exit(zone: String, hint: String) -> void:
	var cell := b.marker("exit_" + zone)
	var inward := Vector2i.LEFT if cell.x >= b.SIZE.x - 1 else Vector2i.RIGHT
	var edge_x := float(b.SIZE.x * TILE - 10) if inward == Vector2i.LEFT else 0.0
	var r := Rect2(edge_x, cell.y * TILE, 10, 32)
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
	b.return_spots[zone] = Vector2((cell + inward) * TILE) + Vector2(8, 18)
	var sign_cell := cell + inward * 2 + Vector2i.UP
	b.add_prop("Signpost", SIGN_TEX, Vector2(sign_cell * TILE) + Vector2(8, 15), Rect2(-3, -4, 6, 4), Rect2(), 10.0)
	b._blocked[sign_cell] = true
	b._no_till[sign_cell] = true
	b.hints.append([r.get_center(), hint])


## Boulders (2x2, the marker is the top-left cell): one shuts the cave, one the way to the forest.
func _make_boulders() -> void:
	for cell: Vector2i in b.layout.markers.get("boulder", []):
		var cells: Array[Vector2i] = [cell, cell + Vector2i.RIGHT, cell + Vector2i.DOWN, cell + Vector2i.ONE]
		b.resource_spawns.append({"kind": "boulder", "foot": Vector2(cell * TILE) + Vector2(16, 32),
			"cells": cells, "footprint": cells})
		b._mark(Rect2i(cell, Vector2i(2, 2)), b._reserved)
		b._mark(Rect2i(cell, Vector2i(2, 2)), b._blocked)


## Big stumps (2x2) that block land until the player has a copper axe.
func _make_large_stumps() -> void:
	for cell: Vector2i in b.layout.markers.get("stump", []):
		var r := Rect2i(cell, Vector2i(2, 2))
		var cells := b._cells_of(r)
		var free := cells.all(func(c: Vector2i) -> bool:
			return b._in_map(c) and not (b.river.has(c) or b._paths.has(c) or b._reserved.has(c)))
		assert(free, "large stump at %s overlaps water, a path or a prop" % cell)
		b.resource_spawns.append({"kind": "large_stump", "foot": Vector2(cell * TILE) + Vector2(16, 31),
			"cells": cells, "footprint": cells})
		b._mark(r, b._reserved)
		b._mark(r, b._blocked)


## The farm's rowing boat at the dock (the "boat" marker): rows out to Hòn Nghê (FarmScenery).
func _make_boat() -> void:
	for cell: Vector2i in b.layout.markers.get("boat", []):
		var prop := b.add_prop("Boat", BOAT_TEX, Vector2(cell * TILE) + Vector2(8, 16), Rect2(), Rect2(), 0.0)
		var area := b._add_interactable(prop, "Thuyền: chèo ra Hòn Nghê", Vector2(0, -8), Vector2(40, 20))
		area.needs_interact = true
		b.landmarks["boat"] = area
		b.return_spots["sea_isle"] = Vector2((cell + Vector2i.LEFT) * TILE) + Vector2(8, 8) # on the dock


func _register(zone: String, door: Interactable, return_spot: Vector2, hint: String) -> void:
	b.doors[zone] = door
	b.return_spots[zone] = return_spot
	b.hints.append([return_spot, hint])
