class_name FestivalGames
extends Node
## The activities of the town's festivals (TownDB.FESTIVALS[*].game):
## - bau_cua (Tết): bet at the stall on one of six pictures, three dice.
## - nets (Ra Khơi): pick up the fish that flop out of the nets on the square.
## - hunt (Thanh Minh): find the bánh trôi hidden around town before time runs out.
## - kite (Hội Diều): run into the gusts on the square to lift the kite higher.
## - bugs (Đoan Ngọ): catch the caterpillars that crawl out on the square.
## - riddles (Trung Thu): answer the riddle on each lantern.
## - hoa_dang (Rằm Tháng Giêng, Vu Lan): release paper lotus lanterns on the water at night.
## - carp (Ông Táo): release carp at the fountain to send the Kitchen Gods off.
## Timed games pause the clock; touching a target collects it. Each game's prize is won once
## a year (Progress.festival_prizes). Results are told through Farm.dialogue_requested.

signal status_changed(text: String) # timer / score line for the HUD ("" hides it)

const HUNT_TIME := 50.0
const HUNT_COUNT := 16
const BUGS_TIME := 40.0
const BUG_LIFE := 3.5
const BUG_EVERY := 0.7
const BUGS_AT_ONCE := 5
## Timed games where targets keep appearing on the square: [seconds, target life, spawn
## every, what one is called, status label].
const SPAWNING := {
	"bugs": [BUGS_TIME, BUG_LIFE, BUG_EVERY, "con sâu", "Sâu bắt được"],
	"nets": [40.0, 2.5, 0.6, "con cá", "Cá nhặt được"],
	"kite": [45.0, 3.0, 0.9, "cơn gió", "Gió đón được"],
}
const TIMED: Array[String] = ["hunt", "bugs", "nets", "kite"]
const KITE_RISE := 4.0 # px the kite climbs per gust caught
const TOUCH := 11.0
const BUG_TEX: Texture2D = preload("res://assets/sprites/bug.png")

var game := "" # running timed game (TIMED), "" when none
var score := 0
var time_left := 0.0
var riddles_done: Dictionary = {} # lantern index -> answered right
var carp_released := 0
var lanterns_released := 0
var _day := -1
var _targets: Array[Dictionary] = [] # {"node": Sprite2D, "life": float}
var _spawn := 0.0
var _farm: Farm
var _kite: Node2D # the kite over the player during the kite game
var _rng := RandomNumberGenerator.new()


func setup(farm: Farm) -> void:
	_farm = farm
	_rng.randomize()
	var props: Dictionary = farm.town.props
	props.stall.interacted.connect(_ask_bau_cua)
	for i in props.lanterns.size():
		props.lanterns[i].interacted.connect(_ask_riddle.bind(i))
	props.carp.interacted.connect(release_carp)


func festival() -> Dictionary:
	return TownDB.festival(GameTime.day)


func _process(delta: float) -> void:
	if GameTime.day != _day: # a new day resets the day's tallies
		_day = GameTime.day
		riddles_done.clear()
		carp_released = 0
		lanterns_released = 0
	if game == "":
		return
	if _farm.zone != "town":
		finish()
		return
	time_left -= delta
	if SPAWNING.has(game):
		_spawn -= delta
		if _spawn <= 0.0 and _targets.size() < BUGS_AT_ONCE:
			_spawn = SPAWNING[game][2]
			_add_target(_target_tex(), SPAWNING[game][1])
	var feet := _farm.player.global_position
	if _kite != null: # presentation: the kite rides the wind over the player
		_kite.global_position = feet + Vector2(10.0 + sin(time_left * 2.0) * 3.0, -40.0 - score * KITE_RISE)
	for t: Dictionary in _targets.duplicate():
		t.life -= delta
		var node: Sprite2D = t.node
		if game == "bugs": # wriggle
			node.position.x += sin(time_left * 9.0 + node.position.y) * 0.3
		elif game == "nets": # flop
			node.offset.y = -absf(sin(time_left * 8.0 + node.position.x)) * 4.0
		elif game == "kite": # swirl
			node.rotation += delta * 6.0
		if node.position.distance_to(feet) < TOUCH:
			collect(t)
		elif t.life <= 0.0:
			_remove(t)
	_show_status()
	if time_left <= 0.0 or (game == "hunt" and _targets.is_empty()):
		finish()


