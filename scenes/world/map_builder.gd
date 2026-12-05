class_name MapBuilder
extends RefCounted
## Builds the farm map in code: tileset, a winding river (west -> east) with a bridge and a
## creek from the north that splits the north bank into two islands (second bridge),
## autotiled dirt paths, a fenced weedy garden, buildings (more in farm_structures.gd),
## a forest edge and scattered decoration. Choppable trees, rocks and boulders are listed
## in `resource_spawns` for the farm's ResourceField. Any free grass cell can be tilled;
## MapBuilder lists them in `tillable`.
## Also adds the presentation details that belong to the layout: drop shadows, wind sway,
## a grass-detail overlay, the chimney, lamp posts and window positions for night lighting.
## The layout is seeded, so the same seed always produces the same map.

const TILE := 16
const SIZE := WorldDB.MAP_SIZE

const TERRAIN: Texture2D = preload("res://assets/limezu/terrain.png")
const CAMPING: Texture2D = preload("res://assets/limezu/camping.png")
const HOUSE_TEX: Texture2D = preload("res://assets/limezu/house.png")
const WATER_TEX: Texture2D = preload("res://assets/limezu/water.png")
const WATER_CORNERS_TEX: Texture2D = preload("res://assets/limezu/water_corners.png")
const SHOP_TEX: Texture2D = preload("res://assets/limezu/shop.png")
const BIN_TEX: Texture2D = preload("res://assets/sprites/shipping_bin.png")
const CHIMNEY_TEX: Texture2D = preload("res://assets/sprites/chimney.png")
const LAMP_TEX: Texture2D = preload("res://assets/sprites/lamp_post.png")
const SWAY_SHADER: Shader = preload("res://scenes/fx/sway.gdshader")
const FISH_CRATE_TEX: Texture2D = preload("res://assets/limezu/fish_crate.png")

const SRC_TERRAIN := 0
const SRC_WATER := 2
const SRC_CAMPING := 3
const SRC_WATER_CORNERS := 4

const T_GRASS := Vector2i(1, 7)
## Autotile origins in terrain.png: 3x3 edge block and 2x2 inner-corner block.
const PATH_EDGES := Vector2i(8, 30)
const PATH_CORNERS := Vector2i(11, 30)
const WATER_FRAMES := 8
const T_BRIDGE: Array[Vector2i] = [Vector2i(3, 16), Vector2i(4, 16)]

const RIVER_BASE := 29.0
const BRIDGE_SEARCH_COL := 32 # the main bridge goes where the river runs straight near here
const ROAD_ROW := 19
const SHOP_ROAD_GAP := 10 # rows from the south bank to the shop road; the shop sits in between
const GARDEN_RECT := Rect2i(24, 6, 22, 9) # fenced grass full of weeds at the start
const GARDEN_WEEDS := 0.55 # share of garden cells that start with weeds
const GARDEN_CLEARED := Rect2i(28, 10, 12, 5) # by the gate: already cleared at the start
const GARDEN_ROCKS := 0.09 # share of the other garden cells with a small rock
const GARDEN_TWIGS := 0.09 # ... and with a fallen branch
const MEADOW_WEEDS := 0.12 # share of other free grass cells
const PATH_WEEDS := 0.12 # share of free grass cells along the paths
const GATE_COLS: Array[int] = [33, 34]
## Country house sprite (288x256) drawn with its top-left at HOUSE_ORIGIN. Measurements below
## are in sprite pixels: the front door sits on the left wing above a short flight of steps.
const HOUSE_ORIGIN := Vector2(16, 16)
const HOUSE_DOOR := Vector2(40, 170) # bottom-centre of the front door
const HOUSE_STEPS_BOTTOM := 208.0
## The left wing (door, porch, steps) is drawn as its own sprite that y-sorts at the back
## of the porch, so a player standing on the porch or the steps is drawn in front of it.
const HOUSE_WING_W := 96
const HOUSE_WING_SORT_Y := 174.0
## Solid parts in sprite pixels; the porch deck and the steps stay walkable.
const HOUSE_SOLIDS: Array[Rect2] = [
	Rect2(8, 128, 88, 46), # left wing walls behind the porch
	Rect2(96, 140, 186, 110), # main house and its raised veranda
	Rect2(78, 192, 18, 58), # veranda railing beside the steps
	Rect2(4, 174, 12, 20), # porch edge, left
	Rect2(8, 190, 14, 22), # beside the steps, left
	Rect2(80, 186, 16, 26), # beside the steps, right
]
const HOUSE_WINDOWS: Array[Rect2] = [Rect2(68, 145, 15, 16), Rect2(124, 146, 28, 18),
	Rect2(175, 148, 31, 18), Rect2(163, 106, 15, 13)]
