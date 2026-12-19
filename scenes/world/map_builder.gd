class_name MapBuilder
extends RefCounted
## Builds the farm map in code from its layout pictures (FarmLayout, assets/maps/): the ground
## (FarmTerrain: water, paths, cliffs, bridges, solid parts), the farmhouse in the middle,
## the shipping bin and lamp posts (more buildings in farm_structures.gd and
## farm_landmarks.gd), woods and scattered decoration. As on a farm nobody has worked for
## years, the open grass is covered in choppable trees, rocks, branches, stumps and weeds
## (listed in `resource_spawns` for the farm's ResourceField); only a small plot by the house
## (the CLEARED cells, `garden_cleared`) starts clean. There is no fence: every free grass
## cell can be tilled, wherever the player wants a field (`tillable`).
## Also adds the presentation details that belong to the layout: drop shadows, wind sway,
## a grass-detail overlay, the chimney, lamp posts and window positions for night lighting.
## Decoration is seeded, so the same seed always produces the same map.

const TILE := 16
const SIZE := WorldDB.MAP_SIZE

const TERRAIN: Texture2D = preload("res://assets/limezu/terrain.png")
const CAMPING: Texture2D = preload("res://assets/limezu/camping.png")
const HOUSE_TEX: Texture2D = preload("res://assets/sprites/farmhouse.png")
const HOUSE_TILE_TEX: Texture2D = preload("res://assets/sprites/farmhouse_tile.png") # after the third upgrade
const WATER_TEX: Texture2D = preload("res://assets/limezu/water.png")
const WATER_CORNERS_TEX: Texture2D = preload("res://assets/limezu/water_corners.png")
const WATER_SHIMMER: Shader = preload("res://scenes/fx/water_shimmer.gdshader")
const BIN_TEX: Texture2D = preload("res://assets/sprites/shipping_bin.png")
const LAMP_TEX: Texture2D = preload("res://assets/sprites/lamp_post.png")
const SWAY_SHADER: Shader = preload("res://scenes/fx/sway.gdshader")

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

## Every free grass cell starts under weeds (clear it before tilling), but for the cleared
## patch and the house yard; along the paths a few cells are trodden bare.
const MEADOW_WEEDS := 1.0
const PATH_WEEDS := 0.85
const WOOD_TREES := 0.6 # share of woods cells with a tree trunk
const MEADOW_TREES := 0.18 # ... of open grass, choppable
## Shares of open grass cells with a small rock, a fallen branch, a log stump to clear.
const MEADOW_ROCKS := 0.14
const MEADOW_TWIGS := 0.10
const MEADOW_LOGS := 0.03
## Farmhouse sprite (tools/farmhouse_art.gd, 104x104) standing on its bottom centre (the
## foot), 8 px below the bottom of its door (the "house" marker). Rects in px from the foot.
const HOUSE_DOOR_TO_FOOT := 8.0
const HOUSE_BODY := Rect2(-38, -42, 76, 30) # the step in front of the door stays walkable
const HOUSE_DOOR_OPENING := Rect2(-7, -36, 14, 24)
const HOUSE_WINDOWS: Array[Rect2] = [Rect2(-28, -42, 10, 9), Rect2(18, -42, 10, 9), Rect2(-4, -72, 9, 9)]
const HOUSE_CHIMNEY_TOP := Vector2(23, -98)

var rng := RandomNumberGenerator.new()
var layout: FarmLayout

