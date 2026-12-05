class_name HouseInterior
extends Node2D
## Inside of the farmhouse, built from the LimeZu "Generic Home 1" design (floor/walls
## layer under the player, furniture layer over the floor). It sits off to the side of
## the farm map; the farm teleports the player in and out and moves the camera limits.
## Walls and furniture are blocked on an 8 px grid: everything that is not floor is solid.

signal exit_reached

const FLOOR_TEX: Texture2D = preload("res://assets/limezu/house_inside_1.png")
const FURNITURE_TEX: Texture2D = preload("res://assets/limezu/house_inside_2.png")
const ORIGIN := Vector2(1600, 64) # world position of the room image's top-left
const GRID := 8

## Walkable floor in room-image pixels.
const FLOOR := [
	Rect2i(48, 32, 144, 96), # living room
	Rect2i(112, 128, 16, 32), # passage to the entrance hall
	Rect2i(48, 160, 152, 48), # entrance hall
	Rect2i(112, 208, 16, 16), # front doorway
]
## Furniture standing on that floor.
const FURNITURE := [
	Rect2i(48, 32, 64, 8), # fireplace and armchairs
	Rect2i(128, 32, 20, 4), # dresser
	Rect2i(148, 32, 40, 16), # bunk bed
	Rect2i(48, 84, 32, 42), # desk corner
	Rect2i(160, 108, 32, 20), # side table
	Rect2i(134, 64, 18, 8), # bench
	Rect2i(48, 160, 44, 12), # left wardrobe
	Rect2i(128, 160, 16, 10), # coat rack
	Rect2i(146, 160, 44, 12), # right wardrobe
	Rect2i(48, 194, 16, 14), # potted plants
	Rect2i(176, 194, 16, 14),
]
## A figure drawn into the furniture layer that does not belong in our house.
const ERASE := Rect2i(140, 38, 24, 22)

var bed: Interactable
var entry_spot := ORIGIN + Vector2(120, 198)
var bed_spot := ORIGIN + Vector2(168, 58)
var bounds := Rect2(ORIGIN, Vector2(FLOOR_TEX.get_size()))


func _ready() -> void:
	position = ORIGIN
	var back := ColorRect.new()
	back.color = Color("1b1420")
	back.position = Vector2(-400, -260)
	back.size = bounds.size + Vector2(800, 520)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	var floor_sprite := Sprite2D.new()
	floor_sprite.texture = FLOOR_TEX
	floor_sprite.centered = false
	add_child(floor_sprite)
	var img := FURNITURE_TEX.get_image()
	img.fill_rect(ERASE, Color(0, 0, 0, 0))
	var furniture := Sprite2D.new()
	furniture.texture = ImageTexture.create_from_image(img)
	furniture.centered = false
	add_child(furniture)
	_build_walls()
	bed = Interactable.new()
	bed.prompt = "Giường: Đi ngủ"
	bed.position = Vector2(168, 44)
	_add_rect_shape(bed, Rect2(-18, -5, 36, 10))
	add_child(bed)
	var door := Area2D.new()
	door.collision_layer = 0
	door.collision_mask = 2 # player
	_add_rect_shape(door, Rect2(112, 212, 16, 12))
	door.body_entered.connect(func(_body: Node2D) -> void: exit_reached.emit())
	add_child(door)


func contains(world_pos: Vector2) -> bool:
	return bounds.grow(64).has_point(world_pos)


func _build_walls() -> void:
	var body := StaticBody2D.new()
	body.name = "Walls"
	add_child(body)
	var size := Vector2i(FLOOR_TEX.get_size()) / GRID + Vector2i(2, 4)
	for gy in range(-1, size.y):
		var run_start := -999
		for gx in range(-1, size.x + 1):
			var solid := gx < size.x and _solid(Vector2i(gx, gy) * GRID)
			if solid and run_start == -999:
				run_start = gx
			elif not solid and run_start != -999:
				_add_rect_shape(body, Rect2(run_start * GRID, gy * GRID, (gx - run_start) * GRID, GRID))
				run_start = -999


func _solid(p: Vector2i) -> bool:
	var cell := Rect2i(p, Vector2i(GRID, GRID))
	var on_floor := false
	for r: Rect2i in FLOOR:
		if r.encloses(cell):
			on_floor = true
			break
	if not on_floor:
		return true
	for r: Rect2i in FURNITURE:
		if r.intersects(cell):
			return true
	return false


func _add_rect_shape(parent: Node, r: Rect2) -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	shape.shape = rect
	shape.position = r.position + r.size * 0.5
	parent.add_child(shape)
