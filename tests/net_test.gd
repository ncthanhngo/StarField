extends SceneTree
## Headless test of the network layer (Backend + NakamaClient) against a fake in-process Nakama:
## login, cloud save round trip, newer-wins conflicts with a .bak copy, friends/groups requests,
## network errors and the offline switch. No server needed.
## Run: $GODOT --headless --path . --script res://tests/net_test.gd  (exit code = failures)
## Untyped on purpose: --script compiles before autoloads exist, so game class_names cannot be referenced statically.

const SLOT := "net_test"

var fails := 0

func check(cond: bool, msg: String) -> void:
	if cond:
		print("  ok   ", msg)
	else:
		fails += 1
		print("  FAIL ", msg)


## Stands in for HttpTransport: records every request and answers like a Nakama server.
class FakeNakama:
	extends RefCounted
	var reqs: Array = []
	var store := {} # key -> value string
	var versions := {} # key -> object version (Nakama's own, for conditional writes)
	var down := false

	func last() -> Dictionary:
		return reqs[-1] if not reqs.is_empty() else {}

	func request(method: String, path: String, headers: PackedStringArray, body: String) -> Dictionary:
		reqs.append({"method": method, "path": path, "headers": headers, "body": body})
		if down:
			return {"error": "network", "result": 4}
		var data: Variant = JSON.parse_string(body) if body != "" else {}
		if method == "GET" and path == "/api/farm/session":
			return _ok({"token": "erp-tok", "nakama": "https://lab.example/nakama"})
		if path.begins_with("/v2/account/authenticate/device"):
			return _ok({"token": "tok123", "refresh_token": "r", "created": true})
		if method == "GET" and path == "/v2/account":
			return _ok({"user": {"id": "u1", "username": "nong_dan"}})
		if method == "PUT" and path == "/v2/storage":
			var obj: Dictionary = data.objects[0]
			if obj.has("version") and obj.version != str(versions.get(obj.key, 0)):
				return {"code": 400, "body": JSON.stringify({"message": "Storage write rejected - version check failed."})}
			store[obj.key] = obj.value
			versions[obj.key] = versions.get(obj.key, 0) + 1
			return _ok({"acks": [{"collection": obj.collection, "key": obj.key, "version": str(versions[obj.key])}]})
		if method == "POST" and path == "/v2/storage":
			var key: String = data.object_ids[0].key
			return _ok({"objects": [{"key": key, "value": store[key], "version": str(versions.get(key, 0))}] if store.has(key) else []})
		if method == "GET" and path.begins_with("/v2/friend"):
			return _ok({"friends": [{"user": {"username": "ban_tu"}, "state": 0}]})
		if method == "POST" and path.begins_with("/v2/friend?usernames=nobody"):
			return {"code": 404, "body": JSON.stringify({"error": "x", "message": "user not found", "code": 5})}
		if method == "POST" and path.begins_with("/v2/friend") or path.ends_with("/join"):
			return _ok({})
		if method == "POST" and path == "/v2/group":
			return _ok({"id": "g1", "name": data.name, "max_count": data.max_count})
		if method == "GET" and path == "/v2/user/u1/group":
			return _ok({"user_groups": [{"group": {"id": "g1", "name": "Về Làng"}, "state": 2}]})
		return {"code": 404, "body": JSON.stringify({"message": "not found"})}

	func _ok(d: Dictionary) -> Dictionary:
		return {"code": 200, "body": JSON.stringify(d)}


func _initialize() -> void:
	create_timer(30.0).timeout.connect(func() -> void: print("TIMEOUT"); quit(99))
	_run.call_deferred()


