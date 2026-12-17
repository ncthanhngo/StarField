class_name Year3Story
extends RefCounted
## The moments of year 3's main quests (story act 3, MQ34-MQ41; lines and days in StoryDB,
## state in Progress.story and Progress.stats) and of the time after the story: the meeting on
## Biển Vàng, the dive to the young coral, the Cầu Ngư offering and Ông Về, mother's second
## visit, the village council and its ending, the old man at the landing. Farm and TownServices
## call in; main plays the last year-end dinner. Nothing here runs for a guest (Visit).

var farm: Farm


func _init(f: Farm) -> void:
	farm = f


func entered(target: String) -> void:
	if Visit.is_guest():
		return
	var h := GameTime.get_day_hour()
	match target:
		"town":
			if GameTime.day == StoryDB.MEETING_DAY and Progress.story.bien_vang == "" \
					and h >= StoryDB.MEETING_HOURS[0] and h < StoryDB.MEETING_HOURS[1]:
				_meeting()
			elif GameTime.day == StoryDB.MOM_Y3_DAY and h >= StoryDB.MOM_HOUR and Progress.stat_value("mom_y3") == 0:
				_mother()
			elif Progress.council_due() and h >= StoryDB.COUNCIL_HOURS[0] and h < StoryDB.COUNCIL_HOURS[1]:
				farm.scene_requested.emit(council_lines(Progress.hold_council()))
			elif h >= StoryDB.EP01_HOURS[0] and h < StoryDB.EP01_HOURS[1]:
				_neighbour_village()
		"ferry":
			if Progress.story.ending != "" and Progress.stat_value("old_man") == 0 and h >= StoryDB.FOG_HOURS[0] \
					and h < StoryDB.FOG_HOURS[1] and Progress.fish_log.size() >= ItemDB.FISH.size():
				Progress.add_stat("old_man")
				farm.scene_requested.emit(StoryDB.OLD_MAN)


# --- MQ35: Biển Vàng ---------------------------------------------------------------

func _meeting() -> void:
	farm.scene_requested.emit(StoryDB.MEETING)
	var options := []
	for c: Array in StoryDB.CHOICES:
		options.append([c[0] if c[0] != "B" or Progress.coop_open() else "", c[1], c[2]])
	var heard: int = Progress.story.views.size()
	var text := "Bạn nói gì với cả làng?"
	if heard < StoryDB.VIEWS_NEEDED:
		text += " (Mới nghe %d/%d người: Đạt, Hải, Ông Lực.)" % [heard, StoryDB.VIEWS_NEEDED]
	farm.choice_requested.emit("Họp làng", text, options,
		func(k: String) -> void:
			var pick := k if k != "" else "A"
			Progress.choose_bien_vang(pick)
			farm.refresh_story_world()
			farm.scene_requested.emit(StoryDB.CHOICE_AFTER[pick]))


# --- After the story: EP01 Làng bên, EP03 Mỏ di sản ------------------------------------

func _neighbour_village() -> void:
	if Progress.story.ending == "" or GameTime.day < StoryDB.EP01_DAY:
		return
	if Progress.stat_value("ep01_met") == 0:
		Progress.add_stat("ep01_met")
		farm.scene_requested.emit(StoryDB.EP01_MEET)
	elif Progress.stat_value("ep01_done") > 0 and Progress.stat_value("ep01_thanks") == 0:
		Progress.add_stat("ep01_thanks")
		GameState.add_gold(StoryDB.EP01_GOLD)
		farm.scene_requested.emit(StoryDB.EP01_THANKS)


func tours_open() -> bool:
	return Progress.story.bien_vang == "B" and Progress.story.ending != "" \
		and Progress.stat_value("tours_led") < StoryDB.TOUR_TALES.size()


## One tour of the heritage mine: the next of ông Bảy's tales, the pay, Đạt's friendship.
func lead_tour() -> void:
	if not tours_open() or Progress.stats.get("tour_day", 0) == GameTime.day:
		return
	var n := Progress.stat_value("tours_led")
	Progress.stats["tour_day"] = GameTime.day
	Progress.add_stat("tours_led")
	GameState.add_gold(StoryDB.TOUR_PAY)
	Progress.add_friendship("anh_bay", StoryDB.TOUR_POINTS)
	if n + 1 == StoryDB.TOUR_TALES.size():
		Progress.add_stat("ep03_done")
	farm.scene_requested.emit(StoryDB.TOUR_TALES[n])
	Progress.check_achievements()


