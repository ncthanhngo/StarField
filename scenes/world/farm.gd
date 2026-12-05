extends Node2D
## Farm map. Generates a placeholder layout when the ground layer is empty,
## so you can paint your own map in the editor and it will be kept as-is.

const SOURCE_ID := 0
const TILE_GRASS := Vector2i(0, 0)
const TILE_DIRT := Vector2i(1, 0)
const TILE_TILLED := Vector2i(2, 0)
const TILE_WATER := Vector2i(3, 0)

@export var map_size := Vector2i(40, 30)

@onready var ground: TileMapLayer = $Ground
@onready var player: Player = $Entities/Player


func _ready() -> void:
	if ground.get_used_cells().is_empty():
		_generate_placeholder()
	_fit_camera_to_map()


func _generate_placeholder() -> void:
	for y in map_size.y:
		for x in map_size.x:
			ground.set_cell(Vector2i(x, y), SOURCE_ID, TILE_GRASS)
	for y in range(10, 18):
		for x in range(8, 20):
			ground.set_cell(Vector2i(x, y), SOURCE_ID, TILE_DIRT)
	for y in range(20, 26):
		for x in range(28, 36):
			ground.set_cell(Vector2i(x, y), SOURCE_ID, TILE_WATER)


func _fit_camera_to_map() -> void:
	var rect := ground.get_used_rect()
	var tile := ground.tile_set.tile_size
	var cam: Camera2D = player.get_node("Camera2D")
	cam.limit_left = rect.position.x * tile.x
	cam.limit_top = rect.position.y * tile.y
	cam.limit_right = rect.end.x * tile.x
	cam.limit_bottom = rect.end.y * tile.y
