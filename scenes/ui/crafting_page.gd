class_name CraftingPage
extends PanelContainer
## Game menu tab: every recipe (CraftDB) with its materials and a button to make it.

var _list: VBoxContainer


func _ready() -> void:
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 3)
	_list.custom_minimum_size = Vector2(300, 0)
	add_child(_list)


func open() -> void:
	for c in _list.get_children():
		c.queue_free()
	var title := Label.new()
	title.text = "Chế tạo"
	_list.add_child(title)
	for id in CraftDB.RECIPE_ORDER:
		var row := HBoxContainer.new()
		var icon := TextureRect.new()
		icon.texture = ItemDB.get_icon(id)
		icon.custom_minimum_size = Vector2(16, 16)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		row.add_child(icon)
		var text := Label.new()
		text.text = "%s — %s" % [ItemDB.get_item_name(id), CraftDB.needs_text(id)]
		text.add_theme_font_size_override("font_size", UiSkin.FONT)
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		var b := Button.new()
		b.text = "Làm"
		b.disabled = not CraftDB.can_craft(id)
		b.pressed.connect(_craft.bind(id))
		row.add_child(b)
		_list.add_child(row)
	var hint := Label.new()
	hint.text = "Đặt xuống: cầm trên tay rồi dùng (C) vào ô trước mặt. Rìu/cuốc chim để nhặt lại."
	hint.add_theme_font_size_override("font_size", UiSkin.FONT)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_list.add_child(hint)


func _craft(id: String) -> void:
	if CraftDB.craft(id):
		Sfx.play("coin")
		GameState.notify("Đã làm: %s." % ItemDB.get_item_name(id))
	open()
