extends Node
## Meeting other players out of the farm. Everyone online and not away visiting (Visit.is_guest) is in
## one named relay room; out of their own farm (every public zone: the village, the ferry, the
## beaches, the shops...) they send where they stand, and see the others standing in the same
## zone. Each player still walks in their own Làng Vĩnh Hy: only the figures are shared.
## Facing someone and pressing X: make friends (a request they agree to), ask them over to the
## farm (opens the door and sends the code), say hello. The shared jobs done together here
## (CoopNet: the seine net at Bãi Nam, the đình's daily board) count who is in the same zone.

signal changed ## people came, went or changed zone, or the friend list changed
signal notice(text: String)
## A packet for the shared jobs (CoopNet), from `sender` (a peer id).
signal job_packet(op: int, data: Dictionary, sender: String)

const ROOM := "lang-vinh-hy-cho-chung"
## Zones that are the player's own (their farm and its buildings, their mine): nobody else shows.
const PRIVATE_ZONES: Array[String] = ["farm", "house", "greenhouse", "coop", "barn", "cellar", "cave", "mine",
	"bat_cave", "apartment"]
const OP_HI := 1 # {uid, name, look, re}: here I am (to all on arrival; "re" to a newcomer in reply)
const OP_POS := 2 # {z, p, f, m}: zone ("" out of sight), position, facing, walking
const OP_SAY := 3 # {k}: a greeting (RemotePlayer.EMOTES)
const OP_FRIEND := 4 # {name}: I sent you a friend request (or agreed to yours)
const OP_INVITE := 5 # {code, name}: come over to my farm
const OP_JOB := 20 # and up: CoopNet's packets
const POS_RATE := 8.0
const RETRY_SECS := 20.0

var relay: NetRelay
var farm: Farm
var people: Dictionary = {} ## peer id -> {"uid", "name", "look", "zone"}
var avatars: Dictionary = {} ## peer id -> RemotePlayer
var friends: Dictionary = {} ## account id -> Backend.FRIEND / ASKED / ASKED_ME
## Connects by itself when online; tests turn this off and call start() with a LocalRelay.
var auto := true
var coop: CoopNet ## the jobs done together (the seine net, the đình's board)

var _connecting := false
var _retry := 0.0
var _pos_accum := 0.0
var _sent_zone := "-"


func _ready() -> void:
	coop = CoopNet.new()
	coop.name = "Coop"
	add_child(coop)


static func is_public(zone: String) -> bool:
	return zone != "" and not PRIVATE_ZONES.has(zone)


func register(f: Farm) -> void:
	farm = f


func is_on() -> bool:
	return relay != null and relay.match_id != ""


## The zone this player shows in ("" on their own farm or while away visiting).
func my_zone() -> String:
	return farm.zone if farm != null and is_public(farm.zone) and not Visit.is_guest() else ""


## The peers standing in the player's zone now.
func here() -> Array:
	var z := my_zone()
	if z == "":
		return []
	return people.keys().filter(func(id: String) -> bool: return people[id].zone == z)


## Joins the meeting room. Awaits; true once in.
func start(r: NetRelay = null) -> bool:
	if relay != null or _connecting:
		return false
	r = r if r != null else Backend.realtime()
	if r == null:
		return false
	_connecting = true
	relay = r
	if r.get_parent() == null:
		add_child(r)
	var settled := [null]
	r.opened.connect(func(_id: String, _self: String, _peers: Array) -> void: settled[0] = true)
	r.closed.connect(func() -> void:
		if settled[0] == null:
			settled[0] = false
		else:
			_drop())
	r.received.connect(_on_received)
	r.peer_left.connect(_forget)
	r.create(ROOM)
	while settled[0] == null:
		await get_tree().process_frame
	_connecting = false
	if not settled[0]:
		_drop()
		return false
	_sent_zone = "-"
	relay.send(OP_HI, _hi(false))
	refresh_friends()
	changed.emit()
	return true


func stop() -> void:
	_drop()


## Reads the friend list again (who is a friend, who asked).
func refresh_friends() -> void:
	var res := await Backend.friend_list()
	if res.has("error"):
		return
	friends.clear()
	for f: Dictionary in res.friends:
		friends[f.user_id] = f.state
	changed.emit()


## Says a greeting to everyone in the zone (and shows it over the player's head).
func say(kind: String) -> void:
	if is_on():
		relay.send(OP_SAY, {"k": kind})
	if farm != null:
		RemotePlayer.float_text(farm.player, RemotePlayer.EMOTES.get(kind, "!"))


## Asks `peer` to be friends (or agrees, when they asked first).
func befriend(peer: String) -> void:
	if not people.has(peer):
		return
	var p: Dictionary = people[peer]
	var res := await Backend.add_friend_id(p.uid)
	if res.has("error"):
		notice.emit("Chưa kết bạn được: %s" % res.error)
		return
	var agreed: bool = friends.get(p.uid, -1) == Backend.ASKED_ME
	if is_on():
		relay.send(OP_FRIEND, {"name": my_name(), "agreed": agreed}, [peer])
	notice.emit("Bạn và %s đã là bạn bè!" % p.name if agreed else "Đã gửi lời kết bạn tới %s." % p.name)
	await refresh_friends()


## Asks `peer` over: opens this farm's door (Visit) and sends them the code.
func invite(peer: String) -> void:
	if not people.has(peer):
		return
	var to: String = people[peer].name
	var code := Visit.code if Visit.is_host() else await Visit.open_door()
	if code == "":
		return
	if relay != null:
		relay.send(OP_INVITE, {"code": code, "name": my_name()}, [peer])
	notice.emit("Đã mời %s sang nhà. Về trang trại đón khách nhé!" % to)


