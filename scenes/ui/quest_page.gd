class_name QuestPage
extends PanelContainer
## Game menu "Nhiệm vụ" tab (also opened with Q): the story chapter being played and its tasks on the left
## (or when the next chapter opens), the chapters done and the goals open any time on the right.
## Rebuilt from Progress each time it opens.

const DIM := Color("8a7a66")

var _story: VBoxContainer
var _asked := false # the group board was read once for this menu
var _side: VBoxContainer


func _ready() -> void:
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 10)
	add_child(cols)
	var scroll := ScrollContainer.new() # tasks plus the side goals: scroll instead of growing the menu
	scroll.custom_minimum_size = Vector2(262, JournalPanel.LIST_HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cols.add_child(scroll)
	_story = _column(scroll, "Cốt truyện", 250)
	_side = _column(cols, "Các chương", 240)


func open() -> void:
	for box in [_story, _side]:
		for i in range(1, box.get_child_count()):
			box.get_child(i).queue_free()
	var n := Progress.current_chapter()
	if n > 0:
		_chapter(n)
	elif Progress.story_done() and Progress.ending_day > 0:
		_story.add_child(_label("Đã xong cốt truyện: hai năm bên sông. Trang trại vẫn là của bạn, cứ chơi tiếp!",
			UiSkin.WOOD_DARK))
		_award_lines()
	elif Progress.story_done():
		_story.add_child(_label("Đã xong cả %d chương. Cuối Đông làng bình bầu nông hộ tiêu biểu, Tết năm 3 cả làng tới chơi." %
			ProgressionDB.count(), UiSkin.WOOD_DARK))
		_award_lines()
	else:
		var next := Progress.next_chapter()
		var opens := maxi(ProgressionDB.season_start(next), GameTime.day + 1)
		_story.add_child(_label("Chương %d: %s" % [next, ProgressionDB.chapter(next).name], UiSkin.WOOD_DARK))
		_story.add_child(_label("Mở vào sáng %s, có thư báo." % ProgressionDB.date_of(opens), DIM))
	var left := Progress.side_tasks_left()
	if not left.is_empty():
		_story.add_child(_label("Việc còn dở từ chương trước:", UiSkin.WOOD_DARK))
		for t: Dictionary in left:
			_task(t)
	_tracking()
	_shared()
	_story.add_child(_label("Đã chơi %d giờ %02d phút." % [int(Progress.playtime) / 3600, int(Progress.playtime) / 60 % 60], DIM))
	_story.add_child(_label("Việc làm bất cứ lúc nào:", UiSkin.WOOD_DARK))
	for g in ProgressionDB.SIDE_GOALS:
		_story.add_child(_label("· " + g, DIM))
	for i in range(1, ProgressionDB.count() + 1):
		var c := ProgressionDB.chapter(i)
		var state := "xong" if Progress.chapter_done.has(i) else ("đang làm" if Progress.chapter_open.has(i)
			else "từ %s" % ProgressionDB.date_of(ProgressionDB.season_start(i)))
		_side.add_child(_label("%s %d. %s (%s)" % ["●" if Progress.chapter_done.has(i) else "○", i, c.name, state],
			UiSkin.WOOD_DARK if Progress.chapter_open.has(i) else DIM))


## Long threads running across the seasons (story TR1...).
func _tracking() -> void:
	_story.add_child(_label("Theo dõi:", UiSkin.WOOD_DARK))
	_story.add_child(_label("Công trình của làng %d/%d · Đàn dơi cấp %d/%d" % [mini(Progress.projects.size(), ProjectDB.TOTAL),
		ProjectDB.TOTAL, Progress.colony.level, ColonyDB.MAX_LEVEL], UiSkin.WOOD_DARK))
	_story.add_child(_label("    " + ColonyDB.PERKS[Progress.colony.level], DIM))
	if Progress.stat_value("grandfather_cleared") > 0:
		_story.add_child(_label("Minh oan cho ông Bảy: xong. Cả làng đã thắp hương trên mộ ông.", UiSkin.WOOD_DARK))
	elif Progress.stat_value("luc_story") > 0:
		var clue := "tìm bằng chứng dưới mỏ"
		if Progress.memories.has("notebook_2"):
			clue = "lời ông tự ghi chưa đủ làm bằng chứng; cần giấy tờ có chữ ký"
		if Progress.memories.has("letter"):
			clue = "bản vẽ gốc ở chỗ sâu nhất (tầng 120)"
		if Progress.stat_value("blueprint_found") > 0:
			clue = "đưa bản vẽ cho Bà Thào"
		_story.add_child(_label("Minh oan cho ông Bảy: " + clue + ".", UiSkin.WOOD_DARK))
	if Progress.stat_value("ca_ong_seen") > 0:
		_story.add_child(_label("Biển sống lại: rạn cấp %d/%d · %s cá heo · %s Con của Ông về biển" % [
			Progress.story.reef, Progress.reef_max(), "●" if Progress.stat_value("dolphins_seen") > 0 else "○",
			"●" if Progress.stat_value("whale_saved") > 0 else "○"], UiSkin.WOOD_DARK))
		if Progress.projects.has("ran"):
			var season := (GameTime.day - 1) / GameTime.DAYS_PER_SEASON
			_story.add_child(_label("    Mùa này %s: 50 đá + 10 quặng sắt ở rạn Bãi Nam" % [
				"đã thả" if Progress.story.reef_season == season else "chưa thả"], DIM))
	_story.add_child(_label("Ký ức gia đình %d/%d" % [Progress.memories.size(), MemoryDB.count()], UiSkin.WOOD_DARK))
	for m: Dictionary in MemoryDB.MEMORIES:
		if Progress.memories.has(m.id):
			_story.add_child(_label("    ● " + m.title, DIM))
		elif GameState.count_of(m.item) > 0 and m.item != "":
			_story.add_child(_label("    ○ Có %s: đem cho người biết nó xem" % ItemDB.get_item_name(m.item), DIM))


## "Nhiệm vụ chung" of the Về Làng group (from the last board read; read again in the background).
func _shared() -> void:
	if not VillageNet.ready_to_use():
		return
	if VillageNet.last.is_empty() and not _asked:
		_asked = true
		_read_board()
	_story.add_child(_label("Nhiệm vụ chung (nhóm Về Làng):", UiSkin.WOOD_DARK))
	var rows := VillageNet.entries()
	if rows.is_empty():
		_story.add_child(_label("    Xem ở bảng Mạng lưới Về Làng, đình làng.", DIM))
	for e: Dictionary in rows:
		if e.open:
			_story.add_child(_label("    %s %s: %d/%d · bạn góp %d" % ["●" if e.total >= e.goal else "○", e.quest.name,
				mini(e.total, e.goal), e.goal, e.mine], DIM))


func _read_board() -> void:
	await VillageNet.refresh()
	if is_visible_in_tree():
		open()


## The certificate so far and how the farm would score in the year-end vote today.
func _award_lines() -> void:
	if Progress.award > 0:
		_story.add_child(_label("Giấy khen: " + ProgressionDB.AWARD_NAMES[Progress.award], UiSkin.WOOD_DARK))
	if Progress.award >= 4:
		return
	var parts: Array = Progress.award_score()
	_story.add_child(_label("Điểm bình bầu nếu tính hôm nay (%d/100):" % parts[-1][1], DIM))
	for p: Array in parts.slice(0, -1):
		_story.add_child(_label("· %s: %d" % [p[0], p[1]], DIM))


func _chapter(n: int) -> void:
	var c := ProgressionDB.chapter(n)
	_story.add_child(_label("Chương %d: %s" % [n, c.name], UiSkin.WOOD_DARK))
	for t: Dictionary in c.tasks:
		_task(t)
	_story.add_child(_label("Quà cả chương: " + Progress.reward_text(c.reward), DIM))


## One task: done or not, its progress, "(phụ)" for a side task, and its reward.
func _task(t: Dictionary) -> void:
	var done := Progress.task_done(t)
	var progress := ""
	if not done and t.has("stat"):
		progress = "  (%d/%d)" % [mini(Progress.stat_value(t.stat), t.goal), t.goal]
	elif not done:
		progress = "  (có %d)" % mini(GameState.count_of(t.give[0]), t.give[1])
	var tag := ("%s · " % t.mq) if t.has("mq") else ""
	_story.add_child(_label("%s %s%s%s%s" % ["●" if done else "○", tag, t.text, progress, " (phụ)" if t.get("side", false) else ""],
		UiSkin.WOOD_DARK if done else DIM))
	if t.id == "bats_1" and not done:
		_story.add_child(_label("    Bước tiếp: " + Progress.bat_hint(), UiSkin.WOOD_DARK))
	if t.has("reward"):
		_story.add_child(_label("    Quà: %s%s" % [Progress.reward_text(t.reward),
			" (đã nhận)" if Progress.task_rewarded.has(t.id) else ""], DIM))


func _column(parent: Control, title: String, width: float) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(width, 0)
	box.add_theme_constant_override("separation", 2)
	parent.add_child(box)
	box.add_child(_label(title, UiSkin.WOOD_DARK))
	return box


func _label(text: String, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", UiSkin.FONT)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(160, 0)
	return l
