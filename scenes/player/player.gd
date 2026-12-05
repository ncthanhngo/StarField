class_name Player
extends CharacterBody2D

@export var speed := 80.0

## Last non-zero movement direction; used later to pick the tile in front of the player.
var facing := Vector2.DOWN


func _physics_process(_delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input * speed
	if input != Vector2.ZERO:
		facing = _snap_to_cardinal(input)
	move_and_slide()


func _snap_to_cardinal(v: Vector2) -> Vector2:
	if absf(v.x) > absf(v.y):
		return Vector2(signf(v.x), 0)
	return Vector2(0, signf(v.y))
