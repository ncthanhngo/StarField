extends SceneTree
## Headless test of visiting each other's farms (Visit + LocalRelay, no server): the real
## host with a scripted guest (welcome, the guest's soil commands under each permission,
## broken resources, placed things, lock, sleep, leaving), then the real guest with a
## scripted host (arriving in the host's world, commands going to the host, the clock,
## coming home later by the time away with the own world back, every way home).
## Run: $GODOT --headless --path . --script res://tests/visit_test.gd  (exit code = failures)
## Untyped on purpose: --script compiles before autoloads exist.

const HELLO := 1
const WELCOME := 2
const WORLD := 3
const POS := 4
const CMD := 5
const CELL := 6
const RES := 7
const OBJ := 8
const TIME := 9
const SLEEP := 10
const PERM := 11
const KICK := 13
const PEER := 15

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


func _run() -> void:
	root.get_node("Backend").enabled = false
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	root.add_child(main)
	await frames(3)
	var farm = main.get_node("Farm")
	var gs = root.get_node("GameState")
	gs.slots.resize(36)
	await _host_side(farm, gs)
	await _guest_side(farm, gs)
	print("RESULT: ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(fails)


## A scripted peer: a LocalRelay in the tree that keeps what it receives.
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


## A cell that came over the wire (JSON numbers are floats).
func _v(a: Variant) -> Vector2i:
	return Vector2i(int(a[0]), int(a[1]))


func _free_cells(farm, n: int) -> Array:
	var out: Array = []
	for c in farm.map.tillable:
		if farm.can_till(c) and farm.placeables.can_place(c):
			out.append(c)
			if out.size() == n:
				break
	return out


func _host_side(farm, gs) -> void:
	var visit = root.get_node("Visit")
	var WC = load("res://scripts/world_command.gd")
	var LR = load("res://scripts/net/local_relay.gd")
	var DB = load("res://scripts/data/item_db.gd")
	farm.leave_house()
	await frames(2)

	print("[host: opening the door]")
	var code: String = await visit.open_door(LR.new())
	check(code != "" and visit.is_host() and visit.banner().contains(code), "the door opens with a code")
	var g := Peer.new(root)
	g.relay.join(code)
	await frames(3)
	g.relay.send(HELLO, {"name": "Tư", "look": gs.look, "uid": "u-tu"})
	await frames(4)
	check(visit.guests.size() == 1 and visit.avatars.size() == 1, "a visitor knocks: a guest and their figure")
	var w: Dictionary = g.last(WELCOME)
	var parts := g.got(WORLD)
	check(not w.is_empty() and parts.size() == int(w.n) and int(w.n) > 0, "welcome, then the world in %d parts" % parts.size())
	parts.sort_custom(func(a: Array, b: Array) -> bool: return a[1].i < b[1].i)
	var world = visit._world_from("".join(parts.map(func(m: Array) -> String: return m[1].s)))
	check(world is Dictionary and world.has("plots") and not world.has("player") and world.ground.is_empty(),
		"the world sent holds the farm, never the host's own things or ground items")
	check(parts.all(func(m: Array) -> bool: return m[1].s.length() <= visit.CHUNK), "every part fits a relay message")
	check(g.got(PEER).any(func(m: Array) -> bool: return m[1].id == visit.relay.self_id), "the guest learns the host's look and name")

	print("[host: the guest helps]")
	var cells := _free_cells(farm, 6)
	var c: Vector2i = cells[0]
	WC.apply(farm, {"op": "till", "cell": c})
	await frames(3)
	check(g.got(CELL).any(func(m: Array) -> bool: return _v(m[1].c) == c and not m[1].s[0].is_empty()),
		"the host tills: the guest is told what the cell now is")
	g.relay.send(CMD, {"op": "water", "cell": [c.x, c.y]})
	await frames(3)
	check(farm.plots[c].watered and g.last(CELL).s[0][2] == true, "the guest waters (Giúp việc): the host's plot is watered, everyone told")
	var c2: Vector2i = cells[1]
	g.relay.send(CMD, {"op": "till", "cell": [c2.x, c2.y]})
	await frames(3)
	check(not farm.plots.has(c2) and _v(g.last(CELL).c) == c2 and g.last(CELL).s[0].is_empty(),
		"tilling is not allowed at Giúp việc: refused, the guest's cell set back")
	var c3: Vector2i = cells[2]
	farm.spawn_weed(c3)
	var fiber: int = gs.count_of("fiber")
	g.relay.send(CMD, {"op": "cut_weed", "cell": [c3.x, c3.y]})
	await frames(3)
	check(not farm.weeds.has(c3) and gs.count_of("fiber") == fiber, "the guest cuts a weed: gone, its fiber is the guest's, not the host's")
	var rc: Vector2i = Vector2i.ZERO
	for cell in farm.resources.nodes:
		if not farm.resources.cave_cells.has(cell):
			rc = cell
			break
	g.relay.send(RES, {"c": [rc.x, rc.y], "l": 0})
	await frames(3)
	check(farm.resources.at(rc) == null, "a rock or tree the guest broke is gone from the host's world")

	var sc: Vector2i = cells[4]
	farm.till(sc)
	var help_crop := ""
	for id in DB.CROPS:
		if DB.in_season(id, root.get_node("GameTime").season()):
			help_crop = id
			break
	g.relay.send(CMD, {"op": "plant", "cell": [sc.x, sc.y], "crop": help_crop})
	await frames(3)
	check(farm.plots[sc].crop == help_crop and farm.plots[sc].helper.get("id", "") == "u-tu",
		"the guest sows their own seed (Giúp việc): the plot remembers who helped")
	farm.plots[sc].helper = {}
	g.relay.send(CMD, {"op": "water", "cell": [sc.x, sc.y]})
	await frames(3)
	check(farm.plots[sc].watered and farm.plots[sc].helper.get("name", "") == "Tư", "watering a crop counts as help too")
	farm.clear_plot(sc)

	print("[host: as at home]")
	visit.set_perm("own")
	await frames(3)
	check(g.last(PERM).get("perm", "") == "own", "the guest is told the new permission")
	var crop := ""
	for id in DB.CROPS:
		if DB.in_season(id, root.get_node("GameTime").season()) and DB.CROPS[id].regrow == 0:
			crop = id
			break
	g.relay.send(CMD, {"op": "plant", "cell": [c.x, c.y], "crop": crop})
	await frames(3)
	check(farm.plots[c].crop == crop, "the guest sows (Như nhà mình)")
	farm.plots[c].growth = DB.CROPS[crop].days
	var produce: String = DB.CROPS[crop].produce
	var had: int = gs.count_of(produce)
	g.relay.send(CMD, {"op": "harvest", "cell": [c.x, c.y]})
	await frames(3)
	check(farm.plots[c].crop == "" and gs.count_of(produce) == had, "the guest harvests: the crop leaves the host's plot, nothing lands in the host's bag")
	var oc: Vector2i = cells[3]
	var chest: Array = []
	chest.resize(load("res://scripts/data/craft_db.gd").CHEST_SIZE)
	g.relay.send(OBJ, {"c": [oc.x, oc.y], "s": ["chest", chest]})
	await frames(3)
	check(farm.placeables.at(oc) == "chest", "the guest sets a chest down on the host's farm")
	chest[0] = {"id": "wood", "count": 5, "q": 0}
	g.relay.send(OBJ, {"c": [oc.x, oc.y], "s": ["chest", chest]})
	await frames(3)
	var slot = farm.placeables.objects[oc].items[0]
	check(slot != null and slot.id == "wood" and typeof(slot.count) == TYPE_INT and slot.count == 5,
		"and puts 5 wood in it: whole numbers again after the wire")
	chest[0] = null
	g.relay.send(OBJ, {"c": [oc.x, oc.y], "s": ["chest", chest]})
	await frames(3)
	visit.set_perm("view")
	var oc2: Vector2i = cells[4]
	g.relay.send(OBJ, {"c": [oc2.x, oc2.y], "s": ["chest", chest]})
	g.relay.send(CMD, {"op": "water", "cell": [c.x, c.y]})
	await frames(3)
	check(farm.placeables.at(oc2) == "" and _v(g.last(OBJ).c) == oc2 and g.last(OBJ).s.is_empty(),
		"Chỉ xem: placing is refused and set back")
	check(not farm.plots[c].watered or farm.plots[c].crop == "", "Chỉ xem: watering is refused")
	farm.placeables.pick_up(oc)
	await frames(2)
	check(_v(g.last(OBJ).c) == oc and g.last(OBJ).s.is_empty(), "the host takes the chest back up: the guest sees it go")

	print("[host: moving, locking, sleeping, leaving]")
	var id: String = visit.guests.keys()[0]
	g.relay.send(POS, {"z": "farm", "p": [120.0, 200.0], "f": [1, 0], "m": true})
	await frames(3)
	check(visit.avatars[id].target == Vector2(120, 200) and visit.avatars[id].facing == Vector2i.RIGHT, "the guest's figure walks where they are")
	check(not g.got(POS).is_empty(), "the host's own position reaches the guest")
	visit.set_locked(true)
	var g2 := Peer.new(root)
	g2.relay.join(code)
	await frames(3)
	g2.relay.send(HELLO, {"name": "Năm", "look": {}})
	await frames(3)
	check(not g2.got(KICK).is_empty() and visit.guests.size() == 1, "door locked: a new visitor is turned away")
	g2.relay.leave()
	visit.host_sleeping()
	await frames(3)
	check(not g.got(SLEEP).is_empty(), "the host goes to bed: the guest is told")
	g.relay.leave()
	await frames(3)
	check(visit.guests.is_empty() and visit.avatars.is_empty(), "the guest leaves: their figure goes")
	visit.close_door()
	check(visit.mode == "" and visit.relay == null, "the door closes")
	visit.set_locked(false)
	visit.set_perm("help")
	for cell in cells:
		if farm.plots.has(cell):
			farm.clear_plot(cell)
	g.relay.queue_free()
	g2.relay.queue_free()


## The scripted host answers a HELLO with `world` (a world part of a save) like Visit does.
func _serve(h: Peer, world: Dictionary, day: int, minutes: int, perm: String) -> void:
	h.relay.received.connect(func(op: int, _d: Dictionary, sender: String) -> void:
		if op != HELLO:
			return
		var raw := var_to_str(world).to_utf8_buffer()
		var text := "%d:%s" % [raw.size(), Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_GZIP))]
		var n := ceili(text.length() / 2800.0)
		h.relay.send(WELCOME, {"name": "Út", "perm": perm, "day": day, "min": minutes, "n": n}, [sender])
		for i in n:
			h.relay.send(WORLD, {"i": i, "s": text.substr(i * 2800, 2800)}, [sender])
		h.relay.send(PEER, {"id": h.relay.self_id, "name": "Út", "look": {}}, [sender]))


