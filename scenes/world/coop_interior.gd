class_name CoopInterior
extends Zone
## Inside the coop: nest boxes along the back wall (eggs appear on the floor in front of
## them), a feed trough on the left wall, hay bales. Livestock owns the hens and eggs.
## Once the carpenter has enlarged it (set_big), eight nest boxes line the back wall.

const TEX: Texture2D = preload("res://assets/sprites/coop_inside.png")
const BIG_TEX: Texture2D = preload("res://assets/sprites/coop_inside_big.png")
const FLOOR := [Rect2i(16, 32, 160, 96), Rect2i(80, 128, 32, 16)]
const SOLIDS := [Rect2i(16, 48, 16, 48), Rect2i(144, 96, 32, 32)]
const NESTS: Array[Vector2i] = [Vector2i(3, 2), Vector2i(5, 2), Vector2i(7, 2), Vector2i(9, 2)] # room cells
const BIG_NESTS: Array[Vector2i] = [Vector2i(3, 2), Vector2i(5, 2), Vector2i(7, 2), Vector2i(9, 2), Vector2i(2, 2),
	Vector2i(4, 2), Vector2i(6, 2), Vector2i(8, 2)] # the old four first: eggs already lying there stay in a nest

var hopper: Interactable
var nest_cells: Array[Vector2i] = [] # world cells
var roam := Rect2() # world rect the hens wander in
var _big: Sprite2D


func _init() -> void:
	super("coop")
	entry_spot = position + Vector2(96, 120)
	roam = Rect2(position + Vector2(44, 58), Vector2(92, 56))
	for n in NESTS:
		nest_cells.append(cell(n))


func _ready() -> void:
	build_room([TEX], FLOOR, SOLIDS, Rect2(80, 136, 32, 8))
	hopper = add_interactable("Máng ăn", Rect2(16, 48, 18, 48))
	_big = Sprite2D.new()
	_big.texture = BIG_TEX
	_big.centered = false
	_big.visible = false
	add_child(_big)
	move_child(_big, 2) # over the plain room, under the walls


## The enlarged coop: its picture and eight nests.
func set_big(on: bool) -> void:
	_big.visible = on
	nest_cells.clear()
	for n in (BIG_NESTS if on else NESTS):
		nest_cells.append(cell(n))
