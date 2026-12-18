class_name NakamaClient
extends Node
## Minimal Nakama REST client (device login, account, cloud save storage, friends, groups).
## HTTPRequest nodes only (no threads), so it runs on Web. Every call is awaited and returns a
## Dictionary; failures return {"error": ...} and never raise. Owned by the Backend autoload:
## game code goes through Backend, not here.
## The HTTP layer is `transport`: any object with request(method, path, headers, body) -> Dictionary
## ({"code": int, "body": String} or {"error": ...}); tests swap in a fake one.

const CONFIG_PATH := "user://net.cfg" ## optional overrides, section [nakama]
const SAVE_COLLECTION := "saves"
const GROUP_MAX := 8
const TIMEOUT := 10.0

var host := "127.0.0.1"
var port := 7350
var scheme := "http"
var server_key := "defaultkey" ## Nakama's public default; real servers set it in net.cfg
## The same account on several machines: net.cfg `account` (6–128 characters, kept secret);
## "" logs in by this machine's id.
var account := ""
## A path in front of the API when Nakama sits behind a proxy ("/nakama" in the ERP).
var path := ""
var token := ""
var transport: Object


func _init() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) == OK:
		host = str(cfg.get_value("nakama", "host", host))
		port = int(cfg.get_value("nakama", "port", port))
		scheme = str(cfg.get_value("nakama", "scheme", scheme))
		server_key = str(cfg.get_value("nakama", "server_key", server_key))
		account = str(cfg.get_value("nakama", "account", account))
	transport = HttpTransport.new(self)


func base_url() -> String:
	return "%s://%s:%d%s" % [scheme, host, port, path]


## Points the client at `url` (scheme://host[:port][/path]), as the hosting page serves it.
func use_base(url: String) -> void:
	var rest := url
	scheme = rest.get_slice("://", 0)
	rest = rest.get_slice("://", 1)
	var authority := rest.get_slice("/", 0)
	path = rest.substr(authority.length()).trim_suffix("/")
	host = authority.get_slice(":", 0)
	port = int(authority.get_slice(":", 1)) if ":" in authority else (443 if scheme == "https" else 80)


## Takes a session the hosting page made for its signed-in user (the ERP: GET `url` with the
## page's own cookie answers {"token": ..., "nakama": "<base url>"}): no login of our own.
func host_session(url: String) -> Dictionary:
	var page_base := url.get_slice("://", 0) + "://" + url.get_slice("://", 1).get_slice("/", 0)
	var saved := [scheme, host, port, path]
	use_base(page_base)
	var res: Dictionary = await transport.request("GET", url.substr(page_base.length()), PackedStringArray(), "")
	if res.has("error") or int(res.get("code", 0)) != 200:
		scheme = saved[0]
		host = saved[1]
		port = saved[2]
		path = saved[3]
		return {"error": res.get("error", "host session %d" % int(res.get("code", 0)))}
	var parsed: Variant = JSON.parse_string(str(res.get("body", "")))
	if not (parsed is Dictionary) or str(parsed.get("token", "")) == "":
		return {"error": "no session token"}
	use_base(str(parsed.get("nakama", page_base + "/nakama")))
	token = str(parsed.token)
	return parsed


func authenticate_device(device_id: String) -> Dictionary:
	var basic := "Basic " + Marshalls.utf8_to_base64(server_key + ":")
	var res := await _call("POST", "/v2/account/authenticate/device?create=true", {"id": device_id}, basic)
	if res.has("error"):
		return res
	token = str(res.get("token", ""))
	return res if token != "" else {"error": "no session token"}


## Logs in with a custom id (the player's own `account`, the same on every machine).
func authenticate_custom(custom_id: String) -> Dictionary:
	var basic := "Basic " + Marshalls.utf8_to_base64(server_key + ":")
	var res := await _call("POST", "/v2/account/authenticate/custom?create=true", {"id": custom_id}, basic)
	if res.has("error"):
		return res
	token = str(res.get("token", ""))
	return res if token != "" else {"error": "no session token"}


func get_account() -> Dictionary:
	return await _call("GET", "/v2/account")


## Stores `value` (a Dictionary) as the object saves/<slot>, readable and writable only by its owner.
## `expect`: the stored object's version as read_save gave it; the server then refuses the write
## if someone wrote it since (two sessions of one player). "" writes whatever is there.
func write_save(slot: String, value: Dictionary, expect := "") -> Dictionary:
	var obj := {"collection": SAVE_COLLECTION, "key": slot, "value": JSON.stringify(value),
		"permission_read": 1, "permission_write": 1}
	if expect != "":
		obj["version"] = expect
	return await _call("PUT", "/v2/storage", {"objects": [obj]})


## {"value": Dictionary, "object_version": String} when the object exists, {} when it does not,
## {"error"} on failure.
func read_save(slot: String, user_id: String) -> Dictionary:
	var ids := [{"collection": SAVE_COLLECTION, "key": slot, "user_id": user_id}]
	var res := await _call("POST", "/v2/storage", {"object_ids": ids})
	if res.has("error"):
		return res
	var objects: Array = res.get("objects", [])
	if objects.is_empty():
		return {}
	var value: Variant = JSON.parse_string(str(objects[0].get("value", "")))
	if not value is Dictionary:
		return {"error": "bad stored value"}
	return {"value": value, "object_version": str(objects[0].get("version", ""))}


