class_name Year2Story
extends RefCounted
## The moments of year 2's main quests (story act 2, MQ19-MQ33; lines and days in StoryDB,
## state in Progress.story and Progress.stats) that happen where the player goes: coming into a
## zone, knocking at a shop, talking to a villager, the boat, the whale calf on Bãi Nam, the
## night the storm passes. Farm calls in; nothing here runs for a guest (Visit).

const KITCHEN_STEP := 10 # produce given at a time
const CALF_CELL := Vector2i(20, 17) # on Bãi Nam's sand, above the waterline
const REEF_CELL := Vector2i(34, 19) # the reef's sign, at the water's edge of Bãi Nam

var farm: Farm
var calf: Interactable
var _calf_sprite: Sprite2D
var reef: Interactable
var _reef_sign: Sprite2D


func _init(f: Farm) -> void:
	farm = f


## The calf's place on Bãi Nam (hidden but on WHALE_DAY).
func build() -> void:
	var z: Zone = farm.zones["bai_nam"]
	var foot := Vector2(CALF_CELL * 16) + Vector2(8, 14)
	_calf_sprite = Sprite2D.new()
	_calf_sprite.texture = load("res://assets/sprites/whale_calf.png")
	_calf_sprite.position = foot - Vector2(0, 10)
	z.add_child(_calf_sprite)
	calf = z.add_interactable("Cá voi con mắc cạn", Rect2(foot - Vector2(24, 20), Vector2(48, 22)))
	calf.interacted.connect(calf_used)
	_reef_sign = Sprite2D.new()
	_reef_sign.texture = load("res://assets/sprites/signpost.png")
	_reef_sign.offset = Vector2(0, -_reef_sign.texture.get_height() * 0.5)
	_reef_sign.position = Vector2(REEF_CELL * 16) + Vector2(8, 14)
	z.add_child(_reef_sign)
	reef = z.add_interactable("Rạn nhân tạo", Rect2(Vector2(REEF_CELL * 16) - Vector2(4, 8), Vector2(24, 24)))
	reef.needs_interact = true
	reef.interacted.connect(reef_used)
	refresh_calf()


func refresh_calf() -> void:
	var built: bool = Progress.projects.has("ran")
	_reef_sign.visible = built
	reef.set_deferred("monitorable", built)
	var on: bool = GameTime.day == StoryDB.WHALE_DAY and Progress.stats.get("whale_saved", 0) == 0
	_calf_sprite.visible = on
	calf.set_deferred("monitorable", on)


func _guest() -> bool:
	return Visit.is_guest()


# --- coming into a zone ------------------------------------------------------------

func entered(target: String) -> void:
	if _guest():
		return
	var h := GameTime.get_day_hour()
	match target:
		"ferry":
			if Progress.boat_ready():
				_launch()
			elif Progress.stats.get("dolphins_seen", 0) == 0 and Progress.story.reef >= 1 and h >= StoryDB.DOLPHIN_HOUR \
					and TownDB.festival(GameTime.day).get("id", "") == "cau_ngu" and GameTime.year() >= 2:
				Progress.add_stat("dolphins_seen")
				Progress.add_friendship("su_tinh", TownDB.POINTS_PER_HEART)
				farm.scene_requested.emit(StoryDB.DOLPHINS)
		"town":
			if _mom_comes(h):
				Progress.add_stat("mom_story")
				farm.scene_requested.emit(StoryDB.MOM)
			elif _meeting_now(h):
				Progress.add_stat("grandfather_cleared")
				for v: String in Progress.friends_here():
					Progress.add_friendship(v, StoryDB.CLEAR_POINTS)
				farm.scene_requested.emit(StoryDB.CLEAR)
		"sea_isle":
			if Progress.stats.get("boat_launched", 0) > 0 and Progress.stats.get("wreck_found", 0) == 0:
				Progress.add_stat("wreck_found")
				farm.scene_requested.emit(StoryDB.WRECK)
		"bat_cave":
			if Progress.stat_value("mom_story") > 0 and GameTime.day >= StoryDB.IRON_BOX_DAY and not Progress.memories.has("letter") \
					and h >= StoryDB.IRON_BOX_HOURS[0] and h < StoryDB.IRON_BOX_HOURS[1]:
				GameState.add_item("thu_ong_bay", 1)
				Progress.found_keepsake("thu_ong_bay")
				farm.scene_requested.emit(StoryDB.IRON_BOX)
		"house":
			if _roof_due():
				_offer_roof()
		"bai_nam":
			refresh_calf()
			if _calf_sprite.visible:
				if h >= StoryDB.WHALE_LATE: # the village did not wait: the player sees the end
					_save_calf(true)
				else:
					GameState.notify(StoryDB.WHALE_FOUND + " (%d/%d người, %d/%d lần dội nước)" % [
						Progress.story.whale_called.size(), StoryDB.WHALE_HELPERS, Progress.story.whale_wet, StoryDB.WHALE_WET])


