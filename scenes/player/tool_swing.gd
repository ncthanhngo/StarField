class_name ToolSwing
extends Node2D
## Shows the held tool moving in front of the player: hoe, axe and pickaxe chop down in an
## arc, the scythe sweeps across,
## the watering can tilts and pours, the rod flicks back then forward, seeds are tossed.
## Purely visual; the farm applies the actual effect.

const HAND := Vector2(0, -13)
## Digging tools are held lower so the head comes down onto the cell ahead.
const DIG_HAND := Vector2(0, -10)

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
	_hand = DIG_HAND if id in ["hoe", "axe", "pickaxe"] else HAND
	var duration := 0.3
	match id:
		"hoe", "axe", "pickaxe":
			# Raised behind the head, brought down until the leading point of the head
			# bites the cell ahead: the handle stops slanting up-forward, so only that point
			# (not the whole head) meets the ground. A tiny recoil sells the impact.
			var lift := base - side * 2.5
			var hit := base - side * 0.55
			_set_arm(lift, side)
			_tween.tween_method(_set_arm.bind(side), lift, hit, 0.15) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			_tween.tween_method(_set_arm.bind(side), hit, hit - side * 0.12, 0.05)
			_tween.tween_interval(0.08)
			duration = 0.28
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


## Places the tool on a circle around the hand, pointing outward.
func _set_arm(angle: float, side: float) -> void:
	_sprite.scale = Vector2.ONE
	_sprite.position = _hand + Vector2.RIGHT.rotated(angle) * 9.0
	# Icons are drawn with the head toward the upper right (45 degrees).
	_sprite.rotation = angle + side * PI * 0.25


func _hide() -> void:
	_sprite.visible = false
