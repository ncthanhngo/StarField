class_name MineMonsters
extends Node2D
## The creatures roaming the mine floors (MineDB.MONSTERS), stronger the deeper (MineDB.
## monster_stats). How each moves ("ai"):
## - walk: wanders, chases the player when near; keeps to free floor.
## - fly: crosses rocks, swoops in on a wavy line. Ghosts (bóng ma) cross walls too and flicker.
## - hop: leaps toward the player, rests between leaps.
## - charge: stands flashing for CHARGE_WINDUP, then dashes straight; hitting rock stuns it.
## - shoot: keeps its distance and fires slow bolts that can be dodged (3 in a fan for the
##   stone eye); bolts vanish on walls and on the player.
## Touching the player costs health through armour (GameState.hurt_by), then the player is
## safe for a moment. A soft glow keeps them visible in the dark. Weapons, axe and pickaxe
## hit them (hit_cells); at 0 hp their loot goes into the bag at once.
## Bosses (MineBosses) wait on floors 25 / 50 / 75 / 100; boss_changed feeds the HUD bar.

signal boss_changed(boss_name: String, hp: int, max_hp: int) # hp < 0: no boss
signal boss_killed(floor_n: int)

const TEX: Texture2D = preload("res://assets/sprites/monsters.png")
const CHASE_RANGE := 96.0
const TOUCH_RANGE := 10.0
const HURT_COOLDOWN := 1.2 # seconds the player is safe after a touch
const HIT_RANGE := 14.0 # px from the target cell's centre
const KNOCKBACK := 10.0
const BOSS_REACH := 10.0 # extra touch and hit range of a big boss
const SAFE_RADIUS := 56.0 # no creature starts this close to the entry
const HOP_REST := 0.8
const HOP_TIME := 0.35
const HOP_SPEED := 3.5 # times its speed while in the air
const CHARGE_RANGE := 88.0
const CHARGE_WINDUP := 0.6
const CHARGE_SPEED := 130.0
const CHARGE_TIME := 0.9
const CHARGE_REST := 1.5
const STUN_TIME := 1.0
const SHOOT_EVERY := 2.2
const SHOOT_NEAR := 56.0
const SHOOT_FAR := 104.0
const SHOOT_RANGE := 170.0
const BOLT_SPEED := 60.0
const BOLT_LIFE := 4.0
const BOLT_HIT := 8.0
const SPREAD := 0.35 # radians between the stone eye's bolts
const BOLT_COLORS := {"ma_troi_lanh": Color(0.55, 0.8, 1.0), "ma_troi": Color(0.5, 1.0, 0.8),
	"mat_da": Color(1.0, 0.85, 0.4)}

## Live creatures: Array of {"kind", "hp", "max_hp", "damage", "node": Sprite2D, "dir",
## "turn", "glow", "state", "t", "aim", "cool", "phase", "hidden"} (bosses add their own).
var live: Array[Dictionary] = []
## Bolts in flight: {"node": Node2D, "vel": Vector2, "damage": int, "life": float}.
var bolts: Array[Dictionary] = []
## The floor's walkable cells (world cell -> true) and its area (ghosts stay inside it).
var walkable: Dictionary = {}
var area := Rect2()
var floor_n := 1
var bosses: MineBosses
var _farm: Farm
var _hurt := 0.0
var _rng := RandomNumberGenerator.new()
var _time := 0.0


func setup(farm: Farm) -> void:
	_farm = farm
	name = "MineMonsters"
	_rng.seed = 3131
	bosses = MineBosses.new(self, farm)


func farm() -> Farm:
	return _farm


## Clears the floor and puts out its creatures (MineDB.monster_count) on `cells` (world cell
## -> true), away from `entry`; on a boss floor its boss waits at `den`.
func spawn(level: int, cells: Dictionary, entry: Vector2, bounds: Rect2, den := Vector2.INF) -> void:
	clear()
	floor_n = level
	walkable = cells
	area = bounds
	var free: Array = cells.keys().filter(func(c: Vector2i) -> bool:
		return _farm.resources.at(c) == null and _farm.cell_center(c).distance_to(entry) > SAFE_RADIUS)
	free.sort()
	for i in MineDB.monster_count(level):
		if free.is_empty():
			break
		var cell: Vector2i = free.pop_at(_rng.randi() % free.size())
		add(MineDB.pick_monster(_rng, level), _farm.cell_center(cell))
	var boss := MineDB.boss_on(level)
	if boss != "" and den != Vector2.INF:
		var m := add(boss, den)
		GameState.notify("%s canh giữ tầng này! Cẩn thận." % MineDB.MONSTERS[boss].name)
		_boss_bar(m)


