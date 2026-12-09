class_name DigSpots
extends Node
## Patches of turned earth where something old lies buried (HeritageDB): each morning they are
## topped up to HeritageDB.DIG_SPOTS in each place (free farm meadow, forest floor, shore
## sand). The hoe digs one up: an artifact (HeritageDB.DIG_ARTIFACT_CHANCE) or clay, stone,
## coal or ore.

const ENERGY := 4

var spots: Dictionary = {} # cell -> {"node": Sprite2D, "region": String}
var _farm: Farm
var _forage: Forage
var _forest_cells: Array[Vector2i] = []
var _rng := RandomNumberGenerator.new()


func setup(farm: Farm, forest_cells: Array[Vector2i]) -> void:
	_farm = farm
	_forage = farm.forage
	_forest_cells = forest_cells
	_rng.seed = 7171
	on_new_day()


func on_new_day() -> void:
	_scatter(_forage._farm_cells(), "farm")
	_scatter(_forest_cells.filter(func(c: Vector2i) -> bool: return _farm.resources.at(c) == null), "forest")
	_scatter(_forage.shore_cells.duplicate(), "shore")


func has_spot(cell: Vector2i) -> bool:
	return spots.has(cell)


## The hoe on `cell`. Returns false when there is no dig spot there.
func dig(cell: Vector2i) -> bool:
	if not spots.has(cell):
		return false
	if not GameState.use_energy(Progress.energy_cost("hoe", ENERGY)):
		return true
	_farm.player.play_tool("hoe")
	var found := ""
	if _rng.randf() < Progress.artifact_chance(HeritageDB.DIG_ARTIFACT_CHANCE):
		found = Progress.find_artifact("dig")
	var at := _farm.cell_center(cell)
	if found != "":
		_farm.fx.fly_item(ItemDB.get_icon(found), at, _farm.player, ItemDB.get_item_name(found))
		GameState.notify("Đào được %s! Mang tới đình góp cho Nhà truyền thống." % ItemDB.get_item_name(found))
		Sfx.play("new_day")
	else:
		var f: Array = HeritageDB.DIG_FILLER[_rng.randi() % HeritageDB.DIG_FILLER.size()]
		var n := _rng.randi_range(f[1], f[2])
		var left := GameState.add_item(f[0], n)
		if left < n:
			_farm.fx.fly_item(ItemDB.get_icon(f[0]), at, _farm.player, "+%d" % (n - left))
		if left > 0:
			GameState.notify("Túi đồ đã đầy!")
		Sfx.play("hoe")
	Progress.add_stat("dug")
	_take(cell)
	return true


func place(cell: Vector2i, region: String) -> void:
	var s := Sprite2D.new()
	var tex := AtlasTexture.new()
	tex.atlas = ItemDB.ICON_SHEET
	var i := HeritageDB.DIG_ICON
	tex.region = Rect2((i % 8) * 16, (i / 8) * 16, 16, 16)
	s.texture = tex
	s.position = _farm.cell_center(cell)
	_farm.get_node("Soil").add_sibling(s) # flat on the ground
	spots[cell] = {"node": s, "region": region}


func save_state() -> Array:
	var out: Array = []
	for cell: Vector2i in spots:
		out.append([cell, spots[cell].region])
	return out


func load_state(saved: Array) -> void:
	for cell: Vector2i in spots.keys():
		_take(cell)
	for d: Array in saved:
		place(d[0], d[1])


func _take(cell: Vector2i) -> void:
	spots[cell].node.queue_free()
	spots.erase(cell)


func _scatter(cells: Array, region: String) -> void:
	var have := spots.values().filter(func(d: Dictionary) -> bool: return d.region == region).size()
	for i in HeritageDB.DIG_SPOTS[region] - have:
		while not cells.is_empty():
			var cell: Vector2i = cells.pop_at(_rng.randi() % cells.size())
			if not spots.has(cell) and _forage.at(cell) == "" and not _farm.placeables.objects.has(cell):
				place(cell, region)
				break
