extends Node
## Visiting each other's Làng Vĩnh Hy (multiplayer-plan.md §4–5). Every player keeps their own
## world; a visit is live: the host opens the door (a relay room, the code is the room id),
## a guest joins, gets the host's world and walks in it. The host decides everything: a
## guest's soil commands, broken resources and placed things go to the host, who checks the
## permission and sends back what the world now is. What a guest earns (items, XP) stays
## theirs; the host's world, story and friendships never leave the host.
## Coming home: the guest's own world comes back, later by the time spent away; losing the
## host (network, host gone, host asleep for a minute) always brings the guest home safely.

signal changed ## mode, visitors or permission changed (menus refresh)
signal notice(text: String) ## something to tell the player
signal _settled(ok: bool) # the room opened / the welcome arrived, or not

const OP_HELLO := 1 # guest -> host: {name, look}
const OP_WELCOME := 2 # host -> guest: {name, perm, day, min, n, peers}
const OP_WORLD := 3 # host -> guest: {i, s}: part i of the world (n parts)
const OP_POS := 4 # anyone, to everyone in the room: {z, p, f, m}
const OP_CMD := 5 # guest -> host: a WorldCommand
const OP_CELL := 6 # host -> guests: {c, s}: what a soil cell now is
const OP_RES := 7 # anyone: {c, l}: a resource broke (l: the mine floor, 0 elsewhere)
const OP_OBJ := 8 # anyone: {c, s}: what a placed-object cell now is
const OP_TIME := 9 # host -> guests: {day, min}
const OP_SLEEP := 10 # host -> guests: the host went to bed
const OP_PERM := 11 # host -> guests: {perm}
const OP_EMOTE := 12 # anyone: {k}
const OP_KICK := 13 # host -> guest: {why}
const OP_BYE := 14 # guest -> host
const OP_PEER := 15 # host -> guests: {id, name, look}: someone else is here

const PERM_NAMES := {"view": "Chỉ xem", "help": "Giúp việc", "own": "Như nhà mình"}
const PERM_ORDER: Array[String] = ["view", "help", "own"]
## World changes a guest may make at each level ("resource": break rocks, fell trees).
const PERM_OPS := {
	"view": [],
	"help": ["water", "cut_weed", "resource", "plant"],
	"own": ["water", "cut_weed", "resource", "till", "plant", "harvest", "place", "fertilize", "uproot"],
}
const HELP_TOOLS: Array[String] = ["watering_can", "scythe", "axe", "pickaxe"]
const CHUNK := 2800 # characters of world data per packet (Nakama's default message cap is 4 KB)
const POS_RATE := 10.0 # position packets a second
const CROWD := 8 # more people than this in the world: half the position rate
const TIME_EVERY := 5.0 # seconds between clock packets
const SLEEP_GRACE := 60.0 # real seconds a guest has to leave once the host is in bed
const JOIN_TIMEOUT := 15.0
const CMD_PER_SECOND := 20 # a guest sending more is ignored (spam guard)

var mode := "" ## "" (alone), "host" or "guest"
var perm := "help" ## what guests may do (the host's choice; the guest's copy when visiting)
var locked := false ## host: no new guests
var host_name := "" ## guest: whose village this is
var code := "" ## the room code (host: give it to friends)
var relay: NetRelay
var farm: Farm
var guests: Dictionary = {} ## host: peer id -> {"name", "look"}
var avatars: Dictionary = {} ## peer id -> RemotePlayer

var _host_peer := ""
var _welcome: Dictionary = {}
var _parts: Array = []
var _home_world: Dictionary = {}
var _home_minutes := 0
var _arrived := 0 # host clock (day * 1440 + minutes) at arrival
var _applying := false # mirroring what came over the network: do not send it back
var _pos_accum := 0.0
var _time_accum := 0.0
var _leave_in := -1.0
var _spam: Dictionary = {} # peer -> [second, count]


func is_guest() -> bool:
	return mode == "guest"


func is_host() -> bool:
	return mode == "host"


## Whether the player on this machine may make world change `op` here.
func allows(op: String) -> bool:
	return mode != "guest" or PERM_OPS[perm].has(op)


