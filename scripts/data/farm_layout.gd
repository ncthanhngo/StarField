class_name FarmLayout
extends RefCounted
## The farm map as two small pictures, one pixel per cell (docs/level-design-spec.md, 2):
## - assets/maps/farm_kind.png: what each cell is (colours in KINDS) and where the buildings
##   stand (one pixel each, colours in MARKERS; the cell under a marker takes the kind most of
##   its neighbours have).
## - assets/maps/farm_height.png: how high it lies, black 0, dark grey 1, light grey 2, white 3.
## Edit them in any paint program (no smoothing, exact colours). MapBuilder builds the map
## from them; tools/farm_terrain_art.gd paints the ground art (run generate_art after edits).
## Where a plateau ends to the south, the FACE_ROWS cells per step below it are its rock face
## (or a waterfall, under water); stairs cells cut through faces and plateau edges.
## No class_name references from tools: they load this script.

## Coastal kinds (Làng Vĩnh Hy): RED_SOIL red sandy farmland, WET_SAND the beach the tide wets,
## ROCK the headland's rock (solid), POOL rock pools, SEA open sea, REEF the reef under it.
enum { GRASS, FOREST, WATER, SAND, PATH, STAIRS, BRIDGE, FIELD, CLEARED, PASTURE, FACE,
	RED_SOIL, WET_SAND, ROCK, POOL, SEA, REEF }
const KIND_PNG := "res://assets/maps/farm_kind.png"
const HEIGHT_PNG := "res://assets/maps/farm_height.png"
const KINDS := {
	"50a050": GRASS, "1e5a28": FOREST, "3070d0": WATER, "e8d088": SAND, "c08040": PATH,
	"909090": STAIRS, "8a5a2a": BRIDGE, "a07850": FIELD, "c8a070": CLEARED, "b0d070": PASTURE,
	"c86a3a": RED_SOIL, "c8b070": WET_SAND, "6a6a78": ROCK, "5aa0a8": POOL, "2a6a9a": SEA, "3a8a7a": REEF,
}
const MARKERS := {
	"ff0000": "house", "ff8000": "coop", "ffff00": "greenhouse", "000000": "cave",
	"4040ff": "mailbox", "00ffff": "bin", "ffffff": "well", "ffe080": "lamp", "606060": "boulder",
	"804000": "stump", "00ff80": "banyan", "ff4080": "exit_town", "80ff40": "exit_forest",
	"8080ff": "boat", "c05030": "barn",
	# Làng Vĩnh Hy zones (LayoutZone): exits to the named zone, and points of interest.
	"ff80ff": "exit_farm", "ff8080": "exit_town", "80c0ff": "exit_bai_da", "c080ff": "exit_bai_nam",
	"e0a0ff": "exit_ferry", "a0c0ff": "exit_cua_lach", "c0a0ff": "exit_hang_ong", "a0ffa0": "spawn",
	"202020": "bat_cave",
}
const FACE_ROWS := 2
const MAX_HEIGHT := 3
const WALKABLE: Array[int] = [GRASS, SAND, PATH, STAIRS, BRIDGE, FIELD, CLEARED, PASTURE, RED_SOIL, WET_SAND]
## Water of any kind (fishable, solid).
const WET: Array[int] = [WATER, POOL, SEA, REEF]

var size := Vector2i.ZERO
var markers: Dictionary = {} # name -> Array[Vector2i]
var _kind := PackedByteArray()
var _height := PackedByteArray()


## The farm's layout (no self-reference by class name: tools load this script with --script).
static func load_farm() -> RefCounted:
	return load("res://scripts/data/farm_layout.gd").new((load(KIND_PNG) as Texture2D).get_image(),
		(load(HEIGHT_PNG) as Texture2D).get_image())


## Any zone laid out the same way: assets/maps/<zone>_kind.png and <zone>_height.png.
static func load_zone(zone: String) -> RefCounted:
	if zone == "farm":
		return load_farm()
	return load("res://scripts/data/farm_layout.gd").new(
		(load("res://assets/maps/%s_kind.png" % zone) as Texture2D).get_image(),
		(load("res://assets/maps/%s_height.png" % zone) as Texture2D).get_image())


