class_name GreenhouseInterior
extends Zone
## Glass greenhouse: two raised beds of rich soil. The farm keeps them tilled for good
## (they never turn back into grass, no weeds) and mists them every morning, so crops
## inside grow one day each night without watering.

const TEX: Texture2D = preload("res://assets/sprites/greenhouse_inside.png")
const FLOOR := [Rect2i(16, 32, 192, 112), Rect2i(96, 144, 32, 16)]
const SOLIDS := [Rect2i(16, 32, 16, 8), Rect2i(192, 32, 16, 8), Rect2i(184, 120, 24, 24)]
const BEDS := [Rect2i(2, 3, 4, 5), Rect2i(8, 3, 4, 5)] # room cells

var beds: Array[Vector2i] = [] # world cells


func _init() -> void:
	super("greenhouse")
	entry_spot = position + Vector2(112, 140)
	for r: Rect2i in BEDS:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				beds.append(cell(Vector2i(x, y)))


func _ready() -> void:
	build_room([TEX], FLOOR, SOLIDS, Rect2(96, 152, 32, 8))
