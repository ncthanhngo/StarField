extends SceneTree
## Against a real Nakama with server/modules/ve_lang.lua (docker compose -f server/docker-compose.yml up -d):
## three new players in one group contribute at different times, the group's sum and each
## share, milestones claimed once each, the caps (per call, per day, members only, only the
## open week), gifts between friends with the daily limit, the fishing contest board,
## a realtime room passing packets between two players (NakamaRelay).
## No server on 127.0.0.1:7350: prints SKIP and passes.
## Run: $GODOT --headless --path . --script res://tests/nakama_live_test.gd

var fails := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		print("  ok   ", msg)
	else:
		fails += 1
		print("  FAIL ", msg)


func _initialize() -> void:
	create_timer(60.0).timeout.connect(func() -> void: print("TIMEOUT"); quit(99))
	_run.call_deferred()


func _player(tag: String) -> Dictionary:
	var c = load("res://scripts/net/nakama_client.gd").new()
	c.host = "127.0.0.1"
	c.port = 7350
	c.scheme = "http"
	root.add_child(c)
	var res: Dictionary = await c.authenticate_device("live-test-%s-%d-%d" % [tag, Time.get_unix_time_from_system(), randi()])
	if res.has("error"):
		return {"error": res.error}
	var acc: Dictionary = await c.get_account()
	return {"client": c, "id": str(acc.user.id), "name": str(acc.user.username)}