func _init(kind_img: Image, height_img: Image) -> void:
	size = kind_img.get_size()
	_kind.resize(size.x * size.y)
	_height.resize(size.x * size.y)
	var marked: Array[Vector2i] = []
	for y in size.y:
		for x in size.x:
			var i := y * size.x + x
			_height[i] = clampi(roundi(height_img.get_pixel(x, y).v * MAX_HEIGHT), 0, MAX_HEIGHT)
			var hex := kind_img.get_pixel(x, y).to_html(false)
			if KINDS.has(hex):
				_kind[i] = KINDS[hex]
			elif MARKERS.has(hex):
				var id: String = MARKERS[hex]
				if not markers.has(id):
					markers[id] = []
				markers[id].append(Vector2i(x, y))
				marked.append(Vector2i(x, y))
			else:
				push_warning("farm layout: unknown colour #%s at %s" % [hex, Vector2i(x, y)])
	for cell in marked:
		_kind[cell.y * size.x + cell.x] = _neighbour_kind(cell)
	for y in size.y:
		for x in size.x:
			var cell := Vector2i(x, y)
			if kind(cell) != STAIRS and face_source(cell) != Vector2i(-1, -1):
				_kind[y * size.x + x] = FACE


## The kind most of the four neighbours have (for a marker's own cell).
func _neighbour_kind(cell: Vector2i) -> int:
	var count: Dictionary = {}
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var n: Vector2i = cell + d
		if has(n):
			var k := _kind[n.y * size.x + n.x]
			count[k] = count.get(k, 0) + (2 if k == PATH else 1)
	var best := GRASS
	for k in count:
		if count[k] > count.get(best, 0):
			best = k
	return best


func has(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < size.x and cell.y < size.y


## Off the map a cell counts as its nearest edge cell.
func kind(cell: Vector2i) -> int:
	var c := cell.clamp(Vector2i.ZERO, size - Vector2i.ONE)
	return _kind[c.y * size.x + c.x]


func height(cell: Vector2i) -> int:
	var c := cell.clamp(Vector2i.ZERO, size - Vector2i.ONE)
	return _height[c.y * size.x + c.x]


## The plateau cell whose rock face covers `cell`, or (-1, -1): the nearest higher cell above
## within FACE_ROWS per step of height.
func face_source(cell: Vector2i) -> Vector2i:
	var h := height(cell)
	for k in range(1, FACE_ROWS * 2 + 1):
		var up := cell - Vector2i(0, k)
		if up.y < 0:
			break
		var dh := height(up) - h
		if dh > 0 and k <= FACE_ROWS * dh:
			return up
	return Vector2i(-1, -1)


func is_wet(cell: Vector2i) -> bool:
	return kind(cell) in WET


func is_walkable(cell: Vector2i) -> bool:
	return kind(cell) in WALKABLE


## A step between two side-by-side walkable cells of different heights (not through stairs).
func is_ledge(a: Vector2i, b: Vector2i) -> bool:
	return height(a) != height(b) and kind(a) != STAIRS and kind(b) != STAIRS \
		and kind(a) != FACE and kind(b) != FACE


func cells_of(k: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in size.y:
		for x in size.x:
			if _kind[y * size.x + x] == k:
				out.append(Vector2i(x, y))
	return out


func marker(id: String) -> Vector2i:
	return markers[id][0] if markers.has(id) else Vector2i(-1, -1)


## Bounding rect of every cell of the given kinds.
func bounds(kinds: Array) -> Rect2i:
	var r := Rect2i()
	for y in size.y:
		for x in size.x:
			if _kind[y * size.x + x] in kinds:
				r = Rect2i(x, y, 1, 1) if not r.has_area() else r.expand(Vector2i(x, y)).merge(Rect2i(x, y, 1, 1))
	return r
