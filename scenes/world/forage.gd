class_name Forage
extends Node
## Wild things to pick up: each morning a few of the season's forage items (ItemDB.FORAGE)
## turn up on free meadow grass on the farm and in the forest. The action button picks
## the one in front of the player. A new season clears what is left of the old one.

const FARM_DAILY := 2
const FOREST_DAILY := 4
const FARM_MAX := 6
const FOREST_MAX := 14
const SHORE_DAILY := 5
const SHORE_MAX := 14
const SHORE_POOL := ["vo_so", "vo_so", "con_hen"]

var items: Dictionary = {} # cell -> {"id": String, "node": Sprite2D, "forest": bool}
var _farm: Farm
var _forest_cells: Array[Vector2i] = []
## Sand at the ferry landing and round the islet: shells and clams wash up there all year.
var shore_cells: Array[Vector2i] = []
var _rng := RandomNumberGenerator.new()


func setup(farm: Farm, forest_cells: Array[Vector2i]) -> void:
	_farm = farm
	_forest_cells = forest_cells
	_rng.seed = 6161
	grow(GameTime.season())


func at(cell: Vector2i) -> String:
	return items[cell].id if items.has(cell) else ""


## Morning: clears last season's leftovers on a new season, then adds today's finds.
func on_new_day(season: String, new_season: bool) -> void:
	if new_season:
		for cell: Vector2i in items.keys():
			_take(cell)
	grow(season)


func grow(season: String) -> void:
	var pool: Array = ItemDB.FORAGE[season]
	_scatter(_farm_cells(), FARM_DAILY, FARM_MAX, pool, false)
	_scatter(_forest_cells.filter(func(c: Vector2i) -> bool: return _farm.resources.at(c) == null),
		FOREST_DAILY, FOREST_MAX, pool, true)
	_scatter(shore_cells.duplicate(), SHORE_DAILY, SHORE_MAX, SHORE_POOL, true)


## Picks up the forage on `cell`. Returns false when there is none.
func collect(cell: Vector2i) -> bool:
	if not items.has(cell):
		return false
	var id: String = items[cell].id
	if not GameState.can_fit(id):
		GameState.notify("Túi đồ đã đầy!")
		Sfx.play("error")
		return true
	var count := 2 if Progress.double_forage() else 1
	GameState.add_item(id, count)
	_farm.fx.fly_item(ItemDB.get_icon(id), _farm.cell_center(cell), _farm.player, "+%d %s" % [count,
		ItemDB.get_item_name(id)])
	_take(cell)
	_farm.player.play_use_animation()
	Sfx.play("harvest")
	Progress.add_stat("forage", count)
	Progress.add_xp("foraging", 7)
	return true


func place(cell: Vector2i, id: String, forest: bool) -> void:
	var s := Sprite2D.new()
	s.texture = ItemDB.get_icon(id)
	s.position = _farm.cell_center(cell) + Vector2(0, 2)
	s.offset = Vector2(0, -6)
	_farm.entities.add_child(s)
	FxTextures.add_shadow(s, 9.0)
	items[cell] = {"id": id, "node": s, "forest": forest}


func save_state() -> Array:
	var out: Array = []
	for cell: Vector2i in items:
		out.append([cell, items[cell].id, items[cell].forest])
	return out


func load_state(saved: Array) -> void:
	for cell: Vector2i in items.keys():
		_take(cell)
	for f: Array in saved:
		place(f[0], f[1], f[2])


func _take(cell: Vector2i) -> void:
	items[cell].node.queue_free()
	items.erase(cell)


func _scatter(cells: Array, daily: int, cap: int, pool: Array, forest: bool) -> void:
	var have := 0
	for f: Dictionary in items.values():
		if f.forest == forest and (f.id in SHORE_POOL) == (pool == SHORE_POOL):
			have += 1
	for i in mini(daily, cap - have):
		if cells.is_empty():
			return
		var cell: Vector2i = cells.pop_at(_rng.randi() % cells.size())
		if not items.has(cell):
			place(cell, pool[_rng.randi() % pool.size()], forest)


## Free grass on the farm: tillable, not soil, weeds, rocks or trees.
func _farm_cells() -> Array:
	var out: Array = []
	for cell: Vector2i in _farm.map.tillable:
		if not (_farm.plots.has(cell) or _farm.weeds.has(cell) or _farm.resources.at(cell) != null
				or _farm.map.garden.has(cell)):
			out.append(cell)
	return out