func add(kind: String, at: Vector2) -> Dictionary:
	var data: Dictionary = MineDB.MONSTERS[kind]
	var boss := data.has("boss")
	var stats := MineDB.monster_stats(kind, floor_n)
	var s := Sprite2D.new()
	if boss:
		bosses.dress(s, kind)
	else:
		s.texture = TEX
		s.hframes = 8
		s.vframes = 4
		s.frame = data.sprite * 2
		s.offset = Vector2(0, -8)
	s.position = at
	_farm.entities.add_child(s)
	FxTextures.add_shadow(s, 18.0 if boss else 8.0)
	var glow := _farm.day_cycle.add_glow(at + Vector2(0, -6), 30.0 if boss else 18.0, data.glow, 0.4 if boss else 0.7, 0.0)
	var m := {"kind": kind, "hp": stats.hp, "max_hp": stats.hp, "damage": stats.damage, "node": s, "dir": Vector2.ZERO,
		"turn": 0.0, "glow": glow, "state": "", "t": 0.0, "aim": Vector2.ZERO, "cool": _rng.randf() * SHOOT_EVERY,
		"phase": _rng.randf() * TAU, "hidden": false}
	if boss:
		bosses.prepare(m)
	live.append(m)
	return m


func clear() -> void:
	for m in live:
		m.node.queue_free()
		_farm.day_cycle.remove_glow(m.glow)
	live.clear()
	for b in bolts:
		b.node.queue_free()
	bolts.clear()
	bosses.clear_warnings()
	boss_changed.emit("", -1, 0)


func boss() -> Dictionary:
	for m in live:
		if MineDB.MONSTERS[m.kind].has("boss"):
			return m
	return {}


func in_mine() -> bool:
	return _farm.zone == "cave" or _farm.zone == "mine"


## A swing at `cell` for `damage`. Returns true if a creature was there.
func hit(cell: Vector2i, damage: int, knock := KNOCKBACK) -> bool:
	return hit_cells([cell], damage, knock) > 0


## A swing over `cells`: every creature near one of them takes `damage` once. Returns the
## damage dealt in all (for the hỏa xà ring's lifesteal); 0 when nothing was hit.
func hit_cells(cells: Array, damage: int, knock := KNOCKBACK) -> int:
	if not in_mine():
		return 0
	var dealt := 0
	var struck: Array[Dictionary] = []
	for cell: Vector2i in cells:
		var center := _farm.cell_center(cell)
		for m in live:
			if struck.has(m) or m.hidden:
				continue
			var s: Sprite2D = m.node
			if s.position.distance_to(center) <= HIT_RANGE + _reach(m):
				struck.append(m)
	for m in struck:
		var s: Sprite2D = m.node
		var dmg := mini(damage, m.hp)
		m.hp -= damage
		dealt += dmg
		var push := (s.position - _farm.player.global_position).normalized() * knock * (0.3 if _is_boss(m) else 1.0)
		if _can_stand(m, s.position + push):
			s.position += push
			_follow_glow(m)
		_farm.fx.float_text(s.position + Vector2(0, -16), "-%d" % damage, Color("ff8a6a"))
		Sfx.play("punch")
		if m.hp <= 0:
			_kill(m)
		else:
			Fx.bounce(s, 0.2)
			if _is_boss(m):
				_boss_bar(m)
	return dealt


func _kill(m: Dictionary) -> void:
	live.erase(m)
	var s: Sprite2D = m.node
	var from := s.position + Vector2(0, -8)
	var data: Dictionary = MineDB.MONSTERS[m.kind]
	var boss := _is_boss(m)
	if boss:
		bosses.reward(m, from)
	for drop in WorldDB.roll_drops_from(data.drops, _rng):
		Progress.note_found(drop[0], drop[1])
		if GameState.add_item(drop[0], drop[1]) > 0:
			GameState.notify("Túi đồ đã đầy!")
		_farm.fx.fly_item(ItemDB.get_icon(drop[0]), from, _farm.player, "+%d %s" % [drop[1], ItemDB.get_item_name(drop[0])])
	Progress.add_stat("kills_" + m.kind)
	Progress.add_stat("monsters")
	if boss:
		Progress.add_stat("boss")
		Progress.check_achievements()
	Progress.add_xp("mining", 60 * (1 + data.region) if boss else 6 + 3 * MineDB.MONSTERS[m.kind].region)
	_farm.fx.dust(s.position)
	_farm.day_cycle.remove_glow(m.glow)
	s.queue_free()
	if boss:
		bosses.clear_warnings()
		boss_changed.emit("", -1, 0)
		boss_killed.emit(data.boss)


