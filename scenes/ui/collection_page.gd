class_name CollectionPage
extends PanelContainer
## Game menu tab with two lists, picked by the buttons on top:
## - Cá: every fish, where it lives, and the player's catches (Progress.fish_log): how many
##   and the biggest.
## - Khoáng & chiến lợi phẩm: ores, gems and mine loot (ItemDB.MINERALS), where each comes
##   from and how many were found (Progress.found), plus the creatures beaten.
## - Cổ vật: the forty artifacts of the Nhà truyền thống (HeritageDB), where each turns up, its
##   story once found, and whether the house has it.
## Things not found yet show as "???".

const DIM := Color("8a7a66")
const PLACES := {"river": "sông, suối", "pond": "ao làng", "falls": "thác Rừng Thông", "mountain": "suối Lăng Ông", "islet": "cồn giữa sông",
	"sea": "biển Hòn Nghê, Bãi Đá", "bay": "biển ven bờ (trang trại, Bến Ghe)", "surf": "Bãi Nam", "estuary": "vịnh Vĩnh Hy", "whale_cave": "Hang Ông"}
const LIST_HEIGHT := 190.0
const SECTIONS := [["fish", "Cá"], ["forage", "Hái lượm"], ["minerals", "Khoáng & chiến lợi phẩm"], ["artifacts", "Cổ vật"]]
const FORAGE_REGIONS := {"farm": "trang trại", "forest": "Rừng Thông", "shore": "bãi cát, bến ghe"}

var section := "fish"
var _grid: GridContainer
var _tabs: Array[Button] = []


func _ready() -> void:
	var box := VBoxContainer.new()
	add_child(box)
	var bar := HBoxContainer.new()
	box.add_child(bar)
	for t in SECTIONS:
		var b := Button.new()
		b.text = t[1]
		b.toggle_mode = true
		b.add_theme_font_size_override("font_size", UiSkin.FONT)
		b.pressed.connect(func() -> void:
			section = t[0]
			open())
		bar.add_child(b)
		_tabs.append(b)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, LIST_HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 3)
	scroll.add_child(_grid)


func open() -> void:
	for c in _grid.get_children():
		c.queue_free()
	for i in _tabs.size():
		_tabs[i].button_pressed = section == SECTIONS[i][0]
	match section:
		"fish": _fill_fish()
		"forage": _fill_forage()
		"artifacts": _fill_artifacts()
		_: _fill_minerals()


func _fill_fish() -> void:
	var got := 0
	for f: Dictionary in ItemDB.FISH:
		var rec: Dictionary = Progress.fish_log.get(f.id, {})
		got += 1 if not rec.is_empty() else 0
		var where: Array = f.get("where", ["river", "pond"]).map(func(p: String) -> String: return PLACES[p])
		var place := "Ở %s · %s" % [", ".join(where), ItemDB.fish_when(f)]
		if rec.is_empty():
			_row(f.id, false, "??? · %s\n%s" % [ItemDB.RARITY_NAMES[f.rarity], place])
		else:
			var best_q: int = rec.get("q", 0)
			_row(f.id, true, "%s · %s · đã câu %d · %d cm%s\n%s" % [ItemDB.get_item_name(f.id),
				ItemDB.RARITY_NAMES[f.rarity], rec.count, rec.best,
				" · " + ItemDB.QUALITY_NAMES[best_q] if best_q > 0 else "", place])
	_total("Cá đã câu: %d/%d" % [got, ItemDB.FISH.size()])


func _fill_forage() -> void:
	var got := 0
	var all := ItemDB.forage_ids()
	for id: String in all:
		var n: int = Progress.found.get(id, 0)
		got += 1 if n > 0 else 0
		var where: String = ", ".join(all[id].regions.map(func(r: String) -> String: return FORAGE_REGIONS[r]))
		var when: String = "quanh năm" if all[id].seasons.size() == 4 else ", ".join(
			all[id].seasons.map(func(s: String) -> String: return GameTime.SEASON_NAMES[s]))
		var place := "Ở %s · %s" % [where, when]
		if n == 0:
			_row(id, false, "???\n%s" % place)
		else:
			_row(id, true, "%s · đã nhặt %d\n%s" % [ItemDB.get_item_name(id), n, place])
	_total("Đã nhặt: %d/%d" % [got, all.size()])


