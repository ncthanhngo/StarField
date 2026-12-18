class_name VillageNet
extends RefCounted
## The game side of "Mạng lưới Về Làng" (NetworkDB): reads the group's board, gives from the bag,
## claims milestones once (the server remembers), sends and receives gifts, reports contest
## catches. Every call goes through Backend; offline or without a group they return an error
## and change nothing.

## The last board read: {"week", "quests": {key: {"total", "by", "names"}}, "claims": {key: [steps]}}.
static var last: Dictionary = {}


static func ready_to_use() -> bool:
	return Backend.online and Backend.group_id != ""


static func refresh() -> Dictionary:
	if not ready_to_use():
		return {"error": "offline"}
	var keys: Array = [NetworkDB.weekly_key(NetworkDB.week_now())]
	keys.append_array(NetworkDB.PROJECTS.map(NetworkDB.project_key))
	var res := await Backend.server("vl_board", {"group_id": Backend.group_id, "keys": keys})
	if res.has("error"):
		return res
	if int(res.get("week", 0)) != NetworkDB.week_now(): # the server's week wins
		keys[0] = NetworkDB.weekly_key(int(res.week))
		res = await Backend.server("vl_board", {"group_id": Backend.group_id, "keys": keys})
		if res.has("error"):
			return res
	last = res
	return res


## The quests on the board: [{"quest", "key", "total", "mine", "goal", "claims", "open", "project"}].
static func entries() -> Array:
	if last.is_empty():
		return []
	var out: Array = []
	var week := int(last.get("week", NetworkDB.week_now()))
	out.append(_entry(NetworkDB.weekly(week), NetworkDB.weekly_key(week), false, true))
	var open := true
	for p: Dictionary in NetworkDB.PROJECTS:
		var e := _entry(p, NetworkDB.project_key(p), true, open)
		out.append(e)
		open = open and e.total >= e.goal
	return out


static func _entry(q: Dictionary, key: String, is_project: bool, open: bool) -> Dictionary:
	var row: Dictionary = last.get("quests", {}).get(key, {})
	var mine := int(row.get("by", {}).get(Backend.user_id, 0))
	var claims: Array = last.get("claims", {}).get(key, []).map(func(s: Variant) -> int: return int(s))
	return {"quest": q, "key": key, "total": int(row.get("total", 0)), "mine": mine, "goal": int(q.goal),
		"claims": claims, "open": open, "project": is_project}


## How much of quest `e` the bag could give now (capped by a call and what is still missing).
static func can_give(e: Dictionary) -> int:
	var have := 0
	for s in GameState.slots:
		if s != null and NetworkDB.accepts(e.quest, s.id):
			have += s.count
	return mini(mini(have, NetworkDB.PER_CALL), maxi(0, e.goal - e.total))


## Gives what the bag holds for the quest with `key`. Returns what to tell the player.
static func give(key: String) -> String:
	var e := _find(key)
	if e.is_empty() or not e.open:
		return "Việc này chưa mở."
	var n := can_give(e)
	if n <= 0:
		return "Đã đủ rồi." if e.total >= e.goal else "Trong túi không có %s để góp." % NetworkDB.what(e.quest)
	var res := await Backend.server("vl_contribute", {"group_id": Backend.group_id, "key": key, "amount": n})
	if res.has("error"):
		return "Chưa góp được: %s" % _why(res)
	var left := n
	for i in GameState.slots.size():
		var s = GameState.slots[i]
		if left > 0 and s != null and NetworkDB.accepts(e.quest, s.id):
			var take := mini(left, s.count)
			GameState.remove_at(i, take)
			left -= take
	Progress.add_stat("net_given", n)
	var row: Dictionary = last.quests.get(key, {"by": {}})
	row.total = int(res.total)
	row.by = row.get("by", {})
	row.by[Backend.user_id] = int(res.mine)
	last.quests[key] = row
	return "Đã góp %d %s cho %s (cả nhóm %d/%d)." % [n, NetworkDB.what(e.quest), e.quest.name, int(res.total), e.goal]


## Milestones reached that this player helped with and has not claimed: [[key, step]].
static func claimable() -> Array:
	var out: Array = []
	for e: Dictionary in entries():
		if e.mine <= 0:
			continue
		if e.project:
			if e.total >= e.goal and not e.claims.has(0):
				out.append([e.key, 0])
		else:
			for i in NetworkDB.STEPS.size():
				if e.total >= ceili(e.goal * NetworkDB.STEPS[i]) and not e.claims.has(i):
					out.append([e.key, i])
	return out


