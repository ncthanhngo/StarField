class_name JournalPanel
extends PanelContainer
## Game menu "Kỹ năng" tab (also K): skill levels, XP and professions on the left,
## achievements on the right.
## Rebuilt from Progress each time it opens.

const DIM := Color("8a7a66")
const LIST_HEIGHT := 190.0

var _skills: VBoxContainer
var _achievements: VBoxContainer


func _ready() -> void:
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 10)
	add_child(cols)
	_skills = _column(cols, "Kỹ năng", 230)
	var scroll := ScrollContainer.new() # 30+ achievements: scroll instead of growing the menu
	scroll.custom_minimum_size = Vector2(262, LIST_HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cols.add_child(scroll)
	_achievements = _column(scroll, "Thành tựu", 250)
	_achievements.add_theme_constant_override("separation", 1)


func open() -> void:
	for box in [_skills, _achievements]:
		for i in range(1, box.get_child_count()):
			box.get_child(i).queue_free()
	for id in SkillDB.SKILL_ORDER:
		_skills.add_child(_skill_row(id))
	var done := 0
	for a: Dictionary in SkillDB.ACHIEVEMENTS:
		var got := Progress.unlocked.has(a.id)
		done += 1 if got else 0
		var progress := "" if got else "  (%d/%d)" % [mini(Progress.stat_value(a.stat), a.goal), a.goal]
		_achievements.add_child(_label("%s %s — %s%s" % ["●" if got else "○", a.name, a.info, progress], 7,
			UiSkin.WOOD_DARK if got else DIM))
	(_achievements.get_child(0) as Label).text = "Thành tựu (%d/%d)" % [done, SkillDB.ACHIEVEMENTS.size()]


func _skill_row(id: String) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	var lv := Progress.level(id)
	var xp: int = Progress.xp[id]
	var next := "tối đa" if lv >= SkillDB.MAX_LEVEL else "%d/%d XP" % [xp, SkillDB.XP_TABLE[lv]]
	var row := HBoxContainer.new()
	var icon := TextureRect.new()
	icon.texture = ItemDB.get_icon(SkillDB.SKILLS[id].icon)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	row.add_child(icon)
	row.add_child(_label("%s  cấp %d  ·  %s" % [SkillDB.SKILLS[id].name, lv, next], 8, UiSkin.WOOD_DARK))
	box.add_child(row)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(170, 4)
	var floor_xp := 0 if lv == 0 else SkillDB.XP_TABLE[lv - 1]
	bar.max_value = 1.0
	bar.value = 1.0 if lv >= SkillDB.MAX_LEVEL else float(xp - floor_xp) / (SkillDB.XP_TABLE[lv] - floor_xp)
	box.add_child(bar)
	if id == "fishing":
		box.add_child(_label(FishingDB.summary(lv), 7, DIM))
	var owned: Array[String] = []
	for tier: int in SkillDB.PROFESSION_TIERS[id]:
		for p: String in SkillDB.PROFESSION_TIERS[id][tier]:
			if Progress.has(p):
				owned.append(SkillDB.PROFESSIONS[p].name)
	box.add_child(_label("Nghề: " + (", ".join(owned) if not owned.is_empty() else "chưa có (chọn ở cấp 5 và 10)"),
		7, DIM))
	return box


func _column(parent: Control, title: String, width: float) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(width, 0)
	box.add_theme_constant_override("separation", 3)
	parent.add_child(box)
	box.add_child(_label(title, 10, UiSkin.WOOD_DARK))
	return box


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(160, 0)
	return l
