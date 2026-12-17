class_name Placeables
extends Node
## Things the player sets down: crafted chests, torches, fences, stone paths, and keepsakes
## as decorations (CraftDB.PLACEABLE), on free farm ground or the house floor. Using the
## item on the target cell places it; the axe or pickaxe picks it back up (a chest only
## when empty). Chests hold CraftDB.CHEST_SIZE slots (opened through `chest_opened`).

signal chest_opened(cell: Vector2i)
## Something was put down, taken away or moved in or out of a chest (mirrored to visitors).
signal changed(cell: Vector2i)

const SHEET: Texture2D = preload("res://assets/sprites/placeables.png")
const FRAMES := {"chest": 0, "torch": 2, "wood_fence": 3, "stone_path": 4}

## cell -> {"id": String, "node": Node2D, "items": Array (chest slots), "tillable": bool}
var objects: Dictionary = {}
var _farm: Farm


func setup(farm: Farm) -> void:
	_farm = farm


func at(cell: Vector2i) -> String:
	return objects[cell].id if objects.has(cell) else ""


## Free ground on the farm map or the house floor: nothing built, growing or lying there.
func can_place(cell: Vector2i) -> bool:
	if not _farm.zone in ["farm", "house", "cellar"] or not _farm._in_zone(cell) or objects.has(cell) \
			or _farm.zone == "farm" and _farm.map.barn_lot.has_point(cell):
		return false
	if _farm.plots.has(cell) or _farm.weeds.has(cell) or _farm.resources.at(cell) != null or _farm.orchard.at(cell) != "" \
			or _farm.forage.at(cell) != "" or _farm.map.river.has(cell):
		return false
	var q := PhysicsPointQueryParameters2D.new()
	q.position = _farm.cell_center(cell)
	q.collision_mask = 1
	return _farm.get_world_2d().direct_space_state.intersect_point(q, 1).is_empty()


## Sets the selected item down on `cell`. Returns false (and says why) if it cannot go there.
func place_selected(cell: Vector2i) -> bool:
	var id := GameState.selected_id()
	var why := ""
	if id == MachineDB.CASK and _farm.zone != "cellar":
		why = "Thùng ủ chỉ đặt trong hầm."
	elif _farm.zone == "cellar" and not MachineDB.is_machine(id):
		why = "Trong hầm chỉ đặt máy và thùng ủ."
	if why != "":
		GameState.notify(why)
		Sfx.play("error")
		return false
	if not can_place(cell):
		GameState.notify("Không đặt %s ở đây được." % ItemDB.get_item_name(id))
		Sfx.play("error")
		return false
	GameState.remove_at(GameState.selected, 1)
	put(cell, id, [])
	Sfx.play("plant")
	return true


## Creates the object (also used when loading).
func put(cell: Vector2i, id: String, items: Array) -> void:
	var spec: Dictionary = CraftDB.PLACEABLE[id]
	var root: Node2D = StaticBody2D.new() if spec.get("solid", false) else Node2D.new()
	root.position = _farm.cell_center(cell) + Vector2(0, 8)
	var s := Sprite2D.new()
	if FRAMES.has(id):
		s.texture = SHEET
		s.region_enabled = true
		s.region_rect = Rect2(FRAMES[id] * 16, 0, 16, 32)
		s.offset = Vector2(0, -16)
	else:
		s.texture = ItemDB.get_icon(id)
		s.offset = Vector2(0, -8)
	s.name = "Sprite"
	root.add_child(s)
	if root is StaticBody2D:
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(14, 8)
		shape.shape = rect
		shape.position = Vector2(0, -4)
		root.add_child(shape)
	if spec.get("floor", false):
		_farm.get_node("Soil").add_sibling(root) # flat on the ground, under everything
	else:
		_farm.entities.add_child(root)
	if id == "chest":
		var area := Interactable.new()
		area.prompt = "Mở rương"
		area.needs_interact = true
		var ashape := CollisionShape2D.new()
		var arect := RectangleShape2D.new()
		arect.size = Vector2(16, 16)
		ashape.shape = arect
		ashape.position = Vector2(0, -8)
		area.add_child(ashape)
		root.add_child(area)
		area.interacted.connect(func() -> void: chest_opened.emit(cell))
		if items.is_empty():
			items.resize(CraftDB.CHEST_SIZE)
	var glow: Node2D = null
	if spec.get("light", false):
		glow = _farm.day_cycle.add_glow(root.position + Vector2(0, -22), 40.0, Color(1.0, 0.7, 0.35), 0.9, 0.2)
	var was_tillable := _farm.map.tillable.has(cell)
	_farm.map.tillable.erase(cell)
	objects[cell] = {"id": id, "node": root, "items": items, "tillable": was_tillable, "glow": glow}
	changed.emit(cell)


