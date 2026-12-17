class_name Forage
extends Node
## Wild things to pick up: each morning a few of the season's forage items (ItemDB.FORAGE)
## turn up in each region: free meadow grass on the farm, the forest, and shore sand.
## The action button picks the one in front of the player. A new season clears what is
## left of the old one.

const FARM_DAILY := 2
const FOREST_DAILY := 4
const FARM_MAX := 6
const FOREST_MAX := 14
const SHORE_DAILY := 5
const SHORE_MAX := 14
const MOUNTAIN_DAILY := 3
const MOUNTAIN_MAX := 8

var items: Dictionary = {} # cell -> {"id": String, "node": Sprite2D, "region": String}
var _farm: Farm
var _forest_cells: Array[Vector2i] = []
## Sand at the ferry landing and round the islet: shells and clams wash up there all year.
var shore_cells: Array[Vector2i] = []
## Open grass round Lăng Ông (MountainArea): tea and mountain herbs.
var mountain_cells: Array[Vector2i] = []
var _rng := RandomNumberGenerator.new()
## Day the forage guide lit the farm: its forage glows until that day ends.
var highlight_day := -1
var _glow_t := 0.0


func setup(farm: Farm, forest_cells: Array[Vector2i]) -> void:
	_farm = farm
	_forest_cells = forest_cells
	_rng.seed = 6161
	grow(GameTime.season())


## The forage guide: makes today's forage on the farm glow. Returns how many there are.
func highlight_farm() -> int:
	highlight_day = GameTime.day
	return items.values().filter(func(f: Dictionary) -> bool: return f.region == "farm").size()


func _process(delta: float) -> void:
	var on := highlight_day == GameTime.day
	if not on and _glow_t == 0.0:
		return
	_glow_t = _glow_t + delta if on else 0.0
	var glow := 1.0 + 0.7 * (0.5 + 0.5 * sin(_glow_t * 5.0)) if on else 1.0
	for f: Dictionary in items.values():
		if f.region == "farm":
			(f.node as Sprite2D).modulate = Color(glow, glow, glow * 0.8)


func at(cell: Vector2i) -> String:
	return items[cell].id if items.has(cell) else ""


## Morning: clears last season's leftovers on a new season, then adds today's finds.
func on_new_day(season: String, new_season: bool) -> void:
	if new_season:
		for cell: Vector2i in items.keys():
			_take(cell)
	grow(season)


func grow(season: String) -> void:
	_scatter(_farm_cells(), FARM_DAILY, FARM_MAX, "farm", season)
	_scatter(_forest_cells.filter(func(c: Vector2i) -> bool: return _farm.resources.at(c) == null),
		FOREST_DAILY, FOREST_MAX, "forest", season)
	_scatter(shore_cells.duplicate(), SHORE_DAILY, SHORE_MAX, "shore", season)
	_scatter(mountain_cells.duplicate(), MOUNTAIN_DAILY, MOUNTAIN_MAX, "mountain", season)


## Picks up the forage on `cell`. Returns false when there is none.
func collect(cell: Vector2i) -> bool:
	if not items.has(cell):
		return false
	var id: String = items[cell].id
	if not GameState.can_fit(id):
		GameState.notify(GameState.bag_full_text())
		Sfx.play("error")
		return true
	var count := 2 if Progress.double_forage() else 1
	var q := ItemDB.forage_quality(_rng, Progress.level("foraging"), Progress.has("botanist"))
	if GameState.add_item(id, count, q) > 0:
		GameState.notify(GameState.bag_full_text())
	_farm.fx.fly_item(ItemDB.get_icon(id), _farm.cell_center(cell), _farm.player, "+%d %s" % [count,
		ItemDB.quality_name(id, q)])
	_take(cell)
	_farm.player.play_use_animation()
	Sfx.play("harvest")
	Progress.add_stat("forage", count)
	Progress.note_found(id, count)
	Progress.add_xp("foraging", 7)
	return true


func place(cell: Vector2i, id: String, region: String) -> void:
	var s := Sprite2D.new()
	s.texture = ItemDB.get_icon(id)
	s.position = _farm.cell_center(cell) + Vector2(0, 2)
	s.offset = Vector2(0, -6)
	_farm.entities.add_child(s)
	FxTextures.add_shadow(s, 9.0)
	items[cell] = {"id": id, "node": s, "region": region}


func save_state() -> Array:
	var out: Array = []
	for cell: Vector2i in items:
		out.append([cell, items[cell].id, items[cell].region])
	return out


func load_state(saved: Array) -> void:
	for cell: Vector2i in items.keys():
		_take(cell)
	for f: Array in saved:
		var region: Variant = f[2]
		if region is bool: # older saves: true = forest or shore, false = farm
			region = ("shore" if f[1] in ["vo_so", "con_hen"] else "forest") if region else "farm"
		place(f[0], f[1], region)


func _take(cell: Vector2i) -> void:
	items[cell].node.queue_free()
	items.erase(cell)


func _scatter(cells: Array, daily: int, cap: int, region: String, season: String) -> void:
	var pool := ItemDB.forage_pool(region, season)
	var have := 0
	for f: Dictionary in items.values():
		if f.region == region:
			have += 1
	for i in mini(daily, cap - have):
		if cells.is_empty():
			return
		var cell: Vector2i = cells.pop_at(_rng.randi() % cells.size())
		if not items.has(cell):
			place(cell, ItemDB.pick_weighted(_rng, pool), region)


## Free grass on the farm: tillable, not soil, weeds, rocks or trees.
func _farm_cells() -> Array:
	var out: Array = []
	for cell: Vector2i in _farm.map.tillable:
		if not (_farm.plots.has(cell) or _farm.weeds.has(cell) or _farm.resources.at(cell) != null
				or _farm.map.garden.has(cell)):
			out.append(cell)
	return out
