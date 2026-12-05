class_name AmbientLife
extends Node2D
## Butterflies flutter over the meadow by day; fireflies glow near the river at night.
## Fireflies are drawn on the day cycle's glow layer so the night tint does not dim them.

const TILE := 16
const BUTTERFLY_DIR := "res://assets/limezu/fx/butterfly_%d.png"
const BUTTERFLIES := 12
const FIREFLIES := 44

var _day: DayCycle
var _rng := RandomNumberGenerator.new()
var _time := 0.0
var _butterflies: Array[Dictionary] = []
var _fireflies: Array[Dictionary] = []
var _firefly_canvas: Node2D


func setup(map: MapBuilder, day_cycle: DayCycle) -> void:
	_day = day_cycle
	_rng.seed = 11
	z_index = 6
	var meadow := map.meadow
	for i in BUTTERFLIES:
		var home := Vector2(meadow[_rng.randi() % meadow.size()] * TILE) + Vector2(8, 8)
		var s := Sprite2D.new()
		s.texture = load(BUTTERFLY_DIR % (i % 6 + 1))
		s.hframes = 4
		s.position = home
		add_child(s)
		_butterflies.append({"node": s, "home": home, "phase": _rng.randf() * TAU,
			"speed": _rng.randf_range(0.35, 0.7), "radius": _rng.randf_range(14, 40)})
	# Fireflies hover over the grass along the river banks and near the forest.
	var near_water: Array[Vector2i] = []
	for cell in meadow:
		for d in range(1, 4):
			if map.river.has(cell + Vector2i(0, d)) or map.river.has(cell - Vector2i(0, d)):
				near_water.append(cell)
				break
	for i in FIREFLIES:
		var pool: Array = near_water if i % 3 != 0 and not near_water.is_empty() else meadow
		var cell: Vector2i = pool[_rng.randi() % pool.size()]
		_fireflies.append({"home": Vector2(cell * TILE) + Vector2(8, 4), "phase": _rng.randf() * TAU,
			"speed": _rng.randf_range(0.4, 1.0)})
	_firefly_canvas = Node2D.new()
	_firefly_canvas.draw.connect(_draw_fireflies)
	day_cycle.glow_layer().add_child(_firefly_canvas)


func _process(delta: float) -> void:
	_time += delta
	var day_alpha := clampf(1.0 - _day.night * 2.0, 0.0, 1.0)
	for b in _butterflies:
		var s: Sprite2D = b.node
		s.visible = day_alpha > 0.0
		if not s.visible:
			continue
		var t: float = _time * b.speed + b.phase
		var r: float = b.radius
		var p: Vector2 = b.home + Vector2(sin(t) * r, sin(t * 1.7) * r * 0.5 + sin(t * 5.0) * 3.0)
		s.flip_h = p.x < s.position.x
		s.position = p
		s.frame = int(_time * 10.0 + b.phase * 3.0) % 4
		s.modulate.a = day_alpha
	_firefly_canvas.queue_redraw()


func _draw_fireflies() -> void:
	var a := clampf(_day.night * 1.5 - 0.3, 0.0, 1.0)
	if a <= 0.0:
		return
	for f in _fireflies:
		var t: float = _time * f.speed + f.phase
		var p: Vector2 = f.home + Vector2(sin(t) * 18.0, sin(t * 1.3) * 9.0 - 6.0)
		var pulse := 0.5 + 0.5 * sin(_time * 2.5 + f.phase * 2.0)
		if pulse < 0.15:
			continue
		var c := Color(0.85, 1.0, 0.45, a * pulse)
		_firefly_canvas.draw_circle(p, 3.0, Color(c.r, c.g, c.b, c.a * 0.25))
		_firefly_canvas.draw_rect(Rect2(p.round() - Vector2(0.5, 0.5), Vector2(1.5, 1.5)), c)
