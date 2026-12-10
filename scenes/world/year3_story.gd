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
			farm.scene_requested.emit(StoryDB.CHOICE_AFTER[pick]))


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
	if v.id == "hai" and GameTime.day >= StoryDB.CORAL_DAY and Progress.story.reef >= StoryDB.CORAL_REEF \
			and Progress.stat_value("coral_seen") == 0:
		Progress.talk(v.id)
		Progress.add_stat("coral_seen")
		Progress.add_friendship("hai", TownDB.POINTS_PER_HEART)
		farm.scene_requested.emit(StoryDB.CORAL)
		return true
	return false


# --- the đình: Lễ Cầu Ngư of year 3 on (MQ37, MQ38) -------------------------------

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
		return [fish_line] + StoryDB.ONG_VE
	return [fish_line] + StoryDB.CAU_NGU + [["", StoryDB.ONG_VE_LATER]]
