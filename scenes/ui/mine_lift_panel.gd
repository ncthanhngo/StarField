class_name MineLiftPanel
extends PanelContainer
## The mine lift's floor picker: a 5 x 4 grid of stops (5 ... 100) and the lobby. Stops
## not reached yet (Progress.stats.mine_depth) are dim and disabled; boss floors have a red
## frame, a * once their boss is down. The title takes the colour of the floor's region.

signal chosen(floor_n: int)

const COLS := 5
const DIM := Color(1, 1, 1, 0.35)
const BOSS_FRAME := Color("c83a2a")
const REGION_COLORS := [Color("8a5a34"), Color("3f6fb0"), Color("b0402a"), Color("6a5a9a"), Color("3a7a8a")]

var _title: Label
var _grid: GridContainer
var _lobby: Button
var buttons: Dictionary = {} # floor -> Button


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	add_child(box)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", UiSkin.FONT)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_grid = GridContainer.new()
	_grid.columns = COLS
	_grid.add_theme_constant_override("h_separation", 2)
	_grid.add_theme_constant_override("v_separation", 2)
	box.add_child(_grid)
	for n: int in range(MineDB.LIFT_STEP, MineDB.FLOORS + 1, MineDB.LIFT_STEP):
		var b := _button("%d" % n)
		b.pressed.connect(func() -> void: chosen.emit(n))
		_grid.add_child(b)
		buttons[n] = b
	_lobby = _button("Tầng 1 (sảnh)")
	_lobby.custom_minimum_size = Vector2(0, 16)
	_lobby.pressed.connect(func() -> void: chosen.emit(1))
	box.add_child(_lobby)
	var hint := Label.new()
	hint.text = "Esc để đóng"
	hint.add_theme_font_size_override("font_size", UiSkin.FONT)
	box.add_child(hint)


## Rebuilds the stops for the deepest floor reached; `here` is the floor the lift is on.
func open(here: int) -> void:
	var depth: int = Progress.stats.get("mine_depth", 1)
	_title.text = "Thang máy mỏ · đang ở tầng %d · %s" % [here, MineDB.region_of(here).name]
	_title.add_theme_color_override("font_color", REGION_COLORS[MineDB.region_index(here)])
	for n: int in buttons:
		var b: Button = buttons[n]
		var reached: bool = n <= depth
		b.disabled = not reached or n == here
		b.modulate = Color.WHITE if reached else DIM
		var boss := MineDB.is_boss(n)
		b.text = "%d%s" % [n, "*" if boss and Progress.boss_beaten(n) else ""]
		b.add_theme_stylebox_override("normal", _style(boss, MineDB.region_index(n)))
		b.tooltip_text = "%s%s" % [MineDB.region_of(n).name, " · trùm" if boss else ""]
	_lobby.disabled = here == 1
	show()


func _button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(40, 16)
	b.add_theme_font_size_override("font_size", UiSkin.FONT)
	return b


func _style(boss: bool, region: int) -> StyleBoxFlat:
	var st := UiSkin.button(REGION_COLORS[region])
	if boss:
		st.border_color = BOSS_FRAME
		st.set_border_width_all(2)
	return st
