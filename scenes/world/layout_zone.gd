class_name LayoutZone
extends Zone
## An outdoor zone built from its layout pictures (assets/maps/<zone>_kind.png + _height.png,
## read by FarmLayout like the farm): grass and dirt paths, the painted ground art
## (assets/sprites/<zone>_terrain.png from tools/farm_terrain_art.gd), water of every kind
## (fishable away from the shore), solid rock / woods / faces, the map edge, and one exit per
## "exit_<zone>" marker. Arriving from a zone puts the player just inside that zone's exit.

signal travel_to(target: String)

const EXIT_PREFIX := "exit_"

var layout: FarmLayout
var size := Vector2i.ZERO
## Zone id -> world position just inside the exit that leads there.
var spots: Dictionary = {}
var exits: Dictionary = {} # zone id -> exit Rect2 (zone-local px)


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
	paint_ground(map, ground, size, paths)
	var art := "res://assets/sprites/%s_terrain.png" % zone_id
	if ResourceLoader.exists(art):
		add_ground_art(ground, load(art))
	add_water(map, water, _fishable(water, origin), not ResourceLoader.exists(art))
	_add_solids()
	_add_woods(map)
	add_edges(size)
	for id: String in layout.markers:
		if id.begins_with(EXIT_PREFIX):
			_add_exit_to(id.trim_prefix(EXIT_PREFIX), layout.marker(id))


## The layout cell of the spawn point (or the middle).
func spawn_cell() -> Vector2i:
	return Vector2i((entry_spot - position) / TILE)


## Where to stand on arriving from `from` (its exit), else the zone's spawn.
func spot_from(from: String) -> Vector2:
	return spots.get(from, entry_spot)


## Water with water on all four sides takes a cast (not the shallows at the shore).
func _fishable(water: Dictionary, origin: Vector2i) -> Dictionary:
	var out: Dictionary = {}
	for c: Vector2i in water:
		var open := true
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + d
			open = open and (water.has(n) or not layout.has(n - origin))
		if open:
			out[c] = true
	return out


func _add_solids() -> void:
	var body := StaticBody2D.new()
	body.name = "Rock"
	add_child(body)
	for y in size.y:
		for x in size.x:
			if layout.kind(Vector2i(x, y)) in [FarmLayout.ROCK, FarmLayout.FACE, FarmLayout.FOREST]:
				add_rect_shape(body, Rect2(Vector2(x, y) * TILE, Vector2(TILE, TILE)))


## Trees on the woods cells (solid already), so no wall stands where nothing shows: about
## every other cell, the same ones on every run.
func _add_woods(map: MapBuilder) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(zone_id)
	for y in size.y:
		for x in size.x:
			if layout.kind(Vector2i(x, y)) != FarmLayout.FOREST or (x + y) % 2 == 1 or rng.randf() > 0.8:
				continue
			var spec := DecorCatalog.pick_tree(rng)
			var tex := DecorCatalog.tex(spec[0])
			var foot := position + Vector2(x * TILE + 8 + rng.randi_range(-3, 3), y * TILE + 14)
			var tree := map.add_prop("Tree", tex, foot, Rect2(), Rect2(), tex.get_width() * 0.62)
			(tree.get_node("Sprite") as Sprite2D).material = map.sway(1.2)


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
