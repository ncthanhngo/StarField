class_name Orchard
extends Node
## Fruit trees and beehives on the farm map (numbers in OrchardDB). A young tree is planted
## from the bag on free ground with no other tree, object or rock in the 8 cells round it; it
## grows each night and, once grown, bears fruit in its season. The action button on a tree
## picks its fruit, on a ready hive takes the honey. The axe or pickaxe takes a young tree or
## a hive back into the bag; a grown tree stays.

const TREE_TEX: Texture2D = preload("res://assets/sprites/fruit_trees.png")

## cell -> {"kind": "tree" | "hive", "id": tree id or "to_ong", "age": days (trees),
## "fruit": on the tree, "days": since the last honey (hives), "node": Node2D, "tillable": bool}
var objects: Dictionary = {}
var _farm: Farm


func setup(farm: Farm) -> void:
	_farm = farm


func at(cell: Vector2i) -> String:
	return objects[cell].kind if objects.has(cell) else ""


## Why a young tree cannot go on `cell`, or "" if it can.
func plant_block(cell: Vector2i) -> String:
	if _farm.zone != "farm":
		return "Cây ăn quả chỉ trồng ngoài trang trại."
	if not _farm.placeables.can_place(cell) or objects.has(cell):
		return "Chỗ này không trồng cây được."
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			var n: Vector2i = cell + Vector2i(dx, dy)
			if n != cell and (objects.has(n) and objects[n].kind == "tree" or _farm.placeables.objects.has(n)
					or _farm.resources.at(n) != null or _farm.map.river.has(n)):
				return "Cây ăn quả cần 8 ô trống xung quanh."
	return ""


## Plants the selected young tree. Returns false (and says why) if it cannot go there.
func plant_selected(cell: Vector2i) -> bool:
	var sapling := GameState.selected_id()
	var why := plant_block(cell)
	if why != "":
		GameState.notify(why)
		Sfx.play("error")
		return false
	GameState.remove_at(GameState.selected, 1)
	_put(cell, {"kind": "tree", "id": OrchardDB.tree_of(sapling), "age": 0, "fruit": 0})
	Progress.add_stat("trees_planted")
	Progress.check_achievements()
	Sfx.play("plant")
	GameState.notify("Đã trồng %s. Sau %d ngày cây sẽ lớn." % [ItemDB.get_item_name(sapling).to_lower(), OrchardDB.GROW_DAYS])
	return true


## Sets the selected beehive down on free farm ground.
func place_hive(cell: Vector2i) -> bool:
	if _farm.zone != "farm" or not _farm.placeables.can_place(cell) or objects.has(cell):
		GameState.notify("Không đặt tổ ong ở đây được.")
		Sfx.play("error")
		return false
	GameState.remove_at(GameState.selected, 1)
	_put(cell, {"kind": "hive", "id": "to_ong", "days": 0})
	Progress.add_stat("hives_placed")
	Progress.check_achievements()
	Sfx.play("plant")
	return true


## The action button: fruit off a tree, honey out of a ready hive. False when nothing is there.
func collect(cell: Vector2i) -> bool:
	if not objects.has(cell):
		return false
	var o: Dictionary = objects[cell]
	if o.kind == "tree":
		if o.fruit == 0:
			GameState.notify(_tree_text(o))
			return true
		var fruit: String = OrchardDB.TREES[o.id].fruit
		var q := OrchardDB.fruit_quality(o.age)
		var left := GameState.add_item(fruit, o.fruit, q)
		var got: int = o.fruit - left
		if got == 0:
			GameState.notify(GameState.bag_full_text())
			Sfx.play("error")
			return true
		o.fruit = left
		Progress.add_stat("fruit", got)
		Progress.add_stat("harvested", got)
		Progress.add_xp("farming", 6 * got)
		_farm.fx.fly_item(ItemDB.get_icon(fruit), _farm.cell_center(cell), _farm.player, "+%d %s" % [got,
			ItemDB.quality_name(fruit, q)])
		Sfx.play("harvest")
	elif o.days < OrchardDB.HIVE_DAYS or GameTime.season() == "winter":
		GameState.notify("Tổ ong: %s" % ("mùa Đông ong ngủ, chưa có mật." if GameTime.season() == "winter"
			else "còn %d ngày nữa có mật." % (OrchardDB.HIVE_DAYS - o.days)))
		return true
	else:
		var n := 1 + mini(OrchardDB.HIVE_MAX_BONUS, _grown_trees_near(cell))
		if GameState.add_item("mat_ong", n) == n:
			GameState.notify(GameState.bag_full_text())
			Sfx.play("error")
			return true
		o.days = 0
		Progress.add_stat("honey", n)
		_farm.fx.fly_item(ItemDB.get_icon("mat_ong"), _farm.cell_center(cell), _farm.player, "+%d" % n)
		Sfx.play("harvest")
	_refresh(cell)
	_farm.player.play_use_animation()
	Progress.check_achievements()
	return true


