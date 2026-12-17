class_name ItemSlot
extends Control
## One inventory cell: icon, stack count, optional hotkey number and highlight.
## The selected slot is lifted a pixel and framed in gold; hovering is reported for tooltips.

signal clicked(index: int)
signal hovered(index: int, inside: bool)

const SLOT_SIZE := Vector2(22, 22)

var index := 0
## Slots to show (an Array of {"id", "count"} or null); empty: the player's bag.
var store: Array = []
var hotkey := ""
var selected := false:
	set(v):
		if v and not selected:
			_pop = 1.0
		selected = v
		queue_redraw()
var marked := false:
	set(v):
		marked = v
		queue_redraw()

var _hover := false
var _pop := 0.0


func _init(slot_index: int = 0) -> void:
	index = slot_index
	custom_minimum_size = SLOT_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_entered.connect(_set_hover.bind(true))
	mouse_exited.connect(_set_hover.bind(false))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		clicked.emit(index)


func _process(delta: float) -> void:
	if _pop > 0.0:
		_pop = maxf(_pop - delta * 5.0, 0.0)
		queue_redraw()


func _set_hover(inside: bool) -> void:
	_hover = inside
	hovered.emit(index, inside)
	queue_redraw()


func _draw() -> void:
	var lift := -1.0 if selected else 0.0
	var r := Rect2(Vector2(0, lift), size)
	UiSkin.draw_slot(self, r, selected, _hover)
	var s: Variant = store[index] if not store.is_empty() else GameState.get_slot(index)
	if s != null:
		# Freshly selected items do a small hop.
		var hop := -sin(_pop * PI) * 3.0
		draw_texture_rect(ItemDB.get_icon(s.id), Rect2((size - Vector2(16, 16)) * 0.5 + Vector2(0, lift + hop), Vector2(16, 16)), false)
		if s.id == "watering_can":
			# Water gauge along the bottom of the slot.
			var well := Rect2(3, size.y - 5 + lift, size.x - 6, 3)
			draw_rect(well, UiSkin.OUTLINE)
			var share := float(GameState.can_water) / GameState.can_capacity()
			draw_rect(Rect2(well.position + Vector2.ONE, Vector2((well.size.x - 2) * share, 1)), Color("4fb0ff"))
		if s.id in ItemDB.TIERED_TOOLS and GameState.tool_power(s.id) >= 2:
			# Upgraded tool: a corner gem in the tier's colour (copper, iron, gold, tinh kim).
			var col: Color = ItemDB.TIER_COLORS[clampi(GameState.tool_power(s.id) - 2, 0, ItemDB.TIER_COLORS.size() - 1)]
			var at := Vector2(size.x - 6, 2 + lift)
			draw_rect(Rect2(at - Vector2.ONE, Vector2(5, 5)), UiSkin.OUTLINE)
			draw_rect(Rect2(at, Vector2(3, 3)), col)
			draw_rect(Rect2(at, Vector2.ONE), col.lightened(0.5))
		var q: int = s.get("q", 0)
		if q > 0:
			_draw_star(Vector2(3, size.y - 8 + lift), ItemDB.QUALITY_COLORS[q])
		if s.count > 1:
			var font := get_theme_default_font()
			var txt := str(s.count)
			var pos := Vector2(size.x - 2 - font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, UiSkin.FONT).x, size.y - 2 + lift)
			draw_string_outline(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, UiSkin.FONT, 3, UiSkin.OUTLINE)
			draw_string(font, pos, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, UiSkin.FONT, Color.WHITE)
	if hotkey != "":
		draw_string(get_theme_default_font(), Vector2(3, 8 + lift), hotkey, HORIZONTAL_ALIGNMENT_LEFT, -1, UiSkin.FONT, UiSkin.WOOD_DARK)
	if marked:
		draw_rect(r.grow(-1), Color("3aa0ff"), false, 1.0)


## Quality star (5x5 px with an outline) at the slot's bottom-left corner.
func _draw_star(at: Vector2, col: Color) -> void:
	var rows := [[2], [1, 2, 3], [0, 1, 2, 3, 4], [1, 2, 3], [1, 3]]
	for pass_i in 2:
		for y in rows.size():
			for x: int in rows[y]:
				var p := at + Vector2(x, y)
				if pass_i == 0:
					draw_rect(Rect2(p - Vector2.ONE, Vector2(3, 3)), UiSkin.OUTLINE)
				else:
					draw_rect(Rect2(p, Vector2.ONE), col if y > 0 else col.lightened(0.4))
