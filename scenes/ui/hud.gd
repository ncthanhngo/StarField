class_name Hud
extends CanvasLayer
## HUD built in code with the wooden UiSkin: clock dial + gold (top right), energy gauge
## (bottom right), hotbar with tooltips, toasts, interaction prompt, catch popup,
## inventory, shop, confirm dialog and sleep fade.

const COIN_REGION := Rect2(0, 64, 16, 16) # coin in objects.png

## Alpha of a HUD panel the player walks behind (see_through).
const SEE_THROUGH := 0.3

var _root: Control
var _clock_label: Label
var _clock_panel: PanelContainer
var _time_label: Label
var _dial: HudWidgets.ClockDial
var _gold_label: Label
var _mail: HudWidgets.MailBadge
var _mail_count := -1 # letters in the mailbox last frame; -1 until the HUD first shows
var _toast_queue: Array[String] = [] # toasts waiting for the one on screen to go
var _energy: HudWidgets.EnergyGauge
var _health: HudWidgets.EnergyGauge
var _hotbar: Array[ItemSlot] = []
var _hotbar_panel: PanelContainer
var _tooltip: PanelContainer
var _tooltip_name: Label
var _tooltip_info: Label
var _tooltip_tween: Tween
var _hovered := -1
var _prompt_label: Label
var _toast: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _catch_popup: HudWidgets.CatchPopup
var _shown_gold := 0
var _fade: ColorRect
var _inventory: InventoryPanel
var _shop: ShopPanel
var _confirm: PanelContainer
var _journal: JournalPanel
var _choice: ChoicePanel
var _creator: CharacterCreator
var _dialogue: DialogueBox
var _game_status: Label
var _visit_banner: Label
var _menu: GameMenu
var _chest: ChestPanel
var _bundles: BundlePanel
var _lift: MineLiftPanel
var _ba_trao: BaTraoPanel
var _form: ApplicationForm # the opening's application (MQ00)
var _picture: PicturePanel
var _map: WorldMapPanel
## Where the player is for the map (M): set by main, returns [zone, fraction of the zone].
var locate: Callable
var _bus: BusRide
var _boss_bar: HudWidgets.BossBar
var _buff_row: HBoxContainer

## A floor was picked in the mine lift panel.
signal lift_chosen(floor_n: int)
## The bả trạo practice ended (finished or stopped): rounds passed in all.
signal ba_trao_done(rounds_passed: int)

## A villager's line (say) was closed.
signal dialogue_closed
var _confirm_label: Label
var _confirm_action: Callable
var _modal: Control


func _ready() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UiSkin.theme()
	add_child(_root)
	_build_top_bar()
	_build_hotbar()
	_build_messages()
	_build_panels()

	GameTime.time_changed.connect(func(_d: int, _h: int, _m: int) -> void:
		_update_clock()
		_refresh_buffs())
	GameState.inventory_changed.connect(_refresh_buffs)
	GameState.gold_changed.connect(func(_g: int) -> void: _update_gold())
	GameState.energy_changed.connect(func(_e: int, _m: int) -> void: _update_energy())
	GameState.health_changed.connect(func(h: int, m: int) -> void: _health.ratio = float(h) / m)
	GameState.inventory_changed.connect(_refresh_hotbar)
	GameState.selected_changed.connect(func(_i: int) -> void: _on_selected())
	GameState.notified.connect(toast)
	_shown_gold = GameState.gold
	_update_clock()
	_update_gold()
	_update_energy()
	_refresh_hotbar()


func _process(_delta: float) -> void:
	_dial.queue_redraw()
	_watch_mail()


## New letters (a friend's parcel, a reward that did not fit, the morning's post) show on
## the envelope by the gold; outside the night and the menus a toast says so too. The
## morning's own letters are told with the day's news (main._announce_day).
func _watch_mail() -> void:
	var n: int = Progress.mailbox.size()
	if n == _mail_count or not _clock_panel.visible:
		return
	if n > _mail_count and _mail_count >= 0 and not GameState.ui_open:
		toast(mail_text())
	_mail_count = n
	_mail.set_count(n)