const HOUSE_CHIMNEY := Vector2(236, 62) # bottom-centre of the chimney on the right roof slope
const PATH_COL := 3 # the house path runs down columns PATH_COL and PATH_COL + 1

var rng := RandomNumberGenerator.new()

## Outputs used by the farm.
var tillable: Dictionary = {} # free grass cells that the hoe can turn into soil
var garden: Dictionary = {} # cells inside the garden fence
var weed_cells: Array[Vector2i] = [] # where weeds grow at the start
var decals_at: Dictionary = {} # cell -> Array[Sprite2D] ground decor, hidden when tilled
var river: Dictionary = {} # cell -> true, includes bank cells and cells under the bridge
var fishable: Dictionary = {} # open-water cells
var river_top: Dictionary = {} # column -> first river row
var river_bottom: Dictionary = {} # column -> last river row
var bridge_col := 0
var home_spot := Vector2.ZERO # on the porch steps, where the player comes out of the house
var door: Interactable
## zone id -> Interactable door / walk-in exit Area2D, and where the player reappears outside.
var doors: Dictionary = {}
var exits: Dictionary = {}
var return_spots: Dictionary = {}
var coop_hatch: Interactable
var coop_hatch_spot := Vector2.ZERO
var pasture := Rect2() # world rect the chickens roam outside
var resource_spawns: Array[Dictionary] = [] # trees, rocks, boulders for the ResourceField
var hints: Array = [] # [world pos, text] shown when the player is near
var glows: Array = [] # [world pos, radius] lanterns that light up at night
var creek_bridge_row := 0
var shipping_bin: Interactable
var shop: Interactable
var shipping_bin_sprite: Sprite2D # 2 frames: closed, open
var mailbox: Interactable # FarmLandmarks
var mailbox_sprite: Sprite2D # region x 0: flag down, 16: flag up (mail waiting)
var well: Interactable
var banyan: Interactable
var chimney_top := Vector2.ZERO # where smoke puffs start
var window_rects: Array[Rect2] = [] # world rects of the house windows
var lamps: Array[Sprite2D] = [] # lamp posts (2 frames: off, on)
var meadow: Array[Vector2i] = [] # open grass cells, for butterflies and fireflies
var bridge_cells: Dictionary = {} # cell -> true, for wooden footsteps
var islands: Dictionary = {} # land cells of the small river islands
var creek_cells: Dictionary = {} # open creek water (freezes in winter), set when painting
var _island_bridges: Dictionary = {} # cell -> plank column (0 or 1)
var path_cells: Dictionary = {}

var _ground: TileMapLayer
var _water: TileMapLayer
var _bridge: TileMapLayer
var _entities: Node2D
var _decor: Node2D
var _paths: Dictionary = {}
var _blocked: Dictionary = {} # cells where nothing may be scattered
var _reserved: Dictionary = {} # cells taken by tree trunks / props
var _no_till: Dictionary = {} # building footprints, fence, lamps
var _structures := FarmStructures.new(self)


func build(ground: TileMapLayer, water: TileMapLayer, bridge: TileMapLayer,
		entities: Node2D, decor: Node2D, seed_value: int = 20261205) -> void:
	rng.seed = seed_value
	_ground = ground
	_water = water
	_bridge = bridge
	_entities = entities
	_decor = decor
	var ts := build_tileset()
	for layer in [ground, water, bridge]:
		layer.tile_set = ts
	_make_river()
	_make_field()
	_make_paths()
	_paint()
	_make_ground_detail()
	_make_buildings()
	_structures.build()
	FarmLandmarks.new(self).build()
	_make_fence()
	_scatter_trees()
	_scatter_small_decor()
	_scatter_garden_debris()
	_collect_tillable()
	_structures = null # it points back at this builder: drop the cycle so both get freed


# --- tileset ----------------------------------------------------------------

func build_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)

	var terrain := _add_atlas(ts, TERRAIN, SRC_TERRAIN)
	terrain.create_tile(T_GRASS)
	for origin in [PATH_EDGES]:
		for y in 3:
			for x in 3:
				if not terrain.has_tile(origin + Vector2i(x, y)):
					terrain.create_tile(origin + Vector2i(x, y))
	for origin in [PATH_CORNERS]:
		for y in 2:
			for x in 2:
				terrain.create_tile(origin + Vector2i(x, y))

	# Water: 3x3 autotile, frames every 3 columns; corners: 2x2, frames every 2 columns.
	var water := _add_atlas(ts, WATER_TEX, SRC_WATER)
	for y in 3:
		for x in 3:
			_animated_water_tile(water, Vector2i(x, y), 2)
	var corners := _add_atlas(ts, WATER_CORNERS_TEX, SRC_WATER_CORNERS)
	for y in 2:
		for x in 2:
			_animated_water_tile(corners, Vector2i(x, y), 1)

	var camping := _add_atlas(ts, CAMPING, SRC_CAMPING)
	for c in T_BRIDGE:
		camping.create_tile(c)
	return ts


