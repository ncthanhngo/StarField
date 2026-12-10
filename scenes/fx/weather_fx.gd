class_name WeatherFx
extends CanvasLayer
## Falling rain or snow over the screen while the player is outdoors (GameTime.weather).
## Presentation only: rain's watering happens in Farm.apply_weather.

var _rain := CPUParticles2D.new()
var _snow := CPUParticles2D.new()
var _sand := CPUParticles2D.new() # gió cát (Progress.sand_wind_today): grains blown sideways
var _day_cycle: DayCycle


func setup(day_cycle: DayCycle) -> void:
	_day_cycle = day_cycle
	layer = 3 # above the world and its glows, below the HUD
	_rain.texture = _dot(Vector2i(1, 7), Color(0.75, 0.85, 1.0, 0.55))
	_rain.amount = 220
	_rain.lifetime = 0.7
	_rain.direction = Vector2(-0.25, 1.0)
	_rain.spread = 3.0
	_rain.initial_velocity_min = 420.0
	_rain.initial_velocity_max = 520.0
	_rain.gravity = Vector2.ZERO
	_rain.rotation = 0.0
	_snow.texture = _dot(Vector2i(2, 2), Color(1, 1, 1, 0.9))
	_snow.amount = 140
	_snow.lifetime = 9.0
	_snow.preprocess = 9.0
	_snow.direction = Vector2(0.2, 1.0)
	_snow.spread = 25.0
	_snow.initial_velocity_min = 14.0
	_snow.initial_velocity_max = 30.0
	_snow.gravity = Vector2(0, 4)
	_sand.texture = _dot(Vector2i(6, 1), Color(0.97, 0.9, 0.7, 0.9)) # blown sand: pale streaks that read over soil, grass and water
	_sand.lifetime = 2.5
	_sand.preprocess = 2.5
	_sand.direction = Vector2(-1.0, 0.12)
	_sand.spread = 6.0
	_sand.initial_velocity_min = 260.0
	_sand.initial_velocity_max = 380.0
	_sand.gravity = Vector2(0, 10)
	for p: CPUParticles2D in [_rain, _snow, _sand]:
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emitting = false
		p.local_coords = false
		add_child(p)
	_rain.preprocess = 0.7
	get_viewport().size_changed.connect(_fit)
	_fit()


## Covers the whole screen, which grows in fullscreen (stretch aspect "expand"): rain lives
## long enough to fall its full height, the amounts keep the same density.
func _fit() -> void:
	var size := get_viewport().get_visible_rect().size
	_sand.emission_rect_extents = Vector2(4, size.y * 0.5 + 20)
	_sand.position = Vector2(size.x + 8, size.y * 0.5)
	_sand.amount = roundi(180 * size.x * size.y / (640.0 * 360.0))
	for p: CPUParticles2D in [_rain, _snow]:
		p.emission_rect_extents = Vector2(size.x * 0.5 + 60, 4)
		p.position = Vector2(size.x * 0.5 + 40, -12)
	var area := size.x * size.y / (640.0 * 360.0)
	_rain.amount = roundi(220 * area)
	_snow.amount = roundi(140 * area)
	_rain.lifetime = 0.7 * maxf(1.0, size.y / 360.0)


func _process(_delta: float) -> void:
	var outside := _day_cycle.outdoor and not _day_cycle.dark
	_rain.emitting = outside and GameTime.weather == "rain"
	_snow.emitting = outside and GameTime.weather == "snow"
	_sand.emitting = outside and Progress.sand_wind_today()


func _dot(size: Vector2i, color: Color) -> ImageTexture:
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)