## "Bạn có 2 thư mới trong hộp thư cạnh nhà." ("" when the mailbox is empty).
static func mail_text() -> String:
	var n: int = Progress.mailbox.size()
	if n == 0:
		return ""
	return "Bạn có %s mới trong hộp thư cạnh nhà." % ("thư" if n == 1 else "%d thư" % n)

func _unhandled_input(event: InputEvent) -> void:
	if _modal == _choice or _modal == _creator or _modal == _form:
		return # must pick an option
	if _modal != null:
		if event.is_action_pressed("ui_cancel") or (_modal == _menu and event.is_action_pressed("inventory")) \
				or (_modal == _menu and event.is_action_pressed("journal")) \
				or (_modal == _menu and event.is_action_pressed("quests")) \
				or (_modal == _map and event.is_action_pressed("world_map")) \
				or (_modal == _chest and event.is_action_pressed("interact")):
			_close_modal()
			get_viewport().set_input_as_handled()
		elif (_modal == _dialogue or _modal == _picture) and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")
				or event.is_action_pressed("use_tool")):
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
		open_menu("bag")
	elif event.is_action_pressed("journal"):
		open_journal()
	elif event.is_action_pressed("quests"):
		open_menu("quests")
	elif event.is_action_pressed("world_map"):
		open_map()
	else:
		return
	get_viewport().set_input_as_handled()


# --- public API ------------------------------------------------------------

## Shows `text` at the top; one already on screen stays its time first (2.2 s, cut short
## while more wait), so morning news and the like are read one after another.
func toast(text: String) -> void:
	if _toast_tween and _toast_tween.is_running() and _toast.modulate.a > 0.5:
		if text != _toast_label.text and not text in _toast_queue:
			_toast_queue.append(text)
			if _toast_queue.size() > 3: # a burst of notes: keep the latest few
				_toast_queue.pop_front()
		return
	_show_toast(text)


func _show_toast(text: String) -> void:
	_toast_label.text = text
	_toast.reset_size()
	_toast.position.x = roundf((_root.size.x - _toast.size.x) * 0.5)
	_toast.modulate.a = 1.0
	_toast.scale = Vector2(1.0, 0.6)
	_toast.pivot_offset = _toast.size * 0.5
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_toast_tween.tween_interval(2.2 if _toast_queue.is_empty() else 1.6)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.3 if not _toast_queue.is_empty() else 0.6)
	_toast_tween.finished.connect(func() -> void:
		if not _toast_queue.is_empty():
			_show_toast(_toast_queue.pop_front()))


## Celebration card for a landed fish.
func show_catch(id: String, size_cm: int, q := 0) -> void:
	_catch_popup.show_fish(id, size_cm, q)


func set_prompt(text: String) -> void:
	_prompt_label.text = text
	_prompt_label.visible = text != ""


func open_shop(shop_id := "seeds") -> void:
	_shop.open(shop_id)
	_open_modal(_shop)


func confirm(question: String, on_yes: Callable) -> void:
	_confirm_label.text = question
	_confirm_action = on_yes
	_open_modal(_confirm)


## Timer / score of a festival game ("" hides it).
func set_game_status(text: String) -> void:
	_game_status.text = text


## "Làng Vĩnh Hy của <tên>" while visiting, the open door while hosting ("" hides it).
func set_visit_banner(text: String) -> void:
	_visit_banner.text = text


## A question with buttons (no backing out: give a "leave" option). Await: the key picked.
func ask(title: String, text: String, options: Array) -> String:
	_choice.ask(title, text, options)
	_open_modal(_choice)
	var key: String = await _choice.chosen
	_close_modal()
	return key


func say(speaker: String, text: String) -> void:
	_dialogue.show_line(speaker, text)
	_open_modal(_dialogue)


## The game menu (E) on `tab`.
func open_menu(tab: String) -> void:
	_open_modal(_menu)
	_menu.open(tab)


## The đình's book of offerings.
func open_lift(here: int) -> void:
	_open_modal(_lift)
	_lift.open(here)


## The bả trạo practice (MQ37), from round `first_round`.
func open_ba_trao(first_round: int) -> void:
	_open_modal(_ba_trao)
	_ba_trao.open(first_round)


