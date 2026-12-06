class_name CollectionPage
extends PanelContainer
## Game menu tab with two lists, picked by the buttons on top:
## - Cá: every fish, where it lives, and the player's catches (Progress.fish_log): how many
##   and the biggest.
## - Khoáng & chiến lợi phẩm: ores, gems and mine loot (ItemDB.MINERALS), where each comes
##   from and how many were found (Progress.found), plus the creatures beaten.
## Things not found yet show as "???".

const DIM := Color("8a7a66")
const PLACES := {"river": "sông", "pond": "ao làng", "falls": "thác Rừng Thông", "islet": "cồn giữa sông", "sea": "biển quanh Hòn Đảo Xa"}

var section := "fish"
var _grid: GridContainer
var _tabs: Array[Button] = []


func _ready() -> void:
	var box := VBoxContainer.new()
	add_child(box)
	var bar := HBoxContainer.new()
	box.add_child(bar)
	for t in [["fish", "Cá"], ["minerals", "Khoáng & chiến lợi phẩm"]]:
		var b := Button.new()
		b.text = t[1]
		b.toggle_mode = true
		b.add_theme_font_size_override("font_size", UiSkin.FONT)
		b.pressed.connect(func() -> void:
			section = t[0]
			open())
		bar.add_child(b)
		_tabs.append(b)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 3)
	box.add_child(_grid)


func open() -> void:
	for c in _grid.get_children():
		c.queue_free()
	_tabs[0].button_pressed = section == "fish"
	_tabs[1].button_pressed = section == "minerals"
	if section == "fish":
		_fill_fish()
	else:
		_fill_minerals()


func _fill_fish() -> void:
	var got := 0
	for f: Dictionary in ItemDB.FISH:
		var rec: Dictionary = Progress.fish_log.get(f.id, {})
		got += 1 if not rec.is_empty() else 0
		var where: Array = f.get("where", ["river", "pond"]).map(func(p: String) -> String: return PLACES[p])
		if rec.is_empty():
			_row(f.id, false, "???\nỞ %s · %s" % [", ".join(where), ItemDB.RARITY_NAMES[f.rarity]])
		else:
			_row(f.id, true, "%s · %s\nỞ %s · đã câu %d · lớn nhất %d cm" % [ItemDB.get_item_name(f.id),
				ItemDB.RARITY_NAMES[f.rarity], ", ".join(where), rec.count, rec.best])
	_total("Cá đã câu: %d/%d" % [got, ItemDB.FISH.size()])


func _fill_minerals() -> void:
	var got := 0
	for m: Dictionary in ItemDB.MINERALS:
		var n: int = Progress.found.get(m.id, 0)
		got += 1 if n > 0 else 0
		if n == 0:
			_row(m.id, false, "???\n%s" % m.from)
		else:
			_row(m.id, true, "%s · đã tìm %d\n%s" % [ItemDB.get_item_name(m.id), n, m.from])
	var kills: Array[String] = []
	for kind: String in WorldDB.MONSTERS:
		kills.append("%s %d" % [WorldDB.MONSTERS[kind].name, Progress.stats.get("kills_" + kind, 0)])
	_total("Đã tìm: %d/%d\nĐã hạ: %s" % [got, ItemDB.MINERALS.size(), ", ".join(kills)])


func _row(id: String, known: bool, info: String) -> void:
	var row := HBoxContainer.new()
	var icon := TextureRect.new()
	icon.texture = ItemDB.get_icon(id)
	icon.custom_minimum_size = Vector2(16, 16)
	icon.modulate = Color.WHITE if known else Color(0, 0, 0, 0.45)
	row.add_child(icon)
	var text := Label.new()
	text.add_theme_font_size_override("font_size", UiSkin.FONT)
	text.custom_minimum_size = Vector2(150, 0)
	text.text = info
	if not known:
		text.add_theme_color_override("font_color", DIM)
	row.add_child(text)
	_grid.add_child(row)


func _total(text: String) -> void:
	var title := Label.new()
	title.add_theme_font_size_override("font_size", UiSkin.FONT)
	title.text = text
	_grid.add_child(title)