## Whether the player may use item `id` here (a guest: by the host's permission).
func can_use(id: String) -> bool:
	if mode != "guest" or perm == "own":
		return true
	var t := ItemDB.get_type(id)
	if t == ItemDB.TYPE_SEED:
		return perm == "help" # sow the host's free soil with your own seeds
	if t == ItemDB.TYPE_SAPLING or CraftDB.PLACEABLE.has(id) or id in ["hoe", "to_ong"]:
		return false
	if HELP_TOOLS.has(id):
		return perm == "help"
	return true


func refusal() -> String:
	return "Chủ nhà cho quyền \"%s\": việc này chưa được làm ở đây." % PERM_NAMES[perm]


## "Làng Vĩnh Hy của <tên>" while visiting, the open door while hosting, "" alone.
func banner() -> String:
	if mode == "guest":
		return "Làng Vĩnh Hy của %s · %s" % [host_name, PERM_NAMES[perm]]
	if mode == "host":
		return "Đang mở cửa (mã %s) · %d khách" % [code, guests.size()]
	return ""


## The farm this machine plays on (called by Farm when it is ready).
func register(f: Farm) -> void:
	farm = f
	f.world_command.connect(_on_local_command)
	f.resources.broken.connect(_on_local_broken)
	f.placeables.changed.connect(_on_local_object)


# --- hosting -------------------------------------------------------------

## Opens this world to visitors. Awaits; returns the room code ("" if it could not open).
func open_door(r: NetRelay = null) -> String:
	if mode != "":
		return ""
	r = r if r != null else Backend.realtime()
	if r == null:
		notice.emit("Cần kết nối mạng để mở cửa đón khách.")
		return ""
	_use(r)
	relay.create()
	if not await _settled:
		_drop_relay()
		notice.emit("Không mở được cửa: chưa kết nối được máy chủ.")
		return ""
	mode = "host"
	code = relay.match_id
	Backend.publish_door(code, _my_name())
	changed.emit()
	return code


func close_door() -> void:
	if mode != "host":
		return
	relay.send(OP_KICK, {"why": "Chủ nhà đã đóng cửa."})
	Backend.publish_door("", _my_name())
	_end()
	notice.emit("Đã đóng cửa.")


func set_perm(level: String) -> void:
	perm = level
	if mode == "host":
		relay.send(OP_PERM, {"perm": perm})
	changed.emit()


func set_locked(on: bool) -> void:
	locked = on
	changed.emit()


func kick(peer: String) -> void:
	if guests.has(peer):
		relay.send(OP_KICK, {"why": "Chủ nhà mời bạn về."}, [peer])
		_forget(peer)


## The host is going to bed: guests get SLEEP_GRACE seconds to go home.
func host_sleeping() -> void:
	if mode == "host" and not guests.is_empty():
		relay.send(OP_SLEEP, {})


# --- visiting ------------------------------------------------------------

## Visits the world with room `room`. Awaits; true once standing in it.
func visit(room: String, r: NetRelay = null) -> bool:
	if mode != "" or farm == null:
		return false
	r = r if r != null else Backend.realtime()
	if r == null:
		notice.emit("Cần kết nối mạng để sang thăm.")
		return false
	_use(r)
	relay.join(room)
	if not await _settled:
		_drop_relay()
		notice.emit("Không vào được: mã sai hoặc chủ nhà đã đóng cửa.")
		return false
	mode = "joining"
	_welcome = {}
	relay.send(OP_HELLO, {"name": _my_name(), "look": GameState.look, "uid": Backend.user_id})
	get_tree().create_timer(JOIN_TIMEOUT).timeout.connect(func() -> void:
		if mode == "joining": _settled.emit(false))
	if not await _settled:
		var why := str(_welcome.get("why", "Chủ nhà không trả lời."))
		_end()
		notice.emit("Không vào được: " + why)
		return false
	_arrive()
	return true


## Back to the guest's own world, later by the time spent away, in front of their door.
func go_home(why := "Đã về nhà.") -> void:
	if mode != "guest":
		return
	var away := maxi(0, _clock() - _arrived)
	relay.send(OP_BYE, {})
	var me: Dictionary = SaveGame.split(SaveGame.capture(farm)).player
	_applying = true
	SaveGame.apply(farm, SaveGame.join({"player": me, "world": _home_world}))
	_applying = false
	_end()
	farm.leave_house()
	GameTime.total_minutes = mini(_home_minutes + away, GameTime.DAY_END_HOUR * 60)
	GameTime.advance(0) # past the end of the day: the player passes out at home
	notice.emit(why)