## Facing someone and pressing X: what to do with them.
func meet(peer: String) -> void:
	if not people.has(peer) or farm == null:
		return
	var p: Dictionary = people[peer]
	var state: int = friends.get(p.uid, -1)
	var opts: Array = []
	var status := ""
	if state == Backend.FRIEND:
		status = "Hai bạn là bạn bè."
	elif state == Backend.ASKED:
		status = "Đã gửi lời kết bạn, đang chờ %s đồng ý." % p.name
	elif state == Backend.ASKED_ME:
		status = "%s muốn kết bạn với bạn." % p.name
		opts.append(["friend", "Đồng ý kết bạn", ""])
	else:
		opts.append(["friend", "Kết bạn", ""])
	opts.append_array([["invite", "Mời sang nhà chơi", ""], ["hello", "Chào", ""], ["leave", "Thôi", ""]])
	farm.choice_requested.emit(p.name, status, opts, _met.bind(peer))


func _met(key: String, peer: String) -> void:
	match key:
		"friend":
			befriend(peer)
		"invite":
			invite(peer)
		"hello":
			say("hello")


## A shared job's packet to everyone in the room (CoopNet), or to `to`.
func send_job(op: int, data: Dictionary, to: Array = []) -> void:
	if is_on():
		relay.send(op, data, to)


func self_id() -> String:
	return relay.self_id if relay != null else ""


func _process(delta: float) -> void:
	if farm == null or not is_instance_valid(farm.player):
		return
	if relay == null:
		if auto and not _connecting and not Visit.is_guest() and Backend.online:
			_retry -= delta
			if _retry <= 0.0:
				_retry = RETRY_SECS
				start()
		return
	if _connecting:
		return
	if Visit.is_guest(): # their figure walks someone else's farm now
		_drop()
		return
	var z := my_zone()
	_pos_accum += delta
	if (z != "" and _pos_accum >= 1.0 / POS_RATE) or z != _sent_zone:
		_pos_accum = 0.0
		if z != _sent_zone and z != CoopDB.SEINE_ZONE:
			coop.left_beach()
		_sent_zone = z
		var p := farm.player
		relay.send(OP_POS, {"z": z, "p": [p.global_position.x, p.global_position.y],
			"f": [p.facing.x, p.facing.y], "m": p.velocity.length() > 1.0})
	for id: String in avatars:
		avatars[id].visible = z != "" and avatars[id].zone == z


func _on_received(op: int, d: Dictionary, sender: String) -> void:
	if op >= OP_JOB:
		if people.has(sender):
			job_packet.emit(op, d, sender)
		return
	match op:
		OP_HI:
			var fresh := not people.has(sender)
			people[sender] = {"uid": str(d.get("uid", "")), "name": str(d.get("name", "Bạn nhà nông")).left(24),
				"look": d.get("look", {}) if d.get("look") is Dictionary else {}, "zone": people.get(sender, {}).get("zone", "")}
			_spawn(sender)
			if fresh and not bool(d.get("re", false)):
				relay.send(OP_HI, _hi(true), [sender])
				_sent_zone = "-" # and where we stand
			changed.emit()
		OP_POS:
			if not people.has(sender) or not d.get("p") is Array or not d.get("f") is Array:
				return
			var z := str(d.get("z", ""))
			var moved_zone: bool = people[sender].zone != z
			people[sender].zone = z
			avatars[sender].update(Vector2(float(d.p[0]), float(d.p[1])), Vector2i(int(d.f[0]), int(d.f[1])),
				bool(d.get("m", false)), z)
			if moved_zone:
				changed.emit()
		OP_SAY:
			if avatars.has(sender) and avatars[sender].visible:
				avatars[sender].emote(str(d.get("k", "")))
		OP_FRIEND:
			if people.has(sender):
				var who: String = people[sender].name
				notice.emit("%s đã đồng ý: hai bạn là bạn bè!" % who if bool(d.get("agreed", false))
					else "%s muốn kết bạn: đứng trước mặt họ bấm X, hoặc mở menu E trang Bạn bè." % who)
				refresh_friends()
		OP_INVITE:
			var code := str(d.get("code", ""))
			if code == "" or farm == null or Visit.mode != "":
				return
			farm.choice_requested.emit("Lời mời", "%s mời bạn sang trang trại chơi." % str(d.get("name", "Bạn")).left(24),
				[["go", "Sang chơi", ""], ["no", "Để sau", ""]], _invited.bind(code))


func _invited(key: String, code: String) -> void:
	if key == "go" and Visit.mode == "":
		Visit.visit(code)


func _hi(reply: bool) -> Dictionary:
	return {"uid": Backend.user_id, "name": my_name(), "look": GameState.look, "re": reply}


func _spawn(peer: String) -> void:
	if avatars.has(peer) or farm == null:
		return
	var a := RemotePlayer.new()
	a.setup(peer, people[peer].name, people[peer].look)
	a.make_meetable(meet.bind(peer))
	a.visible = false
	farm.entities.add_child(a)
	avatars[peer] = a


func _forget(peer: String) -> void:
	people.erase(peer)
	if avatars.has(peer):
		avatars[peer].queue_free()
		avatars.erase(peer)
	changed.emit()


func _drop() -> void:
	for id: String in avatars:
		avatars[id].queue_free()
	avatars.clear()
	people.clear()
	if relay != null:
		relay.leave()
		relay.queue_free()
	relay = null
	_connecting = false
	changed.emit()


## The name this player goes by with others (from the opening, else their ERP name).
func my_name() -> String:
	if GameState.player_name != "":
		return GameState.player_name
	if Backend.display_name != "":
		return Backend.display_name
	return Backend.username if Backend.username != "" else "Bạn nhà nông"
