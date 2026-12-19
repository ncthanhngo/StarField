class_name LayoutZone
extends Zone
## An outdoor zone built from its layout pictures (assets/maps/<zone>_kind.png + _height.png,
## read by FarmLayout like the farm): grass and dirt paths, the painted ground art
## (assets/sprites/<zone>_terrain.png from tools/farm_terrain_art.gd), water of every kind
## (fishable away from the shore), plank bridges, solid rock / woods / faces, a thin wall
## along every plateau edge (stairs cut through), the map edge, and one exit per
## "exit_<zone>" marker. Arriving from a zone puts the player just inside that zone's exit.

signal travel_to(target: String)

const EXIT_PREFIX := "exit_"
const LEDGE := 4.0 # px thickness of the wall along a plateau edge (as on the farm)
const MINE_MOUTH_TEX: Texture2D = preload("res://assets/sprites/cave_mouth.png")
## Zones in the lush style: their woods are the round trees of tools/lush_tree_art.gd (the
## same list as LUSH_ZONES in tools/farm_terrain_art.gd, which paints their ground).
const LUSH_ZONES: Array[String] = ["thac"]
const LUSH_TREES_PATH := "res://assets/sprites/lush_trees.png"

var layout: FarmLayout
var size := Vector2i.ZERO
## Zone id -> world position just inside the exit that leads there.
var spots: Dictionary = {}
var exits: Dictionary = {} # zone id -> exit Rect2 (zone-local px)
## Streams and ponds that ice over in winter (Farm.is_frozen); the sea does not.
var freezes := false
## Cells painted WATER are fresh (SEA, REEF and POOL never are).
var fresh := true
## Rows of crops.png growing in the red-soil cells (plant_gardens).
var garden_rows: Array = [0, 1, 3, 4, 5, 6]
## The mouth of Mỏ Vĩnh Hy (a "cave" marker: the cell below it in the rock face), if the zone has one.
var mine_door: Interactable
var mine_spot := Vector2.ZERO # where the player comes back out of the mine


func _init(id: String) -> void:
	super(id)
	outdoor = true
	layout = FarmLayout.load_zone(id)
	size = layout.size
	bounds = Rect2(position, Vector2(size * TILE))
	entry_spot = _cell_pos(layout.marker("spawn")) if layout.markers.has("spawn") else bounds.get_center()


func build(map: MapBuilder, ground: TileMapLayer) -> void:
	var origin := Vector2i(position / TILE)
	var paths: Dictionary = {}
	var water: Dictionary = {}
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if layout.kind(c) in [FarmLayout.PATH, FarmLayout.STAIRS]:
				paths[origin + c] = true
			elif layout.is_wet(c):
				water[origin + c] = true
				if fresh and layout.kind(c) == FarmLayout.WATER:
					map.fresh_cells[origin + c] = true
				if freezes:
					map.creek_cells[origin + c] = true
			elif layout.kind(c) == FarmLayout.BRIDGE:
				map.bridge_cells[origin + c] = true
	paint_ground(map, ground, size, paths)
	var art := "res://assets/sprites/%s_terrain.png" % zone_id
	if ResourceLoader.exists(art):
		add_ground_art(ground, load(art))
	add_water(map, water, _fishable(water, origin), not ResourceLoader.exists(art))
	_add_bridges(map, origin)
	_add_solids()
	_add_woods(map)
	add_edges(size)
	plant_gardens(map, garden_rows)
	for id: String in layout.markers:
		if id.begins_with(EXIT_PREFIX):
			_add_exit_to(id.trim_prefix(EXIT_PREFIX), layout.marker(id))
	if layout.markers.has("cave"):
		_add_mine_mouth(map, layout.marker("cave"))


## The mine's mouth in the rock face just above `cell` (as the farm's cave mouths are drawn).
func _add_mine_mouth(map: MapBuilder, cell: Vector2i) -> void:
	var door_pos := position + Vector2(cell * TILE)
	var mouth := map.add_prop("MineMouth", MINE_MOUTH_TEX, door_pos, Rect2(), Rect2(), 0.0)
	mine_door = map._add_interactable(mouth, "Mỏ Vĩnh Hy: Vào khám phá", Vector2(0, -8), Vector2(16, 12))
	mine_door.needs_interact = true
	mine_spot = door_pos + Vector2(0, 12)
	map.glows.append([door_pos + Vector2(9, -36), 30.0])


## Plants growing in the red-soil cells (decor; the same every run): crop sprites from rows
## `rows` of crops.png, half grown or more, a few cells left bare.
func plant_gardens(map: MapBuilder, rows: Array) -> void:
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if layout.kind(c) != FarmLayout.RED_SOIL or (x * 7 + y * 3) % 5 == 0:
				continue
			var s := Sprite2D.new()
			s.texture = AtlasTexture.new()
			s.texture.atlas = Farm.CROPS_TEX
			s.texture.region = Rect2(TILE * (2 + (x + y) % 2), TILE * int(rows[(x / 6 + y) % rows.size()]), TILE, TILE)
			s.position = position + Vector2(c * TILE) + Vector2(8, 14)
			s.offset = Vector2(0, -6)
			map._entities.add_child(s)


## The layout cell of the spawn point (or the middle).
func spawn_cell() -> Vector2i:
	return Vector2i((entry_spot - position) / TILE)