func emote(kind: String) -> void:
	if relay != null and mode in ["host", "guest"]:
		relay.send(OP_EMOTE, {"k": kind})
		notice.emit(RemotePlayer.EMOTES.get(kind, ""))


# --- network -------------------------------------------------------------

func _use(r: NetRelay) -> void:
	relay = r
	if r.get_parent() == null:
		add_child(r)
	r.opened.connect(func(_id: String, _self: String, _peers: Array) -> void: _settled.emit(true))
	r.received.connect(_on_received)
	r.peer_left.connect(_on_peer_left)
	r.closed.connect(_on_closed)


func _on_received(op: int, d: Dictionary, sender: String) -> void:
	if mode == "host":
		_host_packet(op, d, sender)
	elif mode in ["guest", "joining"]:
		_guest_packet(op, d, sender)


func _host_packet(op: int, d: Dictionary, sender: String) -> void:
	if op == OP_HELLO:
		_greet(sender, d)
		return
	if not guests.has(sender):
		return
	match op:
		OP_POS:
			_moved(sender, d)
		OP_CMD:
			if _spamming(sender):
				return
			var cmd := _cmd_from(d)
			var cell: Vector2i = cmd.cell
			if not (PERM_OPS[perm].has(cmd.op) and WorldCommand.apply(farm, cmd, true)):
				relay.send(OP_CELL, {"c": _vec(cell), "s": farm.cell_state(cell)}, [sender])
			elif cmd.op in ["water", "plant"] and farm.plots.has(cell) and farm.plots[cell].crop != "":
				farm.plots[cell].helper = {"id": guests[sender].uid, "name": guests[sender].name} # Farm.harvest thanks them
		OP_RES:
			if PERM_OPS[perm].has("resource") and _same_floor(d):
				farm.resources.remove_at(_cell(d.c))
				relay.send(OP_RES, d, _others(sender))
		OP_OBJ:
			var cell := _cell(d.c)
			if PERM_OPS[perm].has("place"):
				_applying = true
				farm.placeables.apply_cell_state(cell, _object_from(d.s))
				_applying = false
				relay.send(OP_OBJ, d, _others(sender))
			else:
				relay.send(OP_OBJ, {"c": d.c, "s": farm.placeables.cell_state(cell)}, [sender])
		OP_EMOTE:
			_emote(sender, d)
		OP_BYE:
			notice.emit("%s đã về." % guests[sender].name)
			_forget(sender)


func _guest_packet(op: int, d: Dictionary, sender: String) -> void:
	match op:
		OP_WELCOME:
			_host_peer = sender
			_welcome = d
			_parts.resize(int(d.n))
			_parts.fill(null)
		OP_WORLD:
			if _welcome.is_empty():
				return
			_parts[int(d.i)] = str(d.s)
			if not _parts.has(null):
				_settled.emit(true)
		OP_KICK:
			if mode == "joining":
				_welcome = {"why": str(d.get("why", ""))}
				_settled.emit(false)
			else:
				go_home(str(d.get("why", "Đã về nhà.")))
		OP_PEER:
			_spawn(str(d.id), str(d.name), d.look)
		OP_POS:
			_moved(sender, d)
		OP_EMOTE:
			_emote(sender, d)
	if mode != "guest":
		return
	match op:
		OP_CELL:
			_applying = true
			farm.apply_cell_state(_cell(d.c), d.s)
			_applying = false
		OP_RES:
			if _same_floor(d):
				farm.resources.remove_at(_cell(d.c))
		OP_OBJ:
			_applying = true
			farm.placeables.apply_cell_state(_cell(d.c), _object_from(d.s))
			_applying = false
		OP_TIME:
			if int(d.day) == GameTime.day:
				GameTime.total_minutes = int(d.min)
				GameTime.advance(0)
		OP_PERM:
			perm = str(d.perm)
			changed.emit()
			notice.emit("Chủ nhà đổi quyền: %s." % PERM_NAMES[perm])
		OP_SLEEP:
			_leave_in = SLEEP_GRACE
			notice.emit("%s đi ngủ rồi: một phút nữa bạn sẽ về nhà." % host_name)


func _on_peer_left(id: String) -> void:
	if mode == "guest" and id == _host_peer:
		go_home("Mất liên lạc với chủ nhà: bạn đã về nhà an toàn.")
		return
	if mode == "host" and guests.has(id):
		notice.emit("%s đã về." % guests[id].name)
	_forget(id)


