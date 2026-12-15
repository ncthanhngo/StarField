class_name Machines
extends Node
## Runs the processing machines and aging casks (MachineDB) that Placeables keeps: a
## machine's job lives in its object's "items" array ([] idle, or [{"out", "q", "start",
## "ready"}]), so it is saved, loaded and picked up with it. A ready machine shows its
## product in a bubble; casks show what they hold.

var _farm: Farm
var _bubbles: Dictionary = {} # cell -> Sprite2D


func setup(farm: Farm) -> void:
	_farm = farm
	GameTime.day_started.connect(func(_d: int) -> void: refresh())


func job(cell: Vector2i) -> Dictionary:
	var o: Dictionary = _farm.placeables.objects.get(cell, {})
	if o.is_empty() or not MachineDB.is_machine(o.id) or o.items.is_empty():
		return {}
	return o.items[0]


## Quality of what the job gives now: casks raise it a step every AGE_DAYS.
static func quality_of(machine: String, j: Dictionary) -> int:
	if machine != MachineDB.CASK:
		return j.q
	return mini(MachineDB.BEST_Q, maxi(j.q, j.q + (GameTime.day - j.start) / MachineDB.AGE_DAYS))


func is_ready(cell: Vector2i) -> bool:
	var j := job(cell)
	return not j.is_empty() and GameTime.day >= j.ready


## The action button on a machine: take the product out, or put the held item in.
## Returns false when `cell` holds no machine.
func use(cell: Vector2i) -> bool:
	var id := _farm.placeables.at(cell)
	if not MachineDB.is_machine(id):
		return false
	var o: Dictionary = _farm.placeables.objects[cell]
	var j := job(cell)
	if not j.is_empty():
		var cask := id == MachineDB.CASK
		if not cask and GameTime.day < j.ready:
			GameState.notify("%s đang làm %s, còn %d ngày." % [ItemDB.get_item_name(id), ItemDB.get_item_name(j.out), j.ready - GameTime.day])
			return true
		var q := quality_of(id, j)
		if not GameState.can_fit(j.out):
			GameState.notify(GameState.bag_full_text())
			Sfx.play("error")
			return true
		GameState.add_item(j.out, 1, q)
		if cask:
			if q == MachineDB.BEST_Q:
				Progress.add_stat("aged_best")
		else:
			Progress.add_stat("processed")
			Progress.add_xp("farming", 8)
		o.items.clear()
		Sfx.play("pick")
		_farm.fx.fly_item(ItemDB.get_icon(j.out), o.node.global_position + Vector2(0, -16), _farm.player,
			"+1 " + ItemDB.quality_name(j.out, q))
		_farm.player.play_use_animation()
		_refresh(cell)
		return true
	var held := GameState.selected_id()
	var rule := MachineDB.rule_for(id, held)
	if rule.is_empty():
		GameState.notify("%s: %s" % [ItemDB.get_item_name(id), MachineDB.rules_text(id)])
		return true
	var slot: Dictionary = GameState.slots[GameState.selected]
	if slot.count < rule.count:
		GameState.notify("Cần %d %s cùng loại, cùng chất lượng." % [rule.count, ItemDB.get_item_name(held)])
		Sfx.play("error")
		return true
	var fuel: Array = MachineDB.MACHINES.get(id, {}).get("fuel", [])
	if not fuel.is_empty() and GameState.count_of(fuel[0]) < fuel[1]:
		GameState.notify("Cần %d %s để đốt lò." % [fuel[1], ItemDB.get_item_name(fuel[0]).to_lower()])
		Sfx.play("error")
		return true
	var q := GameState.q_of(slot)
	if id == MachineDB.CASK and q >= MachineDB.BEST_Q:
		GameState.notify("Đã là hảo hạng rồi, ủ thêm cũng vậy.")
		return true
	GameState.remove_at(GameState.selected, rule.count)
	if not fuel.is_empty():
		GameState.remove_item(fuel[0], fuel[1])
	o.items.append({"out": rule.out, "q": q, "start": GameTime.day, "ready": GameTime.day + (0 if id == MachineDB.CASK else rule.days)})
	Sfx.play("plant")
	GameState.notify("%s: %s%s." % [ItemDB.get_item_name(id), ItemDB.get_item_name(rule.out),
		" lên một bậc mỗi %d ngày" % MachineDB.AGE_DAYS if id == MachineDB.CASK else ", xong sau %d ngày" % rule.days])
	_farm.player.play_use_animation()
	_refresh(cell)
	return true


func prompt(cell: Vector2i) -> String:
	var id := _farm.placeables.at(cell)
	if not MachineDB.is_machine(id):
		return ""
	var j := job(cell)
	if j.is_empty():
		return "%s: cầm đồ rồi bấm [C]" % ItemDB.get_item_name(id)
	if id == MachineDB.CASK:
		return "[C] Lấy %s ra" % ItemDB.quality_name(j.out, quality_of(id, j))
	if GameTime.day >= j.ready:
		return "[C] Lấy %s" % ItemDB.get_item_name(j.out)
	return "%s: %s, còn %d ngày" % [ItemDB.get_item_name(id), ItemDB.get_item_name(j.out), j.ready - GameTime.day]


## Bubbles over every machine (after loading and each morning).
func refresh() -> void:
	for c: Vector2i in _bubbles.keys():
		if not _farm.placeables.objects.has(c):
			_bubbles[c].queue_free()
			_bubbles.erase(c)
	for c: Vector2i in _farm.placeables.objects:
		_refresh(c)


func _refresh(cell: Vector2i) -> void:
	var o: Dictionary = _farm.placeables.objects.get(cell, {})
	var show: bool = not o.is_empty() and MachineDB.is_machine(o.id) and (is_ready(cell) or o.id == MachineDB.CASK and not o.items.is_empty())
	if _bubbles.has(cell) and (not show or not is_instance_valid(_bubbles[cell]) or _bubbles[cell].get_parent() != o.node):
		if is_instance_valid(_bubbles[cell]):
			_bubbles[cell].queue_free()
		_bubbles.erase(cell)
	if not show:
		return
	if not _bubbles.has(cell):
		var s := Sprite2D.new()
		s.scale = Vector2(0.75, 0.75)
		s.position = Vector2(0, -26)
		o.node.add_child(s)
		_bubbles[cell] = s
	(_bubbles[cell] as Sprite2D).texture = ItemDB.get_icon(job(cell).out)
