class_name CoopNet
extends Node
## Jobs done together when players meet out of their farms (CoopDB), over Plaza's room:
##
## Kéo lưới rùng at Bãi Nam. The first to come to the net spreads it and leads; others there
## press X at the net to join the crew (up to 4). With 2 or more the leader calls the pull:
## everyone plays one round of the stroke lane (HUD.pull_seine) and sends the leader their
## strokes; the leader adds them up (waiting at most SEINE_WAIT) and tells the crew, and each
## one takes their fish and pay at home. Once a day each (by their own day).
##
## Việc làng hôm nay at the đình (CoopDB.task): gives go to the server (cl_give) only while
## another player stands in the village too; the pay (cl_claim) once the goal is in from two or
## more givers.

signal crew_changed

const OP_OPEN := 20 # leader -> all: {crew: [peer ids]}: the net is spread (and who pulls)
const OP_JOIN := 21 # -> leader: I pull too
const OP_START := 22 # leader -> crew: {crew}: pull now
const OP_HITS := 23 # crew -> leader: {hits}
const OP_RESULT := 24 # leader -> crew: {total, n}
const OP_CANCEL := 25 # leader -> all: the net is taken in

var plaza: Node # the Plaza autoload (parent)
## Plays the pull and returns the strokes hit (HUD.pull_seine); tests put a stub here.
var puller: Callable
var rng := RandomNumberGenerator.new()

var leader := "" ## the peer leading the net now ("" none; plaza.self_id() when it is us)
var crew: Array = [] ## peer ids pulling (the leader first)
var pulling := false
var _hits: Dictionary = {} # leader: peer -> strokes
var _wait := -1.0


func _ready() -> void:
	plaza = get_parent()
	plaza.job_packet.connect(_on_packet)
	plaza.changed.connect(_check_crew)
	rng.randomize()


# --- kéo lưới rùng -------------------------------------------------------

func pulled_today() -> bool:
	return int(Progress.story.get("seine_day", -1)) == GameTime.day


## X at the net: spread it, join, call the pull, or say why not.
func use_net() -> String:
	if pulled_today():
		return "Hôm nay bạn kéo lưới rồi. Mai lại ra nhé!"
	if not plaza.is_on():
		return "Kéo lưới rùng cần từ 2 tới 4 người: cần kết nối mạng để rủ bạn cùng kéo."
	if pulling:
		return ""
	var me: String = plaza.self_id()
	if leader == "":
		leader = me
		crew = [me]
		plaza.send_job(OP_OPEN, {"crew": crew})
		crew_changed.emit()
		return "Đã trải lưới. Chờ thêm người (2–4): ai ở Bãi Nam lại gần lưới bấm X để kéo cùng."
	if leader == me:
		if crew.size() < CoopDB.SEINE_CREW.x:
			return "Chưa đủ người kéo (cần ít nhất %d). Rủ bạn ra Bãi Nam nhé." % CoopDB.SEINE_CREW.x
		_start_pull()
		return ""
	if crew.has(me):
		return "Đã vào đội kéo. Chờ %s hô kéo." % _name(leader)
	if crew.size() >= CoopDB.SEINE_CREW.y:
		return "Đội kéo đã đủ %d người." % CoopDB.SEINE_CREW.y
	plaza.send_job(OP_JOIN, {}, [leader])
	return "Bạn xin vào đội kéo lưới của %s." % _name(leader)


## The prompt at the net.
func net_prompt() -> String:
	if leader == "":
		return "Lưới rùng (kéo cùng 2–4 người)"
	return "Lưới rùng · đội kéo %d/%d" % [crew.size(), CoopDB.SEINE_CREW.y]


func _start_pull() -> void:
	pulling = true
	_hits.clear()
	_wait = CoopDB.SEINE_WAIT
	plaza.send_job(OP_START, {"crew": crew}, crew.filter(func(id: String) -> bool: return id != plaza.self_id()))
	_pull()