# --- timed games ---------------------------------------------------------------

## Whether today's festival has a timed game still to play this year.
func can_start() -> bool:
	var fest := festival()
	return not fest.is_empty() and fest.game in TIMED and game == "" \
		and not Progress.festival_prizes.has(_key("played"))


func start() -> void:
	var fest := festival()
	game = fest.game
	score = 0
	_spawn = 0.0
	Progress.festival_prizes[_key("played")] = true
	GameTime.paused = true
	if game == "hunt":
		time_left = HUNT_TIME
		for i in HUNT_COUNT:
			_add_target(ItemDB.get_icon("banh_troi"), INF)
	else:
		time_left = SPAWNING[game][0]
	if game == "kite":
		_kite = Sprite2D.new()
		_kite.texture = ItemDB.get_icon("dieu_giay")
		_farm.entities.add_child(_kite)
	Sfx.play("new_day")
	_show_status()


## Picks up a target (the player touched it).
func collect(t: Dictionary) -> void:
	_remove(t)
	score += 1
	Sfx.play("harvest")
	_farm.fx.float_text(_farm.player.global_position + Vector2(0, -30), "+1")


func finish() -> void:
	if game == "":
		return
	var fest := festival()
	for t in _targets.duplicate():
		_remove(t)
	var what: String = "bánh trôi" if game == "hunt" else SPAWNING[game][3]
	game = ""
	if _kite != null:
		_kite.queue_free()
		_kite = null
	GameTime.paused = false
	status_changed.emit("")
	var text := "Hết giờ! Cháu tìm được %d %s." % [score, what]
	if score >= fest.goal:
		text += " Giỏi quá! " + _give_prize(fest)
	else:
		text += " Cần %d mới có giải, sang năm cố lên nhé!" % fest.goal
	_farm.dialogue_requested.emit(TownDB.VILLAGERS[Social.HOST].name, text)


func _add_target(tex: Texture2D, life: float) -> void:
	var cells := _free_cells()
	if cells.is_empty():
		return
	var s := Sprite2D.new()
	s.texture = tex
	s.position = _farm.town.spot(cells[_rng.randi() % cells.size()]) + Vector2(0, -4)
	_farm.entities.add_child(s)
	_targets.append({"node": s, "life": life})


func _remove(t: Dictionary) -> void:
	t.node.queue_free()
	_targets.erase(t)


## Street and square cells away from the player and other targets (the square only for bugs).
func _free_cells() -> Array[Vector2i]:
	var town: TownArea = _farm.town
	var out: Array[Vector2i] = []
	var area := town.SQUARE if SPAWNING.has(game) else Rect2i(Vector2i.ZERO, town.SIZE)
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var c := Vector2i(x, y)
			if town.walkable(c) and town.spot(c).distance_to(_farm.player.global_position) > 40.0:
				out.append(c)
	for t: Dictionary in _targets:
		out.erase(Vector2i(((t.node.position - town.position) / 16.0).floor()))
	return out


func _target_tex() -> Texture2D:
	match game:
		"nets":
			return ItemDB.get_icon("fish_com")
		"kite":
			return _gust()
	return BUG_TEX


## A small white swirl of wind (drawn once).
static var _gust_tex: Texture2D
static func _gust() -> Texture2D:
	if _gust_tex == null:
		var img := Image.create_empty(12, 12, false, Image.FORMAT_RGBA8)
		for i in 28:
			var a := i * 0.32
			var r := 1.0 + i * 0.17
			img.set_pixel(clampi(int(6 + cos(a) * r), 0, 11), clampi(int(6 + sin(a) * r), 0, 11), Color(0.96, 0.97, 1.0, 0.5 + i / 56.0))
		_gust_tex = ImageTexture.create_from_image(img)
	return _gust_tex


func _show_status() -> void:
	var what: String = "Bánh trôi" if game == "hunt" else SPAWNING[game][4]
	status_changed.emit("%s: %d (cần %d) · còn %ds" % [what, score, festival().goal, ceili(maxf(time_left, 0.0))])


# --- bầu cua ------------------------------------------------------------------

