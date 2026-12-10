class_name FishingMinigame
extends Control
## Reel mini-game: hold the action button to lift the catch bar, release to let it sink.
## Progress fills while the fish is inside the bar and drains while it is outside.

## perfect: the fish never left the catch bar during the fight.
signal finished(success: bool, perfect: bool)

const TRACK := Vector2(20, 150)
## Catch bar height: short for a beginner, longer with every Fishing level.
const CATCH_H_BASE := 42.0
const CATCH_H_PER_LEVEL := 2.4
const TIP_MULT := 1.25 # Ông Năm's tip, once the đình's Gian Sông Nước is restored
const FISH_SIZE := 16.0
const RISE_ACCEL := 380.0
const GRAVITY := 280.0
## Progress per second while the fish is in the bar: a fight lasts about 4 s for an easy
## fish and 6 s for the hardest one. Loss per second while it is outside.
const GAIN := Vector2(0.18, 0.11)
const LOSS := Vector2(0.09, 0.18)
const START_PROGRESS := 0.3
## The fish swims with a capped speed and acceleration, so it glides instead of jumping.
const FISH_MAX_SPEED := Vector2(32.0, 88.0) # px/s at difficulty 0 and 1
const FISH_ACCEL := Vector2(80.0, 200.0)

var active := false
var fish: Dictionary = {}
var catch_y := 0.0 # top of the catch bar inside the track
var catch_vel := 0.0
var fish_y := 0.0 # center of the fish inside the track
var fish_vel := 0.0
var progress := 0.0
var catch_h := CATCH_H_BASE
var perfect := true # the fish has stayed inside the bar so far

var _fish_target := 0.0
var _fish_timer := 0.0
var _time := 0.0
var _icon: Texture2D
var _rng := RandomNumberGenerator.new()
var _reel_angle := 0.0
var _tick := 0.0
var _holding := false
var _bubbles: Array[Vector2] = []


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_rng.randomize()


func start(fish_data: Dictionary, rod := "fishing_rod") -> void:
	fish = fish_data
	_icon = ItemDB.get_icon(fish.id)
	catch_h = catch_height(rod)
	perfect = true
	catch_y = TRACK.y - catch_h
	catch_vel = 0.0
	fish_y = TRACK.y * 0.7
	fish_vel = 0.0
	_fish_target = fish_y
	_fish_timer = 0.5
	progress = START_PROGRESS
	active = true
	visible = true


## Catch bar height for the player's Fishing level and `rod` (ItemDB.RODS).
static func catch_height(rod := "fishing_rod") -> float:
	var bar: float = ItemDB.RODS.get(rod, {"bar": 1.0}).bar
	var h := (CATCH_H_BASE + CATCH_H_PER_LEVEL * Progress.level("fishing")) * bar
	return h * TIP_MULT if Progress.room_unlocked("song_nuoc") else h


func stop() -> void:
	active = false
	visible = false


func is_fish_inside() -> bool:
	return fish_y >= catch_y and fish_y <= catch_y + catch_h


func _process(delta: float) -> void:
	if not active:
		return
	var holding := Input.is_action_pressed("use_tool") or Input.is_action_pressed("interact")
	step(delta, holding)
	# Presentation: reel spins and clicks while holding; bubbles rise in the track.
	_holding = holding
	if holding:
		_reel_angle += delta * 14.0
		_tick -= delta
		if _tick <= 0.0:
			_tick = 0.08
			Sfx.play("reel_tick", 0.15)
	if _rng.randf() < delta * 4.0:
		_bubbles.append(Vector2(_rng.randf_range(3, TRACK.x - 3), TRACK.y))
	for i in range(_bubbles.size() - 1, -1, -1):
		_bubbles[i].y -= delta * 30.0
		_bubbles[i].x += sin(_time * 4.0 + i) * delta * 6.0
		if _bubbles[i].y < 0.0:
			_bubbles.remove_at(i)


## One simulation step; separated from input so it can be tested.
func step(delta: float, holding: bool) -> void:
	_time += delta
	catch_vel += (-RISE_ACCEL if holding else GRAVITY) * delta
	catch_y += catch_vel * delta
	if catch_y < 0.0:
		catch_y = 0.0
		catch_vel = 0.0
	elif catch_y > TRACK.y - catch_h:
		catch_y = TRACK.y - catch_h
		catch_vel *= -0.35
	_move_fish(delta)
	var difficulty: float = fish.difficulty
	if is_fish_inside():
		progress += lerpf(GAIN.x, GAIN.y, difficulty) * delta
	else:
		perfect = false
		progress -= lerpf(LOSS.x, LOSS.y, difficulty) * delta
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
				_fish_target = clampf(fish_y + _rng.randf_range(-70.0, 70.0), half, TRACK.y - half)
				_fish_timer = _rng.randf_range(0.9, 1.8)
			"sinker":
				if _rng.randf() < 0.7:
					_fish_target = _rng.randf_range(TRACK.y * 0.6, TRACK.y - half)
				else:
					_fish_target = _rng.randf_range(TRACK.y * 0.3, TRACK.y * 0.5)
				_fish_timer = _rng.randf_range(1.0, 2.0)
			_:
				_fish_target = clampf(fish_y + _rng.randf_range(-45.0, 45.0), half, TRACK.y - half)
				_fish_timer = _rng.randf_range(1.0, 2.2)
	var max_speed := lerpf(FISH_MAX_SPEED.x, FISH_MAX_SPEED.y, difficulty)
	var accel := lerpf(FISH_ACCEL.x, FISH_ACCEL.y, difficulty)
	# Ease toward the target: desired speed shrinks as the fish gets close.
	var desired := clampf((_fish_target - fish_y) * 1.5, -max_speed, max_speed)
	fish_vel = move_toward(fish_vel, desired, accel * delta)
	fish_y += fish_vel * delta
	if fish_y < half or fish_y > TRACK.y - half:
		fish_y = clampf(fish_y, half, TRACK.y - half)
		fish_vel = 0.0