## Outputs used by the farm.
var tillable: Dictionary = {} # free grass cells that the hoe can turn into soil
var garden: Dictionary = {} # the plot by the house that starts cleared (CLEARED cells)
var garden_cleared := Rect2i() # by the house: already cleared at the start
var house_yard := Rect2i() # in front of the house door: no debris, bushes or trees at the start
var weed_cells: Array[Vector2i] = [] # where weeds grow at the start
var decals_at: Dictionary = {} # cell -> Array[Sprite2D] ground decor, hidden when tilled
var river: Dictionary = {} # cell -> true: every water cell, bridges included
var fishable: Dictionary = {} # open-water cells
var river_top: Dictionary = {} # column -> first water row (9999: none)
var river_bottom: Dictionary = {} # column -> last water row (-9999: none)
var sand: Dictionary = {} # beach cells
var home_spot := Vector2.ZERO # in front of the door, where the player comes out of the house
var house_door_rect := Rect2() # world rect of the door, shown open for a moment on the way in
var door: Interactable
## zone id -> Interactable door / walk-in exit Area2D, and where the player reappears outside.
var doors: Dictionary = {}
var exits: Dictionary = {}
var return_spots: Dictionary = {}
var coop_hatch: Interactable
var coop_hatch_spot := Vector2.ZERO
var pasture := Rect2() # world rect the chickens roam outside
## The big barn's lot (cells) and the barn itself, hidden until the carpenter has built it
## (BarnHerd shows it); the sign on the lot says what it is for meanwhile.
var barn_lot := Rect2i()
var house: StaticBody2D # the farmhouse (its sprite changes with the last upgrade)
var barn: StaticBody2D
var barn_sign: StaticBody2D
var resource_spawns: Array[Dictionary] = [] # trees, rocks, boulders for the ResourceField
var hints: Array = [] # [world pos, text] shown when the player is near
var glows: Array = [] # [world pos, radius] lanterns that light up at night
var shipping_bin: Interactable
var greenhouse: StaticBody2D # its sprite shows the ruin until it is repaired (Farm.refresh_greenhouse)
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
var islands: Dictionary = {} # land cells of islands off the coast (fishing spots)
var creek_cells: Dictionary = {} # stream and pond water (freezes in winter)
var fresh_cells: Dictionary = {} # river water, down to the sea's edge (Fishing.water_place)
static var _water_material: ShaderMaterial
var path_cells: Dictionary = {}
var landmarks: Dictionary = {} # scenery id -> Interactable (the boat at the dock)

var _ground: TileMapLayer
var _water: TileMapLayer
var _bridge: TileMapLayer
var _entities: Node2D
var _decor: Node2D
var _paths: Dictionary = {}
var _blocked: Dictionary = {} # cells where nothing may be scattered
var _reserved: Dictionary = {} # cells taken by tree trunks / props
var _no_till: Dictionary = {} # building footprints, fence, lamps, banks, woods


func build(ground: TileMapLayer, water: TileMapLayer, bridge: TileMapLayer,
		entities: Node2D, decor: Node2D, seed_value: int = 20261205) -> void:
	rng.seed = seed_value
	_ground = ground
	_water = water
	_bridge = bridge
	_entities = entities
	_decor = decor
	layout = FarmLayout.load_farm()
	assert(layout.size == SIZE, "farm layout is %s, the map is %s" % [layout.size, SIZE])
	var ts := build_tileset()
	for layer in [ground, water, bridge]:
		layer.tile_set = ts
	var terrain := FarmTerrain.new(self, layout)
	terrain.read()
	terrain.paint()
	_make_ground_detail()
	_make_buildings()
	var structures := FarmStructures.new(self)
	structures.build()
	FarmLandmarks.new(self).build()
	for spot: Vector2 in return_spots.values(): # no tree or rock in front of a door or exit
		_mark(Rect2i(Vector2i(spot / TILE) - Vector2i.ONE, Vector2i(3, 3)), _reserved)
	_scatter_trees()
	_scatter_small_decor()
	_collect_tillable()


## The layout marker `id` (its first cell), or (-1, -1).
func marker(id: String) -> Vector2i:
	return layout.marker(id)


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


# --- layout helpers ---------------------------------------------------------------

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


## The tile for `cell` in an autotiled region (zones lay their paths with it).
func _terrain_tile(cell: Vector2i, region: Dictionary, edges: Vector2i, corners: Vector2i) -> Vector2i:
	var t := _autotile(cell, region)
	return (corners if t[0] else edges) + t[1]


# --- buildings & fence ----------------------------------------------------------

