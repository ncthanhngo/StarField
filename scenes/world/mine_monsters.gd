class_name MineMonsters
extends Node2D
## The creatures roaming the mine floors (WorldDB.MONSTERS): a few per floor from floor 2,
## more and nastier deeper down. They wander the floor, chase the player when near and
## cost health on contact (then leave the player alone for a moment). A soft glow keeps
## them visible in the dark. Sword, axe or pickaxe
## swings hit them (hit); at 0 hp they drop their loot into the bag at once.
## Walkers keep to free floor cells; flyers cross rocks too. On the last floor the Chằn
## Tinh waits as well (a boss: bigger, tougher). Every few seconds near the player it raises
## its club (flashing red, standing still) and slams it down: a shockwave that hurts
## anyone close. The first win over it gives its fang and Thạch Sanh's golden bow (again
## next time if the bag had no room).

const TEX: Texture2D = preload("res://assets/sprites/monsters.png")
const CHASE_RANGE := 96.0
const TOUCH_RANGE := 10.0
const HURT_COOLDOWN := 1.2 # seconds the player is safe after a touch
const HIT_RANGE := 14.0 # px from the target cell's centre
const KNOCKBACK := 10.0
const BOSS_TEX: Texture2D = preload("res://assets/sprites/chan_tinh.png")
const BOSS := "chan_tinh"
const BOSS_TROPHY := "nanh_chan_tinh"
const BOSS_REWARDS := ["nanh_chan_tinh", "cung_vang"] # first win only
const SLAM_EVERY := 3.5 # seconds between club slams
const SLAM_WINDUP := 0.7 # the warning before the slam lands
const SLAM_RADIUS := 44.0
const SLAM_DAMAGE := 20
const BOSS_REACH := 10.0 # extra touch and hit range of the big boss

## Live creatures: Array of {"kind", "hp", "node": Sprite2D, "dir": Vector2, "turn": float,
## "glow": Sprite2D (DayCycle halo), "slam" / "winding": boss attack timers}.
var live: Array[Dictionary] = []
var _farm: Farm
var _hurt := 0.0
var _rng := RandomNumberGenerator.new()


func setup(farm: Farm) -> void:
	_farm = farm
	name = "MineMonsters"
	_rng.seed = 3131


## Clears the floor and puts out its creatures (WorldDB.monster_count), away from the entry.
func spawn(level: int) -> void:
	clear()
	var cave: Zone = _farm.zones.cave
	var free: Array = _farm.resources.cave_cells.filter(func(c: Vector2i) -> bool:
		return _farm.resources.at(c) == null and _farm.cell_center(c).distance_to(cave.entry_spot) > 56.0)
	for i in WorldDB.monster_count(level):
		if free.is_empty():
			return
		var cell: Vector2i = free.pop_at(_rng.randi() % free.size())
		add(WorldDB.pick_monster(_rng, level), _farm.cell_center(cell))
	if level >= WorldDB.MINE_LEVELS:
		add(BOSS, cave.bounds.get_center() + Vector2(0, -24))
		GameState.notify("Đáy mỏ: Chằn Tinh canh giữ nơi này! Cẩn thận.")


func add(kind: String, at: Vector2) -> Dictionary:
	var data: Dictionary = WorldDB.MONSTERS[kind]
	var boss: bool = data.get("boss", false)
	var s := Sprite2D.new()
	s.texture = BOSS_TEX if boss else TEX
	s.hframes = 2 if boss else 6
	s.frame = data.frame * 2
	s.offset = Vector2(0, -16 if boss else -8)
	s.position = at
	_farm.entities.add_child(s)
	FxTextures.add_shadow(s, 18.0 if boss else 8.0)
	var glow := _farm.day_cycle.add_glow(at + Vector2(0, -6), 30.0 if boss else 18.0, data.glow, 0.4 if boss else 0.7, 0.0)
	var m := {"kind": kind, "hp": data.hp, "node": s, "dir": Vector2.ZERO, "turn": 0.0, "glow": glow,
		"slam": SLAM_EVERY, "winding": 0.0}
	live.append(m)
	return m


func clear() -> void:
	for m in live:
		m.node.queue_free()
		_farm.day_cycle.remove_glow(m.glow)
	live.clear()


## A swing at `cell` for `damage`. Returns true if a creature was there.
func hit(cell: Vector2i, damage: int) -> bool:
	if _farm.zone != "cave":
		return false
	var center := _farm.cell_center(cell)
	for m in live:
		var s: Sprite2D = m.node
		if s.position.distance_to(center) > HIT_RANGE + _reach(m):
			continue
		m.hp -= damage
		var push := (s.position - _farm.player.global_position).normalized() * KNOCKBACK
		if _can_stand(m, s.position + push):
			s.position += push
			(m.glow as Sprite2D).position = s.position + Vector2(0, -6)
		_farm.fx.float_text(s.position + Vector2(0, -16), "-%d" % damage, Color("ff8a6a"))
		Sfx.play("punch")
		if m.hp <= 0:
			_kill(m)
		else:
			Fx.bounce(s, 0.2)
		return true
	return false


