class_name MountainArea
extends LayoutZone
## Lăng Ông: the shrine up the mountain path from the west end of the forest trail, open from
## the start (Làng Vĩnh Hy's story needs it in year 1). Laid out like the farm
## (assets/maps/mountain_kind.png + mountain_height.png, ground art mountain_terrain.png):
## three terraces, a stone path climbing from the foot of the hill up stairs through two rock
## faces to the pagoda; a cold stream runs down the west side and falls over both faces (its
## own fish, ItemDB "mountain"), a side path crosses it on planks; vegetable rows on the middle
## slope; tea bushes and mountain herbs turn up on the grass (Forage region "mountain").
## Sư Tịnh keeps the pagoda; its offerings table trades (NewcomerDB.ALTAR_TRADES).

const SIZE := Vector2i(32, 24) # = the layout pictures' size
const PATH_COL := 16 # the path runs in columns 15 and 16
const TEMPLE_CELL := Vector2i(16, 7) # bottom-centre of the pagoda (its door)
const TEMPLE_TEX: Texture2D = preload("res://assets/sprites/chua_nui.png")
## After the restoration (project lang_ong): the same frame, new roofs and paint.
const RESTORED_TEX: Texture2D = preload("res://assets/sprites/chua_nui_restored.png")
## Khuê's painting of Ông Về (MQ38) on an easel in the yard, right of the door.
const PAINTING_TEX: Texture2D = preload("res://assets/sprites/tranh_khue.png")
const PAINTING_CELL := Vector2i(19, 9)
const PAINTING_TEXT := "Bức tranh Khuê vẽ ngày Ông về: cá voi mẹ phun nước, con nhỏ bơi sát bên, dọc bờ là hàng đèn lồng đỏ. Góc tranh ghi: \"Lễ Cầu Ngư, năm thứ mười lăm.\""
const SIGN_TEX: Texture2D = preload("res://assets/sprites/signpost.png")
const YARD := Rect2i(-5, 0, 11, 5) # Sư Tịnh's yard, relative to the cell before the pagoda door

var altar: Interactable
var painting: Interactable
var _temple_sprite: Sprite2D
var _painting_prop: Node2D
var free_cells: Array[Vector2i] = [] # open grass for forage
var exit_hint: Array = []
var door_cell := Vector2i.ZERO # world cell in front of the pagoda door
var _taken: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	super("mountain")
	garden_rows = [6, 7] # the monks' vegetable rows
	freezes = true
	entry_spot = position + Vector2(PATH_COL * TILE, (SIZE.y - 2) * TILE + 8)
	_rng.seed = 7373


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	super(map, ground) # ground, art, stream, bridge, rock faces, ledges, woods, edges
	var origin := Vector2i(position / TILE)
	for y in SIZE.y:
		for x in SIZE.x:
			var c := Vector2i(x, y)
			if layout.kind(c) != FarmLayout.GRASS:
				_taken[c] = true
				if layout.is_wet(c):
					_mark(Rect2i(x - 1, y, 3, 1))
	var temple := map.add_prop("Pagoda", TEMPLE_TEX, _world(TEMPLE_CELL) + Vector2(0, 15), Rect2(-36, -14, 72, 13), Rect2(), 80.0)
	altar = map._add_interactable(temple, "Bàn thờ trước lăng: dâng lễ, đổi đồ", Vector2(0, 4), Vector2(40, 10))
	altar.needs_interact = true
	_temple_sprite = temple.get_node("Sprite")
	_painting_prop = map.add_prop("KhuePainting", PAINTING_TEX, _world(PAINTING_CELL) + Vector2(8, 15), Rect2(-6, -4, 12, 4), Rect2(), 14.0)
	painting = map._add_interactable(_painting_prop, "Bức tranh của Khuê", Vector2(0, -4), Vector2(16, 12))
	painting.needs_interact = true
	_mark(Rect2i(PAINTING_CELL.x, PAINTING_CELL.y, 1, 1))
	door_cell = origin + TEMPLE_CELL + Vector2i(0, 1)
	_mark(Rect2i(TEMPLE_CELL.x - 6, 0, 12, TEMPLE_CELL.y + 1))
	_mark(Rect2i(TEMPLE_CELL.x + YARD.position.x, TEMPLE_CELL.y + 1 + YARD.position.y, YARD.size.x, YARD.size.y))
	map.add_prop("Signpost", SIGN_TEX, _world(Vector2i(PATH_COL + 1, SIZE.y - 3)) + Vector2(8, 15), Rect2(-3, -4, 6, 4), Rect2(), 8.0)
	_mark(Rect2i(PATH_COL + 1, SIZE.y - 3, 1, 1))
	_plant_trees(map)
	for y in range(2, SIZE.y - 1):
		for x in range(1, SIZE.x - 1):
			if not _taken.has(Vector2i(x, y)):
				free_cells.append(origin + Vector2i(x, y))
	for i in 50:
		var c := Vector2i(_rng.randi_range(1, SIZE.x - 2), _rng.randi_range(1, SIZE.y - 2))
		if not _taken.has(c):
			map._ground_decal(DecorCatalog.pick(DecorCatalog.FLOWERS if i % 3 == 0 else DecorCatalog.TUFTS, _rng),
				_world(c) + Vector2(8, 14))
	add_exit(Rect2((PATH_COL - 1) * TILE, SIZE.y * TILE - 8, 32, 8))
	exit_hint = [position + Vector2(PATH_COL * TILE, SIZE.y * TILE - 16), "Lối về → Rừng Thông (đi tiếp về phía Nam)"]


## A few pines and hill trees on the open slopes (the woods at the edges are the layout's).
func _plant_trees(map: MapBuilder) -> void:
	var cells: Array[Vector2i] = []
	for y in range(0, SIZE.y):
		for x in range(0, SIZE.x):
			cells.append(Vector2i(x, y))
	map._shuffle(cells)
	for local in cells:
		if _rng.randf() > 0.08:
			continue
		var spec := DecorCatalog.pick_tree(_rng)
		var tex := DecorCatalog.tex(spec[0])
		var w := ceili(tex.get_width() / float(TILE))
		var h := ceili(tex.get_height() / float(TILE))
		var base := Rect2i(local.x - w / 2, local.y - h / 2, w, h / 2 + 1)
		if _hits(base):
			continue
		var trunk_w: float = spec[2]
		var tree := map.add_prop("Tree", tex, _world(local) + Vector2(8, 14), Rect2(-trunk_w * 0.5, -10, trunk_w, 8),
			Rect2(), tex.get_width() * 0.62)
		(tree.get_node("Sprite") as Sprite2D).material = map.sway(1.4 if h >= 4 else 0.9)
		_mark(base)


## The shrine as the story left it: restored once lang_ong is built; Khuê's painting once Ông về.
func refresh() -> void:
	_temple_sprite.texture = RESTORED_TEX if Progress.projects.has("lang_ong") else TEMPLE_TEX
	var shown := Progress.stat_value("ong_ve") > 0
	_painting_prop.visible = shown
	painting.collision_layer = 4 if shown else 0 # no prompt while there is nothing there
	(_painting_prop as StaticBody2D).collision_layer = 1 if shown else 0


func _world(local: Vector2i) -> Vector2:
	return position + Vector2(local * TILE)


func _mark(r: Rect2i) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			_taken[Vector2i(x, y)] = true


func _hits(r: Rect2i) -> bool:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if _taken.has(Vector2i(x, y)):
				return true
	return false
