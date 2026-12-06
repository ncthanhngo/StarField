class_name DialogueBox
extends PanelContainer
## A villager's line: their name on top, the text below. Closed with X / C / Esc (HUD).

var _name := Label.new()
var _text := Label.new()
var _italic_font: FontVariation


func _ready() -> void:
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(360, 0)
	add_child(box)
	_name.add_theme_font_size_override("font_size", UiSkin.FONT)
	_name.add_theme_color_override("font_color", UiSkin.WOOD_DARK)
	box.add_child(_name)
	_text.add_theme_font_size_override("font_size", UiSkin.FONT)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_text)
	var hint := Label.new()
	hint.text = "(X) tiếp tục"
	hint.add_theme_font_size_override("font_size", UiSkin.FONT)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(hint)


## An empty `speaker` is narration: no name, slanted muted text.
func show_line(speaker: String, text: String) -> void:
	_name.text = speaker
	_name.visible = speaker != ""
	_text.text = text
	if speaker == "":
		_text.add_theme_color_override("font_color", Color("7a5a3a"))
		_text.add_theme_font_override("font", _italic())
	else:
		_text.remove_theme_color_override("font_color")
		_text.remove_theme_font_override("font")


## The theme's font, slanted (made once, from the un-overridden font).
func _italic() -> FontVariation:
	if _italic_font == null:
		_italic_font = FontVariation.new()
		_italic_font.base_font = _text.get_theme_font("font")
		_italic_font.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.22, 1), Vector2.ZERO)
	return _italic_font
