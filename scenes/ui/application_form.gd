class_name ApplicationForm
extends PanelContainer
## The "Về Làng" application in the opening (MQ00): the player's name (GameState.player_name),
## then on to the character screen for the portrait. A name is required; no way to back out.

signal done(player_name: String)

const MAX_LEN := 16

var _name: LineEdit
var _next: Button


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	var title := Label.new()
	title.text = "Đơn đăng ký chương trình \"Về Làng\""
	title.add_theme_font_size_override("font_size", UiSkin.FONT_BIG)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var info := Label.new()
	info.text = "UBND xã Vĩnh Hy · khoán ba năm nông trại trên đồi sau làng"
	info.add_theme_font_size_override("font_size", UiSkin.FONT)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(info)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	box.add_child(row)
	var label := Label.new()
	label.text = "Họ và tên:"
	label.add_theme_font_size_override("font_size", UiSkin.FONT)
	row.add_child(label)
	_name = LineEdit.new()
	_name.max_length = MAX_LEN
	_name.custom_minimum_size = Vector2(120, 0)
	_name.placeholder_text = "Tên của bạn"
	_name.add_theme_font_size_override("font_size", UiSkin.FONT)
	_name.text_changed.connect(func(_t: String) -> void: _next.disabled = clean_name() == "")
	_name.text_submitted.connect(func(_t: String) -> void: submit())
	row.add_child(_name)
	_next = Button.new()
	_next.text = "Tiếp: ảnh chân dung"
	_next.disabled = true
	_next.pressed.connect(submit)
	box.add_child(_next)


func open() -> void:
	_name.text = ""
	_next.disabled = true
	_name.grab_focus.call_deferred()


func clean_name() -> String:
	return _name.text.strip_edges()


func submit() -> void:
	if clean_name() == "":
		return
	done.emit(clean_name())


## For tests: types `text` into the name box.
func type_name(text: String) -> void:
	_name.text = text
	_name.text_changed.emit(text)
