class_name HouseInterior
extends Zone
## Inside of the farmhouse: one wooden room (tools/house_room_art.gd) with the bed and a TV.
## The carpenter's upgrades (set_level) add a kitchen stove, then the altar and the cellar
## trapdoor, then a wall for the village certificate (set_award).

const ROOM_TEX: Texture2D = preload("res://assets/sprites/house_room.png")

## Walkable floor in room-image pixels.
const FLOOR := [
	Rect2i(8, 48, 192, 136), # the room
	Rect2i(96, 184, 16, 8), # front doorway
]
## Furniture standing on that floor.
const FURNITURE := [
	Rect2i(22, 40, 36, 18), # TV on its cabinet
	Rect2i(68, 40, 12, 12), # potted plant
	Rect2i(132, 40, 16, 14), # nightstand
	Rect2i(150, 40, 44, 42), # bed
	Rect2i(88, 106, 32, 14), # tea table
]
const PROPS: Texture2D = preload("res://assets/sprites/house_props.png")
## Upgrade props: frame in house_props.png, top-left in the room, solid rect, the level that adds it.
const STOVE := {"frame": 0, "at": Vector2(16, 140), "solid": Rect2(20, 156, 24, 14), "level": 1}
const ALTAR := {"frame": 1, "at": Vector2(160, 140), "solid": Rect2(162, 158, 28, 12), "level": 2}
const TRAPDOOR := {"frame": 2, "at": Vector2(16, 76), "level": 2}
const AWARD_AT := Vector2(42, 0) # on the wall between the TV and the plant

var bed: Interactable
var bed_spot := Vector2.ZERO # beside the bed, where the player gets up
var pillow_spot := Vector2.ZERO # the player's feet while asleep: the head on the left pillow
var stove: Interactable
var altar: Interactable
var trapdoor: Interactable
var attic: Interactable # the hatch to the leaking attic (story MQ14), only while it leaks
var trapdoor_spot := Vector2.ZERO # where the player comes up from the cellar
var level := 0
var _props: Array = [] # [spec, Sprite2D, StaticBody2D or null, Interactable]
var _award: Sprite2D


func _init() -> void:
	super("house")
	entry_spot = position + Vector2(104, 176)
	bed_spot = position + Vector2(172, 92)
	pillow_spot = position + Vector2(164, 57)
	trapdoor_spot = position + Vector2(32, 108)


func _ready() -> void:
	build_room([ROOM_TEX], FLOOR, FURNITURE, Rect2(96, 188, 16, 8))
	bed = add_interactable("Giường: Đi ngủ", Rect2(150, 44, 44, 38))
	stove = _add_prop(STOVE, "Bếp: Nấu ăn", Rect2(16, 150, 32, 22))
	altar = _add_prop(ALTAR, "Bàn thờ: Thắp nhang", Rect2(158, 152, 36, 20))
	trapdoor = _add_prop(TRAPDOOR, "Xuống hầm", Rect2(24, 84, 16, 16))
	attic = add_interactable("Lên gác chữa dột", Rect2(88, 40, 40, 20))
	attic.needs_interact = true
	set_attic(false)
	_award = Sprite2D.new()
	_award.texture = PROPS
	_award.region_enabled = true
	_award.centered = false
	_award.position = AWARD_AT
	_award.visible = false
	add_child(_award)
	set_level(0)


## Shows what the upgrades so far have added (0 = the house as bought).
func set_level(n: int) -> void:
	level = n
	for p: Array in _props:
		var on: bool = n >= p[0].level
		p[1].visible = on
		if p[2] != null:
			for c in p[2].get_children():
				(c as CollisionShape2D).set_deferred("disabled", not on)
		p[3].set_deferred("monitorable", on)


func set_attic(leaking: bool) -> void:
	attic.set_deferred("monitorable", leaking)


## The certificate from the year-end vote (1..4 rice ears; 0 = none), on the wall once the
## tiled house stands.
func set_award(ears: int) -> void:
	_award.visible = ears > 0 and level >= 3
	_award.region_rect = Rect2(96 + (clampi(ears, 1, 4) - 1) * 32, 0, 32, 32)


func _add_prop(spec: Dictionary, prompt: String, r: Rect2) -> Interactable:
	var s := Sprite2D.new()
	s.texture = PROPS
	s.region_enabled = true
	s.region_rect = Rect2(spec.frame * 32, 0, 32, 32)
	s.centered = false
	s.position = spec.at
	add_child(s)
	var body: StaticBody2D = null
	if spec.has("solid"):
		body = StaticBody2D.new()
		add_rect_shape(body, spec.solid)
		add_child(body)
	var area := add_interactable(prompt, r)
	area.needs_interact = true
	_props.append([spec, s, body, area])
	return area
