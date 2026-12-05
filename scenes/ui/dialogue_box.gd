class_name DialogueBox
extends PanelContainer
## A villager's line: their name on top, the text below. Closed with E / Esc (HUD).

var _name := Label.new()
var _text := Label.new()


func _ready() -> void:
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(360, 0)
	add_child(box)
	_name.add_theme_font_size_override("font_size", 11)
	_name.add_theme_color_override("font_color", UiSkin.WOOD_DARK)
	box.add_child(_name)
	_text.add_theme_font_size_override("font_size", 9)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_text)
	var hint := Label.new()
	hint.text = "(E) tiếp tục"
	hint.add_theme_font_size_override("font_size", 7)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(hint)


func show_line(speaker: String, text: String) -> void:
	_name.text = speaker
	_text.text = text