func _ask_bau_cua() -> void:
	if not _open_now():
		return
	var options: Array = []
	for k: String in TownDB.BAU_CUA:
		options.append([k, TownDB.BAU_CUA[k], ""])
	options.append(["", "Thôi", ""])
	_farm.choice_requested.emit("Bầu cua tôm cá",
		"Đặt %dG vào một ô. Mỗi con xúc xắc ra đúng ô đó, cháu được thêm %dG." % [TownDB.BAU_CUA_BET, TownDB.BAU_CUA_BET],
		options, func(k: String) -> void: if k != "": play_bau_cua(k))


## Rolls three dice (or uses `dice`) for a bet on `pick`. Returns the gold won back (0 = lost).
func play_bau_cua(pick: String, dice: Array = []) -> int:
	if not GameState.spend_gold(TownDB.BAU_CUA_BET):
		_farm.dialogue_requested.emit("Quầy bầu cua", "Cháu không đủ %dG để đặt." % TownDB.BAU_CUA_BET)
		return 0
	var faces: Array = TownDB.BAU_CUA.keys()
	if dice.is_empty():
		for i in 3:
			dice.append(faces[_rng.randi() % faces.size()])
	var hits := dice.count(pick)
	var names: Array[String] = []
	for d: String in dice:
		names.append(TownDB.BAU_CUA[d])
	var won := TownDB.BAU_CUA_BET * (hits + 1) if hits > 0 else 0
	GameState.add_gold(won)
	Sfx.play("coin" if hits > 0 else "error")
	var text := "Xúc xắc ra: %s. " % ", ".join(names)
	text += "Trúng %d con, cháu được %dG!" % [hits, won] if hits > 0 else "Trượt mất rồi, mất %dG." % TownDB.BAU_CUA_BET
	_farm.dialogue_requested.emit("Quầy bầu cua", text)
	return won


# --- lantern riddles ------------------------------------------------------------

func _ask_riddle(index: int) -> void:
	if not _open_now():
		return
	if riddles_done.has(index):
		_farm.dialogue_requested.emit("Lồng đèn", "Câu đố này cháu giải rồi. Tìm lồng đèn khác nhé!")
		return
	var r: Array = TownDB.riddles(GameTime.year())[index]
	var options: Array = []
	for i in r[1].size():
		options.append([str(i), r[1][i], ""])
	options.append(["", "Để nghĩ thêm", ""])
	_farm.choice_requested.emit("Đố vui Trung Thu", r[0], options,
		func(k: String) -> void: if k != "": answer_riddle(index, int(k)))


func answer_riddle(index: int, answer: int) -> void:
	var r: Array = TownDB.riddles(GameTime.year())[index]
	var right: bool = answer == r[2]
	riddles_done[index] = right
	Sfx.play("coin" if right else "error")
	var text := "Đúng rồi!" if right else "Chưa đúng. Đáp án là: %s." % r[1][r[2]]
	var correct := riddles_done.values().count(true)
	if riddles_done.size() == TownDB.riddles(GameTime.year()).size():
		var fest := festival()
		text += " Cháu giải đúng %d/%d câu." % [correct, riddles_done.size()]
		if correct >= fest.goal:
			text += " " + _give_prize(fest)
	_farm.dialogue_requested.emit("Lồng đèn", text)


# --- carp release ------------------------------------------------------------------

## Releases the carp in hand at the fountain: friendship with everyone; the third one wins the prize.
func release_carp() -> void:
	if not _open_now():
		return
	var fest := festival()
	if GameState.selected_id() != "fish_carp":
		_farm.dialogue_requested.emit("Tiễn ông Táo", "Cầm cá chép trên tay rồi thả xuống đây. Cá chép câu được ở sông.")
		return
	GameState.remove_at(GameState.selected, 1)
	carp_released += 1
	for id in TownDB.VILLAGER_ORDER:
		Progress.add_friendship(id, 10)
	Sfx.play("splash")
	_farm.fx.float_text(_farm.player.global_position + Vector2(0, -30), "Cá chép hóa rồng!", Color("f2c94c"))
	var text := "Cháu đã thả %d con cá chép. Cả làng quý cháu hơn." % carp_released
	if carp_released == fest.goal:
		text += " " + _give_prize(fest)
	_farm.dialogue_requested.emit("Tiễn ông Táo", text)


