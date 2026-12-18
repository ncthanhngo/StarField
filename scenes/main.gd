extends Node
## Wires the farm and HUD together and runs the sleep / new-day transition.

@onready var farm: Farm = $Farm
@onready var hud: Hud = $HUD

## Off in tests: start straight on the farm.
var show_title := true
var _playing := false # a game is on (past the title): its real time is counted (Progress.playtime)
var _sleeping := false
## Inside the ERP a page is closed any time, so besides the night's save the game is saved (and
## sent up) every AUTOSAVE_SECS of play and whenever the page is hidden. A day saved this way
## loads at its morning, with everything done so far kept.
const AUTOSAVE_SECS := 60.0
const RELEASE_CHECK_SECS := 300.0 # how often an open game looks for a new release
var _autosave_left := AUTOSAVE_SECS
var _on_page_hidden: JavaScriptObject # kept: the browser holds only a weak link to it
var _on_page_message: JavaScriptObject # the same
var _on_release: JavaScriptObject # the same
var _release := "" # version.txt when this page loaded (tools/deploy_web.sh writes it)
var _update_asked := false
const SETTINGS := "settings" # Backend slot: window preferences kept between runs


## F11 / Alt+Enter: fullscreen on or off, in menus too. The stretch aspect "expand" makes a
## bigger screen show more of the world at the same pixel scale (no bars, no blur).
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fullscreen"):
		var on := not _is_fullscreen()
		_set_fullscreen(on)
		Backend.save_data(SETTINGS, {"fullscreen": on})
		get_viewport().set_input_as_handled()


## Like Stardew: a bigger window shows more of the world, not bigger pixels. The pixel
## scale grows only about every VIEW_HEIGHT screen pixels of height (1280×720 → ×2 showing
## 640×360, 1920×1080 → ×2 showing 960×540, 2560×1440 → ×3 showing 853×480), never so big
## that less than the base 640×360 fits. Stretch mode viewport + aspect expand + integer
## scale then fill the window exactly with that many art pixels.
const VIEW_HEIGHT := 450
const MIN_SCALE := 2
var _fitted := Vector2i.ZERO # window size the view was last fitted to


func _fit_view() -> void:
	var win := get_window()
	var base := Vector2i(640, 360)
	var size := win.size
	if size == _fitted or size.x <= 0 or size.y <= 0:
		return
	_fitted = size
	var fits := mini(size.x / base.x, size.y / base.y) # largest scale still showing all of the base view
	var scale := clampi(maxi(MIN_SCALE, size.y / VIEW_HEIGHT), 1, maxi(1, fits))
	var view := Vector2i(maxi(base.x, size.x / scale), maxi(base.y, size.y / scale))
	if win.content_scale_size != view:
		win.content_scale_size = view


func _is_fullscreen() -> bool:
	var m := DisplayServer.window_get_mode()
	return m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func _set_fullscreen(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)


func _ready() -> void:
	hud.locate = func() -> Array: # for the map (M): the zone and where in it, as a fraction
		var origin: Vector2 = WorldDB.ZONE_ORIGINS.get(farm.zone, Vector2.ZERO)
		var size := WorldMapPanel.cells_of(farm.zone) * 16.0
		return [farm.zone, (farm.player.global_position - origin) / size]
	# Physics interpolation is on only for the player (Player._ready): everything else moves
	# in _process or by tweens and must not lag a physics tick behind.
	get_tree().root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	farm.sleep_requested.connect(_ask_sleep)
	farm.travel_requested.connect(_travel)
	farm.shop_requested.connect(hud.open_shop)
	farm.menu_requested.connect(hud.open_menu)
	farm.dialogue_requested.connect(hud.say)
	farm.confirm_requested.connect(hud.confirm)
	farm.scene_requested.connect(play_scene)
	Visit.notice.connect(hud.toast)
	farm.fishing.fish_caught.connect(func(_id: String, size_cm: int, _q: int) -> void: VillageNet.report_catch(size_cm))
	Visit.changed.connect(func() -> void: hud.set_visit_banner(Visit.banner()))
	farm.neighbour_scene_ready.connect(func(person: String) -> void: if not GameState.ui_open: play_heart_event(true, person))
	farm.chest_requested.connect(func(cell: Vector2i) -> void: hud.open_chest(farm.placeables, cell))
	farm.bundles_requested.connect(hud.open_bundles)
	farm.lift_requested.connect(func() -> void: hud.open_lift(farm.mine.level()))
	hud.lift_chosen.connect(farm.mine.ride_lift)
	farm.ba_trao_requested.connect(hud.open_ba_trao)
	farm.picture_requested.connect(hud.show_picture)
	hud.ba_trao_done.connect(func(n: int) -> void: farm.story3.ba_trao_done(n))
	farm.mine.monsters.boss_changed.connect(hud.set_boss_bar)
	farm.choice_requested.connect(func(title: String, text: String, options: Array, done: Callable) -> void:
		done.call(await hud.ask(title, text, options)))
	farm.games.status_changed.connect(hud.set_game_status)
	farm.fishing.fish_caught.connect(hud.show_catch)
	GameTime.day_ended.connect(func(_day: int) -> void: sleep(true))
	GameState.collapsed.connect(sleep.bind(true))
	farm.place_player_at_home()
	_fit_view()
	if Backend.load_data(SETTINGS).get("fullscreen", false):
		_set_fullscreen(true)
	if show_title:
		_title()
	else:
		_greet(false)