## The seine net pulled together (CoopNet): one round of the stroke lane. Await: strokes hit.
func pull_seine() -> int:
	_open_modal(_ba_trao)
	_ba_trao.open_once("Kéo lưới rùng cùng bạn", "Dô ta! Kéo lưới vào bờ, dô ta! Cá đầy khoang, dô ta!")
	var hits: int = await _ba_trao.pulled
	if _modal == _ba_trao:
		_close_modal()
	return hits


## The boss health bar along the top (hp < 0 hides it).
func set_boss_bar(boss_name: String, hp: int, max_hp: int) -> void:
	_boss_bar.visible = hp >= 0
	if hp >= 0:
		_boss_bar.set_boss(boss_name, hp, max_hp)


## Small icons of the food buffs running now, under the clock (tooltip: what and how long).
func _refresh_buffs() -> void:
	for c in _buff_row.get_children():
		c.queue_free()
	for kind: String in ItemDB.BUFFS:
		var amount := GameState.buff(kind)
		if amount <= 0:
			continue
		var icon := TextureRect.new()
		var tex := AtlasTexture.new()
		var idx: int = ItemDB.BUFFS[kind].icon
		tex.atlas = ItemDB.ICON_SHEET
		tex.region = Rect2((idx % 8) * 16, (idx / 8) * 16, 16, 16)
		icon.texture = tex
		icon.mouse_filter = Control.MOUSE_FILTER_PASS
		var left := GameState.buff_minutes_left(kind)
		icon.tooltip_text = "%s +%d%s · còn %d:%02d" % [ItemDB.BUFFS[kind].name, amount, ItemDB.BUFFS[kind].unit,
			left / 60, left % 60]
		_buff_row.add_child(icon)


func open_bundles() -> void:
	_open_modal(_bundles)
	_bundles.open()


func open_chest(placeables: Placeables, cell: Vector2i) -> void:
	_open_modal(_chest)
	_chest.open(placeables, cell)


## The valley map with the player's place on it (M).
func open_map() -> void:
	var where: Array = locate.call() if locate.is_valid() else ["", Vector2(0.5, 0.5)]
	_map.open(where[0], where[1])
	_open_modal(_map)


func open_journal() -> void:
	open_menu("skills")


## Title screen over the farm. `save_info` describes the saved game ("" = none).
## Await: true = continue the save, false = new game.
func show_title(save_info: String) -> bool:
	var options := [["new", "Chơi mới", "Bản lưu cũ chỉ bị ghi đè khi bạn ngủ đêm đầu tiên." if save_info != "" else ""]]
	if save_info != "":
		options.push_front(["continue", "Chơi tiếp", save_info])
	_choice.ask("Nông Trại Bến Sông", "Một mảnh đất ven sông đang chờ bạn.", options)
	_open_modal(_choice)
	var key: String = await _choice.chosen
	_close_modal()
	return key == "continue"


## The character screen of a new game. Await: the picked look (LookDB).
## The opening's application form (MQ00). Await: the player's name.
func fill_application() -> String:
	_form.open()
	_open_modal(_form)
	var picked: String = await _form.done
	_close_modal()
	return picked


## A picture held up close (the postcard), closed like a dialogue line (dialogue_closed).
func show_picture(tex: Texture2D, caption: String) -> void:
	_picture.open(tex, caption)
	_open_modal(_picture)


## The farming HUD (clock and gold, buffs, energy, hotbar): hidden through the opening in Hà Nội.
func show_farm_hud(on: bool) -> void:
	for n: Control in [_clock_panel, _buff_row, _energy, _hotbar_panel]:
		n.visible = on


## The coach ride behind the opening's last lines.
func show_bus_ride(on: bool) -> void:
	_bus.visible = on


func create_character(start: Dictionary, heading := "Tạo nhân vật") -> Dictionary:
	_creator.open(start, heading)
	_open_modal(_creator)
	var picked: Dictionary = await _creator.done
	_close_modal()
	return picked


## Asks which profession to take at `level` of `skill`. Await: the profession id.
func choose_profession(skill: String, level: int) -> String:
	var options: Array = []
	for p: String in SkillDB.PROFESSION_TIERS[skill][level]:
		options.append([p, SkillDB.PROFESSIONS[p].name, SkillDB.PROFESSIONS[p].info])
	_choice.ask("%s cấp %d!" % [SkillDB.SKILLS[skill].name, level], "Chọn một nghề (đổi lại được ở đình làng, %dG):" % SkillDB.RESPEC_PRICE, options)
	_open_modal(_choice)
	var key: String = await _choice.chosen
	_close_modal()
	return key