# --- What Biển Vàng leaves behind ----------------------------------------------------
# C: the company fences the east of Bãi Nam to dredge titanium sand; the sand there is closed
# and the sea off it (SITE_SEA) is fished no more. The lobby gets an industrial lift (Mine).
# B: Ông Quyền, a miner and the tour's visitors at the mine's mouth (NewcomerServices).
# A: Ông Quyền leaves (the meeting's scene); nothing changes.

const SITE := Rect2i(42, 17, 14, 3) # Bãi Nam cells fenced off (row 16 stays open to Hang Ông)
const SITE_SEA := Rect2i(42, 20, 14, 10) # Bãi Nam sea cells lost to the dredger
const BARRIER_TEX := "res://assets/sprites/dredge_barrier.png"
const DREDGER_TEX := "res://assets/sprites/dredger.png"
const SITE_SIGN := "Công trường hút cát Biển Vàng. Cấm vào. Ngoài kia tàu hút chạy suốt ngày, cá bỏ đi hết."

var _site: Node2D
var _site_body: StaticBody2D
var _site_sign: Interactable
var _lost_water: Dictionary = {} # world cell -> true: fishable cells the dredger took


func build_sites() -> void:
	var z: Zone = farm.zones["bai_nam"]
	var origin := Vector2i(z.position / 16)
	_site = Node2D.new()
	_site.name = "DredgeSite"
	z.add_child(_site)
	var barrier: Texture2D = load(BARRIER_TEX)
	var fence: Array[Vector2i] = []
	for x in range(SITE.position.x, SITE.end.x):
		fence.append(Vector2i(x, SITE.position.y))
	for y in range(SITE.position.y + 1, SITE.end.y):
		fence.append(Vector2i(SITE.position.x, y))
	for c in fence:
		var s := Sprite2D.new()
		s.texture = barrier
		s.offset = Vector2(0, -8)
		s.position = Vector2(c * 16) + Vector2(8, 14)
		_site.add_child(s)
	var dredger := Sprite2D.new()
	dredger.texture = load(DREDGER_TEX)
	dredger.position = Vector2((SITE_SEA.position + Vector2i(6, 3)) * 16)
	dredger.material = farm.map.sway(0.3)
	_site.add_child(dredger)
	_site_body = StaticBody2D.new()
	z.add_rect_shape(_site_body, Rect2(Vector2(SITE.position * 16), Vector2(SITE.size * 16)))
	z.add_child(_site_body)
	_site_sign = z.add_interactable("Biển công trường Biển Vàng", Rect2(Vector2(SITE.position * 16) - Vector2(8, 16), Vector2(24, 24)))
	_site_sign.needs_interact = true
	_site_sign.interacted.connect(func() -> void:
		if farm.zone == "bai_nam":
			farm.dialogue_requested.emit("Biển công trường", SITE_SIGN))
	for y in range(SITE_SEA.position.y, SITE_SEA.end.y):
		for x in range(SITE_SEA.position.x, SITE_SEA.end.x):
			var c := origin + Vector2i(x, y)
			if farm.map.fishable.has(c):
				_lost_water[c] = true


func site_open() -> bool:
	return Progress.story.get("bien_vang", "") == "C"


func refresh_sites() -> void:
	var on := site_open()
	_site.visible = on
	_site_body.collision_layer = 1 if on else 0
	_site_sign.collision_layer = 4 if on else 0
	for c: Vector2i in _lost_water:
		if on:
			farm.map.fishable.erase(c)
		else:
			farm.map.fishable[c] = true


# --- MQ39 ----------------------------------------------------------------------

func _mother() -> void:
	Progress.add_stat("mom_y3")
	var stays: bool = Progress.hearts("chu_tu") >= StoryDB.STAY_HEARTS
	if stays:
		Progress.add_stat("mother_moves_back")
	farm.scene_requested.emit(StoryDB.MOM_Y3 + (StoryDB.MOM_STAYS if stays else StoryDB.MOM_GOES))


# --- MQ40 ----------------------------------------------------------------------