func _add_atlas(ts: TileSet, tex: Texture2D, id: int) -> TileSetAtlasSource:
	var src := TileSetAtlasSource.new()
	src.texture = tex
	src.texture_region_size = Vector2i(TILE, TILE)
	ts.add_source(src, id)
	return src


func _animated_water_tile(src: TileSetAtlasSource, c: Vector2i, gap: int) -> void:
	src.create_tile(c)
	src.set_tile_animation_columns(c, 0)
	src.set_tile_animation_separation(c, Vector2i(gap, 0))
	src.set_tile_animation_frames_count(c, WATER_FRAMES)
	for f in WATER_FRAMES:
		src.set_tile_animation_frame_duration(c, f, 0.18)
	var data := src.get_tile_data(c, 0)
	data.add_collision_polygon(0)
	var h := TILE * 0.5
	data.set_collision_polygon_points(0, 0, PackedVector2Array([
		Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)]))


# --- layout -----------------------------------------------------------------

func _make_river() -> void:
	var prev_top := -1
	var prev_bottom := -1
	for x in range(-1, SIZE.x + 1):
		# Gentle slopes keep bank segments long, so the river curves instead of zig-zagging.
		var center := RIVER_BASE + 3.2 * sin(x * 0.085) + 1.2 * sin(x * 0.19 + 1.3)
		var top := roundi(center) - 2
		var bottom := roundi(center) + 2 + (1 if sin(x * 0.15 + 0.5) > 0.3 else 0)
		if prev_top >= 0:
			top = clampi(top, prev_top - 1, prev_top + 1)
			bottom = clampi(bottom, prev_bottom - 1, prev_bottom + 1)
		prev_top = top
		prev_bottom = bottom
		river_top[x] = top
		river_bottom[x] = bottom
		for y in range(top, bottom + 1):
			river[Vector2i(x, y)] = true

	# The creeks flow in from the north edge and join the river, cutting the north bank
	# into islands: the house island, the garden island and the east island.
	for creek in WorldDB.CREEKS:
		for x in range(creek.x, creek.x + creek.y):
			for y in range(-1, river_top[x]):
				river[Vector2i(x, y)] = true
	creek_bridge_row = ROAD_ROW
	_make_islands()

	# Bridge where the river runs straight for a few columns near the middle.
	bridge_col = BRIDGE_SEARCH_COL
	var found := false
	for offset in range(0, 12):
		for x in [BRIDGE_SEARCH_COL - offset, BRIDGE_SEARCH_COL + offset]:
			if _is_straight(x):
				bridge_col = x
				found = true
				break
		if found:
			break

	for cell in river:
		if not _in_map(cell) or cell.x in [bridge_col, bridge_col + 1] or _on_creek_bridge(cell) \
				or _island_bridges.has(cell):
			continue
		var open := true
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			open = open and river.has(cell + d)
		if open:
			fishable[cell] = true


## Islands keep two rows of water on each side; a footbridge runs down to each from the
## north bank, and the bank cell in front of it is kept clear.
func _make_islands() -> void:
	for spec in WorldDB.RIVER_ISLANDS:
		for x in range(spec.x, spec.x + spec.y):
			for y in range(river_top[x] + 2, river_bottom[x] - 1):
				river.erase(Vector2i(x, y))
				islands[Vector2i(x, y)] = true
		# Footbridge on two columns whose north bank lines up, nearest the middle.
		var mid: int = spec.x + spec.y / 2 - 1
		for offset in spec.y:
			var x: int = mid + (offset / 2 if offset % 2 == 0 else -(offset + 1) / 2)
			if x > spec.x and x + 1 < spec.x + spec.y - 1 and river_top[x] == river_top[x + 1]:
				mid = x
				break
		for i in 2:
			var x := mid + i
			for y in range(river_top[x], river_top[x] + 2):
				_island_bridges[Vector2i(x, y)] = i
			_paths[Vector2i(x, river_top[x] - 1)] = true


func _on_creek_bridge(cell: Vector2i) -> bool:
	if cell.y not in [creek_bridge_row, creek_bridge_row + 1]:
		return false
	for creek in WorldDB.CREEKS:
		if cell.x >= creek.x and cell.x < creek.x + creek.y:
			return true
	return false


