class_name PicturePanel
extends PanelContainer
## A picture held up close with a caption under it (the postcard in the opening). Closed like
## the dialogue box (HUD), which then emits dialogue_closed.

const SCALE := 2

var _pic: TextureRect
var _caption: Label


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	_pic = TextureRect.new()
	_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	box.add_child(_pic)
	_caption = Label.new()
	_caption.add_theme_font_size_override("font_size", UiSkin.FONT)
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_caption)
	var hint := Label.new()
	hint.text = "X / Enter để cất đi"
	hint.add_theme_font_size_override("font_size", UiSkin.FONT)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(hint)


func open(tex: Texture2D, caption: String) -> void:
	_pic.texture = tex
	_pic.custom_minimum_size = tex.get_size() * SCALE
	_caption.custom_minimum_size = Vector2(tex.get_width() * SCALE, 0)
	_caption.text = caption
