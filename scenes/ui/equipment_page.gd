class_name EquipmentPage
extends PanelContainer
## Game menu tab "Trang bị": the armour slot and two ring slots (GameState.equipment), the
## player's fighting numbers, and the bag below. Clicking armour or a ring in the bag wears
## it (what was worn goes back in its place); clicking a worn slot takes it off, when the
## bag has room.

const MUTED := Color("8a7a66")

var _gear: Dictionary = {} # equipment slot -> ItemSlot
var _gear_store: Dictionary = {} # equipment slot -> Array of one slot dict or null
var _stats: Label
var _note: Label
var _bag_grid: GridContainer
var _bag_slots: Array[ItemSlot] = []


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	add_child(box)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	box.add_child(top)
	var worn := GridContainer.new()
	worn.columns = 2
	worn.add_theme_constant_override("h_separation", 4)
	worn.add_theme_constant_override("v_separation", 2)
	top.add_child(worn)
	for pair: Array in [["armor", "Giáp"], ["ring1", "Nhẫn 1"], ["ring2", "Nhẫn 2"]]:
		var slot := ItemSlot.new(0)
		var store: Array = [null]
		slot.store = store
		slot.clicked.connect(func(_i: int) -> void: _take_off(pair[0]))
		worn.add_child(slot)
		worn.add_child(_label(pair[1], UiSkin.WOOD_DARK))
		_gear[pair[0]] = slot
		_gear_store[pair[0]] = store
	_stats = _label("", UiSkin.INK)
	_stats.custom_minimum_size = Vector2(220, 0)
	top.add_child(_stats)
	_note = _label(" ", MUTED)
	box.add_child(_note)
	box.add_child(_label("Túi đồ: click giáp hoặc nhẫn để mặc / đeo · click ô trang bị để tháo", UiSkin.WOOD_DARK))
	_bag_grid = GridContainer.new()
	_bag_grid.columns = GameState.HOTBAR_SIZE
	_bag_grid.add_theme_constant_override("h_separation", 2)
	_bag_grid.add_theme_constant_override("v_separation", 2)
	box.add_child(_bag_grid)
	GameState.inventory_changed.connect(func() -> void: if visible: _refresh())


func open() -> void:
	_note.text = " "
	while _bag_slots.size() < GameState.slots.size():
		var slot := ItemSlot.new(_bag_slots.size())
		slot.clicked.connect(_wear)
		_bag_grid.add_child(slot)
		_bag_slots.append(slot)
	_refresh()
	show()


func _refresh() -> void:
	for key: String in _gear:
		var id: String = GameState.equipment[key]
		_gear_store[key][0] = {"id": id, "count": 1, "q": 0} if id != "" else null
		(_gear[key] as ItemSlot).tooltip_text = ItemDB.get_item_name(id) + " · " + ItemDB.gear_text(id) if id != "" else ""
		_gear[key].queue_redraw()
	for slot in _bag_slots:
		var s: Variant = GameState.get_slot(slot.index)
		slot.marked = s != null and ItemDB.equip_slot(s.id) != ""
		slot.tooltip_text = ItemDB.get_item_name(s.id) + (" · " + ItemDB.gear_text(s.id) if ItemDB.gear_text(s.id) != "" else "") \
			if s != null else ""
		slot.queue_redraw()
	var weapon := _best_weapon()
	_stats.text = "Máu tối đa: %d (tim đá %d/%d)\nPhòng thủ: %d\nSát thương: x%.2f%s\nTốc độ đi: +%d" % [
		GameState.max_health(), GameState.hearts_used(), GameState.MAX_HEARTS, GameState.defense(),
		GameState.attack_mult(), "\nVũ khí tốt nhất: %s" % weapon if weapon != "" else "",
		roundi(GameState.speed_bonus() / GameState.SPEED_STEP)]


## The hardest-hitting weapon in the bag: "Búa đá băng (20)".
func _best_weapon() -> String:
	var best := ""
	var dmg := 0
	for s: Variant in GameState.slots:
		if s != null and ItemDB.is_weapon(s.id) and ItemDB.weapon_damage(s.id) > dmg:
			dmg = ItemDB.weapon_damage(s.id)
			best = s.id
	return "%s (%d)" % [ItemDB.get_item_name(best), dmg] if best != "" else ""


func _wear(i: int) -> void:
	var s: Variant = GameState.get_slot(i)
	if s == null:
		return
	var why := GameState.equip_from(i)
	_note.text = why if why != "" else "Đã mặc / đeo %s." % ItemDB.get_item_name(s.id)
	Sfx.play("select" if why == "" else "error")
	_refresh()


func _take_off(key: String) -> void:
	var id: String = GameState.equipment[key]
	if id == "":
		return
	if GameState.unequip(key):
		_note.text = "Đã tháo %s." % ItemDB.get_item_name(id)
		Sfx.play("select")
	else:
		_note.text = "Túi đầy, không tháo ra được."
		Sfx.play("error")
	_refresh()


func _label(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", UiSkin.FONT)
	l.add_theme_color_override("font_color", color)
	return l