## Axe / pickaxe on a placed thing: back into the bag. Returns false if nothing is there.
func pick_up(cell: Vector2i) -> bool:
	if not objects.has(cell):
		return false
	var o: Dictionary = objects[cell]
	if o.id == "chest" and o.items.any(func(s: Variant) -> bool: return s != null):
		GameState.notify("Rương còn đồ, lấy hết ra trước đã.")
		Sfx.play("error")
		return true
	if MachineDB.is_machine(o.id) and not o.items.is_empty():
		GameState.notify("Lấy đồ trong %s ra trước đã." % ItemDB.get_item_name(o.id))
		Sfx.play("error")
		return true
	if not GameState.can_fit(o.id):
		GameState.notify(GameState.bag_full_text())
		return true
	GameState.add_item(o.id, 1)
	_remove(cell)
	Sfx.play("pick")
	return true


## The chest's open/closed look (presentation).
func set_open(cell: Vector2i, open: bool) -> void:
	if objects.has(cell) and objects[cell].id == "chest":
		(objects[cell].node.get_node("Sprite") as Sprite2D).region_rect.position.x = 16 if open else 0


## Moves a whole stack: from bag slot `index` into the chest (`from_bag`), or from chest
## slot `index` into the bag. Stacks onto the same item first.
func transfer(cell: Vector2i, from_bag: bool, index: int) -> void:
	var items: Array = objects[cell].items
	if from_bag:
		var s: Variant = GameState.slots[index]
		if s == null:
			return
		var left := _stack_into(items, s.id, s.count, GameState.q_of(s))
		GameState.remove_at(index, s.count - left)
	else:
		var s: Variant = items[index]
		if s == null:
			return
		var left := GameState.add_item(s.id, s.count, GameState.q_of(s))
		if left == 0:
			items[index] = null
		else:
			s.count = left
	GameState.inventory_changed.emit()
	changed.emit(cell)


func _stack_into(items: Array, id: String, count: int, q := 0) -> int:
	var left := count
	for s in items:
		if left > 0 and s != null and s.id == id and GameState.q_of(s) == q and ItemDB.is_stackable(id):
			var add := mini(left, ItemDB.MAX_STACK - s.count)
			s.count += add
			left -= add
	for i in items.size():
		if left > 0 and items[i] == null:
			var add := mini(left, ItemDB.MAX_STACK) if ItemDB.is_stackable(id) else 1
			items[i] = {"id": id, "count": add, "q": q}
			left -= add
	return left


func _remove(cell: Vector2i) -> void:
	var o: Dictionary = objects[cell]
	o.node.queue_free()
	if o.glow != null:
		_farm.day_cycle.remove_glow(o.glow)
	if o.tillable:
		_farm.map.tillable[cell] = true
	objects.erase(cell)
	changed.emit(cell)


## What stands on `cell` as plain data: [] or [id, chest items].
func cell_state(cell: Vector2i) -> Array:
	return [objects[cell].id, objects[cell].items.duplicate(true)] if objects.has(cell) else []


## Makes `cell` hold exactly `s` (from cell_state).
func apply_cell_state(cell: Vector2i, s: Array) -> void:
	if objects.has(cell) and (s.is_empty() or objects[cell].id != s[0]):
		_remove(cell)
	if s.is_empty():
		return
	if objects.has(cell):
		objects[cell].items = s[1].duplicate(true)
		changed.emit(cell)
	elif CraftDB.PLACEABLE.has(s[0]):
		put(cell, s[0], s[1].duplicate(true))


func save_state() -> Array:
	var out: Array = []
	for cell: Vector2i in objects:
		out.append([cell, objects[cell].id, objects[cell].items.duplicate(true)])
	return out


func load_state(saved: Array) -> void:
	for cell: Vector2i in objects.keys():
		_remove(cell)
	for o: Array in saved:
		put(o[0], o[1], o[2].duplicate(true))