func _title() -> void:
	GameTime.paused = true
	var synced := await Backend.sync_down(SaveGame.SLOT) # a newer save from another machine, if cloud sync is set up
	# In the ERP the farm lives on the server: without it (no sign-in, no read) there is no game
	# to go on with, and a new one would be saved over the real farm. Ask and try again.
	while Backend.hosted and synced.has("error"):
		await hud.ask("Chưa kết nối được máy chủ", "Không tải được nông trại của bạn (%s). Kiểm tra mạng rồi thử lại: game không mở ván mới, để tiến độ của bạn không bị ghi đè." % synced.error,
			[["retry", "Thử lại", ""]])
		synced = await Backend.sync_down(SaveGame.SLOT)
	if Backend.hosted:
		_follow_erp_page()
		Backend.superseded.connect(_superseded)
		await _quick_start()
		return
	var resume := await hud.show_title(SaveGame.summary())
	if resume and SaveGame.load_into(farm):
		farm.place_player_at_home()
	else:
		resume = false
		await _prologue()
		farm.leave_house() # a new game starts outside; the bed is where later days begin
	GameTime.paused = false
	_greet(resume)
	if resume:
		play_new_year()


## Inside the ERP: no title and no opening. The player picks (or keeps) their look, then the
## save goes on where it was, or a new game puts them at the farm under their ERP name with a
## few lines on how to play.
func _quick_start() -> void:
	var resume := SaveGame.load_into(farm)
	if not resume and Backend.display_name != "":
		GameState.player_name = Backend.display_name
	if resume:
		farm.place_player_at_home()
	else:
		farm.leave_house() # the farm behind the character screen
	hud.show_farm_hud(false)
	var picked := await hud.create_character(GameState.look, "Chọn nhân vật") # every visit: keep or change
	if picked != GameState.look:
		GameState.set_look(picked)
		if resume and SaveGame.store_look(picked):
			Backend.sync_up(SaveGame.SLOT) # not awaited
	hud.show_farm_hud(true)
	GameTime.paused = false
	_greet(resume)
	_save_when_page_hidden()
	if not resume:
		autosave() # a first visit is kept even if the page closes in the first minute
	if not resume:
		var intro: Array = StoryDB.QUICK_START.duplicate(true)
		intro[0][1] = intro[0][1] % (GameState.player_name if GameState.player_name != "" else "bạn")
		await play_scene(intro)


## Saves the game as it is now and sends it up (not awaited). Skipped while the night's own save
## is under way; a guest's world is never saved (SaveGame.save).
func autosave() -> void:
	_autosave_left = AUTOSAVE_SECS
	if _sleeping or not _playing or Backend.stale:
		return
	SaveGame.save(farm)
	Backend.sync_up(SaveGame.SLOT)


func _save_when_page_hidden() -> void:
	if not OS.has_feature("web"):
		return
	_on_page_hidden = JavaScriptBridge.create_callback(func(_args: Array) -> void:
		if JavaScriptBridge.eval("document.hidden", true):
			autosave())
	JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", _on_page_hidden)


