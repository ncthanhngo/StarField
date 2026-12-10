class_name BatCaveInterior
extends Zone
## The bat cave in the farm's headland (story MQ05 "Hang ma", TR5 the bat colony): a low grey
## cave, the bats roosting in the crack in its roof. Bé Na brings the player here on Xuân 8;
## before that the way in is left alone ("hang ma"). The colony's size follows
## Progress.stat_value("bat_level") (0-5): BATS_BASE bats at level 0, more per level.
## Room numbers mirror tools/bat_cave_art.gd.

const TEX: Texture2D = preload("res://assets/sprites/bat_cave.png")
const BAT_TEX: Texture2D = preload("res://assets/sprites/bat.png")
const FLOOR := [Rect2i(12, 36, 200, 132), Rect2i(104, 168, 16, 8)]
const ROOST := Rect2(56, 6, 112, 10)
const OPENS_DAY := 8 # Xuân 8: Bé Na shows the way in
const BATS_BASE := 4 # what is left of the colony at first (Bé Na counts them)
const BATS_PER_LEVEL := 6

var roost: Interactable
var _bats: Array[Sprite2D] = []


func _init() -> void:
	super("bat_cave")
	dark = true
	entry_spot = position + Vector2(112, 160)


func _ready() -> void:
	build_room([TEX], FLOOR, [], Rect2(104, 172, 16, 4))
	roost = add_interactable("Soi đèn đếm dơi", Rect2(ROOST.position.x, 30, ROOST.size.x, 20))
	roost.needs_interact = true
	refresh()


## How many bats hang in the roost for the colony's level.
static func bat_count(level: int) -> int:
	return BATS_BASE + BATS_PER_LEVEL * level


## The roost shows the colony as it is now.
func refresh() -> void:
	var n := bat_count(Progress.stat_value("bat_level"))
	while _bats.size() < n:
		var s := Sprite2D.new()
		s.texture = BAT_TEX
		s.hframes = 2
		s.frame = 1
		s.flip_v = true # hanging upside down
		var i := _bats.size()
		s.position = Vector2(ROOST.position.x + 6 + fmod(i * 23.0, ROOST.size.x - 12), ROOST.end.y + 2 + (i % 3))
		add_child(s)
		_bats.append(s)
	for i in _bats.size():
		_bats[i].visible = i < n
