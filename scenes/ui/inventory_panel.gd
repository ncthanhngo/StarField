class_name InventoryPanel
extends PanelContainer
## Full backpack (top row = hotbar). Click one slot, then another, to swap them.

var _slots: Array[ItemSlot] = []
var _picked := -1
var _name_label: Label
var _grid: GridContainer


func _ready() -> void:
	var box := VBoxContainer.new()
	add_child(box)
	var title := Label.new()
	title.text = "Túi đồ  (hàng trên = thanh công cụ)"
	box.add_child(title)
	var grid := GridContainer.new()
	grid.columns = GameState.HOTBAR_SIZE
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 2)
	box.add_child(grid)
	_grid = grid
	_build_slots()
	_name_label = Label.new()
	_name_label.text = " "
	box.add_child(_name_label)
	var hint := Label.new()
	hint.text = "Click 2 ô để đổi chỗ"
	hint.add_theme_font_size_override("font_size", UiSkin.FONT)
	box.add_child(hint)
	GameState.inventory_changed.connect(_refresh)


## One slot per bag slot (the bag widens when the village fund is complete).
func _build_slots() -> void:
	while _slots.size() < GameState.slots.size():
		var slot := ItemSlot.new(_slots.size())
		slot.clicked.connect(_on_slot_clicked)
		slot.mouse_entered.connect(_show_name.bind(_slots.size()))
		_grid.add_child(slot)
		_slots.append(slot)


func open() -> void:
	_build_slots()
	_picked = -1
	_refresh()
	show()


func _on_slot_clicked(i: int) -> void:
	if _picked == -1:
		if GameState.get_slot(i) != null:
			_picked = i
	else:
		if _picked != i:
			GameState.swap(_picked, i)
		_picked = -1
	Sfx.play("select")
	_refresh()


func _show_name(i: int) -> void:
	var s: Variant = GameState.get_slot(i)
	if s == null:
		_name_label.text = " "
		return
	var price := ItemDB.sell_price(s.id, GameState.q_of(s))
	_name_label.text = ItemDB.quality_name(s.id, GameState.q_of(s)) + ("  (bán %d G)" % price if price > 0 else "")


func _refresh() -> void:
	for slot in _slots:
		slot.marked = slot.index == _picked
		slot.queue_redraw()
