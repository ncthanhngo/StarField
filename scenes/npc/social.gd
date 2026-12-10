class_name Social
extends RefCounted
## What happens when the player presses E at a villager: with an item in hand (not a
## tool) it becomes a gift, otherwise they talk. During a festival the host (Bà Thào) hands
## out the festival's gift once a year and starts its timed game (FestivalGames); at Tết
## everyone gives lucky money the first time you greet them. Replies go out through
## Farm.dialogue_requested / choice_requested.

const HOST := "ong_ba"

var farm: Farm # a Node: no reference cycle with this RefCounted


func _init(owner_farm: Farm) -> void:
	farm = owner_farm


func interact(v: Villager) -> void:
	v.look_at_point(farm.player.global_position)
	if Visit.is_guest(): # the host's village: a greeting, no gifts, hearts or story
		Sfx.play("talk")
		farm.dialogue_requested.emit(v.data.name, "Cháu là khách của %s hả? Cứ tự nhiên như ở nhà nhé." % Visit.host_name)
		return
	var held := GameState.selected_id()
	if _story_beat(v, held) or farm.story.talked(v) or farm.story3.talked(v):
		return
	if held != "" and ItemDB.get_type(held) == ItemDB.TYPE_KEEPSAKE:
		_show_keepsake(v, held)
	elif held != "" and ItemDB.get_type(held) != ItemDB.TYPE_TOOL:
		_gift(v, held)
	else:
		_talk(v)


## Main-quest moments in a talk: handing over what the chapter brings this villager, and
## the photo shown to Ông Lực in the evening (MQ15). True when one played.
func _story_beat(v: Villager, held: String) -> bool:
	var given := Progress.give_to(v.id)
	if not given.is_empty():
		Progress.talk(v.id)
		Sfx.play("coin")
		farm.dialogue_requested.emit(v.data.name, "%s nhận lấy, gật đầu: \"Được rồi. Để ông.\" (%s)" % [v.data.name, "; ".join(given)])
		return true
	if v.id == "chu_tu" and held == "anh_cu" and Progress.memories.has("photo") and Progress.stat_value("luc_story") == 0:
		Progress.talk(v.id)
		Sfx.play("talk")
		if Progress.hearts(v.id) < StoryDB.LUC_HEARTS:
			farm.dialogue_requested.emit(v.data.name, StoryDB.LUC_LATER + " (Cần Ông Lực %d tim: ông thích quặng, than, đồ rèn.)" % StoryDB.LUC_HEARTS)
		elif GameTime.get_day_hour() < StoryDB.LUC_HOUR:
			farm.dialogue_requested.emit(v.data.name, StoryDB.LUC_EVENING)
		else:
			Progress.add_stat("luc_story")
			Progress.add_friendship(v.id, 100)
			farm.scene_requested.emit(StoryDB.LUC_STORY)
		return true
	return false


## A family keepsake in hand is shown, never given (MemoryDB): the one who knows it tells
## its story and the memory is learnt; anyone else shakes their head.
func _show_keepsake(v: Villager, item: String) -> void:
	Progress.talk(v.id)
	Sfx.play("talk")
	var line := Progress.show_keepsake(v.id)
	if line == "":
		var m := MemoryDB.by_item(item)
		line = "%s nhìn %s một lúc rồi lắc đầu: \"Cái này thì chịu. Hỏi người khác xem.\"" % [
			v.data.name, ItemDB.get_item_name(item).to_lower()]
		if not m.is_empty() and Progress.memories.has(m.id):
			line = "\"Giữ cho kỹ nhé.\""
	farm.dialogue_requested.emit(v.data.name, line)


