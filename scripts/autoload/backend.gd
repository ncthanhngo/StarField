extends Node
## Single entry point for persistence (and later networking).
## Uses user:// only and no threads, so it stays Web-export compatible.

const SAVE_DIR := "user://saves"

## Network (Nakama via NakamaClient): login, cloud save, friends, "Về Làng" groups. Offline play
## never needs it: the user:// save stays the source of truth, the cloud copy is a sync target.

signal online_changed(online: bool)
## Another session of this player (a second browser tab, another machine) saved after this one
## last synced: this session's saves would undo that play, so they are no longer sent up.
signal superseded

const DEVICE_SLOT := "net_device"
const DOOR_COLLECTION := "visits"
const DOOR_KEY := "door"
const BACKUP_DAYS := 7

## Off in tests, so they neither read nor overwrite the player's save (and never go online).
var enabled := true
## True after a successful login; always false while `enabled` is off.
var online: bool:
	get:
		return enabled and _online
## Created on first use, so offline play never builds a client.
var net: NakamaClient:
	get:
		if net == null:
			net = NakamaClient.new()
			add_child(net)
		return net
var user_id := ""
var username := ""
## The player's name on the server (in the ERP: their ERP name), "" when unknown.
var display_name := ""
## The player's "Về Làng" group (the first one they are in), "" when none.
var group_id := ""
## On the web the game runs inside the EVSELab ERP (/campus), which signs the player in: the
## page's own session route answers a Nakama session for its user (one ERP account = one player).
const HOST_SESSION := "/api/farm/session"
var hosted := OS.has_feature("web")
## Where this player's files live. Hosted, the browser is shared by whoever signs in to the ERP
## on it, so each account gets its own folder (set at login, before any save is read).
var save_dir := SAVE_DIR
## Cloud sync in the game loop (sync_down before the title, sync_up after each night's save)
## runs only when user://net.cfg names a server or a hosting page signs the player in; without
## either, play stays fully offline.
var cloud_sync := FileAccess.file_exists(NakamaClient.CONFIG_PATH) or hosted
var _online := false
var _uploading := false
var _synced := -1 # cloud version this session is in step with (pulled or pushed); -1: none yet
var stale := false # superseded: nothing more is sent up from this session




## Network calls (the HTTP client is a child) go on while the game is paused: hidden in the ERP
## it still sends its last save up (main._erp_says).
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func save_data(slot: String, data: Dictionary) -> Error:
	DirAccess.make_dir_recursive_absolute(save_dir)
	var file := FileAccess.open(_slot_path(slot), FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data))
	return OK


func load_data(slot: String) -> Dictionary:
	var path := _slot_path(slot)
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


func has_save(slot: String) -> bool:
	return FileAccess.file_exists(_slot_path(slot))


func _slot_path(slot: String) -> String:
	return "%s/%s.json" % [save_dir, slot]


func login(device_id := "") -> Dictionary:
	if not enabled:
		return {"error": "disabled"}
	var res: Dictionary
	if hosted and device_id == "":
		res = await net.host_session(_page_origin() + HOST_SESSION)
	elif device_id == "" and net.account != "":
		res = await net.authenticate_custom(net.account) # one account on every machine (net.cfg)
	else:
		res = await net.authenticate_device(device_id if device_id != "" else _device_id())
	if not res.has("error"):
		res = await net.get_account()
	if res.has("error"):
		_set_online(false)
		return res
	var user: Dictionary = res.get("user", {})
	user_id = str(user.get("id", ""))
	username = str(user.get("username", ""))
	if hosted and user_id != "":
		save_dir = "%s/%s" % [SAVE_DIR, user_id]
	display_name = str(user.get("display_name", ""))
	_set_online(user_id != "")
	if online:
		print("Backend: online as %s (%s)" % [username, display_name])
		await refresh_group()
	return res if online else {"error": "no user id"}


func refresh_group() -> void:
	var res := await my_groups()
	group_id = ""
	for g: Dictionary in res.get("user_groups", []):
		if int(g.get("state", 3)) <= 2:
			group_id = str(g.get("group", {}).get("id", ""))
			return


## Calls a "Mạng lưới Về Làng" server function (server/modules/ve_lang.lua).
func server(id: String, payload: Dictionary) -> Dictionary:
	var guard := _guard()
	return guard if not guard.is_empty() else await net.call_rpc(id, payload)


