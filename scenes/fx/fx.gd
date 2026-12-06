class_name Fx
extends Node2D
## World-space juice: pixel particles with fake height (they hop up and land), expanding
## ripples, floating text, items flying to the player and camera shake.
## All drawing happens in one _draw call; no textures or threads needed.

const DIRT := [Color("c08a55"), Color("9a6a3c"), Color("a8703f"), Color("6e4526")]
const WATER := [Color("7fd0d6"), Color("3ca3b2"), Color("d8f4f2")] # the river is #3ca3b2
const SPLASH := [Color("ffffff"), Color("d8f4f2"), Color("7fd0d6")]
const LEAVES := [Color("6ccf4a"), Color("3f8f2f"), Color("a6e05a")]
const SPARKLE := [Color("fffbe0"), Color("ffffff"), Color("bfe8ff")]
const DUST := [Color(0.85, 0.75, 0.6, 0.7), Color(0.75, 0.65, 0.5, 0.6)]
const WOOD_CHIPS := [Color("e0a060"), Color("b0683c"), Color("5e3434")] # wood ramp (tools/art_palette.gd)
const STONE_CHIPS := [Color("d4c0a0"), Color("a08c80"), Color("5e5468")] # stone ramp (tools/art_palette.gd)
const SPARKS := [Color("fff6c0"), Color("ffd060"), Color("ffffff")]
const FIBER := [Color("8cc04a"), Color("5c9a34"), Color("d8d070")]

## One particle: ground position, height above ground and their velocities.
class Particle:
	var pos: Vector2
	var vel: Vector2
	var h: float
	var vh: float
	var gravity: float
	var life: float
	var max_life: float
	var size: float
	var grow: float
	var color: Color
	var bounces: int
	var fade: bool

class Ring:
	var pos: Vector2
	var radius: float
	var life: float
	var max_life: float
	var color: Color
	var squash: float

var _particles: Array[Particle] = []
var _rings: Array[Ring] = []
var _rng := RandomNumberGenerator.new()
var _shake_cam: Camera2D
var _shake_time := 0.0
var _shake_power := 0.0


func _ready() -> void:
	_rng.randomize()
	z_index = 4


func _process(delta: float) -> void:
	var i := _particles.size() - 1
	while i >= 0:
		var p := _particles[i]
		p.life -= delta
		if p.life <= 0.0:
			_particles.remove_at(i)
			i -= 1
			continue
		p.pos += p.vel * delta
		p.vh -= p.gravity * delta
		p.h += p.vh * delta
		p.size = maxf(p.size + p.grow * delta, 0.5)
		if p.h < 0.0 and p.gravity > 0.0:
			# Hit the ground: hop once or twice, then rest.
			p.h = 0.0
			if p.bounces > 0:
				p.bounces -= 1
				p.vh = -p.vh * 0.35
				p.vel *= 0.5
			else:
				p.vh = 0.0
				p.vel = Vector2.ZERO
		i -= 1
	var j := _rings.size() - 1
	while j >= 0:
		_rings[j].life -= delta
		if _rings[j].life <= 0.0:
			_rings.remove_at(j)
		j -= 1
	_update_shake(delta)
	queue_redraw()


func _draw() -> void:
	for r in _rings:
		var t := 1.0 - r.life / r.max_life
		var rad := r.radius * (0.25 + 0.75 * t)
		var c := r.color
		c.a *= 1.0 - t
		_draw_ellipse_outline(to_local(r.pos), rad, rad * r.squash, c)
	for p in _particles:
		var c := p.color
		if p.fade:
			c.a *= clampf(p.life / p.max_life * 1.5, 0.0, 1.0)
		var at := to_local(p.pos) - Vector2(0, p.h)
		var s := roundf(p.size)
		draw_rect(Rect2(at.round() - Vector2(s, s) * 0.5, Vector2(s, s)), c)


# --- presets ---------------------------------------------------------------

## Clods of soil flung up by the hoe.
func dirt(at: Vector2) -> void:
	for i in 12:
		_spawn(at, DIRT, _rng.randf_range(10, 30), _rng.randf_range(50, 95), 260.0,
			_rng.randf_range(0.6, 0.9), _rng.randf_range(1.5, 3.0), 1)
	dust(at)


## Droplets falling from the watering can onto `at`.
func water_drops(at: Vector2) -> void:
	for i in 14:
		var p := _spawn(at + Vector2(_rng.randf_range(-6, 6), _rng.randf_range(-4, 4)), WATER,
			_rng.randf_range(0, 8), 0.0, 320.0, _rng.randf_range(0.35, 0.55), _rng.randf_range(1, 2), 0)
		p.h = _rng.randf_range(10, 22)
		p.vh = _rng.randf_range(-30, 0)
	ripple(at, 7.0, 0.5, Color(0.75, 0.9, 1.0, 0.7))


## White spray where something hits the water.
func splash(at: Vector2, amount := 12) -> void:
	for i in amount:
		_spawn(at, SPLASH, _rng.randf_range(10, 35), _rng.randf_range(40, 90), 300.0,
			_rng.randf_range(0.35, 0.6), _rng.randf_range(1, 2), 0)
	ripple(at, 10.0, 0.7)


func ripple(at: Vector2, radius := 9.0, life := 1.0, color := Color(1, 1, 1, 0.55)) -> void:
	var r := Ring.new()
	r.pos = at
	r.radius = radius
	r.life = life
	r.max_life = life
	r.color = color
	r.squash = 0.45
	_rings.append(r)


