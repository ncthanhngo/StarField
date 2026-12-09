class_name MineBosses
extends RefCounted
## The guardians of the four regions (MineDB.MONSTERS with "boss"; first-win gifts in
## MineDB.BOSS_REWARDS). Every attack shows its warning first, at least WARN_MIN seconds,
## and only hurts when it lands:
## - Chằn Tinh (25): raises its club (flashing red), slams: a shockwave round it.
## - Thuồng Luồng Băng (50): icy breath down a straight line (the line shows first); or dives
##   under the floor and bursts out near the player (a ring marks the spot).
## - Hỏa Xà (75): five fire pools round the player (red rings first); or coils and dashes.
## - Hồ Tinh Chín Đuôi (100): nine fireballs fan out from it (they gather first); or vanishes
##   and strikes from behind the player (a ring marks the spot); below half health it calls
##   two ghosts once.
## Between attacks a boss chases like any creature (MineMonsters._wander).

const WARN_MIN := 0.6
const SHEET: Texture2D = preload("res://assets/sprites/mine_bosses.png")
const CHAN_TINH_TEX: Texture2D = preload("res://assets/sprites/chan_tinh.png")
## Chằn Tinh's club.
const SLAM_EVERY := 3.5
const SLAM_WINDUP := 0.7
const SLAM_RADIUS := 44.0
const SLAM_DAMAGE := 26
## Thuồng Luồng: breath line and dive.
const LUONG_EVERY := 3.0
const BREATH_WINDUP := 0.8
const BREATH_LENGTH := 176.0
const BREATH_WIDTH := 18.0
const BREATH_DAMAGE := 34
const DIVE_TIME := 0.6
const EMERGE_WARN := 0.8
const EMERGE_RADIUS := 24.0
const EMERGE_DAMAGE := 32
## Hỏa Xà: fire pools and the dash.
const XA_EVERY := 3.2
const POOLS := 5
const POOL_WARN := 0.9
const POOL_RADIUS := 14.0
const POOL_SPREAD := 34.0
const POOL_DAMAGE := 40
const DASH_WINDUP := 0.7
const DASH_SPEED := 170.0
const DASH_TIME := 0.8
const DASH_DAMAGE := 44
## Hồ Tinh: fireballs, blink strike, ghosts.
const HO_EVERY := 3.0
const ORBS := 9
const ORB_WINDUP := 0.7
const ORB_SPEED := 70.0
const ORB_DAMAGE := 40
const BLINK_TIME := 0.5
const BLINK_WARN := 0.6
const BLINK_RADIUS := 24.0
const BLINK_DAMAGE := 50
const ATTACK_RANGE := 170.0

var mons: MineMonsters
var farm: Farm
var _rng := RandomNumberGenerator.new()
var _warnings: Array[Node2D] = []


func _init(monsters: MineMonsters, owner_farm: Farm) -> void:
	mons = monsters
	farm = owner_farm
	_rng.seed = 2525


## The boss's sprite: Chằn Tinh has its own sheet, the others share SHEET (2 frames each).
func dress(s: Sprite2D, kind: String) -> void:
	if kind == "chan_tinh":
		s.texture = CHAN_TINH_TEX
		s.hframes = 2
	else:
		s.texture = SHEET
		s.hframes = 6
		s.frame = MineDB.MONSTERS[kind].sprite * 2
	s.offset = Vector2(0, -16)


func prepare(m: Dictionary) -> void:
	m.every = {"chan_tinh": SLAM_EVERY, "thuong_luong": LUONG_EVERY, "hoa_xa": XA_EVERY, "ho_tinh": HO_EVERY}[m.kind]
	m.attack = m.every
	m.summoned = false
	m.hit_done = false


func animate(m: Dictionary, flap: int) -> void:
	if m.state == "":
		var s: Sprite2D = m.node
		s.frame = (0 if m.kind == "chan_tinh" else MineDB.MONSTERS[m.kind].sprite * 2) + flap


