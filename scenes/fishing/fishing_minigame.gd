class_name FishingMinigame
extends Control
## Reel mini-game: hold the action button to lift the catch bar, release to let it sink.
## Progress fills while the fish is inside the bar and drains while it is outside.

signal finished(success: bool)

const TRACK := Vector2(20, 150)
const CATCH_H := 38.0
const FISH_SIZE := 16.0
const RISE_ACCEL := 440.0
const GRAVITY := 330.0
const GAIN := 0.3
const START_PROGRESS := 0.3

var active := false
var fish: Dictionary = {}
var catch_y := 0.0 # top of the catch bar inside the track
var catch_vel := 0.0
var fish_y := 0.0 # center of the fish inside the track
var progress := 0.0

var _fish_target := 0.0
var _fish_timer := 0.0
var _time := 0.0
var _icon: Texture2D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_rng.randomize()


func start(fish_data: Dictionary) -> void:
	fish = fish_data
	_icon = ItemDB.get_icon(fish.id)
	catch_y = TRACK.y - CATCH_H
	catch_vel = 0.0
	fish_y = TRACK.y * 0.7
	_fish_target = fish_y
	_fish_timer = 0.5
	progress = START_PROGRESS
	active = true
	visible = true


func stop() -> void:
	active = false
	visible = false


func is_fish_inside() -> bool:
	return fish_y >= catch_y and fish_y <= catch_y + CATCH_H


func _process(delta: float) -> void:
	if not active:
		return
	var holding := Input.is_action_pressed("use_tool") or Input.is_action_pressed("interact")
	step(delta, holding)


## One simulation step; separated from input so it can be tested.
func step(delta: float, holding: bool) -> void:
	_time += delta
	catch_vel += (-RISE_ACCEL if holding else GRAVITY) * delta
	catch_y += catch_vel * delta
	if catch_y < 0.0:
		catch_y = 0.0
		catch_vel = 0.0
	elif catch_y > TRACK.y - CATCH_H:
		catch_y = TRACK.y - CATCH_H
		catch_vel *= -0.35
	_move_fish(delta)
	var difficulty: float = fish.difficulty
	if is_fish_inside():
		progress += GAIN * delta
	else:
		progress -= (0.15 + 0.2 * difficulty) * delta
	progress = clampf(progress, 0.0, 1.0)
	queue_redraw()
	if progress >= 1.0:
		_end(true)
	elif progress <= 0.0:
		_end(false)


func _move_fish(delta: float) -> void:
	var difficulty: float = fish.difficulty
	var half := FISH_SIZE * 0.5
	_fish_timer -= delta
	if _fish_timer <= 0.0:
		match fish.motion:
			"dart":
				_fish_target = _rng.randf_range(half, TRACK.y - half)
				_fish_timer = _rng.randf_range(0.3, 1.0)
			"sinker":
				if _rng.randf() < 0.7:
					_fish_target = _rng.randf_range(TRACK.y * 0.6, TRACK.y - half)
				else:
					_fish_target = _rng.randf_range(half, TRACK.y * 0.4)
				_fish_timer = _rng.randf_range(0.5, 1.4)
			_:
				_fish_target = clampf(fish_y + _rng.randf_range(-55.0, 55.0), half, TRACK.y - half)
				_fish_timer = _rng.randf_range(0.6, 1.6)
	var speed := lerpf(1.5, 5.0, difficulty) * (1.8 if fish.motion == "dart" else 1.0)
	fish_y = lerpf(fish_y, _fish_target, clampf(speed * delta, 0.0, 1.0))
	fish_y += sin(_time * 9.0) * difficulty * 0.6
	fish_y = clampf(fish_y, half, TRACK.y - half)


func _end(success: bool) -> void:
	stop()
	finished.emit(success)


func _draw() -> void:
	if not active:
		return
	var o := Vector2(size.x * 0.7, (size.y - TRACK.y) * 0.5)
	var frame := Rect2(o - Vector2(6, 22), Vector2(TRACK.x + 26, TRACK.y + 28))
	draw_rect(frame, Color("5a3a1e"))
	draw_rect(frame.grow(-2), Color("8b5a2b"))
	draw_rect(Rect2(o, TRACK), Color("1f5d8f"))
	draw_rect(Rect2(o + Vector2(0, TRACK.y * 0.5), Vector2(TRACK.x, TRACK.y * 0.5)), Color("184b75"))

	var inside := is_fish_inside()
	var bar_col := Color(0.45, 0.95, 0.45, 0.85) if inside else Color(0.45, 0.85, 0.45, 0.5)
	draw_rect(Rect2(o + Vector2(1, catch_y), Vector2(TRACK.x - 2, CATCH_H)), bar_col)
	draw_rect(Rect2(o + Vector2(1, catch_y), Vector2(TRACK.x - 2, CATCH_H)), Color(1, 1, 1, 0.8), false, 1.0)
	draw_texture_rect(_icon, Rect2(o + Vector2(TRACK.x * 0.5 - 8, fish_y - 8), Vector2(16, 16)), false)

	var pb := Rect2(o + Vector2(TRACK.x + 4, 0), Vector2(6, TRACK.y))
	draw_rect(pb, Color("2a1a0e"))
	var fill := TRACK.y * progress
	draw_rect(Rect2(pb.position + Vector2(0, TRACK.y - fill), Vector2(6, fill)), Color.RED.lerp(Color.GREEN, progress))

	var font := get_theme_default_font()
	draw_string(font, o + Vector2(-2, -10), "Câu cá!", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
	draw_string(font, Vector2(o.x - 120, o.y + TRACK.y + 22), "Giữ Space / chuột trái để kéo thanh lên",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
