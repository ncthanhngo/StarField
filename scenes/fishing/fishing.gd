class_name Fishing
extends Node2D
## Fishing flow: cast -> wait -> bite ("!") -> hook within the window -> reel mini-game.
## Draws the rod, line and bobber in world space.

enum State { IDLE, CASTING, WAITING, BITE, MINIGAME }

const CAST_RANGE := 4
const ENERGY_CAST := 4
const BITE_WINDOW := 0.9
const WAIT_RANGE := Vector2(1.5, 5.0)
const ALERT_REGION := Rect2(32, 128, 16, 16) # "!" bubble in objects.png

var state := State.IDLE
var farm: Farm
var player: Player
var rng := RandomNumberGenerator.new()

var _bobber := Vector2.ZERO
var _cast_from := Vector2.ZERO
var _cast_to := Vector2.ZERO
var _timer := 0.0
var _anim_t := 0.0
var _fish: Dictionary = {}
var _tween: Tween

@onready var alert: Sprite2D = $Alert
@onready var minigame: FishingMinigame = $MinigameLayer/Minigame


func _ready() -> void:
	rng.randomize()
	var tex := AtlasTexture.new()
	tex.atlas = preload("res://assets/sprites/objects.png")
	tex.region = ALERT_REGION
	alert.texture = tex
	alert.visible = false
	minigame.finished.connect(_on_minigame_finished)


func setup(farm_node: Farm, player_node: Player) -> void:
	farm = farm_node
	player = player_node


func is_active() -> bool:
	return state != State.IDLE


## Casts toward the river in front of the player, if any is within range.
func try_cast() -> void:
	var target: Variant = _find_water_target()
	if target == null:
		GameState.notify("Hãy đứng gần sông và quay mặt về phía nước.")
		Sfx.play("error")
		return
	if not GameState.use_energy(ENERGY_CAST):
		return
	GameState.fishing = true
	state = State.CASTING
	player.play_use_animation()
	Sfx.play("cast")
	_cast_from = _rod_tip()
	_cast_to = farm.cell_center(target)
	_tween = create_tween()
	_tween.tween_method(_set_cast_progress, 0.0, 1.0, 0.45)
	_tween.tween_callback(_on_landed)


func on_action() -> void:
	match state:
		State.WAITING:
			_finish("Bạn thu cần lại.")
		State.BITE:
			alert.visible = false
			state = State.MINIGAME
			Sfx.play("reel")
			minigame.start(_fish)


## Aborts fishing without a result (e.g. the day ends).
func cancel() -> void:
	if _tween:
		_tween.kill()
	minigame.stop()
	_reset()


func _process(delta: float) -> void:
	if state == State.IDLE:
		return
	_anim_t += delta
	match state:
		State.WAITING:
			_timer -= delta
			if _timer <= 0.0:
				_start_bite()
		State.BITE:
			_timer -= delta
			if _timer <= 0.0:
				_finish("Cá ăn mồi rồi bỏ đi mất...")
	alert.global_position = player.global_position + Vector2(0, -40 - absf(sin(_anim_t * 12.0)) * 3.0)
	queue_redraw()


func _set_cast_progress(t: float) -> void:
	_bobber = _cast_from.lerp(_cast_to, t) + Vector2(0, -sin(t * PI) * 28.0)
	queue_redraw()


func _on_landed() -> void:
	state = State.WAITING
	_timer = rng.randf_range(WAIT_RANGE.x, WAIT_RANGE.y)
	_fish = ItemDB.roll_fish(rng)
	Sfx.play("splash")


func _start_bite() -> void:
	state = State.BITE
	_timer = BITE_WINDOW
	alert.visible = true
	Sfx.play("bite")


func _on_minigame_finished(success: bool) -> void:
	if success:
		var id: String = _fish.id
		if GameState.add_item(id, 1) > 0:
			GameState.notify("Túi đầy! %s đã nhảy về sông." % ItemDB.get_item_name(id))
		else:
			GameState.notify("Bắt được %s! Giá bán: %d Gold" % [ItemDB.get_item_name(id), ItemDB.sell_price(id)])
		Sfx.play("catch")
	else:
		GameState.notify("Cá đã thoát mất!")
		Sfx.play("escape")
	_reset()


func _finish(message: String) -> void:
	GameState.notify(message)
	_reset()


func _reset() -> void:
	state = State.IDLE
	alert.visible = false
	GameState.fishing = false
	queue_redraw()


func _find_water_target() -> Variant:
	var feet := Vector2i(floori(player.global_position.x / 16.0), floori((player.global_position.y - 2.0) / 16.0))
	for k in range(1, CAST_RANGE + 1):
		var cell := feet + player.facing * k
		if farm.is_fishable(cell):
			var further := cell + player.facing
			return further if farm.is_fishable(further) else cell
	return null


func _hand() -> Vector2:
	return player.global_position + Vector2(player.facing) * 4.0 + Vector2(0, -12)


func _rod_tip() -> Vector2:
	return player.global_position + Vector2(player.facing) * 14.0 + Vector2(0, -26)


func _bobber_offset() -> Vector2:
	match state:
		State.WAITING:
			return Vector2(0, sin(_anim_t * 3.0) * 0.8)
		State.BITE:
			return Vector2(sin(_anim_t * 40.0), absf(sin(_anim_t * 18.0)) * 3.0)
		State.MINIGAME:
			return Vector2(sin(_anim_t * 20.0) * 1.5, 2.0)
	return Vector2.ZERO


func _draw() -> void:
	if state == State.IDLE:
		return
	var hand := to_local(_hand())
	var tip := to_local(_rod_tip())
	var bob := to_local(_bobber + _bobber_offset())
	draw_line(hand, tip, Color("8b5a2b"), 1.5)
	# Line sags a little between the rod tip and the bobber.
	var sag := tip.lerp(bob, 0.5) + Vector2(0, 8)
	var pts := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		pts.append(tip.lerp(sag, t).lerp(sag.lerp(bob, t), t))
	draw_polyline(pts, Color(1, 1, 1, 0.85), 1.0)
	if state != State.CASTING:
		var r := 4.0 + fmod(_anim_t * 4.0, 4.0)
		draw_arc(bob + Vector2(0, 1), r, 0, TAU, 16, Color(1, 1, 1, 0.5 - r / 16.0), 1.0)
	draw_circle(bob, 2.5, Color("e03c3c"))
	draw_circle(bob + Vector2(0, -1), 1.2, Color.WHITE)