## One frame of the boss. Returns true while an attack controls it (no chasing).
func tick(m: Dictionary, delta: float, target: Vector2) -> bool:
	var s: Sprite2D = m.node
	if m.kind == "ho_tinh" and not m.summoned and m.hp * 2 < m.max_hp:
		m.summoned = true
		for k in 2:
			var g := mons.add("bong_ma", s.position + Vector2(-24 + 48 * k, 8))
			g.hp = MineDB.monster_stats("bong_ma", MineDB.FLOORS).hp
		GameState.notify("Hồ Tinh gọi bóng ma tới!")
	if m.state != "":
		m.t -= delta
		_attack_step(m, delta, target)
		return true
	m.attack -= delta
	if m.attack <= 0.0 and s.position.distance_to(target) < ATTACK_RANGE:
		m.attack = m.every
		start(m, _choose(m), target)
		return true
	return false


func _choose(m: Dictionary) -> String:
	match m.kind:
		"chan_tinh":
			return "slam"
		"thuong_luong":
			return "breath" if _rng.randf() < 0.6 else "dive"
		"hoa_xa":
			return "pools" if _rng.randf() < 0.55 else "dash"
		_:
			return "orbs" if _rng.randf() < 0.5 else "blink"


## Begins attack `kind`: shows its warning; the hurt comes in _land.
func start(m: Dictionary, kind: String, target: Vector2) -> void:
	var s: Sprite2D = m.node
	m.state = kind
	m.hit_done = false
	match kind:
		"slam":
			m.t = SLAM_WINDUP
			_warn_circle(s.position, SLAM_RADIUS, SLAM_WINDUP, Color(1, 0.6, 0.3))
		"breath":
			m.t = BREATH_WINDUP
			m.aim = (target - s.position).normalized()
			_warn_line(s.position, m.aim, BREATH_LENGTH, BREATH_WIDTH, BREATH_WINDUP, Color(0.5, 0.85, 1.0))
		"dive":
			m.t = DIVE_TIME + EMERGE_WARN
			m.hidden = true
			m.spot = _spot_near(target, 40.0, 72.0)
			_warn_circle(m.spot, EMERGE_RADIUS, DIVE_TIME + EMERGE_WARN, Color(0.5, 0.85, 1.0))
			farm.fx.ripple(s.position, 24.0, 0.5, Color(0.6, 0.9, 1.0, 0.8))
		"pools":
			m.t = POOL_WARN
			m.spots = [target]
			for k in POOLS - 1:
				m.spots.append(target + Vector2.from_angle(_rng.randf() * TAU) * POOL_SPREAD)
			for p: Vector2 in m.spots:
				_warn_circle(p, POOL_RADIUS, POOL_WARN, Color(1, 0.35, 0.2))
		"dash":
			m.t = DASH_WINDUP + DASH_TIME
			m.aim = (target - s.position).normalized()
			_warn_line(s.position, m.aim, DASH_SPEED * DASH_TIME, 20.0, DASH_WINDUP, Color(1, 0.45, 0.2))
		"orbs":
			m.t = ORB_WINDUP
			_warn_circle(s.position + Vector2(0, -12), 30.0, ORB_WINDUP, Color(1, 0.6, 0.9))
		"blink":
			m.t = BLINK_TIME + BLINK_WARN
			m.hidden = true
			var back := -Vector2(farm.player.facing) if farm.player.facing != Vector2i.ZERO else Vector2.DOWN
			m.spot = _spot_near(target + back * 28.0, 0.0, 16.0)
			_warn_circle(m.spot, BLINK_RADIUS, BLINK_TIME + BLINK_WARN, Color(1, 0.6, 0.9))


