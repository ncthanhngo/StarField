class_name CaveInterior
extends Zone
## A dark cave behind the boulder on the east island: dim light, lanterns on the timber
## supports, and rocks to mine (stone, copper, coal) that come back every morning.

const TEX: Texture2D = preload("res://assets/sprites/cave_inside.png")
const FLOOR := [Rect2i(16, 40, 224, 136), Rect2i(112, 176, 32, 16)]
const LANTERNS: Array[Vector2] = [Vector2(43, 34), Vector2(123, 34), Vector2(203, 34)] # room px
const ENTRANCE := Rect2i(5, 8, 6, 3) # room cells kept clear of rocks

var rock_cells: Array[Vector2i] = [] # world cells where rocks may appear
var lanterns: Array[Vector2] = [] # world positions


func _init() -> void:
	super("cave")
	dark = true
	entry_spot = position + Vector2(128, 168)
	for y in range(3, 11):
		for x in range(1, 15):
			if not ENTRANCE.has_point(Vector2i(x, y)):
				rock_cells.append(cell(Vector2i(x, y)))
	for p in LANTERNS:
		lanterns.append(position + p)


func _ready() -> void:
	build_room([TEX], FLOOR, [], Rect2(112, 184, 32, 8))