func _end(success: bool) -> void:
	stop()
	finished.emit(success, perfect and success)


func _draw() -> void:
	if not active:
		return
	var o := (Vector2(size.x * 0.7, (size.y - TRACK.y) * 0.5)).round()
	var frame := Rect2(o - Vector2(10, 26), Vector2(TRACK.x + 40, TRACK.y + 36))
	# Wooden frame with a lit rim.
	draw_rect(frame.grow(1), UiSkin.OUTLINE)
	draw_rect(frame, UiSkin.WOOD)
	draw_rect(Rect2(frame.position, Vector2(frame.size.x, 2)), UiSkin.WOOD_LIGHT)
	draw_rect(Rect2(frame.position.x, frame.end.y - 2, frame.size.x, 2), UiSkin.WOOD_DARK)
	for y in range(int(frame.position.y) + 6, int(frame.end.y) - 4, 7):
		draw_rect(Rect2(frame.position.x + 2, y, 4, 1), UiSkin.WOOD_DARK)
	# Water column: light at the surface, deep at the bottom.
	draw_rect(Rect2(o - Vector2(1, 1), TRACK + Vector2(2, 2)), UiSkin.OUTLINE)
	var bands := 6
	for i in bands:
		var t := float(i) / bands
		draw_rect(Rect2(o + Vector2(0, TRACK.y * t), Vector2(TRACK.x, TRACK.y / bands + 1)),
			Color("3d8fd1").lerp(Color("123c63"), t))
	for b in _bubbles:
		draw_arc(o + b, 1.2, 0, TAU, 6, Color(1, 1, 1, 0.5), 1.0)

	var inside := is_fish_inside()
	var bar := Rect2(o + Vector2(1, catch_y), Vector2(TRACK.x - 2, catch_h))
	var bar_col := Color(0.5, 1.0, 0.45, 0.8) if inside else Color(0.45, 0.85, 0.45, 0.45)
	draw_rect(bar, bar_col)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x, 2)), Color(1, 1, 1, 0.6))
	draw_rect(bar, Color(1, 1, 1, 0.85), false, 1.0)
	# Fish wriggles; harder fish thrash more.
	var thrash: float = sin(_time * (6.0 + fish.difficulty * 6.0)) * (0.8 + fish.difficulty)
	var fish_pos := o + Vector2(TRACK.x * 0.5 - 8 + thrash, fish_y - 8)
	draw_set_transform(fish_pos + Vector2(8, 8), thrash * 0.06, Vector2.ONE)
	draw_texture_rect(_icon, Rect2(Vector2(-8, -8), Vector2(16, 16)), false)
	draw_set_transform(Vector2.ZERO)

	# Progress bar.
	var pb := Rect2(o + Vector2(TRACK.x + 5, 0), Vector2(7, TRACK.y))
	draw_rect(pb.grow(1), UiSkin.OUTLINE)
	draw_rect(pb, Color("2a1a0e"))
	var fill := roundf(TRACK.y * progress)
	var pcol := Color("e04a3a").lerp(Color("f2c94c"), clampf(progress * 2.0, 0.0, 1.0)) \
		.lerp(Color("6ccf4a"), clampf(progress * 2.0 - 1.0, 0.0, 1.0))
	draw_rect(Rect2(pb.position + Vector2(0, TRACK.y - fill), Vector2(7, fill)), pcol)

	# Reel handle: spins while the button is held.
	var reel := o + Vector2(TRACK.x + 22, TRACK.y * 0.6)
	draw_circle(reel, 6.0, UiSkin.OUTLINE)
	draw_circle(reel, 5.0, Color("b8bcc8"))
	var arm := Vector2.RIGHT.rotated(_reel_angle) * 5.0
	draw_line(reel, reel + arm, UiSkin.OUTLINE, 2.0)
	draw_circle(reel + arm, 1.6, UiSkin.GOLD if _holding else UiSkin.WOOD_LIGHT)

	var font := get_theme_default_font()
	draw_string_outline(font, o + Vector2(-6, -12), "Câu cá!", HORIZONTAL_ALIGNMENT_LEFT, -1, UiSkin.FONT, 3, UiSkin.OUTLINE)
	draw_string(font, o + Vector2(-6, -12), "Câu cá!", HORIZONTAL_ALIGNMENT_LEFT, -1, UiSkin.FONT, UiSkin.GOLD)
	var hint := "Giữ C / Space / chuột trái để kéo thanh lên"
	var hint_pos := Vector2(o.x - 150, frame.end.y + 12)
	draw_string_outline(font, hint_pos, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, UiSkin.FONT, 3, UiSkin.OUTLINE)
	draw_string(font, hint_pos, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, UiSkin.FONT, UiSkin.CREAM)
