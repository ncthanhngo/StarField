class_name WaterFx
extends Node2D
## Water surface details drawn above the ground art and below the bridges:
## glints drifting (west -> east), foam at the bridge posts, the bridges' shadows,
## lily pads and lazy fish shadows that can be lured to the bobber.

const TILE := 16
const LILY_TEX: Texture2D = preload("res://assets/sprites/lily_pads.png")
const GLINTS := 46
const FISH := 8
const FLOW := 7.0 # px/s

var day_cycle: DayCycle

var _fishable: Dictionary
var _cells: Array = []
var _shadows: Array[Vector2i] = [] # water cells just east of a bridge
var _rng := RandomNumberGenerator.new()
var _time := 0.0
var _glints: Array[Vector3] = [] # x, y, phase
var _fish: Array[Dictionary] = []
var _lure := Vector2.INF
var _foam: Array[Vector3] = [] # cell x, y, side (-1: west of the bridge, 1: east)


func setup(map: MapBuilder) -> void:
	_rng.seed = 7
	_fishable = map.fishable
	_cells = map.fishable.keys()
	for i in GLINTS:
		var p := _random_point()
		_glints.append(Vector3(p.x, p.y, _rng.randf() * TAU))
	for i in FISH:
		var p := _random_point()
		_fish.append({"pos": p, "target": p, "speed": 8.0, "wait": _rng.randf_range(0, 3), "vel": Vector2.RIGHT,
			"size": _rng.randf_range(0.8, 1.3)})
	_place_lily_pads(map)
	for cell: Vector2i in map.bridge_cells:
		for side in [-1, 1]:
			var n := cell + Vector2i(side, 0)
			if map.river.has(n) and not map.bridge_cells.has(n):
				_foam.append(Vector3(n.x, n.y, side))
				if side == 1:
					_shadows.append(n)


## Steers the nearest fish shadow to `pos` (the bobber); INF releases it.
func lure(pos: Vector2) -> void:
	_lure = pos


func _process(delta: float) -> void:
	_time += delta
	for i in _glints.size():
		var g := _glints[i]
		g.x += FLOW * delta
		if not _fishable.has(_cell_of(Vector2(g.x, g.y))):
			var p := _random_point()
			g = Vector3(p.x, p.y, _rng.randf() * TAU)
		_glints[i] = g
	_move_fish(delta)
	queue_redraw()


func _draw() -> void:
	var dark := day_cycle.night if day_cycle else 0.0
	# Bridge shadows on the water, cast to the south-east.
	for c in _shadows:
		draw_rect(Rect2(c.x * TILE, c.y * TILE + 2, 4, TILE), Color(0.02, 0.1, 0.15, 0.22))
	# Fish shadows.
	for f in _fish:
		var p: Vector2 = f.pos
		var dir: Vector2 = f.vel.normalized() if f.vel.length() > 0.1 else Vector2.RIGHT
		var s: float = f.size
		var wiggle := sin(_time * (10.0 if f.speed > 12.0 else 4.0) + p.x) * 1.2
		var side := Vector2(-dir.y, dir.x)
		var col := Color(0.03, 0.12, 0.2, 0.32 * (1.0 - dark * 0.5))
		var body := PackedVector2Array()
		for k in 12:
			var a := k / 12.0 * TAU
			body.append(p + dir * cos(a) * 5.0 * s + side * sin(a) * 2.0 * s)
		draw_colored_polygon(body, col)
		var tail := p - dir * 5.0 * s
		draw_colored_polygon(PackedVector2Array([tail, tail - dir * 4.0 * s + side * (2.5 * s + wiggle),
			tail - dir * 4.0 * s - side * (2.5 * s - wiggle)]), col)
	# Glints: short bright dashes that twinkle as they drift.
	for g in _glints:
		var a := 0.5 + 0.5 * sin(_time * 2.2 + g.z)
		if a < 0.35:
			continue
		var dash := 2.0 + roundf(a * 2.0)
		draw_rect(Rect2(Vector2(g.x, g.y).round(), Vector2(dash, 1)), Color(1, 1, 1, a * 0.55 * (1.0 - dark * 0.6)))
	# Foam flickering where water meets the bridge posts.
	for f in _foam:
		for k in 3:
			var ph := _time * 3.0 + f.y * 1.7 + k * 2.1
			var x := f.x * TILE + (TILE - 3 if f.z < 0 else 1) + sin(ph) * 1.5
			var y := f.y * TILE + 3 + k * 5 + cos(ph * 0.7) * 1.0
			draw_rect(Rect2(Vector2(x, y).round(), Vector2(2, 1)), Color(1, 1, 1, 0.6 + 0.3 * sin(ph)))


func _move_fish(delta: float) -> void:
	var lured := -1
	if _lure != Vector2.INF:
		var best := INF
		for i in _fish.size():
			var d: float = _fish[i].pos.distance_to(_lure)
			if d < best:
				best = d
				lured = i
	for i in _fish.size():
		var f := _fish[i]
		var target: Vector2 = f.target
		if i == lured:
			target = _lure + Vector2(-7, 2)
			f.speed = 10.0
		else:
			f.wait -= delta
			if f.wait <= 0.0 and f.pos.distance_to(f.target) < 2.0:
				f.target = _random_point()
				f.wait = _rng.randf_range(1.0, 4.0)
				f.speed = 26.0 if _rng.randf() < 0.15 else _rng.randf_range(5.0, 10.0)
		var to: Vector2 = target - f.pos
		var step: float = minf(to.length(), f.speed * delta)
		var vel: Vector2 = to.normalized() * step / maxf(delta, 0.0001) if to.length() > 0.5 else Vector2.ZERO
		var next: Vector2 = f.pos + to.normalized() * step
		if _fishable.has(_cell_of(next)):
			f.pos = next
		else:
			f.target = _random_point()
		if vel.length() > 0.1:
			f.vel = f.vel.lerp(vel, 0.1)


func _place_lily_pads(map: MapBuilder) -> void:
	var placed := 0
	# Still water only (streams and the mill pond, not the sea), away from the bridges.
	var cells: Array = _cells.filter(func(c: Vector2i) -> bool: return map.creek_cells.has(c))
	cells.sort()
	if cells.is_empty():
		return
	for i in 400:
		if placed >= 14:
			break
		var cell: Vector2i = cells[_rng.randi() % cells.size()]
		if _foam.any(func(f: Vector3) -> bool: return absf(f.x - cell.x) + absf(f.y - cell.y) < 4.0):
			continue
		# Only near the banks, where real lily pads grow.
		if map.fishable.has(cell + Vector2i.UP) and map.fishable.has(cell + Vector2i.DOWN):
			continue
		var s := Sprite2D.new()
		s.texture = LILY_TEX
		s.hframes = 3
		s.frame = 2 if _rng.randf() < 0.3 else _rng.randi() % 2
		s.flip_h = _rng.randf() < 0.5
		s.position = Vector2(cell * TILE) + Vector2(8 + _rng.randi_range(-3, 3), 8 + _rng.randi_range(-2, 2))
		add_child(s)
		placed += 1


func _random_point() -> Vector2:
	var cell: Vector2i = _cells[_rng.randi() % _cells.size()]
	return Vector2(cell * TILE) + Vector2(_rng.randf_range(2, 14), _rng.randf_range(3, 13))


func _cell_of(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.y / TILE))