## Stores a JSON object `collection/key` for this user; `public` lets everyone read it.
func write_object(collection: String, key: String, value: Dictionary, public := false) -> Dictionary:
	var obj := {"collection": collection, "key": key, "value": JSON.stringify(value),
		"permission_read": 2 if public else 1, "permission_write": 1}
	return await _call("PUT", "/v2/storage", {"objects": [obj]})


## The objects `collection/key` of each user in `user_ids` that exist and may be read:
## {"objects": [{"user_id", "value": Dictionary}]} or {"error"}.
func read_objects(collection: String, key: String, user_ids: Array) -> Dictionary:
	var ids := user_ids.map(func(u: String) -> Dictionary: return {"collection": collection, "key": key, "user_id": u})
	var res := await _call("POST", "/v2/storage", {"object_ids": ids})
	if res.has("error"):
		return res
	var out: Array = []
	for o: Dictionary in res.get("objects", []):
		var value: Variant = JSON.parse_string(str(o.get("value", "")))
		if value is Dictionary:
			out.append({"user_id": str(o.get("user_id", "")), "value": value})
	return {"objects": out}


## Calls server function `id` (server/modules/ve_lang.lua) with a JSON payload; returns its
## JSON reply as a Dictionary, or {"error", "code"}.
func call_rpc(id: String, payload: Dictionary) -> Dictionary:
	var res := await _call("POST", "/v2/rpc/" + id.uri_encode(), JSON.stringify(payload))
	if res.has("error"):
		return res
	var out: Variant = JSON.parse_string(str(res.get("payload", "")))
	return out if out is Dictionary else {}


func list_friends() -> Dictionary:
	return await _call("GET", "/v2/friend?limit=100")


func add_friend(username: String) -> Dictionary:
	return await _call("POST", "/v2/friend?usernames=" + username.uri_encode())


## Sends a friend request to (or accepts one from) the account `user_id`.
func add_friend_id(user_id: String) -> Dictionary:
	return await _call("POST", "/v2/friend?ids=" + user_id.uri_encode())


## Turns down a request, takes one back, or ends a friendship.
func remove_friend_id(user_id: String) -> Dictionary:
	return await _call("DELETE", "/v2/friend?ids=" + user_id.uri_encode())


func create_group(group_name: String, max_count := GROUP_MAX) -> Dictionary:
	return await _call("POST", "/v2/group", {"name": group_name, "open": true, "max_count": max_count})


func join_group(group_id: String) -> Dictionary:
	return await _call("POST", "/v2/group/%s/join" % group_id.uri_encode())


func list_groups(group_name := "") -> Dictionary:
	var query := "?limit=20" + ("&name=" + group_name.uri_encode() if group_name != "" else "")
	return await _call("GET", "/v2/group" + query)


func user_groups(user_id: String) -> Dictionary:
	return await _call("GET", "/v2/user/%s/group" % user_id.uri_encode())


func _call(method: String, path: String, body: Variant = null, auth := "") -> Dictionary:
	if auth == "":
		if token == "":
			return {"error": "not logged in"}
		auth = "Bearer " + token
	var headers := PackedStringArray(["Authorization: " + auth,
		"Content-Type: application/json", "Accept: application/json"])
	var payload := "" if body == null else JSON.stringify(body)
	var raw: Variant = await transport.request(method, path, headers, payload)
	if not raw is Dictionary:
		return {"error": "bad transport reply"}
	if raw.has("error"):
		return raw
	var code := int(raw.get("code", 0))
	var text := str(raw.get("body", ""))
	var parsed: Variant = JSON.parse_string(text) if text != "" else {}
	if code < 200 or code >= 300:
		var msg: String = parsed.get("message", "http %d" % code) if parsed is Dictionary else "http %d" % code
		return {"error": msg, "code": code}
	return parsed if parsed is Dictionary else {}


## Real transport: one HTTPRequest child per call, freed when it answers.
class HttpTransport:
	extends RefCounted
	const METHODS := {"GET": HTTPClient.METHOD_GET, "POST": HTTPClient.METHOD_POST,
		"PUT": HTTPClient.METHOD_PUT, "DELETE": HTTPClient.METHOD_DELETE}
	var owner_node: Node

	func _init(node: Node) -> void:
		owner_node = node

	func request(method: String, path: String, headers: PackedStringArray, body: String) -> Dictionary:
		if not owner_node.is_inside_tree():
			return {"error": "client not in tree"}
		var http := HTTPRequest.new()
		http.timeout = TIMEOUT
		# The answers are small JSON; on the web the browser already undoes gzip, and a second
		# inflate of a proxied (gzipped) reply fails.
		http.accept_gzip = false
		owner_node.add_child(http)
		var err := http.request(owner_node.base_url() + path, headers, METHODS.get(method, HTTPClient.METHOD_GET), body)
		if err != OK:
			http.queue_free()
			return {"error": "request failed: " + error_string(err)}
		var reply: Array = await http.request_completed
		http.queue_free()
		if int(reply[0]) != HTTPRequest.RESULT_SUCCESS:
			return {"error": "network", "result": int(reply[0])}
		return {"code": int(reply[1]), "body": (reply[3] as PackedByteArray).get_string_from_utf8()}