func _on_closed() -> void:
	match mode:
		"guest":
			go_home("Mất kết nối: bạn đã về nhà an toàn.")
		"host":
			_end()
			notice.emit("Mất kết nối: đã đóng cửa đón khách.")
		"joining":
			_settled.emit(false)
		_:
			_settled.emit(false)


## A visitor knocks: welcome them with the world, tell everyone they are here.
func _greet(peer: String, d: Dictionary) -> void:
	if locked:
		relay.send(OP_KICK, {"why": "Chủ nhà đang khóa cửa."}, [peer])
		return
	var who := str(d.get("name", "Khách")).left(24)
	var look: Dictionary = d.get("look", {}) if d.get("look") is Dictionary else {}
	var peers: Array = [{"id": relay.self_id, "name": _my_name(), "look": GameState.look}]
	for id: String in guests:
		peers.append({"id": id, "name": guests[id].name, "look": guests[id].look})
		relay.send(OP_PEER, {"id": peer, "name": who, "look": look}, [id])
	guests[peer] = {"name": who, "look": look, "uid": str(d.get("uid", ""))}
	_spawn(peer, who, look)
	var world := _world_text()
	var parts := ceili(world.length() / float(CHUNK))
	relay.send(OP_WELCOME, {"name": _my_name(), "perm": perm, "day": GameTime.day,
		"min": GameTime.total_minutes, "n": parts}, [peer])
	for i in parts:
		relay.send(OP_WORLD, {"i": i, "s": world.substr(i * CHUNK, CHUNK)}, [peer])
	for p: Dictionary in peers:
		relay.send(OP_PEER, p, [peer])
	notice.emit("%s sang chơi!" % who)
	changed.emit()


## The host's world as text: what the guest's machine needs to show it (never the host's own
## things: bag, skills, the ground items only the host can pick up).
func _world_text() -> String:
	var world: Dictionary = SaveGame.split(SaveGame.capture(farm)).world
	world.ground = []
	var raw := var_to_str(world).to_utf8_buffer()
	return "%d:%s" % [raw.size(), Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_GZIP))]


func _world_from(text: String) -> Variant:
	var at := text.find(":")
	var raw := Marshalls.base64_to_raw(text.substr(at + 1)).decompress(int(text.left(at)), FileAccess.COMPRESSION_GZIP)
	return str_to_var(raw.get_string_from_utf8())


func _arrive() -> void:
	var world: Variant = _world_from("".join(_parts))
	if not world is Dictionary:
		_end()
		notice.emit("Không đọc được thế giới của chủ nhà.")
		return
	var own := SaveGame.split(SaveGame.capture(farm))
	_home_world = own.world
	_home_minutes = GameTime.total_minutes
	_applying = true
	SaveGame.apply(farm, SaveGame.join({"player": own.player, "world": world}))
	_applying = false
	GameTime.total_minutes = int(_welcome.min)
	GameTime.advance(0)
	_arrived = _clock()
	host_name = str(_welcome.name)
	perm = str(_welcome.perm)
	mode = "guest"
	_leave_in = -1.0
	farm.leave_house()
	changed.emit()
	notice.emit("Đã tới Làng Vĩnh Hy của %s." % host_name)


# --- what happens on this machine ------------------------------------------

func _on_local_command(cmd: Dictionary) -> void:
	if _applying:
		return
	if mode == "host":
		relay.send(OP_CELL, {"c": _vec(cmd.cell), "s": farm.cell_state(cmd.cell)})
	elif mode == "guest":
		var d := cmd.duplicate()
		d.cell = _vec(cmd.cell)
		relay.send(OP_CMD, d, [_host_peer])


func _on_local_broken(_kind: String, cell: Vector2i) -> void:
	if _applying or not mode in ["host", "guest"]:
		return
	var d := {"c": _vec(cell), "l": _floor_of(cell)}
	relay.send(OP_RES, d, [_host_peer] if mode == "guest" else [])


func _on_local_object(cell: Vector2i) -> void:
	if _applying or not mode in ["host", "guest"]:
		return
	relay.send(OP_OBJ, {"c": _vec(cell), "s": farm.placeables.cell_state(cell)}, [_host_peer] if mode == "guest" else [])