## Uploads the local save file as-is with a version number and its save time. Refuses when the
## cloud holds a newer copy from another machine, or when this session has not read the cloud
## copy yet (pull first).
func push_save(slot: String) -> Dictionary:
	var guard := _guard()
	if not guard.is_empty():
		return guard
	if not has_save(slot):
		return {"error": "no local save"}
	var remote := await net.read_save(slot, user_id)
	if remote.has("error"):
		return remote
	if stale:
		return {"error": "superseded"}
	if _synced < 0 and remote.has("value"):
		# This session never read the cloud copy (its first pull failed): what it holds may be a
		# farm started without it, and must not replace the one up there.
		return {"error": "not pulled"}
	var meta := load_data(slot + ".sync")
	var saved_at := _local_time(slot)
	var version := _synced if _synced >= 0 else int(meta.get("version", 0))
	if remote.has("value"):
		# Version, not save time, decides: a session left open in another tab saves "now" too,
		# and must not write its old farm over the play saved since.
		if int(remote.value.get("version", 0)) > version:
			return _supersede()
	version += 1
	var res := await net.write_save(slot, {"version": version, "saved_at": saved_at, "data": _read_raw(slot)},
		str(remote.get("object_version", "")))
	if res.has("error"):
		return _supersede() if int(res.get("code", 0)) == 400 and remote.has("value") else res
	_synced = version
	save_data(slot + ".sync", {"version": version, "synced_at": saved_at})
	return {"version": version, "saved_at": saved_at}


func _supersede() -> Dictionary:
	if not stale:
		stale = true
		superseded.emit()
	return {"error": "superseded"}


## Downloads the cloud copy. The newer save time wins; the older copy is kept as <slot>.bak.json
## (pruned after BACKUP_DAYS). Returns {"winner": "remote" | "local" | "same"} or {"error"}.
func pull_save(slot: String) -> Dictionary:
	var guard := _guard()
	if not guard.is_empty():
		return guard
	var res := await net.read_save(slot, user_id)
	if res.has("error"):
		return res
	_prune_backups()
	if not res.has("value"):
		_synced = 0
		return {"winner": "local"}
	var remote: Dictionary = res.value
	var r_version := int(remote.get("version", 0))
	var r_data := str(remote.get("data", ""))
	_synced = r_version
	if not has_save(slot):
		return _take_remote(slot, r_version, r_data)
	var meta := load_data(slot + ".sync")
	var l_version := int(meta.get("version", -1))
	var l_time := _local_time(slot)
	if r_version == l_version and l_time <= int(meta.get("synced_at", 0)):
		return {"winner": "same", "version": r_version}
	# The local copy wins only with play not sent up yet on top of the cloud copy it last saw.
	# A cloud version it never saw came from another session (tab, machine): that one wins, even
	# when the local file is younger (a tab left open keeps saving its old farm here).
	if r_version > l_version or int(remote.get("saved_at", 0)) > l_time:
		_write_raw(slot + ".bak", _read_raw(slot))
		return _take_remote(slot, r_version, r_data)
	_write_raw(slot + ".bak", r_data)
	return {"winner": "local"}


## Before the title: logs in (once) and takes the newer save from the cloud. Any failure just
## leaves the local save as it is, so a missing network never stops play.
func sync_down(slot: String) -> Dictionary:
	if not (enabled and cloud_sync):
		return {"error": "cloud sync off"}
	if not online:
		var res := await login()
		if res.has("error"):
			return res
	return await pull_save(slot)


## After a save: sends it up (logging in again if the session was lost). One upload at a time:
## a call made while one is under way is dropped (the next save sends the newer file anyway).
func sync_up(slot: String) -> Dictionary:
	if not (enabled and cloud_sync):
		return {"error": "cloud sync off"}
	if _uploading:
		return {"error": "upload under way"}
	_uploading = true
	var res := {}
	if not online:
		res = await login()
	if not res.has("error"):
		res = await push_save(slot)
	_uploading = false
	if res.has("error"):
		push_warning("Backend: save not sent up: %s" % res.error)
	return res


## A new realtime relay on the logged-in session (Visit adds it to the tree), or null offline.
func realtime() -> NetRelay:
	return NakamaRelay.new(net) if online else null


## Tells friends this world's door: `code` to join, "" when closed. Not awaited by callers.
func publish_door(code: String, who: String) -> Dictionary:
	var guard := _guard()
	if not guard.is_empty():
		return guard
	return await net.write_object(DOOR_COLLECTION, DOOR_KEY, {"code": code, "name": who}, true)