## Inside the ERP the game frame lives as long as the browser tab (the ERP keeps it when the
## player goes to another page) and is hidden there: the page says "farm-pause" then, and
## "farm-resume" on coming back. Paused, the game saves, stands still and draws a few frames a
## second; it goes on where it was, without loading again.
func _follow_erp_page() -> void:
	if not OS.has_feature("web"):
		return
	var window := JavaScriptBridge.get_interface("window")
	_on_page_message = JavaScriptBridge.create_callback(func(args: Array) -> void:
		var ev: JavaScriptObject = args[0]
		if ev.origin == window.location.origin and ev.data is JavaScriptObject:
			_erp_says(str(ev.data.farm)))
	window.addEventListener("message", _on_page_message)
	_watch_release(window)


## A game left open must not go on with an old release (it could not save any more, see
## Backend.push_save): every few minutes it reads version.txt next to the page, and when a new
## one is out it saves and loads again: at once while hidden in the ERP, after asking otherwise.
## Run from a browser timer, so it goes on while the tree is paused.
func _watch_release(window: JavaScriptObject) -> void:
	_on_release = JavaScriptBridge.create_callback(func(args: Array) -> void: _release_seen(str(args[0]).strip_edges()))
	window.farmRelease = _on_release
	JavaScriptBridge.eval("""(() => {
		const check = () => fetch("version.txt", {cache: "no-store"}).then(r => r.ok ? r.text() : "")
			.then(t => window.farmRelease(t)).catch(() => {});
		check();
		setInterval(check, %d);
	})()""" % int(RELEASE_CHECK_SECS * 1000), true)


func _release_seen(release: String) -> void:
	if release == "":
		return
	if _release == "":
		_release = release
		return
	if release == _release or _update_asked:
		return
	if get_tree().paused: # out of sight in the ERP
		_update_asked = true
		_save_and_reload()
	elif not GameState.ui_open: # not over a dialogue or a menu: asked again at the next check
		_update_asked = true
		hud.confirm("Có bản game mới. Lưu và tải lại ngay? (Mất chừng nửa phút, tiến độ được giữ.)", _save_and_reload)


func _save_and_reload() -> void:
	if _playing and not _sleeping and not Backend.stale:
		SaveGame.save(farm)
		while Backend._uploading:
			await get_tree().create_timer(0.2).timeout
		await Backend.sync_up(SaveGame.SLOT)
	JavaScriptBridge.eval("location.reload()")


## Another tab or machine saved this farm after this session loaded it: going on here would
## undo that play, so this session stops saving and offers to load the newer farm.
func _superseded() -> void:
	hud.confirm("Nông trại của bạn vừa được chơi và lưu ở một tab hoặc máy khác. Phiên này ngừng lưu để không ghi đè lên đó. Tải lại để chơi tiếp bản mới nhất?",
		func() -> void: JavaScriptBridge.eval("location.reload()"))


func _erp_says(what: String) -> void:
	if what == "pause":
		autosave()
		get_tree().paused = true
		Engine.max_fps = 4
	elif what == "resume":
		get_tree().paused = false
		Engine.max_fps = 0


## MQ00: the flat in Hà Nội (ApartmentInterior, time stands still), the application with the
## character creator, then the coach ride along the coast to the village.
func _prologue() -> void:
	farm.apartment.start()
	farm.go_to("apartment")
	hud.show_farm_hud(false)
	await play_scene(StoryDB.PROLOGUE_INTRO)
	farm.apartment.mother_to_balcony()
	if not farm.apartment.done:
		await farm.apartment.applied
	GameState.player_name = await hud.fill_application()
	GameState.set_look(await hud.create_character(GameState.look))
	var sent: Array = StoryDB.PROLOGUE_SENT.duplicate(true)
	sent[1][1] = sent[1][1] % GameState.player_name
	await play_scene(sent)
	await hud.fade(true)
	hud.show_bus_ride(true)
	await hud.fade(false)
	await play_scene(StoryDB.PROLOGUE_BUS)
	await hud.fade(true)
	hud.show_bus_ride(false)
	hud.show_farm_hud(true)
	farm.leave_house()
	await hud.fade(false)


func _greet(resumed: bool) -> void:
	_playing = true
	var start := "Chơi tiếp" if resumed else "Bắt đầu"
	hud.toast("%s: %s. Chúc một ngày làm nông vui vẻ! (K: sổ tay)" % [start, GameTime.date_text()])
	_announce_day()


