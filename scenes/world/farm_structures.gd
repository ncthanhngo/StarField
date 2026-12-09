class_name FarmStructures
extends RefCounted
## The farm's buildings beyond the farmhouse, placed at the layout's markers: the greenhouse,
## the cave mouth in the north-east cliff, the coop with its fenced pasture, the exits to the
## town (east) and the forest (west, behind a boulder between thickets), boulders, big
## stumps and the scenery landmarks (lighthouse, windmill, water mill, watchtower, the
## neighbour's cabin, a boat at the dock). Part of MapBuilder: it uses the builder's helpers
## and fills its outputs (doors, return spots, exits, resource spawns, hints, glows).

const GREENHOUSE_TEX: Texture2D = preload("res://assets/sprites/greenhouse.png")
const COOP_TEX: Texture2D = preload("res://assets/sprites/coop.png")
const CAVE_TEX: Texture2D = preload("res://assets/sprites/cave_mouth.png")
const SIGN_TEX: Texture2D = preload("res://assets/sprites/signpost.png")
const BARN_TEX: Texture2D = preload("res://assets/sprites/barn.png")
const TILE := 16
## Scenery: marker -> [sprite, solid rect from the foot, shadow width (0: baked in)].
## Those in LANDMARK_USE get an Interactable: [prompt, offset from the foot, size] (FarmScenery).
const SCENERY := {
	"lighthouse": ["res://assets/sprites/lighthouse.png", Rect2(-12, -14, 24, 12), 0.0],
	"windmill": ["res://assets/sprites/windmill.png", Rect2(-14, -16, 28, 14), 0.0],
	"watermill": ["res://assets/sprites/watermill.png", Rect2(-22, -20, 44, 18), 0.0],
	"tower": ["res://assets/sprites/watchtower.png", Rect2(-14, -10, 28, 8), 0.0],
	"cabin": ["res://assets/sprites/cabin.png", Rect2(-38, -42, 76, 30), 0.0],
	"boat": ["res://assets/sprites/boat.png", Rect2(), 0.0],
}

const LANDMARK_USE := {
	"lighthouse": ["Hải đăng: hỏi thời tiết ngày mai", Vector2(0, 2), Vector2(24, 10)],
	"watermill": ["Cối xay nước", Vector2(-10, 2), Vector2(20, 10)],
	"boat": ["Thuyền: chèo ra Hòn Đảo Xa", Vector2(0, -8), Vector2(40, 20)],
	"windmill": ["Cối xay gió", Vector2(0, 2), Vector2(26, 10)],
	"tower": ["Tháp canh", Vector2(0, 2), Vector2(26, 10)],
}

var b: MapBuilder


func _init(builder: MapBuilder) -> void:
	b = builder


func build() -> void:
	_make_cave()
	_make_greenhouse()
	_make_coop()
	_make_barn_lot()
	_make_exits()
	_make_boulders()
	_make_large_stumps()
	_make_scenery()


## The cave mouth sits in the rock face just above its door cell (the "cave" marker).
func _make_cave() -> void:
	var cell := b.marker("cave")
	var door_pos := Vector2(cell * TILE)
	var mouth := b.add_prop("CaveMouth", CAVE_TEX, door_pos, Rect2(), Rect2(), 0.0)
	var door := b._add_interactable(mouth, "Hang đá: Vào khám phá", Vector2(0, -8), Vector2(16, 12))
	door.needs_interact = true
	_register("cave", door, door_pos + Vector2(0, 12), "Hang đá")
	b.glows.append([door_pos + Vector2(9, -36), 30.0])


func _make_greenhouse() -> void:
	var cell := b.marker("greenhouse")
	var foot := Vector2(cell * TILE)
	var house := b.add_prop("Greenhouse", GREENHOUSE_TEX, foot, Rect2(-48, -52, 96, 49), Rect2(), 0.0)
	var door := b._add_interactable(house, "Nhà kính: Vào trong", Vector2(0, -6), Vector2(16, 12))
	door.needs_interact = true
	_register("greenhouse", door, foot + Vector2(0, 12), "Nhà kính")
	b.window_rects.append(Rect2(foot + Vector2(-48, -50), Vector2(96, 14)))
	b._block_rect(Rect2i(cell.x - 3, cell.y - 6, 6, 6))
	b._mark(Rect2i(cell.x - 3, cell.y - 4, 6, 4), b._no_till)


