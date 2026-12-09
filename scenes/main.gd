extends Node
## Wires the farm and HUD together and runs the sleep / new-day transition.

@onready var farm: Farm = $Farm
@onready var hud: Hud = $HUD

## Off in tests: start straight on the farm.
var show_title := true
var _sleeping := false
const SETTINGS := "settings" # Backend slot: window preferences kept between runs


## F11 / Alt+Enter: fullscreen on or off, in menus too. The stretch aspect "expand" makes a
## bigger screen show more of the world at the same pixel scale (no bars, no blur).
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fullscreen"):
		var on := not _is_fullscreen()
		_set_fullscreen(on)
		Backend.save_data(SETTINGS, {"fullscreen": on})
		get_viewport().set_input_as_handled()


func _is_fullscreen() -> bool:
	var m := DisplayServer.window_get_mode()
	return m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func _set_fullscreen(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)


func _ready() -> void:
	farm.sleep_requested.connect(_ask_sleep)
	farm.travel_requested.connect(_travel)
	farm.shop_requested.connect(hud.open_shop)
	farm.dialogue_requested.connect(hud.say)
	farm.neighbour_scene_ready.connect(func(person: String) -> void: if not GameState.ui_open: play_heart_event(true, person))
	farm.chest_requested.connect(func(cell: Vector2i) -> void: hud.open_chest(farm.placeables, cell))
	farm.bundles_requested.connect(hud.open_bundles)
	farm.lift_requested.connect(func() -> void: hud.open_lift(farm.mine.level()))
	hud.lift_chosen.connect(farm.mine.ride_lift)
	farm.mine.monsters.boss_changed.connect(hud.set_boss_bar)
	farm.choice_requested.connect(func(title: String, text: String, options: Array, done: Callable) -> void:
		done.call(await hud.ask(title, text, options)))
	farm.games.status_changed.connect(hud.set_game_status)
	farm.fishing.fish_caught.connect(hud.show_catch)
	GameTime.day_ended.connect(func(_day: int) -> void: sleep(true))
	GameState.collapsed.connect(sleep.bind(true))
	farm.place_player_at_home()
	if Backend.load_data(SETTINGS).get("fullscreen", false):
		_set_fullscreen(true)
	if show_title:
		_title()
	else:
		_greet(false)


func _title() -> void:
	GameTime.paused = true
	farm.menu_requested.connect(hud.open_menu)
	var resume := await hud.show_title(SaveGame.summary())
	if resume and SaveGame.load_into(farm):
		farm.place_player_at_home()
	GameTime.paused = false
	_greet(resume)
	if resume:
		play_new_year()


func _greet(resumed: bool) -> void:
	var start := "Chơi tiếp" if resumed else "Bắt đầu"
	hud.toast("%s: %s. Chúc một ngày làm nông vui vẻ! (K: sổ tay)" % [start, GameTime.date_text()])
	_announce_day()


func _process(_delta: float) -> void:
	hud.set_prompt("" if GameState.is_input_locked() else farm.prompt_text())
	hud.show_health(farm.zone == "cave" or farm.zone == "mine" or GameState.health < GameState.max_health())


## Door or map exit: ask first when needed, then fade out, move the player, fade back in.
func _travel(target: String, ask: bool) -> void:
	if _sleeping or GameState.ui_open:
		return
	if ask:
		var question := "Vào hang đá? Bên trong tối và nhiều đá để đập." if target == "cave" \
			else "Đi tới %s?" % WorldDB.zone_name(target)
		hud.confirm(question, _do_travel.bind(target))
	else:
		_do_travel(target)


func _do_travel(target: String) -> void:
	GameState.ui_open = true
	var from: String = farm.zone
	await hud.fade(true)
	farm.go_to(target)
	await hud.fade(false)
	GameState.ui_open = false
	if target != "farm" and target != "house" and not from.begins_with("shop_"):
		hud.toast(WorldDB.zone_name(target))
	if target == "town":
		if not await play_inauguration() and not await play_award():
			await play_heart_event()


## All five halls of the đình restored: the inauguration scene, once, on coming to town.
## The clock stops while it plays; the restored đình shows from then on (TownArea.refresh).
func play_inauguration() -> bool:
	if not Progress.all_rooms_done() or Progress.inauguration_day > 0:
		return false
	Progress.inauguration_day = GameTime.day
	var was_paused := GameTime.paused
	GameTime.paused = true
	for line: Array in TownDB.INAUGURATION:
		var who: String = TownDB.VILLAGERS[line[0]].name if line[0] != "" else ""
		hud.say(who, line[1])
		await hud.dialogue_closed
	GameTime.paused = was_paused
	GameState.notify("Đình làng đã trùng tu xong! Sáng mai có thư của Ông Ba.")
	return true


## The day of the year-end vote (Progress._hold_vote): the announcement at the đình, once,
## on coming to town.
func play_award() -> bool:
	var key := "award_scene:%d" % GameTime.year()
	if Progress.award_year != GameTime.year() or Progress.mail_seen.has(key) \
			or GameTime.day % (GameTime.DAYS_PER_SEASON * GameTime.SEASONS.size()) != 0:
		return false
	Progress.mail_seen[key] = true
	var was_paused := GameTime.paused
	GameTime.paused = true
	var lines: Array = ProgressionDB.AWARD_LINES.duplicate()
	if Progress.award < 4:
		lines.append(ProgressionDB.AWARD_MORE)
	for line: Array in lines:
		var who: String = TownDB.VILLAGERS[line[0]].name if line[0] != "" else ""
		hud.say(who, line[1] % ProgressionDB.AWARD_NAMES[Progress.award] if "%s" in line[1] else line[1])
		await hud.dialogue_closed
	GameTime.paused = was_paused
	return true