func _physics_process(delta: float) -> void:
	if _farm == null or not in_mine() or GameState.ui_open:
		return
	_time += delta
	_hurt = maxf(_hurt - delta, 0.0)
	_move_bolts(delta)
	var target := _farm.player.global_position
	var flap := (Time.get_ticks_msec() / 200) % 2
	for m in live.duplicate():
		if not live.has(m):
			continue
		var s: Sprite2D = m.node
		var data: Dictionary = MineDB.MONSTERS[m.kind]
		if _is_boss(m):
			bosses.animate(m, flap)
			if bosses.tick(m, delta, target):
				_follow_glow(m)
				continue
		else:
			s.frame = data.sprite * 2 + flap
		match data.ai:
			"hop":
				_hop(m, data, delta, target)
			"charge":
				_charge(m, data, delta, target)
			"shoot":
				_shoot(m, data, delta, target)
			_:
				_wander(m, data, delta, target)
		if data.get("ghost", false):
			s.modulate.a = 0.45 + 0.35 * sin(_time * 3.0 + m.phase)
		_follow_glow(m)
		if _hurt <= 0.0 and not m.hidden and s.position.distance_to(target) < TOUCH_RANGE + _reach(m):
			touch(m)


## walk / fly (and a boss between its attacks): wander, chase when near; flyers swoop.
func _wander(m: Dictionary, data: Dictionary, delta: float, target: Vector2) -> void:
	var s: Sprite2D = m.node
	if s.position.distance_to(target) < CHASE_RANGE * (1.6 if _is_boss(m) else 1.0):
		m.dir = (target - s.position).normalized()
		if data.ai == "fly":
			m.dir = m.dir.rotated(sin(_time * 3.0 + m.phase) * 0.7)
	else:
		m.turn -= delta
		if m.turn <= 0.0:
			m.turn = _rng.randf_range(0.8, 2.0)
			m.dir = Vector2.from_angle(_rng.randf() * TAU) if _rng.randf() < 0.7 else Vector2.ZERO
	step(m, m.dir * data.speed * delta)


func _hop(m: Dictionary, data: Dictionary, delta: float, target: Vector2) -> void:
	var s: Sprite2D = m.node
	m.t -= delta
	if m.state == "hop":
		step(m, m.aim * data.speed * HOP_SPEED * delta)
		s.offset.y = -8.0 - sin(clampf(1.0 - m.t / HOP_TIME, 0.0, 1.0) * PI) * 5.0
		if m.t <= 0.0:
			m.state = ""
			m.t = HOP_REST
			s.offset.y = -8.0
	elif m.t <= 0.0:
		m.state = "hop"
		m.t = HOP_TIME
		var near := s.position.distance_to(target) < CHASE_RANGE * 1.3
		m.aim = (target - s.position).normalized() if near else Vector2.from_angle(_rng.randf() * TAU)
		s.flip_h = m.aim.x < 0.0


func _charge(m: Dictionary, data: Dictionary, delta: float, target: Vector2) -> void:
	var s: Sprite2D = m.node
	m.t -= delta
	m.cool = maxf(m.cool - delta, 0.0)
	match m.state:
		"wind":
			s.modulate = Color(1, 0.5, 0.45) if int(m.t * 12.0) % 2 == 0 else Color.WHITE
			if m.t <= 0.0:
				m.state = "dash"
				m.t = CHARGE_TIME
				s.modulate = Color.WHITE
		"dash":
			if not step(m, m.aim * CHARGE_SPEED * delta) or m.t <= 0.0:
				var hit_wall: bool = m.t > 0.0
				m.state = "stun" if hit_wall else ""
				m.t = STUN_TIME
				m.cool = CHARGE_REST
				if hit_wall:
					s.modulate = Color(0.7, 0.7, 0.8)
					_farm.fx.dust(s.position)
					Sfx.play("mine_hit")
		"stun":
			if m.t <= 0.0:
				m.state = ""
				s.modulate = Color.WHITE
		_:
			if m.cool <= 0.0 and s.position.distance_to(target) < CHARGE_RANGE:
				m.state = "wind"
				m.t = CHARGE_WINDUP
				m.aim = (target - s.position).normalized()
				s.flip_h = m.aim.x < 0.0
			else:
				_wander(m, data, delta, target)


func _shoot(m: Dictionary, data: Dictionary, delta: float, target: Vector2) -> void:
	var s: Sprite2D = m.node
	var to := target - s.position
	var d := to.length()
	if d < SHOOT_NEAR:
		step(m, -to.normalized() * data.speed * delta)
	elif d > SHOOT_FAR and d < SHOOT_RANGE * 1.5:
		step(m, to.normalized() * data.speed * delta)
	else:
		_wander(m, data, delta * 0.3, target)
	s.flip_h = to.x < 0.0
	m.cool -= delta
	if m.cool <= 0.0 and d < SHOOT_RANGE:
		m.cool = SHOOT_EVERY
		var dir := to.normalized()
		var angles := [-SPREAD, 0.0, SPREAD] if data.get("spread", false) else [0.0]
		for a: float in angles:
			fire(s.position + Vector2(0, -8), dir.rotated(a) * BOLT_SPEED, m.damage, BOLT_COLORS.get(m.kind, Color.WHITE))