# --- Vu Lan lanterns ----------------------------------------------------------------

## Uses the lantern in hand on `cell`: on Vu Lan evening, facing open river water, it
## floats away downstream. Friendship with everyone; the last of the five wins the prize.
func release_lantern(cell: Vector2i) -> void:
	var fest := festival()
	if fest.is_empty() or fest.game != "hoa_dang":
		GameState.notify("Đèn hoa đăng để thả vào tối Rằm Tháng Giêng (Xuân 15) hay Lễ Vu Lan (Hạ 26).")
		return
	if GameTime.get_day_hour() < fest.hours[0]:
		GameState.notify("Đợi trời tối (%d:00) hãy thả đèn." % fest.hours[0])
		return
	var map := _farm.map
	if not _farm.zone in ["farm", "town"] or not map.river.has(cell) or map.bridge_cells.has(cell) or _farm.is_frozen(cell):
		GameState.notify("Đứng bên bờ biển, suối hay ao làng, quay mặt ra mặt nước rồi thả đèn.")
		return
	GameState.remove_at(GameState.selected, 1)
	lanterns_released += 1
	for id in TownDB.VILLAGER_ORDER:
		Progress.add_friendship(id, 10)
	Progress.add_stat("lanterns")
	Sfx.play("splash")
	_float_lantern(_farm.cell_center(cell), _farm.player.facing, 50.0 if _farm.zone == "town" else 170.0)
	if lanterns_released == fest.goal:
		_farm.dialogue_requested.emit(fest.name, "Năm ngọn đèn trôi xa trên mặt nước, mang theo lời cầu cho người đi biển. " +
			_give_prize(fest))
	else:
		GameState.notify("Đã thả %d/%d đèn hoa đăng." % [lanterns_released, fest.goal])


## Presentation: set out on the water in front of the player, the lantern drifts along the
## river (across the way they face), glowing, and fades out.
func _float_lantern(at: Vector2, facing: Vector2i, distance: float) -> void:
	at += Vector2(facing) * 8.0
	var along := Vector2(absf(facing.y), absf(facing.x)) # vertical facing -> drift east, else south
	var s := Sprite2D.new()
	s.texture = ItemDB.get_icon("hoa_dang")
	s.position = at
	var halo := Sprite2D.new()
	halo.texture = FxTextures.glow()
	halo.scale = Vector2.ONE * 0.7
	halo.modulate = Color(1.0, 0.7, 0.4, 0.8)
	halo.material = DayCycle._additive()
	halo.show_behind_parent = true
	s.add_child(halo)
	_farm.entities.add_child(s)
	var tw := s.create_tween()
	tw.tween_property(s, "position", at + along * distance * _rng.randf_range(0.8, 1.2) + Vector2(facing) * _rng.randf_range(0, 6), 30.0)
	tw.parallel().tween_property(s, "modulate:a", 0.0, 6.0).set_delay(24.0)
	tw.tween_callback(s.queue_free)


# --- shared -----------------------------------------------------------------------

func _open_now() -> bool:
	var fest := festival()
	if _farm.town.is_festival_now(GameTime.day, GameTime.get_day_hour()):
		return true
	_farm.dialogue_requested.emit(fest.name, "Lễ hội mở từ %d:00 đến %d:00." % [fest.hours[0], fest.hours[1]])
	return false


## Gives the festival's game prize once a year. Returns the line telling it.
func _give_prize(fest: Dictionary) -> String:
	var key := _key("prize")
	if Progress.festival_prizes.has(key):
		return "(Giải năm nay cháu nhận rồi.)"
	Progress.festival_prizes[key] = true
	if fest.has("prize_gold"):
		GameState.add_gold(fest.prize_gold)
		return "Phần thưởng: %dG." % fest.prize_gold
	GameState.add_item(fest.prize[0], fest.prize[1])
	return "Phần thưởng: %d %s." % [fest.prize[1], ItemDB.get_item_name(fest.prize[0])]


func _key(what: String) -> String:
	return "%s:%s:%d" % [festival().get("id", ""), what, GameTime.year()]
