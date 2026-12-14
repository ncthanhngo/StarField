class_name BayArea
extends LayoutZone
## Vịnh Vĩnh Hy (zone "cua_lach"; assets/maps/cua_lach_kind.png from tools/cua_lach_layout.gd):
## the village terrace above, the river falling into a wide bay, a paved quay square with the
## harbour office (bay_office.png from tools/bay_art.gd), a long pier with two finger piers, a
## wooden jetty off the beach, and boats moored all round (bay_boats.png, decor only: the
## water under them still takes a cast). Lamps on the quay light up at night (Farm wires
## `lamps` and `window_rects` into the day cycle).

const OFFICE_TEX: Texture2D = preload("res://assets/sprites/bay_office.png")
const BOATS_TEX: Texture2D = preload("res://assets/sprites/bay_boats.png")
const LAMP_TEX: Texture2D = preload("res://assets/sprites/lamp_post.png")
const OFFICE_NAME := "Cảng Vĩnh Hy"
## The office doors' bottom centre is this cell's top-left corner (as LongHaiArea's shops).
const OFFICE_DOOR := Vector2i(37, 18)
## From the office's foot: its sign band (tools/bay_art.gd SIGN), the lit panes.
const OFFICE_SIGN := Rect2(-38, -40, 54, 9)
const OFFICE_PANES: Array[Rect2] = [
	Rect2(-44, -55, 9, 12), Rect2(-32, -55, 9, 12), Rect2(-20, -55, 9, 12), Rect2(-8, -55, 9, 12),
	Rect2(4, -55, 9, 12), Rect2(16, -55, 9, 12), Rect2(24, -79, 26, 8),
]
const BOAT_SIZE := Vector2(64, 32)
enum { BASKET, GHE, TRAWLER, TOUR, LAUNCH }
## [local cell, frame, bow to the right]: the boat's waterline lies across the cell.
const BOATS: Array = [
	# tour boats along the quay, the harbour launches in the basin east of the square
	[Vector2i(40, 23), TOUR, false], [Vector2i(44, 23), TOUR, true], [Vector2i(49, 17), LAUNCH, false],
	[Vector2i(52, 20), LAUNCH, true], [Vector2i(30, 23), GHE, true],
	# both sides of the two finger piers and the pier head
	[Vector2i(29, 27), GHE, false], [Vector2i(40, 27), GHE, true], [Vector2i(29, 29), TRAWLER, false],
	[Vector2i(41, 29), TRAWLER, true], [Vector2i(30, 34), TRAWLER, false], [Vector2i(40, 34), TOUR, true],
	[Vector2i(31, 36), GHE, false], [Vector2i(40, 36), GHE, true], [Vector2i(35, 42), TRAWLER, false],
	# basket boats round the beach jetty, fishing boats at the west jetty
	[Vector2i(21, 24), BASKET, false], [Vector2i(24, 24), BASKET, true], [Vector2i(27, 24), BASKET, false],
	[Vector2i(22, 28), BASKET, true], [Vector2i(24, 29), BASKET, false], [Vector2i(12, 38), GHE, false],
	[Vector2i(5, 38), GHE, true], [Vector2i(6, 41), BASKET, false], [Vector2i(12, 41), BASKET, true],
	# anchored out in the bay
	[Vector2i(45, 33), GHE, false], [Vector2i(57, 35), TRAWLER, true], [Vector2i(24, 32), GHE, true],
	[Vector2i(18, 38), TRAWLER, false], [Vector2i(14, 44), GHE, false], [Vector2i(52, 26), GHE, true],
]
## Basket boats pulled up on the beach.
const BEACHED: Array[Vector2i] = [Vector2i(4, 24), Vector2i(7, 26), Vector2i(4, 29), Vector2i(9, 30)]
const LAMPS: Array[Vector2i] = [Vector2i(26, 21), Vector2i(32, 21), Vector2i(40, 21), Vector2i(45, 21),
	Vector2i(36, 27), Vector2i(36, 34), Vector2i(36, 40)]
## Planters on the square: a tree in the middle, flowers round it.
const PLANTERS: Array[Rect2i] = [Rect2i(26, 17, 3, 3), Rect2i(42, 17, 3, 3)]

