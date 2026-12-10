class_name CraftingPage
extends PanelContainer
## Game menu tab: every recipe (CraftDB) with its materials and a button to make it, in two
## columns: things to make ("Chế tạo") and dishes ("Món ăn", with what eating them does).

var _cols: HBoxContainer
var _hint: Label


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(box)
	var scroll := ScrollContainer.new() # many recipes: scroll inside the menu's fixed size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)
	_cols = HBoxContainer.new()
	_cols.add_theme_constant_override("separation", 8)
	scroll.add_child(_cols)
	_hint = Label.new()
	_hint.text = "Đặt xuống: cầm trên tay rồi dùng (C) vào ô trước mặt. Món ăn: cầm rồi dùng (C) để ăn."
	_hint.add_theme_font_size_override("font_size", UiSkin.FONT)
	box.add_child(_hint)


func open() -> void:
	for c in _cols.get_children():
		c.queue_free()
	for section: Array in [["craft", "Chế tạo"], ["food", "Món ăn"]]:
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 2)
		list.custom_minimum_size = Vector2(260, 0)
		_cols.add_child(list)
		var title := Label.new()
		title.text = section[1]
		list.add_child(title)
		for id in CraftDB.RECIPE_ORDER:
			if CraftDB.section_of(id) == section[0]:
				list.add_child(_row(id))


func _row(id: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	var icon := TextureRect.new()
	icon.texture = ItemDB.get_icon(id)
	icon.custom_minimum_size = Vector2(16, 16)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	row.add_child(icon)
	var text := Label.new()
	var effect := ItemDB.food_text(id) if CraftDB.section_of(id) == "food" else ItemDB.gear_text(id)
	if MachineDB.is_machine(id):
		effect = MachineDB.rules_text(id)
	var lock := CraftDB.lock_text(id)
	if lock != "":
		effect = lock
		row.modulate = Color(1, 1, 1, 0.55)
	text.text = "%s — %s%s" % [ItemDB.get_item_name(id), CraftDB.needs_text(id), "\n" + effect if effect != "" else ""]
	text.add_theme_font_size_override("font_size", UiSkin.FONT)
	text.add_theme_constant_override("line_spacing", -2)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(text)
	var b := Button.new()
	b.text = "Làm"
	b.disabled = not CraftDB.can_craft(id)
	b.pressed.connect(_craft.bind(id))
	row.add_child(b)
	return row


func _craft(id: String) -> void:
	if CraftDB.craft(id):
		Sfx.play("coin")
		GameState.notify("Đã làm: %s." % ItemDB.get_item_name(id))
	open()