## Where to stand on arriving from `from` (its exit), else the zone's spawn.
func spot_from(from: String) -> Vector2:
	return spots.get(from, entry_spot)


## Water with water on all four sides takes a cast (not the shallows at the shore); a bridge
## or pier counts as water, the river runs on under it.
func _fishable(water: Dictionary, origin: Vector2i) -> Dictionary:
	var out: Dictionary = {}
	for c: Vector2i in water:
		var open := true
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + d
			open = open and (water.has(n) or not layout.has(n - origin) or layout.kind(n - origin) == FarmLayout.BRIDGE)
		if open:
			out[c] = true
	return out


func _add_solids() -> void:
	var body := StaticBody2D.new()
	body.name = "Rock"
	add_child(body)
	for y in size.y:
		for x in size.x:
			var cell := Vector2i(x, y)
			if _blocks(cell):
				add_rect_shape(body, Rect2(Vector2(cell * TILE), Vector2(TILE, TILE)))
				continue
			for d: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
				var n := cell + d
				if layout.has(n) and not _blocks(n) and layout.is_ledge(cell, n):
					var r := Rect2((x + 1) * TILE - LEDGE * 0.5, y * TILE, LEDGE, TILE) if d == Vector2i.RIGHT \
						else Rect2(x * TILE, (y + 1) * TILE - LEDGE * 0.5, TILE, LEDGE)
					add_rect_shape(body, r)


func _blocks(cell: Vector2i) -> bool:
	return layout.kind(cell) in [FarmLayout.ROCK, FarmLayout.FACE, FarmLayout.FOREST]


## Planks on the bridge cells (the water under them is in the ground art), laid the long way.
func _add_bridges(map: MapBuilder, origin: Vector2i) -> void:
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if layout.kind(c) != FarmLayout.BRIDGE:
				continue
			var down := _bridge_run(c, Vector2i.DOWN)
			var across := _bridge_run(c, Vector2i.RIGHT)
			if down >= across:
				var col := 1 if layout.kind(c + Vector2i.LEFT) == FarmLayout.BRIDGE else 0
				map._bridge.set_cell(origin + c, MapBuilder.SRC_CAMPING, MapBuilder.T_BRIDGE[col])
			else:
				var row := 1 if layout.kind(c + Vector2i.UP) == FarmLayout.BRIDGE else 0
				map._bridge.set_cell(origin + c, MapBuilder.SRC_CAMPING, MapBuilder.T_BRIDGE[row],
					TileSetAtlasSource.TRANSFORM_TRANSPOSE)


func _bridge_run(cell: Vector2i, dir: Vector2i) -> int:
	var n := 1
	for s in [1, -1]:
		var c: Vector2i = cell + dir * s
		while layout.has(c) and layout.kind(c) == FarmLayout.BRIDGE:
			n += 1
			c += dir * s
	return n


## Trees on the woods cells (solid already), so no wall stands where nothing shows: about
## every other cell, the same ones on every run.
func _add_woods(map: MapBuilder) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(zone_id)
	for y in size.y:
		for x in size.x:
			if layout.kind(Vector2i(x, y)) != FarmLayout.FOREST or (x + y) % 2 == 1 or rng.randf() > 0.8:
				continue
			var tex := _lush_tree(rng) if zone_id in LUSH_ZONES and ResourceLoader.exists(LUSH_TREES_PATH) \
				else DecorCatalog.tex(DecorCatalog.pick_tree(rng)[0])
			var foot := position + Vector2(x * TILE + 8 + rng.randi_range(-3, 3), y * TILE + 14)
			var tree := map.add_prop("Tree", tex, foot, Rect2(), Rect2(), tex.get_width() * 0.62)
			(tree.get_node("Sprite") as Sprite2D).material = map.sway(1.2)


## One of the lush trees (48x64 frames side by side), broadleaf twice as often as pine.
func _lush_tree(rng: RandomNumberGenerator) -> Texture2D:
	var tex := AtlasTexture.new()
	tex.atlas = load(LUSH_TREES_PATH)
	tex.region = Rect2([0, 0, 1, 1, 2][rng.randi() % 5] * 48, 0, 48, 64)
	return tex


## An exit on the map edge nearest `cell`: walking onto it travels to `target`.
func _add_exit_to(target: String, cell: Vector2i) -> void:
	var r := Rect2(Vector2(cell * TILE), Vector2(TILE, TILE)).grow(2)
	exits[target] = r
	var door := Area2D.new()
	door.name = "Exit_" + target
	door.collision_layer = 0
	door.collision_mask = 2 # player
	add_rect_shape(door, r)
	door.body_entered.connect(func(_body: Node2D) -> void: travel_to.emit(target))
	add_child(door)
	spots[target] = _cell_pos(_inward(cell))


## Two cells in from the map edge the exit sits on.
func _inward(cell: Vector2i) -> Vector2i:
	if cell.y >= size.y - 1:
		return cell + Vector2i(0, -2)
	if cell.y <= 0:
		return cell + Vector2i(0, 2)
	if cell.x <= 0:
		return cell + Vector2i(2, 0)
	return cell + Vector2i(-2, 0)


func _cell_pos(cell: Vector2i) -> Vector2:
	return position + Vector2(cell * TILE) + Vector2(TILE * 0.5, TILE * 0.5)
