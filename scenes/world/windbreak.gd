class_name Windbreak
extends Node
## Công trình 1, the casuarina windbreak (ProjectDB "phi_lao") on the farm's beach. A signpost
## at the top of the sand tells what is still needed and takes the seedlings and the gold
## (Progress.finish_project); then the village plants the row (ProjectDB.PHI_LAO_SCENE), young
## phi lao stand along the top of the beach and the sand cells just below them
## (ProjectDB.NEW_FIELD) become farmland. Until then gió cát blows on its days
## (Progress.sand_wind_today): the crops in the open fields do not grow that night (Farm.advance_day).

const SIGN_TEX: Texture2D = preload("res://assets/sprites/signpost.png")
const TREE_TEX: Texture2D = preload("res://assets/sprites/phi_lao.png")
const ID := "phi_lao"

var row: Array[Vector2i] = [] # top-of-beach cells, west to east: where the trees stand
var field: Array[Vector2i] = [] # sand cells below the row that become farmland
var sign_cell := Vector2i(-1, -1)
var sign_post: Interactable
var _trees: Array[Sprite2D] = []
var _farm: Farm


func setup(farm: Farm) -> void:
	_farm = farm
	var map := farm.map
	for cell: Vector2i in map.sand:
		var up := cell + Vector2i.UP
		if _open_sand(cell) and not map.sand.has(up) and not map.river.has(up):
			row.append(cell)
	row.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x if a.x != b.x else a.y < b.y)
	if row.is_empty():
		return
	for k in [1, 2]:
		for cell in row:
			var c: Vector2i = cell + Vector2i(0, k)
			if field.size() < ProjectDB.NEW_FIELD and _open_sand(c):
				field.append(c)
	sign_cell = row[row.size() / 2]
	var prop := map.add_prop("WindbreakSign", SIGN_TEX, farm.cell_center(sign_cell) + Vector2(0, 7), Rect2(-3, -4, 6, 4), Rect2(), 8.0)
	sign_post = map._add_interactable(prop, "Biển: hàng phi lao chắn cát", Vector2(0, 2), Vector2(18, 14))
	sign_post.needs_interact = true
	sign_post.interacted.connect(ask)
	for i in row.size():
		var cell := row[i]
		if i % 2 == 1 or absi(cell.x - sign_cell.x) <= 1:
			continue
		var s := Sprite2D.new()
		s.texture = TREE_TEX
		s.centered = false
		s.offset = Vector2(-12, -38)
		s.position = farm.cell_center(cell) + Vector2(0, 7)
		s.material = map.sway(0.6)
		map._entities.add_child(s)
		_trees.append(s)
	refresh()


## Sand the row and the new field may use: beach, not a path, not water, nothing standing on it.
func _open_sand(cell: Vector2i) -> bool:
	var map := _farm.map
	return map.sand.has(cell) and not map._paths.has(cell) and not map.river.has(cell) and map.layout.is_walkable(cell)


func done() -> bool:
	return Progress.projects.has(ID)


## Shows the trees and opens the new field once the windbreak stands (and takes both back
## for a game where it does not, e.g. a new game started after loading one where it did).
func refresh() -> void:
	for t in _trees:
		t.visible = done()
	for c in field:
		if done():
			_farm.map.tillable[c] = true
		else:
			_farm.map.tillable.erase(c)


## The signpost: what the work needs, and the choice to plant when all is ready.
func ask() -> void:
	var p := ProjectDB.project(ID)
	if Visit.is_guest() and not done():
		_farm.dialogue_requested.emit(p.name, "Công trình của làng chủ nhà: chủ nhà góp mới được.")
		return
	if done():
		_farm.dialogue_requested.emit(p.name, "Hàng phi lao non đứng chắn gió từ ngày %d. %s" % [Progress.projects[ID], p.done])
		return
	var why := Progress.project_block(ID)
	var need := "Cần %d cây phi lao con, %dG và công của %s (%d tim)." % [p.items.cay_phi_lao, p.gold,
		TownDB.VILLAGERS[p.npc].name, p.hearts]
	if why != "":
		_farm.dialogue_requested.emit(p.name, "%s %s Còn thiếu: %s" % [p.info, need, why])
		return
	_farm.choice_requested.emit(p.name, "%s %s" % [p.info, need], [["plant", "Góp và trồng hàng phi lao", ""], ["", "Để sau", ""]],
		func(k: String) -> void: if k == "plant": plant())


## Finishes the work: the seedlings and gold go, the row is planted. Returns "" or why not.
func plant() -> String:
	var why := Progress.finish_project(ID)
	if why != "":
		Sfx.play("error")
		_farm.dialogue_requested.emit(ProjectDB.project(ID).name, why)
		return why
	Sfx.play("new_day")
	refresh()
	_farm.scene_requested.emit(ProjectDB.PHI_LAO_SCENE)
	return ""
