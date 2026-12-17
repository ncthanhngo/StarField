extends SceneTree
## Headless test of "Mạng lưới Về Làng" on the game side (NetworkDB + VillageNet) with an
## in-process server that keeps the same rules as server/modules/ve_lang.lua: three players
## give at different times from their own bags, milestones open at the right totals, each
## player gets each reward once, the projects open one after another and give their help,
## gifts arrive as parcels, contest catches count only on Thu 10, and nothing of it is needed
## or touched when offline. The real server is checked in nakama_live_test.gd.
## Run: $GODOT --headless --path . --script res://tests/village_net_test.gd  (exit code = failures)

var fails := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  ok   ", msg)
	else:
		fails += 1
		print("  FAIL ", msg)


func frames(n: int) -> void:
	for i in n:
		await process_frame


func _initialize() -> void:
	create_timer(60.0).timeout.connect(func() -> void: print("TIMEOUT"); quit(99))
	_run.call_deferred()


## The server's rules, in GDScript (members only, 100 a call, 300 a day, claims once, gifts).
class FakeVeLang:
	var members := {"g1": ["u1", "u2", "u3"]}
	var progress := {} # "group:key" -> {"total", "by", "names"}
	var claims := {} # "user:group:key" -> Array
	var caps := {} # "user:group:key" -> used today
	var gifts := {} # user -> Array
	var fish := {} # group -> grams
	var calls: Array = []

	func request(_method: String, path: String, headers: PackedStringArray, body: String) -> Dictionary:
		var user := ""
		for h in headers:
			if h.begins_with("Authorization: Bearer tok-"):
				user = h.trim_prefix("Authorization: Bearer tok-")
		var id := path.trim_prefix("/v2/rpc/")
		calls.append(id)
		var p: Dictionary = JSON.parse_string(JSON.parse_string(body))
		var out: Variant = call("_" + id, user, p)
		if out is String:
			return {"code": 400, "body": JSON.stringify({"message": out})}
		return {"code": 200, "body": JSON.stringify({"payload": JSON.stringify(out)})}

	func _member(user: String, g: Variant) -> bool:
		return members.get(g, []).has(user)

	func _vl_board(user: String, p: Dictionary) -> Variant:
		if not _member(user, p.group_id):
			return "not in this group"
		var out := {"week": floori((Time.get_unix_time_from_system() + 3 * 86400) / 604800.0), "quests": {}, "claims": {}}
		for k in p.keys:
			if progress.has(p.group_id + ":" + k):
				out.quests[k] = progress[p.group_id + ":" + k]
			if claims.has("%s:%s:%s" % [user, p.group_id, k]):
				out.claims[k] = claims["%s:%s:%s" % [user, p.group_id, k]]
		return out

	func _vl_contribute(user: String, p: Dictionary) -> Variant:
		var n := int(p.amount)
		if not _member(user, p.group_id):
			return "not in this group"
		if n < 1 or n > 100:
			return "amount out of range"
		var ck := "%s:%s:%s" % [user, p.group_id, p.key]
		if caps.get(ck, 0) + n > 300:
			return "daily limit reached"
		caps[ck] = caps.get(ck, 0) + n
		var row: Dictionary = progress.get(p.group_id + ":" + p.key, {"total": 0, "by": {}, "names": {}})
		row.total += n
		row.by[user] = row.by.get(user, 0) + n
		row.names[user] = user
		progress[p.group_id + ":" + p.key] = row
		return {"total": row.total, "mine": row.by[user]}

	func _vl_claim(user: String, p: Dictionary) -> Variant:
		var k := "%s:%s:%s" % [user, p.group_id, p.key]
		var have: Array = claims.get(k, [])
		if have.has(int(p.step)):
			return {"ok": false}
		have.append(int(p.step))
		claims[k] = have
		return {"ok": true}

	func _vl_gift_send(user: String, p: Dictionary) -> Variant:
		var box: Array = gifts.get(p.to, [])
		box.append({"from": user, "item": p.item, "count": int(p.count)})
		gifts[p.to] = box
		return {"ok": true, "left": 4}

	func _vl_gift_take(user: String, _p: Dictionary) -> Variant:
		var got: Array = gifts.get(user, [])
		gifts[user] = []
		return {"gifts": got}

	func _vl_fish_report(user: String, p: Dictionary) -> Variant:
		if not _member(user, p.group_id):
			return "not in this group"
		fish[p.group_id] = fish.get(p.group_id, 0) + int(p.grams)
		return {"total": fish[p.group_id]}

	func _vl_fish_board(_user: String, _p: Dictionary) -> Variant:
		return {"groups": fish.keys().map(func(g: String) -> Dictionary: return {"group_id": g, "name": "Nhóm " + g, "grams": fish[g]})}