func _talk(v: Villager) -> void:
	var first := Progress.talk(v.id)
	var text := _line(v.id)
	var at_fest := farm.town.is_festival_now(GameTime.day, GameTime.get_day_hour())
	var fest := TownDB.festival(GameTime.day)
	if v.id == HOST and at_fest:
		text = _festival_prize()
		var legend := _legend_now(fest)
		if not legend.is_empty():
			Sfx.play("talk")
			farm.scene_requested.emit([[HOST, text]] + legend)
			return
		if farm.games.can_start():
			Sfx.play("talk")
			farm.choice_requested.emit(v.data.name, text, [["start", "Tham gia ngay", ""], ["", "Để sau", ""]],
				func(k: String) -> void: if k == "start": farm.games.start())
			return
	elif at_fest and fest.id == "tet" and first:
		var money := TownDB.LUCKY_MONEY + TownDB.LUCKY_MONEY_PER_HEART * Progress.hearts(v.id)
		GameState.add_gold(money)
		Sfx.play("coin")
		text = "Chúc mừng năm mới! An khang thịnh vượng nhé. Lì xì cho cháu %dG lấy may." % money
	elif TownDB.birthday_of(GameTime.day) == v.id:
		text = "Hôm nay là sinh nhật %s đó! %s" % [v.data.name, text]
	Sfx.play("talk")
	if first:
		farm.fx.float_text(v.global_position + Vector2(0, -34), "+%d" % TownDB.TALK_POINTS, Color("ff9ac0"))
	farm.dialogue_requested.emit(v.data.name, text)


func _gift(v: Villager, item: String) -> void:
	var taste := Progress.give_gift(v.id, item)
	if taste == "":
		farm.dialogue_requested.emit(v.data.name, "Hôm nay con/cháu tặng rồi mà. Để mai nhé!")
		return
	if taste == "week":
		farm.dialogue_requested.emit(v.data.name, "Tuần này con/cháu tặng nhiều quá rồi. Cứ ghé chơi là vui rồi!")
		return
	GameState.remove_at(GameState.selected, 1)
	var reply: String = TownDB.GIFT_REPLIES[taste] % v.data.name
	if TownDB.birthday_of(GameTime.day) == v.id:
		reply += " Lại đúng ngày sinh nhật nữa chứ!"
	Sfx.play("coin" if taste in ["love", "like"] else "error")
	farm.fx.float_text(v.global_position + Vector2(0, -34), "%+d" % (TownDB.GIFT_POINTS[taste] *
		(TownDB.BIRTHDAY_FACTOR if TownDB.birthday_of(GameTime.day) == v.id else 1)),
		Color("ff9ac0") if taste != "hate" else Color("9a9aa8"))
	farm.dialogue_requested.emit(v.data.name, reply)


## The day's line, from the highest heart tier reached.
func _line(id: String) -> String:
	var lines: Dictionary = TownDB.VILLAGERS[id].lines
	var tier := 0
	for t: int in lines:
		if Progress.hearts(id) >= t:
			tier = maxi(tier, t)
	var pool: Array = lines[tier]
	return pool[(GameTime.day + id.length()) % pool.size()]


## The legend part due at this festival (once a year, after its gift), or [].
func _legend_now(fest: Dictionary) -> Array:
	var key := "%s:legend:%d" % [fest.id, GameTime.year()]
	if not fest.get("legend", false) or Progress.festival_prizes.has(key) \
			or not Progress.festival_prizes.has("%s:%d" % [fest.id, GameTime.year()]):
		return []
	Progress.festival_prizes[key] = true
	Progress.add_stat("legend_parts")
	return TownDB.legend(GameTime.year())


func _festival_prize() -> String:
	var fest := TownDB.festival(GameTime.day)
	var key := "%s:%d" % [fest.id, GameTime.year()]
	if Progress.festival_prizes.has(key):
		return "Chúc cháu vui hội %s! Nhớ ghé quầy hàng nhé." % fest.name
	var item: String = fest.reward[0]
	var count: int = fest.reward[1]
	if not GameState.can_fit(item):
		return "Túi cháu đầy rồi, dọn bớt rồi quay lại nhận quà hội nhé."
	Progress.festival_prizes[key] = true
	GameState.add_item(item, count)
	Progress.add_stat("festivals")
	return "Chào mừng tới %s! %s Quà của làng tặng cháu: %d %s." % [fest.name, fest.info, count,
		ItemDB.get_item_name(item)]
