class_name CollectionPage
extends PanelContainer
## Game menu tab: every fish, where it lives, and the player's catches (Progress.fish_log):
## how many and the biggest. Fish not caught yet show as "???".

const DIM := Color("8a7a66")
const PLACES := {"river": "sông", "pond": "ao làng", "falls": "thác Rừng Thông", "islet": "cồn giữa sông"}

var _grid: GridContainer


func _ready() -> void:
	var box := VBoxContainer.new()
	add_child(box)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 3)
	box.add_child(_grid)


func open() -> void:
	for c in _grid.get_children():
		c.queue_free()
	var got := 0
	for f: Dictionary in ItemDB.FISH:
		var rec: Dictionary = Progress.fish_log.get(f.id, {})
		got += 1 if not rec.is_empty() else 0
		var row := HBoxContainer.new()
		var icon := TextureRect.new()
		icon.texture = ItemDB.get_icon(f.id)
		icon.custom_minimum_size = Vector2(16, 16)
		icon.modulate = Color.WHITE if not rec.is_empty() else Color(0, 0, 0, 0.45)
		row.add_child(icon)
		var text := Label.new()
		text.add_theme_font_size_override("font_size", 7)
		text.custom_minimum_size = Vector2(150, 0)
		var where: Array = f.get("where", ["river", "pond"]).map(func(p: String) -> String: return PLACES[p])
		if rec.is_empty():
			text.text = "???\nỞ %s · %s" % [", ".join(where), ItemDB.RARITY_NAMES[f.rarity]]
			text.add_theme_color_override("font_color", DIM)
		else:
			text.text = "%s · %s\nỞ %s · đã câu %d · lớn nhất %d cm" % [ItemDB.get_item_name(f.id),
				ItemDB.RARITY_NAMES[f.rarity], ", ".join(where), rec.count, rec.best]
		row.add_child(text)
		_grid.add_child(row)
	var title := Label.new()
	title.text = "Cá đã câu: %d/%d" % [got, ItemDB.FISH.size()]
	_grid.add_child(title)