func _guest_side(farm, gs) -> void:
	var visit = root.get_node("Visit")
	var WC = load("res://scripts/world_command.gd")
	var SG = load("res://scripts/save_game.gd")
	var LR = load("res://scripts/net/local_relay.gd")
	var gt = root.get_node("GameTime")
	var pr = root.get_node("Progress")

	print("[guest: arriving]")
	gt.total_minutes = 9 * 60
	var own_day: int = gt.day
	var own_plots: int = farm.plots.size()
	pr.projects.erase("phi_lao")
	var host_world: Dictionary = SG.split(SG.capture(farm)).world
	var hc: Vector2i = _free_cells(farm, 1)[0]
	host_world.plots = host_world.plots + [[hc, "", 0, false, 0]]
	host_world.day = own_day + 4
	host_world.progress = host_world.progress.duplicate(true)
	host_world.progress.projects = {"phi_lao": 2}
	var h := Peer.new(root)
	h.relay.create()
	await frames(2)
	_serve(h, host_world, own_day + 4, 14 * 60, "help")
	var xp_before: int = pr.xp.get("farming", 0)
	var ok: bool = await visit.visit(h.relay.match_id, LR.new())
	await frames(2)
	check(ok and visit.is_guest() and visit.host_name == "Út" and visit.banner().contains("Làng Vĩnh Hy của Út"), "the guest arrives in Út's village")
	check(gt.day == own_day + 4 and gt.total_minutes == 14 * 60, "on the host's clock")
	check(farm.plots.has(hc) and pr.projects.has("phi_lao"), "in the host's world (their field, their windbreak)")
	check(visit.avatars.size() == 1, "the host stands there too")

	print("[guest: what a guest may do]")
	check(visit.can_use("watering_can") and visit.can_use("turnip_seed") and not visit.can_use("hoe") and not visit.can_use("chest"),
		"Giúp việc: the can yes, the hoe and placing no")
	check(not WC.apply(farm, {"op": "till", "cell": _free_cells(farm, 1)[0]}), "tilling the host's grass is refused")
	check(WC.apply(farm, {"op": "water", "cell": hc}), "watering the host's plot is allowed")
	await frames(3)
	var sent: Dictionary = h.last(CMD)
	check(sent.get("op", "") == "water" and _v(sent.cell) == hc, "the command goes to the host")
	h.relay.send(CELL, {"c": [hc.x, hc.y], "s": [["", 0, false, 3], false]})
	await frames(3)
	check(not farm.plots[hc].watered and farm.plots[hc].idle == 3, "the host's answer sets the cell")
	h.relay.send(PERM, {"perm": "view"})
	await frames(3)
	check(visit.perm == "view" and not visit.can_use("watering_can") and visit.can_use("fishing_rod"), "Chỉ xem: fishing yes, the can no")
	h.relay.send(TIME, {"day": own_day + 4, "min": 17 * 60})
	await frames(3)
	check(gt.total_minutes == 17 * 60, "the clock follows the host's")
	pr.add_xp("farming", 40)

	print("[guest: home again]")
	h.relay.cut()
	await frames(4)
	check(visit.mode == "" and gt.day == own_day and gt.total_minutes == 9 * 60 + 3 * 60,
		"the host is lost: home, three hours later than when they left")
	check(not pr.projects.has("phi_lao") and farm.plots.size() == own_plots and not farm.plots.has(hc), "with their own world back")
	check(pr.xp.get("farming", 0) >= xp_before + 40, "what they learnt there is theirs")
	check(visit.avatars.is_empty() and farm.zone == "farm", "in front of their own door, no one else around")

	print("[guest: other ways home]")
	var h2 := Peer.new(root)
	h2.relay.create()
	await frames(2)
	_serve(h2, host_world, own_day + 4, 8 * 60, "help")
	ok = await visit.visit(h2.relay.match_id, LR.new())
	h2.relay.send(SLEEP, {})
	await frames(3)
	check(ok and visit.is_guest(), "a second visit")
	visit._process(visit.SLEEP_GRACE + 1.0)
	check(visit.mode == "" and gt.day == own_day, "the host sleeps: a minute later the guest is home")
	ok = await visit.visit(h2.relay.match_id, LR.new())
	h2.relay.send(KICK, {"why": "Chủ nhà mời bạn về."}, [h2.inbox[-1][2]])
	await frames(3)
	check(ok and visit.mode == "", "sent home by the host")
	ok = await visit.visit("no-such-room", LR.new())
	check(not ok and visit.mode == "" and gt.day == own_day, "a wrong code: nothing happens")
	var h3 := Peer.new(root)
	h3.relay.create()
	await frames(2)
	h3.relay.received.connect(func(op: int, _d: Dictionary, sender: String) -> void:
		if op == HELLO: h3.relay.send(KICK, {"why": "Chủ nhà đang khóa cửa."}, [sender]))
	ok = await visit.visit(h3.relay.match_id, LR.new())
	check(not ok and visit.mode == "" and farm.plots.size() == own_plots, "a locked door: still at home")
	for p in [h, h2, h3]:
		p.relay.queue_free()