func _process(delta: float) -> void:
	if _playing:
		Progress.playtime += delta
		if Backend.hosted:
			_autosave_left -= delta
			if _autosave_left <= 0.0:
				autosave()
	_fit_view() # the window's size_changed misses fullscreen switches, so check every frame
	hud.set_prompt("" if GameState.is_input_locked() else farm.prompt_text())
	var feet := farm.player.get_global_transform_with_canvas().origin
	hud.see_through(Rect2(feet + Vector2(-8, -32), Vector2(16, 32)))
	hud.show_health(farm.zone == "cave" or farm.zone == "mine" or GameState.health < GameState.max_health())


## Door or map exit: no question asked, fade out, move the player, fade back in.
func _travel(target: String) -> void:
	if _sleeping or GameState.ui_open:
		return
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
	GameState.notify("Đình làng đã trùng tu xong! Sáng mai có thư của Bà Thào.")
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
## in town; with `near`, those of `person` (a newcomer) beside them. It counts
## as seen at once. Returns false when there is none.
## Plays `lines` ([villager id or "" for narration, text]) one after another.
func play_scene(lines: Array) -> void:
	for line: Array in lines:
		hud.say(TownDB.VILLAGERS[line[0]].name if TownDB.VILLAGERS.has(line[0]) else line[0], line[1]) # or a name as is ("Mẹ")
		await hud.dialogue_closed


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
	if Visit.is_guest():
		hud.say("", "Giường của chủ nhà. Muốn ngủ thì về nhà mình (menu E, trang Bạn bè).")
		return
	var call := Progress.take_call(GameTime.get_day_hour())
	if not call.is_empty():
		Sfx.play("select")
		hud.say(CallDB.CALLER, call.text)
		await hud.dialogue_closed
	hud.confirm("Đi ngủ và kết thúc ngày hôm nay?", sleep.bind(false))


## The last night of year 1 (story MQ18): before sleep, the year-end dinner at a household
## the player picks (the six they are closest to): a heart with them, and Bà Thào's words.
func _tat_nien() -> void:
	if Visit.is_guest():
		return
	if GameTime.day == StoryDB.TAT_NIEN_3_DAY and Progress.stat_value("tat_nien_3") == 0:
		await _finale()
		return
	if GameTime.day != StoryDB.TAT_NIEN_DAY or Progress.stat_value("tat_nien") > 0:
		return
	var people := Progress.friends_here().filter(func(v: String) -> bool: return not v in TownDB.TOWNSFOLK)
	people.sort_custom(func(a: String, b: String) -> bool: return Progress.friendship.get(a, 0) > Progress.friendship.get(b, 0))
	var options := []
	for v: String in people.slice(0, 6):
		options.append([v, "Nhà %s" % TownDB.VILLAGERS[v].name, ""])
	var who: String = await hud.ask("Tất niên", "Đêm cuối năm, nhà nào trong làng cũng mời. Cháu ăn tất niên ở đâu?", options)
	if who == "":
		who = people[0]
	Progress.add_friendship(who, StoryDB.TAT_NIEN_POINTS)
	Progress.add_stat("tat_nien")
	await play_scene([["", "Bạn sang ăn tất niên ở nhà %s." % TownDB.VILLAGERS[who].name]] + StoryDB.TAT_NIEN)


## The last night of year 3 (story MQ41): the dinner (at home when mother has moved back, else
## at the household the player is closest to), the fireworks, the close of the story by the
## council's ending (held now if it was missed), the credits. Play goes on into the epilogue.
func _finale() -> void:
	if Progress.story.ending == "":
		Progress.hold_council()
	var lines: Array = []
	if Progress.stat_value("mother_moves_back") > 0:
		lines.append(["", "Tất niên năm nay ăn ở nhà mình. Mẹ nấu, căn nhà cũ của ông Bảy sáng đèn."])
	else:
		var people := Progress.friends_here().filter(func(v: String) -> bool: return not v in TownDB.TOWNSFOLK)
		people.sort_custom(func(a: String, b: String) -> bool: return Progress.friendship.get(a, 0) > Progress.friendship.get(b, 0))
		var host: String = people[0] if not people.is_empty() else "ong_ba"
		Progress.add_friendship(host, StoryDB.TAT_NIEN_POINTS)
		lines.append(["", "Bạn sang ăn tất niên ở nhà %s, như ba năm trước." % TownDB.VILLAGERS[host].name])
	Progress.add_stat("tat_nien_3")
	await play_scene(lines + StoryDB.FINALE[Progress.story.ending] + StoryDB.FINALE_CREDITS)


