class_name ItemSlot
extends Control
## One inventory cell: icon, stack count, optional hotkey number and highlight.

signal clicked(index: int)

const SLOT_SIZE := Vector2(22, 22)

var index := 0
var hotkey := ""
var selected := false:
	set(v):
		selected = v
		queue_redraw()
var marked := false:
	set(v):
		marked = v
		queue_redraw()


func _init(slot_index: int = 0) -> void:
	index = slot_index
	custom_minimum_size = SLOT_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		clicked.emit(index)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color("3b2614"))
	draw_rect(r.grow(-1), Color("c8a46a") if not selected else Color("f5d98a"))
	draw_rect(r.grow(-2), Color("e9d3a4"))
	var s: Variant = GameState.get_slot(index)
	if s != null:
		draw_texture_rect(ItemDB.get_icon(s.id), Rect2((size - Vector2(16, 16)) * 0.5, Vector2(16, 16)), false)
		if s.count > 1:
			var font := get_theme_default_font()
			var txt := str(s.count)
			var pos := Vector2(size.x - 2 - font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, size.y - 2)
			draw_string_outline(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 2, Color("3b2614"))
			draw_string(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	if hotkey != "":
		draw_string(get_theme_default_font(), Vector2(2, 8), hotkey, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color("7a5a36"))
	if selected:
		draw_rect(r, Color("ff5a3a"), false, 2.0)
	if marked:
		draw_rect(r.grow(-1), Color("3aa0ff"), false, 1.0)
