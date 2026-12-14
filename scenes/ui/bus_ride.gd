class_name BusRide
extends Control
## The coach ride at the end of the opening (MQ00): the coast at dawn (bus_ride.png, tiling left
## to right) slides by behind the night coach, which rocks gently on the road. Covers the whole
## screen under the dialogue box; presentation only.

const RIDE_TEX: Texture2D = preload("res://assets/sprites/bus_ride.png")
const COACH_TEX: Texture2D = preload("res://assets/sprites/coach.png")
const SPEED := 60.0 # px of the picture per second
const ROAD_Y := 150.0 # where the wheels run, in picture px

var _scroll := 0.0
var _sky := Color.BLACK
var _road := Color.BLACK
var _time := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var img := RIDE_TEX.get_image()
	_sky = img.get_pixel(0, 0)
	_road = img.get_pixel(0, RIDE_TEX.get_height() - 1)
	visible = false
	visibility_changed.connect(func() -> void: set_process(visible))
	set_process(false)


func _process(delta: float) -> void:
	_time += delta
	_scroll = fmod(_scroll + SPEED * delta, RIDE_TEX.get_width())
	queue_redraw()


func _draw() -> void:
	var s := maxf(1.0, floorf(size.y / RIDE_TEX.get_height()))
	var w := RIDE_TEX.get_width() * s
	var h := RIDE_TEX.get_height() * s
	var top := (size.y - h) / 2.0
	draw_rect(Rect2(0, 0, size.x, top + 1), _sky) # the sky and the road carry on past the picture
	draw_rect(Rect2(0, top + h - 1, size.x, size.y - top - h + 1), _road)
	var x := -_scroll * s
	while x < size.x:
		draw_texture_rect(RIDE_TEX, Rect2(x, top, w, h), false)
		x += w
	var bob := roundf(sin(_time * 9.0)) * s * 0.5
	var coach := COACH_TEX.get_size() * s
	draw_texture_rect(COACH_TEX, Rect2(Vector2((size.x - coach.x) / 2.0, top + ROAD_Y * s - coach.y + bob), coach), false)
