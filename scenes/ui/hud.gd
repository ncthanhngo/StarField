class_name Hud
extends CanvasLayer
## HUD built in code: day/time/gold/energy on top, hotbar at the bottom,
## toasts, interaction prompt, inventory, shop, confirm dialog and sleep fade.

const COIN_REGION := Rect2(0, 64, 16, 16) # coin in objects.png

var _root: Control
var _clock_label: Label
var _gold_label: Label
var _energy_bar: ProgressBar
var _hotbar: Array[ItemSlot] = []
var _item_label: Label
var _prompt_label: Label
var _toast: Label
var _toast_tween: Tween
var _fade: ColorRect
var _inventory: InventoryPanel
var _shop: ShopPanel
var _confirm: PanelContainer
var _confirm_label: Label
var _confirm_action: Callable
var _modal: Control


func _ready() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = _make_theme()
	add_child(_root)
	_build_top_bar()
	_build_hotbar()
	_build_messages()
	_build_panels()

	GameTime.time_changed.connect(func(_d: int, _h: int, _m: int) -> void: _update_clock())
	GameState.gold_changed.connect(func(_g: int) -> void: _update_gold())
	GameState.energy_changed.connect(func(_e: int, _m: int) -> void: _update_energy())
	GameState.inventory_changed.connect(_refresh_hotbar)
	GameState.selected_changed.connect(func(_i: int) -> void: _refresh_hotbar())
	GameState.notified.connect(toast)
	_update_clock()
	_update_gold()
	_update_energy()
	_refresh_hotbar()


func _unhandled_input(event: InputEvent) -> void:
	if _modal != null:
		if event.is_action_pressed("ui_cancel") or (_modal == _inventory and event.is_action_pressed("inventory")):
			_close_modal()
			get_viewport().set_input_as_handled()
		elif _modal == _confirm and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
			_confirm_yes()
			get_viewport().set_input_as_handled()
		return
	if GameState.is_input_locked():
		return
	for i in GameState.HOTBAR_SIZE:
		if event.is_action_pressed("hotbar_%d" % (i + 1)):
			_select(i)
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("hotbar_next"):
		_select(posmod(GameState.selected + 1, GameState.HOTBAR_SIZE))
	elif event.is_action_pressed("hotbar_prev"):
		_select(posmod(GameState.selected - 1, GameState.HOTBAR_SIZE))
	elif event.is_action_pressed("inventory"):
		_open_modal(_inventory)
		_inventory.open()
	else:
		return
	get_viewport().set_input_as_handled()


# --- public API ------------------------------------------------------------

func toast(text: String) -> void:
	_toast.text = text
	_toast.modulate.a = 1.0
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.2)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.6)


func set_prompt(text: String) -> void:
	_prompt_label.text = text
	_prompt_label.visible = text != ""


func open_shop() -> void:
	_open_modal(_shop)


func confirm(question: String, on_yes: Callable) -> void:
	_confirm_label.text = question
	_confirm_action = on_yes
	_open_modal(_confirm)


## Fades the screen to black (true) or back (false). Await the returned signal.
func fade(to_black: bool) -> Signal:
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0 if to_black else 0.0, 0.6)
	return tw.finished


# --- modal handling ---------------------------------------------------------

func _open_modal(panel: Control) -> void:
	if _modal != null:
		_modal.hide()
	_modal = panel
	panel.show()
	GameState.ui_open = true


func _close_modal() -> void:
	if _modal == null:
		return
	_modal.hide()
	_modal = null
	GameState.ui_open = false


func _confirm_yes() -> void:
	_close_modal()
	if _confirm_action.is_valid():
		_confirm_action.call()


# --- building ---------------------------------------------------------------

func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 10
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.23, 0.15, 0.08, 0.92)
	panel.border_color = Color("c8a46a")
	panel.set_border_width_all(2)
	panel.set_corner_radius_all(3)
	panel.set_content_margin_all(6)
	t.set_stylebox("panel", "PanelContainer", panel)
	var btn := StyleBoxFlat.new()
	btn.bg_color = Color("8b5a2b")
	btn.border_color = Color("3b2614")
	btn.set_border_width_all(1)
	btn.set_corner_radius_all(2)
	btn.set_content_margin_all(3)
	var btn_hover := btn.duplicate()
	btn_hover.bg_color = Color("a8753d")
	t.set_stylebox("normal", "Button", btn)
	t.set_stylebox("hover", "Button", btn_hover)
	t.set_stylebox("pressed", "Button", btn)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_font_size("font_size", "Button", 9)
	t.set_color("font_color", "Label", Color("fff2d6"))
	return t