## Tiny twinkle (wet soil, water glints, catches).
func sparkle(at: Vector2, amount := 1) -> void:
	for i in amount:
		var p := _spawn(at + Vector2(_rng.randf_range(-5, 5), _rng.randf_range(-4, 4)), SPARKLE,
			0.0, 0.0, 0.0, _rng.randf_range(0.3, 0.6), 1.0, 0)
		p.grow = 2.0
		p.h = _rng.randf_range(0, 3)


## Puff of chimney smoke that drifts up and grows.
func smoke(at: Vector2) -> void:
	var p := _spawn(at, [Color(0.86, 0.86, 0.9, 0.55)], 0.0, 0.0, 0.0, _rng.randf_range(2.2, 3.2), 2.0, 0)
	p.vel = Vector2(_rng.randf_range(4, 9), 0)
	p.vh = _rng.randf_range(9, 14)
	p.grow = 1.6


## Little dust kick at the feet.
func dust(at: Vector2) -> void:
	for i in 3:
		var p := _spawn(at, DUST, _rng.randf_range(4, 10), 10.0, 0.0, 0.35, 1.5, 0)
		p.vh = 6.0
		p.grow = 2.5


func leaves(at: Vector2) -> void:
	for i in 8:
		_spawn(at, LEAVES, _rng.randf_range(10, 25), _rng.randf_range(40, 70), 200.0,
			_rng.randf_range(0.5, 0.8), _rng.randf_range(1, 2), 1)


## Wood or stone chips knocked off by an axe or pickaxe.
func chips(at: Vector2, palette: Array, amount := 10) -> void:
	for i in amount:
		_spawn(at, palette, _rng.randf_range(15, 40), _rng.randf_range(45, 90), 280.0,
			_rng.randf_range(0.5, 0.8), _rng.randf_range(1.5, 2.5), 1)


## Bright sparks where the pickaxe strikes stone: fast, short-lived, no bounce.
func sparks(at: Vector2) -> void:
	for i in 7:
		var p := _spawn(at, SPARKS, _rng.randf_range(40, 80), _rng.randf_range(20, 60), 300.0,
			_rng.randf_range(0.15, 0.3), 1.0, 0)
		p.fade = true


## Blades of grass flying off a cut weed.
func grass_cut(at: Vector2) -> void:
	for i in 9:
		_spawn(at, FIBER, _rng.randf_range(15, 35), _rng.randf_range(30, 60), 160.0,
			_rng.randf_range(0.5, 0.9), _rng.randf_range(1, 2), 0)


## Text that pops up and floats away (e.g. "+2").
func float_text(at: Vector2, text: String, color := Color("fff2a8")) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", UiSkin.FONT)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color("2a1a0e"))
	l.z_index = 30
	l.position = at + Vector2(-20, -18)
	l.size = Vector2(40, 12)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.pivot_offset = Vector2(20, 6)
	l.scale = Vector2(0.4, 0.4)
	add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "position:y", l.position.y - 16, 0.9).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.3)
	tw.tween_callback(l.queue_free)


## Item icon jumps up from `from`, then homes in on `target` and pops.
func fly_item(icon: Texture2D, from: Vector2, target: Node2D, label := "") -> void:
	var s := Sprite2D.new()
	s.texture = icon
	s.z_index = 30
	s.position = from
	add_child(s)
	var up := from + Vector2(_rng.randf_range(-6, 6), -22)
	var tw := s.create_tween()
	tw.tween_property(s, "position", up, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(s, "scale", Vector2(1.3, 1.3), 0.28)
	tw.tween_method(_home_in.bind(s, up, target), 0.0, 1.0, 0.35)
	tw.tween_callback(_arrive.bind(s, label))


func _home_in(t: float, s: Sprite2D, start: Vector2, target: Node2D) -> void:
	if is_instance_valid(target):
		s.position = start.lerp(target.global_position + Vector2(0, -18), t * t)
	s.scale = Vector2.ONE * lerpf(1.3, 0.5, t)


func _arrive(s: Sprite2D, label: String) -> void:
	sparkle(s.position, 4)
	if label != "":
		float_text(s.position, label)
	s.queue_free()


## Brief camera jolt; strength in pixels.
func shake(cam: Camera2D, strength := 2.0, duration := 0.2) -> void:
	_shake_cam = cam
	_shake_power = strength
	_shake_time = duration


## Squash-and-stretch bounce for any Node2D with a scale (crops, props).
static func bounce(node: Node2D, amount := 0.25) -> void:
	if node == null:
		return
	var tw := node.create_tween()
	node.scale = Vector2(1.0 + amount, 1.0 - amount)
	tw.tween_property(node, "scale", Vector2(1.0 - amount * 0.5, 1.0 + amount * 0.6), 0.08)
	tw.tween_property(node, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


# --- internals ---------------------------------------------------------------

func _spawn(at: Vector2, palette: Array, speed: float, up: float, gravity: float, life: float,
		size: float, bounces: int) -> Particle:
	var p := Particle.new()
	p.pos = at
	p.vel = Vector2.RIGHT.rotated(_rng.randf() * TAU) * speed * Vector2(1, 0.6)
	p.h = 0.0
	p.vh = up
	p.gravity = gravity
	p.life = life
	p.max_life = life
	p.size = size
	p.grow = 0.0
	p.color = palette[_rng.randi() % palette.size()]
	p.bounces = bounces
	p.fade = true
	_particles.append(p)
	return p


func _update_shake(delta: float) -> void:
	if _shake_cam == null:
		return
	if _shake_time <= 0.0:
		_shake_cam.offset = Vector2.ZERO
		_shake_cam = null
		return
	_shake_time -= delta
	_shake_cam.offset = Vector2(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1)).round() * _shake_power


func _draw_ellipse_outline(c: Vector2, rx: float, ry: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for k in 21:
		var a := k / 20.0 * TAU
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_polyline(pts, color, 1.0)