## A slow bolt from `from` moving at `vel` px/s.
func fire(from: Vector2, vel: Vector2, damage: int, color: Color) -> Dictionary:
	var node := Bolt.new()
	node.color = color
	node.position = from
	_farm.entities.add_child(node)
	var b := {"node": node, "vel": vel, "damage": damage, "life": BOLT_LIFE}
	bolts.append(b)
	return b


## Bolts fly straight; a wall or the player stops them (the player loses health at once).
func _move_bolts(delta: float) -> void:
	var feet := _farm.player.global_position + Vector2(0, -6)
	for b in bolts.duplicate():
		var node: Node2D = b.node
		node.position += b.vel * delta
		b.life -= delta
		var cell := Vector2i(((node.position + Vector2(0, 8)) / 16.0).floor())
		if node.position.distance_to(feet) < BOLT_HIT:
			if _hurt > 0.0: # still recovering: the rest of a volley fizzles
				_drop_bolt(b)
				continue
			_hurt = HURT_COOLDOWN
			var lost := GameState.hurt_by(b.damage)
			GameState.notify("Trúng đạn! (-%d máu)" % lost)
			_flash_player()
			_drop_bolt(b)
		elif b.life <= 0.0 or not walkable.has(cell):
			_drop_bolt(b)


func _drop_bolt(b: Dictionary) -> void:
	bolts.erase(b)
	_farm.fx.sparks(b.node.position)
	b.node.queue_free()


## Moves a creature by `offset` if it can stand there. Returns false when blocked.
func step(m: Dictionary, offset: Vector2) -> bool:
	var s: Sprite2D = m.node
	var next: Vector2 = s.position + offset
	if offset != Vector2.ZERO:
		s.flip_h = offset.x < 0.0
	if not _can_stand(m, next):
		return false
	s.position = next
	return true


## The creature reaches the player: health lost (through armour), a short safe spell.
func touch(m: Dictionary) -> void:
	_hurt = HURT_COOLDOWN
	var data: Dictionary = MineDB.MONSTERS[m.kind]
	var lost := GameState.hurt_by(m.damage)
	GameState.notify("%s cắn bạn! (-%d máu)" % [data.name, lost])
	Sfx.play("error")
	_flash_player()


## The player is hit by a boss attack: through armour, then a short safe spell.
func strike(damage: int, text: String) -> void:
	_hurt = HURT_COOLDOWN
	var lost := GameState.hurt_by(damage)
	GameState.notify("%s (-%d máu)" % [text, lost])
	_flash_player()


func _flash_player() -> void:
	var p := _farm.player
	p.modulate = Color(1, 0.5, 0.5)
	create_tween().tween_property(p, "modulate", Color.WHITE, 0.4)


func reset_hurt() -> void:
	_hurt = 0.0


func _boss_bar(m: Dictionary) -> void:
	boss_changed.emit(MineDB.MONSTERS[m.kind].name, maxi(m.hp, 0), m.max_hp)


func _follow_glow(m: Dictionary) -> void:
	(m.glow as Sprite2D).position = (m.node as Sprite2D).position + Vector2(0, -6)


func _is_boss(m: Dictionary) -> bool:
	return MineDB.MONSTERS[m.kind].has("boss")


func _reach(m: Dictionary) -> float:
	return BOSS_REACH if _is_boss(m) else 0.0


func can_stand(m: Dictionary, pos: Vector2) -> bool:
	return _can_stand(m, pos)


func _can_stand(m: Dictionary, pos: Vector2) -> bool:
	var data: Dictionary = MineDB.MONSTERS[m.kind]
	if data.get("ghost", false):
		return area.grow(-8).has_point(pos)
	var cell := Vector2i((pos / 16.0).floor())
	if not walkable.has(cell):
		return false
	return data.ai in ["fly", "boss"] or _farm.resources.at(cell) == null


## A creature's bolt: a small bright ball.
class Bolt:
	extends Node2D

	var color := Color.WHITE

	func _draw() -> void:
		draw_circle(Vector2.ZERO, 3.5, Color(color, 0.45))
		draw_circle(Vector2.ZERO, 2.0, color)
		draw_circle(Vector2(-0.5, -0.5), 0.8, Color.WHITE)
