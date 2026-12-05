class_name HouseInterior
extends Zone
## Inside of the farmhouse, built from the LimeZu "Generic Home 1" design (floor/walls
## layer under the player, furniture layer over the floor).

const FLOOR_TEX: Texture2D = preload("res://assets/limezu/house_inside_1.png")
const FURNITURE_TEX: Texture2D = preload("res://assets/limezu/house_inside_2.png")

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
var bed_spot := Vector2.ZERO


func _init() -> void:
	super("house")
	entry_spot = position + Vector2(120, 198)
	bed_spot = position + Vector2(168, 58)


func _ready() -> void:
	var img := FURNITURE_TEX.get_image()
	img.fill_rect(ERASE, Color(0, 0, 0, 0))
	build_room([FLOOR_TEX, ImageTexture.create_from_image(img)], FLOOR, FURNITURE, Rect2(112, 212, 16, 12))
	bed = add_interactable("Giường: Đi ngủ", Rect2(150, 39, 36, 10))