func _is_straight(x: int) -> bool:
	for dx in range(-1, 3):
		if river_top[x + dx] != river_top[x] or river_bottom[x + dx] != river_bottom[x]:
			return false
	return true


func _make_field() -> void:
	for y in range(GARDEN_RECT.position.y, GARDEN_RECT.end.y):
		for x in range(GARDEN_RECT.position.x, GARDEN_RECT.end.x):
			garden[Vector2i(x, y)] = true


func _make_paths() -> void:
	var b := bridge_col
	var south_road: int = river_bottom[b] + SHOP_ROAD_GAP
	# House steps down to the farm road.
	var steps_row := floori((HOUSE_ORIGIN.y + HOUSE_STEPS_BOTTOM) / TILE)
	_path_rect(Rect2i(PATH_COL, steps_row, 2, ROAD_ROW - steps_row))
	# Farm road from the house to the bridge, with a spur into the field gate.
	_path_rect(Rect2i(PATH_COL, ROAD_ROW, b + 2 - PATH_COL, 2))
	_path_rect(Rect2i(GATE_COLS[0], GARDEN_RECT.end.y + 1, 2, ROAD_ROW - GARDEN_RECT.end.y - 1))
	# Bridge approaches and the south road to the shop.
	_path_rect(Rect2i(b, ROAD_ROW, 2, river_top[b] - ROAD_ROW))
	_path_rect(Rect2i(b, river_bottom[b] + 1, 2, south_road - river_bottom[b] + 1))
	_path_rect(Rect2i(b, south_road, 11, 2))
	_structures.add_paths(south_road)


func _path_rect(r: Rect2i) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			_paths[Vector2i(x, y)] = true


func _paint() -> void:
	for y in SIZE.y:
		for x in SIZE.x:
			var cell := Vector2i(x, y)
			if _paths.has(cell):
				_ground.set_cell(cell, SRC_TERRAIN, _terrain_tile(cell, _paths, PATH_EDGES, PATH_CORNERS))
			else:
				_ground.set_cell(cell, SRC_TERRAIN, T_GRASS)
	for cell in river:
		if not _in_map(cell):
			continue
		_blocked[cell] = true
		if cell.x in [bridge_col, bridge_col + 1]:
			bridge_cells[cell] = true
			_bridge.set_cell(cell, SRC_CAMPING, T_BRIDGE[cell.x - bridge_col])
			continue
		if _island_bridges.has(cell):
			bridge_cells[cell] = true
			_bridge.set_cell(cell, SRC_CAMPING, T_BRIDGE[_island_bridges[cell]])
			continue
		if cell.y < river_top.get(cell.x, 0) and not _on_creek_bridge(cell):
			creek_cells[cell] = true
		if _on_creek_bridge(cell):
			# Same planks turned sideways (transposed) for the east-west crossing.
			bridge_cells[cell] = true
			_bridge.set_cell(cell, SRC_CAMPING, T_BRIDGE[cell.y - creek_bridge_row],
				TileSetAtlasSource.TRANSFORM_TRANSPOSE)
			continue
		var t := _autotile(cell, river)
		_water.set_cell(cell, SRC_WATER_CORNERS if t[0] else SRC_WATER, t[1])
	for cell in _paths:
		_blocked[cell] = true
		path_cells[cell] = true
	for cell in garden:
		_blocked[cell] = true # keep scattered decor out of the garden


## Picks the autotile piece for `cell` inside `region`. Returns [is_inner_corner, coords]:
## coords are relative to the 3x3 edge block, or to the 2x2 inner-corner block
## (corner pieces are used when all four sides are inside but one diagonal is not).
func _autotile(cell: Vector2i, region: Dictionary) -> Array:
	var n := region.has(cell + Vector2i.UP)
	var s := region.has(cell + Vector2i.DOWN)
	var w := region.has(cell + Vector2i.LEFT)
	var e := region.has(cell + Vector2i.RIGHT)
	var x := 0 if not w else (2 if not e else 1)
	var y := 0 if not n else (2 if not s else 1)
	if x != 1 or y != 1:
		return [false, Vector2i(x, y)]
	if not region.has(cell + Vector2i(1, 1)):
		return [true, Vector2i(0, 0)]
	if not region.has(cell + Vector2i(-1, 1)):
		return [true, Vector2i(1, 0)]
	if not region.has(cell + Vector2i(1, -1)):
		return [true, Vector2i(0, 1)]
	if not region.has(cell + Vector2i(-1, -1)):
		return [true, Vector2i(1, 1)]
	return [false, Vector2i(1, 1)]


