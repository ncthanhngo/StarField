class_name DayCycle
extends Node
## Day/night lighting. Blends the world tint smoothly between key colours (dawn, noon,
## golden hour, dusk, night) and drives warm glows (windows, lamps) that switch on at dusk.
## Glows live on their own CanvasLayer that follows the camera, so the world tint
## does not darken them: they read as light sources.

## [hour, tint]; hours past midnight continue as 24, 25, 26.
const KEYS := [
	[6.0, Color(0.80, 0.85, 1.0)], # cool, clear morning
	[7.5, Color(1.0, 1.0, 1.0)],
	[15.5, Color(1.0, 1.0, 0.98)], # bright noon
	[17.3, Color(1.0, 0.86, 0.62)], # golden hour
	[18.6, Color(0.96, 0.66, 0.56)], # sunset
	[19.8, Color(0.52, 0.52, 0.8)], # blue dusk
	[21.0, Color(0.38, 0.40, 0.70)],
	[26.0, Color(0.32, 0.34, 0.62)],
]

const GRADE_SHADER: Shader = preload("res://scenes/fx/color_grade.gdshader")
const DARK_TINT := Color(0.56, 0.5, 0.64)
const SEASON_TINTS := {"spring": Color.WHITE, "summer": Color(1.0, 0.97, 0.86), "fall": Color(1.0, 0.82, 0.62),
	"winter": Color(0.88, 0.92, 1.0)}
const WEATHER_TINTS := {"sunny": Color.WHITE, "rain": Color(0.72, 0.76, 0.86), "snow": Color(0.9, 0.92, 1.0)}

## 0 in daylight, 1 at full night.
var night := 0.0
## Inside dark zones (the cave): dim light and every glow lit.
var dark := false
## Outdoors the light takes the season's colour (rooms keep plain lamplight).
var outdoor := true

var _snow := 0.0
var _modulate: CanvasModulate
var _layer: CanvasLayer
var _hour := 6.0
var _glows: Array[Dictionary] = []
var _lamps: Array[Sprite2D] = []
var _time := 0.0


func setup(canvas_modulate: CanvasModulate) -> void:
	_modulate = canvas_modulate
	_layer = CanvasLayer.new()
	_layer.name = "GlowLayer"
	_layer.layer = 2
	_layer.follow_viewport_enabled = true
	add_child(_layer)
	_add_grade()
	_hour = GameTime.get_day_hour()
	_apply(1.0)


## Warm-light / cool-shadow grade over the whole world (glows and weather included), below
## the fishing mini-game and the HUD.
func _add_grade() -> void:
	var layer := CanvasLayer.new()
	layer.name = "GradeLayer"
	layer.layer = 4
	add_child(layer)
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = GRADE_SHADER
	rect.material = mat
	layer.add_child(rect)


## Node on the glow layer (world coordinates); use for fireflies and other lights.
func glow_layer() -> CanvasLayer:
	return _layer


## Additive halo at `pos` that fades in at night. `min_night` sets how dark it must be.
func add_glow(pos: Vector2, radius: float, color: Color, strength := 0.8, min_night := 0.25) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = FxTextures.glow()
	s.position = pos
	s.scale = Vector2.ONE * (radius / 32.0)
	s.modulate = color
	s.material = _additive()
	_layer.add_child(s)
	_glows.append({"node": s, "strength": strength, "min": min_night, "phase": randf() * TAU})
	return s


func remove_glow(node: Sprite2D) -> void:
	_glows.assign(_glows.filter(func(g: Dictionary) -> bool: return g.node != node))
	node.queue_free()


## Lit window pane: a warm rectangle (world rect) plus a soft halo around it.
func add_window(rect: Rect2) -> void:
	var pane := Sprite2D.new()
	pane.texture = FxTextures.pixel()
	pane.centered = false
	pane.position = rect.position
	pane.scale = rect.size
	pane.modulate = Color(1.0, 0.78, 0.38)
	pane.material = _additive()
	_layer.add_child(pane)
	_glows.append({"node": pane, "strength": 0.75, "min": 0.15, "phase": randf() * TAU})
	add_glow(rect.get_center(), maxf(rect.size.x, rect.size.y) * 1.8, Color(1.0, 0.7, 0.35), 0.45, 0.15)


## Lamp sprite with 2 frames (off, on): switches on at dusk and gets a halo.
func add_lamp(sprite: Sprite2D, light_pos: Vector2) -> void:
	_lamps.append(sprite)
	add_glow(light_pos, 34.0, Color(1.0, 0.75, 0.4), 0.9, 0.2)


func _process(delta: float) -> void:
	_time += delta
	_apply(clampf(delta * 1.5, 0.0, 1.0))


func _apply(blend: float) -> void:
	if _modulate == null:
		return
	var target := GameTime.get_day_hour()
	# Follow game time smoothly (it advances in 10-minute steps); snap on big jumps (new day).
	_hour = target if absf(target - _hour) > 1.0 else lerpf(_hour, target, blend)
	var sky: Color = SEASON_TINTS[GameTime.season()] * WEATHER_TINTS[GameTime.weather] if outdoor else Color.WHITE
	_modulate.color = DARK_TINT if dark else tint_at(_hour) * sky
	var snow := 1.0 if GameTime.season() == "winter" else 0.0
	if snow != _snow:
		_snow = snow
		RenderingServer.global_shader_parameter_set("snow_cover", snow)
	night = clampf((_hour - 18.2) / 2.0, 0.0, 1.0)
	var lit := 1.0 if dark else night
	for g in _glows:
		var node: Sprite2D = g.node
		var amount := clampf((lit - g.min) / (1.0 - g.min) * 1.6, 0.0, 1.0)
		var flicker := 0.92 + 0.08 * sin(_time * 7.0 + g.phase) * sin(_time * 3.1 + g.phase)
		node.visible = amount > 0.0
		node.self_modulate.a = amount * g.strength * flicker
	for lamp in _lamps:
		lamp.frame = 1 if night > 0.2 else 0


static func tint_at(hour: float) -> Color:
	if hour <= KEYS[0][0]:
		return KEYS[0][1]
	for i in range(1, KEYS.size()):
		if hour <= KEYS[i][0]:
			var a: Array = KEYS[i - 1]
			var b: Array = KEYS[i]
			var t := smoothstep(a[0], b[0], hour)
			return (a[1] as Color).lerp(b[1], t)
	return KEYS[KEYS.size() - 1][1]


static var _add_mat: CanvasItemMaterial


static func _additive() -> CanvasItemMaterial:
	if _add_mat == null:
		_add_mat = CanvasItemMaterial.new()
		_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _add_mat
