class_name ChoicePanel
extends PanelContainer
## A question with a few big buttons and no way to back out: the title screen (continue /
## new game) and picking a profession. Emits `chosen` with the picked option's key.

signal chosen(key: String)

var _box: VBoxContainer


func _ready() -> void:
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 6)
	add_child(_box)


## options: [[key, button text, note under it (may be "")], ...]
func ask(title: String, subtitle: String, options: Array) -> void:
	for c in _box.get_children():
		c.queue_free()
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", UiSkin.FONT_BIG)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(t)
	if subtitle != "":
		var s := Label.new()
		s.text = subtitle
		s.add_theme_font_size_override("font_size", UiSkin.FONT)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s.custom_minimum_size = Vector2(300, 0)
		_box.add_child(s)
	var first: Button = null
	for o: Array in options:
		var b := Button.new()
		b.text = o[1]
		b.custom_minimum_size = Vector2(220, 0)
		b.pressed.connect(func() -> void: chosen.emit(o[0]))
		_box.add_child(b)
		first = b if first == null else first
		if o[2] != "":
			var n := Label.new()
			n.text = o[2]
			n.add_theme_font_size_override("font_size", UiSkin.FONT)
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_box.add_child(n)
	if first != null:
		first.call_deferred("grab_focus")
