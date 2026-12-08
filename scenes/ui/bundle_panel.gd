class_name BundlePanel
extends PanelContainer
## The đình's book of offerings (sổ công đức, BundleDB): the five halls on the left, the
## open hall's bundles on the right (each wanted item: bright once given, dim until then),
## the bag below. Clicking a bag slot gives that item to the first bundle of the open
## hall that still wants it (Progress.donate); fund bundles have a pay button.

const DIM := Color(1, 1, 1, 0.35)
const MUTED := Color("8a7a66")

var room := "ruong_vuon"
var _rooms: VBoxContainer
var _bundles: VBoxContainer
var _bag_slots: Array[ItemSlot] = []
var _bag_grid: GridContainer
var _note: Label


func _ready() -> void:
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 8)
	add_child(cols)
	_rooms = VBoxContainer.new()
	_rooms.add_theme_constant_override("separation", 2)
	cols.add_child(_rooms)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 3)
	cols.add_child(right)
	right.add_child(_label("Sổ công đức · Đình làng", UiSkin.FONT, UiSkin.WOOD_DARK))
	_bundles = VBoxContainer.new()
	_bundles.add_theme_constant_override("separation", 2)
	_bundles.custom_minimum_size = Vector2(300, 0)
	right.add_child(_bundles)
	_note = _label(" ", UiSkin.FONT, MUTED)
	right.add_child(_note)
	right.add_child(_label("Túi đồ: click một món để nộp · Esc để đóng", UiSkin.FONT, UiSkin.WOOD_DARK))
	_bag_grid = GridContainer.new()
	_bag_grid.columns = GameState.HOTBAR_SIZE
	_bag_grid.add_theme_constant_override("h_separation", 2)
	_bag_grid.add_theme_constant_override("v_separation", 2)
	right.add_child(_bag_grid)
	GameState.inventory_changed.connect(_refresh_bag)


func open() -> void:
	_note.text = " "
	_build_bag()
	_fill()
	show()


## Rebuilds the bag grid when the bag size changed (the village fund widens it).
func _build_bag() -> void:
	if _bag_slots.size() == GameState.slots.size():
		return
	for s in _bag_slots:
		s.queue_free()
	_bag_slots.clear()
	for i in GameState.slots.size():
		var slot := ItemSlot.new(i)
		slot.clicked.connect(_give_from_bag)
		_bag_grid.add_child(slot)
		_bag_slots.append(slot)


func _fill() -> void:
	for c in _rooms.get_children() + _bundles.get_children():
		c.queue_free()
	for id: String in BundleDB.ROOM_ORDER:
		var b := Button.new()
		b.toggle_mode = true
		b.button_pressed = id == room
		b.text = ("● " if Progress.room_done(id) else "") + BundleDB.ROOMS[id].name
		b.add_theme_font_size_override("font_size", UiSkin.FONT)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func() -> void:
			room = id
			_note.text = " "
			_fill())
		_rooms.add_child(b)
	var info := _label("Xong gian: " + BundleDB.ROOMS[room].info, UiSkin.FONT, MUTED)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(300, 0)
	_bundles.add_child(info)
	for bundle: String in BundleDB.ROOMS[room].bundles:
		_bundles.add_child(_bundle_row(bundle))


func _bundle_row(bundle: String) -> Control:
	var b := BundleDB.bundle(bundle)
	var done := Progress.bundle_done(bundle)
	var given: Array = Progress.bundle_given.get(bundle, [])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	var text := _label("%s  %d/%d" % [b.name, given.size(), BundleDB.need(bundle)], UiSkin.FONT,
		UiSkin.WOOD_DARK if not done else Color("3a7a2a"))
	text.custom_minimum_size = Vector2(92, 0)
	row.add_child(text)
	if BundleDB.is_gold(bundle):
		var pay := Button.new()
		pay.text = "Đã nộp" if done else "Nộp %dG" % b.gold
		pay.disabled = done or GameState.gold < b.gold
		pay.add_theme_font_size_override("font_size", UiSkin.FONT)
		pay.pressed.connect(func() -> void:
			if Progress.donate_gold(bundle):
				Sfx.play("coin")
				_note.text = "Đã góp %dG vào quỹ làng." % b.gold
				_after(bundle)
			_fill())
		row.add_child(pay)
	else:
		for i in b.items.size():
			var entry: Array = b.items[i]
			var slot := ItemSlot.new(0)
			slot.store = [{"id": entry[0], "count": entry[1]}]
			slot.modulate = Color.WHITE if i in given else DIM
			slot.tooltip_text = "%s ×%d%s" % [ItemDB.get_item_name(entry[0]), entry[1], " (đã nộp)" if i in given else ""]
			row.add_child(slot)
	row.add_child(_label(("Quà: " if not done else "Đã nhận: ") + BundleDB.reward_text(bundle), UiSkin.FONT, MUTED))
	return row


## Gives the clicked bag item to the first bundle of the open hall that still wants it.
func _give_from_bag(index: int) -> void:
	var s: Variant = GameState.slots[index]
	if s == null:
		return
	var id: String = s.id
	var short := ""
	for bundle: String in BundleDB.ROOMS[room].bundles:
		if BundleDB.is_gold(bundle) or Progress.bundle_done(bundle):
			continue
		var b := BundleDB.bundle(bundle)
		var given: Array = Progress.bundle_given.get(bundle, [])
		for i in b.items.size():
			if b.items[i][0] != id or i in given:
				continue
			if Progress.donate(bundle, i):
				Sfx.play("select")
				_note.text = "Đã nộp %d %s vào %s." % [b.items[i][1], ItemDB.get_item_name(id), b.name]
				_after(bundle)
				_fill()
				return
			short = "Cần %d %s, bạn có %d." % [b.items[i][1], ItemDB.get_item_name(id), GameState.count_of(id)]
	Sfx.play("error")
	_note.text = short if short != "" else "%s không cần món này." % BundleDB.ROOMS[room].name


func _after(bundle: String) -> void:
	if Progress.bundle_done(bundle):
		_note.text = "%s đã đủ! Nhận: %s" % [BundleDB.bundle(bundle).name, BundleDB.reward_text(bundle)]
	if Progress.room_done(room) and Progress.rooms_done[room] == GameTime.day:
		_note.text = "%s đã xong! Từ sáng mai: %s" % [BundleDB.ROOMS[room].name, BundleDB.ROOMS[room].info]


func _refresh_bag() -> void:
	for s in _bag_slots:
		s.queue_redraw()


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l