func _fill_minerals() -> void:
	var got := 0
	for m: Dictionary in ItemDB.MINERALS:
		var n: int = Progress.found.get(m.id, 0)
		got += 1 if n > 0 else 0
		if n == 0:
			_row(m.id, false, "???\n%s" % m.from)
		else:
			_row(m.id, true, "%s · đã tìm %d\n%s" % [ItemDB.get_item_name(m.id), n, m.from])
	var met := 0
	for kind: String in MineDB.MONSTERS:
		var n: int = Progress.stats.get("kills_" + kind, 0)
		met += 1 if n > 0 else 0
		var m: Dictionary = MineDB.MONSTERS[kind]
		var where: String = MineDB.REGIONS[m.region].name + (" · trùm tầng %d" % m.boss if m.has("boss") else "")
		_row("", n > 0, "%s · đã hạ %d\n%s" % [m.name, n, where] if n > 0 else "???\n%s" % where, _monster_icon(kind))
	_total("Đã tìm: %d/%d · Quái đã gặp: %d/%d" % [got, ItemDB.MINERALS.size(), met, MineDB.MONSTERS.size()])


func _fill_artifacts() -> void:
	var got := 0
	for id: String in HeritageDB.ids():
		var n: int = Progress.found.get(id, 0)
		got += 1 if n > 0 else 0
		var where := "Gặp khi: " + HeritageDB.where_text(id)
		if n == 0:
			_row(id, false, "???\n%s" % where)
		else:
			var kept := " · đã góp" if Progress.heritage.has(id) else ""
			_row(id, true, "%s%s\n%s" % [ItemDB.get_item_name(id), kept, ItemDB.get_item(id).info], null, true)
	var house := "Nhà truyền thống: %d/%d" % [Progress.heritage.size(), HeritageDB.count()] if Progress.heritage_open() \
		else "Nhà truyền thống mở khi xong chương %d" % HeritageDB.OPEN_CHAPTER
	_total("Đã tìm: %d/%d · %s" % [got, HeritageDB.count(), house])


## The first frame of a creature (or boss) as an icon.
func _monster_icon(kind: String) -> Texture2D:
	var m: Dictionary = MineDB.MONSTERS[kind]
	var tex := AtlasTexture.new()
	if kind == "chan_tinh":
		tex.atlas = MineBosses.CHAN_TINH_TEX
		tex.region = Rect2(0, 0, 32, 32)
	elif m.has("boss"):
		tex.atlas = MineBosses.SHEET
		tex.region = Rect2(m.sprite * 64, 0, 32, 32)
	else:
		tex.atlas = MineMonsters.TEX
		var i: int = m.sprite * 2
		tex.region = Rect2((i % 8) * 16, (i / 8) * 16, 16, 16)
	return tex


func _row(id: String, known: bool, info: String, tex: Texture2D = null, wrap := false) -> void:
	var row := HBoxContainer.new()
	var icon := TextureRect.new()
	icon.texture = tex if tex != null else ItemDB.get_icon(id)
	icon.custom_minimum_size = Vector2(16, 16)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.modulate = Color.WHITE if known else Color(0, 0, 0, 0.45)
	row.add_child(icon)
	var text := Label.new()
	text.add_theme_font_size_override("font_size", UiSkin.FONT)
	text.custom_minimum_size = Vector2(150, 0)
	text.text = info
	if wrap: # long stories wrap inside the column
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not known:
		text.add_theme_color_override("font_color", DIM)
	row.add_child(text)
	_grid.add_child(row)


func _total(text: String) -> void:
	var title := Label.new()
	title.add_theme_font_size_override("font_size", UiSkin.FONT)
	title.text = text
	_grid.add_child(title)