## Claims every milestone due; each is given only when the server says it is the first time.
static func claim_all() -> Array[String]:
	var said: Array[String] = []
	for c: Array in claimable():
		var res := await Backend.server("vl_claim", {"group_id": Backend.group_id, "key": c[0], "step": c[1]})
		var claims: Array = last.get("claims", {}).get(c[0], [])
		claims.append(c[1])
		last.claims[c[0]] = claims
		if res.has("error") or not res.get("ok", false):
			continue
		var e := _find(c[0])
		if e.project:
			_give_reward(NetworkDB.PROJECT_REWARD)
			Progress.net_perks[e.quest.perk] = true
			said.append("%s đã xong! %s +%dG." % [e.quest.name, e.quest.perk_text, NetworkDB.PROJECT_REWARD.gold])
		else:
			var r: Dictionary = NetworkDB.STEP_REWARDS[c[1]]
			_give_reward(r)
			said.append("%s: mốc %d%% (+%dG%s)." % [e.quest.name, roundi(NetworkDB.STEPS[c[1]] * 100), r.gold,
				", một diều giấy" if r.has("items") else ""])
	return said


## Sends the stack in bag slot `slot` (up to GIFT_MAX) to friend `user_id`; mail brings it.
static func send_gift(user_id: String, slot: int) -> String:
	var s = GameState.slots[slot] if slot >= 0 and slot < GameState.slots.size() else null
	if s == null or ItemDB.get_type(s.id) in [ItemDB.TYPE_TOOL, ItemDB.TYPE_KEEPSAKE]:
		return "Cầm món muốn tặng trên tay (không phải công cụ hay kỷ vật)."
	var n := mini(s.count, NetworkDB.GIFT_MAX)
	var id: String = s.id
	var res := await Backend.server("vl_gift_send", {"to": user_id, "item": id, "count": n})
	if res.has("error"):
		return "Chưa gửi được: %s" % _why(res)
	GameState.remove_item(id, n)
	return "Đã gửi %d %s. Hôm nay còn gửi được %d lần." % [n, ItemDB.get_item_name(id), int(res.get("left", 0))]


## A friend's share of a crop they helped grow (Farm.harvest): one `item`, in their mailbox the
## next morning. Not awaited; offline it is simply not sent.
static func help_share(user_id: String, item: String, count := 1) -> void:
	if user_id == "" or not Backend.online or Visit.is_guest():
		return
	var res := await Backend.server("vl_help_share", {"to": user_id, "item": item, "count": count})
	if res.has("error"):
		push_warning("VillageNet: share not sent: %s" % res.error)


## Gifts waiting on the server become parcels in the mailbox. Returns how many came.
static func collect_gifts() -> int:
	if not Backend.online or Visit.is_guest():
		return 0
	var res := await Backend.server("vl_gift_take", {})
	var n := 0
	for g: Dictionary in res.get("gifts", []):
		if ItemDB.ITEMS.has(str(g.item)):
			Progress.mail_parcel("gift:%d:%d:%s" % [GameTime.day, n, str(g.from)], {str(g.item): clampi(int(g.count), 1, NetworkDB.GIFT_MAX)})
			n += 1
	return n


## A fish caught on contest day counts for the group.
static func report_catch(size_cm: int) -> void:
	if ready_to_use() and not Visit.is_guest() and GameTime.season() == NetworkDB.CONTEST[0] \
			and GameTime.day_of_season() == NetworkDB.CONTEST[1]:
		Backend.server("vl_fish_report", {"group_id": Backend.group_id, "grams": NetworkDB.fish_grams(size_cm)})


static func contest_board() -> Array:
	var res := await Backend.server("vl_fish_board", {})
	return res.get("groups", [])


static func _find(key: String) -> Dictionary:
	for e: Dictionary in entries():
		if e.key == key:
			return e
	return {}


static func _give_reward(r: Dictionary) -> void:
	GameState.add_gold(int(r.get("gold", 0)))
	var left := {}
	for id: String in r.get("items", {}):
		var n := GameState.add_item(id, r.items[id])
		if n > 0:
			left[id] = n
	if not left.is_empty():
		Progress.mail_parcel("net:%d:%d" % [GameTime.day, randi() % 100000], left)


static func _why(res: Dictionary) -> String:
	var e := str(res.get("error", ""))
	if e.contains("daily"):
		return "hôm nay đã góp đủ mức rồi, mai góp tiếp."
	if e.contains("not in"):
		return "bạn không ở trong nhóm này."
	if e.contains("not friends"):
		return "hai người chưa là bạn."
	return e