func _process(delta: float) -> void:
	if not mode in ["host", "guest"] or farm == null or not is_instance_valid(farm.player):
		return
	_pos_accum += delta
	var rate := POS_RATE if avatars.size() < CROWD else POS_RATE / 2.0
	if _pos_accum >= 1.0 / rate:
		_pos_accum = 0.0
		var p := farm.player
		relay.send(OP_POS, {"z": farm.zone, "p": [p.global_position.x, p.global_position.y],
			"f": _vec(p.facing), "m": p.velocity.length() > 1.0})
	for a: RemotePlayer in avatars.values():
		a.visible = a.zone == farm.zone
	if mode == "host":
		_time_accum += delta
		if _time_accum >= TIME_EVERY:
			_time_accum = 0.0
			relay.send(OP_TIME, {"day": GameTime.day, "min": GameTime.total_minutes})
	elif _leave_in >= 0.0:
		_leave_in -= delta
		if _leave_in < 0.0:
			go_home("%s đã ngủ: bạn về nhà." % host_name)


# --- helpers -------------------------------------------------------------

func _spawn(id: String, who: String, look: Variant) -> void:
	if avatars.has(id) or id == (relay.self_id if relay != null else ""):
		return
	var a := RemotePlayer.new()
	a.setup(id, who, look if look is Dictionary else {})
	a.visible = false
	farm.entities.add_child(a)
	avatars[id] = a


func _moved(id: String, d: Dictionary) -> void:
	if avatars.has(id) and d.get("p") is Array and d.get("f") is Array:
		avatars[id].update(Vector2(float(d.p[0]), float(d.p[1])), _cell(d.f), bool(d.get("m", false)), str(d.get("z", "")))


func _emote(id: String, d: Dictionary) -> void:
	if avatars.has(id):
		avatars[id].emote(str(d.get("k", "")))


func _forget(peer: String) -> void:
	guests.erase(peer)
	if avatars.has(peer):
		avatars[peer].queue_free()
		avatars.erase(peer)
	changed.emit()


func _end() -> void:
	for a: RemotePlayer in avatars.values():
		a.queue_free()
	avatars.clear()
	guests.clear()
	mode = ""
	code = ""
	host_name = ""
	_host_peer = ""
	_leave_in = -1.0
	_drop_relay()
	changed.emit()


func _drop_relay() -> void:
	if relay != null:
		relay.leave()
		relay.queue_free()
	relay = null


func _others(peer: String) -> Array:
	return guests.keys().filter(func(id: String) -> bool: return id != peer)


func _spamming(peer: String) -> bool:
	var now := Time.get_ticks_msec() / 1000
	var s: Array = _spam.get(peer, [now, 0])
	if s[0] != now:
		s = [now, 0]
	s[1] += 1
	_spam[peer] = s
	return s[1] > CMD_PER_SECOND


func _same_floor(d: Dictionary) -> bool:
	return int(d.get("l", 0)) == _floor_of(_cell(d.c))


func _floor_of(cell: Vector2i) -> int:
	return farm.resources.mine_level if farm.resources.cave_cells.has(cell) else 0


func _clock() -> int:
	return GameTime.day * 1440 + GameTime.total_minutes


func _my_name() -> String:
	if GameState.player_name != "":
		return GameState.player_name
	if Backend.display_name != "":
		return Backend.display_name
	return Backend.username if Backend.username != "" else "Bạn nhà nông"


## A placed-object cell from the wire: JSON made every number a float, slots are ints again.
static func _object_from(s: Variant) -> Array:
	if not s is Array or s.size() < 2 or not s[1] is Array:
		return []
	var items: Array = s[1].map(func(it: Variant) -> Variant:
		return {"id": str(it.id), "count": int(it.count), "q": int(it.get("q", 0))} if it is Dictionary else null)
	return [str(s[0]), items]


static func _cmd_from(d: Dictionary) -> Dictionary:
	var cmd := d.duplicate()
	cmd.op = str(d.get("op", ""))
	cmd.cell = _cell(d.get("cell", [0, 0]))
	return cmd


static func _vec(v: Vector2i) -> Array:
	return [v.x, v.y]


static func _cell(a: Variant) -> Vector2i:
	return Vector2i(int(a[0]), int(a[1])) if a is Array and a.size() >= 2 else Vector2i.ZERO
