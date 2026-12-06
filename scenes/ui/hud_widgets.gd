class_name HudWidgets
extends RefCounted
## Small custom-drawn HUD pieces: the sun/moon dial, the vertical energy gauge
## and the "fish caught" popup.


## Half-dial: the sun travels across by day, the moon at night.
class ClockDial:
	extends Control

	func _init() -> void:
		custom_minimum_size = Vector2(34, 18)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var h := GameTime.get_day_hour()
		var center := Vector2(size.x * 0.5, size.y - 1)
		var r := size.x * 0.5 - 2
		var night := h >= 19.0 or h < 6.0
		var sky := Color("7ec8ff") if not night else Color("2c3a6b")
		if h >= 17.0 and h < 19.0:
			sky = Color("ffb36a")
		draw_circle(center, r + 1, UiSkin.OUTLINE)
		draw_circle(center, r, sky)
		draw_rect(Rect2(0, center.y, size.x, 4), UiSkin.WOOD) # hide the lower half
		draw_line(Vector2(center.x - r - 1, center.y), Vector2(center.x + r + 1, center.y), UiSkin.OUTLINE, 1.0)
		# Day runs 6:00 -> 19:00 left to right; night 19:00 -> 26:00.
		var t := clampf((h - 6.0) / 13.0, 0.0, 1.0) if not night else clampf((h - 19.0) / 7.0, 0.0, 1.0)
		var a := PI + t * PI
		var body := center + Vector2(cos(a), sin(a)) * (r - 4)
		if night:
			draw_circle(body, 3.0, Color("f4f1d8"))
			draw_circle(body + Vector2(1.5, -1), 2.4, sky)
		else:
			draw_circle(body, 3.5, Color("ffe066"))
			draw_circle(body, 2.0, Color("fff6c0"))


## Vertical energy bar with an "E" cap, like a stamina meter; with `health` set, the
## red "H" health bar beside it.
class EnergyGauge:
	extends Control

	var health := false
	var ratio := 1.0:
		set(v):
			if v < ratio:
				_flash = 1.0
			ratio = v
			queue_redraw()
	var _flash := 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(16, 76)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		if _flash > 0.0:
			_flash = maxf(_flash - delta * 3.0, 0.0)
			queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, UiSkin.OUTLINE)
		draw_rect(r.grow(-1), UiSkin.WOOD)
		draw_rect(Rect2(1, 1, size.x - 2, 1), UiSkin.WOOD_LIGHT)
		var font := get_theme_default_font()
		var letter := "H" if health else "E"
		draw_string_outline(font, Vector2(4, 11), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, UiSkin.FONT, 3, UiSkin.OUTLINE)
		draw_string(font, Vector2(4, 11), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, UiSkin.FONT, UiSkin.GOLD)
		var well := Rect2(4, 14, size.x - 8, size.y - 18)
		draw_rect(well, Color("2a1a0e"))
		var fill_h := roundf(well.size.y * maxf(ratio, 0.0))
		var col := Color("e04a3a").lerp(Color("f2c94c"), clampf(ratio * 2.0, 0.0, 1.0)) \
			.lerp(Color("6ccf4a"), clampf(ratio * 2.0 - 1.0, 0.0, 1.0))
		if health:
			col = Color("8a1a1a").lerp(Color("e8403a"), clampf(ratio, 0.0, 1.0))
		col = col.lerp(Color.WHITE, _flash * 0.6)
		var fill := Rect2(well.position.x, well.end.y - fill_h, well.size.x, fill_h)
		draw_rect(fill, col)
		draw_rect(Rect2(fill.position, Vector2(2, fill.size.y)), col.lightened(0.3))


## Celebration card: fish icon, name, length and rarity; pops in and fades out.
class CatchPopup:
	extends PanelContainer

	var _icon := TextureRect.new()
	var _name := Label.new()
	var _size := Label.new()
	var _rarity := Label.new()
	var _tween: Tween

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var box := VBoxContainer.new()
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_theme_constant_override("separation", 0)
		add_child(box)
		var title := Label.new()
		title.text = "Bắt được cá!"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", UiSkin.FONT)
		title.add_theme_color_override("font_color", UiSkin.WOOD_DARK)
		box.add_child(title)
		_icon.custom_minimum_size = Vector2(48, 48)
		_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		box.add_child(_icon)
		for l in [_name, _size, _rarity]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			box.add_child(l)
		_name.add_theme_font_size_override("font_size", UiSkin.FONT)
		_size.add_theme_font_size_override("font_size", UiSkin.FONT)
		_rarity.add_theme_font_size_override("font_size", UiSkin.FONT)
		_rarity.add_theme_constant_override("outline_size", 3)
		_rarity.add_theme_color_override("font_outline_color", UiSkin.OUTLINE)
		visible = false

	func show_fish(id: String, size_cm: int) -> void:
		var fish := ItemDB.get_fish(id)
		var rarity: int = fish.get("rarity", 0)
		_icon.texture = ItemDB.get_icon(id)
		_name.text = ItemDB.get_item_name(id)
		_size.text = "Dài %d cm · nặng %.1f kg · %d Gold" % [size_cm, ItemDB.fish_weight_kg(size_cm), ItemDB.sell_price(id)]
		_rarity.text = "★".repeat(rarity + 1) + " " + ItemDB.RARITY_NAMES[rarity]
		_rarity.add_theme_color_override("font_color", ItemDB.RARITY_COLORS[rarity])
		visible = true
		pivot_offset = size * 0.5
		scale = Vector2(0.3, 0.3)
		modulate.a = 1.0
		if _tween:
			_tween.kill()
		_tween = create_tween()
		_tween.tween_property(self, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_tween.tween_interval(2.4)
		_tween.tween_property(self, "modulate:a", 0.0, 0.4)
		_tween.tween_callback(hide)