func _terrain_tile(cell: Vector2i, region: Dictionary, edges: Vector2i, corners: Vector2i) -> Vector2i:
	var t := _autotile(cell, region)
	return (corners if t[0] else edges) + t[1]


# --- buildings & fence ----------------------------------------------------------

func _make_buildings() -> void:
	# Farmhouse: the sprite has its own drop shadow. The main part sorts at its bottom edge,
	# the left wing (porch and steps) at the back of the porch so the player can climb up.
	var tex_size := HOUSE_TEX.get_size()
	var main_region := Rect2(HOUSE_WING_W, 0, tex_size.x - HOUSE_WING_W, tex_size.y)
	var house_foot := HOUSE_ORIGIN + Vector2(main_region.get_center().x, tex_size.y)
	var to_foot := HOUSE_ORIGIN - house_foot # sprite pixel -> position relative to the foot
	var house := add_prop("House", HOUSE_TEX, house_foot, Rect2(), main_region, 0.0)
	var wing_foot := HOUSE_ORIGIN + Vector2(HOUSE_WING_W * 0.5, HOUSE_WING_SORT_Y)
	var wing := add_prop("HouseWing", HOUSE_TEX, wing_foot, Rect2(), Rect2(0, 0, HOUSE_WING_W, tex_size.y), 0.0)
	wing.get_node("Sprite").offset.y = -HOUSE_WING_SORT_Y
	for r in HOUSE_SOLIDS:
		_add_shape(house, Rect2(to_foot + r.position, r.size))
	door = _add_interactable(house, "Cửa nhà: Vào nhà (chuột phải)", to_foot + HOUSE_DOOR, Vector2(18, 8))
	door.needs_interact = true
	home_spot = HOUSE_ORIGIN + HOUSE_DOOR + Vector2(0, 14) # on the porch, in front of the door
	doors["house"] = door
	return_spots["house"] = home_spot
	for w in HOUSE_WINDOWS:
		window_rects.append(Rect2(HOUSE_ORIGIN + w.position, w.size))
	var chimney := Sprite2D.new()
	chimney.texture = CHIMNEY_TEX
	chimney.centered = false
	chimney.offset = Vector2(-8, -24)
	chimney.position = to_foot + HOUSE_CHIMNEY
	house.add_child(chimney)
	chimney_top = HOUSE_ORIGIN + HOUSE_CHIMNEY + Vector2(0, -22)
	_block_rect(Rect2i(0, 0, 20, 18))
	_mark(Rect2i(1, 1, 18, 16), _no_till)

	# Shipping bin with a lid, just right of the house path.
	var bin_foot := Vector2((PATH_COL + 3) * TILE + 8, (ROAD_ROW - 1) * TILE + 8)
	var bin := add_prop("ShippingBin", BIN_TEX, bin_foot, Rect2(-13, -10, 26, 9), Rect2(0, 0, 32, 32))
	shipping_bin_sprite = bin.get_node("Sprite")
	shipping_bin_sprite.region_enabled = false
	shipping_bin_sprite.hframes = 2
	shipping_bin_sprite.offset = Vector2(-16, -32)
	shipping_bin = _add_interactable(bin, "Thùng bán hàng", Vector2(0, -8), Vector2(30, 18))
	_block_rect(Rect2i(PATH_COL + 2, ROAD_ROW - 3, 4, 3))
	_mark(Rect2i(PATH_COL + 2, ROAD_ROW - 2, 2, 2), _no_till)

	var road: int = river_bottom[bridge_col] + SHOP_ROAD_GAP
	var shop_foot := Vector2((bridge_col + 6) * TILE + 8, road * TILE)
	var shop_body := add_prop("SeedShop", SHOP_TEX, shop_foot, Rect2(-40, -60, 80, 56), Rect2(), 92.0)
	shop = _add_interactable(shop_body, "Cửa hàng hạt giống", Vector2(0, -2), Vector2(70, 10))
	_block_rect(Rect2i(bridge_col + 3, road - 8, 8, 9))
	_mark(Rect2i(bridge_col + 4, road - 8, 5, 8), _no_till)

	var crate_x := bridge_col + 4
	var crate_foot := Vector2(crate_x * TILE, river_top[crate_x] * TILE)
	add_prop("FishCrate", FISH_CRATE_TEX, crate_foot, Rect2(-12, -10, 24, 8))
	_block_rect(Rect2i(crate_x - 1, river_top[crate_x] - 2, 2, 2))
	_mark(Rect2i(crate_x - 1, river_top[crate_x] - 2, 2, 2), _no_till)

	# Lamp posts at both ends of the bridge.
	for cell in [Vector2i(bridge_col - 1, river_top[bridge_col] - 1), Vector2i(bridge_col + 2, river_bottom[bridge_col] + 1)]:
		var foot := Vector2(cell * TILE) + Vector2(8, 15)
		var lamp := add_prop("LampPost", LAMP_TEX, foot, Rect2(-3, -4, 6, 4), Rect2(0, 0, 16, 32), 10.0)
		var sprite: Sprite2D = lamp.get_node("Sprite")
		sprite.region_enabled = false
		sprite.hframes = 2
		sprite.offset = Vector2(-8, -32)
		lamps.append(sprite)
		_blocked[cell] = true
		_no_till[cell] = true