func _mom_comes(h: float) -> bool:
	return GameTime.day == StoryDB.MOM_DAY and h >= StoryDB.MOM_HOUR and Progress.stat_value("mom_story") == 0 \
		and Progress.memories.has("photo") and Progress.hearts("chu_tu") >= StoryDB.MOM_HEARTS


func _meeting_now(h: float) -> bool:
	var day: int = Progress.meeting_day()
	return day > 0 and GameTime.day >= day and h >= StoryDB.CLEAR_HOURS[0] and h < StoryDB.CLEAR_HOURS[1] \
		and Progress.stat_value("grandfather_cleared") == 0 and Progress.hearts("chu_tu") >= StoryDB.CLEAR_HEARTS


# --- the boat (MQ23, MQ27) -----------------------------------------------------------

func _launch() -> void:
	var options := []
	for n: String in StoryDB.BOAT_NAMES:
		options.append([n, n, ""])
	farm.scene_requested.emit(StoryDB.LAUNCH)
	farm.choice_requested.emit("Đặt tên ghe", "Ghe mới của bạn tên là gì?", options,
		func(k: String) -> void:
			Progress.launch_boat(k if k != "" else StoryDB.BOAT_NAMES[0])
			var after: Array = StoryDB.LAUNCH_AFTER.duplicate(true)
			after[0][1] = after[0][1] % Progress.story.boat_name
			farm.scene_requested.emit(after))


## The boat at the farm's dock: rows to Hòn Nghê once launched; in the storm it is pulled up.
func boat_used(row: Callable) -> void:
	if Progress.storm_today() or GameTime.day == StoryDB.STORM_DAYS[0] - 1:
		if Progress.stats.get("boat_launched", 0) > 0 and not Progress.story.boat_pulled:
			farm.choice_requested.emit("Ghe nhà", "Bão sắp vào. Kéo ghe lên bờ, buộc chặt?",
				[["pull", "Kéo ghe lên", ""], ["", "Thôi", ""]],
				func(k: String) -> void:
					if k == "pull" and GameState.use_energy(10):
						Progress.story.boat_pulled = true
						Sfx.play("plant")
						GameState.notify("Ghe đã nằm trên bờ, dây buộc vào gốc phi lao."))
		else:
			farm.dialogue_requested.emit("Ghe nhà", "Biển động. Không ai ra khơi ngày bão.")
		return
	if not Progress.boat_usable():
		var text := _boatyard_hint()
		if Progress.stats.get("boat_launched", 0) > 0:
			text = "Ghe đang nằm ở xưởng Ông Lực sửa, %s mới xong." % ProgressionDB.date_of(Progress.story.boat_repair)
		farm.dialogue_requested.emit("Thuyền nhà", text)
		return
	row.call()


## Where the new boat comes from, before it is launched: the boatyard is given at the đình
## (ProjectDB "xuong_ghe"), then the launch at Bến Ghe BOAT_DAYS later.
func _boatyard_hint() -> String:
	if Progress.projects.has("xuong_ghe"):
		return "Ghe mới đang đóng ở xưởng, %s ra Bến Ghe dự lễ hạ thủy." % \
			ProgressionDB.date_of(Progress.projects.xuong_ghe + StoryDB.BOAT_DAYS)
	var text := "Chiếc thuyền cũ mục nát, không chèo ra biển được. Phải dựng lại xưởng đóng ghe: góp ở đình làng " \
		+ "200 gỗ, 30 thỏi đồng, 20 thỏi sắt, 15.000G (cần Ông Lực 5 tim)."
	var why := Progress.project_block("xuong_ghe")
	return text + (" " + why if why != "" else " Đủ cả rồi, ra đình góp thôi.")


# --- the storm (MQ27) ----------------------------------------------------------------

func _roof_due() -> bool:
	return not Progress.story.roof_tied and GameTime.day >= StoryDB.STORM_DAYS[0] - 3 and GameTime.day <= StoryDB.STORM_DAYS[-1]


