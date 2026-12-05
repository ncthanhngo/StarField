class_name ShopPanel
extends PanelContainer
## Seed shop: buy seeds with gold.

signal closed


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	add_child(box)
	var title := Label.new()
	title.text = "Cửa hàng hạt giống"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	for id in ItemDB.SHOP_STOCK:
		box.add_child(_make_row(id))
	var close := Button.new()
	close.text = "Đóng (Esc)"
	close.pressed.connect(func() -> void: closed.emit())
	box.add_child(close)


func _make_row(id: String) -> Control:
	var data := ItemDB.get_item(id)
	var crop: Dictionary = ItemDB.CROPS[data.crop]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var icon := TextureRect.new()
	icon.texture = ItemDB.get_icon(id)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icon.custom_minimum_size = Vector2(16, 16)
	row.add_child(icon)
	var info := Label.new()
	var regrow := "mọc lại sau %d ngày" % crop.regrow if crop.regrow > 0 else "thu 1 lần"
	info.text = "%s  %dG\n%d ngày, %s" % [data.name, data.price, crop.days, regrow]
	info.add_theme_font_size_override("font_size", 8)
	info.custom_minimum_size = Vector2(130, 0)
	row.add_child(info)
	for n in [1, 5]:
		var b := Button.new()
		b.text = "Mua %d" % n
		b.pressed.connect(_buy.bind(id, n))
		row.add_child(b)
	return row


func _buy(id: String, n: int) -> void:
	var cost: int = ItemDB.get_item(id).price * n
	if not GameState.can_fit(id):
		GameState.notify("Túi đồ đã đầy!")
		Sfx.play("error")
		return
	if not GameState.spend_gold(cost):
		GameState.notify("Không đủ Gold!")
		Sfx.play("error")
		return
	GameState.add_item(id, n)
	GameState.notify("Đã mua %d %s (-%dG)" % [n, ItemDB.get_item_name(id), cost])
	Sfx.play("coin")