func _make_fence() -> void:
	var skip: Dictionary = {}
	for x in GATE_COLS:
		skip[Vector2i(x, GARDEN_RECT.end.y)] = true
	fence(GARDEN_RECT.grow(1), skip, "Fence")
	_block_rect(GARDEN_RECT.grow(2))


## Wooden fence along the border of `r`, leaving out the cells in `skip` (gates).
func fence(r: Rect2i, skip: Dictionary, body_name: String) -> void:
	var body := StaticBody2D.new()
	body.name = body_name
	_entities.add_child(body)
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var top := y == r.position.y
			var bottom := y == r.end.y - 1
			var left := x == r.position.x
			var right := x == r.end.x - 1
			var cell := Vector2i(x, y)
			if not (top or bottom or left or right) or skip.has(cell):
				continue
			var row := "top" if top else ("bottom" if bottom else "middle")
			var col := "left" if left else ("right" if right else "middle")
			var sprite := Sprite2D.new()
			sprite.texture = DecorCatalog.tex(DecorCatalog.FENCE[row + "_" + col])
			sprite.centered = false
			sprite.position = Vector2(cell * TILE) + Vector2(0, TILE)
			sprite.offset = Vector2(0, -TILE)
			_entities.add_child(sprite)
			var shape := CollisionShape2D.new()
			var rect := RectangleShape2D.new()
			rect.size = Vector2(TILE, 6)
			shape.shape = rect
			shape.position = Vector2(cell * TILE) + Vector2(8, 12)
			body.add_child(shape)
			_blocked[cell] = true
			_no_till[cell] = true


# --- decoration ---------------------------------------------------------------

func _scatter_trees() -> void:
	var cells: Array[Vector2i] = []
	for y in range(1, SIZE.y + 2):
		for x in range(-1, SIZE.x + 1):
			cells.append(Vector2i(x, y))
	_shuffle(cells)
	var placed := 0
	for trunk in cells:
		var edge := mini(mini(trunk.x, trunk.y), mini(SIZE.x - 1 - trunk.x, SIZE.y - 1 - trunk.y))
		var chance := 0.7 if edge <= 1 else (0.35 if edge <= 4 else 0.1)
		if rng.randf() > chance:
			continue
		var spec := DecorCatalog.pick_tree(rng)
		var tex := DecorCatalog.tex(spec[0])
		var w := ceili(tex.get_width() / float(TILE))
		var h := ceili(tex.get_height() / float(TILE))
		# The lower half of the sprite must be free; canopies may overlap each other.
		var base := Rect2i(trunk.x - w / 2, trunk.y - h / 2, w, h / 2 + 1)
		var canopy := Rect2i(trunk.x - w / 2, trunk.y - h + 1, w, h)
		if _rect_hits(base, _reserved) or _rect_hits(canopy, _blocked):
			continue
		var foot := Vector2(trunk * TILE) + Vector2(8 + rng.randi_range(-3, 3), 14)
		var trunk_w: float = spec[2]
		if edge > 4:
			# Trees inside the farm can be chopped; the forest edge stays as the border.
			resource_spawns.append({"kind": "tree" if h >= 4 else "small_tree", "tex": spec[0],
				"foot": foot, "trunk_w": trunk_w, "cells": [trunk], "footprint": _cells_of(base)})
		else:
			var tree := add_prop("Tree", tex, foot, Rect2(-trunk_w * 0.5, -10, trunk_w, 8), Rect2(),
				tex.get_width() * 0.62)
			(tree.get_node("Sprite") as Sprite2D).material = sway(1.4 if h >= 4 else 0.9)
		_mark(base, _reserved)
		placed += 1
		if rng.randf() < 0.25:
			_ground_decal(DecorCatalog.pick(DecorCatalog.MUSHROOMS, rng),
				foot + Vector2(rng.randi_range(-20, 20), rng.randi_range(2, 10)))