func _attack_step(m: Dictionary, delta: float, target: Vector2) -> void:
	var s: Sprite2D = m.node
	match m.state:
		"slam", "breath", "pools", "orbs":
			s.modulate = Color(1, 0.5, 0.45) if int(m.t * 12.0) % 2 == 0 else Color.WHITE
			if m.kind == "chan_tinh":
				s.frame = 0
			if m.t <= 0.0:
				_land(m, target)
		"dive", "blink":
			s.modulate.a = clampf(s.modulate.a - delta * 3.0, 0.0, 1.0)
			if m.t <= 0.0:
				s.position = m.spot
				s.modulate = Color.WHITE
				m.hidden = false
				_land(m, target)
		"dash":
			if m.t > DASH_TIME:
				s.modulate = Color(1, 0.5, 0.45) if int(m.t * 12.0) % 2 == 0 else Color.WHITE
				return
			s.modulate = Color.WHITE
			if not mons.step(m, m.aim * DASH_SPEED * delta) or m.t <= 0.0:
				_end(m)
				return
			if not m.hit_done and s.position.distance_to(target) < 16.0:
				m.hit_done = true
				mons.strike(DASH_DAMAGE, "Hỏa Xà lao trúng bạn!")


## The attack lands: hurts the player if they are still where the warning showed.
func _land(m: Dictionary, target: Vector2) -> void:
	var s: Sprite2D = m.node
	match m.state:
		"slam":
			slam(m)
		"breath":
			farm.fx.ripple(s.position + m.aim * BREATH_LENGTH * 0.5, BREATH_LENGTH * 0.5, 0.4, Color(0.7, 0.95, 1.0, 0.8))
			Sfx.play("splash")
			if _on_line(target, s.position, m.aim, BREATH_LENGTH, BREATH_WIDTH * 0.5 + 4.0):
				mons.strike(BREATH_DAMAGE, "Hơi thở băng của Thuồng Luồng!")
		"dive":
			farm.fx.ripple(s.position, EMERGE_RADIUS, 0.5, Color(0.6, 0.9, 1.0, 0.8))
			farm.fx.dust(s.position)
			if s.position.distance_to(target) <= EMERGE_RADIUS:
				mons.strike(EMERGE_DAMAGE, "Thuồng Luồng trồi lên ngay dưới chân!")
		"pools":
			Sfx.play("rock_break")
			for p: Vector2 in m.spots:
				farm.fx.ripple(p, POOL_RADIUS, 0.4, Color(1, 0.5, 0.2, 0.9))
				farm.fx.sparks(p)
				if not m.hit_done and p.distance_to(target) <= POOL_RADIUS:
					m.hit_done = true
					mons.strike(POOL_DAMAGE, "Vũng lửa của Hỏa Xà bùng lên!")
		"orbs":
			var turn := _rng.randf() * TAU
			for k in ORBS:
				mons.fire(s.position + Vector2(0, -12), Vector2.from_angle(turn + k * TAU / ORBS) * ORB_SPEED, ORB_DAMAGE,
					Color(1.0, 0.55, 0.8))
			Sfx.play("splash")
		"blink":
			farm.fx.ripple(s.position, BLINK_RADIUS, 0.4, Color(1, 0.7, 0.9, 0.8))
			if s.position.distance_to(target) <= BLINK_RADIUS:
				mons.strike(BLINK_DAMAGE, "Hồ Tinh hiện ra sau lưng và cào trúng!")
	_end(m)


func _end(m: Dictionary) -> void:
	var s: Sprite2D = m.node
	m.state = ""
	m.hidden = false
	s.modulate = Color.WHITE


## Chằn Tinh's club comes down: a shockwave round it hurts the player within SLAM_RADIUS.
func slam(m: Dictionary) -> void:
	var s: Sprite2D = m.node
	s.modulate = Color.WHITE
	s.frame = 1
	farm.fx.ripple(s.position, SLAM_RADIUS, 0.5, Color(1, 0.8, 0.6, 0.8))
	farm.fx.dust(s.position)
	farm.fx.shake(farm.player.get_node("Camera2D"), 3.0, 0.3)
	Sfx.play("rock_break")
	if s.position.distance_to(farm.player.global_position) <= SLAM_RADIUS:
		mons.strike(SLAM_DAMAGE, "Gậy Chằn Tinh đập xuống, đất rung chuyển!")


