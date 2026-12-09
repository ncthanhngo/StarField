class_name HouseInterior
extends Zone
## Inside of the farmhouse, built from the LimeZu "Generic Home 1" design (floor/walls
## layer under the player, furniture layer over the floor). The carpenter's upgrades
## (set_level) add a kitchen stove, then the altar and the cellar trapdoor, then a wall
## for the village certificate (set_award).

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
const PROPS: Texture2D = preload("res://assets/sprites/house_props.png")
## Upgrade props: frame in house_props.png, top-left in the room, solid rect, the level that adds it.
const STOVE := {"frame": 0, "at": Vector2(64, 176), "solid": Rect2(68, 190, 24, 16), "level": 1}
const ALTAR := {"frame": 1, "at": Vector2(142, 176), "solid": Rect2(144, 192, 28, 14), "level": 2}
const TRAPDOOR := {"frame": 2, "at": Vector2(88, 88), "level": 2}
const AWARD_AT := Vector2(88, 126)

var bed: Interactable
var bed_spot := Vector2.ZERO
var stove: Interactable
var altar: Interactable
var trapdoor: Interactable
var trapdoor_spot := Vector2.ZERO # where the player comes up from the cellar
var level := 0
var _props: Array = [] # [spec, Sprite2D, StaticBody2D or null, Interactable]
var _award: Sprite2D


func _init() -> void:
	super("house")
	entry_spot = position + Vector2(120, 198)
	bed_spot = position + Vector2(168, 58)
	trapdoor_spot = position + Vector2(104, 118)


func _ready() -> void:
	var img := FURNITURE_TEX.get_image()
	img.fill_rect(ERASE, Color(0, 0, 0, 0))
	build_room([FLOOR_TEX, ImageTexture.create_from_image(img)], FLOOR, FURNITURE, Rect2(112, 212, 16, 12))
	bed = add_interactable("Giường: Đi ngủ", Rect2(150, 39, 36, 10))
	stove = _add_prop(STOVE, "Bếp: Nấu ăn", Rect2(64, 186, 32, 22))
	altar = _add_prop(ALTAR, "Bàn thờ: Thắp nhang", Rect2(140, 188, 36, 20))
	trapdoor = _add_prop(TRAPDOOR, "Xuống hầm", Rect2(96, 96, 16, 16))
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