## Ends the day: fade out, grow crops, pay for the shipping bin, start the next day.
## Energy comes back in full only after an early night (GameState.wake_energy); passing
## out also costs a fee, and being knocked out in the mine some items (GameState.lose_items).
func sleep(passed_out: bool) -> void:
	if _sleeping:
		return
	_sleeping = true
	await _tat_nien()
	Visit.go_home("Bạn ngất ở làng bên, được đưa về nhà.") # a guest passes out at home (nothing when not visiting)
	Visit.host_sleeping()
	if farm.fishing.is_active():
		farm.fishing.cancel()
	GameState.ui_open = true
	GameTime.paused = true
	if not passed_out and farm.zone == "house":
		farm.place_player_at_home() # into bed, then the lights go down slowly
		await hud.fade(true, 2.0)
	else:
		await hud.fade(true)
	var bedtime := GameTime.get_day_hour()
	var rescuer := _rescuer() if passed_out else ""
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
	await hud.fade(false, 0.8)
	while not Progress.pending.is_empty():
		var p: Array = Progress.pending[0]
		Progress.choose(p[0], p[1], await hud.choose_profession(p[0], p[1]))
	await play_new_year()
	var gifts := await VillageNet.collect_gifts() # into the mailbox before the save
	SaveGame.save(farm)
	Backend.sync_up(SaveGame.SLOT) # not awaited: the upload finishes in the background
	GameState.ui_open = false
	_sleeping = false
	if gifts > 0:
		GameState.notify("Hộp thư có %d gói quà bạn bè gửi." % gifts)
	Sfx.play("new_day")
	var note := "Bạn ngất đi, %s đã đưa bạn về tận giường (tiền thuốc -%dG). " % [rescuer, fee] if passed_out else ""
	if not lost.is_empty():
		note += "Lúc ngất trong mỏ bạn đánh rơi: %s. " % ", ".join(lost.map(func(l: Array) -> String:
			return "%d %s" % [l[1], ItemDB.get_item_name(l[0])]))
	var sold := "Thùng bán: +%dG. " % earned if earned > 0 else ""
	var rest := "Thể lực đã hồi đầy!" if wake >= GameState.MAX_ENERGY else "Ngủ chưa đủ, thể lực %d/%d." % [
		wake, GameState.MAX_ENERGY]
	hud.toast(note + sold + "%s bắt đầu. %s Đã lưu game." % [GameTime.date_text(), rest])
	_announce_day()


## Who carried the player home after they passed out: Bác Tám when it was in the mine,
## else the village head Bà Thào, or on some nights another villager they know.
func _rescuer() -> String:
	if GameState.knocked_out:
		return "Bác Tám ở sảnh mỏ"
	var others := Progress.friends_here().filter(func(v: String) -> bool:
		return v != "ong_ba" and TownDB.VILLAGERS.has(v) and not v in TownDB.TOWNSFOLK)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([GameTime.day, "rescue"])
	var who: String = "ong_ba" if others.is_empty() or rng.randf() < 0.5 else others[rng.randi() % others.size()]
	var v: Dictionary = TownDB.VILLAGERS[who]
	return "%s (%s)" % [v.name, v.role] if v.has("role") else v.name


## Morning news: rain, a festival in town, a villager's birthday.
func _announce_day() -> void:
	var news: Array[String] = []
	var mail := hud.mail_text()
	if mail != "":
		news.append(mail)
	if GameTime.weather == "rain":
		news.append("Trời mưa: cây ngoài trời đã được tưới.")
	elif GameTime.weather == "snow":
		news.append("Tuyết rơi.")
	if Progress.net_perks.has("storm_warning"):
		news.append("Đài báo bão: ngày mai %s." % GameTime.WEATHER_NAMES[GameTime.weather_for(GameTime.day + 1)].to_lower())
	if Progress.sand_wind_today():
		news.append("Gió cát thổi vào ruộng: đêm nay cây ngoài trời không lớn. Hàng phi lao mới chắn được gió.")
	var fest := TownDB.festival(GameTime.day)
	if not fest.is_empty():
		news.append("Hôm nay có %s ở làng (%d:00–%d:00)!" % [fest.name, fest.hours[0], fest.hours[1]])
	var bday := TownDB.birthday_of(GameTime.day)
	if bday != "":
		news.append("Hôm nay là sinh nhật %s." % TownDB.VILLAGERS[bday].name)
	if not news.is_empty():
		GameState.notify(" ".join(news))