func _offer_roof() -> void:
	farm.choice_requested.emit("Mái nhà", "Bão sắp tới. Chằng mái nhà cần %d dây thừng (có %d)." % [
		StoryDB.STORM_ROPE, GameState.count_of("day_thung")], [["tie", "Chằng mái", ""], ["", "Để sau", ""]],
		func(k: String) -> void:
			if k != "tie":
				return
			if GameState.count_of("day_thung") < StoryDB.STORM_ROPE:
				GameState.notify("Chưa đủ dây thừng. Tạp hóa Cô Mai có bán.")
				Sfx.play("error")
				return
			GameState.remove_item("day_thung", StoryDB.STORM_ROPE)
			Progress.story.roof_tied = true
			Sfx.play("plant")
			GameState.notify("Mái nhà đã chằng chắc. Ruộng ngoài trời có mái che gió đỡ hơn."))


## The night the storm passes (called before the day turns): an untied roof costs a share of
## the crops in the open.
func night() -> void:
	if GameTime.day != StoryDB.STORM_DAYS[-1] or Progress.story.roof_tied:
		return
	var lost := 0
	var k := 0
	for cell: Vector2i in farm.plots:
		var p: Dictionary = farm.plots[cell]
		if p.crop == "" or farm.greenhouse_beds.has(cell):
			continue
		k += 1
		if fmod(k * StoryDB.STORM_LOSS, 1.0) == 0.0: # every other crop
			p.crop = ""
			p.growth = 0
			if p.sprite != null:
				p.sprite.queue_free()
				p.sprite = null
			farm._refresh_plot(cell)
			lost += 1
	if lost > 0:
		GameState.notify("Bão quật hỏng %d cây ngoài ruộng." % lost)


# --- the shops: the storm night, the shared kitchen ----------------------------------

## A shop door knocked at. True when the story took it (the player does not go in).
func knock(shop: String) -> bool:
	if _guest():
		return false
	if shop in StoryDB.STORM_HOUSES and Progress.storm_today() and GameTime.get_day_hour() >= StoryDB.STORM_NIGHT_HOUR:
		var why := Progress.help_in_storm(shop)
		if why == "":
			Sfx.play("door")
			GameState.use_energy(8)
			farm.scene_requested.emit(StoryDB.STORM_KNOCK)
			GameState.notify("Đã giúp %d/%d nhà." % [Progress.story.storm_helped.size(), StoryDB.STORM_HELP])
		else:
			GameState.notify(why)
		return true
	if shop == "diner" and Progress.kitchen_open():
		farm.choice_requested.emit("Bếp chung của Tùng", StoryDB.KITCHEN_LINE + " (đã góp %d)" % Progress.story.kitchen,
			[["give", "Góp %d nông sản" % KITCHEN_STEP, ""], ["in", "Vào quán", ""], ["", "Thôi", ""]],
			func(k: String) -> void:
				if k == "give":
					var n := Progress.give_kitchen(KITCHEN_STEP)
					if n == 0:
						GameState.notify("Trong túi không có nông sản nào.")
					else:
						Sfx.play("coin")
						GameState.notify("Đã góp %d nông sản vào bếp chung (tổng %d)." % [n, Progress.story.kitchen])
				elif k == "in":
					farm.enter_shop_now("diner"))
		return true
	return false


# --- talking ---------------------------------------------------------------------

## A talk with villager `v`. True when the story took it.
func talked(v: Villager) -> bool:
	if _guest():
		return false
	_first_footing(v)
	if v.id == "ba_sau" and _is_tet() and GameTime.year() == 2 and Progress.stats.get("tet_banh", 0) == 0:
		Progress.talk(v.id)
		Progress.add_stat("tet_banh")
		farm.scene_requested.emit(StoryDB.TET_BANH_SCENE)
		GameState.add_item("banh_tet", StoryDB.TET_BANH)
		GameState.notify("+%d Bánh tét" % StoryDB.TET_BANH)
		return true
	if Progress.call_for_whale(v.id):
		Progress.talk(v.id)
		farm.dialogue_requested.emit(v.data.name, StoryDB.WHALE_CALLED + " (%d/%d)" % [
			Progress.story.whale_called.size(), StoryDB.WHALE_HELPERS])
		return true
	if v.id == "anh_bay" and GameTime.day >= StoryDB.MINERS_DAY and Progress.stats.get("pump", 0) == 0:
		Progress.talk(v.id)
		_miners()
		return true
	if v.id == "be_na" and _is_tet() and GameTime.year() == 2 \
			and Progress.stats.get("tet_lixi", 0) == 0:
		Progress.talk(v.id)
		if GameState.gold < StoryDB.TET_LIXI:
			return false
		GameState.spend_gold(StoryDB.TET_LIXI)
		Progress.add_stat("tet_lixi")
		Progress.add_friendship(v.id, 100)
		farm.dialogue_requested.emit(v.data.name, StoryDB.TET_NA)
		return true
	return false