func _run() -> void:
	var be = root.get_node("Backend")
	_cleanup(be)

	print("[offline]")
	be.enabled = false
	var res: Dictionary = await be.login("test-device-0001")
	check(res.has("error") and not be.online, "Backend.enabled = false: login refuses and stays offline")
	check(be.get_child_count() == 0, "no network client is built while disabled")
	be.enabled = true
	res = await be.friends()
	check(res.get("error", "") == "offline", "calls before login return {error: offline}")
	check(be.get_child_count() == 0, "still no client before login")

	var fake := FakeNakama.new()
	be.net.transport = fake
	print("[login]")
	res = await be.login("test-device-0001")
	check(not res.has("error") and be.online, "login succeeds and goes online")
	check(be.net.token == "tok123" and be.user_id == "u1" and be.username == "nong_dan", "session token and account kept")
	var auth: Dictionary = fake.reqs[0]
	var basic := "Authorization: Basic " + Marshalls.utf8_to_base64("defaultkey:")
	check(auth.method == "POST" and auth.path.contains("create=true") and basic in auth.headers, "device auth uses Basic server key and create=true")
	check(JSON.parse_string(auth.body).id == "test-device-0001", "device id sent in body")
	check("Authorization: Bearer tok123" in fake.last().headers, "later calls use the Bearer token")

	print("[cloud save]")
	be.save_data(SLOT, {"day": 5})
	res = await be.push_save(SLOT)
	check(res.get("version", 0) == 1 and fake.store.has(SLOT), "push uploads the save as version 1")
	var stored: Dictionary = JSON.parse_string(fake.store[SLOT])
	check(stored.data == be._read_raw(SLOT) and stored.saved_at == be._local_time(SLOT), "cloud copy is the raw file plus its save time")
	DirAccess.remove_absolute(be._slot_path(SLOT))
	res = await be.pull_save(SLOT)
	check(res.get("winner", "") == "remote" and be.load_data(SLOT).get("day", 0) == 5, "pull restores a missing local save")
	res = await be.pull_save(SLOT)
	check(res.get("winner", "") == "same", "pull again: already in sync, nothing changes")

	print("[conflict]")
	var t: int = be._local_time(SLOT)
	fake.store[SLOT] = JSON.stringify({"version": 7, "saved_at": t + 1000, "data": JSON.stringify({"day": 9})})
	res = await be.pull_save(SLOT)
	check(res.get("winner", "") == "remote" and be.load_data(SLOT).get("day", 0) == 9, "newer cloud copy wins")
	check(be.load_data(SLOT + ".bak").get("day", 0) == 5, "older local copy kept as .bak")
	be.save_data(SLOT, {"day": 12})
	t = be._local_time(SLOT)
	be.save_data(SLOT + ".sync", {"version": 7, "synced_at": t - 10}) # played since the last sync
	fake.store[SLOT] = JSON.stringify({"version": 7, "saved_at": t - 1000, "data": JSON.stringify({"day": 3})})
	res = await be.pull_save(SLOT)
	check(res.get("winner", "") == "local" and be.load_data(SLOT).get("day", 0) == 12,
		"local play on top of the cloud copy it last saw wins")
	check(be.load_data(SLOT + ".bak").get("day", 0) == 3, "older cloud copy kept as .bak")
	res = await be.push_save(SLOT)
	check(res.get("version", 0) == 8, "push after a conflict continues past the cloud version")
	be.save_data(SLOT, {"day": 1}) # a tab left open writes its old farm here, later than the cloud
	fake.store[SLOT] = JSON.stringify({"version": 9, "saved_at": be._local_time(SLOT) - 500, "data": JSON.stringify({"day": 14})})
	res = await be.pull_save(SLOT)
	check(res.get("winner", "") == "remote" and be.load_data(SLOT).get("day", 0) == 14,
		"a cloud version never seen here wins over a younger local file")

	print("[two sessions]")
	var stale_hits := [0]
	be.superseded.connect(func() -> void: stale_hits[0] += 1)
	fake.store[SLOT] = JSON.stringify({"version": 20, "saved_at": 0, "data": "{}"}) # the other tab saved
	be.save_data(SLOT, {"day": 1})
	res = await be.push_save(SLOT)
	check(res.get("error", "") == "superseded" and JSON.parse_string(fake.store[SLOT]).version == 20,
		"a session behind the cloud never overwrites it, whatever its save time")
	check(be.stale and stale_hits[0] == 1, "it is told so once, and stops sending saves up")
	res = await be.push_save(SLOT)
	check(res.get("error", "") == "superseded" and stale_hits[0] == 1, "later saves stay local")
	be.stale = false
	be._synced = 20
	fake.versions[SLOT] = 5
	res = await be.net.write_save(SLOT, {"version": 1}, "4")
	check(res.get("code", 0) == 400 and JSON.parse_string(fake.store[SLOT]).version == 20,
		"the server refuses a write made against an older object version")
	res = await be.push_save(SLOT)
	check(res.get("version", 0) == 21, "in step again: saves go up")
	be._synced = -1 # this session's first pull failed (no sign-in when the game opened)
	be.save_data(SLOT, {"day": 1}) # the new farm it started without the cloud copy
	res = await be.push_save(SLOT)
	check(res.get("error", "") == "not pulled" and JSON.parse_string(fake.store[SLOT]).version == 21,
		"a session that never read the cloud copy never writes over it")

	print("[friends and groups]")
	res = await be.friends()
	check(fake.last().method == "GET" and fake.last().path.begins_with("/v2/friend") and res.friends.size() == 1, "friends() lists /v2/friend")
	res = await be.add_friend("Bạn Tư")
	check(fake.last().method == "POST" and fake.last().path == "/v2/friend?usernames=" + "Bạn Tư".uri_encode(), "add_friend posts an encoded username")
	res = await be.group_create("Về Làng")
	var body: Dictionary = JSON.parse_string(fake.last().body)
	check(fake.last().path == "/v2/group" and body.name == "Về Làng" and body.max_count == 8 and body.open, "group_create: open group of 8")
	check(res.get("id", "") == "g1", "group id returned")
	res = await be.group_join("g1")
	check(fake.last().method == "POST" and fake.last().path == "/v2/group/g1/join" and not res.has("error"), "group_join posts /join")
	res = await be.my_groups()
	check(fake.last().path == "/v2/user/u1/group" and res.user_groups.size() == 1, "my_groups lists the user's groups")

	print("[errors]")
	res = await be.add_friend("nobody")
	check(res.get("code", 0) == 404 and res.get("error", "") == "user not found", "HTTP error -> {error, code}")
	fake.down = true
	res = await be.friends()
	check(res.has("error"), "network down -> {error}, no crash")
	var day_before: int = be.load_data(SLOT).get("day", 0)
	res = await be.pull_save(SLOT)
	check(res.has("error") and be.load_data(SLOT).get("day", 0) == day_before, "failed pull leaves the local save alone")
	var calls: int = fake.reqs.size()
	be.enabled = false
	res = await be.my_groups()
	check(res.has("error") and fake.reqs.size() == calls and not be.online, "disabled again: no network call, offline")
	be.enabled = true

	print("[real transport]")
	var client = load("res://scripts/net/nakama_client.gd").new()
	client.port = 1 # nothing listens here
	root.add_child(client)
	client.token = "x"
	res = await client.get_account()
	check(res.has("error"), "real HTTP transport with no server returns {error}")
	client.queue_free()

	print("[cloud sync in the game loop]")
	_cleanup(be)
	be.cloud_sync = false
	res = await be.sync_up(SLOT)
	check(res.get("error", "") == "cloud sync off", "no net.cfg: the game never syncs")
	be.cloud_sync = true
	fake.down = false
	be._set_online(false)
	fake.store.erase(SLOT)
	be.save_data(SLOT, {"day": 7})
	res = await be.sync_up(SLOT)
	check(be.online and res.has("version") and JSON.parse_string(fake.store[SLOT]).data == be._read_raw(SLOT),
		"after the night's save: logs in again and uploads it")
	_cleanup(be)
	be._set_online(false)
	res = await be.sync_down(SLOT)
	check(be.online and res.get("winner", "") == "remote" and be.load_data(SLOT).get("day", 0) == 7,
		"before the title: a fresh machine takes the cloud save")
	be.cloud_sync = false

	print("[hosted in the ERP]")
	var hc: NakamaClient = be.net
	hc.use_base("https://lab.example/nakama")
	check(hc.base_url() == "https://lab.example:443/nakama", "a proxied base keeps its path and default port")
	var relay := NakamaRelay.new(hc)
	check(relay.url.begins_with("wss://lab.example:443/nakama/ws?"), "the relay socket goes through the same proxy path")
	relay.free()
	hc.use_base("http://127.0.0.1:7350")
	res = await hc.host_session("http://127.0.0.1:3000/api/farm/session")
	check(not res.has("error") and hc.token == "erp-tok", "the hosting page's session route gives the token")
	check(hc.base_url() == "https://lab.example:443/nakama", "and names the Nakama base to use")
	fake.down = true
	hc.use_base("http://127.0.0.1:7350")
	res = await hc.host_session("http://127.0.0.1:3000/api/farm/session")
	check(res.has("error") and hc.base_url() == "http://127.0.0.1:7350", "a failed session route leaves the client as it was")
	fake.down = false
	_cleanup(be)
	print("RESULT: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(fails)


func _cleanup(be) -> void:
	for s in [SLOT, SLOT + ".bak", SLOT + ".sync"]:
		DirAccess.remove_absolute(be._slot_path(s))