## Fades the screen to black (true) or back (false). Await the returned signal.
func fade(to_black: bool, secs := 0.6) -> Signal:
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0 if to_black else 0.0, secs)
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
	var was := _modal
	_modal.hide()
	_modal = null
	GameState.ui_open = false
	if was == _dialogue or was == _picture:
		dialogue_closed.emit()


func _confirm_yes() -> void:
	_close_modal()
	if _confirm_action.is_valid():
		_confirm_action.call()


# --- building ---------------------------------------------------------------

func _build_top_bar() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN # wider text grows it to the left
	panel.offset_left = -124
	panel.offset_right = -4
	panel.offset_top = 4
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(panel)
	_clock_panel = panel
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	panel.add_child(box)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 4)
	box.add_child(top)
	_dial = HudWidgets.ClockDial.new()
	top.add_child(_dial)
	var texts := VBoxContainer.new()
	texts.add_theme_constant_override("separation", -2)
	top.add_child(texts)
	_clock_label = Label.new()
	_clock_label.add_theme_font_size_override("font_size", UiSkin.FONT)
	texts.add_child(_clock_label)
	_time_label = Label.new()
	_time_label.add_theme_font_size_override("font_size", UiSkin.FONT_BIG)
	texts.add_child(_time_label)
	var gold_row := HBoxContainer.new()
	gold_row.alignment = BoxContainer.ALIGNMENT_END
	box.add_child(gold_row)
	var coin := TextureRect.new()
	var coin_tex := AtlasTexture.new()
	coin_tex.atlas = preload("res://assets/sprites/objects.png")
	coin_tex.region = COIN_REGION
	coin.texture = coin_tex
	gold_row.add_child(coin)
	_gold_label = Label.new()
	_gold_label.add_theme_font_size_override("font_size", UiSkin.FONT_BIG)
	gold_row.add_child(_gold_label)
	var mail_row := HBoxContainer.new()
	mail_row.alignment = BoxContainer.ALIGNMENT_END
	box.add_child(mail_row)
	_mail = HudWidgets.MailBadge.new()
	_mail.visible = false
	mail_row.add_child(_mail)
	_buff_row = HBoxContainer.new()
	_buff_row.alignment = BoxContainer.ALIGNMENT_END
	_buff_row.add_theme_constant_override("separation", 1)
	box.add_child(_buff_row)

	_boss_bar = HudWidgets.BossBar.new()
	_boss_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_boss_bar.position = Vector2(-HudWidgets.BossBar.WIDTH * 0.5, 4)
	_boss_bar.visible = false
	_root.add_child(_boss_bar)

	# Inside the ERP its chat button sits over the page's bottom-right corner: the gauges
	# stand clear above it there.
	var above_chat := 64.0 if Backend.hosted else 0.0
	_energy = HudWidgets.EnergyGauge.new()
	_energy.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_energy.position = Vector2(-22, -82 - above_chat)
	_root.add_child(_energy)
	_health = HudWidgets.EnergyGauge.new()
	_health.health = true
	_health.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_health.position = Vector2(-40, -82 - above_chat)
	_health.visible = false
	_root.add_child(_health)


func _build_hotbar() -> void:
	_hotbar_panel = PanelContainer.new()
	_hotbar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hotbar_panel)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 2)
	_hotbar_panel.add_child(bar)
	for i in GameState.HOTBAR_SIZE:
		var slot := ItemSlot.new(i)
		slot.hotkey = str(i + 1)
		slot.clicked.connect(_select)
		slot.hovered.connect(_on_slot_hovered)
		bar.add_child(slot)
		_hotbar.append(slot)
	_root.resized.connect(_layout_hotbar)
	_layout_hotbar.call_deferred()

	_tooltip = PanelContainer.new()
	_tooltip.add_theme_stylebox_override("panel", UiSkin.panel())
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_tooltip)
	var tbox := VBoxContainer.new()
	tbox.add_theme_constant_override("separation", -2)
	_tooltip.add_child(tbox)
	_tooltip_name = Label.new()
	_tooltip_name.add_theme_font_size_override("font_size", UiSkin.FONT)
	tbox.add_child(_tooltip_name)
	_tooltip_info = Label.new()
	_tooltip_info.add_theme_font_size_override("font_size", UiSkin.FONT)
	_tooltip_info.add_theme_color_override("font_color", UiSkin.WOOD_DARK)
	tbox.add_child(_tooltip_info)
	_tooltip.modulate.a = 0.0