func _run() -> void:
	var a := await _player("a")
	if a.has("error"):
		print("SKIP: no Nakama on 127.0.0.1:7350 (%s)" % a.error)
		print("RESULT: PASS")
		quit(0)
		return
	var b := await _player("b")
	var c := await _player("c")
	var d := await _player("d")
	var A = a.client
	var B = b.client
	var C = c.client
	var D = d.client

	print("[the group]")
	var g: Dictionary = await A.create_group("Về Làng thử %d" % randi())
	var gid := str(g.get("id", ""))
	check(gid != "", "A opens a Về Làng group")
	await B.join_group(gid)
	await C.join_group(gid)
	var week := floori((Time.get_unix_time_from_system() + 3 * 86400) / 604800.0)
	var key := "w%d:cau_ngu" % week

	print("[contributions]")
	var r: Dictionary = await A.call_rpc("vl_contribute", {"group_id": gid, "key": key, "amount": 100})
	check(int(r.get("total", 0)) == 100 and int(r.get("mine", 0)) == 100, "A gives 100: total 100")
	r = await B.call_rpc("vl_contribute", {"group_id": gid, "key": key, "amount": 80})
	check(int(r.get("total", 0)) == 180 and int(r.get("mine", 0)) == 80, "later, B gives 80: total 180")
	r = await C.call_rpc("vl_contribute", {"group_id": gid, "key": key, "amount": 100})
	r = await C.call_rpc("vl_contribute", {"group_id": gid, "key": key, "amount": 20})
	check(int(r.get("total", 0)) == 300 and int(r.get("mine", 0)) == 120, "then C gives 100 and 20: total 300, C's share 120")
	r = await A.call_rpc("vl_board", {"group_id": gid, "keys": [key]})
	var q: Dictionary = r.get("quests", {}).get(key, {})
	check(int(r.get("week", 0)) == week and int(q.get("total", 0)) == 300, "the board shows the sum")
	check(int(q.by[b.id]) == 80 and str(q.names[c.id]) == c.name, "and each share with its name")

	print("[caps]")
	r = await D.call_rpc("vl_contribute", {"group_id": gid, "key": key, "amount": 5})
	check(r.has("error"), "not in the group: refused")
	r = await A.call_rpc("vl_contribute", {"group_id": gid, "key": key, "amount": 101})
	check(r.has("error"), "more than 100 at once: refused")
	r = await A.call_rpc("vl_contribute", {"group_id": gid, "key": "w%d:cau_ngu" % (week - 1), "amount": 5})
	check(r.has("error"), "last week's quest: closed")
	await A.call_rpc("vl_contribute", {"group_id": gid, "key": key, "amount": 100})
	await A.call_rpc("vl_contribute", {"group_id": gid, "key": key, "amount": 100})
	r = await A.call_rpc("vl_contribute", {"group_id": gid, "key": key, "amount": 1})
	check(r.has("error") and str(r.error).contains("daily"), "300 a day per player: the 301st is refused")
	r = await A.call_rpc("vl_contribute", {"group_id": gid, "key": "proj:dai_bao_bao", "amount": 50})
	check(int(r.get("total", 0)) == 50, "the long projects take contributions any week")

	print("[milestones]")
	r = await B.call_rpc("vl_claim", {"group_id": gid, "key": key, "step": 0})
	check(r.get("ok", false) == true, "B claims the first milestone")
	r = await B.call_rpc("vl_claim", {"group_id": gid, "key": key, "step": 0})
	check(r.get("ok", true) == false, "but only once")
	r = await C.call_rpc("vl_claim", {"group_id": gid, "key": key, "step": 0})
	check(r.get("ok", false) == true, "C claims it too")
	r = await B.call_rpc("vl_board", {"group_id": gid, "keys": [key]})
	check(r.get("claims", {}).get(key, []).has(0.0) or r.get("claims", {}).get(key, []).has(0), "B's board remembers the claim")

	print("[gifts]")
	await A.add_friend(b.name)
	await B.add_friend(a.name)
	r = await A.call_rpc("vl_gift_send", {"to": b.id, "item": "ca_kho", "count": 2})
	check(r.get("ok", false) == true, "A sends B two ca kho")
	r = await A.call_rpc("vl_gift_send", {"to": c.id, "item": "ca_kho", "count": 1})
	check(r.has("error"), "not friends: no gift")
	for i in 4:
		await A.call_rpc("vl_gift_send", {"to": b.id, "item": "wood", "count": 1})
	r = await A.call_rpc("vl_gift_send", {"to": b.id, "item": "wood", "count": 1})
	check(r.has("error"), "five gifts a day")
	r = await B.call_rpc("vl_gift_take", {})
	var gifts: Array = r.get("gifts", [])
	check(gifts.size() == 5 and str(gifts[0].item) == "ca_kho" and str(gifts[0].from) == a.name, "B takes them, with who sent them")
	r = await B.call_rpc("vl_gift_take", {})
	check(r.get("gifts", [1]).is_empty(), "and they are gone")

	print("[fishing contest]")
	await A.call_rpc("vl_fish_report", {"group_id": gid, "grams": 1200})
	r = await B.call_rpc("vl_fish_report", {"group_id": gid, "grams": 800})
	check(int(r.get("total", 0)) == 2000, "two catches add up for the group")
	r = await D.call_rpc("vl_fish_report", {"group_id": gid, "grams": 800})
	check(r.has("error"), "outsiders do not count")
	r = await C.call_rpc("vl_fish_board", {})
	check(r.get("groups", []).any(func(x: Dictionary) -> bool: return str(x.group_id) == gid and int(x.grams) == 2000),
		"the contest board lists the group")

	print("[one account, two machines]")
	var acct := "live-test-acct-%d-%d" % [Time.get_unix_time_from_system(), randi()]
	var m1 = load("res://scripts/net/nakama_client.gd").new()
	var m2 = load("res://scripts/net/nakama_client.gd").new()
	for m in [m1, m2]:
		m.host = "127.0.0.1"
		root.add_child(m)
		await m.authenticate_custom(acct)
	var id1: String = str((await m1.get_account()).user.id)
	var id2: String = str((await m2.get_account()).user.id)
	check(id1 != "" and id1 == id2, "the same account id on both machines")
	await m1.write_save("farm", {"version": 3, "saved_at": 100, "data": "{\"day\": 12}"})
	r = await m2.read_save("farm", id2)
	check(r.get("value", {}).get("data", "") == "{\"day\": 12}", "a save pushed on one is read on the other")
	var seen: String = r.get("object_version", "")
	var r1: Dictionary = await m1.read_save("farm", id1)
	var w1: Dictionary = await m1.write_save("farm", {"version": 4, "saved_at": 200, "data": "{\"day\": 13}"}, r1.object_version)
	check(not w1.has("error") and seen != "", "a write against the version just read goes through")
	var w2: Dictionary = await m2.write_save("farm", {"version": 4, "saved_at": 300, "data": "{\"day\": 1}"}, seen)
	r = await m1.read_save("farm", id1)
	check(w2.get("code", 0) == 400 and r.value.data == "{\"day\": 13}",
		"the other machine, behind it, is refused (code 400) and the newer farm stays")
	var w3: Dictionary = await m2.write_save("farm", {"version": 9, "saved_at": 900, "data": "{\"day\": 1}"})
	r = await m1.read_save("farm", id1)
	check(w3.has("error") and r.value.data == "{\"day\": 13}", "a write naming no version (an older release) cannot overwrite a save")

	print("[realtime room]")
	var NR = load("res://scripts/net/nakama_relay.gd")
	var ra = NR.new(A)
	var rb = NR.new(B)
	root.add_child(ra)
	root.add_child(rb)
	var got: Array = []
	rb.received.connect(func(op: int, data: Dictionary, sender: String) -> void: got.append([op, data, sender]))
	ra.create()
	var opened: Array = await ra.opened
	check(str(opened[0]) != "", "A opens a room")
	rb.join(ra.match_id)
	await rb.opened
	ra.send(4, {"p": [1, 2], "z": "farm"})
	for i in 60:
		if not got.is_empty():
			break
		await create_timer(0.05).timeout
	check(not got.is_empty() and got[0][0] == 4 and got[0][1].z == "farm" and got[0][2] == ra.self_id, "B gets A's packet through the server")
	var left: Array = []
	rb.peer_left.connect(func(id: String) -> void: left.append(id))
	ra.leave()
	for i in 60:
		if not left.is_empty():
			break
		await create_timer(0.05).timeout
	check(left.has(ra.self_id), "A leaves: B is told")
	rb.leave()
	print("RESULT: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(fails)
