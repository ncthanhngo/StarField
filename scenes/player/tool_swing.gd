class_name ToolSwing
extends Node2D
## Shows the held tool moving in front of the player: hoe, axe and pickaxe chop down in an
## arc, the scythe sweeps across,
## the watering can tilts and pours, the rod flicks back then forward, seeds are tossed.
## Purely visual; the farm applies the actual effect.

const HAND := Vector2(0, -13)
## Two-handed chop (synced with Player's "chop" frames): where both hands are, from the
## player's feet, while raised over the head and when brought down in front, per facing.
const CHOP_RAISED := {Vector2i.RIGHT: Vector2(-1, -16), Vector2i.LEFT: Vector2(1, -16),
	Vector2i.DOWN: Vector2(0, -17), Vector2i.UP: Vector2(0, -17)}
const CHOP_DOWN := {Vector2i.RIGHT: Vector2(2, -9), Vector2i.LEFT: Vector2(-2, -9),
	Vector2i.DOWN: Vector2(0, -4), Vector2i.UP: Vector2(0, -16)}
## Hands up (2 frames), coming down, the bite, the recover: matches Player.CHOP_FPS.
const CHOP_UP_TIME := 0.11
const CHOP_DOWN_TIME := 0.06
const CHOP_HOLD := 0.11

var _sprite := Sprite2D.new()
var _tween: Tween
var _hand := HAND


func _ready() -> void:
	add_child(_sprite)
	_sprite.visible = false


## Plays the swing for item `id` toward `facing`. Returns the duration in seconds.
func play(id: String, facing: Vector2i) -> float:
	if _tween:
		_tween.kill()
	_sprite.texture = ItemDB.get_icon(id)
	_sprite.visible = true
	_sprite.modulate.a = 1.0
	# Behind the body when facing away from the camera: reorder among the player's children
	# (a negative z_index would sink it under the ground layers).
	get_parent().move_child(self, 0 if facing == Vector2i.UP else -1)
	var dir := Vector2(facing)
	var base := dir.angle()
	# Mirror the swing on the left so the tool head leads the motion.
	var side := -1.0 if facing == Vector2i.LEFT else 1.0
	_sprite.flip_h = facing == Vector2i.LEFT
	_tween = create_tween()
	_hand = HAND
	var duration := 0.3
	match id:
		"hoe", "axe", "pickaxe":
			# Held in both hands: raised behind the head, then brought down so the head
			# bites the cell ahead. Sideways the tool turns through the arc; facing up or
			# down it stands straight up over the head and comes straight down (or reaches
			# straight up) onto the cell, never sweeping sideways.
			var vertical := facing.x == 0
			var lift := -PI * 0.5 if vertical else base - side * 2.5
			var hit := base if vertical else base + side * 0.5
			_chop(0.0, facing, lift, hit, side)
			_tween.tween_method(_chop.bind(facing, lift, hit, side), -0.15, 0.0, CHOP_UP_TIME)
			_tween.tween_method(_chop.bind(facing, lift, hit, side), 0.0, 1.0, CHOP_DOWN_TIME) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			_tween.tween_interval(CHOP_HOLD)
			duration = CHOP_UP_TIME + CHOP_DOWN_TIME + CHOP_HOLD
		"kiem", "cung_vang":
			_set_arm(base - side * 2.2, side)
			_tween.tween_method(_set_arm.bind(side), base - side * 2.2, base + side * 0.15, 0.16) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			_tween.tween_interval(0.12)
			duration = 0.28
		"scythe":
			# A flat sweep across the front.
			_set_arm(base - side * 1.3, side)
			_tween.tween_method(_set_arm.bind(side), base - side * 1.3, base + side * 1.3, 0.18) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			duration = 0.2
		"watering_can":
			_sprite.position = HAND + dir * 9.0 + Vector2(0, 2)
			_sprite.rotation = 0.0
			_tween.tween_property(_sprite, "rotation", side * 0.6, 0.12)
			_tween.tween_interval(0.32)
			_tween.tween_property(_sprite, "rotation", 0.0, 0.1)
			duration = 0.54
		"fishing_rod", "rod_training", "rod_fiberglass", "rod_tinh_kim":
			_set_arm(base - side * 0.4, side)
			_tween.tween_method(_set_arm.bind(side), base - side * 0.4, base - side * 2.4, 0.12)
			_tween.tween_method(_set_arm.bind(side), base - side * 2.4, base - side * 0.2, 0.12) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			duration = 0.24
		_:
			# Seeds / produce: a small toss in front.
			_sprite.position = HAND + dir * 6.0
			_sprite.rotation = 0.0
			_sprite.scale = Vector2(0.7, 0.7)
			_tween.tween_property(_sprite, "position", HAND + dir * 10.0 + Vector2(0, 6), 0.18)
			duration = 0.18
	_tween.tween_property(_sprite, "modulate:a", 0.0, 0.08)
	_tween.tween_callback(_hide)
	return duration


## The chop at progress `t` (0 raised .. 1 down; below 0 still lifting): the hands move
## from CHOP_RAISED to CHOP_DOWN and the tool turns from `lift` to `hit` around them.
func _chop(t: float, facing: Vector2i, lift: float, hit: float, side: float) -> void:
	var k := clampf(t, 0.0, 1.0)
	_hand = CHOP_RAISED[facing].lerp(CHOP_DOWN[facing], k)
	# Raised, the tool is behind the head; brought down it is in front (facing up it stays
	# behind the back).
	get_parent().move_child(self, 0 if k < 0.5 or facing == Vector2i.UP else -1)
	if facing.x == 0:
		# Facing up, the raised tool is foreshortened: only its head shows over the head.
		var reach := lerpf(2.0, 9.0, k) if facing == Vector2i.UP else 9.0
		_set_arm(lift if k < 0.5 else hit, side, reach)
	else:
		_set_arm(lerpf(lift, hit, k) - side * minf(t, 0.0), side)


## Places the tool on a circle around the hand, pointing outward.
func _set_arm(angle: float, side: float, reach := 9.0) -> void:
	_sprite.scale = Vector2.ONE
	_sprite.position = _hand + Vector2.RIGHT.rotated(angle) * reach
	# Icons are drawn with the head toward the upper right (45 degrees), the flipped ones
	# toward the upper left (135 degrees): turn so the head points along `angle`.
	_sprite.rotation = angle + (PI * 0.75 if side < 0.0 else PI * 0.25)


func _hide() -> void:
	_sprite.visible = false