## First win over a boss: its gifts (MineDB.BOSS_REWARDS) when the bag has room for all;
## otherwise they wait for the next win.
func reward(m: Dictionary, from: Vector2) -> void:
	var floor_n: int = MineDB.MONSTERS[m.kind].boss
	if Progress.boss_beaten(floor_n):
		return
	var gifts: Array = MineDB.BOSS_REWARDS[floor_n]
	if GameState.slots.count(null) < gifts.size():
		GameState.notify("Túi không đủ %d ô trống, phần thưởng rơi xuống vực. Lần sau hạ nó sẽ lấy lại được." % gifts.size())
		return
	var names: Array[String] = []
	for id: String in gifts:
		GameState.add_item(id, 1)
		names.append(ItemDB.get_item_name(id))
		farm.fx.fly_item(ItemDB.get_icon(id), from, farm.player, "+1 %s" % ItemDB.get_item_name(id))
	Progress.bosses_beaten[floor_n] = GameTime.day
	Progress.add_stat("boss_gifts_%d" % floor_n) # the quest sword came with them (MineElder)
	Progress.note_found(gifts[0], 1)
	var line := "Bạn đã hạ Chằn Tinh như Thạch Sanh năm xưa!" if m.kind == "chan_tinh" else \
		"Bạn đã hạ %s!" % MineDB.MONSTERS[m.kind].name
	GameState.notify("%s Nhận được %s." % [line, ", ".join(names)])


func clear_warnings() -> void:
	for w in _warnings:
		if is_instance_valid(w):
			w.queue_free()
	_warnings.clear()


## True when `p` is within `half` px of the segment from `from` along `dir` for `length`.
static func _on_line(p: Vector2, from: Vector2, dir: Vector2, length: float, half: float) -> bool:
	var along := (p - from).dot(dir)
	if along < 0.0 or along > length:
		return false
	return absf((p - from).dot(dir.orthogonal())) <= half


## A walkable spot between `near` and `far` px from `at` (or `at` itself).
func _spot_near(at: Vector2, near: float, far: float) -> Vector2:
	for i in 20:
		var p := at + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(near, far)
		if mons.walkable.has(Vector2i((p / 16.0).floor())):
			return p
	return at


func _warn_circle(at: Vector2, radius: float, time: float, color: Color) -> void:
	var w := Warning.new()
	w.radius = radius
	w.color = color
	w.position = at
	_show(w, time)


func _warn_line(from: Vector2, dir: Vector2, length: float, width: float, time: float, color: Color) -> void:
	var w := Warning.new()
	w.length = length
	w.width = width
	w.color = color
	w.position = from
	w.rotation = dir.angle()
	_show(w, time)


func _show(w: Node2D, time: float) -> void:
	farm.entities.add_child(w)
	w.z_index = 1
	_warnings.append(w)
	w.create_tween().tween_callback(w.queue_free).set_delay(maxf(time, WARN_MIN))


## A warning on the floor: a ring (radius) or a strip (length x width along +x), pulsing.
class Warning:
	extends Node2D

	var radius := 0.0
	var length := 0.0
	var width := 0.0
	var color := Color.RED
	var _t := 0.0

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var a := 0.25 + 0.2 * sin(_t * 14.0)
		if radius > 0.0:
			draw_circle(Vector2.ZERO, radius, Color(color, a))
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, Color(color, 0.9), 1.0)
		else:
			draw_rect(Rect2(0, -width * 0.5, length, width), Color(color, a))
			draw_rect(Rect2(0, -width * 0.5, length, width), Color(color, 0.9), false, 1.0)