## The council: the report of three years, a word from each villager at SPEAK_HEARTS, the
## Điểm Làng and Bà Thào's announcement of `ending` (StoryDB.ENDINGS row).
func council_lines(ending: Array) -> Array:
	var lines: Array = StoryDB.COUNCIL_OPEN.duplicate()
	var report: Array[String] = []
	for p: Array in Progress.village_score():
		report.append("%s: %d" % p)
	lines.append(["ong_ba", "Báo cáo ba năm. " + "; ".join(report.slice(0, report.size() - 1)) + "."])
	for v: String in StoryDB.COUNCIL_WORDS:
		if Progress.hearts(v) >= StoryDB.SPEAK_HEARTS:
			lines.append([v, StoryDB.COUNCIL_WORDS[v]])
	lines.append(["ong_ba", "Điểm Làng: %d. %s: %s" % [Progress.village_score()[-1][1], ending[2], ending[3]]])
	return lines + StoryDB.COUNCIL_CLOSE


# --- talking ---------------------------------------------------------------------

## A talk with villager `v`. True when the story took it.
func talked(v: Villager) -> bool:
	if Visit.is_guest():
		return false
	if Progress.hear_view(v.id):
		Progress.talk(v.id)
		farm.dialogue_requested.emit(v.data.name, StoryDB.VIEWS[v.id] + " (đã nghe %d/%d)" % [
			Progress.story.views.size(), StoryDB.VIEWS_NEEDED])
		return true
	if v.id == "ong_quyen" and tours_open():
		if Progress.stats.get("tour_day", 0) == GameTime.day:
			Progress.talk(v.id)
			farm.dialogue_requested.emit(v.data.name, "Hôm nay đủ đoàn rồi. Mai cháu ghé nhé.")
		else:
			farm.choice_requested.emit(v.data.name, StoryDB.TOUR_ASK + " (tour %d/%d)" % [Progress.stat_value("tours_led") + 1,
				StoryDB.TOUR_TALES.size()], [["tour", "Dẫn tour", ""], ["", "Để hôm khác", ""]],
				func(k: String) -> void: if k == "tour": lead_tour())
		return true
	if v.id == "be_na" and preparing() and Progress.stat_value("ba_trao") < BaTrao.ROUNDS:
		farm.choice_requested.emit(v.data.name, StoryDB.BA_TRAO_ASK,
			[["sing", "Tập hát (lượt %d/%d)" % [Progress.stat_value("ba_trao") + 1, BaTrao.ROUNDS], ""], ["", "Để sau", ""]],
			func(k: String) -> void:
				if k == "sing":
					farm.ba_trao_requested.emit(Progress.stat_value("ba_trao")))
		return true
	if v.id == "hai" and GameTime.day >= StoryDB.CORAL_DAY and Progress.story.reef >= StoryDB.CORAL_REEF \
			and Progress.stat_value("coral_seen") == 0:
		Progress.talk(v.id)
		Progress.add_stat("coral_seen")
		Progress.add_friendship("hai", TownDB.POINTS_PER_HEART)
		farm.scene_requested.emit(StoryDB.CORAL)
		return true
	return false


# --- the đình: Lễ Cầu Ngư of year 3 on (MQ37, MQ38) -------------------------------

## The days of preparing Lễ Cầu Ngư in year 3 (MQ37), until the whales have come.
func preparing() -> bool:
	return GameTime.day >= StoryDB.PREP_DAY and GameTime.day <= StoryDB.FESTIVAL_DAY and Progress.stat_value("ong_ve") == 0


## The bả trạo practice ended with `rounds` passed in all (BaTraoPanel); passed rounds stay.
func ba_trao_done(rounds: int) -> void:
	if rounds <= Progress.stat_value("ba_trao"):
		return
	Progress.story["ba_trao"] = mini(rounds, BaTrao.ROUNDS)
	if rounds >= BaTrao.ROUNDS:
		farm.dialogue_requested.emit("Bé Na", StoryDB.BA_TRAO_READY)
	Progress.check_achievements()


## Hangs the lanterns in the bag along the ferry landing, up to StoryDB.LANTERNS in all.
func hang_lanterns() -> void:
	var hung := Progress.stat_value("lanterns_hung")
	if not preparing() and hung < StoryDB.LANTERNS:
		farm.dialogue_requested.emit("Dây đèn dọc bến", "Đèn lồng chỉ treo trong những ngày chuẩn bị Lễ Cầu Ngư.")
		return
	if hung >= StoryDB.LANTERNS:
		farm.dialogue_requested.emit("Dây đèn dọc bến", "Hai mươi chiếc đèn lồng đỏ đã treo kín dọc bến.")
		return
	var n := mini(GameState.count_of("den_long"), StoryDB.LANTERNS - hung)
	if n == 0:
		farm.dialogue_requested.emit("Dây đèn dọc bến", "Đã treo %d/%d đèn. Làm đèn lồng ở bảng Chế tạo (3 sợi cỏ, 1 gỗ được 2 chiếc)." % [hung, StoryDB.LANTERNS])
		return
	GameState.remove_item("den_long", n)
	Progress.story["lanterns"] = hung + n
	farm.ferry.refresh_lanterns(hung + n)
	Sfx.play("pick")
	GameState.notify("Treo thêm %d đèn lồng (%d/%d)." % [n, hung + n, StoryDB.LANTERNS])
	Progress.check_achievements()


