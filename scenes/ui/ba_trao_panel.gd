class_name BaTraoPanel
extends PanelContainer
## The bả trạo practice (BaTrao): the round's verse, a lane where oar strokes slide from the
## right to the line on the left, and the strokes hit so far. Press the action button ([C] or
## the tool key) as a stroke reaches the line. After each round a short result; then the next
## round, or the same one again if it was not passed. Esc stops (rounds passed stay passed).

signal finished(rounds_passed: int) # the round index reached: how many rounds are passed in all
## One round only (open_once, the seine net pulled together): the strokes hit.
signal pulled(hits: int)

const LANE := Vector2(220, 24)
const SPEED := 70.0 # px per second the strokes slide
const PAUSE := 1.4 # seconds the round's result stays up
const LINE_X := 24.0
const OAR := Color("b0683c")
const OAR_HIT := Color("f2c230")
const OAR_MISS := Color("5e5468")
const WATER := Color("2f8798")
const FOAM := Color("bfe8e6")

var song: BaTrao
var _t := 0.0
var _pause := 0.0
var _results: Array[int] = [] # per stroke: 0 waiting, 1 hit, -1 missed
var _verse: Label
var _status: Label
var _lane: Control
var _title: Label
var _once := false
var _once_verse := ""


func _ready() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", UiSkin.FONT)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_verse = Label.new()
	_verse.add_theme_font_size_override("font_size", UiSkin.FONT)
	_verse.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_verse.custom_minimum_size = Vector2(LANE.x, 0)
	box.add_child(_verse)
	_lane = Control.new()
	_lane.custom_minimum_size = LANE
	_lane.draw.connect(_draw_lane)
	box.add_child(_lane)
	_status = Label.new()
	_status.add_theme_font_size_override("font_size", UiSkin.FONT)
	box.add_child(_status)
	var hint := Label.new()
	hint.text = "Bấm [C] khi mái chèo chạm vạch · Esc để nghỉ"
	hint.add_theme_font_size_override("font_size", UiSkin.FONT)
	box.add_child(hint)
	set_process(false)


## Starts at round `first_round` (the rounds already passed).
func open(first_round: int) -> void:
	_once = false
	_title.text = "Tập hát bả trạo cùng lũ trẻ"
	song = BaTrao.new(first_round)
	_start_round()
	set_process(true)


## A single round under `title` with `verse` (the seine net): `pulled` gives the strokes hit.
func open_once(title: String, verse: String) -> void:
	_once = true
	_once_verse = verse
	_title.text = title
	song = BaTrao.new(0)
	_start_round()
	set_process(true)


func _start_round() -> void:
	_t = 0.0
	_pause = 0.0
	_results.clear()
	_results.resize(BaTrao.BEATS)
	_results.fill(0)
	_verse.text = _once_verse if _once else BaTrao.VERSES[song.round_index]
	_show_status()


func _process(delta: float) -> void:
	if _pause > 0.0:
		_pause -= delta
		if _pause <= 0.0:
			if _once:
				_stop()
			elif song.next_round():
				_start_round()
			else:
				_stop()
		return
	_t += delta
	var before := song.judged
	song.update(_t)
	for i in range(before, song.judged):
		_results[i] = -1
	if song.round_over():
		_end_round()
	_lane.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or song == null or _pause > 0.0:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("use_tool") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		var i := song.judged
		if song.press(_t):
			_results[i] = 1
			Sfx.play("pick")
		_show_status()
		if song.round_over():
			_end_round()


func _end_round() -> void:
	_pause = PAUSE
	if _once:
		_status.text = "Trúng %d/%d nhịp kéo." % [song.hits, BaTrao.BEATS]
	else:
		_status.text = "Lượt %d: %d/%d nhịp. %s" % [song.round_index + 1, song.hits, BaTrao.BEATS,
			"Đạt! Lũ trẻ hò theo rộn ràng." if song.passed() else "Chưa đều, hát lại lượt này nhé."]
	Sfx.play("coin" if song.passed() else "error")


func _show_status() -> void:
	if _once:
		_status.text = "Trúng %d/%d nhịp kéo" % [song.hits, BaTrao.BEATS]
		return
	_status.text = "Lượt %d/%d · trúng %d/%d nhịp (cần %d)" % [song.round_index + 1, BaTrao.ROUNDS, song.hits,
		BaTrao.BEATS, BaTrao.PASS]


## Closing early (Esc, through the HUD) or after the last round: reports the rounds passed.
func _stop() -> void:
	set_process(false)
	_report()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not visible and is_processing():
		set_process(false)
		_report()


func _report() -> void:
	if _once:
		_once = false
		pulled.emit(song.hits if song != null else 0)
	else:
		finished.emit(song.round_index if song != null else 0)


func _draw_lane() -> void:
	_lane.draw_rect(Rect2(Vector2.ZERO, LANE), WATER)
	for x in range(6, int(LANE.x), 18):
		_lane.draw_line(Vector2(x, LANE.y - 4), Vector2(x + 6, LANE.y - 4), FOAM, 1.0)
	_lane.draw_line(Vector2(LINE_X, 2), Vector2(LINE_X, LANE.y - 2), FOAM, 2.0)
	if song == null:
		return
	var times := BaTrao.beat_times(song.round_index)
	for i in times.size():
		var x := LINE_X + (times[i] - _t) * SPEED
		if x < 0.0 or x > LANE.x:
			continue
		var c := OAR if _results[i] == 0 else OAR_HIT if _results[i] == 1 else OAR_MISS
		_lane.draw_line(Vector2(x - 3, 4), Vector2(x + 3, LANE.y - 6), c, 3.0) # an oar blade, dipped
		_lane.draw_rect(Rect2(x + 1, LANE.y - 9, 5, 4), c)