func _make_buildings() -> void:
	# Farmhouse in the middle of the farm; the sprite has its own drop shadow and chimney.
	var d := marker("house")
	var door_pos := Vector2(d * TILE)
	var house_foot := door_pos + Vector2(0, HOUSE_DOOR_TO_FOOT)
	house = add_prop("House", HOUSE_TEX, house_foot, HOUSE_BODY, Rect2(), 0.0)
	door = _add_interactable(house, "Cửa nhà: Vào nhà (chuột phải)", Vector2(0, -12), Vector2(18, 8))
	door.needs_interact = true
	_sort_from(house, -HOUSE_BODY.end.y) # someone on the step stands in front of the wall
	home_spot = door_pos + Vector2(0, 14) # on the step, in front of the door
	doors["house"] = door
	return_spots["house"] = home_spot
	house_door_rect = Rect2(house_foot + HOUSE_DOOR_OPENING.position, HOUSE_DOOR_OPENING.size)
	for w in HOUSE_WINDOWS:
		window_rects.append(Rect2(house_foot + w.position, w.size))
	chimney_top = house_foot + HOUSE_CHIMNEY_TOP
	_block_rect(Rect2i(d.x - 4, d.y - 7, 8, 7))
	house_yard = Rect2i(d.x - 4, d.y, 9, 3)
	_mark(Rect2i(d.x - 3, d.y - 6, 6, 6), _no_till)

	# Shipping bin with a lid, beside the house path.
	var bc := marker("bin")
	var bin_foot := Vector2(bc * TILE) + Vector2(8, 8)
	var bin := add_prop("ShippingBin", BIN_TEX, bin_foot, Rect2(-13, -10, 26, 9), Rect2(0, 0, 32, 32))
	shipping_bin_sprite = bin.get_node("Sprite")
	shipping_bin_sprite.region_enabled = false
	shipping_bin_sprite.hframes = 2
	shipping_bin_sprite.offset = Vector2(-16, -32)
	shipping_bin = _add_interactable(bin, "Thùng bán hàng", Vector2(0, -8), Vector2(30, 18))
	_block_rect(Rect2i(bc.x - 1, bc.y - 2, 4, 3))
	_mark(Rect2i(bc.x - 1, bc.y - 1, 2, 2), _no_till)

	for cell: Vector2i in layout.markers.get("lamp", []):
		var foot := Vector2(cell * TILE) + Vector2(8, 15)
		var lamp := add_prop("LampPost", LAMP_TEX, foot, Rect2(-3, -4, 6, 4), Rect2(0, 0, 16, 32), 10.0)
		var sprite: Sprite2D = lamp.get_node("Sprite")
		sprite.region_enabled = false
		sprite.hframes = 2
		sprite.offset = Vector2(-8, -32)
		lamps.append(sprite)
		_blocked[cell] = true
		_no_till[cell] = true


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

## Dense woods on the woods cells (the border, the hills; they stay), a few choppable trees
## out in the open.
func _scatter_trees() -> void:
	var cells: Array[Vector2i] = []
	for y in range(0, SIZE.y + 2):
		for x in range(-1, SIZE.x + 1):
			cells.append(Vector2i(x, y))
	_shuffle(cells)
	for trunk in cells:
		var woods := layout.kind(trunk) == FarmLayout.FOREST
		if rng.randf() > (WOOD_TREES if woods else MEADOW_TREES):
			continue
		if not woods and (layout.kind(trunk) not in [FarmLayout.GRASS, FarmLayout.RED_SOIL] or not _in_map(trunk)):
			continue
		var spec := DecorCatalog.pick_tree(rng)
		var tex := DecorCatalog.tex(spec[0])
		var w := ceili(tex.get_width() / float(TILE))
		var h := ceili(tex.get_height() / float(TILE))
		# The lower half of the sprite must be free; out in the open, the canopy too.
		var base := Rect2i(trunk.x - w / 2, trunk.y - h / 2, w, h / 2 + 1)
		var canopy := Rect2i(trunk.x - w / 2, trunk.y - h + 1, w, h)
		if _rect_hits(base, _reserved) or (not woods and _rect_hits(canopy, _blocked)) or base.intersects(garden_cleared) \
				or base.intersects(house_yard):
			continue
		var foot := Vector2(trunk * TILE) + Vector2(8 + rng.randi_range(-3, 3), 14)
		var trunk_w: float = spec[2]
		if not woods:
			resource_spawns.append({"kind": "tree" if h >= 4 else "small_tree", "tex": spec[0],
				"foot": foot, "trunk_w": trunk_w, "cells": [trunk], "footprint": _cells_of(base)})
			_mark(base, _reserved)
		else:
			var tree := add_prop("Tree", tex, foot, Rect2(-trunk_w * 0.5, -10, trunk_w, 8), Rect2(),
				tex.get_width() * 0.62)
			(tree.get_node("Sprite") as Sprite2D).material = sway(1.4 if h >= 4 else 0.9)
			_reserved[trunk] = true
		if rng.randf() < 0.2:
			_ground_decal(DecorCatalog.pick(DecorCatalog.MUSHROOMS, rng),
				foot + Vector2(rng.randi_range(-20, 20), rng.randi_range(2, 10)))


