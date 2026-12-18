extends SceneTree
## Headless test of meeting other players out of the farm (Plaza), making friends by request,
## the jobs done together (CoopNet: the seine net at Bãi Nam, the đình's daily board) and the
## thanks for a friend's help on the farm (quality up, a share by mail). The real Plaza and
## farm; the other player is a scripted LocalRelay peer, the server an in-process fake that
## keeps the rules of server/modules/cung_lam.lua and ve_lang.lua.
## Run: $GODOT --headless --path . --script res://tests/plaza_test.gd  (exit code = failures)

const HI := 1
const POS := 2
const SAY := 3
const FRIEND := 4
const INVITE := 5
const OPEN := 20
const JOIN := 21
const START := 22
const HITS := 23
const RESULT := 24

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
	create_timer(90.0).timeout.connect(func() -> void: print("TIMEOUT"); quit(99))
	_run.call_deferred()


## The server's rules in GDScript: friends by request (Nakama's states), the đình's board
## (cung_lam.lua) and the helpers' shares (ve_lang.lua vl_help_share).
class FakeServer:
	var names := {"u1": "Bá Chiến", "u2": "Tư"}
	var edges := {} # "a>b" -> true: a asked b (both ways = friends)
	var board := {"total": 0, "by": {}, "names": {}}
	var claimed := {}
	var goal := 0
	var inbox := {} # user -> [{from, item, count}]
	var calls: Array = []

	func request(method: String, path: String, headers: PackedStringArray, body: String) -> Dictionary:
		var user := ""
		for h in headers:
			if h.begins_with("Authorization: Bearer tok-"):
				user = h.trim_prefix("Authorization: Bearer tok-")
		calls.append(method + " " + path)
		var out: Variant
		if path.begins_with("/v2/friend"):
			out = _friend(user, method, path)
		elif not path.begins_with("/v2/rpc/"): # storage (the door's code): kept nowhere here
			out = {"acks": [], "objects": []}
		else:
			var p: Dictionary = JSON.parse_string(JSON.parse_string(body)) if body != "" else {}
			out = call("_" + path.trim_prefix("/v2/rpc/"), user, p)
		if out is String:
			return {"code": 400, "body": JSON.stringify({"message": out})}
		return {"code": 200, "body": JSON.stringify({"payload": JSON.stringify(out)} if path.begins_with("/v2/rpc/") else out)}

	func _friend(user: String, method: String, path: String) -> Variant:
		if method == "GET":
			var list: Array = []
			for other in names:
				if other == user:
					continue
				var mine := edges.has(user + ">" + other)
				var theirs := edges.has(other + ">" + user)
				if mine or theirs:
					list.append({"user": {"id": other, "username": other, "display_name": names[other]},
						"state": 0 if mine and theirs else (1 if mine else 2)})
			return {"friends": list}
		var other := path.get_slice("ids=", 1)
		if method == "POST":
			edges[user + ">" + other] = true
		else:
			edges.erase(user + ">" + other)
			edges.erase(other + ">" + user)
		return {}

	func _cl_board(user: String, _p: Dictionary) -> Variant:
		if board.by.is_empty(): # as nk.json_encode writes an empty table
			return {"day": 0, "total": 0, "by": [], "names": [], "claimed": false}
		return {"day": 0, "total": board.total, "by": board.by, "names": board.names, "claimed": claimed.has(user)}

	func _cl_give(user: String, p: Dictionary) -> Variant:
		var n := int(p.amount)
		if n < 1 or n > 100:
			return "bad amount"
		if board.total >= goal:
			return "already done"
		n = mini(n, goal - board.total)
		board.total += n
		board.by[user] = board.by.get(user, 0) + n
		board.names[user] = names[user]
		return {"total": board.total, "mine": board.by[user]}

	func _cl_claim(user: String, _p: Dictionary) -> Variant:
		if board.total < goal:
			return "not done yet"
		if board.by.size() < 2:
			return "needs two givers"
		if not board.by.has(user):
			return "you did not give"
		if claimed.has(user):
			return "already claimed"
		claimed[user] = true
		return {"ok": true}

	func _vl_help_share(user: String, p: Dictionary) -> Variant:
		if p.to == user or int(p.count) < 1 or int(p.count) > 3:
			return "bad"
		inbox[p.to] = inbox.get(p.to, []) + [{"from": names[user], "item": p.item, "count": int(p.count)}]
		return {"ok": true}


