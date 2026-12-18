class_name NakamaRelay
extends NetRelay
## Nakama realtime matches over a WebSocket (no threads: polled each frame, so it runs on Web).
## Relayed matches only: the server passes match_data between the players, the host of the
## world decides everything (Visit).

var url := ""
var _ws := WebSocketPeer.new()
var _was_open := false
var _cid := 0
var _pending := "" # "create" or the match id to join, sent once the socket opens
var _room_name := "" # a named match: the same name always gives the same match


## `client` gives the server address and session token (log in first).
func _init(client: NakamaClient = null) -> void:
	if client != null:
		var ws_scheme := "wss" if client.scheme == "https" else "ws"
		url = "%s://%s:%d%s/ws?lang=en&status=true&token=%s" % [ws_scheme, client.host, client.port, client.path,
			client.token.uri_encode()]


func create(room_name := "") -> void:
	_room_name = room_name
	_start("create")


func join(id: String) -> void:
	_start(id)


func send(op: int, data: Dictionary, to: Array = []) -> void:
	if match_id == "" or _ws.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return
	var msg := {"match_id": match_id, "op_code": str(op),
		"data": Marshalls.utf8_to_base64(JSON.stringify(data))}
	if not to.is_empty():
		msg.presences = to.map(func(id: String) -> Dictionary: return {"session_id": id})
	_send({"match_data_send": msg})


func leave() -> void:
	if match_id != "":
		_send({"match_leave": {"match_id": match_id}})
	match_id = ""
	_ws.close()


func _start(what: String) -> void:
	_pending = what
	if _ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		_request()
	elif _ws.connect_to_url(url) != OK:
		closed.emit.call_deferred()


func _request() -> void:
	if _pending == "create":
		_send({"match_create": {"name": _room_name} if _room_name != "" else {}})
	elif _pending != "":
		_send({"match_join": {"match_id": _pending}})
	_pending = ""


func _send(env: Dictionary) -> void:
	_cid += 1
	env.cid = str(_cid)
	_ws.send_text(JSON.stringify(env))


func _process(_delta: float) -> void:
	_ws.poll()
	var state := _ws.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN:
		if not _was_open:
			_was_open = true
			_request()
		while _ws.get_available_packet_count() > 0:
			_handle(_ws.get_packet().get_string_from_utf8())
	elif state == WebSocketPeer.STATE_CLOSED and _was_open:
		_was_open = false
		match_id = ""
		closed.emit()


func _handle(text: String) -> void:
	var env: Variant = JSON.parse_string(text)
	if not env is Dictionary:
		return
	if env.has("error"):
		closed.emit()
	elif env.has("match"):
		var m: Dictionary = env.match
		match_id = str(m.get("match_id", ""))
		self_id = str(m.get("self", {}).get("session_id", ""))
		var peers: Array = m.get("presences", []).map(func(p: Dictionary) -> String: return str(p.session_id))
		peers.erase(self_id)
		opened.emit(match_id, self_id, peers)
	elif env.has("match_data"):
		var d: Dictionary = env.match_data
		var payload: Variant = JSON.parse_string(Marshalls.base64_to_utf8(str(d.get("data", ""))))
		if payload is Dictionary:
			received.emit(int(d.get("op_code", 0)), payload, str(d.get("presence", {}).get("session_id", "")))
	elif env.has("match_presence_event"):
		var e: Dictionary = env.match_presence_event
		for p: Dictionary in e.get("joins", []):
			if str(p.session_id) != self_id:
				peer_joined.emit(str(p.session_id))
		for p: Dictionary in e.get("leaves", []):
			peer_left.emit(str(p.session_id))
