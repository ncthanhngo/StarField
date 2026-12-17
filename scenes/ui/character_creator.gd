class_name CharacterCreator
extends PanelContainer
## The character screen of a new game: a turning preview of the player beside one row per
## LookDB.ROWS (skin, eyes, hair style and colour, outfit and its colour, accessory and its
## colour), each with < > buttons. Keys: up/down pick a row, left/right change it. "Ngẫu nhiên" rolls a
## random look, "Bắt đầu" emits `done` with the look (no way to back out).

signal done(look: Dictionary)

const PREVIEW_SCALE := 4
const TURN_TIME := 1.2 # s per facing while the preview turns
const FACINGS := [3, 2, 1, 0] # Player.build_frames directions: down, left, up, right

var look: Dictionary = LookDB.DEFAULT.duplicate()
var _row := 0
var _rows: Array[Dictionary] = [] # {key, value Label, name Label}
var _preview: AnimatedSprite2D
var _turn := 0.0
var _start: Button
var _title: Label


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	_title = Label.new()
	_title.text = "Tạo nhân vật"
	_title.add_theme_font_size_override("font_size", UiSkin.FONT_BIG)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	box.add_child(body)

	var stage := Control.new() # the preview, scaled up, standing on a patch of grass
	stage.custom_minimum_size = Vector2(16 * PREVIEW_SCALE + 16, 32 * PREVIEW_SCALE + 8)
	stage.clip_contents = true # sheet characters have wide transparent frames
	body.add_child(stage)
	var grass := ColorRect.new()
	grass.color = Color("6a9a5a")
	grass.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.add_child(grass)
	_preview = AnimatedSprite2D.new()
	_preview.scale = Vector2.ONE * PREVIEW_SCALE
	_preview.position = Vector2(stage.custom_minimum_size.x / 2.0, stage.custom_minimum_size.y - 4)
	_preview.offset = Vector2(0, -16)
	stage.add_child(_preview)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 1)
	body.add_child(grid)
	for i in LookDB.ROWS.size():
		var key: String = LookDB.ROWS[i][0]
		var name_label := _label(LookDB.ROWS[i][1])
		name_label.custom_minimum_size = Vector2(66, 0)
		grid.add_child(name_label)
		grid.add_child(_arrow("<", key, -1, i))
		var cell := HBoxContainer.new()
		cell.custom_minimum_size = Vector2(64, 0)
		cell.alignment = BoxContainer.ALIGNMENT_CENTER
		var value := _label("")
		cell.add_child(value)
		grid.add_child(cell)
		grid.add_child(_arrow(">", key, 1, i))
		_rows.append({"key": key, "value": value, "name": name_label})

	var hint := _label("Lên/xuống: chọn dòng · Trái/phải: đổi · Enter: bắt đầu")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 6)
	box.add_child(buttons)
	var dice := Button.new()
	dice.text = "Ngẫu nhiên"
	dice.focus_mode = Control.FOCUS_NONE
	dice.pressed.connect(randomize_look)
	buttons.add_child(dice)
	_start = Button.new()
	_start.text = "Bắt đầu"
	_start.custom_minimum_size = Vector2(90, 0)
	_start.focus_mode = Control.FOCUS_NONE
	_start.pressed.connect(func() -> void: done.emit(look.duplicate()))
	buttons.add_child(_start)
	_refresh()


## Shows the screen starting from `start` (normally the default look) under `heading`.
func open(start: Dictionary, heading := "Tạo nhân vật") -> void:
	_title.text = heading
	look = LookDB.normalized(start)
	_row = 0
	_turn = 0.0
	_refresh()


func step(key: String, dir: int) -> void:
	look = LookDB.stepped(look, key, dir)
	_refresh()


func randomize_look() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	look = LookDB.random(rng)
	_refresh()


func _process(delta: float) -> void:
	if not visible:
		return
	_turn += delta
	var anim := "idle_%d" % FACINGS[int(_turn / TURN_TIME) % FACINGS.size()]
	if _preview.animation != anim and _preview.sprite_frames.has_animation(anim):
		_preview.play(anim)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		_row = posmod(_row - 1, _rows.size())
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		_row = posmod(_row + 1, _rows.size())
	elif event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		step(_rows[_row].key, -1)
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		step(_rows[_row].key, 1)
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
		_start.pressed.emit()
	else:
		return
	get_viewport().set_input_as_handled()
	_refresh()


func _refresh() -> void:
	if _preview == null:
		return
	var anim := _preview.animation
	if SheetCharacters.has(look.char):
		_preview.sprite_frames = SheetCharacters.frames(look.char)
		_preview.offset = SheetCharacters.CHARS[look.char].offset
		_preview.scale = Vector2.ONE * PREVIEW_SCALE * SheetCharacters.CHARS[look.char].scale
	else:
		_preview.sprite_frames = Player.build_frames(PlayerLook.sheet(look))
		_preview.offset = Vector2(0, -16)
		_preview.scale = Vector2.ONE * PREVIEW_SCALE
	_preview.play(anim if _preview.sprite_frames.has_animation(anim) else &"idle_3")
	for i in _rows.size():
		var r: Dictionary = _rows[i]
		var text := LookDB.label(look, r.key)
		r.value.text = text
		r.name.add_theme_color_override("font_color", UiSkin.WOOD_DARK if i == _row else UiSkin.INK)
		r.name.text = ("> " if i == _row else "") + LookDB.ROWS[i][1]


func _label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", UiSkin.FONT)
	return l


func _arrow(text: String, key: String, dir: int, row: int) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(14, 0)
	b.pressed.connect(func() -> void:
		_row = row
		step(key, dir))
	return b