func _pull() -> void:
	pulling = true
	var hits: int = await puller.call() if puller.is_valid() else 0
	if leader == plaza.self_id():
		_hits[plaza.self_id()] = hits
		_maybe_finish()
	elif leader != "":
		plaza.send_job(OP_HITS, {"hits": hits}, [leader])


func _maybe_finish() -> void:
	if not crew.all(func(id: String) -> bool: return _hits.has(id)) and _wait > 0.0:
		return
	var total := 0
	for id: String in _hits:
		total += clampi(int(_hits[id]), 0, BaTrao.BEATS)
	var d := {"total": total, "n": crew.size()}
	plaza.send_job(OP_RESULT, d, crew.filter(func(id: String) -> bool: return id != plaza.self_id()))
	_take(d)


## The catch is in: this player's share of fish and the pay, once today.
func _take(d: Dictionary) -> void:
	_reset()
	if pulled_today():
		return
	Progress.story["seine_day"] = GameTime.day
	var n := CoopDB.seine_share(int(d.get("total", 0)), int(d.get("n", 1)))
	var got: Dictionary = {}
	for i in n:
		var f := ItemDB.roll_fish(rng, 0.0, "surf", GameTime.season(), GameTime.weather, GameTime.get_day_hour(),
			CoopDB.SEINE_MAX_DIFFICULTY)
		got[f.id] = got.get(f.id, 0) + 1
		if plaza.farm != null:
			plaza.farm.drops.give(f.id, 1, plaza.farm.player.global_position)
		else:
			GameState.add_item(f.id, 1)
	GameState.gold += CoopDB.SEINE_GOLD
	Progress.add_stat("seine_pulls")
	var names: Array = got.keys().map(func(id: String) -> String: return "%d %s" % [got[id], ItemDB.get_item_name(id)])
	plaza.notice.emit("Kéo lưới xong! Phần của bạn: %s, và %dG công kéo." % [", ".join(names), CoopDB.SEINE_GOLD])


func _reset() -> void:
	leader = ""
	crew = []
	pulling = false
	_hits.clear()
	_wait = -1.0
	crew_changed.emit()


func _process(delta: float) -> void:
	if _wait > 0.0 and leader == plaza.self_id():
		_wait -= delta
		if _wait <= 0.0:
			_maybe_finish()


## Someone left or walked off Bãi Nam: out of the crew (the leader gone: the net is taken in).
func _check_crew() -> void:
	if leader == "":
		return
	if not plaza.is_on():
		_reset()
		return
	var me: String = plaza.self_id()
	if leader != me and not plaza.people.has(leader):
		_reset()
		return
	if leader == me and not pulling:
		var kept := crew.filter(func(id: String) -> bool:
			return id == me or (plaza.people.has(id) and plaza.people[id].zone == CoopDB.SEINE_ZONE))
		if kept.size() != crew.size():
			crew = kept
			plaza.send_job(OP_OPEN, {"crew": crew})
			crew_changed.emit()


## Walking away from Bãi Nam takes the net in (leader) or leaves the crew.
func left_beach() -> void:
	if leader == "" or pulling:
		return
	if leader == plaza.self_id():
		plaza.send_job(OP_CANCEL, {})
	_reset()


func _on_packet(op: int, d: Dictionary, sender: String) -> void:
	var me: String = plaza.self_id()
	match op:
		OP_OPEN:
			if leader == "" or leader == sender:
				leader = sender
				crew = d.get("crew", []).map(func(id: Variant) -> String: return str(id))
				crew_changed.emit()
				if not crew.has(me) and plaza.my_zone() == CoopDB.SEINE_ZONE and crew.size() == 1:
					plaza.notice.emit("%s đang trải lưới rùng ở Bãi Nam: lại gần lưới bấm X để kéo cùng." % _name(sender))
		OP_JOIN:
			if leader == me and not pulling and not crew.has(sender) and crew.size() < CoopDB.SEINE_CREW.y \
					and plaza.people.get(sender, {}).get("zone", "") == CoopDB.SEINE_ZONE:
				crew.append(sender)
				plaza.send_job(OP_OPEN, {"crew": crew})
				plaza.notice.emit("%s vào đội kéo (%d/%d). Đủ người thì bấm X ở lưới để hô kéo." % [_name(sender),
					crew.size(), CoopDB.SEINE_CREW.y])
				crew_changed.emit()
		OP_START:
			if sender == leader and d.get("crew", []).has(me) and not pulling:
				crew = d.crew.map(func(id: Variant) -> String: return str(id))
				_pull()
		OP_HITS:
			if leader == me and pulling and crew.has(sender):
				_hits[sender] = int(d.get("hits", 0))
				_maybe_finish()
		OP_RESULT:
			if sender == leader:
				_take(d)
		OP_CANCEL:
			if sender == leader:
				_reset()


