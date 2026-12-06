class_name Zone
extends Node2D
## A place the player travels to, built off to the side of the farm map (see
## WorldDB.ZONE_ORIGINS): a room (house, greenhouse, coop, cave) or an outdoor area (forest).
## The farm teleports the player to `entry_spot` and fits the camera to `bounds`;
## walking into the exit emits `exit_reached`.
## Rooms are blocked on an 8 px grid: everything that is not listed floor is solid.

signal exit_reached

const TILE := 16
const GRID := 8

var zone_id := ""
var bounds := Rect2()
var entry_spot := Vector2.ZERO
## Outdoor zones clamp the camera to their bounds and keep the outdoor ambience.
var outdoor := false
## Dark zones (the cave) dim the light and keep their lanterns lit.
var dark := false
## The dark margin around a room; shown only while the player is in it (Farm._set_zone),
## since it reaches past the room and would cover the farm next door.
var backdrop: ColorRect


func _init(id: String) -> void:
	zone_id = id
	name = id.capitalize().replace(" ", "")
	position = WorldDB.ZONE_ORIGINS[id]


func contains(world_pos: Vector2) -> bool:
	return bounds.grow(64).has_point(world_pos)


## World cell of a room-image cell.
func cell(room_cell: Vector2i) -> Vector2i:
	return Vector2i(position / TILE) + room_cell


## Builds a room from image layers (all the same size, drawn in order): a dark backdrop,
## the layers, walls around `floor_rects` minus `solids`, and an exit trigger.
## Rects are in room-image pixels.
func build_room(layers: Array, floor_rects: Array, solids: Array, exit_rect: Rect2) -> void:
	var size: Vector2 = (layers[0] as Texture2D).get_size()
	bounds = Rect2(position, size)
	var back := ColorRect.new()
	back.color = Color("1b1420")
	back.position = Vector2(-400, -260)
	back.size = size + Vector2(800, 520)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.visible = false
	add_child(back)
	backdrop = back
	for tex: Texture2D in layers:
		var s := Sprite2D.new()
		s.texture = tex
		s.centered = false
		add_child(s)
	_build_walls(Vector2i(size), floor_rects, solids)
	add_exit(exit_rect)


## Outdoor areas: grass over `size` cells from this zone's origin, with autotiled dirt
## paths on the cells in `paths` (world cells).
func paint_ground(map: MapBuilder, ground: TileMapLayer, size: Vector2i, paths: Dictionary) -> void:
	var origin := Vector2i(position / TILE)
	for y in size.y:
		for x in size.x:
			var c := origin + Vector2i(x, y)
			if paths.has(c):
				ground.set_cell(c, MapBuilder.SRC_TERRAIN, map._terrain_tile(c, paths, MapBuilder.PATH_EDGES,
					MapBuilder.PATH_CORNERS))
			else:
				ground.set_cell(c, MapBuilder.SRC_TERRAIN, MapBuilder.T_GRASS)


## A painted picture over this zone's grass (sand, painted water, ...), under the water tiles.
func add_ground_art(ground: TileMapLayer, tex: Texture2D) -> void:
	var art := Sprite2D.new()
	art.texture = tex
	art.centered = false
	art.position = position
	art.material = MapBuilder.water_material()
	ground.add_child(art)


## Outdoor areas: water on the world cells in `water`, autotiled into the map's water
## layer, solid, and joined to map.river (water FX). Cells in `fishable` take a cast.
## Without `tiles` the water is already painted in the zone's ground art (the islands).
func add_water(map: MapBuilder, water: Dictionary, fishable: Dictionary, tiles := true) -> void:
	var body := StaticBody2D.new()
	body.name = "Water"
	add_child(body)
	var origin := Vector2i(position / TILE)
	for c: Vector2i in water:
		map.river[c] = true
		if tiles:
			var t := map._autotile(c, water)
			map._water.set_cell(c, MapBuilder.SRC_WATER_CORNERS if t[0] else MapBuilder.SRC_WATER, t[1])
		add_rect_shape(body, Rect2(Vector2((c - origin) * TILE), Vector2(TILE, TILE)))
		if fishable.has(c):
			map.fishable[c] = true


## Outdoor areas: invisible walls around `size` cells.
func add_edges(size: Vector2i) -> void:
	var body := StaticBody2D.new()
	body.name = "Edges"
	add_child(body)
	var px := Vector2(size * TILE)
	for r in [Rect2(-16, -16, px.x + 32, 16), Rect2(-16, px.y, px.x + 32, 16),
			Rect2(-16, 0, 16, px.y), Rect2(px.x, 0, 16, px.y)]:
		add_rect_shape(body, r)


func add_exit(r: Rect2) -> void:
	var door := Area2D.new()
	door.name = "Exit"
	door.collision_layer = 0
	door.collision_mask = 2 # player
	add_rect_shape(door, r)
	door.body_entered.connect(func(_body: Node2D) -> void: exit_reached.emit())
	add_child(door)


## Interactable whose area covers room rect `r`.
func add_interactable(prompt: String, r: Rect2) -> Interactable:
	var area := Interactable.new()
	area.prompt = prompt
	add_rect_shape(area, r)
	add_child(area)
	return area


func add_rect_shape(parent: Node, r: Rect2) -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	shape.shape = rect
	shape.position = r.position + r.size * 0.5
	parent.add_child(shape)


func _build_walls(size: Vector2i, floor_rects: Array, solids: Array) -> void:
	var body := StaticBody2D.new()
	body.name = "Walls"
	add_child(body)
	var grid := size / GRID + Vector2i(2, 4)
	for gy in range(-1, grid.y):
		var run_start := -999
		for gx in range(-1, grid.x + 1):
			var solid := gx < grid.x and _solid(Vector2i(gx, gy) * GRID, floor_rects, solids)
			if solid and run_start == -999:
				run_start = gx
			elif not solid and run_start != -999:
				add_rect_shape(body, Rect2(run_start * GRID, gy * GRID, (gx - run_start) * GRID, GRID))
				run_start = -999


func _solid(p: Vector2i, floor_rects: Array, solids: Array) -> bool:
	var c := Rect2i(p, Vector2i(GRID, GRID))
	var on_floor := false
	for r: Rect2i in floor_rects:
		if r.encloses(c):
			on_floor = true
			break
	if not on_floor:
		return true
	for r: Rect2i in solids:
		if r.intersects(c):
			return true
	return false