func _build_top_bar() -> void:
	var left := PanelContainer.new()
	left.position = Vector2(4, 4)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(left)
	var lbox := VBoxContainer.new()
	lbox.add_theme_constant_override("separation", 0)
	left.add_child(lbox)
	_clock_label = Label.new()
	lbox.add_child(_clock_label)
	var gold_row := HBoxContainer.new()
	lbox.add_child(gold_row)
	var coin := TextureRect.new()
	var coin_tex := AtlasTexture.new()
	coin_tex.atlas = preload("res://assets/sprites/objects.png")
	coin_tex.region = COIN_REGION
	coin.texture = coin_tex
	gold_row.add_child(coin)
	_gold_label = Label.new()
	gold_row.add_child(_gold_label)

	var right := PanelContainer.new()
	right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	right.position = Vector2(-114, 4)
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(right)
	var rbox := VBoxContainer.new()
	rbox.add_theme_constant_override("separation", 1)
	right.add_child(rbox)
	var title := Label.new()
	title.text = "Thể lực"
	rbox.add_child(title)
	_energy_bar = ProgressBar.new()
	_energy_bar.custom_minimum_size = Vector2(96, 10)
	_energy_bar.max_value = GameState.MAX_ENERGY
	_energy_bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("2a1a0e")
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("6ccf4a")
	_energy_bar.add_theme_stylebox_override("background", bg)
	_energy_bar.add_theme_stylebox_override("fill", fill)
	rbox.add_child(_energy_bar)


func _build_hotbar() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 2)
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	var width := GameState.HOTBAR_SIZE * (ItemSlot.SLOT_SIZE.x + 2)
	bar.position = Vector2(-width * 0.5, -ItemSlot.SLOT_SIZE.y - 6)
	_root.add_child(bar)
	for i in GameState.HOTBAR_SIZE:
		var slot := ItemSlot.new(i)
		slot.hotkey = str(i + 1)
		slot.clicked.connect(_select)
		bar.add_child(slot)
		_hotbar.append(slot)
	_item_label = _make_centered_label(-ItemSlot.SLOT_SIZE.y - 22)
	_item_label.add_theme_font_size_override("font_size", 9)


func _build_messages() -> void:
	_prompt_label = _make_centered_label(-ItemSlot.SLOT_SIZE.y - 36)
	_prompt_label.add_theme_color_override("font_color", Color("ffe38a"))
	set_prompt("")
	_toast = Label.new()
	_toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.position = Vector2(-200, 46)
	_toast.size = Vector2(400, 16)
	_toast.add_theme_constant_override("outline_size", 4)
	_toast.add_theme_color_override("font_outline_color", Color("2a1a0e"))
	_toast.modulate.a = 0.0
	_root.add_child(_toast)


func _make_centered_label(y_from_bottom: float) -> Label:
	var l := Label.new()
	l.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(-150, y_from_bottom)
	l.size = Vector2(300, 14)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color("2a1a0e"))
	_root.add_child(l)
	return l


func _build_panels() -> void:
	_inventory = InventoryPanel.new()
	_shop = ShopPanel.new()
	_shop.closed.connect(_close_modal)
	_confirm = PanelContainer.new()
	var cbox := VBoxContainer.new()
	_confirm.add_child(cbox)
	_confirm_label = Label.new()
	cbox.add_child(_confirm_label)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	cbox.add_child(buttons)
	var yes := Button.new()
	yes.text = "Có (E)"
	yes.pressed.connect(_confirm_yes)
	buttons.add_child(yes)
	var no := Button.new()
	no.text = "Không (Esc)"
	no.pressed.connect(_close_modal)
	buttons.add_child(no)

	for panel: Control in [_inventory, _shop, _confirm]:
		var center := CenterContainer.new()
		center.set_anchors_preset(Control.PRESET_FULL_RECT)
		center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(center)
		center.add_child(panel)
		panel.hide()

	_fade = ColorRect.new()
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_fade)


# --- updates ----------------------------------------------------------------

func _select(i: int) -> void:
	if GameState.fishing:
		return
	GameState.select(i)
	Sfx.play("select")


func _update_clock() -> void:
	_clock_label.text = "Day %d · %s %s" % [GameTime.day, GameTime.get_phase_name(), GameTime.get_time_string()]


func _update_gold() -> void:
	_gold_label.text = "%d Gold" % GameState.gold


func _update_energy() -> void:
	_energy_bar.value = GameState.energy
	var fill: StyleBoxFlat = _energy_bar.get_theme_stylebox("fill")
	var ratio := float(GameState.energy) / GameState.MAX_ENERGY
	fill.bg_color = Color("e04a3a").lerp(Color("6ccf4a"), ratio)


func _refresh_hotbar() -> void:
	for slot in _hotbar:
		slot.selected = slot.index == GameState.selected
		slot.queue_redraw()
	var id := GameState.selected_id()
	_item_label.text = ItemDB.get_item_name(id) if id != "" else ""