func _scatter_small_decor() -> void:
	for y in SIZE.y:
		for x in SIZE.x:
			var cell := Vector2i(x, y)
			if _blocked.has(cell) or _reserved.has(cell):
				continue
			meadow.append(cell)
			var pos := Vector2(cell * TILE) + Vector2(8 + rng.randi_range(-4, 4), 12 + rng.randi_range(-3, 3))
			var near_water := river.has(cell + Vector2i.DOWN) or river.has(cell + Vector2i.UP)
			var roll := rng.randf()
			if near_water and roll < 0.45:
				_ground_decal(DecorCatalog.pick(DecorCatalog.REEDS, rng), pos)
			elif roll < 0.07:
				_ground_decal(DecorCatalog.pick(DecorCatalog.GRASS_PATCHES, rng), pos + Vector2(0, 4))
			elif roll < 0.12:
				_ground_decal(DecorCatalog.pick(DecorCatalog.TUFTS, rng), pos)
			elif roll < 0.135:
				_flower_patch(cell)
			elif roll < 0.145:
				_solid_decor(DecorCatalog.pick(DecorCatalog.BUSHES, rng), cell, 12)
			elif roll < 0.185:
				_resource_decor("rock", DecorCatalog.pick(DecorCatalog.ROCKS, rng), cell)
			elif roll < 0.195:
				_resource_decor("stump", DecorCatalog.pick(DecorCatalog.LOGS, rng), cell)
			elif roll < 0.225:
				_resource_decor("twig", "", cell)


## Rocks and fallen branches over the uncleared part of the garden.
func _scatter_garden_debris() -> void:
	for cell: Vector2i in garden:
		if GARDEN_CLEARED.has_point(cell):
			continue
		var roll := rng.randf()
		if roll < GARDEN_ROCKS:
			_resource_decor("rock", DecorCatalog.pick(DecorCatalog.ROCKS, rng), cell)
		elif roll < GARDEN_ROCKS + GARDEN_TWIGS:
			_resource_decor("twig", "", cell)


func _flower_patch(center: Vector2i) -> void:
	var file := DecorCatalog.pick(DecorCatalog.FLOWERS, rng)
	for i in rng.randi_range(3, 6):
		var cell := center + Vector2i(rng.randi_range(-1, 1), rng.randi_range(-1, 1))
		if _blocked.has(cell) or _reserved.has(cell) or not _in_map(cell):
			continue
		_ground_decal(file, Vector2(cell * TILE) + Vector2(rng.randi_range(3, 13), rng.randi_range(10, 15)))


func _solid_decor(file: String, cell: Vector2i, width: float) -> void:
	if _reserved.has(cell):
		return
	var foot := Vector2(cell * TILE) + Vector2(8, 15)
	var prop := add_prop("Decor", DecorCatalog.tex(file), foot, Rect2(-width * 0.5, -8, width, 7))
	if file in DecorCatalog.BUSHES:
		(prop.get_node("Sprite") as Sprite2D).material = sway(0.6)
	_reserved[cell] = true


## Small rock or stump the player can break; spawned by the ResourceField.
func _resource_decor(kind: String, file: String, cell: Vector2i) -> void:
	if _reserved.has(cell):
		return
	resource_spawns.append({"kind": kind, "tex": file, "foot": Vector2(cell * TILE) + Vector2(8, 15),
		"cells": [cell], "footprint": [cell]})
	_reserved[cell] = true


## Flat sprite drawn under everything that y-sorts; bottom-center at `foot`.
func _ground_decal(file: String, foot: Vector2) -> void:
	var tex := DecorCatalog.tex(file)
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.position = foot.round()
	s.offset = Vector2(-tex.get_width() / 2, -tex.get_height())
	s.use_parent_material = true # snow in winter
	_decor.add_child(s)
	var cell := Vector2i(floori(foot.x / TILE), floori((foot.y - 1.0) / TILE))
	if not decals_at.has(cell):
		decals_at[cell] = []
	decals_at[cell].append(s)


## Cells taken again by a tree or rock (loading a save): no longer tillable.
func reserve(cells: Array) -> void:
	for cell: Vector2i in cells:
		_reserved[cell] = true
		tillable.erase(cell)


## Cells freed by a felled tree or broken rock become tillable grass again.
func release(cells: Array) -> void:
	for cell: Vector2i in cells:
		_reserved.erase(cell)
		if _in_map(cell) and not (_paths.has(cell) or river.has(cell) or _no_till.has(cell)):
			tillable[cell] = true