## Keeps the hotbar centred at the bottom whatever the window size.
func _layout_hotbar() -> void:
	_hotbar_panel.reset_size()
	_hotbar_panel.position = ((_root.size - _hotbar_panel.size) * Vector2(0.5, 1.0) - Vector2(0, 3)).round()
	if _toast != null:
		_toast.position.x = roundf((_root.size.x - _toast.size.x) * 0.5)


func _build_messages() -> void:
	_prompt_label = _make_centered_label(-ItemSlot.SLOT_SIZE.y - 34)
	_prompt_label.add_theme_color_override("font_color", Color("ffe38a"))
	set_prompt("")
	_toast = PanelContainer.new()
	_toast.position = Vector2(0, 40)
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.modulate.a = 0.0
	_root.add_child(_toast)
	_toast_label = Label.new()
	_toast_label.add_theme_font_size_override("font_size", UiSkin.FONT)
	_toast.add_child(_toast_label)
	_game_status = Label.new()
	_game_status.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_game_status.offset_left = -150
	_game_status.offset_right = 150
	_game_status.offset_top = 8
	_game_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_game_status.add_theme_font_size_override("font_size", UiSkin.FONT)
	_visit_banner = Label.new()
	_visit_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_visit_banner.offset_left = -150
	_visit_banner.offset_right = 150
	_visit_banner.offset_top = 22
	_visit_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_visit_banner.add_theme_font_size_override("font_size", UiSkin.FONT)
	_visit_banner.add_theme_constant_override("outline_size", 3)
	_visit_banner.add_theme_color_override("font_outline_color", Color("2a1a0e"))
	_visit_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_game_status.add_theme_color_override("font_color", Color("ffe38a"))
	_game_status.add_theme_color_override("font_outline_color", Color("2a1a10"))
	_game_status.add_theme_constant_override("outline_size", 4)
	_root.add_child(_game_status)
	_root.add_child(_visit_banner)

	_catch_popup = HudWidgets.CatchPopup.new()
	_root.add_child(_catch_popup)


func _make_centered_label(y_from_bottom: float) -> Label:
	var l := Label.new()
	l.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(-150, y_from_bottom)
	l.size = Vector2(300, 14)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", UiSkin.OUTLINE)
	l.add_theme_color_override("font_color", UiSkin.CREAM)
	_root.add_child(l)
	return l


func _build_panels() -> void:
	_choice = ChoicePanel.new()
	_creator = CharacterCreator.new()
	_dialogue = DialogueBox.new()
	_menu = GameMenu.new()
	_menu.close_requested.connect(_close_modal)
	_chest = ChestPanel.new()
	_bundles = BundlePanel.new()
	_lift = MineLiftPanel.new()
	_lift.chosen.connect(func(n: int) -> void:
		_close_modal()
		lift_chosen.emit(n))
	_form = ApplicationForm.new()
	_picture = PicturePanel.new()
	_map = WorldMapPanel.new()
	_bus = BusRide.new()
	_root.add_child(_bus) # under the panels: the lines play over the ride
	_ba_trao = BaTraoPanel.new()
	_ba_trao.finished.connect(func(n: int) -> void:
		_close_modal()
		ba_trao_done.emit(n))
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
	yes.text = "Có (X)"
	yes.pressed.connect(_confirm_yes)
	buttons.add_child(yes)
	var no := Button.new()
	no.text = "Không (Esc)"
	no.pressed.connect(_close_modal)
	buttons.add_child(no)

	for panel: Control in [_menu, _shop, _confirm, _choice, _creator, _dialogue, _chest, _bundles, _lift, _ba_trao, _form, _picture, _map]:
		var center := CenterContainer.new()
		center.set_anchors_preset(Control.PRESET_FULL_RECT)
		center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(center)
		center.add_child(panel)
		panel.hide()
	_inventory = _menu.pages.bag
	_journal = _menu.pages.skills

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
	_clock_label.text = "%s %d · %s · %s" % [GameTime.season_name(), GameTime.day_of_season(),
		GameTime.get_phase_name(), GameTime.weather_name()]
	_time_label.text = GameTime.get_time_string()
	_dial.queue_redraw()