## The first morning of year 3: the village comes for Tết and the story closes. Play goes on.
func play_new_year() -> bool:
	if not Progress.ending_due(GameTime.day):
		return false
	Progress.finish_story(GameTime.day)
	var was_paused := GameTime.paused
	GameTime.paused = true
	for line: Array in ProgressionDB.ENDING_LINES:
		var who: String = TownDB.VILLAGERS[line[0]].name if line[0] != "" else ""
		hud.say(who, line[1])
		await hud.dialogue_closed
	GameTime.paused = was_paused
	GameState.notify("Có thư cảm ơn của cả làng trong hộp thư. Trang trại vẫn chờ bạn, mùa vẫn sẽ tới.")
	return true


## Plays the next unlocked heart scene (TownDB.HEART_EVENTS), line by line: the villagers'
## in town; with `near`, those of `person` (the neighbour, a newcomer) beside them. It counts
## as seen at once. Returns false when there is none.
func play_heart_event(near := false, person := "") -> bool:
	var ev := Progress.next_heart_event(near, person)
	if ev.is_empty():
		return false
	Progress.heart_events["%s:%d" % ev] = true
	var lines: Array = TownDB.heart_event(ev[0], ev[1]).duplicate()
	if ev[1] == 6 and TownDB.HEART_GIFTS.has(ev[0]):
		var gift: Array = TownDB.HEART_GIFTS[ev[0]]
		GameState.add_item(gift[0], gift[1])
		lines.append(["", "Nhận được: %d %s." % [gift[1], ItemDB.get_item_name(gift[0])]])
	for line: Array in lines:
		var who: String = TownDB.VILLAGERS[line[0]].name if line[0] != "" else ""
		hud.say(who, line[1])
		await hud.dialogue_closed
	return true


func _ask_sleep() -> void:
	hud.confirm("Đi ngủ và kết thúc ngày hôm nay?", sleep.bind(false))


## Ends the day: fade out, grow crops, pay for the shipping bin, start the next day.
## Energy comes back in full only after an early night (GameState.wake_energy); passing
## out also costs a fee, and being knocked out in the mine some items (GameState.lose_items).
func sleep(passed_out: bool) -> void:
	if _sleeping:
		return
	_sleeping = true
	if farm.fishing.is_active():
		farm.fishing.cancel()
	GameState.ui_open = true
	GameTime.paused = true
	await hud.fade(true)
	var bedtime := GameTime.get_day_hour()
	farm.advance_day()
	var earned := GameState.collect_shipping()
	var fee := GameState.charge_pass_out_fee() if passed_out else 0
	var lost: Array = []
	if GameState.knocked_out:
		GameState.knocked_out = false
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		lost = GameState.lose_items(rng)
	var wake := GameState.wake_energy(bedtime, passed_out)
	GameTime.start_new_day()
	GameState.set_energy(wake)
	GameState.heal(GameState.max_health())
	farm.place_player_at_home()
	Progress.check_achievements()
	await get_tree().create_timer(0.4).timeout
	await hud.fade(false)
	while not Progress.pending.is_empty():
		var p: Array = Progress.pending[0]
		Progress.choose(p[0], p[1], await hud.choose_profession(p[0], p[1]))
	await play_new_year()
	SaveGame.save(farm)
	GameState.ui_open = false
	_sleeping = false
	Sfx.play("new_day")
	var note := "Bạn ngất đi, được người qua đường đưa về nhà (tiền thuốc -%dG). " % fee if passed_out else ""
	if not lost.is_empty():
		note += "Lúc ngất trong mỏ bạn đánh rơi: %s. " % ", ".join(lost.map(func(l: Array) -> String:
			return "%d %s" % [l[1], ItemDB.get_item_name(l[0])]))
	var sold := "Thùng bán: +%dG. " % earned if earned > 0 else ""
	var rest := "Thể lực đã hồi đầy!" if wake >= GameState.MAX_ENERGY else "Ngủ chưa đủ, thể lực %d/%d." % [
		wake, GameState.MAX_ENERGY]
	hud.toast(note + sold + "%s bắt đầu. %s Đã lưu game." % [GameTime.date_text(), rest])
	_announce_day()


## Morning news: rain, a festival in town, a villager's birthday.
func _announce_day() -> void:
	var news: Array[String] = []
	if GameTime.weather == "rain":
		news.append("Trời mưa: cây ngoài trời đã được tưới.")
	elif GameTime.weather == "snow":
		news.append("Tuyết rơi.")
	var fest := TownDB.festival(GameTime.day)
	if not fest.is_empty():
		news.append("Hôm nay có %s ở làng (%d:00–%d:00)!" % [fest.name, fest.hours[0], fest.hours[1]])
	var bday := TownDB.birthday_of(GameTime.day)
	if bday != "":
		news.append("Hôm nay là sinh nhật %s." % TownDB.VILLAGERS[bday].name)
	if not news.is_empty():
		GameState.notify(" ".join(news))