## Free grass: not path, water, building, fence, tree trunk or solid decor.
func _collect_tillable() -> void:
	for y in SIZE.y:
		for x in SIZE.x:
			var cell := Vector2i(x, y)
			if _paths.has(cell) or river.has(cell) or _no_till.has(cell) or _reserved.has(cell):
				continue
			tillable[cell] = true
			var chance := GARDEN_WEEDS if garden.has(cell) else MEADOW_WEEDS
			if _next_to(cell, _paths):
				chance = PATH_WEEDS
			if GARDEN_CLEARED.has_point(cell):
				chance = 0.0
			if rng.randf() < chance:
				weed_cells.append(cell)


# --- helpers -----------------------------------------------------------------

## Adds a y-sorted sprite whose bottom-center sits at `foot`, with a solid body.
## An empty region uses the whole texture. `shadow_width` < 0 sizes the drop shadow from
## the body; 0 means no shadow (sprites that already include one).
func add_prop(prop_name: String, tex: Texture2D, foot: Vector2, body: Rect2, region := Rect2(),
		shadow_width := -1.0) -> StaticBody2D:
	var prop := StaticBody2D.new()
	prop.name = prop_name
	prop.position = foot
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = tex
	if region.has_area():
		sprite.region_enabled = true
		sprite.region_rect = region
	else:
		region = Rect2(Vector2.ZERO, tex.get_size())
	sprite.centered = false
	sprite.offset = Vector2(-region.size.x * 0.5, -region.size.y)
	prop.add_child(sprite)
	_add_shape(prop, body)
	var sw := body.size.x * 1.5 if shadow_width < 0.0 else shadow_width
	if sw > 0.0:
		FxTextures.add_shadow(prop, sw)
	_entities.add_child(prop)
	return prop


func _add_shape(body: StaticBody2D, r: Rect2) -> void:
	if not r.has_area():
		return
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	shape.shape = rect
	shape.position = r.position + r.size * 0.5
	body.add_child(shape)


var _sway_cache: Dictionary = {}


func sway(amplitude: float) -> ShaderMaterial:
	if not _sway_cache.has(amplitude):
		var m := ShaderMaterial.new()
		m.shader = SWAY_SHADER
		m.set_shader_parameter("amplitude", amplitude)
		_sway_cache[amplitude] = m
	return _sway_cache[amplitude]


## Grass detail drawn over the flat grass tiles: soft lighter/darker patches from noise,
## darker blades and tiny wildflowers. Half resolution (2x2 screen pixels per texel).
func _make_ground_detail() -> void:
	var w := SIZE.x * TILE / 2
	var h := SIZE.y * TILE / 2
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var noise := FastNoiseLite.new()
	noise.seed = rng.randi()
	noise.frequency = 0.045
	var light := Color(0.78, 0.96, 0.5, 0.16)
	var shade := Color(0.04, 0.22, 0.12, 0.2)
	var blade := Color(0.12, 0.34, 0.14, 0.45)
	var blade_hi := Color(0.6, 0.85, 0.4, 0.5)
	var petals := [Color("fff8e8"), Color("ffe066"), Color("f5a3c7"), Color("a8d8ff"), Color("ffffff")]
	for y in h:
		for x in w:
			var cell := Vector2i(x * 2 / TILE, y * 2 / TILE)
			if _paths.has(cell) or river.has(cell):
				continue
			var n := noise.get_noise_2d(x, y)
			var r := rng.randf()
			if r < 0.0025:
				img.set_pixel(x, y, petals[rng.randi() % petals.size()])
			elif r < 0.03:
				img.set_pixel(x, y, blade if n < 0.2 else blade_hi)
			elif n > 0.28 and r < 0.75:
				img.set_pixel(x, y, light)
			elif n < -0.3 and r < 0.8:
				img.set_pixel(x, y, shade)
	var s := Sprite2D.new()
	s.name = "GrassDetail"
	s.texture = ImageTexture.create_from_image(img)
	s.centered = false
	s.scale = Vector2(2, 2)
	_decor.add_child(s)


func _add_interactable(parent: Node2D, prompt: String, offset: Vector2, size: Vector2) -> Interactable:
	var area := Interactable.new()
	area.prompt = prompt
	area.position = offset
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	area.add_child(shape)
	parent.add_child(area)
	return area


func _block_rect(r: Rect2i) -> void:
	_mark(r, _blocked)


func _mark(r: Rect2i, dict: Dictionary) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			dict[Vector2i(x, y)] = true


func _cells_of(r: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			out.append(Vector2i(x, y))
	return out


func _next_to(cell: Vector2i, dict: Dictionary) -> bool:
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if dict.has(cell + d):
			return true
	return false


func _rect_hits(r: Rect2i, dict: Dictionary) -> bool:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if dict.has(Vector2i(x, y)):
				return true
	return false


func _shuffle(arr: Array) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Variant = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp


func _in_map(cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, SIZE).has_point(cell)
