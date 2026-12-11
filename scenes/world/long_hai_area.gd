class_name LongHaiArea
extends LayoutZone
## Thị trấn Long Hải (assets/maps/long_hai_kind.png from tools/long_hai_layout.gd, ground art
## long_hai_terrain.png): a flat town of streets and grass, reached only by bus from the
## village's west gate (LongHaiServices), so it has no edge exit and no water. Three building
## lots (LOTS) stay free of trees for the shops that come later.

const BUS_TEX: Texture2D = preload("res://assets/sprites/bus_stop.png")
const BUILDINGS_TEX: Texture2D = preload("res://assets/sprites/long_hai_buildings.png")
const BUS_CELL := Vector2i(3, 13) # bottom-centre of the shelter, on the grass above the street
## Building lots (local cells): the market, the electronics shop, the post office.
const LOTS: Array[Rect2i] = [Rect2i(6, 6, 6, 7), Rect2i(17, 6, 6, 7), Rect2i(29, 6, 6, 7)]

## id -> door cell (local; the door's bottom-centre is the cell's top-left, on the street), frame in
## BUILDINGS_TEX, signboard text. Each stands on its lot (LOTS).
const BUILDINGS := {
	"cho": {"door": Vector2i(9, 13), "frame": 0, "sign": "Chợ huyện"},
	"dien_may": {"door": Vector2i(20, 13), "frame": 1, "sign": "Điện máy"},
	"buu_dien": {"door": Vector2i(32, 13), "frame": 2, "sign": "Bưu điện"},
}

## Where each of TownDB.TOWNSFOLK lives (local door cell, the base of their schedule cells): the
## driver on the street in front of the shelter, the rest at their shop's door.
const HOMES := {"tai_xe_hung": BUS_CELL + Vector2i(0, 2), "chi_ngoc": Vector2i(9, 13), "anh_phat": Vector2i(20, 13),
	"co_thu": Vector2i(32, 13)}

var bus_stop: Interactable
var doors: Dictionary = {} # building id -> Interactable
var _taken: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	super("long_hai") # entry_spot = the "spawn" marker, beside the shelter
	_rng.seed = 4646


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	super(map, ground) # ground art, edges, woods
	for y in size.y:
		for x in size.x:
			if layout.kind(Vector2i(x, y)) != FarmLayout.GRASS:
				_taken[Vector2i(x, y)] = true
	for lot in LOTS:
		_mark(lot.grow(1))
	var shelter := map.add_prop("BusStop", BUS_TEX, _world(BUS_CELL) + Vector2(8, 15), Rect2(-18, -8, 36, 7), Rect2(), 40.0)
	bus_stop = map._add_interactable(shelter, "Trạm xe buýt về Làng Vĩnh Hy", Vector2(0, 4), Vector2(36, 12))
	bus_stop.needs_interact = true
	_mark(Rect2i(BUS_CELL.x - 1, BUS_CELL.y - 2, 3, 3))
	for id: String in BUILDINGS:
		_make_building(map, id)
	_plant_trees(map)
	for i in 60:
		var c := Vector2i(_rng.randi_range(1, size.x - 2), _rng.randi_range(2, size.y - 3))
		if not _taken.has(c):
			map._ground_decal(DecorCatalog.pick(DecorCatalog.FLOWERS if i % 3 == 0 else DecorCatalog.TUFTS, _rng),
				_world(c) + Vector2(8, 14))


func _make_building(map: MapBuilder, id: String) -> void:
	var b: Dictionary = BUILDINGS[id]
	var door: Vector2i = b.door
	var prop := map.add_prop("LongHai_" + id, BUILDINGS_TEX, _world(door), Rect2(-37, -46, 74, 43),
		Rect2(b.frame * 80, 0, 80, 80), 90.0)
	var hit := map._add_interactable(prop, b.sign, Vector2(0, -6), Vector2(16, 12))
	hit.needs_interact = true
	doors[id] = hit
	TownArea.add_sign_text(prop, b.sign)
	_mark(Rect2i(door.x - 3, door.y - 5, 6, 5))


func _plant_trees(map: MapBuilder) -> void:
	var cells: Array[Vector2i] = []
	for y in range(1, size.y - 1):
		for x in range(0, size.x):
			cells.append(Vector2i(x, y))
	map._shuffle(cells)
	for local in cells:
		var edge := mini(local.x, size.x - 1 - local.x)
		if _rng.randf() > (0.7 if edge < 2 or local.y < 3 or local.y > size.y - 4 else 0.04):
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