func _kill(m: Dictionary) -> void:
	live.erase(m)
	var s: Sprite2D = m.node
	var from := s.position + Vector2(0, -8)
	var boss: bool = WorldDB.MONSTERS[m.kind].get("boss", false)
	if boss and Progress.found.get(BOSS_TROPHY, 0) == 0:
		# Until the rewards are in the bag, every win offers them again.
		if GameState.slots.count(null) >= BOSS_REWARDS.size():
			for id: String in BOSS_REWARDS:
				GameState.add_item(id, 1)
				_farm.fx.fly_item(ItemDB.get_icon(id), from, _farm.player, "+1 %s" % ItemDB.get_item_name(id))
			Progress.note_found(BOSS_TROPHY, 1)
			GameState.notify("Bạn đã hạ Chằn Tinh như Thạch Sanh năm xưa! Nhận được Nanh Chằn Tinh và Cung vàng.")
		else:
			GameState.notify("Túi không đủ %d ô trống, phần thưởng rơi xuống vực. Lần sau hạ nó sẽ lấy lại được." % BOSS_REWARDS.size())
	for drop in WorldDB.roll_drops_from(WorldDB.MONSTERS[m.kind].drops, _rng):
		Progress.note_found(drop[0], drop[1])
		if GameState.add_item(drop[0], drop[1]) > 0:
			GameState.notify("Túi đồ đã đầy!")
		_farm.fx.fly_item(ItemDB.get_icon(drop[0]), from, _farm.player, "+%d %s" % [drop[1], ItemDB.get_item_name(drop[0])])
	Progress.add_stat("kills_" + m.kind)
	Progress.add_stat("monsters")
	if boss:
		Progress.add_stat("boss")
	Progress.add_xp("mining", 60 if boss else 6)
	_farm.fx.dust(s.position)
	_farm.day_cycle.remove_glow(m.glow)
	s.queue_free()


func _physics_process(delta: float) -> void:
	if _farm == null or _farm.zone != "cave" or GameState.ui_open or live.is_empty():
		return
	_hurt = maxf(_hurt - delta, 0.0)
	var target := _farm.player.global_position
	var flap := (Time.get_ticks_msec() / 200) % 2
	for m in live:
		var s: Sprite2D = m.node
		var data: Dictionary = WorldDB.MONSTERS[m.kind]
		s.frame = data.frame * 2 + flap
		if data.get("boss", false) and _boss_attack(m, delta, target):
			continue
		if s.position.distance_to(target) < CHASE_RANGE:
			m.dir = (target - s.position).normalized()
		else:
			m.turn -= delta
			if m.turn <= 0.0:
				m.turn = _rng.randf_range(0.8, 2.0)
				m.dir = Vector2.from_angle(_rng.randf() * TAU) if _rng.randf() < 0.7 else Vector2.ZERO
		var next: Vector2 = s.position + m.dir * data.speed * delta
		if _can_stand(m, next):
			s.position = next
		s.flip_h = m.dir.x < 0.0
		(m.glow as Sprite2D).position = s.position + Vector2(0, -6)
		if _hurt <= 0.0 and s.position.distance_to(target) < TOUCH_RANGE + _reach(m):
			touch(m)


## The boss's club: counts down to a wind-up when the player is near, then slams. Returns
## true while it is winding up (it stands still, club raised).
func _boss_attack(m: Dictionary, delta: float, target: Vector2) -> bool:
	var s: Sprite2D = m.node
	if m.winding > 0.0:
		m.winding -= delta
		s.frame = 0
		s.modulate = Color(1, 0.5, 0.45) if int(m.winding * 12.0) % 2 == 0 else Color.WHITE
		if m.winding <= 0.0:
			slam(m)
		return true
	m.slam -= delta
	if m.slam <= 0.0 and s.position.distance_to(target) < SLAM_RADIUS * 1.6:
		m.winding = SLAM_WINDUP
		m.slam = SLAM_EVERY
		return true
	return false


## The club comes down: a shockwave around the boss hurts the player within SLAM_RADIUS.
func slam(m: Dictionary) -> void:
	var s: Sprite2D = m.node
	s.modulate = Color.WHITE
	s.frame = 1
	_farm.fx.ripple(s.position, SLAM_RADIUS, 0.5, Color(1, 0.8, 0.6, 0.8))
	_farm.fx.dust(s.position)
	_farm.fx.shake(_farm.player.get_node("Camera2D"), 3.0, 0.3)
	Sfx.play("rock_break")
	if s.position.distance_to(_farm.player.global_position) <= SLAM_RADIUS:
		_hurt = HURT_COOLDOWN
		GameState.notify("Gậy Chằn Tinh đập xuống, đất rung chuyển! (-%d máu)" % SLAM_DAMAGE)
		GameState.hurt(SLAM_DAMAGE)


## The creature reaches the player: health lost, a short safe spell.
func touch(m: Dictionary) -> void:
	_hurt = HURT_COOLDOWN
	var data: Dictionary = WorldDB.MONSTERS[m.kind]
	GameState.notify("%s cắn bạn! (-%d máu)" % [data.name, data.damage])
	Sfx.play("error")
	var p := _farm.player
	p.modulate = Color(1, 0.5, 0.5)
	create_tween().tween_property(p, "modulate", Color.WHITE, 0.4)
	GameState.hurt(data.damage)


func _reach(m: Dictionary) -> float:
	return BOSS_REACH if WorldDB.MONSTERS[m.kind].get("boss", false) else 0.0


func _can_stand(m: Dictionary, pos: Vector2) -> bool:
	var cell := Vector2i((pos / 16.0).floor())
	if not _farm.resources.cave_cells.has(cell):
		return false
	return WorldDB.MONSTERS[m.kind].fly or _farm.resources.at(cell) == null