func _name(peer: String) -> String:
	return str(plaza.people.get(peer, {}).get("name", "Bạn"))


# --- việc làng hôm nay ---------------------------------------------------

## The đình board: {"day", "task", "total", "givers": {uid: name}, "mine", "claimed"} or {"error"}.
func board() -> Dictionary:
	if not Backend.online:
		return {"error": "offline"}
	var res := await Backend.server("cl_board", {})
	if res.has("error"):
		return res
	var day := int(res.get("day", 0))
	# an empty Lua table comes back as a JSON array
	var givers: Dictionary = res.names if res.get("names") is Dictionary else {}
	var by: Dictionary = res.by if res.get("by") is Dictionary else {}
	return {"day": day, "task": CoopDB.task(day), "total": int(res.get("total", 0)), "givers": givers,
		"mine": int(by.get(Backend.user_id, 0)), "claimed": bool(res.get("claimed", false))}


## Others in the village with this player now (the board takes gifts only then).
func others_here() -> int:
	return plaza.here().size() if plaza.my_zone() == CoopDB.BOARD_ZONE else 0


## Gives what the bag has toward today's job. Returns what to tell the player.
func give(b: Dictionary) -> String:
	if others_here() + 1 < CoopDB.BOARD_MIN:
		return "Việc làng phải làm chung: cần ít nhất một người chơi khác đang ở làng cùng bạn."
	var task: Dictionary = b.task
	var have := 0
	for s in GameState.slots:
		if s != null and NetworkDB.accepts(task, s.id):
			have += s.count
	var n := mini(mini(have, int(task.goal) - int(b.total)), CoopDB.BOARD_PER_CALL)
	if n <= 0:
		return "Túi không có %s để góp." % NetworkDB.what(task) if have == 0 else "Việc hôm nay đã đủ rồi."
	var res := await Backend.server("cl_give", {"amount": n, "goal": int(task.goal)})
	if res.has("error"):
		return "Chưa góp được: %s" % res.error
	var left := n
	for i in GameState.slots.size():
		var s = GameState.slots[i]
		if left > 0 and s != null and NetworkDB.accepts(task, s.id):
			var take := mini(left, s.count)
			GameState.remove_item(s.id, take, int(s.get("q", 0)))
			left -= take
	return "Đã góp %d %s cho \"%s\" (%d/%d)." % [n, NetworkDB.what(task), task.name, int(res.get("total", 0)), int(task.goal)]


## Whether this player can take today's pay now.
static func can_claim(b: Dictionary) -> bool:
	return not b.has("error") and b.total >= int(b.task.goal) and b.givers.size() >= CoopDB.BOARD_MIN \
		and b.mine > 0 and not b.claimed


func claim(b: Dictionary) -> String:
	if not can_claim(b):
		return "Chưa nhận được: việc chưa xong, chưa đủ hai người góp, hoặc bạn đã nhận rồi."
	var res := await Backend.server("cl_claim", {})
	if res.has("error"):
		return "Chưa nhận được: %s" % res.error
	GameState.gold += int(b.task.gold)
	Progress.add_stat("village_jobs")
	return "Việc \"%s\" đã xong nhờ %s. Bạn nhận %dG." % [b.task.name, ", ".join(b.givers.values()), int(b.task.gold)]
