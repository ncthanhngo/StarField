class_name FriendsPage
extends PanelContainer
## Game menu tab "Bạn bè": open your door to visitors (code, what guests may do, lock, send a
## guest home), visit a friend whose door is open or enter a code, add friends; while
## visiting: wave, smile, go home. Everything goes through Visit and Backend.

const DIM := Color("8a7a66")

var menu: GameMenu
var _list: VBoxContainer


func _ready() -> void:
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 3)
	add_child(_list)
	Visit.changed.connect(func() -> void: if is_visible_in_tree(): open())
	Plaza.changed.connect(func() -> void: if is_visible_in_tree(): open())


func open() -> void:
	for c in _list.get_children():
		c.queue_free()
	if not Backend.online:
		_offline()
		return
	match Visit.mode:
		"host": _hosting()
		"guest": _visiting()
		"joining": _line("Đang sang…", UiSkin.WOOD_DARK)
		_: _alone()


func _offline() -> void:
	_title("Bạn bè")
	if not Backend.cloud_sync:
		_line("Chưa có máy chủ: thêm user://net.cfg (mục [nakama]) rồi mở lại game.", DIM)
		return
	_line("Chưa kết nối mạng.", DIM)
	_row([_button("Kết nối", func() -> void:
		await Backend.login()
		open())])


func _alone() -> void:
	_nearby()
	_title("Nhà mình")
	_row([_button("Mở cửa đón khách", func() -> void:
		await Visit.open_door()
		open())])
	_title("Sang thăm")
	var code := _edit("Mã làng bạn gửi")
	_row([code, _button("Sang", func() -> void: _go(code.text.strip_edges()))])
	var friends := VBoxContainer.new()
	_list.add_child(friends)
	_load_friends(friends)
	var asks := VBoxContainer.new()
	_list.add_child(asks)
	_load_requests(asks)
	_group()
	var who := _edit("Tên bạn")
	_row([who, _button("Kết bạn", func() -> void:
		var res := await Backend.add_friend(who.text.strip_edges())
		GameState.notify("Đã gửi lời kết bạn." if not res.has("error") else "Không kết bạn được: %s" % res.error)
		open())])


## Players standing in the same place out of the farm (Plaza): greet, befriend, ask over.
func _nearby() -> void:
	if not Plaza.is_on():
		return
	var here := Plaza.here()
	_title("Quanh đây (%d)" % here.size())
	if Plaza.my_zone() == "":
		_line("Ra khỏi trang trại (làng, bến ghe, bãi biển, chợ...) để gặp những người đang chơi.", DIM)
		return
	if here.is_empty():
		_line("Chưa có ai ở đây lúc này.", DIM)
		return
	for peer: String in here:
		var p: Dictionary = Plaza.people[peer]
		var state: int = Plaza.friends.get(p.uid, -1)
		var row: Array = [_label(p.name + (" · bạn bè" if state == Backend.FRIEND else ""), UiSkin.WOOD_DARK),
			_button("Chào", Plaza.say.bind("hello"))]
		if state == -1 or state == Backend.ASKED_ME:
			row.append(_button("Kết bạn" if state == -1 else "Đồng ý kết bạn", Plaza.befriend.bind(peer)))
		row.append(_button("Mời sang nhà", func() -> void:
			_close()
			Plaza.invite(peer)))
		_row(row)


## Friend requests waiting for this player's answer.
func _load_requests(box: VBoxContainer) -> void:
	var res := await Backend.friend_list()
	if not is_instance_valid(box) or res.has("error"):
		return
	var asks: Array = res.friends.filter(func(f: Dictionary) -> bool: return f.state == Backend.ASKED_ME)
	if asks.is_empty():
		return
	_line("Lời mời kết bạn", UiSkin.WOOD_DARK, box)
	for f: Dictionary in asks:
		_row([_label(f.name, UiSkin.WOOD_DARK),
			_button("Đồng ý", func() -> void:
				await Backend.add_friend_id(f.user_id)
				await Plaza.refresh_friends()
				GameState.notify("Bạn và %s đã là bạn bè!" % f.name)
				open()),
			_button("Từ chối", func() -> void:
				await Backend.remove_friend_id(f.user_id)
				await Plaza.refresh_friends()
				open())], box)


