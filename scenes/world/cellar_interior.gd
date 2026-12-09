class_name CellarInterior
extends Zone
## The cellar under the house (second house upgrade): an earthen room reached by the trapdoor
## in the living room, stairs back up in the back wall. Machines and the aging casks
## (MachineDB) can be set down on its floor.

const TEX: Texture2D = preload("res://assets/sprites/cellar_inside.png")
const FLOOR := [Rect2i(16, 32, 160, 96), Rect2i(80, 16, 32, 16)]


func _init() -> void:
	super("cellar")
	entry_spot = position + Vector2(96, 44)


func _ready() -> void:
	build_room([TEX], FLOOR, [], Rect2(80, 16, 32, 6))