func _scatter_small_decor() -> void:
	for y in SIZE.y:
		for x in SIZE.x:
			var cell := Vector2i(x, y)
			if _blocked.has(cell) or _reserved.has(cell) or layout.kind(cell) not in [FarmLayout.GRASS, FarmLayout.RED_SOIL]:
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
			elif garden.has(cell) or house_yard.has_point(cell):
				continue
			elif roll < 0.145:
				_solid_decor(DecorCatalog.pick(DecorCatalog.BUSHES, rng), cell, 12)
			elif roll < 0.145 + MEADOW_ROCKS:
				_resource_decor("rock", DecorCatalog.pick(DecorCatalog.ROCKS, rng), cell)
			elif roll < 0.145 + MEADOW_ROCKS + MEADOW_LOGS:
				_resource_decor("stump", DecorCatalog.pick(DecorCatalog.LOGS, rng), cell)
			elif roll < 0.145 + MEADOW_ROCKS + MEADOW_LOGS + MEADOW_TWIGS:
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
		if _farmland(cell) and not _no_till.has(cell):
			tillable[cell] = true


## Grass or garden soil on the map (not sand, path, water, rock or woods).
func _farmland(cell: Vector2i) -> bool:
	return _in_map(cell) and layout.kind(cell) in [FarmLayout.GRASS, FarmLayout.FIELD, FarmLayout.CLEARED, FarmLayout.RED_SOIL]


## Free grass: not path, water, building, fence, tree trunk or solid decor.
func _collect_tillable() -> void:
	for y in SIZE.y:
		for x in SIZE.x:
			var cell := Vector2i(x, y)
			if not _farmland(cell) or _no_till.has(cell) or _reserved.has(cell):
				continue
			tillable[cell] = true
			var chance := MEADOW_WEEDS
			if _next_to(cell, _paths):
				chance = PATH_WEEDS
			if garden_cleared.has_point(cell) or house_yard.has_point(cell):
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


## Moves where `prop` is sorted against walkers up by `lift` px (to the bottom of its solid body)
## while everything it holds stays where it was on screen. Without it, a walker between the
## body and the sprite's foot (a door step) counts as behind the building and is drawn under it.
func _sort_from(prop: Node2D, lift: float) -> void:
	prop.position.y -= lift
	for c: Node in prop.get_children():
		(c as Node2D).position.y += lift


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


## Moving waves and foam on painted water (the farm's ground art, the islands').
static func water_material() -> ShaderMaterial:
	if _water_material == null:
		_water_material = ShaderMaterial.new()
		_water_material.shader = WATER_SHIMMER
	return _water_material


func sway(amplitude: float) -> ShaderMaterial:
	if not _sway_cache.has(amplitude):
		var m := ShaderMaterial.new()
		m.shader = SWAY_SHADER
		m.set_shader_parameter("amplitude", amplitude)
		_sway_cache[amplitude] = m
	return _sway_cache[amplitude]


## Grass detail drawn over the flat grass tiles: soft lighter/darker patches from noise,
## darker blades and tiny wildflowers. Half resolution (2x2 screen pixels per texel). Its own
## random stream, so repainting the ground art does not move the farm's trees and rocks.
func _make_ground_detail() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = rng.randi()
	var w := SIZE.x * TILE / 2
	var h := SIZE.y * TILE / 2
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var noise := FastNoiseLite.new()
	noise.seed = rnd.randi()
	noise.frequency = 0.045
	var light := Color(0.78, 0.96, 0.5, 0.16)
	var shade := Color(0.04, 0.22, 0.12, 0.2)
	var blade := Color(0.12, 0.34, 0.14, 0.45)
	var blade_hi := Color(0.6, 0.85, 0.4, 0.5)
	var petals := [Color("fff8e8"), Color("ffe066"), Color("f5a3c7"), Color("a8d8ff"), Color("ffffff")]
	var ground_art := FarmTerrain.TERRAIN_ART.get_image() # only on grass, not on water, sand or rock
	for y in h:
		for x in w:
			var cell := Vector2i(x * 2 / TILE, y * 2 / TILE)
			if _paths.has(cell) or river.has(cell) or ground_art.get_pixel(x * 2, y * 2).a > 0.0:
				continue
			var n := noise.get_noise_2d(x, y)
			var r := rnd.randf()
			if r < 0.0025:
				img.set_pixel(x, y, petals[rnd.randi() % petals.size()])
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