## Friends who may still be asked to stand beside the player (StoryDB.GUEST_HEARTS and more),
## the closest first.
func guest_choices() -> Array[String]:
	var asked: Array = Progress.story.get("guests", [])
	var out: Array[String] = Progress.friends_here().filter(func(id: String) -> bool:
		return not asked.has(id) and Progress.hearts(id) >= StoryDB.GUEST_HEARTS)
	out.sort_custom(func(a: String, b: String) -> bool: return Progress.friendship.get(a, 0) > Progress.friendship.get(b, 0))
	return out


func guests_open() -> bool:
	return preparing() and Progress.stat_value("cau_ngu_guests") < StoryDB.GUESTS


## The đình's "who stands beside you" choice: one friend each time, the six closest offered.
func ask_guests() -> void:
	var options := []
	for id: String in guest_choices().slice(0, 6):
		options.append([id, "%s (%d tim)" % [TownDB.VILLAGERS[id].name, Progress.hearts(id)], ""])
	if options.is_empty():
		farm.dialogue_requested.emit("Ông Từ Kha", "Chưa có ai đủ thân (%d tim) để mời đứng cạnh. Cháu làm quen thêm với bà con nhé." % StoryDB.GUEST_HEARTS)
		return
	options.append(["", "Để sau", ""])
	farm.choice_requested.emit("Ông Từ Kha", StoryDB.GUEST_ASK % [Progress.stat_value("cau_ngu_guests"), StoryDB.GUESTS], options,
		func(k: String) -> void: invite(k))


func invite(id: String) -> void:
	if id == "" or not guests_open():
		return
	var asked: Array = Progress.story.get("guests", [])
	asked.append(id)
	Progress.story["guests"] = asked
	Progress.add_friendship(id, 50)
	GameState.notify("%s nhận lời đứng cạnh bạn trong lễ Cầu Ngư." % TownDB.VILLAGERS[id].name)
	Progress.check_achievements()


## The guests at the head of the pier in the Ông Về scene: who stands there, and a word each.
func guest_lines() -> Array:
	var asked: Array = Progress.story.get("guests", [])
	if asked.is_empty():
		return []
	var names: Array = asked.map(func(id: String) -> String: return TownDB.VILLAGERS[id].name)
	var out := [["", "%s đứng cạnh bạn ở đầu cầu tàu, dưới hàng đèn lồng đỏ." % ", ".join(names)]]
	for id: String in asked:
		out.append([id, StoryDB.GUEST_WORDS.get(id, StoryDB.GUEST_WORD)])
	return out


func offering_open() -> bool:
	return GameTime.day >= StoryDB.PREP_DAY and Progress.stat_value("offering_ready") == 0


func give_offering() -> void:
	var why := Progress.give_offering()
	if why != "":
		farm.dialogue_requested.emit("Lễ vật Cầu Ngư", why)
		return
	Sfx.play("coin")
	farm.dialogue_requested.emit("Ông Từ Kha", "Mâm lễ đủ rồi. Hạ 16 cháu mang cá ra đình dâng Ông nhé.")


## After the fish is offered at Lễ Cầu Ngư (TownServices.offer_fish): what plays this year.
## From the offering on, the whales come once the sea is alive (MQ38), else "next year".
func after_offering(fish_line: Array) -> Array:
	if Progress.stat_value("offering_ready") == 0 or Progress.stat_value("ong_ve") > 0:
		return [fish_line] + StoryDB.CAU_NGU
	if Progress.ong_ve_ready():
		Progress.add_stat("ong_ve")
		return [fish_line] + StoryDB.ONG_VE.slice(0, 2) + guest_lines() + StoryDB.ONG_VE.slice(2)
	return [fish_line] + StoryDB.CAU_NGU + [["", StoryDB.ONG_VE_LATER]]