func _is_tet() -> bool:
	return TownDB.festival(GameTime.day).get("id", "") == "tet"


## Xông đất: on Tết from year 2, the first villager greeted gains a heart (once a year). Does not
## end the talk: their usual greeting and lucky money follow.
func _first_footing(v: Villager) -> void:
	if not _is_tet() or GameTime.year() < 2 or Progress.story.get("xong_dat", 0) >= GameTime.year():
		return
	Progress.story["xong_dat"] = GameTime.year()
	Progress.add_stat("xong_dat")
	Progress.add_friendship(v.id, TownDB.POINTS_PER_HEART)
	GameState.notify(StoryDB.XONG_DAT % v.data.name)


func _miners() -> void:
	farm.scene_requested.emit(StoryDB.MINERS)
	var options := []
	for c: Array in StoryDB.MINERS_CHOICES:
		var locked: bool = c[0] == "coop" and Progress.hearts("anh_bay") < StoryDB.MINERS_COOP_HEARTS
		options.append([c[0] if not locked else "", c[1], c[2]])
	farm.choice_requested.emit("Hai người thợ mỏ", "Bạn đứng về phía nào?", options,
		func(k: String) -> void:
			if k == "":
				return
			Progress.story.mine_choice = k
			if k == "coop":
				Progress.add_stat("option_coop_mine")
			Progress.add_stat("pump")
			farm.scene_requested.emit(StoryDB.MINERS_AFTER[k] + StoryDB.PUMP))


# --- the reef (MQ24) ---------------------------------------------------------------

func reef_used() -> void:
	if _guest():
		return
	var text := "Rạn cấp %d/%d. Mỗi mùa thả %d đá + %d quặng sắt thì mùa sau rạn lên một cấp." % [Progress.story.reef,
		Progress.reef_max(), StoryDB.REEF_SEASON.stone, StoryDB.REEF_SEASON.iron_ore]
	farm.choice_requested.emit("Rạn nhân tạo", text, [["drop", "Thả đá xuống rạn", ""], ["", "Thôi", ""]],
		func(k: String) -> void:
			if k != "drop":
				return
			var why := Progress.drop_reef()
			if why != "":
				GameState.notify(why)
				Sfx.play("error")
				return
			Sfx.play("water")
			farm.scene_requested.emit(StoryDB.REEF_DROP))


# --- the whale calf (MQ28) ---------------------------------------------------------

func calf_used() -> void:
	if _guest():
		return
	var called: int = Progress.story.whale_called.size()
	if GameState.selected_id() == "watering_can":
		if GameState.use_energy(2):
			Progress.story.whale_wet += 1
			Sfx.play("water")
	if called >= StoryDB.WHALE_HELPERS and Progress.story.whale_wet >= StoryDB.WHALE_WET:
		_save_calf(false)
		return
	var need: Array[String] = []
	if called < StoryDB.WHALE_HELPERS:
		need.append("gọi thêm %d người trong làng (nói chuyện với họ)" % (StoryDB.WHALE_HELPERS - called))
	if Progress.story.whale_wet < StoryDB.WHALE_WET:
		need.append("cầm bình tưới dội nước thêm %d lần" % (StoryDB.WHALE_WET - Progress.story.whale_wet))
	farm.dialogue_requested.emit("Cá voi con", "Nó thở khó nhọc, mắt nhìn bạn. Còn phải: %s." % "; ".join(need))


func _save_calf(late: bool) -> void:
	Progress.add_stat("whale_saved")
	Progress.add_friendship("su_tinh", TownDB.POINTS_PER_HEART)
	refresh_calf()
	farm.scene_requested.emit(StoryDB.WHALE_LATE_LINES if late else StoryDB.WHALE)


# --- the deepest floor (MQ32) ------------------------------------------------------

## The plan came out of floor 120's chest: the niche, and the crack to Hang Ông.
func plan_found() -> void:
	farm.scene_requested.emit(StoryDB.DEEPEST)
	farm.choice_requested.emit("Khe đá", "Đi theo tiếng sóng?", [["go", "Đi ra Hang Ông", ""], ["", "Ở lại", ""]],
		func(k: String) -> void:
			if k == "go":
				farm.travel_requested.emit("hang_ong"))
