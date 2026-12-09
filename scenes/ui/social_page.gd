class_name SocialPage
extends PanelContainer
## Game menu tab: each villager's hearts, birthday and today's talk / gift, and the
## festival calendar.

const DIM := Color("8a7a66")

var _list: VBoxContainer


func _ready() -> void:
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 2)
	add_child(_list)


func open() -> void:
	for c in _list.get_children():
		c.queue_free()
	_add("Dân làng", 10, UiSkin.WOOD_DARK)
	for id in Progress.friends_here():
		var v: Dictionary = TownDB.VILLAGERS[id]
		var h := Progress.hearts(id)
		var today := ""
		if Progress.talked.get(id, 0) == GameTime.day:
			today += " · đã chào"
		if Progress.gifted.get(id, 0) == GameTime.day:
			today += " · đã tặng quà"
		_add("%s (%s)  %s  %d/%d tim · SN %s %d%s" % [v.name, v.role, "●".repeat(h) + "○".repeat(TownDB.MAX_HEARTS - h),
			h, TownDB.MAX_HEARTS, GameTime.season_name(v.birthday[0]), v.birthday[1], today], 7, UiSkin.WOOD_DARK)
	_add("Lễ hội", 10, UiSkin.WOOD_DARK)
	for f: Dictionary in TownDB.FESTIVALS:
		_add("%s %d · %s (%d:00–%d:00)" % [GameTime.season_name(f.season), f.day, f.name, f.hours[0], f.hours[1]], 7, DIM)


func _add(text: String, size: int, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	_list.add_child(l)
