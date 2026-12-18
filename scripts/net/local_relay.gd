class_name LocalRelay
extends NetRelay
## In-process relay: rooms live in a static table, packets arrive on the next frame (as over a
## network, never inside the sender's call). `cut()` drops this peer as a lost connection would.

static var _rooms: Dictionary = {} # match id -> Array[LocalRelay]
static var _next := 0


func create(room_name := "") -> void:
	if room_name != "":
		_open(room_name)
		return
	_next += 1
	_open("room%d" % _next)


func join(id: String) -> void:
	if not _rooms.has(id):
		_close_later()
		return
	_open(id)


func send(op: int, data: Dictionary, to: Array = []) -> void:
	if match_id == "":
		return
	var copy: Dictionary = JSON.parse_string(JSON.stringify(data)) # what goes over the wire
	for r: LocalRelay in _rooms.get(match_id, []):
		if r != self and (to.is_empty() or to.has(r.self_id)):
			r._deliver.call_deferred(op, copy, self_id)


func leave() -> void:
	_drop(false)


## A lost connection: the others see this peer leave, this end gets `closed`.
func cut() -> void:
	_drop(true)


func _open(id: String) -> void:
	_next += 1
	match_id = id
	self_id = "peer%d" % _next
	var room: Array = _rooms.get(id, [])
	var peers: Array = room.map(func(r: LocalRelay) -> String: return r.self_id)
	for r: LocalRelay in room:
		r.peer_joined.emit.call_deferred(self_id)
	room.append(self)
	_rooms[id] = room
	opened.emit.call_deferred(id, self_id, peers)


func _drop(notify_self: bool) -> void:
	if match_id == "":
		return
	var room: Array = _rooms.get(match_id, [])
	room.erase(self)
	for r: LocalRelay in room:
		r.peer_left.emit.call_deferred(self_id)
	if room.is_empty():
		_rooms.erase(match_id)
	match_id = ""
	if notify_self:
		_close_later()


func _close_later() -> void:
	closed.emit.call_deferred()


func _deliver(op: int, data: Dictionary, sender: String) -> void:
	if match_id != "":
		received.emit(op, data, sender)


func _exit_tree() -> void:
	_drop(false)