var lamps: Array[Sprite2D] = []
var window_rects: Array[Rect2] = []
var _taken: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	super("cua_lach")
	_rng.seed = 7171


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	super(map, ground) # ground art, water, piers, rock, woods, edges, gardens, the exit
	_make_office(map)
	for b: Array in BOATS:
		_add_boat(map, b[0], b[1], b[2], true)
	for c in BEACHED:
		_add_boat(map, c, BASKET, c.x % 2 == 0, false)
		_taken[c] = true
	for c in LAMPS:
		var lamp := map.add_prop("LampPost", LAMP_TEX, _world(c) + Vector2(8, 15), Rect2(-3, -4, 6, 4),
			Rect2(0, 0, 16, 32), 10.0)
		var sprite: Sprite2D = lamp.get_node("Sprite")
		sprite.region_enabled = false
		sprite.hframes = 2
		sprite.offset = Vector2(-8, -32)
		lamps.append(sprite)
		_taken[c] = true
	_plant(map)


func _make_office(map: MapBuilder) -> void:
	var foot := _world(OFFICE_DOOR)
	var office := map.add_prop("HarbourOffice", OFFICE_TEX, foot, Rect2(-49, -28, 102, 24), Rect2(), 110.0)
	var sign := Node2D.new()
	sign.name = "SignName"
	sign.draw.connect(func() -> void:
		var base := OFFICE_SIGN.position.y + OFFICE_SIGN.size.y * 0.5 + UiSkin.FONT * 0.35
		sign.draw_string(TownArea.SIGN_FONT, Vector2(OFFICE_SIGN.position.x, base), OFFICE_NAME,
			HORIZONTAL_ALIGNMENT_CENTER, OFFICE_SIGN.size.x, UiSkin.FONT, UiSkin.INK))
	office.add_child(sign)
	for r in OFFICE_PANES:
		window_rects.append(Rect2(foot + r.position, r.size))
	for y in range(OFFICE_DOOR.y - 6, OFFICE_DOOR.y + 1):
		for x in range(OFFICE_DOOR.x - 4, OFFICE_DOOR.x + 4):
			_taken[Vector2i(x, y)] = true


## A boat lying across `cell`; `afloat` ones rock gently on the water.
func _add_boat(map: MapBuilder, cell: Vector2i, frame: int, east: bool, afloat: bool) -> void:
	var s := Sprite2D.new()
	s.name = "Boat"
	s.texture = BOATS_TEX
	s.region_enabled = true
	s.region_rect = Rect2(Vector2(frame * BOAT_SIZE.x, 0), BOAT_SIZE)
	s.flip_h = east
	s.position = _world(cell) + Vector2(8, 8)
	if afloat:
		s.material = map.sway(0.3)
	else:
		FxTextures.add_shadow(s, 22.0)
	map._entities.add_child(s)


## Trees on the open grass (none on paths, gardens or the square), one in each planter, flowers.
func _plant(map: MapBuilder) -> void:
	for r in PLANTERS:
		_tree(map, r.get_center())
		for x in range(r.position.x, r.end.x):
			for y in range(r.position.y, r.end.y):
				var c := Vector2i(x, y)
				_taken[c] = true
				if c != r.get_center():
					map._ground_decal(DecorCatalog.pick(DecorCatalog.FLOWERS, _rng), _world(c) + Vector2(8, 14))
	for y in range(2, size.y - 1):
		for x in range(1, size.x - 1):
			var c := Vector2i(x, y)
			if layout.kind(c) != FarmLayout.GRASS or _taken.has(c) or _near_path(c):
				continue
			var roll := _rng.randf()
			if roll < 0.07:
				_tree(map, c)
			elif roll < 0.2:
				map._ground_decal(DecorCatalog.pick(DecorCatalog.FLOWERS if roll < 0.12 else DecorCatalog.TUFTS, _rng),
					_world(c) + Vector2(8, 14))


func _tree(map: MapBuilder, c: Vector2i) -> void:
	var spec := DecorCatalog.pick_tree(_rng)
	var tex := DecorCatalog.tex(spec[0])
	var trunk_w: float = spec[2]
	var tree := map.add_prop("Tree", tex, _world(c) + Vector2(8, 14), Rect2(-trunk_w * 0.5, -10, trunk_w, 8),
		Rect2(), tex.get_width() * 0.62)
	(tree.get_node("Sprite") as Sprite2D).material = map.sway(1.2)
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			_taken[c + Vector2i(dx, dy)] = true


## Keep trees a cell clear of paths, stairs, piers and water, so no lane gets blocked.
func _near_path(c: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var k := layout.kind(c + Vector2i(dx, dy))
			if k in [FarmLayout.PATH, FarmLayout.STAIRS, FarmLayout.BRIDGE, FarmLayout.FACE] or layout.is_wet(c + Vector2i(dx, dy)):
				return true
	return false


func _world(local: Vector2i) -> Vector2:
	return position + Vector2(local * TILE)
