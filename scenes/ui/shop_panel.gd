class_name ShopPanel
extends PanelContainer
## Shop window for any shop in ShopDB: items bought by 1 or 5, services (hens, tool
## upgrades) bought once. Rebuilt every time a shop opens.

signal closed

var shop_id := "seeds"
var _box: VBoxContainer


func _ready() -> void:
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 3)
	add_child(_box)
	open("seeds")


func open(id: String) -> void:
	shop_id = id
	for c in _box.get_children():
		c.queue_free()
	var title := Label.new()
	var hours := ShopDB.hours_text(id)
	title.text = ShopDB.shop(id).name + ("  (%s)" % hours if hours != "" else "")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(title)
	var stock := ShopDB.stock_for(id, GameTime.season())
	for item: String in stock:
		_box.add_child(_make_row(item))
	if stock.is_empty():
		var none := Label.new()
		none.text = "Mùa %s không có hạt giống nào để gieo.\nQuay lại vào mùa Xuân nhé!" % GameTime.season_name()
		none.add_theme_font_size_override("font_size", UiSkin.FONT)
		_box.add_child(none)
	var close := Button.new()
	close.text = "Đóng (Esc)"
	close.pressed.connect(func() -> void: closed.emit())
	_box.add_child(close)


func _make_row(id: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var service := ShopDB.is_service(id)
	var icon := TextureRect.new()
	icon.texture = ItemDB.get_icon(ShopDB.SERVICES[id].icon if service else id)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icon.custom_minimum_size = Vector2(16, 16)
	row.add_child(icon)
	var info := Label.new()
	info.text = _describe(id)
	info.add_theme_font_size_override("font_size", UiSkin.FONT)
	info.custom_minimum_size = Vector2(150, 0)
	row.add_child(info)
	if service:
		var b := Button.new()
		var block := ShopDB.service_block(id)
		# Sold out for good (already upgraded, coop full): no button to press.
		b.disabled = block.begins_with("Đã") or block.begins_with("Chuồng") or block.begins_with("Mở khi")
		b.text = "—" if b.disabled else "Mua"
		b.pressed.connect(_buy_service.bind(id))
		row.add_child(b)
	else:
		var locked := ShopDB.item_block(id) != ""
		for n in ([1] if ItemDB.get_type(id) == ItemDB.TYPE_TOOL or ShopDB.GATED.has(id) else [1, 5]):
			var b := Button.new()
			b.text = "Mua %d" % n
			b.disabled = locked
			b.pressed.connect(_buy.bind(id, n))
			row.add_child(b)
	return row


func _describe(id: String) -> String:
	if ShopDB.is_service(id):
		var s: Dictionary = ShopDB.SERVICES[id]
		var cost := "%dG" % ShopDB.service_price(id) + (" + %d %s" % [s.ore, ItemDB.get_item_name(s.ore_item).to_lower()] if s.has("ore") else "")
		var note: String = s.info
		if id == "hen":
			note += " (%d/%d con)" % [GameState.hens, WorldDB.MAX_HENS]
		else:
			var why := ShopDB.service_block(id)
			if why in ["Đã nâng cấp", "Cần nâng cấp bậc trước"] or why.begins_with("Mở khi"):
				note = why
		return "%s  %s\n%s" % [s.name, cost, note]
	var data := ItemDB.get_item(id)
	var line := "%s  %dG" % [data.name, ShopDB.price(shop_id, id)]
	if ShopDB.item_block(id) != "":
		return line + "\n" + ShopDB.item_block(id)
	match data.type:
		ItemDB.TYPE_SEED:
			var crop: Dictionary = ItemDB.CROPS[data.crop]
			var regrow := "mọc lại sau %d ngày" % crop.regrow if crop.regrow > 0 else "thu 1 lần"
			return line + "\n%d ngày, %s · mùa %s" % [crop.days, regrow, ItemDB.season_names(data.crop)]
		ItemDB.TYPE_FOOD:
			return line + "\nĂn: +%d thể lực" % data.energy
		ItemDB.TYPE_TOOL:
			if ItemDB.is_rod(id):
				return line + "\n" + ItemDB.RODS[id].info
			if data.has("damage"):
				return line + "\nSát thương %d" % data.damage
	return line + "\nBán lại: %dG" % data.get("sell", 0)


func _buy(id: String, n: int) -> void:
	var cost := ShopDB.price(shop_id, id) * n
	var why := ShopDB.buy_item(id, n, shop_id)
	if why != "":
		GameState.notify(why)
		Sfx.play("error")
		return
	GameState.notify("Đã mua %d %s (-%dG)" % [n, ItemDB.get_item_name(id), cost])
	Sfx.play("coin")
	if ShopDB.GATED.has(id):
		open(shop_id) # sold once: it leaves the stock


func _buy_service(id: String) -> void:
	if ShopDB.buy_service(id):
		Sfx.play("coin")
		open(shop_id)
	else:
		Sfx.play("error")