## Friends (both agreed) with their open door: [{"user_id", "name", "code"}] ("code" "" when closed).
func friend_doors() -> Dictionary:
	var res := await friend_list()
	if res.has("error"):
		return res
	var list: Array = []
	for f: Dictionary in res.friends:
		if f.state == FRIEND:
			list.append({"user_id": f.user_id, "name": f.name, "code": ""})
	if list.is_empty():
		return {"friends": list}
	var doors := await net.read_objects(DOOR_COLLECTION, DOOR_KEY, list.map(func(f: Dictionary) -> String: return f.user_id))
	for o: Dictionary in doors.get("objects", []):
		for f: Dictionary in list:
			if f.user_id == o.user_id:
				f.code = str(o.value.get("code", ""))
	return {"friends": list}


func friends() -> Dictionary:
	var guard := _guard()
	return guard if not guard.is_empty() else await net.list_friends()


func add_friend(name: String) -> Dictionary:
	var guard := _guard()
	return guard if not guard.is_empty() else await net.add_friend(name)


## A friend request to the player `id` (accepts theirs when they asked first).
func add_friend_id(id: String) -> Dictionary:
	var guard := _guard()
	return guard if not guard.is_empty() else await net.add_friend_id(id)


func remove_friend_id(id: String) -> Dictionary:
	var guard := _guard()
	return guard if not guard.is_empty() else await net.remove_friend_id(id)


## Everyone on this player's friend list: [{"user_id", "name", "state"}], state FRIEND (both
## agreed), ASKED (this player asked, waiting) or ASKED_ME (they asked, waiting for us).
const FRIEND := 0
const ASKED := 1
const ASKED_ME := 2
func friend_list() -> Dictionary:
	var res := await friends()
	if res.has("error"):
		return res
	var list: Array = []
	for f: Dictionary in res.get("friends", []):
		var u: Dictionary = f.get("user", {})
		var state := int(f.get("state", 3))
		if state <= ASKED_ME:
			list.append({"user_id": str(u.get("id", "")), "state": state,
				"name": str(u.get("display_name", "")) if str(u.get("display_name", "")) != "" else str(u.get("username", ""))})
	return {"friends": list}


func group_create(name: String) -> Dictionary:
	var guard := _guard()
	return guard if not guard.is_empty() else await net.create_group(name)


func group_join(id: String) -> Dictionary:
	var guard := _guard()
	return guard if not guard.is_empty() else await net.join_group(id)


func my_groups() -> Dictionary:
	var guard := _guard()
	return guard if not guard.is_empty() else await net.user_groups(user_id)


func _guard() -> Dictionary:
	if not enabled:
		return {"error": "disabled"}
	return {} if online else {"error": "offline"}


func _set_online(on: bool) -> void:
	if on != _online:
		_online = on
		online_changed.emit(on)


func _take_remote(slot: String, version: int, data: String) -> Dictionary:
	_write_raw(slot, data)
	save_data(slot + ".sync", {"version": version, "synced_at": _local_time(slot)})
	return {"winner": "remote", "version": version}


func _page_origin() -> String:
	return str(JavaScriptBridge.eval("window.location.origin", true))


func _device_id() -> String:
	var id := str(load_data(DEVICE_SLOT).get("id", ""))
	if id == "":
		id = Crypto.new().generate_random_bytes(16).hex_encode()
		save_data(DEVICE_SLOT, {"id": id})
	return id


func _local_time(slot: String) -> int:
	return int(FileAccess.get_modified_time(_slot_path(slot)))


func _read_raw(slot: String) -> String:
	return FileAccess.get_file_as_string(_slot_path(slot))


func _write_raw(slot: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(save_dir)
	var file := FileAccess.open(_slot_path(slot), FileAccess.WRITE)
	if file != null:
		file.store_string(text)


func _prune_backups() -> void:
	if not DirAccess.dir_exists_absolute(save_dir):
		return # a first run: nothing saved yet
	var cutoff := int(Time.get_unix_time_from_system()) - BACKUP_DAYS * 86400
	for f in DirAccess.get_files_at(save_dir):
		var path := "%s/%s" % [save_dir, f]
		if f.ends_with(".bak.json") and int(FileAccess.get_modified_time(path)) < cutoff:
			DirAccess.remove_absolute(path)
