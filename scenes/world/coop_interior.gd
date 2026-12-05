class_name CoopInterior
extends Zone
## Inside the coop: nest boxes along the back wall (eggs appear on the floor in front of
## them), a feed trough on the left wall, hay bales. Livestock owns the hens and eggs.

const TEX: Texture2D = preload("res://assets/sprites/coop_inside.png")
const FLOOR := [Rect2i(16, 32, 160, 96), Rect2i(80, 128, 32, 16)]
const SOLIDS := [Rect2i(16, 48, 16, 48), Rect2i(144, 96, 32, 32)]
const NESTS: Array[Vector2i] = [Vector2i(3, 2), Vector2i(5, 2), Vector2i(7, 2), Vector2i(9, 2)] # room cells

var hopper: Interactable
var nest_cells: Array[Vector2i] = [] # world cells
var roam := Rect2() # world rect the hens wander in


func _init() -> void:
	super("coop")
	entry_spot = position + Vector2(96, 120)
	roam = Rect2(position + Vector2(44, 58), Vector2(92, 56))
	for n in NESTS:
		nest_cells.append(cell(n))


func _ready() -> void:
	build_room([TEX], FLOOR, SOLIDS, Rect2(80, 136, 32, 8))
	hopper = add_interactable("Máng ăn", Rect2(16, 48, 18, 48))