## The other player: a LocalRelay in the meeting room that keeps what it receives.
class Peer:
	var relay
	var inbox: Array = []

	func _init(tree_root: Node) -> void:
		relay = load("res://scripts/net/local_relay.gd").new()
		tree_root.add_child(relay)
		relay.received.connect(func(op: int, d: Dictionary, s: String) -> void: inbox.append([op, d, s]))

	func got(op: int) -> Array:
		return inbox.filter(func(m: Array) -> bool: return m[0] == op)

	func last(op: int) -> Dictionary:
		var all := got(op)
		return all[-1][1] if not all.is_empty() else {}

	func stand(zone: String) -> void:
		relay.send(POS, {"z": zone, "p": [100, 100], "f": [0, 1], "m": false})


func _as(be, user: String) -> void:
	be.user_id = user
	be.username = user
	be.display_name = {"u1": "Bá Chiến", "u2": "Tư"}[user]
	be.net.token = "tok-" + user


func _run() -> void:
	var be = root.get_node("Backend")
	be.enabled = false
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	root.add_child(main)
	await frames(3)
	var farm = main.get_node("Farm")
	var gs = root.get_node("GameState")
	var gt = root.get_node("GameTime")
	var pr = root.get_node("Progress")
	var plaza = root.get_node("Plaza")
	var visit = root.get_node("Visit")
	var CDB = load("res://scripts/data/coop_db.gd")
	var DB = load("res://scripts/data/item_db.gd")
	var LR = load("res://scripts/net/local_relay.gd")
	gs.slots.resize(36)
	plaza.auto = false

	print("[data]")
	var lua := FileAccess.get_file_as_string("res://server/modules/cung_lam.lua")
	var goals := lua.get_slice("local GOALS = {", 1).get_slice("}", 0).split(",")
	check(goals.size() == CDB.TASKS.size() and range(goals.size()).all(func(i: int) -> bool:
		return int(goals[i].strip_edges()) == CDB.TASKS[i].goal), "the server's goals match the đình's jobs")
	for t in CDB.TASKS:
		check(t.goal > 0 and t.gold > 0 and (t.has("item") and DB.ITEMS.has(t.item) or t.has("type")), t.id + ": a goal, pay, and what it takes")
	check(CDB.seine_share(0, 2) == 1 and CDB.seine_share(32, 4) > CDB.seine_share(16, 2) and CDB.seine_share(999, 4) == 12,
		"the seine's catch grows with the crew and the strokes, 1 to 12 each")

	print("[offline: nothing happens]")
	check(not plaza.is_on() and plaza.here().is_empty(), "no network: nobody around, nothing sent")
	check(plaza.coop.use_net().contains("2 tới 4"), "the seine net alone and offline: it says it needs a crew")

	print("[meeting out of the farm]")
	var fake := FakeServer.new()
	be.enabled = true
	be.net.transport = fake
	_as(be, "u1")
	be._set_online(true)
	var p2 := Peer.new(root)
	p2.relay.create(plaza.ROOM)
	await frames(2)
	var ok: bool = await plaza.start(LR.new())
	check(ok and plaza.is_on(), "joins the meeting room")
	await frames(3)
	check(p2.got(HI).size() == 1 and p2.last(HI).uid == "u1" and p2.last(HI).name != "", "says who it is to the room")
	p2.relay.send(HI, {"uid": "u2", "name": "Tư", "look": gs.look, "re": true})
	await frames(3)
	var peer: String = p2.relay.self_id
	check(plaza.people.has(peer) and plaza.people[peer].uid == "u2" and plaza.avatars.has(peer), "the other player is known, with a figure")
	var RP = load("res://scenes/player/remote_player.gd")
	check(RP.short_name("Vũ Bá Chiến") == "Bá Chiến" and RP.short_name("Tư") == "Tư" and RP.short_name(" Nguyễn  Thị Thu Hà ") == "Thu Hà",
		"names over heads keep the last two words")
	gs.player_name = "Vũ Bá Chiến"
	await frames(2)
	check(farm.player._name_tag.visible and farm.player._name_tag.text == "Bá Chiến", "online: our own name over our head, short")
	farm.go_to("farm")
	await frames(3)
	check(plaza.my_zone() == "" and p2.last(POS).get("z", "x") == "", "on the farm: shows nowhere")
	p2.stand("town")
	await frames(3)
	check(not plaza.avatars[peer].visible and plaza.here().is_empty(), "they stand in the village, we on the farm: not seen")
	farm.go_to("town")
	await frames(4)
	check(p2.last(POS).get("z", "") == "town", "in the village: says where it stands")
	check(plaza.here() == [peer] and plaza.avatars[peer].visible, "both in the village: they are seen")
	var asked: Array = []
	farm.choice_requested.connect(func(title: String, text: String, options: Array, done: Callable) -> void:
		asked.append([title, text, options, done]))
	plaza.meet(peer)
	check(asked.size() == 1 and asked[0][0] == "Tư" and asked[0][2].any(func(o: Array) -> bool: return o[0] == "friend"),
		"facing them, X: their name, and making friends offered")
	plaza.say("hello")
	await frames(3)
	check(p2.last(SAY).get("k", "") == "hello", "a greeting goes to them")

	print("[friends by request]")
	asked[0][3].call("friend")
	await frames(6)
	check(fake.edges.has("u1>u2") and not fake.edges.has("u2>u1") and plaza.friends.get("u2", -1) == be.ASKED,
		"asking: a request, not yet friends")
	check(p2.got(FRIEND).size() == 1 and not p2.last(FRIEND).agreed, "they are told someone asked")
	fake.edges["u2>u1"] = true # they agree
	p2.relay.send(FRIEND, {"name": "Tư", "agreed": true})
	await frames(6)
	check(plaza.friends.get("u2", -1) == be.FRIEND, "they agree: friends")
	var doors: Dictionary = await be.friend_list()
	check(doors.friends.size() == 1 and doors.friends[0].name == "Tư", "the friend list shows their name")

	print("[asked over]")
	var code: String = await visit.open_door(LR.new())
	plaza.invite(peer)
	await frames(4)
	check(code != "" and p2.last(INVITE).get("code", "") == code, "asking them over sends the door's code")
	await frames(3)
	check(plaza.is_on(), "the host stays in the meeting room")
	visit.close_door()
	await frames(3)

	print("[the seine net]")
	plaza.coop.puller = func() -> int: return 7
	p2.stand("bai_nam")
	farm.go_to("bai_nam")
	await frames(4)
	var said: String = plaza.coop.use_net()
	await frames(3)
	check(said.contains("trải lưới") and plaza.coop.leader == plaza.self_id() and p2.last(OPEN).crew == [plaza.self_id()],
		"the first at the net spreads it and leads")
	check(plaza.coop.use_net().contains("Chưa đủ"), "alone it cannot be pulled")
	p2.relay.send(JOIN, {}, [plaza.self_id()])
	await frames(3)
	check(plaza.coop.crew.size() == 2 and p2.last(OPEN).crew.size() == 2, "they join: a crew of two")
	var gold: int = gs.gold
	var bag_before := _fish_count(gs, DB)
	plaza.coop.use_net()
	await frames(3)
	check(p2.last(START).get("crew", []).size() == 2, "the leader calls the pull")
	p2.relay.send(HITS, {"hits": 6}, [plaza.self_id()])
	await frames(4)
	var res: Dictionary = p2.last(RESULT)
	check(int(res.get("total", 0)) == 13 and int(res.get("n", 0)) == 2, "everyone's strokes are added up and told")
	await frames(3)
	var fish := _fish_count(gs, DB) - bag_before
	check(fish == CDB.seine_share(13, 2) and gs.gold == gold + CDB.SEINE_GOLD, "the leader's share: %d fish and the pay" % fish)
	check(plaza.coop.pulled_today() and plaza.coop.use_net().contains("rồi"), "once a day")
	print("[the seine net, pulling for someone else]")
	pr.story.erase("seine_day")
	p2.relay.send(OPEN, {"crew": [peer]})
	await frames(3)
	check(plaza.coop.leader == peer, "they spread the net")
	plaza.coop.use_net()
	await frames(3)
	check(p2.got(JOIN).size() == 1, "X at it: asks to join")
	p2.relay.send(START, {"crew": [peer, plaza.self_id()]}, [plaza.self_id()])
	await frames(4)
	check(int(p2.last(HITS).get("hits", -1)) == 7, "they call the pull: our strokes go to them")
	gold = gs.gold
	p2.relay.send(RESULT, {"total": 20, "n": 2}, [plaza.self_id()])
	await frames(3)
	check(gs.gold == gold + CDB.SEINE_GOLD and plaza.coop.leader == "", "their result: our share and pay, the net put away")

	print("[the đình's job of the day]")
	var task: Dictionary = CDB.task(0)
	fake.goal = task.goal
	var item: String = task.get("item", "")
	if item == "":
		for id in DB.ITEMS:
			if DB.ITEMS[id].type == task.type:
				item = id
				break
	gs.slots.fill(null)
	gs.add_item(item, task.goal)
	farm.go_to("town")
	p2.stand("bai_nam")
	await frames(4)
	var b: Dictionary = await plaza.coop.board()
	check(b.task.id == task.id and b.total == 0, "the board shows today's job")
	said = await plaza.coop.give(b)
	check(said.contains("cần ít nhất") and fake.board.total == 0, "alone in the village: it cannot be given to")
	p2.stand("town")
	await frames(3)
	var half: int = task.goal / 2
	gs.slots.fill(null)
	gs.add_item(item, half)
	said = await plaza.coop.give(await plaza.coop.board())
	check(fake.board.total == half and gs.count_of(item) == 0, "with a friend there: half the job from the bag")
	b = await plaza.coop.board()
	check(not plaza.coop.can_claim(b), "not done: no pay yet")
	_as(be, "u2")
	fake._cl_give("u2", {"amount": task.goal - half})
	_as(be, "u1")
	b = await plaza.coop.board()
	gold = gs.gold
	said = await plaza.coop.claim(b)
	check(gs.gold == gold + task.gold and said.contains("Tư"), "done by two: the pay, and who helped")
	b = await plaza.coop.board()
	check(not plaza.coop.can_claim(b) and (await plaza.coop.claim(b)).begins_with("Chưa"), "paid once")

	print("[a friend's help on the farm]")
	farm.go_to("farm")
	await frames(3)
	var c: Vector2i = _free_cell(farm)
	farm.till(c)
	farm.plant(c, "turnip")
	farm.plots[c].helper = {"id": "u2", "name": "Tư"}
	var state: Dictionary = load("res://scripts/save_game.gd").capture(farm)
	var saved: Array = state.plots.filter(func(p: Array) -> bool: return p[0] == c)[0]
	check(saved.size() > 5 and saved[5].id == "u2", "the helper is kept in the save")
	farm.plots[c].growth = 3
	gs.slots.fill(null)
	farm.harvest(c)
	await frames(4)
	check(gs.count_of("turnip") == 1 and gs.count_of("turnip", 0) == 0, "harvest: the crop is a quality better")
	check(fake.inbox.get("u2", []).size() == 1 and fake.inbox.u2[0].item == "turnip" and fake.inbox.u2[0].from == "Bá Chiến",
		"and one goes to the helper's mailbox, signed with the host's name")
	if not farm.plots.has(c):
		farm.till(c)
	farm.plant(c, "turnip")
	check(farm.plots[c].helper.is_empty(), "a new crop starts without a helper")

	plaza.stop()
	be._set_online(false)
	be.enabled = false
	print("RESULT: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(fails)


func _fish_count(gs, DB) -> int:
	var n := 0
	for s in gs.slots:
		if s != null and DB.get_type(s.id) == DB.TYPE_FISH:
			n += s.count
	return n


func _free_cell(farm) -> Vector2i:
	for c in farm.map.tillable:
		if farm.can_till(c) and farm.placeables.can_place(c):
			return c
	return Vector2i.ZERO