## Gold counts up/down to the new value instead of jumping.
func _update_gold() -> void:
	var tw := create_tween()
	tw.tween_method(_set_gold_text, _shown_gold, GameState.gold, 0.4)
	_shown_gold = GameState.gold
	if is_instance_valid(_gold_label):
		_gold_label.pivot_offset = _gold_label.size * 0.5
		_gold_label.scale = Vector2(1.25, 1.25)
		tw.parallel().tween_property(_gold_label, "scale", Vector2.ONE, 0.25)


func _set_gold_text(value: int) -> void:
	_gold_label.text = "%d G" % value


## The health bar shows in the mine and whenever the player is hurt.
## The clock panel and the hotbar go see-through while the player (`body`, a rect in
## screen coordinates) is behind them, so the road under them stays readable.
func see_through(body: Rect2) -> void:
	for c: Control in [_clock_panel, _hotbar_panel]:
		var a := SEE_THROUGH if c.get_global_rect().intersects(body) else 1.0
		c.modulate.a = move_toward(c.modulate.a, a, 0.1)


func show_health(on: bool) -> void:
	_health.visible = on


func _update_energy() -> void:
	_energy.ratio = float(GameState.energy) / GameState.MAX_ENERGY


func _refresh_hotbar() -> void:
	for slot in _hotbar:
		slot.selected = slot.index == GameState.selected
		slot.queue_redraw()
	_update_tooltip()


func _on_selected() -> void:
	_refresh_hotbar()
	# Briefly show what was picked, even without hovering.
	_show_tooltip_for(GameState.selected, 1.4)


func _on_slot_hovered(i: int, inside: bool) -> void:
	_hovered = i if inside else -1
	_update_tooltip()


func _update_tooltip() -> void:
	if _hovered >= 0:
		_show_tooltip_for(_hovered, 0.0)
	elif _tooltip_tween == null or not _tooltip_tween.is_running():
		_tooltip.modulate.a = 0.0


## Shows name and sell price of slot `i` above it; hide_after > 0 fades it out later.
func _show_tooltip_for(i: int, hide_after: float) -> void:
	var s: Variant = GameState.get_slot(i)
	if s == null:
		_tooltip.modulate.a = 0.0
		return
	var id: String = s.id
	var q := GameState.q_of(s)
	_tooltip_name.text = ItemDB.quality_name(id, q)
	if q > 0:
		_tooltip_name.add_theme_color_override("font_color", ItemDB.QUALITY_COLORS[q])
	else:
		_tooltip_name.remove_theme_color_override("font_color")
	var price := ItemDB.sell_price(id, q)
	match ItemDB.get_type(id):
		ItemDB.TYPE_TOOL:
			var gear := ItemDB.gear_text(id)
			if gear == "":
				gear = ItemDB.tool_text(id)
			_tooltip_info.text = gear if gear != "" else "Công cụ"
		ItemDB.TYPE_FOOD:
			_tooltip_info.text = ItemDB.food_text(id) + " · bán %d G" % price
		ItemDB.TYPE_SEED:
			_tooltip_info.text = "Hạt giống · bán %d G" % price
		_:
			_tooltip_info.text = "Giá bán: %d G" % price
			var info: String = ItemDB.get_item(id).get("info", "")
			if info != "":
				_tooltip_info.text += "\n" + info # what it is for (corn to the mill, the copper hook)
	_tooltip.reset_size()
	var slot := _hotbar[i]
	_tooltip.global_position = Vector2(slot.global_position.x + slot.size.x * 0.5 - _tooltip.size.x * 0.5,
		_hotbar_panel.global_position.y - _tooltip.size.y - 2).round()
	_tooltip.modulate.a = 1.0
	if _tooltip_tween:
		_tooltip_tween.kill()
	if hide_after > 0.0:
		_tooltip_tween = create_tween()
		_tooltip_tween.tween_interval(hide_after)
		_tooltip_tween.tween_property(_tooltip, "modulate:a", 0.0, 0.3)