## The axe or pickaxe: a young tree or a hive goes back into the bag. False when neither is there.
func pick_up(cell: Vector2i) -> bool:
	if not objects.has(cell):
		return false
	var o: Dictionary = objects[cell]
	if o.kind == "tree" and o.age >= OrchardDB.GROW_DAYS:
		GameState.notify("Cây đã lớn, bứng không được nữa.")
		return true
	var item: String = "to_ong" if o.kind == "hive" else "cay_" + o.id
	if not GameState.can_fit(item):
		GameState.notify(GameState.bag_full_text())
		return true
	GameState.add_item(item, 1)
	_remove(cell)
	Sfx.play("pick")
	return true


## Overnight: trees grow and fruit in season (a new season drops last season's fruit); hives
## fill up.
func advance_day(tomorrow: String) -> void:
	for cell: Vector2i in objects:
		var o: Dictionary = objects[cell]
		if o.kind == "tree":
			o.age += 1
			if OrchardDB.TREES[o.id].season != tomorrow or Progress.colony.level < OrchardDB.TREES[o.id].get("bats", 0):
				o.fruit = 0
			elif o.age >= OrchardDB.GROW_DAYS:
				o.fruit = mini(OrchardDB.MAX_FRUIT, o.fruit + 1)
		else:
			o.days += 1
		_refresh(cell)


func count(kind: String) -> int:
	return objects.values().filter(func(o: Dictionary) -> bool: return o.kind == kind).size()


func prompt(cell: Vector2i) -> String:
	if not objects.has(cell):
		return ""
	var o: Dictionary = objects[cell]
	if o.kind == "hive":
		return "Lấy mật ong" if o.days >= OrchardDB.HIVE_DAYS and GameTime.season() != "winter" else ""
	return "Hái %s" % ItemDB.get_item_name(OrchardDB.TREES[o.id].fruit).to_lower() if o.fruit > 0 else ""


func save_state() -> Array:
	var out: Array = []
	for cell: Vector2i in objects:
		var o: Dictionary = objects[cell]
		out.append([cell, o.kind, o.id, o.get("age", 0), o.get("fruit", 0), o.get("days", 0)])
	return out


func load_state(saved: Array) -> void:
	for cell: Vector2i in objects.keys():
		_remove(cell)
	for s: Array in saved:
		if s[1] == "tree":
			_put(s[0], {"kind": "tree", "id": s[2], "age": s[3], "fruit": s[4]})
		else:
			_put(s[0], {"kind": "hive", "id": s[2], "days": s[5]})


func _tree_text(o: Dictionary) -> String:
	var name := ItemDB.get_item_name(OrchardDB.sapling_of(o.id)).trim_suffix(" non")
	if o.age < OrchardDB.GROW_DAYS:
		return "%s: còn %d ngày nữa thì lớn." % [name, OrchardDB.GROW_DAYS - o.age]
	var bats: int = OrchardDB.TREES[o.id].get("bats", 0)
	if Progress.colony.level < bats:
		return "%s nở hoa ban đêm, chưa có dơi thụ phấn (cần đàn dơi cấp %d)." % [name, bats]
	return "%s ra quả vào mùa %s." % [name, GameTime.season_name(OrchardDB.TREES[o.id].season)]


func _grown_trees_near(cell: Vector2i) -> int:
	var n := 0
	for c: Vector2i in objects:
		var o: Dictionary = objects[c]
		if o.kind == "tree" and o.age >= OrchardDB.GROW_DAYS and (c - cell).length() <= OrchardDB.HIVE_RANGE:
			n += 1
	return n


func _put(cell: Vector2i, o: Dictionary) -> void:
	var root := StaticBody2D.new()
	root.position = _farm.cell_center(cell) + Vector2(0, 8)
	var s := Sprite2D.new()
	s.name = "Sprite"
	if o.kind == "tree":
		s.texture = TREE_TEX
		s.region_enabled = true
		s.offset = Vector2(0, -24)
	else:
		s.texture = ItemDB.get_icon("to_ong")
		s.offset = Vector2(0, -8)
		var honey := Sprite2D.new()
		honey.name = "Honey"
		honey.texture = ItemDB.get_icon("mat_ong")
		honey.scale = Vector2(0.6, 0.6)
		honey.position = Vector2(0, -22)
		root.add_child(honey)
	root.add_child(s)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 6)
	shape.shape = rect
	shape.position = Vector2(0, -4)
	root.add_child(shape)
	_farm.entities.add_child(root)
	FxTextures.add_shadow(s, 14.0 if o.kind == "tree" else 9.0)
	o.node = root
	o.tillable = _farm.map.tillable.has(cell)
	_farm.map.tillable.erase(cell)
	objects[cell] = o
	_refresh(cell)


func _refresh(cell: Vector2i) -> void:
	var o: Dictionary = objects[cell]
	if o.kind == "tree":
		var row: int = OrchardDB.TREES[o.id].row
		(o.node.get_node("Sprite") as Sprite2D).region_rect = Rect2(OrchardDB.stage(o.age, o.fruit) * 32, row * 48, 32, 48)
	else:
		o.node.get_node("Honey").visible = o.days >= OrchardDB.HIVE_DAYS and GameTime.season() != "winter"


func _remove(cell: Vector2i) -> void:
	var o: Dictionary = objects[cell]
	o.node.queue_free()
	if o.tillable:
		_farm.map.tillable[cell] = true
	objects.erase(cell)