## The coop stands on the pasture's top fence (its door, the "coop" marker, opens into it);
## the pasture is fenced all round, with a gate where a path crosses the fence.
func _make_coop() -> void:
	var cell := b.marker("coop")
	var foot := Vector2(cell * TILE)
	var coop := b.add_prop("Coop", COOP_TEX, foot, Rect2(-40, -44, 80, 41), Rect2(), 0.0)
	var door := b._add_interactable(coop, "Chuồng gà: Vào trong", Vector2(0, -6), Vector2(16, 12))
	door.needs_interact = true
	_register("coop", door, foot + Vector2(0, 12), "Chuồng gà")
	b.coop_hatch = b._add_interactable(coop, "Cửa chuồng cho gà", Vector2(-28, -6), Vector2(12, 12))
	b.coop_hatch_spot = foot + Vector2(-28, 6)
	b.window_rects.append(Rect2(foot + Vector2(16, -38), Vector2(10, 7)))
	b._block_rect(Rect2i(cell.x - 3, cell.y - 5, 6, 5))
	b._mark(Rect2i(cell.x - 3, cell.y - 5, 6, 5), b._no_till)

	var r := b.layout.bounds([FarmLayout.PASTURE])
	var skip: Dictionary = {}
	for x in range(cell.x - 2, cell.x + 2):
		skip[Vector2i(x, r.position.y)] = true # open under the coop
	for c in b._cells_of(r):
		if b._paths.has(c):
			skip[c] = true
	b.fence(r, skip, "Pasture")
	var inner := r.grow(-1)
	b.pasture = Rect2(Vector2(inner.position * TILE) + Vector2(4, 4), Vector2(inner.size * TILE) - Vector2(8, 8))
	b._mark(inner, b._no_till)
	b._block_rect(r)


## The big barn stands on its lot (8x5 cells above the "barn" marker, its door cell) once
## built; until then the lot stays clear grass (no trees, no tilling) with a sign on it.
func _make_barn_lot() -> void:
	var cell := b.marker("barn")
	b.barn_lot = Rect2i(cell.x - 4, cell.y - 5, 8, 5)
	b._mark(b.barn_lot, b._reserved)
	b._mark(b.barn_lot, b._no_till)
	var foot := Vector2(cell * TILE)
	b.barn = b.add_prop("Barn", BARN_TEX, foot, Rect2(-56, -44, 112, 41), Rect2(), 0.0)
	var door := b._add_interactable(b.barn, "Chuồng lớn: Vào trong", Vector2(0, -6), Vector2(16, 12))
	door.needs_interact = true
	_register("barn", door, foot + Vector2(0, 12), "Chuồng lớn")
	b.barn_sign = b.add_prop("BarnSign", SIGN_TEX, foot + Vector2(0, -24), Rect2(-3, -4, 6, 4), Rect2(), 10.0)


## Walk-in exits on the map edge where the "exit_*" markers sit, with a signpost.
func _make_exits() -> void:
	_exit("town", "Lối ra → Xóm Trăng Non (đi tiếp về phía Đông)")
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


## Landmarks to look at (no use yet), standing on the bottom centre of their marker cell.
func _make_scenery() -> void:
	for id: String in SCENERY:
		var spec: Array = SCENERY[id]
		for cell: Vector2i in b.layout.markers.get(id, []):
			var foot := Vector2(cell * TILE) + Vector2(8, 16)
			var prop := b.add_prop(id.capitalize(), load(spec[0]), foot, spec[1], Rect2(), spec[2])
			if LANDMARK_USE.has(id):
				var use: Array = LANDMARK_USE[id]
				var area := b._add_interactable(prop, use[0], use[1], use[2])
				area.needs_interact = true
				b.landmarks[id] = area
			if id == "boat": # back from the sea isle: on the dock, beside the boat
				b.return_spots["sea_isle"] = Vector2((cell + Vector2i.LEFT) * TILE) + Vector2(8, 8)
			var tex: Texture2D = (prop.get_node("Sprite") as Sprite2D).texture
			var size := Vector2i(ceili(tex.get_width() / float(TILE)), ceili(tex.get_height() / float(TILE)))
			var r := Rect2i(cell.x - size.x / 2, cell.y - size.y + 1, size.x, size.y)
			b._block_rect(r)
			b._mark(r, b._no_till)
			b._mark(Rect2i(cell.x - 1, cell.y, 3, 1), b._reserved)
	for id in ["lighthouse", "watermill"]:
		for cell: Vector2i in b.layout.markers.get(id, []):
			b.glows.append([Vector2(cell * TILE) + Vector2(8, -40 if id == "lighthouse" else -20), 34.0])


func _register(zone: String, door: Interactable, return_spot: Vector2, hint: String) -> void:
	b.doors[zone] = door
	b.return_spots[zone] = return_spot
	b.hints.append([return_spot, hint])
