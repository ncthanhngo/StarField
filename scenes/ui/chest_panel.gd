class_name ChestPanel
extends PanelContainer
## An open chest: its slots on top, the bag below. Clicking a slot moves that whole stack
## to the other side (Placeables.transfer).

var _placeables: Placeables
var _cell := Vector2i.ZERO
var _chest_slots: Array[ItemSlot] = []
var _bag_slots: Array[ItemSlot] = []


func _ready() -> void:
	var box := VBoxContainer.new()
	add_child(box)
	box.add_child(_title("Rương gỗ"))
	box.add_child(_grid(_chest_slots, CraftDB.CHEST_SIZE, true))
	box.add_child(_title("Túi đồ"))
	box.add_child(_grid(_bag_slots, GameState.INVENTORY_SIZE, false))
	var hint := Label.new()
	hint.text = "Click một ô để chuyển cả chồng sang bên kia · Esc / X để đóng"
	hint.add_theme_font_size_override("font_size", UiSkin.FONT)
	box.add_child(hint)
	GameState.inventory_changed.connect(_refresh)


func open(placeables: Placeables, cell: Vector2i) -> void:
	_placeables = placeables
	_cell = cell
	for s in _chest_slots:
		s.store = placeables.objects[cell].items
	_refresh()
	show()


func _title(text: String) -> Label:
	var l := Label.new()
	l.text = text
	return l


func _grid(into: Array[ItemSlot], count: int, chest: bool) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = GameState.HOTBAR_SIZE
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 2)
	for i in count:
		var slot := ItemSlot.new(i)
		slot.clicked.connect(func(idx: int) -> void:
			_placeables.transfer(_cell, not chest, idx)
			Sfx.play("select"))
		grid.add_child(slot)
		into.append(slot)
	return grid


func _refresh() -> void:
	for s in _chest_slots + _bag_slots:
		s.queue_redraw()
