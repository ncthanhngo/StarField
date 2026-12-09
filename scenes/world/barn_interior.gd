class_name BarnInterior
extends Zone
## Inside the big barn: a long feed trough on the left wall, stalls along the back wall where
## each animal leaves its milk (one floor cell per animal, PAILS), a hay pile in the right
## corner. BarnHerd owns the cows and goats and what they leave.

const TEX: Texture2D = preload("res://assets/sprites/barn_inside.png")
const FLOOR := [Rect2i(16, 32, 192, 112), Rect2i(96, 144, 32, 16)]
const SOLIDS := [Rect2i(16, 48, 16, 80), Rect2i(168, 112, 40, 32)]
const PAILS: Array[Vector2i] = [Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3), Vector2i(7, 3),
	Vector2i(8, 3), Vector2i(9, 3), Vector2i(10, 3)] # room cells

var hopper: Interactable
var pail_cells: Array[Vector2i] = [] # world cells
var roam := Rect2() # world rect the animals wander in


func _init() -> void:
	super("barn")
	entry_spot = position + Vector2(112, 136)
	roam = Rect2(position + Vector2(48, 76), Vector2(112, 48))
	for p in PAILS:
		pail_cells.append(cell(p))


func _ready() -> void:
	build_room([TEX], FLOOR, SOLIDS, Rect2(96, 152, 32, 8))
	hopper = add_interactable("Máng cỏ", Rect2(16, 48, 18, 80))