func _load_friends(box: VBoxContainer) -> void:
	var res := await Backend.friend_doors()
	if not is_instance_valid(box):
		return
	if res.has("error") or res.friends.is_empty():
		_line("Chưa có bạn nào.", DIM, box)
		return
	for f: Dictionary in res.friends:
		var gift := _button("Tặng món đang cầm", func() -> void:
			GameState.notify(await VillageNet.send_gift(f.user_id, GameState.selected)))
		if f.code != "":
			_row([_label("%s · đang mở cửa" % f.name, UiSkin.WOOD_DARK), _button("Sang thăm", _go.bind(f.code)), gift], box)
		else:
			_row([_label("%s · đóng cửa" % f.name, DIM), gift], box)


## The "Về Làng" group: its code to share, or making / joining one (Mạng lưới Về Làng at the đình).
func _group() -> void:
	_title("Nhóm Về Làng")
	if Backend.group_id != "":
		_line("Mã nhóm: %s (gửi cho bạn để vào nhóm). Bảng nhiệm vụ chung ở đình làng." % Backend.group_id, UiSkin.WOOD_DARK)
		return
	var gname := _edit("Tên nhóm mới")
	_row([gname, _button("Lập nhóm", func() -> void:
		var res := await Backend.group_create(gname.text.strip_edges())
		await Backend.refresh_group()
		GameState.notify("Đã lập nhóm." if not res.has("error") else "Chưa lập được: %s" % res.error)
		open())])
	var gid := _edit("Mã nhóm bạn gửi")
	_row([gid, _button("Vào nhóm", func() -> void:
		var res := await Backend.group_join(gid.text.strip_edges())
		await Backend.refresh_group()
		GameState.notify("Đã vào nhóm." if not res.has("error") and Backend.group_id != "" else "Chưa vào được nhóm.")
		open())])


func _hosting() -> void:
	_title("Đang mở cửa")
	_line("Mã làng: %s (gửi cho bạn để sang chơi)" % Visit.code, UiSkin.WOOD_DARK)
	_row([_button("Quyền khách: %s" % Visit.PERM_NAMES[Visit.perm], func() -> void:
		var i := Visit.PERM_ORDER.find(Visit.perm)
		Visit.set_perm(Visit.PERM_ORDER[(i + 1) % Visit.PERM_ORDER.size()])),
		_button("Mở khóa cửa" if Visit.locked else "Khóa cửa", func() -> void: Visit.set_locked(not Visit.locked))])
	_title("Khách (%d)" % Visit.guests.size())
	for id: String in Visit.guests:
		_row([_label(Visit.guests[id].name, UiSkin.WOOD_DARK), _button("Mời về", Visit.kick.bind(id))])
	_row([_button("Vẫy tay", Visit.emote.bind("wave")), _button("Đóng cửa", Visit.close_door)])


func _visiting() -> void:
	_title(Visit.banner())
	_line("Đồ bạn kiếm được và kinh nghiệm là của bạn; làng này vẫn là của chủ nhà.", DIM)
	_row([_button("Vẫy tay", Visit.emote.bind("wave")), _button("Cười", Visit.emote.bind("smile")),
		_button("Về nhà", func() -> void:
			_close()
			Visit.go_home())])


func _go(room: String) -> void:
	if room == "":
		return
	_close()
	await Visit.visit(room)


func _close() -> void:
	if menu != null:
		menu.close_requested.emit()


func _title(text: String) -> void:
	var l := _label(text, UiSkin.WOOD_DARK)
	l.add_theme_font_size_override("font_size", UiSkin.FONT_BIG)
	_list.add_child(l)


func _line(text: String, color: Color, box: Control = null) -> void:
	var l := _label(text, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(box if box != null else _list).add_child(l)


func _row(items: Array, box: Control = null) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	for c: Control in items:
		h.add_child(c)
	(box if box != null else _list).add_child(h)


func _label(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", UiSkin.FONT)
	l.add_theme_color_override("font_color", color)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", UiSkin.FONT)
	b.pressed.connect(action)
	return b


func _edit(hint: String) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = hint
	e.custom_minimum_size = Vector2(160, 0)
	e.add_theme_font_size_override("font_size", UiSkin.FONT)
	return e