func _as(be, user: String) -> void:
	be.user_id = user
	be.username = user
	be.net.token = "tok-" + user


func _run() -> void:
	var be = root.get_node("Backend")
	be.enabled = false
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	root.add_child(main)
	await frames(3)
	var gs = root.get_node("GameState")
	var gt = root.get_node("GameTime")
	var pr = root.get_node("Progress")
	var VN = load("res://scripts/village_net.gd")
	var NDB = load("res://scripts/data/network_db.gd")
	var DB = load("res://scripts/data/item_db.gd")
	var PDB = load("res://scripts/data/progression_db.gd")
	gs.slots.resize(36)

	print("[offline: nothing needed, nothing touched]")
	check(not VN.ready_to_use(), "no network: the board is closed")
	var res: Dictionary = await VN.refresh()
	check(res.has("error") and VN.entries().is_empty(), "reading it gives an error, no quests")
	var story_text := var_to_str(PDB.CHAPTERS)
	check(not story_text.contains("net_") and not story_text.contains("NetworkDB"), "no story task asks for the group (alone and offline is enough)")

	print("[data]")
	for q in NDB.WEEKLY + NDB.PROJECTS:
		check(q.goal > 0 and (q.has("item") and DB.ITEMS.has(q.item) or q.has("type")), q.id + ": a goal and what it takes")
	for p in NDB.PROJECTS:
		check(p.perk != "" and p.perk_text != "", p.id + ": gives a help")
	check(NDB.weekly(NDB.week_now()) == NDB.weekly(NDB.week_now() + NDB.WEEKLY.size()), "the weekly quests come round in turn")
	check(NDB.fish_grams(30) == 324 and NDB.fish_grams(1) == 1, "a 30 cm fish weighs about 324 g")

	print("[three players, three times]")
	var fake := FakeVeLang.new()
	be.enabled = true
	be.net.transport = fake
	be._set_online(true)
	be.group_id = "g1"
	var week: int = NDB.week_now()
	var wq: Dictionary = NDB.weekly(week)
	var key: String = NDB.weekly_key(week)
	var give_item: String = wq.get("item", "") # a typed quest takes any item of its type: the first one
	if give_item == "":
		for id in DB.ITEMS:
			if DB.ITEMS[id].type == wq.type:
				give_item = id
				break
	var goal: int = wq.goal
	# each carries a third of the goal and a little more (over PER_CALL for every weekly goal), so
	# all three give, each in more than one call, and the third reaches the goal, whatever the week
	var bag := ceili(goal / 3.0) + 10
	var gold_before := {}
	for i in 3:
		var user := "u%d" % (i + 1)
		_as(be, user)
		gs.slots.fill(null)
		for n in range(bag, 0, -99):
			gs.add_item(give_item, mini(n, 99))
		gold_before[user] = gs.gold
		await VN.refresh()
		var before: int = VN.entries()[0].total
		var said: String = await VN.give(key)
		while VN.can_give(VN.entries()[0]) > 0:
			said = await VN.give(key)
		var e: Dictionary = VN.entries()[0]
		check(e.total > before and e.mine == e.total - before and (e.mine > NDB.PER_CALL or e.total == goal) and gs.count_of(give_item) == bag - e.mine,
			"%s gives %d from their bag, a hundred at a time: %s" % [user, e.mine, said])
		var due: Array = VN.claimable().map(func(c: Array) -> int: return c[1])
		var reached := 0
		for s in NDB.STEPS:
			if e.total >= ceili(goal * s):
				reached += 1
		check(due.size() == reached, "%s: %d milestone(s) reached at %d/%d" % [user, reached, e.total, goal])
		var got: Array = await VN.claim_all()
		check(got.size() == reached, "%s claims them" % user)
		var again: Array = await VN.claim_all()
		check(again.is_empty(), "%s cannot claim them twice" % user)
	_as(be, "u1")
	await VN.refresh()
	var late: Array = await VN.claim_all()
	check(late.size() >= 1, "u1 comes back later: the milestones the others reached are theirs too")
	check((await VN.claim_all()).is_empty(), "once")
	gs.slots.fill(null)
	gs.add_item(give_item, 50)
	await VN.refresh()
	check(VN.entries()[0].total >= goal and (await VN.give(key)).contains("đủ"), "the goal reached: nothing more to give")

	print("[the shared projects]")
	var proj: Dictionary = NDB.PROJECTS[0]
	var pkey: String = NDB.project_key(proj)
	check(VN.entries()[1].open and not VN.entries()[2].open, "the first project is open, the next waits")
	gs.slots.fill(null)
	for user in ["u1", "u2"]:
		_as(be, user)
		for n in 4:
			gs.add_item(proj.item, 99)
		await VN.refresh()
		for n in 4:
			await VN.give(pkey)
	_as(be, "u3")
	gs.add_item(proj.item, 99)
	await VN.refresh()
	check(VN.entries()[1].total == proj.goal, "two players give %d %s over three days" % [proj.goal, proj.item])
	check(VN.claimable().is_empty(), "u3 put nothing in: no reward for them")
	_as(be, "u1")
	pr.net_perks.clear()
	await VN.refresh()
	var built: Array = await VN.claim_all()
	check(built.size() == 1 and pr.net_perks.has(proj.perk), "%s built: its help is u1's (%s)" % [proj.name, proj.perk])
	check(VN.entries()[2].open, "and the next project opens")
	gs.gold = 1000
	pr.net_perks["rescue"] = true
	check(gs.charge_pass_out_fee() == mini(roundi(1000 * gs.PASS_OUT_FEE), gs.PASS_OUT_MAX_FEE) / 2, "the rescue station halves the doctor's fee")
	gs.slots.fill(null)
	for id in ["wood", "stone", "fiber", "copper_ore"]:
		gs.add_item(id, 10)
	pr.net_perks["lifeboat"] = true
	var rng := RandomNumberGenerator.new()
	check(gs.lose_items(rng).size() == 1, "the rescue boat: one stack lost in the mine, not three")
	pr.net_perks.clear()
	var saved: Dictionary = load("res://scripts/save_game.gd").split({"player": gs.save_state(), "progress": {"net_perks": {"storm_warning": true}}})
	check(saved.player.progress.has("net_perks"), "the helps are the player's own (they travel with the player's save part)")

	print("[gifts]")
	_as(be, "u2")
	gs.slots.fill(null)
	gs.add_item("ca_kho", 3)
	gs.selected = 0
	var said: String = await VN.send_gift("u1", 0)
	check(gs.count_of("ca_kho") == 0 and fake.gifts.u1.size() == 1, "u2 sends the stack in hand: " + said)
	_as(be, "u1")
	gs.slots.fill(null)
	pr.mailbox.clear()
	var n: int = await VN.collect_gifts()
	check(n == 1 and pr.mailbox.size() == 1, "u1's morning: a parcel in the mailbox")
	var letter: Dictionary = pr.read_letter()
	check(gs.count_of("ca_kho") == 3 and letter.text.contains("u2"), "opened: three cá kho from u2")
	check(await VN.collect_gifts() == 0, "taken once")

	print("[fishing contest]")
	gt.day = 2 * 28 + 9 # Thu 9
	VN.report_catch(30)
	await frames(2)
	check(not fake.calls.has("vl_fish_report"), "not contest day: the catch stays home")
	gt.day = 2 * 28 + 10 # Thu is the third season
	VN.report_catch(30)
	await frames(3)
	check(fake.fish.get("g1", 0) == 324, "Thu 10: a 30 cm fish adds 324 g for the group")
	var board: Array = await VN.contest_board()
	check(board.size() == 1 and int(board[0].grams) == 324, "the contest board shows the group")

	be._set_online(false)
	be.enabled = false
	print("RESULT: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(fails)
